# CCIDE launch architecture and Mac M2 findings

> One reference for how Robot launches Crestron Construct, why Windows and Mac differ, and what was learned debugging the M2 Mac agent (2026-10-07 to 2026-10-10).
>
> Tags: **[V]** verified in code, logs, or official docs. **[?]** inference or unconfirmed.
> Where another note disagrees (section 10), the code and this file win.
> Writing Playwright code for this app? Rules live in `.github/instructions/ccide-playwright-launch.instructions.md`.

---

## 1. Stack in one view

| Layer | Technology | Role |
|---|---|---|
| Runner | Robot Framework 6.0.1 (Python 3.10 venv on the Mac, 3.13 on the dev PC) | Runs keywords |
| OS helpers | `Process` library, `osascript` | Start/kill the app, `lsof`, `curl`, click **native** macOS dialogs (Selenium cannot see those) |
| Automation | SeleniumLibrary 6.2.0 / Selenium 4.9.1 | Sends WebDriver commands over HTTP |
| Driver | ChromeDriver 110 (separate program, own random port) | Translates WebDriver into Chrome DevTools commands |
| App | Crestron Construct: Electron, Chromium 110.0.5481.192, Node 18.12.1 | UI is a web page (Blazor/Kendo); docking panes are Infragistics `igc-dockmanager` components in shadow DOM |

Chain: **Robot -> Selenium -> (random port) ChromeDriver -> (debug port) app**.

---

## 2. Two launch models

| | Windows: `Custom Launch CCIDE Application` | Mac: `Launch CCIDE Application For MAC` |
|---|---|---|
| Who starts the app | **ChromeDriver**, because the options carry `binary_location` | **Robot** (`Process.Start Process`) |
| Debug port | Free port found per run (socket bound to port 0), kept in `${CCIDE_DEBUG_PORT}`, only used to build the app argument | Fixed `7070` from `Data/path.yaml` (`CCIDE.ports.remote_debugger_port`) |
| Selenium option that matters | `binary_location` + `--remote-debugging-port` | `debuggerAddress=127.0.0.1:7070` |
| ChromeDriver path | `C:\OMNI_SIMPLE\Driver\chromedriver.exe`, else `where chromedriver` | `/usr/local/bin`, `/opt/homebrew/bin`, a Desktop path, then bare `chromedriver` (Selenium finds it on PATH) |

**Rule:** `binary_location` means "ChromeDriver, launch this". `debuggerAddress` means "attach to what is already running", so someone else must start the app. [V]

The Windows keyword keeps a comment "Existing static port approach (kept for reference)", so Windows moved from static to dynamic and Mac did not. **Why the designs differ is not recorded** (git history is one import commit) [?]. Three Mac keywords are defined but never called: `Ensure Chromedriver Is Running For MAC`, `Create Remote Webdriver For MAC`, `Create Webdriver Session For MAC`. They look like an abandoned ChromeDriver-server (port 9515) approach [?].

```mermaid
sequenceDiagram
    participant R as Robot + Selenium
    participant CD as ChromeDriver
    participant App as Construct
    Note over R,App: Windows - ChromeDriver launches the app
    R->>CD: new session with binary_location and a free debug port
    CD->>App: launch the exe with those arguments
    CD->>App: connect over DevTools
    Note over R,App: Mac - Robot launches, ChromeDriver attaches
    R->>App: Start Process with debug port 7070
    R->>App: poll lsof and curl /json/version
    R->>CD: new session with debuggerAddress 127.0.0.1:7070
    CD->>App: attach, does not launch
```

---

## 3. Mac launch, step by step

| # | Step | Technology |
|---|---|---|
| 1 | `Clean Up Crestron Process` (section 5) | Process, osascript |
| 2 | `pgrep -f <app path>`: already running? | OS command |
| 3 | Not running: `Start Process <app> --remote-debugging-port=7070` | Process (not Selenium) |
| 4 | Poll `lsof -ti:7070` up to 25 s | OS command |
| 5 | `curl http://127.0.0.1:7070/json/version` must contain `webSocketDebuggerUrl` (up to 25 s) | HTTP |
| 6 | `Create WebDriver Chrome` with `debuggerAddress` (retry 30 s) | **Selenium takes over here** |
| 7 | `Get Window Handles`, switch to the **last** handle | Selenium |
| 8 | Optional Save-dialog click, EULA check | Selenium / osascript |
| 9 | Wait up to 180 s for `id=OpenExistingSolution` | Selenium |

Steps 1-5 never touch Selenium. Step 5 only proves the DevTools endpoint answers, not that the home screen is ready. [V]

---

## 4. The two port numbers

| | Debug port (7070 on Mac) | Random port (e.g. 61604 in logs) |
|---|---|---|
| Whose | The **app's** DevTools door | **ChromeDriver's** own HTTP server |
| Used by | ChromeDriver | Selenium |
| Chosen by | Config (Mac) or free-port lookup (Windows) | Selenium, every run |

"localhost:61604 connection refused" means Selenium cannot reach **ChromeDriver**, not the app. `web_driver_port: 62642` in `path.yaml` is referenced nowhere. [V]

---

## 5. Cleanup behaviour (`Clean Up Crestron Process`)

Runs at the **start** of every launch and, via `Close All Browsers`, at test teardown. Mac order: close Selenium sessions, AppleScript dialog loop, `osascript ... quit`, dialog loop again, `killall -9 CrestronConstruct`, `pkill -f CrestronConstruct`, `pkill -f "<app path>"`, `pkill -f chromedriver`. Measured about 34 s. [V]

Gotchas:
- `pkill -f chromedriver` kills **every** ChromeDriver on the machine. A Terminal run and a Jenkins run at the same time can kill each other. Whether this caused the 10-08 failures is unconfirmed [?].
- `killall CrestronConstruct` and `pkill -f CrestronConstruct` almost certainly match nothing, because the real name and path contain a space [?]. The matching call inside `Ensure CCIDE App Running For MAC` was changed to `pkill -9 -f ${app_path}` (local edit, may not be committed).
- Teardown closes the Selenium session **before** trying to save, so those save steps have no session.
- `Handle Close Confirmation Dialog On MAC` looks for native windows containing "checking for unsave changes failed" (typo). The real dialog is an in-app web dialog, so it cannot match. [V]

---

## 6. Environment facts (M2 Mac)

| Fact | Value | Source |
|---|---|---|
| App binary | x86_64 only (runs under Rosetta) | `file` output |
| Java for the agent | Microsoft OpenJDK 17.0.15 **x86_64**; the only arm64 JVM is Oracle 8 (applet plugin) | `java_home -V` |
| Python under Jenkins | Ran as x86_64 (Pillow arm64 wheel failed with "have arm64, need x86_64") | Jenkins log |
| Agent start | `/usr/bin/java -jar agent.jar -jnlpUrl ...`; TCC log named Terminal as responsible process for one Construct request, so it is probably started from a Terminal window [?] | `ps`, TCC log |
| App signature | `codesign`: not signed at all | user check |
| ChromeDriver | 110.0.5481.77 in `/Library/Frameworks/Python.framework/Versions/3.10/bin`; the "Chrome 154" in the Selenium warning is the installed Google Chrome, not the app | log |
| Builds under test | apphost 2.1900.0008 / UI editor 1.5000.0016 / programming editor 1.1800.0020, later 0009 / 0017 / 0021 | copy log, user |
| Solutions folder | Mac `/Users/<user>/Documents/Crestron/Solutions`; Windows `%USERPROFILE%/Documents/Solutions` | Helpers.robot |
| Locators | `Data/xpath.yaml` (`CCIDE_Locators`, XPath), `Data/shadowRoot.yaml` (`CCIDE_ShadowRoot`, JS chains through `igc-*` shadow roots), `Data/path.yaml` (`CCIDE`) | files |

---

## 7. Robot gotchas found

- **`stdout=PIPE` is not a pipe in Robot 6.0.1.** It is treated as a file name, so a file called `PIPE` appears in the working directory (one exists in the project root). `stdout=NONE` likewise creates `NONE`, which means the app's own console output is written to that file. Use `DEVNULL` to discard, or a real path to keep the log. [V, reproduced]
- Driver selection works by accident on the M2 Mac: none of the three configured paths exist, the bare name fails the file check, and Selenium falls back to the ChromeDriver on PATH. [V]
- `Wait For Kendo Overlay To Clear` also dismisses toast notifications, which can hide app error toasts. [V]

---

## 8. Jenkins / M2 findings

Job chain: `Repo_Setup_MAC_M2` (mount SMB build share, `copy_build.py` copies newest `.pkg` files, unmount, `sudo installer`, edit `appsettings.json` flag) triggers `CCID_SIMPL_Trigger_Mac_M2` (runs `robot -i $RunType`). Both use the same workspace and wipe it at start. Build copy takes about 26 min.

| Symptom | Cause | Status |
|---|---|---|
| `No module named robot` | Old venv `python3` pointed at a changed `/usr/local/bin/python3` | Fixed: rebuild with `/Library/Frameworks/Python.framework/Versions/3.10/bin/python3 -m venv .venv` |
| Install step "Passwordless sudo is not configured" | `admin` had no NOPASSWD rule | Fixed via `/etc/sudoers.d/` (broad rule, security trade-off) |
| Corrupt install | Installer runs over the old build; no uninstall step | Manual uninstall first; adding an uninstall step is proposed |
| `ShowApplicationMenu` false after reinstall | Installer restores defaults; the flag step had not run | Job step 5 sets it; set by hand otherwise |
| Job shows FAILURE with many failed tests | Robot exit code = failed-test count; `unstableReturn=1` makes only exactly 1 failure UNSTABLE | Proposed wrapper that maps 1-250 to 1 |
| Results vanish | Next run wipes the workspace; nothing archives them | Copy `Regression/Results` first; archiving proposed |
| `RPA.Desktop` arm64/x86_64 error | Python ran as x86_64 under the Intel JDK | `arch -arm64 python3 -m robot ...` proposed, untested [?] |
| macOS Documents prompt on manual launch | Unsigned app | Click Allow. Full Disk Access given to Construct and Terminal; Jenkins runs wrote solution files, so permissions were not shown to cause the unsaved-changes dialog |
| 106 of 147 failed on the first full run | 43 module "(cm)" not added, 14 debug port not ready, 20 lost connection, 29 other. Module add also fails **by hand** on this M2 build (user-reported; works on Windows with the same build numbers) | Open, product issue for modules |
| Secrets exposed | SMB password is plain text in job config and console log; the agent secret was pasted into a chat | Owner must rotate both and move to Jenkins credentials |

---

## 9. Open questions (do not assume answers)

1. Cause of **"Checking for unsaved changes failed. Allowing the solution to close."**, seen mid-test, followed by the app closing. Not reproduced by manual save and close, nor by `osascript ... quit`.
2. Why ChromeDriver refused connections about 4 s after attaching (single-test run, 14:10:59). No crash report or driver log yet.
3. Why 14 tests never saw port 7070 open within 25 s (app not started, died, or slow). The app's own output is discarded, so nothing records it.
4. After "Solution already exists" + OK, the Create form stayed open (screenshots 8 and 9, Archive 2 1), so the SIMPL editor never appeared.
5. Whether a Windows-style launch (`binary_location`) works on Mac, and why attach was chosen.

---

## 10. Where older notes are out of date

| Note | Says | Current code |
|---|---|---|
| `01_Intro_BigPicture.md`, `02_How_App_Opens.md`, `00_Infra_Jenkins_Setup.md`, `.claude/CLAUDE.md` | ChromeDriver launches the app on static port 7070, `Sleep 10s`, wait `timeout=100` | Windows uses a dynamic port; Mac attaches to 7070 after Robot starts the app; waits are 25 s / 25 s / 180 s |
| `02_How_App_Opens.md` | `Create WebDriver Chrome options=...` with no explicit driver | Explicit `Service(executable_path=...)` on Windows; PATH fallback on Mac |
| `README.md` | Python 3.12+ | M2 venv runs Python 3.10.6 |

Markdown is git-ignored in this repo (`*.md` except `README.md`), so these notes are local only.

# 02 – How the framework works (Robot + Construct, Windows vs Mac)

Code references are to the SVN trunk (r94770, 30 Nov 2026).
Deeper historical detail: `../09_Launch_Architecture_and_Mac_Findings.md`, `../02_How_App_Opens.md`,
`../MAC_LAUNCH_AND_SILENT_INSTALLATION_FIXES.md`, `../04_Robot_Basics.md`, `../07_Robot_CLI_Config_Reporting.md`.

## 1. Stack

| Layer | Technology | Role |
|---|---|---|
| Runner | Robot Framework **6.0.1** | Runs keyword-driven tests |
| Automation | SeleniumLibrary **6.2.0** / Selenium **4.9.1** | WebDriver commands |
| Driver | **ChromeDriver 110** | Talks to the app's embedded Chromium via DevTools |
| App | Crestron Construct = Electron 23.2.0, Chromium 110.0.5481.192, Blazor/Telerik/Kendo UI, Infragistics `igc-dockmanager` panes in shadow DOM | System under test |
| OS helpers | `Process` library, `osascript` (Mac), `ctypes`/PowerShell (Windows) | Start/kill app, native dialogs, keystrokes |

Chain: Robot → Selenium → ChromeDriver (random port) → app debug port.

## 2. Repository layout

| Folder | Content |
|---|---|
| `Tests/<Feature>/<Name>_CONSIM_<ticket>.robot` | One test per file (suite == test). ~162 tests |
| `Resources/Keywords/*.robot` | Feature keywords (e.g. `ApplicationLaunchSelenium.robot`, `CreateProjectSelenium.robot`, `CompilationLogic.robot`, `InlineErrorValidation.robot`) |
| `Resources/Helper/Helpers.robot` | Shared helpers, OS-aware paths |
| `Resources/Utils/*.py, *.js` | Python/JS adapters (see §6) |
| `Data/xpath.yaml` | Locators (`${CCIDE_Locators}`) |
| `Data/shadowRoot.yaml` | JS chains into shadow DOM (`${CCIDE_ShadowRoot}`) |
| `Data/path.yaml` | Paths/ports (`${CCIDE}`), e.g. `mac_application_path`, `mac_chrome_driver_path`, `remote_debugger_port: 7070` |
| `Data/...` | Test data (CHD files, LPZ, solutions, legacy zips) |
| `requirements.txt` | Python packages (no `rpaframework` since r94754) |
| `robot.toml` | RobotCode config |
| `.specify/memory/constitution.md` | Test-writing rules (local) |

Markdown files are ignored by the repo (except README), so Notes are local only.

## 3. Launch: Windows vs Mac

| | Windows (`Custom Launch CCIDE Application For Windows`) | Mac (`Launch CCIDE Application For MAC`) |
|---|---|---|
| Who starts the app | ChromeDriver (`binary_location`) | Robot (`Start Process`), ChromeDriver attaches |
| Debug port | Free port per run (`${CCIDE_DEBUG_PORT}`) | Fixed **7070** (`Data/path.yaml`) |
| Selenium option | `binary_location` + `--remote-debugging-port` | `debuggerAddress=127.0.0.1:7070` |
| Driver path | `C:\OMNI_SIMPLE\Driver\chromedriver.exe`, else `where chromedriver` | `/usr/local/bin/chromedriver` → `/opt/homebrew/bin/chromedriver` → `path.yaml mac_chrome_driver_path` → `chromedriver` on PATH (`Resolve MAC Chromedriver Path`) |
| Retries | `Wait Until Keyword Succeeds 3x 8s` | `${MAC_LAUNCH_ATTEMPTS}=3` |

Entry point: `Launch CCIDE Application` → `Enable Mac Compatibility` (mac_compat.py; no-op on Windows) → OS branch.

### Mac launch, step by step (r94770)
1. `Clean Up Crestron Process`, wait for processes to exit.
2. `Ensure CCIDE App Running For MAC`: if not running, `Start Process <app> --remote-debugging-port=7070 --js-flags=--single-threaded` (crash flag, §5), app log → `${OUTPUT DIR}/ccide_app_attempt<N>.log`.
3. Wait for port 7070 (`lsof`, 25 s) and DevTools `/json/version` (25 s).
4. `Wait For CCIDE Initialization On MAC` (`${MAC_APP_INIT_SECONDS}=60`, logs every 10 s: "App initializing... 10/60").
5. `Create Attached Webdriver For MAC` with `debuggerAddress` (retry 30 s). Console shows "resolved driver path: /usr/local/bin/chromedriver".
6. Switch to main window, accept the EULA if shown (`Scroll and Accept EULA`), wait up to 180 s for the start page (`OpenExistingSolution`).
7. If anything dies: `Save CCIDE Crash Report For MAC` copies `~/Library/Logs/DiagnosticReports/Crestron Construct*.ips` to `ccide_crash_attempt<N>.ips`, then retry. After 3 failures: "Crestron Construct did not reach the startup page in 3 launch attempts".

Windows-only helpers in the same file: `Ensure No CCIDE Instance Running` (tasklist/taskkill), `Make Webdriver Fail Fast`, `Webdriver Session Should Be Alive` (`Resources/Utils/driver_health.py`).

### Ports
| Port | Owner | Note |
|---|---|---|
| 7070 | App DevTools (Mac) | Setup job fails if still in use |
| random (e.g. 61604) | ChromeDriver's own HTTP server | "connection refused" on it = ChromeDriver died, not the app |
| `web_driver_port: 62642` in path.yaml | unused | |

## 4. Solutions folder

- Mac: `/Users/<user>/Documents/Crestron/Solutions/<SOLUTION_NAME>`; Windows: `%USERPROFILE%/Documents/Solutions`.
- `Custom Create SIMPLE Solution` creates in that folder. Fixed solution names per test (e.g. `CONSIM_5698`), and one name is shared by 2 tests (`CONSIM_3984`).
- Leftovers cause "Solution/Project already exists" → the Create dialog never closes. **Clear the folder before runs** (M5 job does it).
- `Remove Any Stale UI Project Folder` (r94694+) deletes `Documents/Solutions/*/<project>` (Windows path; finds nothing on Mac).
- A per-test random `ccide-xxxx` parent folder (`Create Isolated Solution Directory`) existed in our old local copy; **rejected by the user** (names hard to find). Not in SVN.

## 5. Crash flag (`--js-flags=--single-threaded`)

- **Problem:** Construct sometimes crashed ~1 s after start on Mac: `EXC_BAD_ACCESS / SIGBUS`, V8 `Heap::CreateFillerObjectAt` writing to a read-execute page on a background thread (Electron offset `0x17e33c8`). Intel build running under Rosetta.
- **Fix:** start Construct with `--js-flags=--single-threaded` (V8 background work on one thread). `--single-threaded-gc` alone still crashed.
- **Where:** `ApplicationLaunchSelenium.robot` → `Ensure CCIDE App Running For MAC`:
  ```robot
  ${js_flags}=    Get Variable Value    \${MAC_CCIDE_JS_FLAGS}    --single-threaded
  IF    len($js_flags) > 0
      Append To List    ${launch_args}    --js-flags\=${js_flags}
  ```
- **Default ON** (committed r94754). Turn off: `robot -v MAC_CCIDE_JS_FLAGS: ...`. The M5 job also passes `--variable MAC_CCIDE_JS_FLAGS:--single-threaded` (redundant, harmless).
- Proof: M5 runs #13/#15 → 0 crash failures; M3 same day without flag → 10 crash-type failures.
- Side effect (unproven): M5 ~27 % slower per test than M3 (could be the flag or hardware).
- Real fix belongs to the Construct team.

## 6. Python/JS utilities that matter

| File | What | Notes |
|---|---|---|
| `Resources/Utils/mac_compat.py` (arowth) | On Mac, replaces SeleniumLibrary `Press Keys` and `Open Context Menu`. Cmd+letter chords sent with `osascript` (needs Accessibility permission for the launching process; else warns and falls back). `CTRL+a` → Cmd+A. `COMMAND+a` on inputs = JS select. Closes leftover right-click menus before a new one and waits for the menu animation | Caused 19 failures (r94750–r94753); fixed r94769/r94770. `OMNI_MAC_COMPAT=1` enables the menu fix on Windows for testing |
| `Resources/Utils/LiveProgress.py` (ours, r94754) | Robot **listener**: writes `liveProgress.md` + console lines `[CCIDE PROGRESS] ...` with `TOTAL= COMPLETED= PASS= FAIL= ...` | Only active with `--listener Resources/Utils/LiveProgress.py`. Env: `LIVE_STATUS_PLAN`, `LIVE_STATUS_FILE`, `LIVE_STATUS_LABEL`, `LIVE_STATUS_FINAL_PHASE`. `JENKINS_NAME_TOKEN` rename feature unused. Cannot change pass/fail. Prints "Broken pipe" if Jenkins aborts the job (harmless) |
| `Resources/Utils/copy_build.py` | Finds newest apphost/ui/programming in a build folder (regex), copies with retries, writes `build_details.txt` | `--build_type`, `--all`, `--dest_dir`, `--clean_dest`, `--apphost_file/--ui_file/--programming_file` (**file name inside the mounted folder only on Mac**), `--build_path` |
| `Resources/Utils/native_dialog.py` | Windows native dialog handling (`Cancel Native Dialog`) | Since r94769 importable on Mac (keyword raises on Mac) |
| `Resources/Utils/driver_health.py` | `Webdriver Session Is Alive`, fail-fast urllib3 | |
| `Resources/Utils/keyboard_shortcuts.py`, `modifier_click.py`, `splitter_keywords.py`, `file_selector.py`, `user_folders.py`, `import_cleanup.py` | Helpers | |
| `Resources/Utils/*.js` | Drag-and-drop helpers | |

## 7. Tags and test selection

| Tag | Count (r94770) | Note |
|---|---|---|
| `regression` | 161 | Full run |
| `application_menu` | 4 | 3527, 3528, 3534, 5698 – quick smoke |
| `gui_extenders` | 5 | 4608, 4609, 4610, 4611, 4613 |
| `run1`..`run4` | 39/37/38/38 = 152 | **9 regression tests are in none** |
| `run5` | 0 | |
| `vm1` / `vm2` | 66 / 86 = 152 | Same gap |
| extra in M3 checkout | `Jenkins_Test.robot` "First Test" | |

Tag patterns work: `-i application_menuORgui_extenders`, `-s '*CONSIM_3977'`.

## 8. Commands

```sh
source /Users/admin/Downloads/CCIDE/.venv-rf6/bin/activate
cd <code folder>
python3 -m robot -i regression --outputdir Regression/Results Tests              # full
python3 -m robot -i application_menu --outputdir Regression/Results Tests         # 4-test smoke
python3 -m robot -s '*CONSIM_4611' --outputdir /tmp/out Tests                     # one test
python3 -m robot --dryrun -i regression --outputdir /tmp/dry --log NONE --report NONE Tests   # syntax only
python3 -m robot --listener Resources/Utils/LiveProgress.py -i regression --outputdir Regression/Results Tests
python3 -m robot.rebot --test "<name>" --output out.xml --log log.html --report report.html output.xml  # filter a report
```

Exit code = number of failed tests (0 = all pass, >250 = Robot error).

## 9. Robot / framework gotchas

- `stdout=PIPE` in `Run Process` is **not** a pipe in RF 6.0.1 – it creates a file named `PIPE` in the working dir (don't commit it). `stdout=NONE` creates `NONE`.
- `--loglevel DEBUG` puts base64 screenshots into output.xml (4.8 GB for a full run). Use default INFO.
- `Wait For Kendo Overlay To Clear` also dismisses toasts (can hide app error toasts).
- `Clean Up Crestron Process` uses `pkill -f chromedriver` → kills **every** ChromeDriver on the machine; don't run Terminal and Jenkins runs together.
- `Handle Close Confirmation Dialog On MAC` looks for a native dialog text with a typo; the real dialog is in-app.
- Selenium warning "chromedriver might not be compatible with chrome 158" on M3 refers to installed Google Chrome, not Construct – ignore.
- `Run Keyword And Ignore Error` around a step hides the real failure; the next step then fails (e.g. CONSIM_5698 "UI Project not visible" was really "Project already exists").
- Electron focus: shortcuts may not work right after closing a dialog (see `../05_Lessons_From_CONSIM_5828.md`).
- Kendo context menus: an open menu is not closed by the next right-click on Mac (mac_compat handles it).
- Stale element: Blazor re-renders fields after clearing/typing; re-find elements after such actions.
- Press Keys must click the field **once**, then send all keys (a second click cancels select-all / clears speed-key box).

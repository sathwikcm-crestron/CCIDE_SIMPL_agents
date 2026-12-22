# 05 – Problems found and how they were solved

Format: **Symptom → Cause → Fix → Status**. Search this file for the error text you see.
Dates are 2026. Older raw investigation logs: `../MAC_LAUNCH_AND_SILENT_INSTALLATION_FIXES.md`, `../09_Launch_Architecture_and_Mac_Findings.md`,
`../M5_Jenkins_Copilot_Handoff.md`, `../Mac_SSH_Batch38.md`.

---

## A. App launch and environment (Mac)

### A1. Construct crashes ~1 s after start (SIGBUS)
- **Symptom:** test fails at launch; macOS crash report `EXC_BAD_ACCESS / SIGBUS`; later code logs "Crestron Construct did not reach the startup page in 3 launch attempts"; `ccide_crash_attempt*.ips` in results; also "page crash", "invalid session id", "session deleted because of page crash".
- **Cause:** V8 in Electron 23.2.0 (`Heap::CreateFillerObjectAt`) writes to a read-execute memory page on a background thread; Intel build under Rosetta.
- **Fix:** start Construct with `--js-flags=--single-threaded` (default in `ApplicationLaunchSelenium.robot`, r94754). `--single-threaded-gc` alone did not help.
- **Status:** ✅ 0 crash failures on M5 (#13, #15). M3 without flag (25 Nov): 10 crash-type failures. Product team should fix V8/Electron.

### A2. ChromeDriver incompatible / attach fails
- **Symptom:** session creation fails, "chromedriver might not be compatible", connection refused on a random port.
- **Cause:** auto-selected ChromeDriver 155 vs embedded Chrome 110 (Oct); no driver at the configured paths.
- **Fix:** ChromeDriver 110.0.5481.77 at `/usr/local/bin/chromedriver` on each Mac (see `04_Mac_Machine_Setup.md`). Repo copy + `path.yaml` change were **not** committed (decision 27 Nov).
- **Status:** ✅ M5, M3. Check M1/M2/M4.

### A3. EULA overlay blocks first click (after fresh install)
- **Symptom:** first `CreateNewSolution` click intercepted after a silent install.
- **Cause:** launch reported ready before the EULA was handled.
- **Fix:** launch keywords detect and accept EULA (`Scroll and Accept EULA`) before readiness (Oct, now in SVN).
- **Status:** ✅

### A4. Debug port 7070 not ready / app not started (M2, Oct)
- **Symptom:** "CCIDE DevTools endpoint did not come up", 14 tests never saw port 7070.
- **Cause:** app slow/died/not started; app output was discarded.
- **Fix:** SVN launch now logs app output to `ccide_app_attempt<N>.log`, waits for init (60 s), retries 3×, saves crash reports.
- **Status:** ✅ improved (arowth, Oct–Nov).

### A5. Root-owned AppStorage → modules cannot be added
- **Symptom:** "Access … is denied", modules "(cm)" not added; 3 of 4 smoke tests failed (M5 run #27/#7, 17 Nov); 43 module failures on M2 (Oct).
- **Cause:** `sudo installer` runs package scripts with `USER=root`; scripts chown data to `$USER`.
- **Fix:** M5 setup keeps `USER/LOGNAME=admin` (sudoers `env_keep`), `chown -R admin AppStorage`, verifies owner.
- **Status:** ✅ M5. ⚠️ Old M1–M4 jobs don't have it (job change + sudoers rule per Mac).

### A6. Corrupt install / old build remnants
- **Cause:** old jobs install over the previous build, no uninstall.
- **Fix:** M5 setup uninstalls app + `/Library/Application Support/crestron-construct` first; warns if other copies exist (installer may update another copy).

### A7. Flags reset after reinstall
- **Symptom:** application menu missing; headless features off.
- **Cause:** installer restores default `appsettings.json`.
- **Fix:** setup step 8 sets `ShowApplicationMenu` = "true" (string) and `IsHeadlessRunEnabled` = true (bool), preserving JSON type.

### A8. macOS Documents permission prompt
- **Cause:** app is unsigned. **Fix:** allow once on first manual launch. Full Disk Access not needed.

### A9. `No module named robot` / wrong Python (M2, Oct)
- **Cause:** venv `python3` pointed at a changed `/usr/local/bin/python3`; Jenkins ran Python as x86_64 under Intel JDK.
- **Fix:** rebuild venv with an explicit interpreter; M5 job checks exact versions in `.venv-rf6`.

### A10. `RPA.Desktop` missing on Mac / `No keyword with name 'Type Text'`
- **Cause:** Windows-only `rpaframework`; imported in several files; 4611/4613 used RPA `Type Text` on Mac.
- **Fix:** r94751 (arowth) removed RPA imports from CompilationLogic/SolutionSaveAs/4852/3980; **r94754 (ours)** 4611/4613 Mac branch → `SeleniumLibrary.Input Text`, removed `Library RPA.Desktop`, removed `rpaframework` from requirements.
- **Status:** ✅ No RPA left (checked all .robot/.py/.txt/.toml).

### A11. `native_dialog.py` import error on Mac (`ctypes.WinDLL`)
- **Effect:** `SolutionSaveAs.robot` import fails → `Cancel Native Dialog` missing → SaveAs 6531/6532 fail in dry run.
- **Fix:** r94769 (arowth): Windows-only parts guarded; keyword raises on Mac. ✅

### A12. `%{USERPROFILE}` not found on Mac (4608, 4856)
- **Fix:** removed / OS-aware (arowth, r94752–r94769). ✅

### A13. Missing `Resources/Keywords/MakeSymbolComplete.robot` (3529, 3986)
- **Fix:** import removed (r94769). ✅

### A14. `mac_compat.py` broke Press Keys (19 new failures in run #15)
- **Symptom:** StaleElementReferenceException in Press Keys/Input Text; 5828 inline error not shown; 5829 Add Multiple Copies dialog not opened; 2281/3292/5834 Alt+S flows.
- **Cause:** r94750's replacement `press_keys` sent keys one at a time and **re-clicked the field before each key** (SeleniumLibrary clicks the locator first). `COMMAND+a` then `BACKSPACE` → second click cancels select-all (only 1 char deleted). `IL` then `CTRL+ENTER` → second click clears speed-key box. Real select-all + clear also re-rendered Blazor fields → stale element.
- **Evidence:** same Mac/build/code, `enable_mac_compatibility()` stubbed off vs on: 3977, 2281, 5828, 5829 PASS off / FAIL on. Screenshots: Find field still `aaaa|aaaa`; empty speed-key box.
- **Fix:** r94769 (COMMAND+a + BACKSPACE/DELETE → normal Press Keys), r94770 (no Cmd chord → one normal Press Keys call; with chords only first key clicks).
- **Status:** ✅ in code (simulation confirms one click). ⏳ Full rerun pending.

### A15. CONSIM_5698 "UI Project not visible"
- **Real cause:** `Run Keyword And Ignore Error  Custom Add UI Project` hid "Project already exists" (leftover `Solutions/CONSIM_5698/UI1` from 17 Oct) → Create dialog stuck.
- **Fix:** clear Solutions before the run (M5 job). (Random `ccide-xxxx` folders tried, rejected by user.) ✅

### A16. 4611 second CHD import fails (`//div[contains(@id,'p2')]` not visible)
- **Symptom:** after `COMMAND+a BACKSPACE` + `Input Text` for `EXT2.chd`, External Project field empty.
- **Likely cause:** mac_compat (A14); passed in runs #8/#9 with same steps. 4613 (same steps) passes. **Not proven.**
- **Status:** ⏳ check in next run.

---

## B. Jenkins / infrastructure

### B1. Agent disconnects mid-build (`ClosedChannelException`, "Connection was broken")
- **Cause:** Mac IP changed (Wi-Fi `en0` vs USB LAN `en7`).
- **Fix:** `launchctl kickstart -k gui/$(id -u)/com.crestron.jenkins-m5-agent`; kill orphan `copy_build.py`/`rsync`/`cp`; unmount share; rerun. Keep one network during runs.

### B2. Very slow build download (1–4 MB/min at times; normal 20–38 MB/min)
- **Cause:** share/network. Programming pkg ≈ 1 GB.
- **Fix:** if Construct is already installed, start M5_Robot_Trigger only; or rerun later. copy_build re-fetches partial files (size check).

### B3. Old job "rm … OmniMount: Permission denied" (M4 #173, 25 Nov)
- **Cause:** share left mounted; `rm -rf ~/OmniMount` deletes on read-only share.
- **Fix:** `umount ~/OmniMount` once. M5 job unmounts safely (trap on exit).

### B4. Results lost / FAILURE colour for normal failures (old jobs)
- **Cause:** no archive; robot rc = failed count.
- **Fix (M5):** archive `results/<N>/**`, JUnit xunit, map 1–250 → 99 = UNSTABLE.

### B5. Huge output.xml (4.8 GB) and log.html (1.2 GB)
- **Cause:** `--loglevel DEBUG` (base64 screenshots).
- **Fix:** removed from job; old reports can be slimmed with `rebot --loglevel INFO` (run #8 zip 15 MB).

### B6. SMB mount auth errors (Nov 5+)
- **Facts:** real account `CRESTRON\mercurytest14` inline in job; credential `CCIDE-M5-SMB` (admin) unused; `CRESTRON\admin` rejected (exit 77).
- **Fix:** keep inline line; rotate password and move to Jenkins credentials (open).

### B7. Two runs kill each other
- **Cause:** `pkill -f chromedriver` in cleanup kills all drivers. **Fix:** never run manual + Jenkins at the same time.

### B8. PR builds without UI
- See `03_Jenkins_Jobs.md` §4. ⏳ Not implemented.

### B9. `PIPE` file in repo root
- **Cause:** `stdout=PIPE` in RF 6.0.1 creates a file. **Fix:** ignore; never commit it.

---

## C. Test-specific (from run #8 analysis, 17 Nov; see `06_Run_History_and_Test_Status.md`)

| Tests | Cause | Owner |
|---|---|---|
| 3987, 5840, 4853 | UI change: selection/tree state not kept after reopen/add | Test fix (or product) |
| 5275, 5277, 6529 | Menu shows "Uncomment Device"; locator expects "Comment Out" | Test fix |
| 3295 | Show Modules From = SDK/User/Local | Test fix |
| 4380 | Properties Type now plain text (no `configurationTypeId` input) | Test fix |
| 6526, 6528 | Tree names include comments; "Extenders" not "GUI Extenders" | Test fix |
| 4619, 4622, 4623 | LG TV `15LA6R` missing in IR tree (present in irSpecs.json) | Check live |
| 5281, 5284 | **Product:** compile FATAL `LGCMCVT018 Unknown parameter type` on HZ2 keypad params | Report to Construct team |
| 6530 | **Product?** import created Unsupported folder, no notification | Check/report |
| 5282, 5283 | Compile check path ignored `ccide-xxxx` (old local code only) | n/a now |
| 6525, 6527 | Leftover imported solutions (`…_archive-1..-4`) rename new imports | Clear `~/Documents/Crestron/Crestron Construct/Solutions` too |
| 3525, 6535 | Stale element (timing) | Rerun |
| 6532 | Click intercepted by PropertyGrid | Test fix |
| 5281 | xpath `{project_name}` placeholder never filled (xpath.yaml ~1037) | Test fix |
| 3280 | Rename Signal Globally click intercepted (context-menu) | Check after mac_compat fix |
| 4607 | `S-13.2 : New Subsystem` not visible | Check |
| 6526 | Text colour rgba(219,26,26) vs rgba(0,0,0) | Check |

---

## D. Dashboard (see `08_Dashboard.md`)
- Empty dashboard → server read an empty 28 KB `robot_results.db` (wrong `-d` path creates a new empty DB). Copy the good DB back.
- `robotdashboardlistener` needs RF 7 → no-op on RF 6.0.1; use curl upload.
- Server returns HTTP 200 even on failure; check `"success":"1"`.
- Install script error "Missing robotdashboard.exe" → venv not active; pass `-Exe`.
- `[server]` extras required (fastapi-offline, uvicorn, python_multipart).

## E. Other Oct findings (M2)
- "Checking for unsaved changes failed. Allowing the solution to close." mid-test → app closes. Unexplained.
- `killall CrestronConstruct` matches nothing (real name has a space).
- Teardown closes Selenium before trying to save.
- After "Solution already exists" + OK, Create form stayed open (same as A15).

## F. Slow Mac runs + native arm64 PR build (tested 3 Dec, nothing in code changed)
- PR build 2.7076.59 is **native arm64** (`lipo -archs` → arm64), Electron 23.2.0 / Chrome 110 → chromedriver 110 still works. Installed per-user in `~/Applications`, not `/Applications` → code path (`Data/path.yaml` `mac_application_path`) does not find it. Tested by passing a copy of path.yaml with `-V` (command-line variables win). Flags `ShowApplicationMenu` (bin/appsettings.json) and `IsHeadlessRunEnabled` (bin/wwwroot/appsettings.json) were off in the PR install → switched on (backup in session files `arm-pr-flags-backup/`).
- Launch outside Robot: start page ready in 8–11 s, no crash with or without `--js-flags=--single-threaded` (flag adds ~1.5 s). 2280 and 4618 PASS with flag ON and OFF, same duration (431/431 s, 421/419 s) → **the crash flag is not the slowness**; on the native build it looks unnecessary (needs a full run without it to be sure).
- **Real slowness (M5 #16, 38.4 h)**: `Handle Close Confirmation Dialog On MAC` (Helpers.robot) runs osascript → System Events 8× with Sleep 300ms; asking System Events about process "Crestron Construct" when the app is NOT running takes **10.7 s** each (0.1 s when running) → ~67–73 s per call, called 4× per test (launch cleanup + teardown) → **13.6 h of 38.4 h**. Fixed 60 s `Wait For CCIDE Initialization On MAC` (app is ready in ~10 s) → 2.8 h. `Save CCIDE Before Close On MAC` ~23 s → 1.1 h. All `Sleep`s total 17.7 h.
- Per test (2280): 425 s total ≈ 268 s close-dialog + 60 s init wait + 23 s save + ~75 s real work.
- Fix ideas (not applied): skip the dialog loop when `pgrep` says the app is not running (or check `exists process` once); poll the DevTools endpoint / start page instead of a fixed 60 s; reduce fixed sleeps.

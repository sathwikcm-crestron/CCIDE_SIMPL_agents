# Knowledge base – CCIDE SIMPL automation (Mac M5, Jenkins, framework)

Start here. Everything learned while making the Mac (M5) Jenkins runs stable, Oct–Nov 2026.
Written so any new chat, person, or machine can pick up the work without the original conversation.

Files marked 🔒 hold internal details (servers, Jenkins, SVN, dashboard). They are **not in the repo**; ask the repo owner. The other old notes that are missing are not needed either.

## Files

| File | Read it when… |
|---|---|
| 🔒 01_Environment_and_Locations.md | You need a path, machine, URL, version, or folder |
| [02_Framework_How_It_Works.md](02_Framework_How_It_Works.md) | You touch launch code, mac_compat, LiveProgress, tags, or run tests by hand |
| 🔒 03_Jenkins_Jobs.md | You trigger/edit jobs (M5 and old M1–M4/VM jobs), PR builds, credentials |
| [04_Mac_Machine_Setup.md](04_Mac_Machine_Setup.md) | You prepare a Mac (chromedriver, sudoers, venv, permissions) |
| [05_Problems_and_Fixes.md](05_Problems_and_Fixes.md) | You see an error – search for its text |
| [06_Run_History_and_Test_Status.md](06_Run_History_and_Test_Status.md) | You compare results or need the known-failure list |
| 🔒 07_SVN_and_Code_Changes.md | You update, merge or commit code |
| 🔒 08_Dashboard.md | Dashboard server, uploads |
| [09_Working_Rules_and_Decisions.md](09_Working_Rules_and_Decisions.md) | Before doing anything – rules, decisions, open items |

Exact copies (to rebuild things on another machine):

| Folder | Content |
|---|---|
| `jenkins-jobs/M5_Clone_execute_shell.sh` | Execute-shell of M5_Clone (SMB line = placeholder) |
| `jenkins-jobs/M5_Robot_Trigger_execute_shell.sh` | Execute-shell of M5_Robot_Trigger |
| `mac-setup/ccide-construct-install` | sudoers rule for passwordless Construct install |
| `dashboard-config/` | `settings.json`, `messages.txt`, `run-dashboard.ps1`, `install-dashboard-service.ps1` |

## 60-second summary

- **Code**: Robot Framework 6.0.1 + SeleniumLibrary 6.2.0 drive Crestron Construct (Electron, Chrome 110). One test per file under `Tests/`. SVN trunk `CCIDE_SIMPL` (latest r94770, 30 Nov).
- **Mac launch**: Robot starts the app with `--remote-debugging-port=7070 --js-flags=--single-threaded`, ChromeDriver 110 (`/usr/local/bin`) attaches.
- **M5 Jenkins**: `M5_Clone` (download → uninstall → install as admin → fix AppStorage owner → flags) → `M5_Robot_Trigger` (clear Solutions → run with live progress → upload to dashboard). Code from `/Users/admin/Omni_Codebase/CCIDE_SIMPL_latest`.
- **Biggest problems solved**: V8 launch crash (flag), root-owned AppStorage (install as admin + chown), leftover solutions (clear folder), wrong chromedriver (install 110), RPA on Mac (removed), mac_compat re-click bug (arowth fixed r94769/r94770), agent drops on IP change, DEBUG log size.
- **Latest full run (#15, r94754)**: 98/161 pass; 19 regressions were caused by mac_compat (now fixed); 44 long-standing failures listed in 06.
- **Rules**: don't touch this workspace without approval; plan → "go"; no secrets; prove causes.

## Older notes (still useful, partly out of date)

| Note | Content |
|---|---|
| `../00_Infra_Jenkins_Setup.md` | Jenkins concepts + original setup design |
| `../01_Intro_BigPicture.md` … `../07_Robot_CLI_Config_Reporting.md` | Learning series (how app opens, folder structure, Robot basics, CONSIM-5828 lessons, automation from scratch, CLI/reporting) |
| `../09_Launch_Architecture_and_Mac_Findings.md` | Launch architecture + M2 Mac findings (Oct) |
| `../MAC_LAUNCH_AND_SILENT_INSTALLATION_FIXES.md` | Oct investigation log: driver 155→110, EULA, installer user context |
| `../M5_Jenkins_Copilot_Handoff.md`, `../M5_Jenkins_Quick_Guide.md`, `../LOCAL_CHANGES_AND_JENKINS_TWO_JOB_PLAN.md` | Oct M5 job history (superseded by 03) |
| `../Dashboard-Handoff.md` | Dashboard operating guide |
| `../Mac_Chromedriver_Setup.md` | Chromedriver install steps |
| `../11_Toml_Dashboard_LiveStatus_Copilot_Brief.md` | robot.toml / live status design |
| `../xpath-audit-2026-10-13.md` | Locator audit |
| `../CCE.md`, `../Time and Space.md` | Other project notes |

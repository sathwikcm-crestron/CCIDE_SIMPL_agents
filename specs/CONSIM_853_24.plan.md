# CONSIM_853_24 – Project persistence and serialization lifecycle across application relaunch

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_24 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-3, N-4, N-11, B2-15, **B4-5** new. Decisions: stand-ins, analog = comment only, Make Complete before compile, ≤ 5 s per action.

| Field | Value |
|---|---|
| Title | Project Persistence & Serialization Lifecycle Across Application Relaunch |
| Control system | CP4N |
| Solution | AGT_853_24 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayIOPersistenceRelaunch_CONSIM_853_24.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))` (stand-in Motorized Screen); DOOR_SENSOR=`Generic digital input (Digital Input Control)` (stand-in); analog = comment; prefix `WestWing_` for all. Excel "Slot-03 Relays / Relay n" = `Slot-05: Relays` › `Port-0n: `; "Slot-04 Versiport n" = `Slot-04: I/O Ports` › `Port-0n: ` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_24, Third-Party | – | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Select Device Library Source ThirdParty |
| S1 | Setup: double-click FIREPLACE (Hardware: CP4N selected), prefix `WestWing_` | Relay 1 | `Port-01: (Generic) Fireplace (1 Maintained Relay)`, `S-1 : Generic Relay Control (x1) (cm)`, A1 `WestWing__A1` | Yes | device_on_port | Add IO Relay Device Via Double Click |
| S2 | Setup: SCREEN, `WestWing_` | Relay 2–3 | `Port-02: (Generic) Relay-Controlled Screen …` + `Port-03: BLOCKED`, `S-2 : Generic Relay Control (x2) (cm)`, A2/A3 `WestWing__A2/_A3` | Yes | device_on_port, `blocked` port id | same |
| S3 | Setup: DOOR_SENSOR, `WestWing_` | Versiport 1 | `Slot-04` › `Port-01: (Generic) Generic digital input (Digital Input Control)`, `S-3 : dig_input_x1_v1.1 (cm)`, i1 `WestWing__i1`, pu-disable1 `WestWing__pu-disable1` | Yes | device_on_port parent=`Slot-04: I/O Ports` | same |
| S4 | Setup: analog device on Versiport 2 | – | `# Not possible on CP4N (analog devices rejected)` – toast "Unable to add device: AI-Port. Program has no available locations of type: Fixed" | comment | – | – |
| 1 | Launch | opens | (already open) | Yes | – | – |
| 2 | Save (Ctrl/Cmd+S) | status-bar confirmation | Toolbar Save → title `Crestron Construct - AGT_853_24*` → no `*` in 0.54 s. **No status bar / toast message exists** | Yes (title) | `tool_bar` save button (`.toolbar-save`) | Save Program Via Toolbar, Title Should Not Show Unsaved Mark |
| 3 | File › Close Solution | start page | no save prompt; "Solutions Quick Links" start dialog, MRU row `mru-file-AGT_853_24` on top, `#OpenExistingSolution` present; title `Crestron Construct` | Yes | `menu.File.file_link`, `menu.File.file_hover.close_solution`, `#OpenExistingSolution` | existing close-solution keyword (Solution.robot) |
| 4 | Exit app, process gone | clean exit | Not run (would end the Playwright session). Robot: `Close All Browsers` (stops Construct); optional `pgrep` via Process | Yes (Robot only, unverified) | – | Close All Browsers |
| 5 | Relaunch, open from Recent | no warnings | (same session) click `//div[@id='mru-file-AGT_853_24']` → opened in 2.65 s, no dialog, no toast. Relaunch in Robot = `Launch CCIDE Application` again (start page shows the same MRU dialog) | Yes | existing `open_recent_solution_name` (`//div[@id='mru-file-{solution_name}']`) | Launch CCIDE Application, Click Element MRU, Wait `Hardware: CP4N` |
| 6 | Expand Relays + I/O | devices on ports, prefix kept | Hardware tree collapsed after open (expand needed); Programming expanded; Relays/I/O symbols re-opened automatically. Ports S1–S3 identical; A1–A3 `WestWing__A1/_A2/_A3`, i1 `WestWing__i1`, pu-disable1 kept ✓ | Yes | device_on_port, symbol_join | Expand Hardware Tree, Device Should Be On Port, Join Should Show Signal |
| 7 | Modules kept and bound | present | `S-1`, `S-2`, `S-3` present, `*!*` kept on S-1/S-2 ✓ | Yes | programming_children | Programming Module Count Should Be 3 |
| 8 | Compile | 0 errors | Make Complete S-1, S-2 (S-3 disabled = complete) → toolbar Build 1.58 s → "NOTICE (LGCMCVT100) Compile was successful.", "SimplModules: 3" ✓ | Yes | `tool_bar_build_button`, `io_relay.build_success` | Make All Modules Complete, Compile And Verify Success |

## New locators
- None new (MRU id verified: `mru-file-AGT_853_24`). Start dialog title text "Solutions Quick Links".

## New keywords
- `Relaunch CCIDE And Open Recent Solution    ${name}` = Close All Browsers + Launch CCIDE Application + click `open_recent_solution_name` + wait `Hardware: CP4N`.
- `Snapshot Relay IO State` (list of port rows + join texts) to compare before/after (optional).

## Mismatches / possible bugs
- No "saved" status message (Excel step 2) – use the title `*` (text → app).
- Excel slot names (Slot-03 Relays, Versiports) ≠ app (Slot-05 Relays, Slot-04 I/O Ports).
- Analog part not possible on CP4N (comment).
- Relaunch with a new process not walked (Playwright session cannot restart the app) – first Robot run must confirm.

**Verdict:** Automatable **Yes** | save/close/MRU reopen/compare/compile all verified; relaunch via Close All Browsers + Launch (unverified but standard) | covered: MRU reopen in SolutionTest_CONSIM_2195 (generic) | effort M

## Test Scenarios

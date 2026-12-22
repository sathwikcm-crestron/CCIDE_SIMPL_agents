# CONSIM_853_17 – Performance & UI responsiveness: single and multi Relay/IO operations under empty and 16-device load

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_17 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-2, N-7, N-8, N-9, B2-1, B2-2, B2-8, B2-17, **B3-1, B3-2, B3-12, B3-13, B3-15, B3-17**. Assert rule as in 853_03. Timings = `Date.now()` around click → wait (Playwright); Decision: each timed action ≤ 5 s. Analog steps = comment only.

| Field | Value |
|---|---|
| Title | Performance & UI responsiveness – single and multi Relay/IO operations under empty and 16-device load |
| Control system | CP4N |
| Solution | AGT_853_17 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayIOPerformance16Devices_CONSIM_853_17.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)`; MOTORIZED_SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))`; DOOR_SENSOR=`Generic digital input (Digital Input Control)`; TEMP_SENSOR=`Generic analog input (Analog Input Control)` (comment/negative only) |

## Steps
| # | Step | Expected (Excel) | Observed in app (time) | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, CP4N, Third-Party | listed, Default icons | OK; icons `hardware_port.svg` (N-1) | Yes | existing | Launch…, Select Device Library Source ThirdParty |
| 3 | FIREPLACE over Relays Port-01 | green | `can-drop` ✓ | Yes | empty_port_row parent=`Slot-05: Relays` port=01 | Drag Hover Start |
| 4 | Move over Ethernet, COM | red both | `Slot-02: Ethernet Devices`=`cant-drop`, `Slot-03: COM Ports`=`cant-drop` ✓ | Yes | row_drop_target | Drag Hover Across Rows |
| 5 | Release on Ethernet | nothing | no dialog, no toast, no device ✓ | Yes | `io_relay.open_dialog` | Drag Hover Drop |
| 6 | Double-click FIREPLACE, CANCEL | no device, no module | dialog closes in 0.12 s, **but `Port-01` device + `S-1` module are added** (N-2) → FAIL (finding). Cleanup: tree focus + Undo ×1 (cancelled add = 1 step) removes it ✓ | Yes | `io_relay.default_prefix_dialog_cancel` | Run Keyword And Continue On Failure; Undo Via Toolbar |
| 7 | Drop FIREPLACE on Port-01, prefix `Perf_`, OK | signals `Perf_` | device ✓ (drop → OK → closed 1.23 s). **Module Relay_State was `Generic_Relay_Control_(x1)_(cm)_A1`, not `Perf__A1`** in this run (fill + immediate OK). Not reproduced elsewhere (`Stress_` step 12 and 853_15/19/20 worked) → **unconfirmed (B3-17)**; Robot: verify input value = `Perf_` before OK, then assert `Perf__A1` | Yes | symbol_join join=Relay_State | Handle Default Logic Prefix Dialog prefix=Perf_ |
| 8 | Undo (Cmd/Ctrl+Z) | device + module gone in one step | keys don't reach app (Playwright) → toolbar. 1st Undo keeps device/module; 2nd removes them (2.38 s for both) → Excel single step FAIL (B2-8) | Yes | `tool_bar.tool_bar_undo_button` | Undo Via Toolbar |
| 9 | Double-click FIREPLACE, OK | Relay 1 | selection after undo = `Slot-05: Relays` → Port-01, 1.26 s ✓ | Yes | device_on_port | timing |
| 10 | Drag GARAGE_DOOR onto Relays header, OK | Relay 2 | `can-drop` → Port-02, 1.12 s ✓ | Yes | row_drop_target row_id=`Slot-05: Relays` | Drop IO Relay Device On Target |
| 11 | Double-click FIREPLACE ×5 | Relays 3–7 | ✓ 1.09–1.30 s each | Yes | – | FOR loop |
| 12 | Double-click FIREPLACE, prefix `Stress_` | Relay 8, signals `Stress_` | Port-08 1.47 s; Relay_State=`Stress__A8`, Relays A8=`Stress__A8` ✓ | Yes | symbol_join | – |
| 13 | Double-click DOOR_SENSOR ×8 | Versiports 1–8, 16 devices | I/O Port-01..08, 1.16–1.28 s each; 16 devices / 16 modules ✓ | Yes | device_on_port parent=`Slot-04: I/O Ports` | Device Count Should Be 16 |
| 14 | GARAGE_DOOR over used Port-04, release | red, rejected | `cant-drop`; nothing added, no toast ✓ | Yes | `io_relay.occupied_port_drop_target` | Drag Hover Start/Drop |
| 15 | TEMP_SENSOR over full I/O header | red, rejected | `cant-drop`, nothing added – **comment only** (analog never accepted on CP4N) | Comment | – | `# Not possible on CP4N (analog devices rejected)` |
| 16 | GARAGE_DOOR over COM and Relays header | red both, rejected | `cant-drop` both; drop on Relays header → toast "Unable to add Relay, no available addresses under Relays", nothing added ✓ | Yes | `io_relay.toast_with_text` | Close All Notifications |
| 17 | Double-click FIREPLACE (17th) | dialog "No available IO slots…" | toast after 0.34 s: selected row = I/O Port-08 device → "Unable to add device: Relay. Program has no available locations of type: Fixed" (B3-2; app text) | Yes | toast_with_text | Toast Should Show |
| 18 | Dismiss | closes, 16 devices | close 0.92 s; 16 modules ✓ | Yes | `signals.cancel_popup` | – |
| 19 | Select I/O Port-08 device, DELETE | removed | dialog "Delete Device: Port-08: (Generic) Generic digital input (Digital Input Control)?" → YES → `Port-08: ` 0.74 s, 15 modules ✓ | Yes | `delete_device_dialog.*` | Delete Hardware Device Via Key (wait ~1 s before YES, verify, retry – B3-13) |
| 20 | Undo | restored | 1 click (delete = 1 step) 0.55 s ✓ | Yes | undo button | Undo Via Toolbar |
| 21 | Redo (Ctrl+Y / Cmd+Shift+Z) | removed again | toolbar Redo 0.51 s ✓ | Yes | redo button | Redo Via Toolbar |
| 22 | Double-click DOOR_SENSOR, CANCEL | nothing added | closes 0.13 s, **device added on Port-08** (N-2) → FAIL; cleanup Undo ×1 | Yes | – | Continue On Failure |
| 23 | Double-click DOOR_SENSOR, OK | Port-08, 16 devices | ✓ 1.24 s. **But the new module got `dig_input_1`=`dig_input_x1_v1.1_(cm)_o1_F`, `{{pu-disable}}`=`…_o1`** because I/O i8/pu-disable8 still hold the deleted device's signals (B2-2 → B3-12) | Yes | symbol_join | – |
| 24 | Delete FIREPLACE Port-01 and GARAGE Port-02 | both empty, 3–8 used | ✓ both `Port-0N: `, 14 modules. 2 of 7 YES clicks in this session closed the dialog **without deleting** (retry worked) – B3-13 | Yes | delete_device_dialog | Delete Hardware Device Via Key + retry |
| 25 | Drag MOTORIZED_SCREEN → Port-01, OK | spans 1–2, one module | `can-drop` → `Port-01: (Generic) Relay-Controlled Screen …` + `Port-02: BLOCKED`, one x2 module ✓; **no prefix dialog** (Relays A1/A2 still hold orphans → no empty join, B2-1/B2-2) → handle the dialog as optional | Yes | blocked_port_row | Handle Default Logic Prefix Dialog If Shown (NEW) |
| 26 | Right-click › Delete screen | both ports free | menu `//*[@id='Delete']` → same Delete dialog → YES → Port-01, Port-02 empty, module removed (0.61 s) ✓ | Yes | `solution_explorer.hardware.right_click.delete_enabled` | – |
| 27 | Double-click FIREPLACE ×2 | Relays 1, 2 | Port-01, Port-02 (1.26 s each), no prefix dialog (same reason) ✓; 16 devices | Yes | – | Handle Default Logic Prefix Dialog If Shown |
| 28 | Compile | 0 errors | Make Complete all, Build 1.81 s → **Build failed:** `ERROR: Signal "dig_input_x1_v1.1_(cm)_i8" must be specifically declared as Digital, Analog, or Serial …` + `FATAL (LGCMCVT140) Error creating signal table for main program …` → FAIL (bug candidate B3-12) | Yes | `build_output.console_output_build_with_errors`, `io_relay.build_success` | Make All Modules Complete, Compile And Verify Success |

## New locators
- as 853_13 (`occupied_port_drop_target`, `open_dialog`, `toast_with_text`) and 853_14 (`blocked_port_row`).

## New keywords
- `Measure Action Seconds` / `Elapsed Should Be Within` (≤ 5 s).
- `Handle Default Logic Prefix Dialog If Shown` (wait 2 s, OK if visible – dialog is skipped when no empty join).
- `Delete Hardware Device Via Key` with verify + 1 retry (B3-13).
- `Drag Hover Across Rows`, `Device Count Should Be`, `Module Count Should Be`, `Make All Modules Complete`.

## Mismatches / possible bugs
- CANCEL still adds the device (steps 6, 22) – N-2 finding.
- Undo of an add needs 2 clicks (step 8) – B2-8.
- **B3-12 bug candidate:** delete → undo → redo → (cancel+undo) → re-add on I/O Port-08 leaves orphan `…_i8` and writes the new device's signals onto **output** joins `o1_F`/`o1`; compile then fails FATAL LGCMCVT140 (step 28).
- **B3-13:** Delete Device YES sometimes closes the dialog without deleting.
- B3-17 (unconfirmed): `Perf_` prefix ignored once after a cancelled add + undo.
- Excel message texts / dialog (17) → app toasts; Ctrl/Cmd keys and F12 → toolbar.
- All measured actions 0.12–2.4 s (≤ 5 s met).

**Verdict:** Automatable **Yes** (analog step 15 comment only; expected FAIL at 6, 8, 22, 28, maybe 7 = findings) | all 28 steps walked live with timings | existing coverage: none | effort L

## Test Scenarios

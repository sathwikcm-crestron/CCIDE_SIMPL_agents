# CONSIM_853_25 – Full deletion lifecycle for Digital and Analog IO devices

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_25 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-4, N-10, B2-1, B2-2, B3-12, **B4-6, B4-8** new.

| Field | Value |
|---|---|
| Title | Full Deletion Lifecycle for Digital and Analog IO Devices |
| Control system | CP4N |
| Solution | AGT_853_25 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/IODeviceDeleteLifecycle_CONSIM_853_25.robot |
| Test data | DOOR_SENSOR=`Generic digital input (Digital Input Control)` (stand-in), prefix `Door_`; OCC_SENSOR=`GLS-ODT-C-NS (GLS Occupancy Sensor)` (Occupancy Sensor › Crestron › Io, real third-party IO device), prefix `Occ_`; analog = comment |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_25, Third-Party | – | OK | Yes | existing | Launch, Custom Create SIMPLE Solution, Select Device Library Source |
| S1 | Setup: DOOR_SENSOR on Versiport 1, `Door_` | – | `Slot-04` › `Port-01: (Generic) Generic digital input (Digital Input Control)`, `S-1 : dig_input_x1_v1.1 (cm)`; I/O symbol i1=`Door__i1`, pu-disable1=`Door__pu-disable1` | Yes | device_on_port parent=`Slot-04: I/O Ports` | Add IO Relay Device Via Double Click |
| S2 | Setup: 0-10V light sensor on Versiport 2, `Light_` | – | `# Not possible on CP4N (analog devices rejected)` (toast "Unable to add device: AI-Port. Program has no available locations of type: Fixed") | comment | – | – |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | Right-click Door Sensor › Delete | removed, V1 empty | menu `//*[@id='Delete']` → "Delete Device" / "Delete Device: Port-01: (Generic) Generic digital input (Digital Input Control)?" YES → `Port-01: ` (0.95 s incl. wait) ✓ | Yes | `solution_explorer.hardware.right_click.delete_enabled`, delete dialog YES | Delete Hardware Device (retry once, B3-13), Port Should Be Empty port_type=`${EMPTY}` |
| 3 | Delete analog device on V2 | removed | comment (not possible) | comment | – | – |
| 4 | Programming: modules removed | both removed | `S-1` gone, Programming has no children ✓ | Yes | programming_children | Programming Module Count Should Be 0 |
| 5 | Slot-04 symbol: di1 / an_in2 cleared | cleared | **Not cleared:** i1=`Door__i1`, pu-disable1=`Door__pu-disable1` stay (class `route-status-error-cell`) ✗ (B2-2). App join names are i1/pu-disable1 (no di/an joins) | Yes (check fails = finding) | `symbol_join` symbol=`I/O Ports` join=i1 / pu-disable1 (scroll: joins virtualised) | Open Slot Symbol Detail View, Join Should Be Empty (Run Keyword And Continue On Failure) |
| 6 | Drag Occupancy Sensor onto V1 | green, prefix dialog | `can-drop` ✓; drop → dialog 0.77 s, default `dig_input_dry_contact_x1 (cm)`; `Port-01: Crestron GLS-ODT-C-NS (GLS Occupancy Sensor)` + `S-1 : dig_input_dry_contact_x1 (cm)` ✓. Signals go to **i2 / pu-disable2** (`Occ__i2`, `Occ__pu-disable2`) because i1 is still taken (B2-1) | Yes | `empty_port_row` parent=`Slot-04: I/O Ports` port=01 + `/div[@data-ridetype='Simpl.Base.ProjectItem']`; device_on_port device=`Crestron GLS-ODT-C-NS (GLS Occupancy Sensor)` | Drop IO Relay Device On Target, Target Border Should Be can-drop |
| 7 | Drag Temperature Sensor onto V2 | drops | comment – analog rejected (`cant-drop`) | comment | – | – |
| 8 | Compile | 0 errors | Make Complete disabled (complete). Build **fails**: `ERROR: Signal "Door__i1" must be specifically declared as Digital, Analog, or Serial …` + `FATAL (LGCMCVT140) Error creating signal table for main program …` ✗ | Yes (fails = finding) | `build_output.console_output_build_with_errors`, `io_relay.build_success` | Compile And Verify Success (expected fail) |

## New locators
- `io_relay.device_on_port` with a non-Generic manufacturer: `{device}` = `Crestron GLS-ODT-C-NS (GLS Occupancy Sensor)`.

## New keywords
- `IO Join Should Be Empty` (scroll the virtualised I/O symbol until the join is rendered) – or extend `Join Should Be Empty` with scrolling.

## Mismatches / possible bugs
- **Bug (B2-2/B4-8):** deleting an IO device leaves its signals on the I/O symbol (i1, pu-disable1); the next device gets i2 (join ≠ port) and the program **no longer compiles** (ERROR + FATAL LGCMCVT140 on the orphan `Door__i1`). Simplest repro of B3-12.
- Excel join names `di1` / `an_in2` do not exist (app: i1, pu-disable1, o1, MinChange1).
- "Occupancy Sensor" is a Crestron GLS model in the Third-Party library (manufacturer "Crestron" in the port id).
- Analog steps 3 and 7: comment only (Decision).

**Verdict:** Automatable **Yes** (digital part; analog = comment) | expected FAIL at steps 5 and 8 = product bug | covered: none | effort M

## Test Scenarios

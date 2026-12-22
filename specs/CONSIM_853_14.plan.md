# CONSIM_853_14 – Performance & integrity: multi-card expansion (CEN-IO-RY-104), symbol routing, default icons and 16-device compile

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_14 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-3, N-4, N-6, B2-1, B2-6, **B3-1, B3-14, B3-15** (`specs/CONSIM_853_shared.md`). Assert rule as in 853_03. Timings measured with `Date.now()` around click → wait (Playwright, Intel/Rosetta); Decision: each timed action ≤ 5 s → use `Get Time` before/after + `Should Be True  ${elapsed} <= 5`.

| Field | Value |
|---|---|
| Title | Performance & integrity – multi-card expansion (CEN-IO-RY-104), symbol routing, default icons and 16-device compile |
| Control system | CP4N |
| Solution | AGT_853_14 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/MultiCardRelayIO16DeviceCompile_CONSIM_853_14.robot |
| Test data | CARD=`CEN-IO-RY-104` (row `IP-ID-A5: CEN-IO-RY-104`); FIREPLACE=`Fireplace (1 Maintained Relay)`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)`; MOTORIZED_SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))`; DOOR_SENSOR=`Generic digital input (Digital Input Control)`; TEMP_SENSOR (analog) = comment only |

## Steps
| # | Step | Expected (Excel) | Observed in app (time) | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1 | Launch, CP4N | opens | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 2 | Crestron source, double-click CEN-IO-RY-104 | under Ethernet, Relay 1–4 | `Slot-02: Ethernet Devices` › `IP-ID-A5: CEN-IO-RY-104` with `Port-01..04: ` (Crestron switch 0.67 s; double-click → card row 0.85 s) ✓ | Yes | `io_relay.card_row_by_name` | Get Library Device XPath … Crestron, Safe Double Click Element |
| 3 | Relays slot symbol | 8 joins empty | Excel "right-click › symbol" → app: double-click the slot row (N-6). Symbol `Relays` 16 joins (A1..A8 + `_F`), all empty, open 1.23 s ✓ | Yes | `io_relay.symbol_title` symbol=`Relays`; `symbol_join` | Open Slot Symbol Detail View |
| 4 | Card symbol | 4 joins empty | `CEN-IO-RY-104`, 8 joins (A1..A4 + `_F`) empty, open 1.26 s ✓ | Yes | symbol_title=`CEN-IO-RY-104` | Open Slot Symbol Detail View |
| 5 | Third-Party | 6 devices listed | switch 0.42 s; Fireplace + stand-ins listed, no Temperature Sensor (N-1) | Yes | `devices.third_library` | Select Device Library Source |
| 6 | Drag FIREPLACE → card Port-01, OK | appears, no freeze, Default icon | `can-drop`; dialog ~0.75 s after drop; OK → row ~0.6 s; icon `hardware_port.svg` ✓ | Yes | empty_port_row parent=`IP-ID-A5: CEN-IO-RY-104` port=01 | Drop IO Relay Device On Target + timing |
| 7 | Card symbol | A1 = Fireplace signal, A2–A4 empty | A1=`Generic_Relay_Control_(x1)_(cm)_A1`, A2–A4 empty ✓ | Yes | symbol_join join=A1 | Symbol Join Should Be |
| 8 | Double-click DOOR_SENSOR, then TEMP_SENSOR, OK | Versiport 1 / 2 | Door sensor → `Slot-04` `Port-01: (Generic) Generic digital input …` ✓ (dialog appears 0.5–0.9 s after the double-click – wait for it, B3-14). Analog: toast "Unable to add device: AI-Port. Program has no available locations of type: Fixed" (0.38 s), no dialog → **comment only** `# Not possible on CP4N (analog devices rejected)` | Yes / comment | device_on_port parent=`Slot-04: I/O Ports` | Handle Default Logic Prefix Dialog |
| 9 | Drag MOTORIZED_SCREEN → CP4N Relays Port-01, OK | Relay 1+2, one module | `Port-01: (Generic) Relay-Controlled Screen …` + `Port-02: BLOCKED`, one `Generic Relay Control (x2) (cm)` module (drop→dialog 0.75 s, OK→row 0.71 s) ✓ | Yes | empty_port_row parent=`Slot-05: Relays`; `Port-02: BLOCKED` | Drop IO Relay Device On Target |
| 10 | Drag FIREPLACE → card Port-04, OK; open card symbol | Relay 4 join = new signal, 2/3 empty | row ✓ (0.77 s / 0.57 s). **Card A2 = `Generic_Relay_Control_(x1)_(cm)_A2`, A4 empty** (first empty join, B2-1) → Excel FAIL (finding) | Yes | symbol_join join=A4 / A2 | Run Keyword And Continue On Failure |
| 11 | Click `Slot-05: Relays`, double-click FIREPLACE ×6, OK | CP4N Relays 3–8 | Port-03..08 ✓, each 1.39–1.52 s (double-click → closed) | Yes | device_on_port | Select Tree Row + FOR loop |
| 12 | Drag GARAGE_DOOR onto card node ×2, OK | card Relay 2, 3; card full | card node with free ports = `can-drop`; → card Port-02, Port-03 (1.19 / 1.37 s) ✓ | Yes | row_drop_target row_id=`IP-ID-A5: CEN-IO-RY-104` | Drop IO Relay Device On Target |
| 13–14 | Double-click DOOR_SENSOR ×2 | Versiport 3, 4; 15/16 devices | → I/O Port-02, Port-03 (no analog device on Port-02), 1.49–1.55 s each. Total **14 devices** (Excel 16: Temperature impossible, screen counted as 2) | Yes | device_on_port | Device Count Should Be 14 (comment why) |
| 15 | Crestron source | no latency | 0.69 s ✓ | Yes | `devices.crestron` | timing |
| 16 | Third-Party | re-renders | 0.42 s ✓ | Yes | `devices.third_library` | timing |
| 17 | Expand tree, icons | Default icon on all | 14 device rows `./icons/hardware_port.svg` + `Port-02: BLOCKED` `./icons/blocked.svg` ✓ (app icon) | Yes | `io_relay.hardware_row_port_icon` | Hardware Device Should Show Hardware Port Icon |
| 18 | Card symbol | 4 joins hold signals | A1..A4 all filled ✓ – but mapping: A1=card P1, **A2=card P4**, A3/A4=card P2/P3 (join ≠ port, B2-1). Assert "4 joins filled" passes; per-port mapping fails | Yes | symbol_join A1..A4 | Symbol Join Should Not Be Empty |
| 19 | Relays symbol | 8 joins; 1&2 = screen | A1/A2=`Generic_Relay_Control_(x2)_(cm)_A1/_A2`, A3..A8=`…(x1)…_A3.._A8` ✓ (1.61 s) | Yes | symbol_join | – |
| 20 | I/O symbol | di1/di3/di4 door, an_in2 temp | no di/an joins (N-6): **i1..i3** = `dig_input_x1_v1.1_(cm)_i1.._i3`, pu-disable1..3 ✓; scroll `div[id^='DefaultSymbol']` to render; analog part = comment | Yes | symbol_join join=i1 … | Scroll Symbol Until Join Visible (NEW) |
| 21 | Programming: modules | 16, no incomplete | **14** modules; 22 `Incomplete` marks before Make Complete (Decision → Make Complete first, then 0) | Yes | programming_children | Module Count Should Be 14 |
| 22 | Compile | 0 errors | Make Complete 11 modules (~0.4 s each; dig_input disabled), Build 1.66 s → "Compile was successful.", "SimplModules: 14" ✓ | Yes | build_success | Make All Modules Complete, Compile And Verify Success |

## New locators
- `io_relay.empty_port_row` (N-12), `io_relay.blocked_port_row`: `//div[@id='{parent}']/ancestor::li[1]//div[contains(@class,'project-workspace-item') and @id='Port-{port}: BLOCKED']`.
- I/O symbol joins: `symbol_join` symbol=`I/O Ports` join=`i1` (virtualised → scroll).

## New keywords
- `Measure Action Seconds` (Get Time epoch before/after, return elapsed) + `Elapsed Should Be Within  ${t}  5`.
- `Scroll Symbol Until Join Visible` (Execute Javascript `scrollTop` on `div[id^='DefaultSymbol']`).
- `Device Count Should Be` (count `Port-` rows containing `(Generic)`).

## Mismatches / possible bugs
- **B2-1 (bug candidate):** card Port-04 device drives card **A2**; Garage on P2/P3 drive A3/A4 (steps 10, 18).
- Count 14 vs Excel 16 (analog sensor rejected on CP4N; 2-relay screen is one device). Excel "di/an" joins do not exist (i/o/pu-disable).
- Excel "right-click › Symbol Detail" → double-click; F12 → toolbar Build; Make Complete needed.
- All measured actions ≤ 1.7 s (≤ 5 s decision met).

**Verdict:** Automatable **Yes** (expected FAIL at step 10 and the per-port check of step 18 = B2-1; analog parts comment only) | all 22 steps verified live with timings | existing coverage: 853_09/10 (card placement) partly | effort L

## Test Scenarios

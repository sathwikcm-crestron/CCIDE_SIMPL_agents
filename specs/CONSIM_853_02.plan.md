# CONSIM_853_02 – Verify drag borders and drop rules for Relay, Digital IO and Analog IO devices

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_02 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-x). The border is read via the simulated drag from `Resources/Utils/draghover.js` (N-7, works).

| Field | Value |
|---|---|
| Title | Verify drag borders and drop rules for Relay, Digital IO and Analog IO devices |
| Control system | CP4N |
| Solution | AGT_853_02 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayIODragBordersAndDropRules_CONSIM_853_02.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; DOOR_SENSOR (stand-in)=`Generic digital input (Digital Input Control)`; TEMP_SENSOR (stand-in)=`Generic analog input (Analog Input Control)`; GARAGE_DOOR (stand-in)=`Generic relay-controlled device (One LOW-Voltage Relay)`; optional 3rd IO device=`Motion Detector (Dry Contact (Closes on motion))` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, CP4N program | Opens | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 3 | Third-Party | Fireplace, Door Sensor… listed | Fireplace yes; Door Sensor / Temperature Sensor / Garage Door **missing** → stand-ins | Yes | `devices.device_spec_by_name_xpath_literal` | Get Library Device XPath … ThirdParty |
| 4 | Fireplace over Relay 1 (hold) | green | `can-drop` on `Slot-05 › Port-01: ` inner div (the border is on the target row, not on the name) | Yes | `io_relay.port_drop_target` parent=`Slot-05: Relays` port=01 port_type=`` + `io_relay.drop_target_with_state` state=can-drop | Start Drag Of IO Relay Device Over Target, Target Border Should Be |
| 5 | Release, OK | Relay 1 | Dialog; `Port-01: (Generic) Fireplace (1 Maintained Relay)` | Yes | `io_relay.device_on_port` | Drop Dragged Item, Handle Default Logic Prefix Dialog, Device Should Be On Port |
| 6 | Door Sensor over Versiport 1 | green | Stand-in over `Slot-04 › Port-01: ` = `can-drop` | Yes | port_drop_target parent=`Slot-04: I/O Ports` | same |
| 7 | Release, OK | Versiport 1 | Dialog (default `dig_input_x1_v1.1 (cm)`); `Port-01: (Generic) Generic digital input (Digital Input Control)` | Yes | device_on_port parent=`Slot-04: I/O Ports` | same |
| 8 | Drop Temperature Sensor on Versiport 2 | Prefix dialog | **FAIL: analog stand-in = `cant-drop`, the drop is rejected, no dialog, no toast** (N-4: CP4N I/O Ports take no analog devices; double-click gives the toast "…AI-Port… type: Fixed") | Yes (as negative) | port_drop_target port=02 | Target Border Should Be cant-drop, Port Should Be Empty |
| 9 | OK | Versiport 2 | NOT POSSIBLE. Alternative used live: Motion Detector → Port-02 `can-drop`, added | Partial | – | – |
| 10 | Garage Door over occupied Relay 1 | red | `cant-drop` on `Port-01: (Generic) Fireplace …` | Yes | `io_relay.row_drop_target` row_id=`Port-01: (Generic) Fireplace (1 Maintained Relay)` (scope to Slot-05) | Target Border Should Be |
| 11 | Release | nothing added, Fireplace stays | Nothing added, no message | Yes | device_on_port | Drop Dragged Item, Device Should Be On Port |
| 12 | Over project root | red | **No border**: `//div[@data-rideid='AGT_853_02 SIMPL Program']` keeps only `summary-container` | Yes (assert no can-drop/cant-drop) | `io_relay.project_root_drop_target` | NEW Target Should Have No Border |
| 13 | Over processor | red | `cant-drop` on `Hardware: CP4N` (via DragHoverMoveTo) | Yes | row_drop_target row_id=`Hardware: CP4N` | Move Drag To Target, Target Border Should Be |
| 14 | Release on processor | nothing added, 3 devices | Nothing added. 3 devices **only with the Motion Detector alternative**, otherwise 2 | Yes | – | Drop Dragged Item, Occupied Port Count Should Be (per slot) |
| 15 | Expand Programming | 3 modules | `S-1 : Generic Relay Control (x1) (cm)`, `S-2 : dig_input_x1_v1.1 (cm)`, `S-3 : Motion Detector v1.1.1 (cm)` (needs expand first) | Yes | `io_relay.programming_children` | Programming Module Count Should Be (must expand Programming) |
| 16 | Over Ethernet | red | `cant-drop` on `Slot-02: Ethernet Devices` | Yes | row_drop_target row_id=`Slot-02: Ethernet Devices` | Start Drag …, Target Border Should Be |
| 17 | Release | Ethernet unchanged | Slot-02 still has 0 children, no dialog, no toast | Yes | `//div[@id='Slot-02: Ethernet Devices']/ancestor::li[1]//ul//div[contains(@class,'project-workspace-item')]` count 0 | Drop Dragged Item |

## New locators
- `io_relay.ethernet_children`: `//div[@id='Slot-02: Ethernet Devices']/ancestor::li[1]//ul//div[contains(@class,'project-workspace-item')]`
- `io_relay.programming_row`: `//div[@id='Programming' and contains(@class,'project-workspace-item')]` (plain `//div[@id='Programming']` matches 2 elements)

## New keywords
- Target Should Have No Border (neither can-drop nor cant-drop on the target) – IORelayDevices.robot.
- Programming Module Count Should Be: expand the Programming row first.

## Mismatches / questions
- M-dev: Door Sensor / Temperature Sensor / Garage Door not in the SDK (stand-ins).
- **M-analog (new):** an analog-input device cannot go on a CP4N I/O port (`cant-drop`, toast type "Fixed"). Steps 8–9 cannot pass on CP4N. Is a different control system or device needed?
- M4 (kept): the root node shows no red border.
- M3: "Versiport" in Excel = Slot-04 I/O Ports `Port-0N` in the app.

**Verdict:** Automatable **Partial** | 15 of 17 steps OK with stand-ins. Steps 8–9 (analog) are impossible on CP4N, and step 12 (root border) differs | existing coverage: none | effort M

## Test Scenarios

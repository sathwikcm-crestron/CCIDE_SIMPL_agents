# CONSIM_853_12 – Negative: Library source isolation, invalid node drag borders, cross-slot rejections

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_12 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-x). The borders were read with the draghover.js event sequence (N-7).

| Field | Value |
|---|---|
| Title | Negative – Library Source Isolation, Invalid Node Drag Borders and Cross-Slot Type Rejections |
| Control system | CP4N |
| Solution | AGT_853_12 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayIOSourceIsolationNegative_CONSIM_853_12.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; DOOR_SENSOR (stand-in)=`Generic digital input (Digital Input Control)`; TEMP_SENSOR (stand-in)=`Generic analog input (Analog Input Control)`; + the other names from N-1 |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1 | Launch + CP4N program | Opens | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 2 | Crestron source | none of the 6 | 0 rows for each name | Yes | `devices.crestron`, `io_relay.library_device_any` | Device Should Not Be Listed In Library |
| 3 | Third-Party | 6 listed, Default icon | Listed only with stand-ins (2 exact). Icon **hardware_port.svg** for all | Yes | Get Library Device XPath; `img[@src='./icons/hardware_port.svg']` | Device Should Be Listed In Library (fix icon) |
| 4 | Toggle 3× | consistent | Crestron 40 rows / Third-Party 13 type folders (Relay+Io chips) every time, no errors. "No lag" is not measurable | Yes | `devices.crestron` / `devices.third_library`; `#Devices [role=tree] > li[role=treeitem]` | FOR loop + NEW Third-Party Folder Count Should Be |
| 5 | Fireplace over root | red | **No border** (root `div.summary-container` gets no class) | Yes (assert no class) | `io_relay.project_root_drop_target` | Start Drag Of IO Relay Device Over Target, NEW Target Should Have No Border |
| 6 | Move to processor | red | `cant-drop` on `Hardware: CP4N` | Yes | `io_relay.row_drop_target` row_id=`Hardware: CP4N` | Move Drag To Target, Target Border Should Be |
| 7 | Move to COM slot | red | `cant-drop` on `Slot-03: COM Ports`. The processor class is removed on leave | Yes | row_id=`Slot-03: COM Ports` | same |
| 8 | Move to Ethernet, release | red; nothing added; 0 modules | `cant-drop`; drop adds nothing, no dialog/toast; Programming has no children | Yes | row_id=`Slot-02: Ethernet Devices`; `io_relay.programming_children` (expand first) | Drop Dragged Item, Programming Module Count Should Be 0 |
| 9 | Fireplace over Slot-04 Versiport 1, release | red; rejected; port empty | `cant-drop` on `Slot-04 › Port-01: `; nothing added; still `Port-01: ` | Yes | `io_relay.port_drop_target` parent=`Slot-04: I/O Ports` port=01 port_type=`` | Start Drag…, Drop Dragged Item, Port Should Be Empty (port_type empty) |
| 10 | Door Sensor over "Slot-03" Relay 1, release | rejected; Relay 1 empty | On **Slot-05** Relay Port-01 (Slot-03 = COM): `cant-drop`, nothing added | Yes | parent=`Slot-05: Relays` port=01 | same |
| 11 | Temperature Sensor over Relay 1, release | rejected | `cant-drop`, nothing added (note: analog is rejected everywhere on CP4N, N-4) | Yes | same | same |
| 12 | Double-click Door Sensor, OK | Versiport 1; Relay 1 empty; 1 module | Dialog `dig_input_x1_v1.1 (cm)`; `Slot-04 › Port-01: (Generic) Generic digital input (Digital Input Control)`; Slot-05 `Port-01: ` empty; Programming = 1 (`S-1 : dig_input_x1_v1.1 (cm)`, complete, no `*!*`) | Yes | device_on_port, empty_port_row, programming_children | Add IO Relay Device Via Double Click, Device Should Be On Port, Port Should Be Empty, Programming Module Count Should Be |

## New locators
- `io_relay.empty_port_row` (see 853_01), `io_relay.programming_row` (see 853_02).
- `io_relay.library_type_folders`: `//div[@id='Devices']//ul[@role='tree']/li[@role='treeitem']`

## New keywords
- Target Should Have No Border; Third-Party Folder Count Should Be – IORelayDevices.robot.

## Mismatches / questions
- M-dev: 4 of 6 devices are stand-ins.
- M4 (kept): no red border on the root node (step 5).
- M6 (kept): Excel "Slot-03 → Relay 1". On CP4N Slot-03 = COM, Relays = Slot-05.
- M-icon: hardware_port.svg, not "Default Device icon" (step 3).
- Step 11 proves little: analog devices are rejected on every CP4N target, not only on relays.

**Verdict:** Automatable **Yes** (with stand-in names; step 5 asserts "no border" pending an answer on M4) | all 12 steps verified live | existing coverage: none | effort M

## Test Scenarios

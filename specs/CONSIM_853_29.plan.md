# CONSIM_853_29 – Double-click IO device when all Versiports are fully occupied

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_29 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-8, B3-2, B3-18, **B4-11** new.

| Field | Value |
|---|---|
| Title | Double-Click IO Device When All Versiports Are Fully Occupied |
| Control system | CP4N |
| Solution | AGT_853_29 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/IODeviceNoFreeVersiport_CONSIM_853_29.robot |
| Test data | DOOR_SENSOR=`Generic digital input (Digital Input Control)` (stand-in) ×8, default prefix; 9th device DOOR_SENSOR (+ optional `Motion Detector (Dry Contact (Closes on motion))`); Temperature Sensor = analog → comment |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_29, Third-Party | – | OK | Yes | existing | – |
| S1 | Setup: double-click DOOR_SENSOR ×8 (Hardware: CP4N selected), OK | V1–V8 used | `Slot-04` Port-01..08 = `(Generic) Generic digital input (Digital Input Control)`, `S-1..S-8 : dig_input_x1_v1.1 (cm)`; each double-click → OK 1.18–1.79 s | Yes | device_on_port | FOR loop Add IO Relay Device Via Double Click |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | All 8 ports occupied | 8 devices | ✓ no `Port-0N: ` under Slot-04 | Yes | `io_relay.occupied_ports` parent=`Slot-04: I/O Ports` | Occupied Port Count Should Be 8 |
| 3 | Double-click IO device | not added, dialog "No available IO slots are available for this device" | No prefix dialog, no device. **Closable toast** (k-notification) in ~0.35 s; text depends on the selected row and device: `Slot-04: I/O Ports` selected → **"Unable to add Versatile-Port, no available addresses under I/O Ports"**; device row or `Hardware: CP4N` selected → "Unable to add device: Versatile-Port. Program has no available locations of type: IO"; Motion Detector with Slot-04 selected → "Unable to add DigIn-Port, no available addresses under I/O Ports". Temperature Sensor (analog) → comment. Robot: select `Slot-04: I/O Ports` first, expect the first text | Yes | `io_relay.toast_with_text` text=`${TOAST_NO_IO_ADDR}` | Select Tree Row, Add IO Relay Device Via Double Click prefix_dialog=${False}, Toast Should Show |
| 4 | OK / dismiss | closes, nothing changed | toast closed with `.k-notification-close-action`; 8 modules, ports unchanged ✓ | Yes | `signals.cancel_popup` | Close All Notifications, Programming Module Count Should Be 8 |
| 5 | Compile | 0 errors | dig_input modules already complete (Make Complete disabled); Build 1.43 s → "Compile was successful.", "SimplModules: 8" ✓ | Yes | build_success | Make All Modules Complete (skips disabled), Compile And Verify Success |

## New locators / variables
- `${TOAST_NO_IO_ADDR}` = `Unable to add Versatile-Port, no available addresses under I/O Ports`; `${TOAST_NO_IO_FIXED}` = `Unable to add device: Versatile-Port. Program has no available locations of type: IO`; `${TOAST_NO_DIGIN_ADDR}` = `Unable to add DigIn-Port, no available addresses under I/O Ports`.
- Reuse `io_relay.toast_with_text` (853_13 plan).

## New keywords
- None beyond 853_13 (`Toast Should Show`, `Select Tree Row`).

## Mismatches / possible bugs
- Excel dialog text does not exist – app uses a toast; text follows the selected tree row and the device's port type (Versatile-Port vs DigIn-Port) – inconsistent wording (UX bug candidate, same as B3-2).
- Temperature Sensor (analog) part: comment.

**Verdict:** Automatable **Yes** | verified live, expected PASS with app texts | covered: none (relay variant in 853_13) | effort S

## Test Scenarios

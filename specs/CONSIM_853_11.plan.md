# CONSIM_853_11 – Verify the Third-Party list shows Relay and IO devices with the Default Device icon

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_11 (fresh, CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-x).

| Field | Value |
|---|---|
| Title | Verify the Third-Party list shows Relay and IO devices with the Default Device icon |
| Control system | CP4N |
| Solution | AGT_853_11 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/ThirdPartyRelayIODefaultIcon_CONSIM_853_11.robot |
| Test data | the 6 names from N-1 (2 exact: `Fireplace (1 Maintained Relay)`, `Motion Detector (Dry Contact (Closes on motion))`; 4 stand-ins) |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, CP4N | Opens | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 3 | Crestron source | Crestron devices listed, no Fireplace | OK: 40 grid rows; each of the 6 names = 0 rows | Yes | `devices.crestron`, `devices.search_box`, `io_relay.library_device_any` | Device Should Not Be Listed In Library |
| 4 | Third-Party | all 6 listed | **2 of 6 exact** (Fireplace (1 Maintained Relay), Motion Detector). Garage Door, Motorized Screen, Door Sensor, Temperature Sensor: 0 hits | Yes (fails on the missing names unless stand-ins are approved) | `devices.device_spec_by_name_xpath_literal` | Get Library Device XPath … ThirdParty |
| 5 | Icons | Default Device icon | **All Relay/IO entries show `./icons/hardware_port.svg`**, not `default_device.svg` | Yes (`img/@src`) | `//span[contains(@id,'DeviceSpec: ') and normalize-space(.)={name}]/preceding-sibling::img[@src='./icons/hardware_port.svg']` | Library Device Should Show Default Icon → fix to hardware_port.svg |
| 6 | Drag Fireplace → Relay 1 | Prefix dialog | `can-drop`; dialog, default `Generic Relay Control (x1) (cm)` | Yes | `io_relay.port_drop_target` parent=`Slot-05: Relays` port=01 port_type=`` | Drop IO Relay Device On Target |
| 7 | OK | Relay 1 + Default icon | `Port-01: (Generic) Fireplace (1 Maintained Relay)`, row icon **hardware_port.svg** | Yes | `io_relay.device_on_port`; NEW `hardware_row_port_icon` | Device Should Be On Port; Hardware Device Should Show Default Icon → fix |
| 8 | Double-click Motion Detector | Prefix dialog | Dialog, default `Motion Detector v1.1.1 (cm)` | Yes | `io_relay.default_prefix_dialog_title` | Add IO Relay Device Via Double Click |
| 9 | OK | Versiport 1 + icon | `Slot-04 › Port-01: (Generic) Motion Detector (Dry Contact (Closes on motion))`, hardware_port.svg | Yes | device_on_port parent=`Slot-04: I/O Ports` | same |
| 10 | Double-click Temperature Sensor | Prefix dialog | **FAIL: analog stand-in → no dialog, toast "Unable to add device: AI-Port. Program has no available locations of type: Fixed"** | Yes (as negative) | `io_relay.no_slot_toast` {text}=`AI-Port` | No Slot Toast Should Be Shown |
| 11 | OK | Versiport 2 + icon | NOT POSSIBLE (I/O Port-02 stays `Port-02: `) | No | – | – |
| 12 | Drag Motorized Screen → Relay 2, OK | Relay 2 and 3 | Stand-in `can-drop` on `Port-02: `; dialog `Generic Relay Control (x2) (cm)`; **`Port-02: (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))` + `Port-03: BLOCKED`** | Yes | device_on_port + NEW `io_relay.blocked_port` | Drop IO Relay Device On Target, NEW Device Should Occupy Ports |
| 13 | Icons on Relay 2 and 3 | both Default icon | Port-02 hardware_port.svg, **Port-03 `./icons/blocked.svg`** | Yes | row `//img/@src` | NEW Hardware Row Icon Should Be |
| 14 | Crestron again | 6 not listed | 0 rows each | Yes | as step 3 | Device Should Not Be Listed In Library |

## New locators
- `io_relay.hardware_row_port_icon`: `//div[contains(@class,'project-workspace-item') and @id='{row_id}']//img[@src='./icons/hardware_port.svg']`
- `io_relay.hardware_row_icon`: `//div[contains(@class,'project-workspace-item') and @id='{row_id}']//img[@src='{src}']`
- `io_relay.library_port_device_icon`: `//span[contains(@id,'DeviceSpec: ') and normalize-space(.)={name}]/preceding-sibling::img[@src='./icons/hardware_port.svg']`
- `io_relay.blocked_port` (see 853_01)

## New keywords
- Hardware Row Icon Should Be (row_id, src); rework of the "…Default Icon" keywords to the hardware_port icon.

## Mismatches / questions
- **M-icon (new, main point of this case):** the app uses `hardware_port.svg` for every Relay/IO device (library + tree) and `blocked.svg` for the second port of a 2-relay device. The Excel says "Default Device icon". Which is right?
- M-dev: 4 of 6 devices missing (stand-ins).
- M-analog: Temperature Sensor (analog) cannot be added to CP4N (N-4).
- Note: steps 3/14 pass for real now (the devices exist under Third-Party only).

**Verdict:** Automatable **Partial** | everything is checkable via `img/@src`, but the expected icon contradicts the app and the analog step is impossible on CP4N | existing coverage: none (CONSIM_4618 = IR only) | effort S–M

## Test Scenarios

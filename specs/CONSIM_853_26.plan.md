# CONSIM_853_26 – Analog IO module signal routing to the Versiport analog join

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_26 (created as CP4, then overwritten as PRO4).** Replaces the 2.7076 plan. Shared facts: N-4, B2-16, **B4-7** new.

| Field | Value |
|---|---|
| Title | Analog IO Module Signal Routing to Versiport Analog Join |
| Control system | CP4N (Excel) – CP4 and PRO4 also checked |
| Solution | AGT_853_26 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/AnalogIOVersiportRouting_CONSIM_853_26.robot |
| Test data | Analog devices in the library: `Generic analog input (Analog Input Control)`, `Photocell (Analog Voltage)` (no "Analog Photo Sensor") |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1 | Launch, CP4N | opens | OK | Yes | existing | – |
| 2 | Find 1-port analog device | listed, draggable | `Generic analog input (Analog Input Control)` and `Photocell (Analog Voltage)` listed (`draggable=True`, hardware_port.svg) ✓ | Yes | Get Library Device XPath | Device Should Be Listed In Library |
| 3 | Drag onto Versiport 1 | green, prefix prompt | CP4N: `cant-drop` on I/O port/slot, drop adds nothing (N-4). **CP4**: double-click → toast "Unable to add device: AI-Port. Program has no available locations of type: Fixed". **PRO4** (`Slot-07: PRO4 I/O Ports`, Port-01..08): same toast for both analog devices; hover over PRO4 I/O Port-01 = `cant-drop` | No | – | – |
| 4 | Prefix `Photo_`, OK | assigned, module | not reachable | No | – | – |
| 5 | Slot-04 symbol an_in1 | routed | not reachable; CP4N I/O symbol has no `an_in` joins (o, pu-disable, MinChange, i) | No | – | – |
| 6 | di1 empty | empty | not reachable | No | – | – |
| 7 | Compile | 0 errors | not reachable | No | – | – |

## New locators / keywords
- None.

## Mismatches / possible bugs
- No control system tried (CP4N, CP4, PRO4) accepts analog-input third-party devices on its I/O ports ("no available locations of type: Fixed"). Either analog IO is not supported for on-board Versiports in this SDK (500.009.000), or the AI-Port mapping is missing – **ask product owner**; possible product gap vs Excel.
- MC4 / card-based analog inputs were not tried (MC4 has no on-board I/O ports in our tests).

**Verdict:** Automatable **No** | analog IO devices rejected on CP4N/CP4/PRO4 – whole case blocked | covered: none | effort – (S only to add a negative "analog rejected" check, already covered by 853 N-4 cases)

## Test Scenarios

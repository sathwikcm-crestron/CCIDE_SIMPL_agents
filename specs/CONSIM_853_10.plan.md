# CONSIM_853_10 – Negative: Verify the CEN-IO-RY-104 refuses IO devices and refuses drops when full

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_10 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-3, N-7, B2-1, B2-5, B2-6). Stand-ins DOOR_SENSOR, GARAGE_DOOR, MOTORIZED_SCREEN (N-1). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Negative – Verify the CEN-IO-RY-104 refuses IO devices and refuses drops when full |
| Control system | CP4N |
| Solution | AGT_853_10 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/CenIoRy104RejectsIOAndFull_CONSIM_853_10.robot |
| Test data | CARD row `IP-ID-A5: CEN-IO-RY-104`; FIREPLACE=`Fireplace (1 Maintained Relay)`; DOOR_SENSOR=`Generic digital input (Digital Input Control)`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)`; MOTORIZED_SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–4 | Launch, CP4N, Crestron › CEN-IO-RY-104, Third-Party | card with Relay 1–4 | `IP-ID-A5: CEN-IO-RY-104`, `Port-01..04: ` ✓ | Yes | `io_relay.card_row_by_name` | as 853_09 |
| 5 | Drag Door Sensor over card Relay 1 | red border | `cant-drop` ✓ (also `cant-drop` on the card node) | Yes | port_drop_target parent=`IP-ID-A5: CEN-IO-RY-104` port=01 port_type=`` | Start Drag Of IO Relay Device Over Target, Target Border Should Be cant-drop |
| 6 | Release | nothing, Relay 1 empty | no dialog, no toast, nothing ✓ | Yes | port_row | Drop Dragged Item, Port Should Be Empty |
| 7 | Open card symbol | 4 joins, no signals | `CEN-IO-RY-104`: A1..A4 (+_F) all empty ✓ | Yes | symbol_title `CEN-IO-RY-104`; NEW symbol_input_joins (count 4) | Open Slot Symbol Detail View, Symbol Should Have No Signals, Symbol Input Join Count Should Be 4 |
| 8 | Drag Fireplace → card Relay 4 | Prefix dialog | `can-drop`, dialog ✓ | Yes | port_drop_target port=04 | Drop IO Relay Device On Target |
| 9 | OK, time | ≤ 1 s | `Port-04: (Generic) Fireplace (1 Maintained Relay)` immediately (device already in tree when the dialog shows). Use ≤ 5 s | Yes | device_on_port parent=card port=04 | Get Time + check |
| 10 | Open card symbol | **A4** holds the signal, still 4 joins | **A1=`Generic_Relay_Control_(x1)_(cm)_A1`, A4 empty** (first empty join, B2-1); 4 joins ✓ | Yes – A4 check FAILS (possible bug B2-1) | symbol_join join=A4 | Join Should Show Signal (fails), Symbol Input Join Count Should Be 4 |
| 11 | Drag Fireplace onto the card node ×3, OK each | Relay 1, 2, 3 filled | card node `can-drop`, dialog each, ports 01, 02, 03 ✓; A2..A4 get `…_A2.._A4` | Yes | row_drop_target row_id=`IP-ID-A5: CEN-IO-RY-104` | FOR Drop IO Relay Device On Target |
| 12 | Drag Garage Door over the full card node | red border | `cant-drop` ✓ (occupied card port also `cant-drop`) | Yes | row_drop_target card | Start Drag…, Target Border Should Be cant-drop |
| 13 | Release | nothing added, 4 Fireplaces | nothing added ✓, but a toast **"Unable to add Relay, no available addresses under CEN-IO-RY-104"** appears (B2-6) | Yes | `io_relay.no_slot_toast` text=`no available addresses under CEN-IO-RY-104`; occupied_ports parent=card = 4 | Drop Dragged Item, Occupied Port Count Should Be 4, No Slot Toast Should Be Shown, Close All Toasts |
| 14 | DELETE Fireplace card Relay 2 | only Relay 2 free | Dialog "Delete Device: Port-02: (Generic) Fireplace (1 Maintained Relay)?" YES → card `Port-02: ` ✓ (A2 keeps its signal, B2-2) | Yes | delete_device_dialog.* | Delete Hardware Device |
| 15 | Drag Screen over card Relay 2 | **red** border (Relay 3 used) | **`can-drop` (green)** (B2-5) | Yes – Excel check FAILS (possible bug) | port_drop_target parent=card port=02 | Target Border Should Be cant-drop (fails) |
| 16 | Release | nothing, Relay 2 empty | no dialog; toast "Unable to add Relay, no available addresses under CEN-IO-RY-104"; `Port-02: ` ✓ | Yes | port_row; no_slot_toast | Drop Dragged Item, Port Should Be Empty |

## New locators
- `io_relay.symbol_input_joins` (853_07); toast text `no available addresses under CEN-IO-RY-104` via `io_relay.no_slot_toast`.

## New keywords
- Symbol Input Join Count Should Be; Close All Toasts.

## Mismatches / possible bugs
- **B2-1:** Fireplace on card Relay 4 drives card join A1 (step 10 fails).
- **B2-5:** green border for the 2-relay screen over a single free card port (step 15 fails); refused only on drop with a toast.
- B2-6: full card node is `cant-drop` but the drop still runs and shows a toast (harmless; Excel says only "no device added").
- M12: "within 1 second" → ≤ 5 s.

**Verdict:** Automatable **Yes** (expected FAIL at 10 and 15 = findings) | all 16 steps verified live | existing coverage: none | effort M

## Test Scenarios

# CONSIM_853_21 – Interaction: Verify Duplicate Device Programming copies Relay devices between CEN-IO-RY-104 cards

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_21 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-3, B2-1, B2-6, **B3-10, B3-16** (`specs/CONSIM_853_shared.md`). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Interaction – Verify Duplicate Device Programming copies Relay devices between CEN-IO-RY-104 cards |
| Control system | CP4N |
| Solution | AGT_853_21 |
| Proposed file | Tests/Duplicate_Device_Programming/DuplicateDeviceProgrammingRelay_CONSIM_853_21.robot |
| Test data | A=`IP-ID-A5: CEN-IO-RY-104` (1st added), B=`IP-ID-03: CEN-IO-RY-104`, C=`IP-ID-04: CEN-IO-RY-104`, DIGIN=`IP-ID-05: CEN-IO-DIGIN-104` (tree sorts 03, 04, 05, A5 – read ids after each add, do not hard-code); FIREPLACE, GARAGE_DOOR (stand-in), MOTORIZED_SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, CP4N | opens | OK | Yes | existing | Launch…, Custom Create SIMPLE Solution |
| 3 | Crestron: CEN-IO-RY-104 ×3, CEN-IO-DIGIN-104 ×1 | A, B, C + DIGIN under Ethernet | `IP-ID-A5`, `IP-ID-03`, `IP-ID-04` CEN-IO-RY-104 + `IP-ID-05: CEN-IO-DIGIN-104`, no dialogs ✓ | Yes | `io_relay.card_row_by_name` (returns several → index / ids) | Get Library Device XPath … Crestron, Safe Double Click Element |
| 4 | Third-Party, FIREPLACE → A Relay 1, OK | on A Port-01 + module | `can-drop` ✓, `S-1` | Yes | empty_port_row parent=A port=01 | Drop IO Relay Device On Target |
| 5 | GARAGE_DOOR → A Relay 2, OK | on A Port-02 | ✓ `S-2` | Yes | port=02 | – |
| 6 | MOTORIZED_SCREEN → C Relay 3, OK | C Relay 3+4 | `Port-03: (Generic) Relay-Controlled Screen …` + `Port-04: BLOCKED`, `S-3 : Generic Relay Control (x2) (cm)` ✓ | Yes | parent=C port=03 | – |
| 7 | Select A, Ctrl/Cmd+C | copied | toolbar Copy enabled on A (Cut disabled) → copied ✓ | Yes | `tool_bar.tool_bar_copy_button` | – |
| 8 | Right-click DIGIN | DDP disabled | Duplicate Device Programming **disabled** (Paste Programming disabled) ✓ | Yes | `solution_explorer.programming.duplicate_device_programming_disabled` | Verify Duplicate Device Programming Availability available=False |
| 9 | Right-click B › DDP | naming dialog | DDP enabled; **no YES/NO confirmation for an empty target** – the naming dialog opens directly: title `div[data-rideid='duplicate-device-dlg-title']` "Duplicate Device Programming", Add Signal Prefix / Add Signal Suffix / Replace string in signal name (all unchecked, textboxes disabled), OK `#duplicate-device-OkButton`, CANCEL ✓. Existing `Open Duplicate Device Programming For Target` waits for the confirmation buttons → fails here | Yes | `device_duplicate_programming_dialog.add_signal_prefix_checkbox`, `naming_ok_button` | NEW `Open Duplicate Device Programming Naming Dialog` (confirmation optional) |
| 10 | OK | B shows Fireplace R1, Garage R2 | dialog closes 0.16 s; **B ports stay empty**; only B card symbol A1/A2 get A's signals (`Generic_Relay_Control_(x1)_(cm)_A1/_A2`, same names) → FAIL (finding) | Yes | device_on_port parent=B | Continue On Failure |
| 11 | Programming | 2 new modules for B | still `S-1..S-3` (no new modules) → FAIL | Yes | `io_relay.programming_children` | Module Count Should Be 5 (Excel) |
| 12 | Right-click C › DDP | warning lists Motorized Screen | generic confirmation "The selected Target device already has programming and/or children devices. Proceeding with this operation will result in deletion of existing programming and child devices. Do you wish to proceed?" **YES / NO**, **no device list** (existing `removal_list` not shown) → list check FAIL | Yes | `device_duplicate_programming_dialog.confirmation_yes_button` (correct) | Continue On Failure for list |
| 13 | Proceed (YES) | naming dialog | ✓ | Yes | – | – |
| 14 | OK | C: Fireplace R1, Garage R2, no screen | C card symbol A1/A2 = A's signals, **screen still on Port-03 + Port-04 BLOCKED, no Fireplace/Garage** → FAIL (bug candidate: warning says child devices are deleted) | Yes | device_on_port parent=C | Continue On Failure |
| 15 | Programming | no screen module for C | `S-3 : Generic Relay Control (x2) (cm)` still listed → FAIL | Yes | module row id | – |
| 16 | C symbol | Relay 3/4 joins empty | A3/A4 empty ✓ (the screen's signals had been on A1/A2 by B2-1 and were overwritten) | Yes | symbol_join symbol=`CEN-IO-RY-104` (close all symbols first – A/B/C share the title) | Open Slot Symbol Detail View |
| 17 | Expand A | unchanged | Fireplace Port-01, Garage Port-02 ✓ | Yes | device_on_port parent=A | – |
| 18 | A symbol | original signals | A1/A2 = `Generic_Relay_Control_(x1)_(cm)_A1/_A2` ✓ | Yes | symbol_join | – |

## New locators
- `device_duplicate_programming_dialog.naming_title`: `//div[@data-rideid='duplicate-device-dlg-title' and normalize-space(.)='Duplicate Device Programming']`
- Card symbols all have title `CEN-IO-RY-104` → always `tool_bar_close_all_symbol_button` before opening one.

## New keywords
- `Open Duplicate Device Programming Naming Dialog` (right-click › DDP; click YES only if the confirmation appears; wait for `#duplicate-device-OkButton`).
- `Card Port Devices Should Be` (parent, list of port/device).

## Mismatches / possible bugs
- **DDP does not duplicate third-party relay child devices/modules** – only card join signals (steps 10, 11, 14).
- **Warning promises deletion of child devices, but the Motorized Screen and its module remain** (14, 15); warning has no device list (12).
- No confirmation for an empty target (existing keyword assumes one).
- Console: unobserved `ArgumentOutOfRangeException (confirmationType)` (B3-16) during this flow.

**Verdict:** Automatable **Partial** (flow fully drivable; core Excel results absent → expected FAIL at 10, 11, 12-list, 14, 15) | all 18 steps walked live | existing coverage: DDP CONSIM_6533–6539 (Crestron devices, not relay children) | effort M

## Test Scenarios

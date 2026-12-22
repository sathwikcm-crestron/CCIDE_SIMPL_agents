# CONSIM_853_06 – Negative: Verify rejected or cancelled adds create no module and no undo entry

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_06 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-9, B2-8, B2-9). Stand-in GARAGE_DOOR (N-1). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Negative – Verify rejected or cancelled adds create no module and no undo entry |
| Control system | CP4N |
| Solution | AGT_853_06 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayRejectedAddNoUndo_CONSIM_853_06.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–3 | Launch, CP4N, Third-Party | listed | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 4 | Drag Fireplace, release on Ethernet node | nothing added, 0 modules | `Slot-02: Ethernet Devices` = `cant-drop`; drop: no dialog, **no toast**, nothing added; Undo + Redo stay **disabled** (no undo entry) ✓. (A toast seen in the first try was a leftover from the previous solution – B2-7: close toasts first) | Yes | `io_relay.row_drop_target` row_id=`Slot-02: Ethernet Devices` | Close All Toasts, Start Drag…, Drop Dragged Item, Programming Module Count Should Be 0, Undo Should Be Disabled |
| 5 | Double-click Fireplace, OK | Relay 1 + 1 module | `Port-01: (Generic) Fireplace (1 Maintained Relay)`, 1 module ✓ | Yes | device_on_port | Add IO Relay Device Via Double Click |
| 6 | Drag Garage Door → Relay 2 | Prefix dialog | `can-drop`, dialog default `Generic Relay Control (x1) (cm)` ✓ | Yes | port_drop_target port=02 | Drop IO Relay Device On Target button=CANCEL |
| 7 | Cancel | no Garage Door, no module | **Added**: `Port-02: (Generic) Generic relay-controlled device (One LOW-Voltage Relay)` + 2nd module, no signals (N-2) | Yes – Excel check FAILS (finding) | port_row port=02 port_type=`` | Port Should Be Empty, Programming Module Count Should Be 1 |
| 8 | Undo once | Fireplace on Relay 1 + module removed | Undo 1 removes the **cancelled Garage Door** (cancelled add = 1 undo step). Undo 2 clears Fireplace signals; Undo 3 removes the Fireplace | Yes – Excel check FAILS after 1 click (consequence of step 7) | `tool_bar.tool_bar_undo_button` (click tree row first) | Undo Via Toolbar |
| 9 | Double-click Fireplace ×8, OK each | Relay 1–8 each + module | (Start from empty tree: undo until Undo disabled.) Port-01..08, 8 modules – but numbered **S-3..S-10** (numbers of undone adds are not reused, B2-9). 8 adds took ~39 s with Playwright | Yes | device_on_port; programming_children | FOR Add IO Relay Device Via Double Click |
| 10 | Undo ×8 | all 8 + modules removed | **16** clicks needed (2 per add). After each pair: 7,6,…,0 devices/modules; Undo disabled at 0 | Yes (16×) – Excel "8×" FAILS (M-undo) | undo button | Undo Via Toolbar times=16 |
| 11 | Redo ×8 | all 8 back | **16** clicks; after each pair 1..8 devices+modules; Relays A1..A8 = `Generic_Relay_Control_(x1)_(cm)_A1..A8`; Redo disabled | Yes (16×) | redo button | Redo Via Toolbar times=16 |
| 12 | DELETE Fireplace Relay 8 | removed, Relay 8 empty | Dialog → YES; `Port-08: `, 7 modules (S-3..S-9; S-10 removed). A8 keeps the signal (B2-2) | Yes | delete_device_dialog.* | Delete Hardware Device |
| 13 | Undo | Relay 8 + module back | 1 undo → device + module back ✓ | Yes | – | Undo Via Toolbar |
| 14 | Redo | Relay 8 empty, module removed | 1 redo → `Port-08: `, 7 modules ✓; Redo disabled | Yes | – | Redo Via Toolbar |

## New locators
- none beyond 853_03/05 (toolbar `k-disabled` state, `io_relay.programming_children`).

## New keywords
- Undo/Redo Via Toolbar with `times` and the tree-focus click; Close All Toasts; Hardware Device Count On Slot Should Be (count `Port-0N: (Generic) …` rows under `Slot-05: Relays`, exclude BLOCKED).

## Mismatches / possible bugs
- **CANCEL adds the device** (N-2) → steps 7/8 fail. Possible product bug.
- **M-undo:** 2 undo steps per OK add (Excel: 1). Steps 10/11 need 16 clicks. Excel step 10 "Undo ×8" → with 8 clicks only 4 devices are gone.
- Rejected drop creates no undo entry ✓ (matches Excel).
- B2-9: S-n numbers keep counting after undo – tests must count modules, not check S-1..S-8.

**Verdict:** Automatable **Yes** (expected FAIL at 7/8 = CANCEL finding; 10/11 use 16 clicks) | all steps verified live | existing coverage: none | effort M (long run: 8 adds + 32 toolbar clicks)

## Test Scenarios

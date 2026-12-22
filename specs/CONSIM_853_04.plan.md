# CONSIM_853_04 – Negative: Verify multi-relay limits and that delete leaves no stray signals

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_04 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-x, B2-x). Stand-in MOTORIZED_SCREEN (N-1). Assert rule as in 853_03 (behaviour → Excel check, expected FAIL with Continue On Failure; names/texts → app).

| Field | Value |
|---|---|
| Title | Negative – Verify multi-relay limits and that delete leaves no stray signals |
| Control system | CP4N |
| Solution | AGT_853_04 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/MultiRelayLimitsDelete_CONSIM_853_04.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; MOTORIZED_SCREEN (stand-in)=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))`; PREFIX=`Shared_` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–3 | Launch, CP4N, Third-Party | listed | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree, Get Library Device XPath |
| 4 | Double-click Fireplace ×7, prefix `Shared_`, OK | Relay 1–7 one Fireplace each | Port-01..07 in order (each new row is selected → next port). Dialog each time, default `Generic Relay Control (x1) (cm)` (retype prefix). A1..A7=`Shared__A1..A7`; S-1..S-7 | Yes | device_on_port | FOR Add IO Relay Device Via Double Click prefix=Shared_ |
| 5 | Drag Screen over Relay 8 | **red** border | **`can-drop` (green)** on `Port-08: ` (B2-5) | Yes – Excel check FAILS (possible bug) | port_drop_target parent=`Slot-05: Relays` port=08 port_type=`` | Start Drag Of IO Relay Device Over Target, Target Border Should Be cant-drop |
| 6 | Release on Relay 8 | nothing added, Relay 8 empty | No dialog; toast "Unable to add Relay, no available addresses under Relays"; `Port-08: ` ✓ | Yes | no_slot_toast | Drop Dragged Item, No Slot Toast Should Be Shown, Port Should Be Empty, Close All Toasts |
| 7 | Select Fireplace Relay 7, DELETE | removed, Relay 7 empty | Dialog "Delete Device: Port-07: (Generic) Fireplace (1 Maintained Relay)?" YES → `Port-07: ` ✓, 6 modules. Join A7 **keeps `Shared__A7`** (B2-2) | Yes (+ Excel title "no stray signals": Join Should Be Empty A7 → FAILS) | delete_device_dialog.*; symbol_join | Delete Hardware Device method=key |
| 8 | Drag Screen over Relay 7 | green border | `can-drop` ✓ | Yes | port_drop_target port=07 | Start Drag…, Target Border Should Be can-drop |
| 9 | Release, OK | Screen on Relay 7+8 | Dialog (default `Generic Relay Control (x2) (cm)`); `Port-07: (Generic) Relay-Controlled Screen …` + `Port-08: BLOCKED` ✓. Note: module Relay_1_State=`Generic_Relay_Control_(x2)_(cm)_A8`, Relay_2_State empty, A7 still `Shared__A7` (B2-1) | Yes | device_on_port, blocked_port | Drop Dragged Item / Handle Default Logic Prefix Dialog, Device Should Occupy Ports |
| 10 | DELETE Fireplace Relay 1 | Relay 1 empty | ✓ `Port-01: ` | Yes | – | Delete Hardware Device |
| 11 | DELETE Fireplace Relay 2 | Relay 2 empty | ✓ `Port-02: ` | Yes | – | same |
| 12 | Open module of Fireplace Relay 3 | `Shared_` signal still there | Relay_State=`Shared__A3` ✓ | Yes | device row double-click; `io_relay.symbol_join` symbol=`Generic Relay Control (x1) (cm)` join=Relay_State | Open Device Module (new), Join Should Show Signal |
| 13 | Right-click Fireplace Relay 3 › Delete | same as DELETE key | Menu (device selected): Add Device(dis), Insert Device Extender(dis), Cut(dis), Copy, Paste(dis), Paste Programming(dis), Duplicate Device Programming(dis), Edit Comment, Search And Replace, Show Detail, Comment Out Device, **Make Complete (enabled)**, Delete, Set/Clear Watch on all signals, View Help. Delete → same dialog → YES; `Port-03: `, module gone ✓ | Yes | existing `solution_explorer.hardware.right_click.delete_enabled` | Delete Hardware Device method=context |
| 14 | Expand Programming | 3 Fireplace + 1 Screen | 4 modules: 3× `(x1) (cm)` + 1× `(x2) (cm)` ✓ | Yes | programming_children; NEW programming_module_by_name | Programming Module Count Should Be 4; NEW Module Count By Name Should Be |
| 15 | Drop Screen on Relay 1 / Relay 2 / slot node | only drops leaving 2 adjacent free ports add a screen | Free = Port-01..03. (a) **Relay 2** → screen on `Port-02` + `Port-03: BLOCKED` ✓, but **no prefix dialog** and no signals (every join A1..A8 already holds a signal, B2-1). (b) then **Relay 1** (only P1 free) → `can-drop`, toast "no available addresses under Relays", nothing. (c) **slot node** → same toast, nothing ✓ | Yes (order fixed: 2, 1, slot) | port_drop_target; row_drop_target `Slot-05: Relays` | Drop IO Relay Device On Target prefix_dialog=False, No Slot Toast Should Be Shown |

## New locators
- `io_relay.blocked_port` (853_01/03); `io_relay.programming_module_by_name`: `//div[@id='Programming' and contains(@class,'project-workspace-item')]/ancestor::li[1]//div[contains(@class,'project-workspace-item') and substring-after(@id,' : ')='{module}']`

## New keywords
- Open Device Module; Device Should Occupy Ports; Close All Toasts; Module Count By Name Should Be.

## Mismatches / possible bugs
- **B2-5:** red border expected over the last single port – app shows green, refuses only on drop (toast). Step 5 fails.
- **B2-2:** title "delete leaves no stray signals" – every deleted Fireplace leaves `Shared__A<n>` on its join (A1, A2, A3, A7 = error cells).
- **B2-1:** consequence – the screen on Port-07/08 gets one signal on the wrong join (`_A8` on Relay_1_State); in step 15 no dialog/no signals.
- Step 15 is exploratory in Excel ("note anything unexpected"); the plan fixes the order 2 → 1 → slot.
- Shared fact correction: Make Complete is enabled in this menu (N-10 said disabled).

**Verdict:** Automatable **Yes** (expected FAIL at step 5 and at the stray-signal check after step 7 = findings) | all 15 steps verified live | existing coverage: none | effort M

## Test Scenarios

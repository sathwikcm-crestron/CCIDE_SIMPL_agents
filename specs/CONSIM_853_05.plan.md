# CONSIM_853_05 – Interaction: Verify undo and redo restore a device together with its module

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_05 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-9 undo, B2-8). Stand-ins MOTORIZED_SCREEN, GARAGE_DOOR (N-1). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Interaction – Verify undo and redo restore a device together with its module |
| Control system | CP4N |
| Solution | AGT_853_05 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayUndoRedoWithModule_CONSIM_853_05.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; MOTORIZED_SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–3 | Launch, CP4N, Third-Party | listed | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 4 | Double-click Fireplace | Prefix dialog with default | Default `Generic Relay Control (x1) (cm)` | Yes | `io_relay.default_prefix_dialog_input` | Get Library Device XPath, Safe Double Click Element |
| 5 | OK | Relay 1 + module | `Slot-05 › Port-01: (Generic) Fireplace (1 Maintained Relay)`, `S-1 : Generic Relay Control (x1) (cm)` | Yes | device_on_port, programming_children | Handle Default Logic Prefix Dialog, Device Should Be On Port |
| 6 | Save as `IORelay_Test` | title `IORelay_Test`, no unsaved mark | Title `Crestron Construct - AGT_853_05*` → toolbar Save → no `*` ✓. File menu has **no Save As** (New Solution, Open, Save, Save All, Add, Open Recent, Import/Export Project, Close Solution, Exit); project Save As (hamburger) makes a project copy – title would keep the solution name. Use toolbar Save on AGT_853_05 (naming rule) | Partial (Save yes; name `IORelay_Test` no) | `tool_bar.tool_bar_save_button` | Save Program Via Toolbar, Title Should Not Show Unsaved Mark |
| 7 | Open module, write down signals | list | Device-row double-click → module: Relay_Momentary=, **Relay_State=`Generic_Relay_Control_(x1)_(cm)_A1`**, Relay_Close=, Relay_Open=, Relay_Toggle= | Yes | `io_relay.symbol_join` symbol=`Generic Relay Control (x1) (cm)` join=Relay_State; all joins `…//div[starts-with(@data-rideid,'signal_')]` | NEW Open Device Module, NEW Get Symbol Signals (list of join=signal) |
| 8 | Undo | device + module removed together | Click a tree row first (N-9). **Undo 1** removes only the signals (module Relay_State and Relays A1 empty; device+module stay). **Undo 2** removes device + module; Undo then disabled; title gets `*` | Yes (2 clicks; Excel "one action" = FAIL if checked after 1 click – see M-undo) | `tool_bar.tool_bar_undo_button` | Undo Via Toolbar (fix: click tree row; 2×) |
| 9 | Redo | Relay 1 + module back | **Redo 1** brings device + module back **without** `*!*`; **Redo 2** brings signals and `*!*` back; Redo disabled; title loses `*` (back to saved state) | Yes (2 clicks) | `tool_bar.tool_bar_redo_button` | Redo Via Toolbar 2× |
| 10 | Open module, compare | identical | Relay_State=`Generic_Relay_Control_(x1)_(cm)_A1`, other joins empty – identical ✓ | Yes | as step 7 | Lists Should Be Equal |
| 11 | Drag Screen → Relay 2, OK | Relay 2+3 + module | Dialog default `Generic Relay Control (x2) (cm)`; `Port-02: (Generic) Relay-Controlled Screen …` + `Port-03: BLOCKED`, `S-2 … (x2) (cm)`; A2/A3=`Generic_Relay_Control_(x2)_(cm)_A2/_A3` | Yes | port_drop_target port=02 | Drop IO Relay Device On Target, Device Should Occupy Ports |
| 12 | Select Screen, DELETE | removed, Relay 2+3 empty | Dialog "Delete Device: Port-02: (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))?" YES → `Port-02: `, `Port-03: ` ✓ | Yes | delete_device_dialog.* | Delete Hardware Device |
| 13 | Expand Programming | only Fireplace module | 1 module `S-1 … (x1)` ✓ | Yes | programming_children | Programming Module Count Should Be 1 |
| 14 | Undo | Screen back on 2+3 with module | **One** undo (delete = 1 step) → screen on Port-02 + BLOCKED, module S-2, A2/A3 signals ✓ | Yes | – | Undo Via Toolbar |
| 15 | Drag Garage Door → Relay 4 | Prefix dialog | `can-drop`, dialog default `Generic Relay Control (x1) (cm)` ✓ | Yes | port_drop_target port=04 | Drop IO Relay Device On Target button=CANCEL |
| 16 | Cancel | nothing added, Relay 4 empty | **Device added**: `Port-04: (Generic) Generic relay-controlled device (One LOW-Voltage Relay)` + module `S-3`, no signals (N-2) | Yes – Excel check FAILS (finding) | port_row parent=Slot-05 port=04 port_type=`` | Port Should Be Empty (fails) |
| 17 | Expand Programming | exactly 2 modules | **3** modules | Yes – Excel check FAILS (same finding) | programming_children | Programming Module Count Should Be 2 |

## New locators
- `io_relay.symbol_signal_joins`: `//div[contains(@class,'title-panel') and @title='{symbol}']/ancestor::div[starts-with(@id,'DefaultSymbol')][1]//div[starts-with(@data-rideid,'signal_')]` (read text + data-rideid for the list).
- Toolbar state: Undo/Redo disabled = button class contains `k-disabled` (`button.uieditor_toolbarbutton_undo` / `_redo`).

## New keywords
- Open Device Module; Get Symbol Signals (returns `join=signal` list); fix Undo/Redo Via Toolbar (focus tree row first, `times` argument); Undo Should Be Disabled exists.

## Mismatches / possible bugs
- **M-undo:** one device add = 2 undo steps (signals, then device+module); Excel says one action. Test: 2 clicks; optional extra check after click 1 that device is still there (documents the behaviour). Possible usability bug.
- **Redo 1** restores the device without the `*!*` incomplete mark until Redo 2 (cosmetic).
- **CANCEL adds the device** (N-2) – steps 16/17 fail. Possible product bug.
- M-saveas: `IORelay_Test` cannot be both the solution name and AGT_ naming; File menu has no Save As. Toolbar Save used.
- Undo/Redo keys (Cmd+Z) do not work from the test tools – toolbar used.

**Verdict:** Automatable **Yes** (expected FAIL at 16/17 = CANCEL finding; undo needs 2 clicks per add) | all steps verified live (Save As replaced by Save) | existing coverage: none for relay devices (generic undo: CutPaste_CompatUndo_CONSIM_5840) | effort M

## Test Scenarios

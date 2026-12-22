# CONSIM_853_18 – Interaction: Verify copy, cut and paste work on a Relay device module but not on the device

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_18 (CP4N).** Replaces the blocked 2.7076 plan. Shared facts: N-5, N-10, B2-9, **B3-5, B3-6, B3-7** (`specs/CONSIM_853_shared.md`). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Interaction – Verify copy, cut and paste work on a Relay device module but not on the device |
| Control system | CP4N |
| Solution | AGT_853_18 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayModuleCopyCutPaste_CONSIM_853_18.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; FOLDER=`Relay_Folder` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, CP4N | opens | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 3 | Programming + Alt+S, name `Relay_Folder` | folder under Programming | Alt+S → `S-1 : New Subsystem` (icon `folder.png`, `data-rideid='SUBSYSTEM'`) with focused `input.inline-edit-textbox`. Typing via Playwright did not rename; F2 no effect; no Rename in the folder menu. **Rename via Properties Comment `#configurationCommentId`** → `S-1 : Relay_Folder` ✓ | Yes | `solution_explorer.speed_key_div.speed_key_programming`; `properties.comment` | Use Alt+S key combination from keyboard after programming node selection (Helpers), Rename Folder Via Property Grid Comment (AddFolder.robot) |
| 4 | Third-Party, double-click FIREPLACE, OK | Relay 1 + module | (Hardware: CP4N selected) `Port-01: (Generic) Fireplace (1 Maintained Relay)`, module `S-2 : Generic Relay Control (x1) (cm)` ✓ | Yes | device_on_port | Get Library Device XPath, Handle Default Logic Prefix Dialog |
| 5 | Right-click device | Copy, Cut, Paste disabled | Cut ⌘X **disabled**, **Copy ⌘C enabled**, Paste ⌘V disabled (also Paste Programming, Duplicate Device Programming disabled) → FAIL on Copy | Yes | `//ul[contains(@class,'k-context-menu')]//li[contains(@class,'k-disabled')]//*[@id='Copy']` (expect present) | Verify Context Menu Cut And Paste Disabled (Cut.robot) + NEW Copy check (Continue On Failure) |
| 6 | Edit menu, device selected | Copy/Cut/Paste disabled | Edit: Cut disabled, **Copy enabled**, Paste disabled, Paste Special disabled; toolbar Cut dis / Copy enabled / Paste dis → FAIL on Copy | Yes | `menu.edit.cut_disabled` / `copy_disabled` / `paste_disabled` | Verify Cut Menu Items Disabled |
| 7 | Select module, Copy key | copied, Paste enabled | module: toolbar Cut/Copy enabled; menu Cut/Copy enabled. Cmd+C via Playwright did nothing; **toolbar Copy** → Paste + Paste Special enabled ✓ | Yes | `tool_bar.tool_bar_copy_button`; `tool_bar_paste_button` | press_copy_shortcut_actionchain (osascript, keyboard_shortcuts.py) or toolbar |
| 8 | Select `Relay_Folder`, Paste | copy last in folder | `S-1.1 : Generic Relay Control (x1) (cm)` child of folder ✓; copy keeps signal Relay_State=`Generic_Relay_Control_(x1)_(cm)_A1` (same as original) | Yes | `//div[contains(@class,'project-workspace-item') and @id='S-1 : Relay_Folder']/ancestor::li[1]//ul//div[contains(@class,'project-workspace-item')][last()]` | Perform Paste Via Toolbar (Cut.robot) |
| 9 | Expand Relays | one Fireplace, no new device | only Port-01 used ✓ | Yes | `io_relay.occupied_ports` | Occupied Port Count Should Be 1 |
| 10 | Select copy, Cut | dashed border | toolbar Cut → inner div class **`cut-state-symbol-element`** (computed border-style dashed) ✓ | Yes | `//div[contains(@class,'project-workspace-item') and @id='S-1.1 : Generic Relay Control (x1) (cm)']/div[contains(@class,'cut-state-symbol-element')]` | Perform Cut Via Toolbar |
| 11 | Select Programming, Paste | moves to Programming | moved, appended last as `S-3 : Generic Relay Control (x1) (cm)`, no dialog ✓ | Yes | `//div[@id='Programming' and contains(@class,'project-workspace-item')]` | Perform Paste Via Toolbar |
| 12 | Expand `Relay_Folder` | empty, original still listed | folder has no child; `S-2` still listed ✓ | Yes | folder children count 0 | – |
| 13 | Select device, DELETE | device + original module gone, copy stays | Delete dialog → YES → device and `S-2` removed; pasted copy **renumbered `S-3` → `S-2`** (B2-9), keeps `…_A1` ✓ | Yes | delete_device_dialog | Delete Hardware Device Via Key; find copy by order, not number |

## New locators
- `io_relay.module_cut_state`: `//div[contains(@class,'project-workspace-item') and @id='{row_id}']/div[contains(@class,'cut-state-symbol-element')]`
- `io_relay.folder_children`: `//div[contains(@class,'project-workspace-item') and @id='{folder}']/ancestor::li[1]//ul//div[contains(@class,'project-workspace-item')]`
- Context menu Copy enabled: `//ul[contains(@class,'k-context-menu')]//li[not(contains(@class,'k-disabled'))]//*[@id='Copy']`

## New keywords
- `Create Programming Folder Via Alt S` (existing Alt+S keyword + Rename Folder Via Property Grid Comment).
- `Device Row Copy Cut Paste Should Be Disabled` (context menu + Edit menu; Copy check in Continue On Failure).

## Mismatches / possible bugs
- **Copy is enabled on the Relay device row** (context menu, Edit menu, toolbar) – Excel says disabled (same on all device rows, old S-4) → finding / confirm expected.
- Inline rename after Alt+S not driven by Playwright typing → use property grid.
- Cmd+C / Cmd+V not deliverable by Playwright (native accelerators) – use toolbar or osascript helpers.

**Verdict:** Automatable **Yes** (expected FAIL at 5 and 6 on Copy) | all 13 steps verified live | existing coverage: module cut/paste mechanics = CutPaste_ProgrammingTree_CONSIM_5836 | effort M

## Test Scenarios

# CONSIM_853_15 – Interaction: Verify the signal prefix names signals and survives undo and redo

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_15 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-2, N-5, N-9, B2-1, B2-8, B2-13, **B3-4** (`specs/CONSIM_853_shared.md`). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Interaction – Verify the signal prefix names signals and survives undo and redo |
| Control system | CP4N |
| Solution | AGT_853_15 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayPrefixUndoRedo_CONSIM_853_15.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)` (stand-in); PREFIX=`Lounge_FP_` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–3 | Launch, CP4N, Third-Party | listed | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Select Device Library Source ThirdParty, Expand Hardware Tree |
| 4 | Double-click FIREPLACE | prefix dialog with default | dialog, default `Generic Relay Control (x1) (cm)` ✓ | Yes | `io_relay.default_prefix_dialog*` | Get Library Device XPath, Safe Double Click Element |
| 5 | Type `Lounge_FP_` | no error | no `label.label-error`, OK `aria-disabled=false` ✓ | Yes | `io_relay.default_prefix_dialog_input` / `_error` | Input Text + Element Should Not Be Visible |
| 6 | OK | Relay 1 | `Slot-05: Relays` › `Port-01: (Generic) Fireplace (1 Maintained Relay)`, `S-1 : Generic Relay Control (x1) (cm)` ✓ | Yes | device_on_port | Handle Default Logic Prefix Dialog |
| 7 | Open module | every signal starts `Lounge_FP_` | double-click `S-1` row → only filled join `Relay_State` = **`Lounge_FP__A1`** (prefix + `_A1` → double `_`) ✓ starts with prefix | Yes | `//div[contains(@class,'title-panel') and @title='Generic Relay Control (x1) (cm)']/ancestor::div[starts-with(@id,'DefaultSymbol')][1]//div[@data-rideid='signal_Relay_State']` (= `symbol_join` symbol=module join=Relay_State) | Open Module Symbol (NEW: double-click `S-n` row), Symbol Join Should Start With |
| 8 | Undo (tree undo) | Fireplace, module, signals gone | click a tree row first (N-9), toolbar Undo: **1st click** only clears Relay_State (device + module stay); **2nd click** removes device + module (B2-8) → Excel "one undo" FAIL if checked after 1 click | Yes | `tool_bar.tool_bar_undo_button` | Undo Via Toolbar ×1 + Continue On Failure check, then ×1 more |
| 9 | Redo | back with `Lounge_FP_` | Redo 1 → device + module (no signal); Redo 2 → `Relay_State`=`Lounge_FP__A1`, Relays A1=`Lounge_FP__A1` ✓ | Yes | `tool_bar.tool_bar_redo_button` | Redo Via Toolbar ×2 |
| 10–11 | Double-click GARAGE_DOOR, OK default | default prefix signals | selected row after redo was `Slot-05: Relays` → Port-02; signal `Generic_Relay_Control_(x1)_(cm)_A2` ✓ | Yes | device_on_port port=02 | Handle Default Logic Prefix Dialog |
| 12 | Drag FIREPLACE onto **Relay 2**, OK | Relay 2, disambiguated | **Excel error:** Relay 2 is already used by Garage (step 11) → `cant-drop`. App-consistent: drop on **Port-03** (`can-drop`) → `S-3 : Generic Relay Control (x1) (cm)`, signal `Generic_Relay_Control_(x1)_(cm)_A3` (unique `_A<n>`, no collision with `_A2`) ✓ | Yes | empty_port_row port=03 | Drop IO Relay Device On Target |
| 13 | Double-click FIREPLACE, type `Lounge_FP_` | no error | no error, no extra prompt ✓ | Yes | – | – |
| 14 | OK | Relay 3 | lands on **Port-04** (Excel numbering shifted by step 12) ✓ | Yes | device_on_port port=04 | – |
| 15 | Open its module | same `Lounge_FP_` signal as Relay 1, no prompt | Relay_State = **`Lounge_FP__A4`** ≠ `Lounge_FP__A1` (B2-13) → Excel "same signal" FAIL (finding / by design); no prompt ✓. Relays symbol: A1=`Lounge_FP__A1`, A2=`…_A2`, A3=`…_A3`, A4=`Lounge_FP__A4` | Yes | symbol_join | Run Keyword And Continue On Failure |

## New locators
- Module symbol join: `symbol_join` with symbol=`Generic Relay Control (x1) (cm)` join=`Relay_State` (title-panel @title = module name). Several module symbols can be open → close all symbols (`tool_bar_close_all_symbol_button`) before opening the next.

## New keywords
- `Open Module Symbol` (double-click `//div[contains(@class,'project-workspace-item') and @id='{S-n : name}']/div[@data-ridetype='Simpl.Base.ProjectItem']`).
- `Symbol Join Should Start With`.
- Get the newest `S-n` dynamically (B2-9) – never hard-code numbers.

## Mismatches / possible bugs
- Undo/Redo need 2 clicks per add (B2-8) – Excel expects one.
- Step 12 Excel inconsistency (Relay 2 occupied) → test uses Port-03 and shifts step 14 to Port-04 (documented in test).
- Same prefix gives a new signal `…_A4`, not the Relay 1 signal (B2-13) – Excel expectation not met.
- Ctrl/Cmd+Z via Playwright does nothing; toolbar used.

**Verdict:** Automatable **Yes** (expected FAIL at 8 (single undo) and 15 (same signal) = findings) | all 15 steps verified live | existing coverage: none | effort M

## Test Scenarios

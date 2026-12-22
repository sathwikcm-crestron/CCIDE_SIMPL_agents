# CONSIM_853_19 – Interaction: Verify Paste Special makes incremented copies of a Relay device module

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_19 (CP4N).** Replaces the blocked 2.7076 plan. Shared facts: N-5, **B3-5, B3-8** (`specs/CONSIM_853_shared.md`). Assert rule as in 853_03 (Excel self-contradiction → app-consistent value).

| Field | Value |
|---|---|
| Title | Interaction – Verify Paste Special makes incremented copies of a Relay device module |
| Control system | CP4N |
| Solution | AGT_853_19 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayModulePasteSpecial_CONSIM_853_19.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; PREFIX=`Zone1_FP_` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–3 | Launch, CP4N, Third-Party | listed | OK | Yes | existing | Launch…, Select Device Library Source ThirdParty |
| 4 | Double-click FIREPLACE | dialog | ✓ | Yes | `io_relay.default_prefix_dialog` | – |
| 5 | `Zone1_FP_`, OK | Relay 1, signals `Zone1_FP_` | Port-01 ✓; signal `Zone1_FP__A1` | Yes | device_on_port | Handle Default Logic Prefix Dialog prefix=Zone1_FP_ |
| 6 | Open module | `Zone1_FP_` | `S-1` Relay_State=`Zone1_FP__A1` ✓ | Yes | symbol_join join=Relay_State | Open Module Symbol |
| 7 | Select module, Ctrl/Cmd+C | copied | Cmd+C via Playwright no effect; toolbar **Copy** → Paste/Paste Special enabled ✓ | Yes | `tool_bar.tool_bar_copy_button` | press_copy_shortcut_actionchain / toolbar |
| 8 | Select Programming | highlighted | row inside `.k-selected` ✓ | Yes | `//div[@id='Programming' and contains(@class,'project-workspace-item')]` + `io_relay.selected_tree_row` | Select Tree Row |
| 9 | Ctrl+Shift+V | Paste Special, copies at top | Ctrl/Meta+Shift+V via Playwright did nothing; toolbar **Paste Special** opens "Paste Special": Number Of Copies `#numberOfCopiesTextBox` (default **1**) at top, Increment Signal Names `#incrementSignalNameCheckbox` (checked), Which Numeric Component First (**default**) / Last, Inputs/Outputs/Parameters/Symbol Comment (checked), OK `#pastespecialOkButton` ✓ | Yes | `paste_special_dialog.*` (existing, correct) | press_paste_special_shortcut_actionchain (osascript) or `tool_bar_paste_special_button` |
| 10 | 2 copies, Increment Last, keep Increment Signal Names | shows 2 + Last | ✓ | Yes | `paste_special_dialog.number_of_copies_input`, `increment_last_radio`, `increment_signal_name_checkbox` | Input Text, Click Element |
| 11 | OK | two copies `Zone2_FP_`, `Zone3_FP_` | `S-2`, `S-3` Relay_State = **`Zone1_FP__A2`, `Zone1_FP__A3`** (Last = the `_A1` index). Checked live: **First** gives `Zone2_FP__A1`, `Zone3_FP__A1` = Excel's names → **Excel self-contradiction** (Last + Zone2/Zone3). Assert app-consistent value for Last (`Zone1_FP__A2/_A3`); optional second paste with First → `Zone2_FP__A1/Zone3_FP__A1` | Yes | symbol_join per module | Open Module Symbol, Symbol Join Should Be |
| 12 | Relays symbol | Relay 1 still `Zone1_FP_` | A1=`Zone1_FP__A1`, A2..A8 empty (copies do not touch the slot) ✓ | Yes | symbol_join symbol=`Relays` join=A1 | Open Slot Symbol Detail View |

## New locators
- none new (existing `paste_special_dialog.*`, `tool_bar_paste_special_button` verified).

## New keywords
- `Paste Special Copies` (open via toolbar or shortcut helper, set count, choose First/Last, OK).

## Mismatches / possible bugs
- Excel step 10/11 contradiction: Increment **Last** cannot give `Zone2_/Zone3_`; app is consistent (Last → `_A2/_A3`, First → `Zone2/Zone3`).
- Default numeric component is First (Excel implies choosing Last).
- Shortcuts not deliverable by Playwright – toolbar works.

**Verdict:** Automatable **Yes** | all 12 steps verified live; expected PASS with app-consistent values | existing coverage: PasteSpecial* CONSIM_5285–5288 (generic symbols) | effort S

## Test Scenarios

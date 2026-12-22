# CONSIM_853_20 – Interaction: Verify Paste Programming copies between Relay modules and is blocked on an IO module

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_20 (CP4N).** Replaces the blocked 2.7076 plan. Shared facts: N-5, N-6, **B3-5, B3-9, B3-16** (`specs/CONSIM_853_shared.md`). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Interaction – Verify Paste Programming copies between Relay modules and is blocked on an IO module |
| Control system | CP4N |
| Solution | AGT_853_20 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayModulePasteProgramming_CONSIM_853_20.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; DOOR_SENSOR=`Generic digital input (Digital Input Control)` (stand-in); prefixes `FP_A_`, `FP_B_` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–3 | Launch, CP4N, Third-Party | listed | OK | Yes | existing | Launch…, Select Device Library Source ThirdParty |
| 4 | FIREPLACE, `FP_A_`, OK | Relay 1 `FP_A_` | Port-01, `S-1`, Relay_State=`FP_A__A1` ✓ | Yes | device_on_port | Handle Default Logic Prefix Dialog |
| 5 | FIREPLACE, `FP_B_`, OK | Relay 2 `FP_B_` | Port-02, `S-2`, Relay_State=`FP_B__A2` ✓ | Yes | – | – |
| 6 | DOOR_SENSOR, OK | Versiport 1 + module | `Slot-04` Port-01, `S-3 : dig_input_x1_v1.1 (cm)` ✓ | Yes | device_on_port parent=`Slot-04: I/O Ports` | – |
| 7 | Select `S-1`, Ctrl/Cmd+C | copied | toolbar Copy ✓ (shortcut not deliverable by Playwright). Note: the clipboard **survives File › New Solution** – Paste/Paste Programming were already enabled before this copy (left from AGT_853_19) | Yes | `tool_bar.tool_bar_copy_button` | press_copy_shortcut_actionchain / toolbar |
| 8 | Right-click Door Sensor module | Paste Programming disabled | **Paste Programming enabled** (Paste ⌘V enabled too) → FAIL (finding) | Yes | `solution_explorer.programming.right_click.paste_programming_disabled` (expect present) | Verify Paste Programming State (NEW) in Continue On Failure |
| 9 | Right-click `S-2`, Paste Programming | Overwrite? prompt | dialog **"Copy Programming"**: "Are you sure you want to overwrite all signals and/or parameters on symbol: Port-02: (Generic) Fireplace (1 Maintained Relay) With those from symbol: Port-01: (Generic) Fireplace (1 Maintained Relay)" **OK / CANCEL** (app text, Decision) ✓ | Yes | `//ul[contains(@class,'k-context-menu')]//*[@id='Paste Programming']`; `copy_programming_dialog.title` / `ok_button` (existing, correct) | – |
| 10 | Yes (OK) | `S-2` shows `FP_A_` signals | `S-2` Relay_State = `FP_A__A1` ✓ | Yes | symbol_join join=Relay_State | Open Module Symbol |
| 11 | Relays symbol | A1 and A2 both `FP_A_` | A1=`FP_A__A1`, **A2 still `FP_B__A2`** (now without source) → FAIL (finding / by design: paste programming changes only the module) | Yes | symbol_join symbol=`Relays` join=A2 | Continue On Failure |
| 12 | Right-click Door Sensor module again | still disabled, signals unchanged | still **enabled**; choosing it opens the same "Copy Programming" prompt offering to overwrite the digital input with the Fireplace programming (CANCEL used). Signals unchanged: `dig_input_1`=`dig_input_x1_v1.1_(cm)_i1`, `{{pu-disable}}`=`…_pu-disable1` ✓ | Yes | `copy_programming_dialog.cancel_button` | Continue On Failure for "disabled"; signal check passes |

## New locators
- none new; existing `copy_programming_dialog.*` and `paste_programming(_disabled)` verified. Module row: `//div[contains(@class,'project-workspace-item') and @id='{S-n : name}']`.

## New keywords
- `Verify Paste Programming State` (row xpath, expected enabled/disabled; Escape after).
- `Paste Programming Onto Module` (right-click › Paste Programming › OK in "Copy Programming").

## Mismatches / possible bugs
- **Paste Programming is enabled on the digital-input module** and offers a cross-type overwrite with Relay programming (steps 8, 12) – Excel: disabled. Bug candidate.
- Slot join A2 keeps `FP_B__A2` after Paste Programming (step 11).
- Prompt title "Copy Programming" with OK/CANCEL instead of "Overwrite?"/Yes (text → app).
- Console: unobserved `ArgumentOutOfRangeException (confirmationType)` in `EditorFragment.ShowConfirmWithTitle` logged around Paste Programming/symbol open (B3-16), no visible effect.

**Verdict:** Automatable **Yes** (expected FAIL at 8, 11 and the "disabled" part of 12 = findings) | all 12 steps verified live | existing coverage: none for Paste Programming on relay modules | effort M

## Test Scenarios

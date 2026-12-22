# CONSIM_853_34 – Deep mixed-action undo/redo stacking

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_34 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-9, B2-2, B2-8, B2-9, **B4-16** new.

| Field | Value |
|---|---|
| Title | Deep Mixed-Action Undo/Redo Stacking |
| Control system | CP4N |
| Solution | AGT_853_34 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayIOMixedUndoRedo_CONSIM_853_34.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)` `FP_`; DOOR_SENSOR=`Generic digital input (Digital Input Control)` `Door_`; SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))` `Scr_` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_34, Third-Party, expand tree | clean | OK, Undo disabled | Yes | existing | – |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | Action 1: FIREPLACE → Relay 1 | Module 1 | double-click with `Slot-05: Relays` selected → `Port-01: (Generic) Fireplace …`, `S-1 : Generic Relay Control (x1) (cm)` ✓ | Yes | device_on_port | Add IO Relay Device Via Double Click |
| 3 | Action 2: DOOR_SENSOR → V1 | Module 2 | `Slot-04` › `Port-01: …digital input…`, `S-2 : dig_input_x1_v1.1 (cm)` ✓ | Yes | same | same |
| 4 | Action 3: delete FIREPLACE | Relay 1 free, Module 1 gone | Delete key + YES → `Port-01: `; module gone; **dig_input renumbered to `S-1`** (B2-9); A1 keeps orphan `FP__A1` (B2-2) ✓ | Yes | – | Delete Device On Port |
| 5 | Action 4: SCREEN → Relay 2–3 | Module 3 | drop on Port-02 (`can-drop`) → `Port-02: …Screen…` + `Port-03: BLOCKED`, `S-2 : Generic Relay Control (x2) (cm)`; signals A2/A3 `Scr__A2/_A3` ✓ | Yes | empty_port_row port=02 | Drop IO Relay Device On Target |
| 6 | Undo ×4 → clean | clean after 4 | Toolbar Undo (tree focused), 1.0–1.4 s each. **9 clicks needed** to reach a clean tree (10th: Undo disabled). Several clicks change nothing visible (e.g. 2nd, 5th, 6th, 8th). 2nd pass sequence: 1 signals, 2 –, 3 screen+module gone, 4 Fireplace + `S-1` back, 5–6 –, 7 DI + module gone, 8 –, 9 Fireplace gone. **1st pass: undoing the delete restored the Fireplace without its module in the Programming tree** | Yes (loop "until Undo disabled", then assert clean) | `tool_bar_undo_button` / `k-disabled` | NEW `Undo Until Disabled` (returns count) , Undo Should Be Disabled |
| 7 | Redo ×4 → final | Relay 1 empty, DI on V1, screen on 2–3 | **9 Redo clicks** (10th disabled). Final: Relay 1 empty, DI on I/O Port-01, screen Port-02 + `Port-03: BLOCKED` ✓; **modules shown as `S-2 : Generic Relay Control (x2) (cm)` and `S-2 : dig_input_x1_v1.1 (cm)` – duplicate S-number** ✗; in the 1st pass the dig_input module was missing from the tree after redo ✗ | Yes | programming_children, device_on_port | NEW `Redo Until Disabled`, Programming Module Count Should Be 2 |
| 8 | Compile | 0 errors | Make Complete on the x2 module → Build 1.22 s → "WARNING (LGCMCVT102) Signal "FP__A1" has no driving source.", "Compile was successful.", "SimplModules: 2" ✓ (0 errors) | Yes | build_success | Make All Modules Complete, Compile And Verify Success |

## New keywords
- `Undo Until Disabled` / `Redo Until Disabled` (click tree row, click until the button has `k-disabled`, max 20, return the count; each click ≤ 5 s).
- `Module Numbers Should Be Unique` (collect `S-n` prefixes of Programming children, fail on duplicates) – catches the duplicate `S-2`.

## Mismatches / possible bugs
- Excel "4 undos / 4 redos" – app needs 9/9 (2 per add, 1 per delete, plus extra no-op steps). Plan: assert the end states, not the count (count only logged).
- **Bug candidates (B4-16):** (a) after undo/redo the Programming tree is out of sync – module missing after undo of delete / after redo; (b) two modules end up with the same number `S-2`; (c) orphan `FP__A1` stays on Relays A1 (B2-2) → warning at compile.
- Ctrl/Cmd+Z/Y → toolbar (N-9).

**Verdict:** Automatable **Yes** | all actions + undo/redo loops doable; expected FAIL on module checks (tree sync / duplicate S-2) = finding | covered: none (853_05/06 undo with adds only) | effort M

## Test Scenarios

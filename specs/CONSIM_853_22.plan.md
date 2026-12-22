# CONSIM_853_22 – Interaction: Verify all prefix and suffix keys work on a generated Relay signal

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_22 (CP4N).** Replaces the 2.7076 plan (blocker B1 gone – Fireplace exists). Shared facts: `specs/CONSIM_853_shared.md` (N-2, N-6, B2-13, **B4-1, B4-2, B4-3** new). Assert rule: behaviour → Excel; texts/names → app. Performance: each timed action ≤ 5 s.

| Field | Value |
|---|---|
| Title | Interaction – Verify all prefix and suffix keys work on a generated Relay signal |
| Control system | CP4N |
| Solution | AGT_853_22 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelaySignalPrefixSuffixKeys_CONSIM_853_22.robot (draft exists) |
| Test data | DEVICE=`Fireplace (1 Maintained Relay)` (real); prefixes `P1_..P5_`, suffixes `_S1.._S5`; device prefix `Lamp_` → generated signal **`Lamp__A1`** (app adds `_A<n>`, B2-13) |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1 | Launch | opens | OK | Yes | `#OpenExistingSolution` | Launch CCIDE Application |
| 2 | New SIMPL program CP4N | opens | OK. CREATE stays disabled until Program ID Tag has a value (`#program-id-list`) | Yes | existing | Custom Create SIMPLE Solution |
| 3 | Options › SIMPL Plugin › Program Editing › Prefix/Suffix Setup, 5+5 values, OK | saved | Path is **Tools › Options (⌘,) › Programming Plugin › Program Editing** (`data-rideid='SimplPluginProgram'`); panel "Prefix/Suffix Setup", labels `1(Option-Shift+1)`… / `1(Option+1)`…; buttons Restore Defaults / Cancel / **Save**. Dialog opened 0.9 s, Save closed it 0.3 s; reopening shows the 10 values ✓. Values were empty before | Yes | `menu.Tools.tools_link`, `menu.Tools.options`, `io_relay.options_program_editing`, `options_prefix_input`/`options_suffix_input` (n=1..5), `options_save_button`, `options_cancel_button`, `options_dialog` – all **correct** | Set Prefix Suffix Options, Prefix Suffix Options Should Be (exist) |
| 4 | Third-Party, double-click Fireplace, prefix `Lamp_`, OK | under Relay 1, signals start `Lamp_` | dialog 1.44 s, default `Generic Relay Control (x1) (cm)`; OK → closed 0.49 s; `Slot-05: Relays` › `Port-01: (Generic) Fireplace (1 Maintained Relay)` ✓ | Yes | `io_relay.device_on_port` device=`(Generic) Fireplace (1 Maintained Relay)` | Select Device Library Source, Add IO Relay Device Via Double Click, Device Should Be On Port |
| 5 | Open Relays slot symbol | A1 starts `Lamp_` | symbol open 1.34 s; A1 = `Lamp__A1` ✓ (starts with `Lamp_`) | Yes | `io_relay.symbol_join` symbol=Relays join=A1 | Open Slot Symbol Detail View, Join Should Show Signal |
| 6 | Select A1 | highlighted | A1 is **already selected** when the symbol opens (B4-3); click keeps it `selected-cell`, focus `div#join_div_<n>_I1L1` (no input) ✓ | Yes | `symbol_join_selected` | Select Join, Selected Joins Should Be |
| 7–11 | Alt+1..Alt+5 | ends `_S1` … `_S1_S2_S3_S4_S5` | ✓ `Lamp__A1_S1` → … → `Lamp__A1_S1_S2_S3_S4_S5` (Playwright Alt+n works) | Yes (Robot key path via mac_compat still to prove) | symbol_join A1 | Apply Signal Suffix Key |
| 12 | Alt+6, `_S6`, OK | ends `_S5_S6` | **Alt+6 key: no prompt** (dialog count 0). Edit › "Add Suffix with Prompt ⌥6" → dialog "Enter new signal suffix" (`#prompt-dlg-input`, OK `k-disabled` until text) → `_S6` → `Lamp__A1_S1_S2_S3_S4_S5_S6` ✓ | Yes (menu) | `menu.Edit.add_suffix`; `#prompt-dlg-input`; `button.prompt-dlg-primary-button` | Add Signal Suffix With Prompt (menu) |
| 13–17 | Alt+Shift+1..5 | starts `P1_Lamp_` … `P5_P4_P3_P2_P1_Lamp_` | ✓ `P1_Lamp__A1_…` → … → `P5_P4_P3_P2_P1_Lamp__A1_S1_…_S6` (click A1 again first – focus was lost after the menu) | Yes | symbol_join A1 | Select Join, Apply Signal Prefix Key |
| 18 | Alt+Shift+6, `P6_`, OK | starts `P6_P5_…P1_Lamp_` | key: no prompt; Edit › "Add Prefix with Prompt ⌥Shift+6" → "Enter new signal prefix" → `P6_` → `P6_P5_P4_P3_P2_P1_Lamp__A1_S1_S2_S3_S4_S5_S6` ✓ | Yes (menu) | `menu.Edit.add_prefix` | Add Signal Prefix With Prompt |
| Teardown | clear options | – | Cleared all 10 values + Save, verified empty (user setting persists across solutions) | Yes | as step 3 | **Clear Prefix Suffix Options must run in teardown** |

Extra observation: renaming changes only the slot join; module `Relay_State` keeps `Lamp__A1` (module symbol title-panel `@title='Generic Relay Control (x1) (cm)'`). Not part of Excel.

## New locators
None needed – all `io_relay.options_*`, `symbol_join*`, `menu.Edit.add_suffix/add_prefix` verified.

## New keywords
- None. Teardown keyword combo: `[Teardown]    Run Keywords    Clear Prefix Suffix Options    AND    Close All Browsers` (or a wrapper `Clear Prefix Suffix Options And Close`).

## Required changes to the draft `Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelaySignalPrefixSuffixKeys_CONSIM_853_22.robot`
1. `${DEVICE}` = `Fireplace (1 Maintained Relay)` (exact library name; "Fireplace" alone also matches the IR Fireplace / 2-relay variants).
2. `Device Should Be On Port … device=` must be `(Generic) Fireplace (1 Maintained Relay)` (N-12) – add `${DEVICE_ON_PORT}`.
3. **Teardown must clear the options** (`Clear Prefix Suffix Options` before `Close All Browsers`) – otherwise the user setting stays.
4. Step 12/18 comments: replace "build 2.7076.59" with "2.7552.39 (Alt+6 / Alt+Shift+6 key still opens no prompt)".
5. Steps 13–17: add `Select Join  Relays  A1` before step 13 (after the Edit-menu prompt the tree/editor focus changes; Playwright needed a re-click).
6. Optional: exact checks – A1 = `Lamp__A1_S1` … `P6_P5_P4_P3_P2_P1_Lamp__A1_S1_S2_S3_S4_S5_S6` (current starts/ends checks are fine).
7. Keyword docs in IORelayDevices.robot still say "build 2.7076.59" / "Default Device icon" – update text only.

## Mismatches / possible bugs
- Excel "SIMPL Plugin … OK" = app "Programming Plugin … Save" (text → app).
- Alt+6 / Alt+Shift+6 keys open no prompt while the Edit menu shows ⌥6 / ⌥Shift+6 as shortcuts (Playwright key events; may be a native accelerator – Robot osascript not proven). Possible bug only if osascript also fails.
- Generated signal has `_A1` in the middle (`Lamp__A1_S1…`) – expectations are starts/ends checks so they still pass.

**Verdict:** Automatable **Yes** | all 18 steps verified live; prompts via Edit menu | covered: AddingEditingPrefixSufixWithPrompt_CONSIM_3979 (generic signals only) | effort S (draft exists, small fixes)

## Test Scenarios

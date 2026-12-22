# CONSIM_853_23 – Interaction: Verify auto increment and decrement use a generated Relay signal

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_23 (CP4N).** Replaces the 2.7076 plan. Shared facts: `specs/CONSIM_853_shared.md` (N-6, B2-13, **B4-4** new). Assert rule: behaviour → Excel; texts/names → app. Performance: each timed action ≤ 5 s.

| Field | Value |
|---|---|
| Title | Interaction – Verify auto increment and decrement use a generated Relay signal |
| Control system | CP4N |
| Solution | AGT_853_23 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelaySignalAutoIncrement_CONSIM_853_23.robot (draft exists) |
| Test data | DEVICE=`Fireplace (1 Maintained Relay)`; prefix `Rm5_Lt5_` → generated A1 = **`Rm5_Lt5__A1`** |

**Key finding (old question Q19 answered):** the generated signal ends with the number of `_A<n>`, so "Last" changes `A<n>`, not `Lt5`. Excel values for steps 6, 8, 15, 17 cannot match the app.

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, CP4N | opens | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution |
| 3 | Fireplace, prefix `Rm5_Lt5_` | Relay 1, starts `Rm5_Lt5_` | `Port-01: (Generic) Fireplace (1 Maintained Relay)` ✓ | Yes | device_on_port | Add IO Relay Device Via Double Click |
| 4 | Relays symbol | A1 starts `Rm5_Lt5_` | A1 = `Rm5_Lt5__A1` ✓ | Yes | symbol_join | Open Slot Symbol Detail View, Join Should Show Signal |
| 5 | Select empty A2 | only A2 selected | ✓ (`selected-cell` only on A2) | Yes | symbol_selected_joins | Select Join, Selected Joins Should Be |
| 6 | F4 (Inc Last) | starts `Rm5_Lt6_` | **F4 key: no effect.** Edit › Auto Increment Last → **`Rm5_Lt5__A2`** (1.1 s) ✗ vs Excel | Yes (menu) | `menu.Edit.auto_incr_last` | Auto Increment Or Decrement Via Edit Menu inc_last |
| 7–8 | A3, Shift+F4 (Inc First) | `Rm6_Lt6_` | **`Rm6_Lt5__A2`** (from A2) ✗ | Yes | auto_incr_first | … inc_first |
| 9–10 | A4, F11 (Dec Last) | `Rm6_Lt5_` | `Rm6_Lt5__A1` – starts with `Rm6_Lt5_` ✓ (by chance: A2→A1) | Yes | auto_decr_last (menu label "⌘F11") | … dec_last |
| 11–12 | A5, Shift+F11 (Dec First) | `Rm5_Lt5_` | `Rm5_Lt5__A1` ✓ | Yes | auto_decr_first | … dec_first |
| 13–14 | A6, Shift+Down ×2 | A6–A8 selected | ✓ 3 `selected-cell` | Yes | symbol_selected_joins | Select Join, Extend Selection Down count=2 |
| 15 | F4 on A6–A8 | `Rm5_Lt6_`, `Rm5_Lt7_`, `Rm5_Lt8_` | **`Rm5_Lt5__A2`, `__A3`, `__A4`** (base = A5 `Rm5_Lt5__A1`) ✗ | Yes | – | menu inc_last |
| 16 | Shift+F4, A6–A8 still selected | `Rm6_Lt5_`, `Rm7_Lt5_`, `Rm8_Lt5_` | **After any menu action focus moves to the tree row `Slot-05: Relays` and every Edit item is disabled** (highlight stays). JS `focus()` on the join does not help. After re-select (click A6 + Shift+Down ×2): `Rm6_Lt5__A1`, `Rm7_Lt5__A1`, `Rm8_Lt5__A1` ✓ (starts) | Yes, with re-select | `menu.Edit.auto_incr_first_disabled` (to assert) | NEW `Reselect Joins` (Select Join + Extend Selection Down) |
| 17 | F11, A6–A8 | `Rm5_Lt4_`, `Rm5_Lt3_`, `Rm5_Lt2_` | **`Rm5_Lt5__A0` ×3** (decrement floors at 0 → three identical names) ✗ | Yes | – | menu dec_last |
| 18 | Shift+F11, A6–A8 | `Rm4_Lt5_`, `Rm3_Lt5_`, `Rm2_Lt5_` | `Rm4_Lt5__A1`, `Rm3_Lt5__A1`, `Rm2_Lt5__A1` ✓ | Yes | – | menu dec_first |

Rule confirmed: the base is always the join **above** the (first) selected join, not the current value. Shift+F4 / Meta+F11 keys also had no effect.

## New locators
- None (`menu.Edit.auto_*`, `*_disabled`, `symbol_join*` correct).

## New keywords
- `Reselect Joins    ${symbol}    ${first_join}    ${count}` = Select Join + Extend Selection Down (needed before steps 16, 17, 18).

## Required changes to the draft `Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelaySignalAutoIncrement_CONSIM_853_23.robot`
1. `${DEVICE}` = `Fireplace (1 Maintained Relay)`; `Device Should Be On Port … device=(Generic) Fireplace (1 Maintained Relay)`.
2. Steps 16–18: the draft only checks `Selected Joins Should Be` – the menu items are **disabled** then and the click will fail/no-op. Add `Reselect Joins  Relays  A6  2` before each.
3. Expected values (Decision: behaviour → Excel). Excel expects `Lt` to change; the app changes `_A<n>`. Two options (ask user): (a) keep Excel prefixes → steps 6, 8, 15, 17 fail = documented finding (not a product bug – the signal name has a trailing number); (b) assert the app values: A2=`Rm5_Lt5__A2`, A3=`Rm6_Lt5__A2`, A4=`Rm6_Lt5__A1`, A5=`Rm5_Lt5__A1`, step 15 `…__A2/__A3/__A4`, 16 `Rm6/7/8_Lt5__A1`, 17 `Rm5_Lt5__A0`×3, 18 `Rm4/3/2_Lt5__A1`. **Recommended (b)** with a comment per step quoting the Excel value; or change the device prefix so the generated name ends in the Excel pattern – impossible, the app always adds `_A<n>`.
4. Step 6/10 comments: menu labels are "Auto Increment Last F4", "Auto Decrement Last ⌘F11" (not Option+F11).

## Mismatches / possible bugs
- Excel assumes the signal is `Rm5_Lt5_…` without a trailing number; generated names end with `_A<n>` → steps 6, 8, 15, 17 differ (test-design issue).
- Step 17: Auto Decrement Last on 3 joins gives three identical names `Rm5_Lt5__A0` (floor at 0, no warning) – **UX bug candidate** (duplicate signal created silently).
- Edit items disabled after each menu action (focus jumps to Solution Explorer) – minor UX issue; F-keys not deliverable by Playwright.

**Verdict:** Automatable **Yes** | flow works via Edit menu + re-select; 4 Excel values differ because of the `_A<n>` suffix (decide (a)/(b)) | covered: AutoIncrementOfFirstAndLastSymbol_CONSIM_3980 (generic) | effort S

## Test Scenarios

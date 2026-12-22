# CONSIM_853_16 – Negative: Verify the signal prefix refuses spaces and special characters

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_16 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-2 (re-checked), **B3-4** (`specs/CONSIM_853_shared.md`). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Negative – Verify the signal prefix refuses spaces and special characters |
| Control system | CP4N |
| Solution | AGT_853_16 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayPrefixValidation_CONSIM_853_16.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)` (stand-in) |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–3 | Launch, CP4N, Third-Party | listed | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Select Device Library Source ThirdParty |
| 4 | Double-click FIREPLACE | dialog with default | default `Generic Relay Control (x1) (cm)` ✓ | Yes | `io_relay.default_prefix_dialog` | Get Library Device XPath, Safe Double Click Element |
| 5 | `Lounge FP` | inline error, OK disabled | **no error, OK enabled** (`aria-disabled=false`) → FAIL (finding) | Yes | `io_relay.default_prefix_dialog_error`, `_ok_disabled` | Prefix Should Be Rejected (NEW) in Continue On Failure |
| 6 | `Lounge#FP` | inline error, OK disabled | **no error, OK enabled** → FAIL (finding) | Yes | same | same |
| – | (extra, live) | – | also accepted: `9Lounge`, `Lounge-FP`, `Lounge.FP`, `Lounge@FP`. Rejected only: empty and whitespace-only `' '` → "Text cannot be empty", OK `aria-disabled=true` | optional | `io_relay.default_prefix_dialog_error` | – |
| 7 | `Lounge_FP_9` | error gone, OK enabled | no error, OK enabled ✓ | Yes | – | Prefix Should Be Accepted (NEW) |
| 8 | OK | Relay 1 | `Port-01: (Generic) Fireplace (1 Maintained Relay)` ✓ | Yes | device_on_port | Handle Default Logic Prefix Dialog |
| 9 | Open module | signals start `Lounge_FP_9` | Relay_State = `Lounge_FP_9_A1` ✓; Relays A1 = same | Yes | symbol_join join=Relay_State | Open Module Symbol, Symbol Join Should Start With |
| 10 | Double-click GARAGE_DOOR | dialog | ✓ | Yes | – | – |
| 11 | `LoungeFP` | no error, OK enabled | ✓ | Yes | – | Prefix Should Be Accepted |
| 12 | OK | Relay 2, signals start `LoungeFP` | `Port-02: (Generic) Generic relay-controlled …`; Relay_State = `LoungeFP_A2` ✓ (app adds `_` before `A<n>`) | Yes | device_on_port port=02 | – |

## New locators
- none beyond existing `io_relay.default_prefix_dialog*` (verified correct, N-2).

## New keywords
- `Prefix Should Be Rejected` (input text, expect `label.label-error` visible + OK `aria-disabled='true'`).
- `Prefix Should Be Accepted` (no error label, OK enabled). Type with `Input Text` + small wait; verify input value before OK.

## Mismatches / possible bugs
- **Possible product bug:** the prefix dialog has **no character validation** – space, `#`, `-`, `.`, `@`, leading digit are accepted; signals become e.g. `Lounge_FP_A3` (space → `_`) / `Lounge#FP_A1` (N-2). Only empty text is rejected.

**Verdict:** Automatable **Yes** (expected FAIL at steps 5 and 6 = finding) | all 12 steps verified live | existing coverage: none | effort S

## Test Scenarios

# CONSIM_853_27 – Multiple instances of the same device

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_27 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-2, N-5, N-7, N-11, **B4-9** new.

| Field | Value |
|---|---|
| Title | Multiple Instances of the Same Device |
| Control system | CP4N |
| Solution | AGT_853_27 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelaySameDeviceTwice_CONSIM_853_27.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`, default prefix (not edited) |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_27, Third-Party, expand hardware tree | – | OK. **The tree must be fully expanded** (Slot-05 ports rendered) before the drop target exists | Yes | `#solution-explorer-pane li[aria-expanded=false]` | Expand Hardware Tree |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | Drag FIREPLACE onto Relay 1 | drop OK, default prefix | `can-drop`; drop → dialog 1.1 s, default `Generic Relay Control (x1) (cm)` ✓ | Yes | empty_port_row parent=`Slot-05: Relays` port=01 + `/div[@data-ridetype=…]` | Drop IO Relay Device On Target, Target Border Should Be |
| 3 | OK (unchanged) | device on Relay 1, module | 0.43 s; `Port-01: (Generic) Fireplace (1 Maintained Relay)`, `S-1 : Generic Relay Control (x1) (cm)` ✓ | Yes | device_on_port | Handle Default Logic Prefix Dialog prefix=${None} button=OK |
| 4 | Drag again onto Relay 2 | drop OK | `can-drop`, dialog 0.76 s, same default ✓ | Yes | port=02 | same |
| 5 | OK | Relay 2, no collision warning | `Port-02: …`, `S-2 : Generic Relay Control (x1) (cm)`; no dialog / toast ✓ | Yes | `io_relay.open_dialog` count 0, toast count 0 | – |
| 6 | Inspect modules / signals | distinct instances, unique names | modules differ only by `S-1` / `S-2`; Relays A1=`Generic_Relay_Control_(x1)_(cm)_A1`, A2=`…_A2` (spaces → `_`) ✓ | Yes | programming_children; symbol_join A1/A2 | Programming Module Count Should Be 2, Join Should Show Signal |
| 7 | Compile | 0 errors, no duplicates | Make Complete S-1, S-2 → Build 1.46 s → "Compile was successful.", "SimplModules: 2", no warnings ✓ | Yes | build_success | Make All Modules Complete, Compile And Verify Success |

## New locators / keywords
- None (all from batches 1–3).

## Mismatches / possible bugs
- Module tree names are identical apart from the `S-n` number (Excel "unique instance identifiers" = S-n) – OK.
- Do not hard-code S-n beyond this simple flow (B2-9).

**Verdict:** Automatable **Yes** | all steps verified, expected PASS | covered: none (853_03 uses typed prefixes) | effort S

## Test Scenarios

# CONSIM_853_08 – Negative: Verify rejected drops route no signals and full relay ports compile

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_08 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-7, N-11, B2-12). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Negative – Verify rejected drops route no signals and full relay ports compile |
| Control system | CP4N |
| Solution | AGT_853_08 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayRejectedDropNoSignals_CONSIM_853_08.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–3 | Launch, CP4N, Third-Party | listed | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 4 | Drag Fireplace, release on Versiport 1 | nothing added, Versiport 1 empty | `Slot-04 › Port-01: ` = `cant-drop`; drop: no dialog, no toast, nothing, Undo/Redo stay disabled ✓ | Yes | port_drop_target parent=`Slot-04: I/O Ports` port=01 port_type=`` | Close All Toasts, Start Drag…, Drop Dragged Item, Port Should Be Empty |
| 5 | Open Versiports symbol | no join shows a signal | `I/O Ports`, 56 joins all empty (scrolled through all) ✓ | Yes | `io_relay.symbol_programmed_joins` symbol=`I/O Ports` = 0 (scroll, virtualised) | Open Slot Symbol Detail View, Symbol Should Have No Signals (+ scroll) |
| 6 | Double-click Fireplace, OK | Relay 1 | `Slot-05 › Port-01: (Generic) Fireplace (1 Maintained Relay)` ✓ (click `Slot-05: Relays` row first) | Yes | device_on_port | Select Tree Row, Add IO Relay Device Via Double Click |
| 7 | Programming | module has no incomplete sign | **`*!* S-1 : Generic Relay Control (x1) (cm)`** – Incomplete (N-5) | Yes – Excel check FAILS (M-incomplete) | `//div[@id='S-1 : Generic Relay Control (x1) (cm)']//span[@title='Incomplete']` | NEW Module Should Not Be Incomplete |
| 8 | No Fireplace logic symbol | only module | only `S-1 …` ✓ | Yes | programming_children | Programming Module Count Should Be 1 |
| 9 | Double-click Fireplace ×7, OK | Relay 2–8 | Port-02..08 filled, S-1..S-8 ✓ | Yes | device_on_port | FOR Add IO Relay Device Via Double Click |
| 10 | Open Relays symbol | A1 and A8 show Fireplace signals | A1..A8 = `Generic_Relay_Control_(x1)_(cm)_A1.._A8` ✓ (adds in port order on an empty slot) | Yes | symbol_join join=A1/A8 | Join Should Show Signal |
| 11 | F12 compile | success, 0 Errors | Same as 853_07: F12 not sendable → toolbar Build; needs Make Complete on all 8 modules first, then "Compile was successful." (SimplModules 8, no warnings) | Yes | `io_relay.build_success` | Make All Modules Complete (new), Compile And Verify Success |
| 12 | Each module vs Relays joins | each module signal = exactly one join | S-n Relay_State = `…_A<n>`, n=1..8, each on a different join ✓ | Yes | module: `io_relay.symbol_join` symbol=`Generic Relay Control (x1) (cm)` join=Relay_State (one module open at a time) | Open Device Module, Get Join Signal Text, FOR loop + Should Be Equal |

## New locators
- none new (853_03/07 ones).

## New keywords
- Module Should Not Be Incomplete; Make All Modules Complete; Open Device Module.

## Mismatches / possible bugs
- M-incomplete: relay modules are always `*!*` after the add (Excel step 7 says no sign). Compile requires Make Complete (N-11).
- F12 → toolbar Build; no "0 Errors" line.
- Step 12 works only because devices were added in port order on an empty slot (see B2-1 in shared.md).

**Verdict:** Automatable **Yes** (expected FAIL at step 7 = incomplete module; compile after Make Complete) | all 12 steps verified live | existing coverage: none | effort S

## Test Scenarios

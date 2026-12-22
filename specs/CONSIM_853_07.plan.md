# CONSIM_853_07 – Verify module signals route to card symbol joins and the program compiles

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_07 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-6 symbols, N-11 compile, B2-1, B2-11, B2-12). Stand-in DOOR_SENSOR (N-1). Assert rule as in 853_03.

| Field | Value |
|---|---|
| Title | Verify module signals route to card symbol joins and the program compiles |
| Control system | CP4N |
| Solution | AGT_853_07 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayModuleSignalRoutingCompile_CONSIM_853_07.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; DOOR_SENSOR=`Generic digital input (Digital Input Control)`; MANUAL_SIG=`Manual_Sig` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, CP4N | Opens | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 3 | Open Relays slot symbol | 8 relay joins, no signals | Title `Relays`; inputs A1..A8 (+ outputs A1_F..A8_F), all empty ✓ | Yes | `io_relay.symbol_title` symbol=Relays; `io_relay.symbol_join` join=A1..A8 | Open Slot Symbol Detail View, Symbol Should Have No Signals |
| 4 | Type `Manual_Sig` on Relay 1, Enter | A1 shows `Manual_Sig` | Click `div[data-rideid='signal_A1']` → focus `input#join_inputField_<n>_I1L1`; type + Enter → A1=`Manual_Sig` (class `route-status-error-cell`) ✓; title gets `*` | Yes | symbol_join join=A1 | Type Signal On Join |
| 5 | Third-Party | listed | OK | Yes | – | Get Library Device XPath |
| 6 | Double-click Fireplace, OK | Fireplace on Relay 1 | (Close symbols, click `Slot-05: Relays` row first.) `Slot-05 › Port-01: (Generic) Fireplace (1 Maintained Relay)` ✓ | Yes | device_on_port | Select Tree Row (853_01), Add IO Relay Device Via Double Click |
| 7 | Open Relays symbol | A1 shows the Fireplace signal **instead of** `Manual_Sig` | **A1 still `Manual_Sig`; the Fireplace signal `Generic_Relay_Control_(x1)_(cm)_A2` went to A2** (first empty join, B2-1). Module Relay_State = `…_A2` → the device on Relay 1 drives join Relay 2 | Yes – Excel check FAILS (possible bug B2-1) | symbol_join join=A1 / A2 | Join Should Show Signal A1 `Generic_Relay_Control_(x1)_(cm)_A1` (fails) |
| 8 | Programming: Fireplace symbol? | only the module | `S-1 : Generic Relay Control (x1) (cm)` only ✓ | Yes | programming_children | Programming Module Count Should Be 1 |
| 9 | Drag Door Sensor → Versiport 1, OK | Door Sensor on Versiport 1 | `Slot-04: I/O Ports › Port-01: ` = `can-drop`; dialog default `dig_input_x1_v1.1 (cm)`; `Port-01: (Generic) Generic digital input (Digital Input Control)`, module `S-2 : dig_input_x1_v1.1 (cm)` (complete) ✓ | Yes | port_drop_target parent=`Slot-04: I/O Ports` port=01 port_type=`` | Drop IO Relay Device On Target |
| 10 | Open Versiports symbol; digital input 1 / an_in1 | di 1 shows signal; an_in1 analog… | Title `I/O Ports`, 56 joins (o1..o8, pu-disable1..8, MinChange1..8 (+_F), outputs i1..i8). **i1=`dig_input_x1_v1.1_(cm)_i1`**, pu-disable1=`dig_input_x1_v1.1_(cm)_pu-disable1`. No `di1` / `an_in1` joins; analog not possible on CP4N (N-4) | Partial: i1 yes; an_in1 part `# Not possible on CP4N (analog devices rejected)` | symbol_join symbol=`I/O Ports` join=i1 (virtualised: scroll `div[id^='DefaultSymbol']`) | Open Slot Symbol Detail View, NEW Scroll Symbol To Join, Join Should Show Signal |
| 11 | Drag Fireplace → Relay 8 | Prefix dialog | `can-drop`, dialog ✓ | Yes | port_drop_target port=08 | Drop IO Relay Device On Target |
| 12 | OK | Fireplace on Relay 8 | `Port-08: (Generic) Fireplace (1 Maintained Relay)`, `S-3` ✓ | Yes | device_on_port | Device Should Be On Port |
| 13 | Open Relays symbol | A8 holds the new signal, still 8 joins | **A8 empty; signal `…_A3` on A3** (B2-1). 8 joins (A1..A8) ✓ | Yes – A8 check FAILS (B2-1) | symbol_join join=A8; count `…//div[starts-with(@data-rideid,'signal_A') and not(contains(@data-rideid,'_F'))]` = 8 | Join Should Show Signal, NEW Symbol Input Join Count Should Be |
| 14 | Programming | 3 modules, no incomplete sign | 3 modules ✓; the 2 relay modules show `*!*` (Incomplete); dig_input complete | Yes – "no incomplete" FAILS before Make Complete (N-11) | `//div[@id='{row}']//span[@title='Incomplete']` | Programming Module Count Should Be 3 |
| 15 | Save | no unsaved mark | toolbar Save → title `Crestron Construct - AGT_853_07` ✓ | Yes | tool_bar_save_button | Save Program Via Toolbar |
| 16 | F12 compile | success, 0 errors | F12 from the test tools did nothing (native accelerator; Build menu shows "Build the Solution F12"). Toolbar Build → "Build Finished with Errors: There are incomplete symbols…". After right-click › Make Complete on S-1 and S-3 (device rows lose `*!*` too) → **"Compile was successful."** with `WARNING (LGCMCVT102) Signal "Manual_Sig" has no driving source.`, `NOTICE (LGCMCVT103) Signal "dig_input_x1_v1.1_(cm)_i1" has no destination.`, SimplModules 3. No "0 Errors" line | Yes (Make Complete + toolbar Build) | `io_relay.build_success`; `solution_explorer.programming.make_complete` | NEW Make All Modules Complete, Compile And Verify Success (toolbar fallback) |
| 17 | DELETE Fireplace Relay 8 | removed, Relay 8 empty | Dialog YES → `Port-08: `, 2 modules ✓ | Yes | delete_device_dialog.* | Delete Hardware Device |
| 18 | Compile again | no errors | "Compile was successful." + new `WARNING (LGCMCVT102) Signal "Generic_Relay_Control_(x1)_(cm)_A3" has no driving source.` (orphan from the deleted device, B2-2) ✓ | Yes | build_success; `console_output_build_with_errors` absent | Compile And Verify Success |

## New locators
- `io_relay.join_input`: `//input[starts-with(@id,'join_inputField_')]` (focused input after clicking a join).
- `io_relay.symbol_input_joins`: `//div[contains(@class,'title-panel') and @title='{symbol}']/ancestor::div[starts-with(@id,'DefaultSymbol')][1]//div[starts-with(@data-rideid,'signal_A') and not(contains(@data-rideid,'_F'))]`
- `io_relay.build_warning`: `//div[contains(@id,'console-output-id') and contains(.,'{text}')]`

## New keywords
- Make All Modules Complete (right-click › Make Complete on every `*!*` module under Programming).
- Scroll Symbol To Join (scroll `div[id^='DefaultSymbol']` until `signal_{join}` is rendered).
- Symbol Input Join Count Should Be.

## Mismatches / possible bugs
- **B2-1 (possible bug):** the default-logic signal goes to the **first empty join**, not the device's port join: Fireplace on Relay 1 → A2 (A1 had Manual_Sig, not replaced); Fireplace on Relay 8 → A3. Steps 7 and 13 fail.
- M-compile: relay modules are incomplete → compile needs Make Complete (N-11); step 14 "no incomplete sign" fails before that. F12 cannot be sent → toolbar Build.
- M10 (kept): I/O symbol has i1..i8, no `di1`/`an_in1`; analog part of step 10 impossible on CP4N.
- No "0 Errors" text; assert "Compile was successful" and absence of "Build Finished with Errors".

**Verdict:** Automatable **Yes** (expected FAIL at 7, 13 = B2-1, and 14 before Make Complete; analog half of 10 skipped) | all 18 steps verified live | existing coverage: none | effort M

## Test Scenarios

# CONSIM_853_30 – Versiport mode conflict validation (Digital vs Analog)

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_30 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-4, N-7, **B4-12** new.

| Field | Value |
|---|---|
| Title | Versiport Mode Conflict Validation (Digital vs. Analog) |
| Control system | CP4N |
| Solution | AGT_853_30 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/VersiportModeConflict_CONSIM_853_30.robot |
| Test data | ANALOG=`Generic analog input (Analog Input Control)` (Temperature Sensor stand-in); DOOR_SENSOR=`Generic digital input (Digital Input Control)` (stand-in), prefix `Door_` |

**Mode property check:** there is **no Digital/Analog mode setting** anywhere: empty I/O port → Properties pane is empty; `Slot-04: I/O Ports` → General (Type, Name, Description, Comment, Extended Comment); digital-input device → General (Type, Name, Description, Manufacturer, Device Type, Comment, Extended Comment, Filename), Connection (Full Address, Connected To), I/O Ports › Port 01..08. Context menus (empty port, device) have no mode item.

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_30, Third-Party, expand tree | – | OK | Yes | existing | – |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | Select V1, Property Grid, mode = Digital Input | mode confirmed | **No mode property** (see above) → `# Not possible: no Versiport mode property in this build` | No (comment) | `property_grid_properites.general_property` (absent for an empty port) | – |
| 3 | Drag analog device over V1 | red / prompt | `cant-drop` (analog is rejected on every CP4N target, not because of a mode) | Comment per Decision (analog); optional negative check | empty_port_row parent=`Slot-04: I/O Ports` + `/div` | (optional) Target Border Should Be cant-drop |
| 4 | Release | rejected, no mixed state | nothing added, no dialog, no toast ✓ | Comment per Decision; optional check | – | (optional) Drop Dragged Item, Port Should Be Empty |
| 5 | Drag DOOR_SENSOR onto V1 | green, prefix dialog | `can-drop`, dialog default `dig_input_x1_v1.1 (cm)`, device on the port, module `dig_input_x1_v1.1 (cm)` ✓ (walked on Port-01 and Port-02) | Yes | empty_port_row, device_on_port | Drop IO Relay Device On Target, Handle Default Logic Prefix Dialog |
| 6 | Compile | 0 errors | dig_input complete → Build 1.43 s → "Compile was successful." ✓ | Yes | build_success | Compile And Verify Success |

## New locators / keywords
- None.

## Mismatches / possible bugs
- Excel premise (configurable Versiport mode) does not exist in this build – steps 2–4 cannot test a mode conflict. Steps 3–4 still show the "rejected" outcome, but for a different reason (analog never accepted, N-4/B4-7). Ask the user whether to keep 3–4 as negative checks (recommended, cheap) or comment only (Decision default for analog).

**Verdict:** Automatable **Partial** | step 2 impossible (no mode property), analog steps comment/optional, steps 5–6 Yes | covered: digital drop in 853_07/13 | effort S

## Test Scenarios

# Project conventions (verified 3 Dec 2026 against the 162 tests in `Tests/`, r94770)

Numbers in brackets = how many of the 162 test files do it.

## Files
- **User-story functional scripts** (everything the agent team generates): `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/<ShortName>_CONSIM_<story>_<NN>.robot`, e.g. `Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/`. `<Feature_Name>` = short Title_Case name of the story (from the Excel `Test Repository Path` / story title). One folder per story; shared keywords still go to `Resources/Keywords/<Feature>.robot`, locators to `Data/xpath.yaml`. Regression tests made later from these keep using the area folders below.
- Regression tests: one test per file: `Tests/<Area>/<ShortName>_CONSIM_<id>.robot` (or `<ShortName>_<N>_CONSIM_<id>.robot` for a series, e.g. `DuplicateDeviceProgramming_1_CONSIM_6533`).
  Areas: Application_Menu, Application_Operations, Application_Toolbar, Common_Application_Behavior, Compile, Duplicate_Device_Programming, GUI_Extenders, Hardware, Legacy_Crestron_Modules, New_Project, Panes, Programming, Right_Click_Support, SIMPL_Non_Functional_Requirments, SaveAs, Simple_Windows_Import, Tab_Control.
- Suite name becomes `<ShortName> CONSIM <id>` → run with `--suite "*CONSIM <id>"` (that is what `agents/tools/run_robot.py` does).

## Layout (real example: `Tests/Hardware/AddDMAndConfigureStandalone_CONSIM_5270.robot`)
```robot
*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5270
${PROJECT_NAME}                                                                              CONSIM_5270


*** Test Cases ***
Add DM and Configure Standalone
    [Tags]                                                                                   regression    hardware    vm2    run4    tag1

    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system CP4
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    #Step 2 - In device library > ... add devices ... and verify if the devices are added or not.
    # (long manual step text continues on '# ' lines)
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2
```

### Column alignment
- **Wide style [153]**: keyword at 4-space indent, first argument starts at a fixed column; `...` continuation lines align arguments to the same column.
  - Column (0-based) of the first argument: **93** in most files [64], **98** in others [29]. Hardware: 93 [11] / 98 [7]; Panes: 93 [11] / 98 [5].
  - Rule: copy the column of the neighbouring files in the same folder; default **93**.
  - Inside a test, short helper lines (`${x}=    Custom Dynamically Change the XPath` + `...    ` lines) are often written compact with 4 spaces – both are accepted.
- **Compact style [9]** (newest tests 6514–6518, 6548–6551): everything separated by 4 spaces, plus `Documentation    CONSIM-<id>: ...` in Settings. Only use when the user asks.

### Sections
- Settings: `Resource` lines only (+ rare `Library` for a Utils .py).
  - 1 Resource line [93], 2+ lines [69]. Most used: `Resources/Helper/Helpers.robot` [76], `Resources/Keywords/CompilationLogic.robot` [61], `Resources/Keywords/Hardware.robot` [24], `ToolbarMenu.robot` [15], `import.robot` [14]. Hardware/device tests: `CompilationLogic.robot` + `Hardware.robot`.
  - `Helpers.robot` already loads SeleniumLibrary, `Data/xpath.yaml`, `Data/path.yaml`, `Data/shadowRoot.yaml` and imports `ApplicationLaunchSelenium`, `CreateProjectSelenium`, `Hardware`, `Routing`, `UIValidations`, `SymbolExpansion`.
- Variables: always `${CONTROL_SYSTEM}`, `${SOLUTION_NAME}`, `${PROJECT_NAME}` [144], upper-case names for extra data. Control systems used: CP4 [56], MC4 [50], PRO4 [14], CP4N [11], AV3 [9].
- Test name = readable title (Title Case words), one test per file.
- `[Tags]` then `[Teardown]    Close All Browsers` [154] (Helpers wrapper: closes Selenium + stops Construct). Wide-style files usually leave blank lines between them.
- `Launch CCIDE Application` is the first line of the body and is **not** numbered.
- `#Step N - <text from the manual test case>` before each step [1786 of ~1940 step comments]; long step text continues on following `# ` lines.
- **Every new test (user, 22 Dec 2026):** the step comment is the Excel text word for word, and the Excel expected result follows on its own line, so the test can be reviewed without the Excel:
  `#Step N - <Action>` then `# Expected: <Expected Result>`. Notes about the app go below on `# (...)` lines. No Excel step may be missing.
- `#Step 1` is usually "Create a new solution ..." → `Custom Create SIMPLE Solution` with `programming_type=Audio_Distribution` [159].

### Tags
- **User-story functional scripts:** exactly 2 tags – `functional    CONSIM-<story>` (e.g. `[Tags]    functional    CONSIM-853`). No `regression`/area/`vm`/`run`/`tagN` tags (those are only for regression tests in `Tests/<Area>/`). Run one story: `robot -i CONSIM-853 Tests`; all functional scripts: `-i functional`.
- 5 tags [129] or 6 [32]: `regression    <area>    vm1|vm2    run1..run4    tag1..tag6`.
- Area tags: `application_operation`, `panes`, `hardware`, `programming`, `simpl_win_import`, `compile`, `right_click_support`, `gui_extenders`, `common_application_behavior`, `application_menu`, `new_project`, `SIMPL_Non_Func`, ...; optional feature tag (e.g. `add_multiple_devices`) or `known_failure_<date>`.
- **New regression tests:** only `regression` while writing and healing. The other tags are chosen with the user after the results (`AGENTS.md` → Two kinds of work), so the machines stay balanced.

Regression tests per machine slot (22 Dec 2026, 160 tests; refresh with `python agents/tools/tag_counts.py` after every new test):

| | run1 | run2 | run3 | run4 | Total |
|---|---|---|---|---|---|
| vm1 | 13 | 16 | 23 | 22 | 74 |
| vm2 | 27 | 24 | 17 | 18 | 86 |
| Total | 40 | 40 | 40 | 40 | |

tag1: 26 · tag2: 26 · tag3: 27 · tag4: 27 · tag5: 27 · tag6: 27 → emptiest slot: `vm1    run1    tag1`

### Sandbox names
- `${SOLUTION_NAME}` / `${PROJECT_NAME}` = `AGT_<id>` while developing (runner deletes only `AGT_*`); switch to `CONSIM_<id>` only in the final review copy.

## Locators
- New XPath goes in `Data/xpath.yaml` under `CCIDE_Locators:` → `<section>:` (e.g. `devices`, `solution_explorer: hardware:`, `property_grid_properites`, `signals`, `<name>_dialog`) → `<name>:`; used as `${CCIDE_Locators}[section][name]` (sometimes prefixed `xpath:`).
- Shadow-DOM elements (dock-manager panes/tabs) go in `Data/shadowRoot.yaml` under `CCIDE_ShadowRoot:` as a JS `document.querySelector(...).shadowRoot...` path, used as `dom:${CCIDE_ShadowRoot}[name]`.
- Dynamic locators: placeholder `{name}` / `{slot}` / `{num}` in the YAML + `Custom Dynamically Change the XPath    <locator>    replacing_value={name}    new_value=<x>`.
- Reality: ~830 lines in old tests still hard-code XPath (`docs/notes/xpath-audit-2026-10-13.md`). **New** code must not (constitution III).
- Prefer stable attributes seen in the app: `@id` (tree rows use ids like `Slot-04: I/O Ports`), `@data-rideid`, `@title`, `aria-label`. For ids with spaces/colons use exact-id matches, not `contains()`. Avoid index-based XPath.
- Playwright locators found by the agents must be translated to one of the above.

## Keywords
- Reuse first (search `Resources/Keywords/*.robot`, `Resources/Helper/Helpers.robot`). Device/hardware ones: `Toggle Hardware Expand`, `Toggle Ethernet Slot Expand`, `Add Device`, `Add Devices` (Helpers); `Add Device To Slot Via Double Click / Via Right Click`, `Add Device To Empty COM Port Via Double Click` (AddDevice.robot); `Verify Add Device`, `Hardware Context Menu Add Device Validation` (Hardware.robot); `Expand Tree Node By XPath`.
- Generic: `Launch CCIDE Application`, `Custom Create SIMPLE Solution`, `Close All Browsers`, `Custom Dynamically Change the XPath`, `Safe Click Element`, `Wait For Kendo Overlay To Clear`.
- New keywords go in the matching `Resources/Keywords/<Feature>.robot`, with `[Documentation]`.
- Keys: write `SeleniumLibrary.Press Keys    <locator|${None}>    CTRL+a    BACKSPACE` like existing tests; `Resources/Utils/mac_compat.py` maps them on Mac – do not add your own key mapping.
- Waits: action → `Wait Until Element Is Visible ... 10s` → assert. Short `Sleep 1s` after actions is common; avoid long fixed sleeps.

## Known traps (see docs/knowledge/05_Problems_and_Fixes.md, docs/notes/05_Lessons_From_CONSIM_5828.md)
- Leftover solutions with the same name → "already exists" (runner clears `AGT_*`).
- Stale elements after Blazor re-render → re-find, `Wait Until Keyword Succeeds`.
- Collapsed tree rows hide children from the DOM → expand first.
- Focus is lost after closing a dialog → click an element before sending shortcuts.
- Native macOS dialogs are not in the DOM.
- Two Construct instances hang solution creation.
- `Run Keyword And Ignore Error` around a step hides the real failure.

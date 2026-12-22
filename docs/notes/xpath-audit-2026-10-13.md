# Hardcoded XPath audit — 2026-10-13

## Result

**1,157 active source lines in 100 Robot files contain literal XPath expressions or structural fragments outside the central locator YAML.**

- Test sources: **831 lines in 79 files**.
- Shared resources: **326 lines in 21 files**.
- Comments/documentation: **68 additional lines in 24 files**, excluded from the active total.
- Scanned **184 Robot/resource files** and **24 utility scripts** (15 Python, 7 JavaScript, 2 PowerShell). No literal XPath matches were detected in those standalone utility scripts; passing an XPath argument to an evaluation API is not itself a violation.
- Only these audit documents were added. No automation source or locator definitions were changed, and no application/tests were run.

The complete per-file, 1-based line inventory is in [xpath-audit-2026-10-13.json](xpath-audit-2026-10-13.json). Its `active` array contains all findings; `comments_or_documentation` keeps inactive examples separate. Paths in that data are relative to the workspace root. The file links below jump to the first matching line, not every occurrence.

## What was counted

1. Full literal selectors passed directly to keywords, with or without an `xpath:` prefix.
2. Literal selectors assigned through `Set Variable` or the variables table. Moving an XPath to a local variable does **not** centralize it.
3. Literal selectors with dynamic values such as `${device_name}` inside them.
4. Hardcoded structure appended to YAML/variable locators: `/span`, `//parent::...`, or `[contains(...)]`. These are **partially centralized**, rather than wholly independent of YAML, but still leave locator structure in scripts.
5. XPath literals embedded inside JavaScript strings in Robot code.

Pure `${CCIDE_Locators}[...]` references and references to a previously computed locator were not counted unless the same expression added literal XPath structure. Generic positional indexing alone was not counted. CSS, ID and Shadow DOM selectors are outside this XPath-specific audit.

Counts are **matching source lines**, not unique XPath values, number of selector expressions, or number of runtime executions. A repeated selector is counted on each source line where its literal is written; subsequent variable-only uses are not counted again.

## Current file: Add Device keywords

There are **14 matching lines** in [Resources/Keywords/AddDevice.robot](../Resources/Keywords/AddDevice.robot#L23).

| Pattern | Exact locations | Suggested treatment |
|---|---|---|
| First picker row: `(//div[@id='prompt-dlg-content'])[1]` | [23](../Resources/Keywords/AddDevice.robot#L23), [88](../Resources/Keywords/AddDevice.robot#L88), [156](../Resources/Keywords/AddDevice.robot#L156), [482](../Resources/Keywords/AddDevice.robot#L482), [544](../Resources/Keywords/AddDevice.robot#L544) | Centralize a first-item locator. There is a related indexed YAML selector, but it uses `*` and `${index}`; do not substitute blindly. |
| Slot toggle axes appended to `${slot_locator}` | [61](../Resources/Keywords/AddDevice.robot#L61), [126](../Resources/Keywords/AddDevice.robot#L126) | Use a parameterized YAML template while preserving the current slot scope. |
| Picker item selected by `@specname` | [232](../Resources/Keywords/AddDevice.robot#L232), [242](../Resources/Keywords/AddDevice.robot#L242), [262–263](../Resources/Keywords/AddDevice.robot#L262-L263), [624](../Resources/Keywords/AddDevice.robot#L624) | Reuse the existing `device_item` template and replace `{name}` through the existing dynamic-XPath helper. |
| Updated device tree node containing IP ID and name | [285](../Resources/Keywords/AddDevice.robot#L285) | Add/reuse a YAML template with both values as placeholders. |
| Device-scoped first input signal | [379](../Resources/Keywords/AddDevice.robot#L379) | Add/reuse a YAML template preserving the device scope and input join. |

Existing relevant YAML definitions:

- [Device-item template](../Data/xpath.yaml#L472): `${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][device_item]`.
- [Related indexed picker item](../Data/xpath.yaml#L474).
- [Related slot-toggle templates](../Data/xpath.yaml#L946-L947).

## Distribution

| Area | Affected files | Active matching lines |
|---|---:|---:|
| Shared helper | 1 | 166 |
| Feature keywords | 20 | 160 |
| Hardware tests | 15 | 338 |
| Pane tests | 13 | 173 |
| Application-operation tests | 25 | 156 |
| Windows-import tests | 7 | 76 |
| GUI-extender tests | 5 | 27 |
| Right-click tests | 4 | 26 |
| Programming tests | 3 | 17 |
| Compile tests | 3 | 10 |
| Legacy-module tests | 1 | 3 |
| Jenkins test source | 1 | 2 |
| Nonfunctional tests | 1 | 2 |
| New-project tests | 1 | 1 |
| **Total** | **100** | **1,157** |

## All affected files

Each link opens the **first** active finding. For **every** matching line in that file, use its `lines` array in [xpath-audit-2026-10-13.json](xpath-audit-2026-10-13.json).

### Shared resources — 21 files / 326 lines

| File — first finding | Matching lines |
|---|---:|
| [Resources/Helper/Helpers.robot](../Resources/Helper/Helpers.robot#L635) | 166 |
| [Resources/Keywords/AddDevice.robot](../Resources/Keywords/AddDevice.robot#L23) | 14 |
| [Resources/Keywords/ApplicationLaunchSelenium.robot](../Resources/Keywords/ApplicationLaunchSelenium.robot#L270) | 1 |
| [Resources/Keywords/CreateProjectSelenium.robot](../Resources/Keywords/CreateProjectSelenium.robot#L41) | 5 |
| [Resources/Keywords/Cut.robot](../Resources/Keywords/Cut.robot#L457) | 4 |
| [Resources/Keywords/DeleteSignalGlobally.robot](../Resources/Keywords/DeleteSignalGlobally.robot#L29) | 14 |
| [Resources/Keywords/DeviceLibrary.robot](../Resources/Keywords/DeviceLibrary.robot#L139) | 1 |
| [Resources/Keywords/DragAndDropFolders.robot](../Resources/Keywords/DragAndDropFolders.robot#L70) | 2 |
| [Resources/Keywords/ExpandSymbol.robot](../Resources/Keywords/ExpandSymbol.robot#L39) | 23 |
| [Resources/Keywords/FolderValidaton.robot](../Resources/Keywords/FolderValidaton.robot#L104) | 29 |
| [Resources/Keywords/GlobalRename.robot](../Resources/Keywords/GlobalRename.robot#L33) | 6 |
| [Resources/Keywords/Hardware.robot](../Resources/Keywords/Hardware.robot#L42) | 1 |
| [Resources/Keywords/IncompleteSignal.robot](../Resources/Keywords/IncompleteSignal.robot#L24) | 6 |
| [Resources/Keywords/InvalidSignal.robot](../Resources/Keywords/InvalidSignal.robot#L190) | 9 |
| [Resources/Keywords/MultipleSelection.robot](../Resources/Keywords/MultipleSelection.robot#L26) | 13 |
| [Resources/Keywords/ProgrammingLibrary.robot](../Resources/Keywords/ProgrammingLibrary.robot#L100) | 3 |
| [Resources/Keywords/Routing.robot](../Resources/Keywords/Routing.robot#L181) | 3 |
| [Resources/Keywords/Solution.robot](../Resources/Keywords/Solution.robot#L342) | 5 |
| [Resources/Keywords/SpeedKey.robot](../Resources/Keywords/SpeedKey.robot#L73) | 6 |
| [Resources/Keywords/ToolbarMenu.robot](../Resources/Keywords/ToolbarMenu.robot#L161) | 6 |
| [Resources/Keywords/UIValidations.robot](../Resources/Keywords/UIValidations.robot#L45) | 9 |

### Application operations — 25 files / 156 lines

| File — first finding | Matching lines |
|---|---:|
| [Tests/Application_Operations/ArrowKeyLogicSymbols_CONSIM_4852.robot](../Tests/Application_Operations/ArrowKeyLogicSymbols_CONSIM_4852.robot#L101) | 6 |
| [Tests/Application_Operations/AutoIncrementOfFirstAndLastSymbol_CONSIM_3980.robot](../Tests/Application_Operations/AutoIncrementOfFirstAndLastSymbol_CONSIM_3980.robot#L203) | 1 |
| [Tests/Application_Operations/CommentOutSymbol_CONSIM_3282.robot](../Tests/Application_Operations/CommentOutSymbol_CONSIM_3282.robot#L252) | 3 |
| [Tests/Application_Operations/ContractSymbolValidation_CONSIM_3284.robot](../Tests/Application_Operations/ContractSymbolValidation_CONSIM_3284.robot#L131) | 2 |
| [Tests/Application_Operations/CopyPasteInSameAndDifferentSolution_CONSIM_3982.robot](../Tests/Application_Operations/CopyPasteInSameAndDifferentSolution_CONSIM_3982.robot#L456) | 1 |
| [Tests/Application_Operations/CopyPasteSignalsAndParameters_CONSIM_4315.robot](../Tests/Application_Operations/CopyPasteSignalsAndParameters_CONSIM_4315.robot#L216) | 2 |
| [Tests/Application_Operations/CopyPasteSymbol_CONSIM_3529.robot](../Tests/Application_Operations/CopyPasteSymbol_CONSIM_3529.robot#L131) | 9 |
| [Tests/Application_Operations/CopySignalFromInputToOutput_CONSIM_3977.robot](../Tests/Application_Operations/CopySignalFromInputToOutput_CONSIM_3977.robot#L82) | 8 |
| [Tests/Application_Operations/CutPaste_CompatUndo_CONSIM_5840.robot](../Tests/Application_Operations/CutPaste_CompatUndo_CONSIM_5840.robot#L178) | 18 |
| [Tests/Application_Operations/CutPaste_JoinQueueRouting_CONSIM_5838.robot](../Tests/Application_Operations/CutPaste_JoinQueueRouting_CONSIM_5838.robot#L157) | 4 |
| [Tests/Application_Operations/CutPaste_MultiDeviceMultiSelect_CONSIM_5839.robot](../Tests/Application_Operations/CutPaste_MultiDeviceMultiSelect_CONSIM_5839.robot#L265) | 2 |
| [Tests/Application_Operations/CutPaste_MultiJoinRules_CONSIM_5837.robot](../Tests/Application_Operations/CutPaste_MultiJoinRules_CONSIM_5837.robot#L212) | 14 |
| [Tests/Application_Operations/CutPaste_PartialCancel_CONSIM_5841.robot](../Tests/Application_Operations/CutPaste_PartialCancel_CONSIM_5841.robot#L203) | 3 |
| [Tests/Application_Operations/DeleteAnyLogicalSymbol_CONSIM_3287.robot](../Tests/Application_Operations/DeleteAnyLogicalSymbol_CONSIM_3287.robot#L75) | 9 |
| [Tests/Application_Operations/DeleteSignalAndParameter_CONSIM_3277.robot](../Tests/Application_Operations/DeleteSignalAndParameter_CONSIM_3277.robot#L98) | 15 |
| [Tests/Application_Operations/DeletSignalGlobally_CONSIM_3276.robot](../Tests/Application_Operations/DeletSignalGlobally_CONSIM_3276.robot#L167) | 5 |
| [Tests/Application_Operations/ExpandCollapseAllInputsOutputGroups_Part1_CONSIM_4615.robot](../Tests/Application_Operations/ExpandCollapseAllInputsOutputGroups_Part1_CONSIM_4615.robot#L80) | 3 |
| [Tests/Application_Operations/ExpandCollapseAllInputsOutputGroups_Part2_CONSIM_4616.robot](../Tests/Application_Operations/ExpandCollapseAllInputsOutputGroups_Part2_CONSIM_4616.robot#L77) | 3 |
| [Tests/Application_Operations/ExpandCollapseAllInputsOutputGroups_Part3_CONSIM_4617.robot](../Tests/Application_Operations/ExpandCollapseAllInputsOutputGroups_Part3_CONSIM_4617.robot#L89) | 7 |
| [Tests/Application_Operations/ExpandSymobolWithPromptValidation_CONSIM_3285.robot](../Tests/Application_Operations/ExpandSymobolWithPromptValidation_CONSIM_3285.robot#L76) | 11 |
| [Tests/Application_Operations/InsertSlashtoSIgnal_CONSIM_3530.robot](../Tests/Application_Operations/InsertSlashtoSIgnal_CONSIM_3530.robot#L24) | 7 |
| [Tests/Application_Operations/MakeSymbolComplete_CONSIM_3275.robot](../Tests/Application_Operations/MakeSymbolComplete_CONSIM_3275.robot#L128) | 11 |
| [Tests/Application_Operations/PasteSpecialExpansionOfSymbols_CONSIM_5287.robot](../Tests/Application_Operations/PasteSpecialExpansionOfSymbols_CONSIM_5287.robot#L414) | 1 |
| [Tests/Application_Operations/SearchAndReplace_CONSIM_3289.robot](../Tests/Application_Operations/SearchAndReplace_CONSIM_3289.robot#L120) | 5 |
| [Tests/Application_Operations/ViewEditSymbolComment_CONSIM_3983.robot](../Tests/Application_Operations/ViewEditSymbolComment_CONSIM_3983.robot#L253) | 6 |

### Hardware — 15 files / 338 lines

| File — first finding | Matching lines |
|---|---:|
| [Tests/Hardware/AddDeviceExtenders_CONSIM_4853.robot](../Tests/Hardware/AddDeviceExtenders_CONSIM_4853.robot#L146) | 15 |
| [Tests/Hardware/AddDMAndConfigureDMCIAndNAX_CONSIM_5274.robot](../Tests/Hardware/AddDMAndConfigureDMCIAndNAX_CONSIM_5274.robot#L68) | 16 |
| [Tests/Hardware/AddDMAndConfigureDMEndpoints_CONSIM_5271.robot](../Tests/Hardware/AddDMAndConfigureDMEndpoints_CONSIM_5271.robot#L38) | 45 |
| [Tests/Hardware/AddDMAndConfigureDMNetBladesAndCPU3_CONSIM_5272.robot](../Tests/Hardware/AddDMAndConfigureDMNetBladesAndCPU3_CONSIM_5272.robot#L84) | 42 |
| [Tests/Hardware/AddDMAndConfigureHDBT_CONSIM_5273.robot](../Tests/Hardware/AddDMAndConfigureHDBT_CONSIM_5273.robot#L70) | 43 |
| [Tests/Hardware/AddDMAndConfigureNVXXioEndpoints_CONSIM_5275.robot](../Tests/Hardware/AddDMAndConfigureNVXXioEndpoints_CONSIM_5275.robot#L40) | 38 |
| [Tests/Hardware/AddRFDevicesToProgram_CONSIM_3533.robot](../Tests/Hardware/AddRFDevicesToProgram_CONSIM_3533.robot#L46) | 15 |
| [Tests/Hardware/ATCAudioNet_CONSIM_5276.robot](../Tests/Hardware/ATCAudioNet_CONSIM_5276.robot#L60) | 12 |
| [Tests/Hardware/ATCAudioNetPart1_CONSIM_5277.robot](../Tests/Hardware/ATCAudioNetPart1_CONSIM_5277.robot#L58) | 10 |
| [Tests/Hardware/BasicConnectivityForDevice_CONSIM_2203.robot](../Tests/Hardware/BasicConnectivityForDevice_CONSIM_2203.robot#L34) | 2 |
| [Tests/Hardware/DMDevicesDumpUtility_CONSIM_4569.robot](../Tests/Hardware/DMDevicesDumpUtility_CONSIM_4569.robot#L68) | 44 |
| [Tests/Hardware/DMDevicesDumpUtilityPart1_CONSIM_4570.robot](../Tests/Hardware/DMDevicesDumpUtilityPart1_CONSIM_4570.robot#L61) | 12 |
| [Tests/Hardware/MultipleCategoryAndManufacturerOfIR_CONSIM_4619.robot](../Tests/Hardware/MultipleCategoryAndManufacturerOfIR_CONSIM_4619.robot#L47) | 7 |
| [Tests/Hardware/MultipleCategoryAndManufacturerOfIR_CONSIM_4620.robot](../Tests/Hardware/MultipleCategoryAndManufacturerOfIR_CONSIM_4620.robot#L46) | 8 |
| [Tests/Hardware/ValidationOfTypeAndManufacturer_CONSIM_4621.robot](../Tests/Hardware/ValidationOfTypeAndManufacturer_CONSIM_4621.robot#L20) | 29 |

### Panes — 13 files / 173 lines

| File — first finding | Matching lines |
|---|---:|
| [Tests/Panes/CresnetDevicesPropertyGrid_CONSIM_4382.robot](../Tests/Panes/CresnetDevicesPropertyGrid_CONSIM_4382.robot#L29) | 13 |
| [Tests/Panes/DM_MD_64_propertyGrid_CONSIM_4384.robot](../Tests/Panes/DM_MD_64_propertyGrid_CONSIM_4384.robot#L36) | 5 |
| [Tests/Panes/DragAndDropLogic_CONSIM_2281.robot](../Tests/Panes/DragAndDropLogic_CONSIM_2281.robot#L83) | 5 |
| [Tests/Panes/DragAndDropModule_CONSIM_3297.robot](../Tests/Panes/DragAndDropModule_CONSIM_3297.robot#L81) | 26 |
| [Tests/Panes/EthernetDevicesPropertyGrid_CONSIM_4383.robot](../Tests/Panes/EthernetDevicesPropertyGrid_CONSIM_4383.robot#L93) | 5 |
| [Tests/Panes/HardwarePropertyGrid_CONSIM_4377.robot](../Tests/Panes/HardwarePropertyGrid_CONSIM_4377.robot#L198) | 4 |
| [Tests/Panes/IRDevicesProgrammingWithLogics_CONSIM_4623.robot](../Tests/Panes/IRDevicesProgrammingWithLogics_CONSIM_4623.robot#L58) | 27 |
| [Tests/Panes/IRDevicesProgrammingWithTSW1070_CONSIM_4622.robot](../Tests/Panes/IRDevicesProgrammingWithTSW1070_CONSIM_4622.robot#L42) | 26 |
| [Tests/Panes/ProgramMgrLibWithModuleSupport_CONSIM_3295.robot](../Tests/Panes/ProgramMgrLibWithModuleSupport_CONSIM_3295.robot#L34) | 11 |
| [Tests/Panes/ProgrammingPropertyGrid_CONSIM_4378.robot](../Tests/Panes/ProgrammingPropertyGrid_CONSIM_4378.robot#L134) | 18 |
| [Tests/Panes/SupportSignalRoutingPanePart1_CONSIM_4854.robot](../Tests/Panes/SupportSignalRoutingPanePart1_CONSIM_4854.robot#L37) | 7 |
| [Tests/Panes/SupportSignalRoutingPanePart2_CONSIM_4855.robot](../Tests/Panes/SupportSignalRoutingPanePart2_CONSIM_4855.robot#L34) | 15 |
| [Tests/Panes/SupportSignalRoutingPanePart3_CONSIM_4856.robot](../Tests/Panes/SupportSignalRoutingPanePart3_CONSIM_4856.robot#L194) | 11 |

### Windows import — 7 files / 76 lines

| File — first finding | Matching lines |
|---|---:|
| [Tests/Simple_Windows_Import/Import_DuplicateDeviceProgramming_CONSIM_6533.robot](../Tests/Simple_Windows_Import/Import_DuplicateDeviceProgramming_CONSIM_6533.robot#L244) | 10 |
| [Tests/Simple_Windows_Import/Import_SaveAsWithUILinks_CONSIM_6532.robot](../Tests/Simple_Windows_Import/Import_SaveAsWithUILinks_CONSIM_6532.robot#L183) | 7 |
| [Tests/Simple_Windows_Import/ImportTC_1_CONSIM_6525.robot](../Tests/Simple_Windows_Import/ImportTC_1_CONSIM_6525.robot#L321) | 1 |
| [Tests/Simple_Windows_Import/ImportTC_10_CONSIM_6535.robot](../Tests/Simple_Windows_Import/ImportTC_10_CONSIM_6535.robot#L89) | 33 |
| [Tests/Simple_Windows_Import/ImportTC_2_CONSIM_6526.robot](../Tests/Simple_Windows_Import/ImportTC_2_CONSIM_6526.robot#L125) | 4 |
| [Tests/Simple_Windows_Import/ImportTC_4_CONSIM_6528.robot](../Tests/Simple_Windows_Import/ImportTC_4_CONSIM_6528.robot#L79) | 5 |
| [Tests/Simple_Windows_Import/ImportTC_6_CONSIM_6530.robot](../Tests/Simple_Windows_Import/ImportTC_6_CONSIM_6530.robot#L84) | 16 |

### Remaining areas — 19 files / 88 lines

| File — first finding | Matching lines |
|---|---:|
| [Tests/Compile/CompilationLogic_CONSIM_2205.robot](../Tests/Compile/CompilationLogic_CONSIM_2205.robot#L6) | 1 |
| [Tests/Compile/CompilerGroup1Validation2_CONSIM_2287.robot](../Tests/Compile/CompilerGroup1Validation2_CONSIM_2287.robot#L143) | 1 |
| [Tests/Compile/ModuleCompilation_CONSIM_3978.robot](../Tests/Compile/ModuleCompilation_CONSIM_3978.robot#L62) | 8 |
| [Tests/GUI_Extenders/SupportOfExternalCHDFiles_CONSIM_4611.robot](../Tests/GUI_Extenders/SupportOfExternalCHDFiles_CONSIM_4611.robot#L105) | 3 |
| [Tests/GUI_Extenders/SupportOfExternalCHDFiles_Part_1_CONSIM_4613.robot](../Tests/GUI_Extenders/SupportOfExternalCHDFiles_Part_1_CONSIM_4613.robot#L113) | 2 |
| [Tests/GUI_Extenders/UIProjectLinkingToUserInterfaceHardware_CONSIM_4608.robot](../Tests/GUI_Extenders/UIProjectLinkingToUserInterfaceHardware_CONSIM_4608.robot#L100) | 8 |
| [Tests/GUI_Extenders/UIProjectLinkingToUserInterfaceHardware_Part_2_CONSIM_4609.robot](../Tests/GUI_Extenders/UIProjectLinkingToUserInterfaceHardware_Part_2_CONSIM_4609.robot#L64) | 11 |
| [Tests/GUI_Extenders/UIProjectLinkingToUserInterfaceHardware_Part_3_CONSIM_4610.robot](../Tests/GUI_Extenders/UIProjectLinkingToUserInterfaceHardware_Part_3_CONSIM_4610.robot#L122) | 3 |
| [Tests/Jenkins_Test.robot](../Tests/Jenkins_Test.robot#L9) | 2 |
| [Tests/Legacy_Crestron_Modules/SIMPLPlusModules_CONSIM_4607.robot](../Tests/Legacy_Crestron_Modules/SIMPLPlusModules_CONSIM_4607.robot#L14) | 3 |
| [Tests/New_Project/InlineErrorValidationForDialogBoxes_CONSIM_5828.robot](../Tests/New_Project/InlineErrorValidationForDialogBoxes_CONSIM_5828.robot#L72) | 1 |
| [Tests/Programming/DeleteDevice_CONSIM_3298.robot](../Tests/Programming/DeleteDevice_CONSIM_3298.robot#L123) | 6 |
| [Tests/Programming/HamBurgerMenuRemoval_CONSIM_3526.robot](../Tests/Programming/HamBurgerMenuRemoval_CONSIM_3526.robot#L76) | 4 |
| [Tests/Programming/SignalColorValidation_CONSIM_3290.robot](../Tests/Programming/SignalColorValidation_CONSIM_3290.robot#L87) | 7 |
| [Tests/Right_Click_Support/DisableNoDrivingSource_CONSIM_3531.robot](../Tests/Right_Click_Support/DisableNoDrivingSource_CONSIM_3531.robot#L147) | 6 |
| [Tests/Right_Click_Support/EditSignalWithKeyboardAndMouse_CONSIM_4397.robot](../Tests/Right_Click_Support/EditSignalWithKeyboardAndMouse_CONSIM_4397.robot#L213) | 1 |
| [Tests/Right_Click_Support/FindNextNode_CONSIM_4393.robot](../Tests/Right_Click_Support/FindNextNode_CONSIM_4393.robot#L353) | 2 |
| [Tests/Right_Click_Support/ShowDetailsForLogicsDevicesAndModules_CONSIM_3981.robot](../Tests/Right_Click_Support/ShowDetailsForLogicsDevicesAndModules_CONSIM_3981.robot#L22) | 17 |
| [Tests/SIMPL_Non_Functional_Requirments/NewSymbolEditorDesign_CONSIM_4396.robot](../Tests/SIMPL_Non_Functional_Requirments/NewSymbolEditorDesign_CONSIM_4396.robot#L56) | 2 |

## Recommended cleanup order

1. **Reuse existing YAML templates first.** The Add Device `device_item` examples are a concrete starting point. Preserve quoting, attribute tests, scope, and placeholder semantics.
2. **Centralize shared-helper and keyword selectors**, then exercise representative callers. The helper has the largest single-file total, but also a broad regression risk.
3. **Address hardware tests as a group.** They account for 338 lines, including repeated DM slot/device selectors that should become parameterized templates rather than hundreds of distinct YAML entries.
4. **Then cover panes, application operations and imports.** Include local variable declarations and appended XPath fragments, not only direct Selenium calls.
5. **Treat comments separately.** Update or remove obsolete examples after active-code migration, without counting them as runtime fixes.

Do not bulk-replace every `//` occurrence: correct YAML references, DOM scope, repeated detail views, and dynamic placeholder replacement need to be preserved.

## Evidence and limitations

- Findings use the current working tree, including existing uncommitted changes. Source edits will make this dated line index stale.
- The installed RobotCode CLI could not complete discovery because the `listeners` setting in [robot.toml](../robot.toml) is a list, while that installed CLI expects a dictionary. Nothing was installed or reconfigured to work around it.
- The inventory therefore uses Robot Framework's source parser and targeted literal-pattern checks; it does not claim that every listed statement is reachable in a selected run or that arbitrary computed XPath strings can all be detected statically.
- Documentation, dependency directories, VCS metadata, archived solutions and generated results were excluded. Central YAML definitions are intentional and were not counted as violations.
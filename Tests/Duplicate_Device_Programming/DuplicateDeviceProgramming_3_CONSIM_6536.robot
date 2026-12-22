*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/SolutionSaveAs.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_6536
${PROJECT_NAME}                                                                              CONSIM_6536
${DDP3_TSW_DPAD_SIGNAL}                                                                      DDP3_TSW_DPAD_PRESS
${DDP3_TSW_GLOBAL_SIGNAL}                                                                    DDP3_TSW_GLOBAL_PRESS
${DDP3_DGE_DPAD_SIGNAL}                                                                      DDP3_DGE_DPAD_PRESS
${DDP3_DGE_GLOBAL_SIGNAL}                                                                    DDP3_DGE_GLOBAL_PRESS
${DDP3_COMMENTED_OUT_MARKER}                                                                 //span[contains(@title,'Symbol is commented out.')]

&{DDP3_DPAD}                                                                                 component=dpad         left=20    top=20     name=Dpad
&{DDP3_KEYPAD}                                                                               component=keypad       left=430   top=250    name=Keypad
&{DDP3_BUTTON_LIST}                                                                          component=button_list  left=30    top=300    name=Button List
&{DDP3_WIDGET_LIST}                                                                          component=widget_list  left=600   top=300    name=Widget List
@{DDP3_PAGE_COMPONENTS}                                                                      &{DDP3_DPAD}    &{DDP3_KEYPAD}    &{DDP3_BUTTON_LIST}    &{DDP3_WIDGET_LIST}
&{DDP3_GLOBAL_BUTTON}                                                                        component=button       left=50    top=50     name=Button
@{DDP3_GLOBAL_WIDGET_COMPONENTS}                                                             &{DDP3_GLOBAL_BUTTON}
&{DDP3_EXTRA_TOGGLE}                                                                         component=toggle       left=20    top=20     name=Toggle
@{DDP3_EXTRA_COMPONENTS}                                                                     &{DDP3_EXTRA_TOGGLE}

*** Test Cases ***
DuplicateDeviceProgramming_3_CONSIM_6536
    [Documentation]    Validates device extenders and Duplicate Device Programming across compatible and mixed hardware.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run2    tag1
    [Teardown]                                                                               Close All Browsers

    #Step 1 - Create a new SIMPL project in Construct using CP4 hardware.
    Launch CCIDE Application
    
    ${run_stamp}=                                                                            Get Current Date    result_format=%Y%m%d%H%M%S
    ${run_solution_name}=                                                                    Catenate    SEPARATOR=_    TC3    ${run_stamp}
    ${run_project_name}=                                                                     Set Variable    ${run_solution_name}
    ${solutions_root}=                                                                       Get User Solutions Directory
    ${original_solution_file}=                                                               Join Path    ${solutions_root}    ${run_solution_name}    ${run_solution_name}.csln
    Custom Create SIMPLE Solution                                                            sol_name=${run_project_name}
    ...                                                                                      proj_name=${run_project_name}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    ...                                                                                      solution_directory=${solutions_root}

    Sleep                                                                                    2s
    Select Project In Solution Explorer                                                      ${run_project_name}
    Expand Saved Project Ethernet Slot                                                       ${run_project_name}    ${CONTROL_SYSTEM}
    @{ddp3_devices}=                                                                         Create List    TSW-1070-GV    TSW-1070-GV    DGE-1000    DGE-1000    XPanel 3.0 Crestron HTML5
    Add Devices                                                                              @{ddp3_devices}
    ${tsw_ids}=                                                                              Get DDP3 Device Identifiers    TSW-1070-GV    2
    ${dge_ids}=                                                                              Get DDP3 Device Identifiers    DGE-1000    2
    ${xpanel_ids}=                                                                           Get DDP3 Device Identifiers    XPanel 3.0    1
    ${tsw_source}=                                                                           Get From List    ${tsw_ids}    0
    ${tsw_target}=                                                                           Get From List    ${tsw_ids}    1
    ${dge_source}=                                                                           Get From List    ${dge_ids}    0
    ${dge_target}=                                                                           Get From List    ${dge_ids}    1
    ${xpanel_target}=                                                                        Get From List    ${xpanel_ids}    0
    Log    Devices - TSW source: ${tsw_source}, TSW target: ${tsw_target}, DGE source: ${dge_source}, DGE target: ${dge_target}, XPanel target: ${xpanel_target}    console=yes

    #Step 2 - Create a UI Project with a page containing contract-enabled Global and Non-Global components such 
    # as Keypad, DPad, Widget List, Button List, Video Switcher, and Tab Button.
    # Video Switcher and Tab Button are not covered: the framework has no Video Switcher component locator and no
    # Tab Button contract-enable control.
    ${ui_project_a}=                                                                         Set Variable    DDP3_UI_A_${run_stamp}
    ${page_a}=                                                                               Set Variable    DDP3_PageA_${run_stamp}
    ${local_widget}=                                                                         Set Variable    DDP3_Local_${run_stamp}
    ${global_widget}=                                                                        Set Variable    DDP3_Global_${run_stamp}
    ${ui_project_b}=                                                                         Set Variable    DDP3_UI_B_${run_stamp}
    ${page_b}=                                                                               Set Variable    DDP3_PageB_${run_stamp}
    Create DDP3 Source UI Project Fixture                                                    ${ui_project_a}    ${page_a}    ${local_widget}    ${global_widget}
    Verify DDP3 CHD Generated                                                                ${solutions_root}    ${run_solution_name}    ${ui_project_a}
    Create DDP3 Extra UI Project Fixture                                                     ${ui_project_b}    ${page_b}
    Verify DDP3 CHD Generated                                                                ${solutions_root}    ${run_solution_name}    ${ui_project_b}
    
    #Step 3 - Link the UI Project/CHD to TSW-1070-GV Source and DGE-1000 Source. Program multiple GUI Extender 
    # joins from both Global and Non-Global components.
    Select Project In Solution Explorer                                                      ${run_project_name}
    Expand Saved Project Ethernet Slot                                                       ${run_project_name}    ${CONTROL_SYSTEM}
    Set DDP3 Device UI Project                                                               ${tsw_source}    ${ui_project_a}
    Set DDP3 Device UI Project                                                               ${dge_source}    ${ui_project_a}
    Program DDP3 GUI Extender Signal                                                         ${tsw_source}    ${page_a}    Dpad    ${DDP3_TSW_DPAD_SIGNAL}
    Program DDP3 GUI Extender Signal                                                         ${tsw_source}    ${page_a}    ${global_widget}    ${DDP3_TSW_GLOBAL_SIGNAL}
    Program DDP3 GUI Extender Signal                                                         ${dge_source}    ${page_a}    Dpad    ${DDP3_DGE_DPAD_SIGNAL}
    Program DDP3 GUI Extender Signal                                                         ${dge_source}    ${page_a}    ${global_widget}    ${DDP3_DGE_GLOBAL_SIGNAL}
    Click On Save in ToolBar Menu
    
    #Step 4 - Scenario A: Ensure XPanel 3.0 Target has no UI Project/CHD linked. Copy TSW-1070-GV Source and DDP 
    # onto XPanel 3.0 Target.
    Verify DDP3 Device Has No UI Link                                                        ${xpanel_target}
    Run DDP3 Duplicate Device Programming                                                    ${tsw_source}    ${xpanel_target}
    
    #Step 5 - Verify XPanel 3.0 Target linkage after Scenario A.
    Verify DDP3 Device Linked To Source CHD                                                  ${xpanel_target}    ${ui_project_a}
    Verify DDP3 GUI Extender Signal                                                          ${xpanel_target}    ${page_a}    Dpad    ${DDP3_TSW_DPAD_SIGNAL}
    Verify DDP3 GUI Extender Signal                                                          ${xpanel_target}    ${page_a}    ${global_widget}    ${DDP3_TSW_GLOBAL_SIGNAL}
    
    #Step 6 - Scenario B: Link both TSW-1070-GV Source and TSW-1070-GV Target to the same CHD, then run DDP 
    # Source to Target.
    Set DDP3 Device UI Project                                                               ${tsw_target}    ${ui_project_a}
    Run DDP3 Duplicate Device Programming                                                    ${tsw_source}    ${tsw_target}
    Verify DDP3 Device Linked To Source CHD                                                  ${tsw_target}    ${ui_project_a}
    Verify DDP3 GUI Extender Signal                                                          ${tsw_target}    ${page_a}    Dpad    ${DDP3_TSW_DPAD_SIGNAL}
    Verify DDP3 GUI Extender Signal                                                          ${tsw_target}    ${page_a}    ${global_widget}    ${DDP3_TSW_GLOBAL_SIGNAL}
    
    #Step 7 - Scenario C: Link TSW-1070-GV Source and XPanel 3.0 Target to different CHD files, then run 
    # DDP Source to Target.
    Set DDP3 Device UI Project                                                               ${xpanel_target}    ${ui_project_b}
    Verify DDP3 GUI Extender Page Present                                                    ${xpanel_target}    ${page_b}
    Run DDP3 Duplicate Device Programming                                                    ${tsw_source}    ${xpanel_target}
    Verify DDP3 Device Linked To Source CHD                                                  ${xpanel_target}    ${ui_project_a}
    Verify DDP3 GUI Extender Page Absent                                                     ${xpanel_target}    ${page_b}
    Verify DDP3 GUI Extender Signal                                                          ${xpanel_target}    ${page_a}    Dpad    ${DDP3_TSW_DPAD_SIGNAL}
    Verify DDP3 GUI Extender Signal                                                          ${xpanel_target}    ${page_a}    ${global_widget}    ${DDP3_TSW_GLOBAL_SIGNAL}
    
    #Step 8 - Scenario D: DDP from DGE-1000 Source to a compatible XPanel 3.0 or DGE-1000 target, where allowed 
    # by compatibility.
    Copy DDP3 Device Programming Source                                                      ${dge_source}
    Verify Duplicate Device Programming Availability                                         //div[@id='${dge_target}']    ${True}
    Run DDP3 Duplicate Device Programming                                                    ${dge_source}    ${dge_target}
    Verify DDP3 Device Linked To Source CHD                                                  ${dge_target}    ${ui_project_a}
    Verify DDP3 GUI Extender Signal                                                          ${dge_target}    ${page_a}    Dpad    ${DDP3_DGE_DPAD_SIGNAL}
    Verify DDP3 GUI Extender Signal                                                          ${dge_target}    ${page_a}    ${global_widget}    ${DDP3_DGE_GLOBAL_SIGNAL}
    
    #Step 9 - Comment out one programmed GUI Extender or GUI component node on TSW-1070-GV Source and run DDP to 
    # a target.
    Comment Out DDP3 GUI Extender Node                                                       ${tsw_source}    ${page_a}    Dpad
    Run DDP3 Duplicate Device Programming                                                    ${tsw_source}    ${tsw_target}
    Verify DDP3 GUI Extender Node Commented Out                                              ${tsw_target}    ${page_a}    Dpad
    
    #Step 10 - Before another DDP run, add extra GUI Extenders/UI project data on a target that is not present 
    # on the source.
    Set DDP3 Device UI Project                                                               ${tsw_target}    ${ui_project_b}
    Verify DDP3 GUI Extender Page Present                                                    ${tsw_target}    ${page_b}
    
    #Step 11 - Run DDP from source to that target and inspect the resulting GUI Extender/UI structure.
    Run DDP3 Duplicate Device Programming                                                    ${tsw_source}    ${tsw_target}
    Verify DDP3 Device Linked To Source CHD                                                  ${tsw_target}    ${ui_project_a}
    Verify DDP3 GUI Extender Page Absent                                                     ${tsw_target}    ${page_b}
    Verify DDP3 GUI Extender Node Commented Out                                              ${tsw_target}    ${page_a}    Dpad
    Verify DDP3 GUI Extender Signal                                                          ${tsw_target}    ${page_a}    ${global_widget}    ${DDP3_TSW_GLOBAL_SIGNAL}
    
    #Step 12 - Route at least one duplicated GUI Extender signal through logic such as AND/INTERLOCK/MSEND and 
    # build the solution.
    Select Project In Solution Explorer                                                      ${run_project_name}
    Add Logic using Double Click                                                             AND
    Program DDP3 Logic Signals                                                               AND
    ...                                                                                      I1L1=${DDP3_TSW_GLOBAL_SIGNAL}    O1L1=DDP3_AND_OUT
    Build DDP3 Project And Verify LPZ                                                        ${solutions_root}    ${run_solution_name}    ${run_project_name}

*** Keywords ***
Get DDP3 Device Identifiers
    [Arguments]    ${device_name}    ${expected_count}
    ${device_xpath}=    Set Variable
    ...    //div[starts-with(@id,'IP-ID-') and contains(@id,': ${device_name}') and not(contains(@id,': ${device_name}-'))]
    Wait Until Element Is Visible    xpath:(${device_xpath})[${expected_count}]    timeout=15s
    @{device_nodes}=    Get WebElements    xpath:${device_xpath}
    @{device_ids}=    Create List
    FOR    ${device_node}    IN    @{device_nodes}
        ${device_id}=    Get Element Attribute    ${device_node}    id
        Append To List    ${device_ids}    ${device_id}
    END
    Length Should Be    ${device_ids}    ${expected_count}
    ${unique_ids}=    Remove Duplicates    ${device_ids}
    Length Should Be    ${unique_ids}    ${expected_count}    ${device_name} devices share an ID.
    RETURN    ${device_ids}

Create DDP3 Source UI Project Fixture
    [Arguments]    ${project_name}    ${page_name}    ${local_widget}    ${global_widget}
    Create UI Project And Add Page    ${project_name}    ${page_name}
    Drag and Drop Components    @{DDP3_PAGE_COMPONENTS}
    Custom Add Widget to Project    ${local_widget}    ${project_name}
    Select DDP3 Widget Property By Label    ${CCIDE_Locators}[component_property][widget_global_contract]    false
    ${page_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_create][ui_page]
    ...    replacing_value={project_name}    new_value=${project_name}
    ${page_xpath}=    Custom Dynamically Change the XPath
    ...    ${page_xpath}
    ...    replacing_value={page_name}    new_value=${page_name}
    Wait Until Element Is Visible    xpath:${page_xpath}    timeout=10s
    Double Click Element    xpath:${page_xpath}
    ${widget_list_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[component_property][select_component]
    ...    replacing_value={component}    new_value=Widget List
    Wait Until Element Is Visible    ${CCIDE_Locators}[component_property][iframe_canvas]    timeout=30s
    Select Frame    ${CCIDE_Locators}[component_property][iframe_canvas]
    Wait Until Element Is Visible    xpath:${widget_list_xpath}    timeout=10s
    Click Element    xpath:${widget_list_xpath}
    Unselect Frame
    Select DDP3 Widget Property By Label    ${CCIDE_Locators}[component_property][widget_select]    ${local_widget}
    Custom Add Widget to Project    ${global_widget}    ${project_name}
    Select DDP3 Widget Property By Label    ${CCIDE_Locators}[component_property][widget_global_contract]    true
    Drag and Drop Components    @{DDP3_GLOBAL_WIDGET_COMPONENTS}
    Click On Save in ToolBar Menu

Create DDP3 Extra UI Project Fixture
    [Arguments]    ${project_name}    ${page_name}
    Create UI Project And Add Page    ${project_name}    ${page_name}
    Drag and Drop Components    @{DDP3_EXTRA_COMPONENTS}
    Click On Save in ToolBar Menu

Select DDP3 Widget Property By Label
    [Arguments]    ${locator}    ${label}
    ${selected}=    Run Keyword And Return Status
    ...    Wait Until Keyword Succeeds    5s    500ms    Select From List By Label    ${locator}    ${label}
    IF    not ${selected}
        # The property grid can re-render between finding and clicking an option; select atomically in the page.
        ${js_selected}=    Execute Javascript
        ...    const s = document.evaluate(arguments[0], document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
        ...    if (!s) { return false; }
        ...    const o = Array.from(s.options).find(x => x.text.trim() === arguments[1]);
        ...    if (!o) { return false; }
        ...    s.value = o.value; s.dispatchEvent(new Event('change', {bubbles: true})); return true;
        ...    ARGUMENTS    ${locator}    ${label}
        Should Be True    ${js_selected}    Option '${label}' not found in ${locator}.
    END
    # The property grid re-renders after a selection, so re-read the select until it is stable.
    Wait Until Keyword Succeeds    10s    500ms    DDP3 Selected List Label Should Be    ${locator}    ${label}

DDP3 Selected List Label Should Be
    [Arguments]    ${locator}    ${label}
    ${selected}=    Get Selected List Label    ${locator}
    Should Be Equal As Strings    ${selected}    ${label}

Verify DDP3 CHD Generated
    [Arguments]    ${solutions_root}    ${solution_name}    ${ui_project}
    ${chd_path}=    Join Path    ${solutions_root}    ${solution_name}    ${ui_project}    output    contract    programming    SIMPL    ${ui_project}.chd
    Wait Until Keyword Succeeds    30s    1s    File Should Exist    ${chd_path}

Get DDP3 Device Row XPath
    [Arguments]    ${device_id}
    ${row_xpath}=    Set Variable    //div[@id='${device_id}']/div[@data-ridetype='Simpl.Base.ProjectItem' and @draggable='True']
    Wait For Project Explorer Element With Scroll Fallback    xpath:${row_xpath}    timeout=10s
    RETURN    ${row_xpath}

Select DDP3 Device Properties
    [Arguments]    ${device_id}
    ${row_xpath}=    Get DDP3 Device Row XPath    ${device_id}
    Wait Until Keyword Succeeds    10s    500ms    Scroll Element Into View    xpath:${row_xpath}
    Safe Click Element    xpath:${row_xpath}
    ${props_shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    timeout=3s
    # While a UI page editor is the active tab the Properties pane stays empty; opening the device detail switches it to SIMPL.
    FOR    ${attempt}    IN RANGE    3
        IF    ${props_shown}    BREAK
        Safe Double Click Element    xpath:${row_xpath}
        # The opened detail auto-selects its first signal, which takes over the Properties pane; close it.
        Wait Until Keyword Succeeds    5s    500ms    Element Should Be Visible    dom:${CCIDE_ShadowRoot}[close]
        Close Device Logic Module
        Wait Until Keyword Succeeds    10s    500ms    Scroll Element Into View    xpath:${row_xpath}
        Safe Click Element    xpath:${row_xpath}
        ${props_shown}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    timeout=5s
    END
    Wait Until Element Is Visible    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    timeout=5s

Select DDP3 Device UI Project Option
    [Arguments]    ${device_id}    ${ui_project}
    Select DDP3 Device Properties    ${device_id}
    Select From List By Label    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    ${ui_project}

Set DDP3 Device UI Project
    [Arguments]    ${device_id}    ${ui_project}
    Wait Until Keyword Succeeds    3x    1s    Select DDP3 Device UI Project Option    ${device_id}    ${ui_project}
    # Re-linking an already linked device asks for confirmation; the change is reverted unless confirmed.
    ${confirm_shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[confirm_dialog][confirm_yes]    timeout=5s
    IF    ${confirm_shown}
        Click Element    ${CCIDE_Locators}[confirm_dialog][confirm_yes]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[confirm_dialog][confirm_yes]    timeout=10s
    END
    Wait Until Keyword Succeeds    10s    500ms    DDP3 Selected List Label Should Be
    ...    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    ${ui_project}

Get DDP3 Device UI Link
    [Arguments]    ${device_id}
    Select DDP3 Device Properties    ${device_id}
    ${ui_project}=    Get Selected List Label    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]
    ${external_chd}=    SeleniumLibrary.Get Value    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]
    RETURN    ${ui_project}    ${external_chd}

Verify DDP3 Device Has No UI Link
    [Arguments]    ${device_id}
    ${ui_project}    ${external_chd}=    Get DDP3 Device UI Link    ${device_id}
    Should Be Equal As Strings    ${ui_project}    None    ${device_id} already has a UI Project link.
    Should Be Empty    ${external_chd}    ${device_id} already has an External CHD link.

Verify DDP3 Device Linked To Source CHD
    [Arguments]    ${device_id}    ${source_ui_project}
    ${ui_project}    ${external_chd}=    Get DDP3 Device UI Link    ${device_id}
    # DDP may link the same UI Project or import its CHD as an External CHD path.
    IF    $ui_project == $source_ui_project
        Log    ${device_id} linked to UI Project ${ui_project}.    console=yes
    ELSE
        Should Be Equal As Strings    ${ui_project}    None
        ...    ${device_id} is linked to '${ui_project}' instead of the source UI Project '${source_ui_project}'.
        Should End With    ${external_chd}    ${source_ui_project}.chd
        ...    ${device_id} External CHD '${external_chd}' is not the source CHD '${source_ui_project}.chd'.
        Log    ${device_id} linked to External CHD ${external_chd}.    console=yes
    END

Get DDP3 GUI Extenders Folder XPath
    [Arguments]    ${device_id}
    ${device_xpath}=    Set Variable    //div[@id='${device_id}']
    Wait For Project Explorer Element With Scroll Fallback    xpath:${device_xpath}    timeout=10s
    Expand Tree Node By XPath    ${device_xpath}
    ${gui_folder_xpath}=    Dynamic XPath Change for Child Under Parent
    ...    ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...    ${device_xpath}    GUI Extenders
    Wait Until Element Is Visible    xpath:${gui_folder_xpath}    timeout=10s
    Expand Tree Node By XPath    ${gui_folder_xpath}
    RETURN    ${gui_folder_xpath}

Get DDP3 GUI Extender Page XPath
    [Arguments]    ${device_id}    ${page_name}
    ${gui_folder_xpath}=    Get DDP3 GUI Extenders Folder XPath    ${device_id}
    ${page_xpath}=    Dynamic XPath Change for Child Under Parent
    ...    ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_node]
    ...    ${gui_folder_xpath}    ${page_name}
    Wait Until Element Is Visible    xpath:${page_xpath}    timeout=10s
    Expand Tree Node By XPath    ${page_xpath}
    RETURN    ${page_xpath}

Verify DDP3 GUI Extender Page Present
    [Documentation]    A page with a single extender component is a leaf node, so only check that it is listed.
    [Arguments]    ${device_id}    ${page_name}
    ${gui_folder_xpath}=    Get DDP3 GUI Extenders Folder XPath    ${device_id}
    ${page_xpath}=    Dynamic XPath Change for Child Under Parent
    ...    ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_node]
    ...    ${gui_folder_xpath}    ${page_name}
    Wait Until Element Is Visible    xpath:${page_xpath}    timeout=10s
    ...    error=GUI Extender page '${page_name}' is not listed under ${device_id}.

Get DDP3 GUI Extender Node XPath
    [Arguments]    ${device_id}    ${page_name}    ${node_name}
    ${page_xpath}=    Get DDP3 GUI Extender Page XPath    ${device_id}    ${page_name}
    ${node_xpath}=    Dynamic XPath Change for Child Under Parent
    ...    ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_node]
    ...    ${page_xpath}    ${node_name}
    ${under_page}=    Run Keyword And Return Status    Wait Until Element Is Visible    xpath:${node_xpath}    timeout=3s
    IF    not ${under_page}
        # Global widget extenders are listed under the GUI Extenders folder, not under the page.
        ${gui_folder_xpath}=    Get DDP3 GUI Extenders Folder XPath    ${device_id}
        ${node_xpath}=    Dynamic XPath Change for Child Under Parent
        ...    ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_node]
        ...    ${gui_folder_xpath}    ${node_name}
    END
    Wait Until Element Is Visible    xpath:${node_xpath}    timeout=10s
    RETURN    ${node_xpath}

Open DDP3 Symbol Detail
    [Arguments]    ${node_xpath}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]

Expand All DDP3 Symbol Signal Groups
    [Arguments]    ${symbol_name}
    ${expand_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_expand_for_logic]
    ...    replacing_value={name}    new_value=${symbol_name}
    # Only the last expand icon toggles the group; each click re-renders the symbol, so re-query every time.
    FOR    ${_}    IN RANGE    10
        ${expand_count}=    Get Element Count    xpath:${expand_xpath}
        IF    ${expand_count} == 0    RETURN
        Scroll Element Into View    xpath:(${expand_xpath})[last()]
        Click Element    xpath:(${expand_xpath})[last()]
        Sleep    300ms
    END

Get DDP3 Output Pin Ids
    [Arguments]    ${output_pins_xpath}
    @{pins}=    Get WebElements    xpath:${output_pins_xpath}
    @{pin_ids}=    Create List
    FOR    ${pin}    IN    @{pins}
        ${pin_id}=    Get Element Attribute    ${pin}    id
        Append To List    ${pin_ids}    ${pin_id}
    END
    RETURN    ${pin_ids}

Resolve DDP3 First Output Pin
    [Documentation]    Extender joins depend on the contract (e.g. Dpad has only grouped Press outputs), so pick the first real output pin.
    [Arguments]    ${symbol_name}
    ${output_pins_xpath}=    Set Variable
    ...    //div[contains(@title,'${symbol_name}')]//ancestor::div[contains(@id,'DefaultSymbol')][1]//div[starts-with(@id,'join_div_') and contains(@id,'_O')]
    Wait Until Element Is Visible    xpath:(${output_pins_xpath})[1]    timeout=10s
    ...    error=${symbol_name} extender has no output join to program.
    # A collapsed group shows only its [~BeginGroup~] header row, which cannot be renamed.
    ${collapsed_ids}=    Get DDP3 Output Pin Ids    ${output_pins_xpath}
    Expand All DDP3 Symbol Signal Groups    ${symbol_name}
    ${expanded_ids}=    Get DDP3 Output Pin Ids    ${output_pins_xpath}
    ${pin_id}=    Set Variable    ${expanded_ids}[0]
    FOR    ${candidate_id}    IN    @{expanded_ids}
        IF    $candidate_id not in $collapsed_ids
            ${pin_id}=    Set Variable    ${candidate_id}
            BREAK
        END
    END
    ${pin}=    Evaluate    $pin_id.rsplit('_', 1)[-1]
    Log    ${symbol_name} first output pin: ${pin} (${pin_id})    console=yes
    RETURN    ${pin}

Program DDP3 GUI Extender Signal
    [Arguments]    ${device_id}    ${page_name}    ${node_name}    ${signal_name}
    ${node_xpath}=    Get DDP3 GUI Extender Node XPath    ${device_id}    ${page_name}    ${node_name}
    Open DDP3 Symbol Detail    ${node_xpath}
    ${pin}=    Resolve DDP3 First Output Pin    ${node_name}
    Add Signal name to Logic    ${node_name}    ${pin}    ${signal_name}
    ${actual_signal}=    Get Signal Text    ${node_name}    ${pin}
    Should Be Equal As Strings    ${actual_signal}    ${signal_name}
    Close Device Logic Module

Verify DDP3 GUI Extender Signal
    [Arguments]    ${device_id}    ${page_name}    ${node_name}    ${expected_signal}
    ${node_xpath}=    Get DDP3 GUI Extender Node XPath    ${device_id}    ${page_name}    ${node_name}
    Open DDP3 Symbol Detail    ${node_xpath}
    ${pin}=    Resolve DDP3 First Output Pin    ${node_name}
    ${actual_signal}=    Get Signal Text    ${node_name}    ${pin}
    Should Be Equal As Strings    ${actual_signal}    ${expected_signal}
    ...    ${device_id} ${node_name} ${pin} is '${actual_signal}', expected the source signal '${expected_signal}'.
    Close Device Logic Module

Verify DDP3 GUI Extender Page Absent
    [Arguments]    ${device_id}    ${page_name}
    ${gui_folder_xpath}=    Get DDP3 GUI Extenders Folder XPath    ${device_id}
    Wait Until Keyword Succeeds    10s    500ms    Page Should Not Contain Element
    ...    xpath:${gui_folder_xpath}/ancestor::li[1]//div[contains(@id,'${page_name}')]
    ...    message=Target-only GUI Extender page '${page_name}' is still under ${device_id} after DDP.

Comment Out DDP3 GUI Extender Node
    [Arguments]    ${device_id}    ${page_name}    ${node_name}
    ${node_xpath}=    Get DDP3 GUI Extender Node XPath    ${device_id}    ${page_name}    ${node_name}
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Visible    xpath:${node_xpath}${DDP3_COMMENTED_OUT_MARKER}    timeout=10s

Verify DDP3 GUI Extender Node Commented Out
    [Arguments]    ${device_id}    ${page_name}    ${node_name}
    ${node_xpath}=    Get DDP3 GUI Extender Node XPath    ${device_id}    ${page_name}    ${node_name}
    Wait Until Element Is Visible    xpath:${node_xpath}${DDP3_COMMENTED_OUT_MARKER}    timeout=10s
    ...    error=${device_id} ${node_name} GUI Extender is not commented out after DDP.

Copy DDP3 Device Programming Source
    [Arguments]    ${device_id}
    Wait Until Keyword Succeeds    3x    1s    Select And Copy DDP3 Device    ${device_id}

Select And Copy DDP3 Device
    [Arguments]    ${device_id}
    ${device_xpath}=    Set Variable    //div[@id='${device_id}']
    Wait For Project Explorer Element With Scroll Fallback    xpath:${device_xpath}    timeout=10s
    Wait Until Keyword Succeeds    10s    500ms    Scroll Element Into View    xpath:${device_xpath}
    Safe Click Element    xpath:${device_xpath}
    Press Copy Shortcut

Run DDP3 Duplicate Device Programming
    [Arguments]    ${source_device_id}    ${target_device_id}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Copy DDP3 Device Programming Source    ${source_device_id}
    Confirm Duplicate Device Programming With Exact Names    //div[@id='${target_device_id}']
    Wait For Project Explorer Element With Scroll Fallback    xpath://div[@id='${target_device_id}']    timeout=10s

Program DDP3 Logic Signals
    [Arguments]    ${logic_name}    &{pin_signals}
    ${logic_xpath}=    Set Variable
    ...    (//div[contains(@class,'project-workspace-item') and substring-after(@id, ': ')='${logic_name}'])[1]
    ${logic_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    xpath:${logic_xpath}    timeout=3s
    IF    not ${logic_visible}
        Expand Tree Node By XPath    (//div[@data-rideid='Programming'])[1]
    END
    Wait For Project Explorer Element With Scroll Fallback    xpath:${logic_xpath}    timeout=10s
    Open DDP3 Symbol Detail    ${logic_xpath}
    FOR    ${pin}    ${signal_name}    IN    &{pin_signals}
        Add Signal name to Logic    ${logic_name}    ${pin}    ${signal_name}
        ${actual_signal}=    Get Signal Text    ${logic_name}    ${pin}
        Should Be Equal As Strings    ${actual_signal}    ${signal_name}
    END
    Close Device Logic Module

Build DDP3 Project And Verify LPZ
    [Arguments]    ${solutions_root}    ${solution_name}    ${project_name}
    ${simpl_project_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][summary_details_project_name]
    ...    replacing_value={project_name}    new_value=${project_name}
    Wait For Project Explorer Element With Scroll Fallback    ${simpl_project_xpath}    timeout=10s
    Scroll Element Into View    ${simpl_project_xpath}
    Safe Click Element    ${simpl_project_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]    timeout=10s
    Open Context Menu    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    # Make Complete is disabled when the hardware has nothing left to complete.
    ${make_complete_disabled}=    Run Keyword And Return Status    Element Should Be Visible
    ...    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]//ancestor::li[contains(@class,'k-disabled')]
    IF    ${make_complete_disabled}
        Log    Make Complete is disabled; nothing to complete before the build.    console=yes
        SeleniumLibrary.Press Keys    ${None}    ESCAPE
    ELSE
        Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    END
    Click On Save in ToolBar Menu
    # The project context-menu build targets the first project (a UI project); toolbar Build builds the whole solution.
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    timeout=10s
    Click Element    xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    # Each UI project (.ch5z) reports Build Finished before the SIMPL project, so wait for the .lpz line itself.
    ${lpz_console_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[build_output][console_output_build_finished]
    ...    replacing_value={project_name}    new_value=${project_name}
    Wait Until Element Is Visible    xpath:${lpz_console_xpath}    timeout=600s
    ...    error=Build output never reported ${project_name}.lpz after compiling the UI projects.
    ${lpz_path}=    Join Path    ${solutions_root}    ${solution_name}    ${project_name}    output    ${project_name}.lpz
    Wait Until Keyword Succeeds    60s    1s    File Should Exist    ${lpz_path}
    Log    Construct LPZ verified: ${lpz_path}    console=yes


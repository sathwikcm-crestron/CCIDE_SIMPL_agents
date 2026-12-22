*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6533
${PROJECT_NAME}                                                                              CONSIM_6533
${IMPORT_ARCHIVE}                                                                            ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC4_Extenders_EISC_DM.zip
${IMPORT_ARCHIVE_NAME}                                                                       CONSIM17_TC4_Extenders_EISC_DM

&{TC9_DPAD}                                                                                  component=dpad         left=20    top=20     name=Dpad
&{TC9_TOGGLE}                                                                                component=toggle       left=300   top=50     name=Toggle
@{TC9_COMPONENTS}                                                                            &{TC9_TOGGLE}    &{TC9_DPAD}    

${TC9_TST_SOURCE_DIGITAL}                                                                    ${EMPTY}
${TC9_TST_SOURCE_ANALOG}                                                                     ${EMPTY}
${TC9_TST_SOURCE_SERIAL}                                                                     ${EMPTY}
${TC9_TST_TARGET_DIGITAL}                                                                    ${EMPTY}
${TC9_TST_TARGET_ANALOG}                                                                     ${EMPTY}
${TC9_TST_TARGET_SERIAL}                                                                     ${EMPTY}


*** Test Cases ***
DuplicateDeviceProgramming_1_CONSIM_6533
    [Documentation]    This test case creates CONSIM_6533 project and validates the control system configuration.
    [Tags]                                                                                   regression    simpl_win_import    vm2    run1    tag5
    [Teardown]                                                                               Close All Browsers

    #Step 1 - Create a new SIMPL project in Construct using CP4 hardware.
    Launch CCIDE Application
    
    ${run_stamp}=                                                                            Get Current Date    result_format=%H%M%S
    ${run_suffix}=                                                                           Evaluate    __import__('uuid').uuid4().hex[:6].upper()
    ${run_solution_name}=                                                                    Catenate    SEPARATOR=_    TC1    ${run_stamp}    ${run_suffix}
    ${solutions_root}=                                                                        Get User Solutions Directory
    Custom Create SIMPLE Solution                                                            sol_name=${run_solution_name}
    ...                                                                                      proj_name=TC9_Project
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    ...                                                                                      solution_directory=${solutions_root}

    Sleep                                                                                    2s

    #Step 2 - Add TST-1080 Source and TST-1080 Target. Add CLX-1DIM4 Source and CLX-1DIM4 Target. Add comments to 
    # clearly identify each Source and Target device.
    @{tc9_devices}=                                                                          Create List    TST-1080    TST-1080    CLX-1DIM4    CLX-1DIM4
    Add Devices                                                                              @{tc9_devices}
    Set TC9 Device Comment                                                                   TST-1080    1    TC9_TST1080_SOURCE
    Set TC9 Device Comment                                                                   TST-1080    2    TC9_TST1080_TARGET
    Set TC9 Device Comment                                                                   CLX-1DIM4    1    TC9_CLX1DIM4_SOURCE
    Set TC9 Device Comment                                                                   CLX-1DIM4    2    TC9_CLX1DIM4_TARGET
    ${tst_source_device_id}=                                                                 Get TC9 Device Tree Identifier    TST-1080    1
    ${tst_target_device_id}=                                                                 Get TC9 Device Tree Identifier    TST-1080    2
    ${clx_source_device_id}=                                                                 Get TC9 Device Tree Identifier    CLX-1DIM4    1
    ${clx_target_device_id}=                                                                 Get TC9 Device Tree Identifier    CLX-1DIM4    2
    Should Not Be Equal As Strings                                                           ${clx_source_device_id}    ${clx_target_device_id}
    
    #Step 3 - Program TST-1080 Source with representative digital/analog/serial joins. Create a small UI Project 
    # with contract enabled so GUI Extenders are generated and programmed.
    Program Signal Names For Symbol                                                          ${tst_source_device_id}
    #Program Signal Names For Symbol                                                          ${tst_target_device_id}
    Program Signal Names For Symbol                                                          ${clx_source_device_id}
    #Program Signal Names For Symbol                                                          ${clx_target_device_id}
    
    ${tst_source_ui}=                                                                        Catenate    SEPARATOR=_    TC9_SRC    ${run_stamp}
    ${tst_source_page}=                                                                      Set Variable    TC9SRC_${run_stamp}
    Create TC9 UI Project Fixture                                                            ${tst_source_ui}    ${tst_source_page}
    Set Device UI Project And External CHD                                                   TST-1080    ${tst_source_ui}
    Open Device Logic Module                                                                 ${tst_source_device_id}
    ${tst_source_digital}=                                                                   Get TC9 Device Signal Text    TST-1080    I1L1    Digital
    ${tst_source_analog}=                                                                    Get TC9 Device Signal Text    TST-1080    I2L1    Analog
    ${tst_source_serial}=                                                                    Get TC9 Device Signal Text    TST-1080    I3L1    Serial
    Close Device Logic Module
    Set Test Variable                                                                        ${TC9_TST_SOURCE_DIGITAL}    ${tst_source_digital}
    Set Test Variable                                                                        ${TC9_TST_SOURCE_ANALOG}    ${tst_source_analog}
    Set Test Variable                                                                        ${TC9_TST_SOURCE_SERIAL}    ${tst_source_serial}
    
    #Step 4 - Program TST-1080 Target with different user programming and a GUI extender (from its own UI Project) 
    # so overwrite cleanup can be verified.
    ${tst_target_ui}=                                                                        Catenate    SEPARATOR=_    TC9_TGT    ${run_stamp}
    ${tst_target_page}=                                                                      Set Variable    TC9TGT_${run_stamp}
    Create TC9 UI Project Fixture                                                            ${tst_target_ui}    ${tst_target_page}
    Set TC9 Device UI Project                                                                ${tst_target_device_id}    ${tst_target_ui}
    ${tst_target_device_xpath}=                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                      replacing_value={name}    new_value=${tst_target_device_id}
    
    Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Wait Until Keyword Succeeds                                                              3x    1s    Open TC9 Parent Device Detail    ${tst_target_device_id}
    Add Signal Name to Device                                                                 Digital    I1L1    TST-1080    TC9_TST_TARGET_DIGITAL
    Add Signal Name to Device                                                                 Analog    I2L1    TST-1080    TC9_TST_TARGET_ANALOG
    Add Signal Name to Device                                                                 Serial    I3L1    TST-1080    TC9_TST_TARGET_SERIAL
    ${tst_target_digital}=                                                                    Get TC9 Device Signal Text    TST-1080    I1L1    Digital
    ${tst_target_analog}=                                                                     Get TC9 Device Signal Text    TST-1080    I2L1    Analog
    ${tst_target_serial}=                                                                     Get TC9 Device Signal Text    TST-1080    I3L1    Serial
    Set Test Variable                                                                         ${TC9_TST_TARGET_DIGITAL}    ${tst_target_digital}
    Set Test Variable                                                                         ${TC9_TST_TARGET_ANALOG}    ${tst_target_analog}
    Set Test Variable                                                                         ${TC9_TST_TARGET_SERIAL}    ${tst_target_serial}
    Close Device Logic Module

    Click On Save in ToolBar Menu
    Wait Until Keyword Succeeds                                                              10s    500ms    Verify TC9 Solution Dirty State    ${False}
    
    #Step 5 - Copy the TST-1080 Source; Duplicate Device Programming remains unavailable on that source.
    Copy TC9 Device Programming Source                                                     ${tst_source_device_id}
    Verify TC9 Duplicate Device Programming Unavailable                                    ${tst_source_device_id}    ${tst_target_device_id}

    #Step 6 - The TST-1080 Target context menu must offer Duplicate Device Programming.
    Verify TC9 Duplicate Device Programming Available                                     ${tst_target_device_id}
    
    #Step 7 - Decline Duplicate Device Programming and verify the target programming is unchanged.
    Decline TC9 Duplicate Device Programming                                               ${tst_target_device_id}
    Verify TC9 Solution Dirty State                                                        ${False}
    
    #Step 8 - Run DDP again from TST-1080 Source to TST-1080 Target and confirm the operation.
    Copy TC9 Device Programming Source                                                     ${tst_source_device_id}
    Confirm Duplicate Device Programming                                                  ${tst_target_device_xpath}
    
    #Step 9 - Verify naming controls and finish with all naming options unchecked.
    Wait Until Element Is Visible                                                         ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]    timeout=10s
    Verify Duplicate Device Programming Naming Controls
    Click Element                                                                         ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
    Wait Until Element Is Not Visible                                                     ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s
    
    #Step 10 - Verify the source GUI extender replaces the target GUI extender.
    Verify TC9 GUI Extender Replacement    ${tst_source_device_id}    ${tst_target_device_id}    ${tst_source_page}    ${tst_target_page}

    #Step 11 - Verify copied signals, target-only cleanup, and modified solution state.
    Verify TC9 TST Target Signals Match Source                                             ${tst_source_device_id}    ${tst_target_device_id}
    Verify TC9 Solution Dirty State                                                        ${True}
    
    #Step 12 - Give CLX-1DIM4 Source representative digital programming.
    Open Device Logic Module                                                                 ${clx_source_device_id}
    Add Signal Name to Device                                                                Digital    I1L1    CLX-1DIM4    TC9_CLX_SOURCE_DIGITAL
    ${clx_source_join}=                                                                      Get TC9 Device Signal Text    CLX-1DIM4    I1L1    Digital
    Should Be Equal As Strings                                                               ${clx_source_join}    TC9_CLX_SOURCE_DIGITAL
    Close Device Logic Module
    
    #Step 13 - Program CLX-1DIM4 Target with user-added programming. Copy CLX-1DIM4 Source and run DDP onto CLX-1DIM4 
    # Target.
    Open Device Logic Module                                                                 ${clx_target_device_id}
    Add Signal Name to Device                                                                 Digital    I1L1    CLX-1DIM4    TC9_CLX_TARGET_ONLY
    ${clx_target_join}=                                                                      Get TC9 Device Signal Text    CLX-1DIM4    I1L1    Digital
    Should Be Equal As Strings                                                               ${clx_target_join}    TC9_CLX_TARGET_ONLY
    Close Device Logic Module
    Click On Save in ToolBar Menu
    Wait Until Keyword Succeeds                                                              10s    500ms    Verify TC9 Solution Dirty State    ${False}
    Copy TC9 Device Programming Source                                                     ${clx_source_device_id}
    ${clx_target_device_xpath}=                                                             Custom Dynamically Change the XPath
    ...                                                                                     ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                     replacing_value={name}    new_value=${clx_target_device_id}
    Verify Duplicate Device Programming Availability                                       ${clx_target_device_xpath}    ${True}
    Confirm Duplicate Device Programming With Exact Names                                  ${clx_target_device_xpath}
    Verify TC9 Device Signal Names Match Source                                            ${clx_source_device_id}
    ...                                                                                     ${clx_target_device_id}    CLX-1DIM4    I1L1    Digital    TC9_CLX_TARGET_ONLY
    
    #Step 14 - Duplicate an unprogrammed CLX source onto an unprogrammed target and verify no target changes.
    Add Devices    CLX-1DIM4    CLX-1DIM4
    Verify TC9 Device Comment By Identifier    ${clx_source_device_id}    TC9_CLX1DIM4_SOURCE
    Verify TC9 Device Comment By Identifier    ${clx_target_device_id}    TC9_CLX1DIM4_TARGET
    ${clx_device_ids}=    Get TC9 Device Tree Identifiers    CLX-1DIM4
    Length Should Be    ${clx_device_ids}    4
    ${unique_clx_device_ids}=    Remove Duplicates    ${clx_device_ids}
    Length Should Be    ${unique_clx_device_ids}    4    CLX-1DIM4 devices share an ID after adding two devices.
    Log    CLX-1DIM4 IDs after additions: ${clx_device_ids}    console=yes
    ${clx_original_device_ids}=    Create List    ${clx_source_device_id}    ${clx_target_device_id}
    @{clx_new_device_ids}=    Create List
    FOR    ${candidate_device_id}    IN    @{clx_device_ids}
        IF    $candidate_device_id not in $clx_original_device_ids
            Append To List    ${clx_new_device_ids}    ${candidate_device_id}
        END
    END
    Length Should Be    ${clx_new_device_ids}    2
    ${clx_fixed_source_device_id}=    Get From List    ${clx_new_device_ids}    0
    ${clx_fixed_target_device_id}=    Get From List    ${clx_new_device_ids}    1
    Set TC9 Device Comment By Identifier    ${clx_fixed_source_device_id}    TC9_CLX1DIM4_FIXED_SOURCE
    Set TC9 Device Comment By Identifier    ${clx_fixed_target_device_id}    TC9_CLX1DIM4_FIXED_TARGET
    FOR    ${device_id}    IN    ${clx_fixed_source_device_id}    ${clx_fixed_target_device_id}
        Open Device Logic Module    ${device_id}
        ${unprogrammed_join}=    Get TC9 Device Signal Text    CLX-1DIM4    I1L1    Digital
        Should Be Empty    ${unprogrammed_join}
        Close Device Logic Module
    END
    ${fixed_target_before}=    Get TC9 Expanded Device Tree Snapshot    ${clx_fixed_target_device_id}
    Copy TC9 Device Programming Source    ${clx_fixed_source_device_id}
    ${fixed_target_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...    replacing_value={name}    new_value=${clx_fixed_target_device_id}
    Open Context Menu for xpath    ${fixed_target_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]
    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]    timeout=10s
    Verify Duplicate Device Programming Naming Controls
    Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s
    ${fixed_target_after}=    Get TC9 Expanded Device Tree Snapshot    ${clx_fixed_target_device_id}
    Should Be Equal    ${fixed_target_after}    ${fixed_target_before}    Unprogrammed DDP changed the target tree.
    Open Device Logic Module    ${clx_fixed_target_device_id}
    ${clx_fixed_target_join}=    Get TC9 Device Signal Text    CLX-1DIM4    I1L1    Digital
    Should Be Empty    ${clx_fixed_target_join}
    Close Device Logic Module
    
    #Step 15 - Verify the solution dirty state after the first successful DDP operation.
    Verify TC9 Solution Dirty State                                                        ${True}
    
    #Step 16 - Build/compile the Construct project and save the generated .lpz file.
    
    ${simpl_project_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][summary_details_project_name]
    ...    replacing_value={project_name}    new_value=TC9_Project
    Wait For Project Explorer Element With Scroll Fallback    ${simpl_project_xpath}    timeout=10s
    Scroll Element Into View    ${simpl_project_xpath}
    Safe Click Element    ${simpl_project_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]    timeout=10s
    Open Context Menu    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep    1s
    Click On Save in ToolBar Menu
    compile the project    TC9_Project
    ${tc9_lpz_path}=    Join Path    ${solutions_root}    ${run_solution_name}    TC9_Project    output    TC9_Project.lpz
    Wait Until Keyword Succeeds    30s    1s    File Should Exist    ${tc9_lpz_path}
    Log    Construct LPZ verified: ${tc9_lpz_path}    console=yes

    #Step 17 - Create/compile an equivalent SIMPL Windows project representing the same final duplicated state, then 
    # compare Construct .lpz and SIMPL Windows .lpz using Dump Utility.

*** Keywords ***
Get TC9 Expanded Device Tree Snapshot
    [Arguments]    ${device_id}
    ${device_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...    replacing_value={name}    new_value=${device_id}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${device_xpath}    timeout=10s
    Expand Tree Node By XPath    ${device_xpath}
    ${collapsed_rows_xpath}=    Set Variable
    ...    ${device_xpath}/ancestor::li[1]//li[@aria-expanded='false']/span[contains(@class,'k-treeview-item-content')]/span[contains(@class,'k-treeview-leaf')]/div[contains(@class,'project-workspace-item')]
    FOR    ${attempt}    IN RANGE    30
        ${collapsed_count}=    Get Element Count    xpath:${collapsed_rows_xpath}
        IF    ${collapsed_count} == 0    BREAK
        ${child_id}=    Get Element Attribute    xpath:(${collapsed_rows_xpath})[1]    id
        Expand Tree Node By XPath    ${device_xpath}/ancestor::li[1]//div[@id='${child_id}']
    END
    ${collapsed_count}=    Get Element Count    xpath:${collapsed_rows_xpath}
    Should Be Equal As Integers    ${collapsed_count}    0    Target tree could not be fully expanded for comparison.
    @{nodes}=    Get WebElements    xpath:${device_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item')]
    ${snapshot}=    Create Dictionary
    FOR    ${node}    IN    @{nodes}
        ${node_id}=    Get Element Attribute    ${node}    id
        ${node_text}=    Get Text    ${node}
        Set To Dictionary    ${snapshot}    ${node_id}    ${node_text}
    END
    Should Not Be Empty    ${snapshot}
    RETURN    ${snapshot}

Verify TC9 GUI Extender Replacement
    [Arguments]    ${source_device_id}    ${target_device_id}    ${source_page}    ${target_page}
    FOR    ${device_id}    IN    ${source_device_id}    ${target_device_id}
        ${device_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...    replacing_value={name}    new_value=${device_id}
        Wait For Project Explorer Element With Scroll Fallback    xpath:${device_xpath}    timeout=10s
        Expand Tree Node By XPath    ${device_xpath}
        ${gui_folder_xpath}=    Dynamic XPath Change for Child Under Parent
        ...    ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
        ...    ${device_xpath}    GUI Extenders
        Wait Until Element Is Visible    xpath:${gui_folder_xpath}    timeout=10s
        Expand Tree Node By XPath    ${gui_folder_xpath}
        ${source_page_xpath}=    Set Variable
        ...    ${gui_folder_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and substring-after(@id, ': ')='${source_page}']
        Wait Until Element Is Visible    xpath:${source_page_xpath}    timeout=10s
    END
    ${old_target_page_xpath}=    Set Variable
    ...    ${gui_folder_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and substring-after(@id, ': ')='${target_page}']
    Wait Until Keyword Succeeds    10s    500ms    Page Should Not Contain Element    xpath:${old_target_page_xpath}

Open TC9 Parent Device Detail
    [Arguments]    ${device_id}
    ${device_row_xpath}=    Set Variable    //div[@id='${device_id}']/div[@data-ridetype='Simpl.Base.ProjectItem' and @draggable='True']
    Wait For Project Explorer Element With Scroll Fallback    xpath:${device_row_xpath}    timeout=10s
    Wait Until Keyword Succeeds    10s    500ms    Scroll Element Into View    xpath:${device_row_xpath}
    Open Context Menu for xpath    ${device_row_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=5s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    @{device_id_parts}=    Split String    ${device_id}    :
    ${device_name}=    Get From List    ${device_id_parts}    1
    ${device_name}=    Strip String    ${device_name}
    ${parent_title_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[logics][generic_logic_title_no_extender]
    ...    replacing_value={name}    new_value=${device_name}
    Wait Until Element Is Visible    ${parent_title_xpath}    timeout=5s
    IF    '${device_name}' != 'CLX-1DIM4'
        ${digital_button_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[signals][signal_type_button]
        ...    replacing_value={type}    new_value=Digital
        Wait Until Element Is Visible    ${digital_button_xpath}    timeout=5s
    END

Copy TC9 Device Programming Source
    [Arguments]                                                                              ${device_id}
    Wait Until Keyword Succeeds    3x    1s    Select And Copy TC9 Device Programming Source    ${device_id}

Select And Copy TC9 Device Programming Source
    [Arguments]    ${device_id}
    ${device_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                      replacing_value={name}    new_value=${device_id}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${device_xpath}    timeout=10s
    Wait Until Keyword Succeeds    10s    500ms    Scroll Element Into View    xpath:${device_xpath}
    Safe Click Element    xpath:${device_xpath}
    Press Copy Shortcut

Verify TC9 Duplicate Device Programming Available
    [Arguments]                                                                              ${device_id}
    ${device_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                      replacing_value={name}    new_value=${device_id}
    Verify Duplicate Device Programming Availability                                        ${device_xpath}    ${True}

Verify TC9 Duplicate Device Programming Unavailable
    [Arguments]                                                                              ${source_device_id}    ${target_device_id}
    ${source_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                      replacing_value={name}    new_value=${source_device_id}
    ${target_children_xpath}=                                                                Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_child_project_items_by_id]
    ...                                                                                      replacing_value={device_id}    new_value=${target_device_id}
    ${target_children_before}=                                                               Get Element Count    xpath:${target_children_xpath}
    Verify Duplicate Device Programming Availability                                         ${source_xpath}    ${False}
    ${target_children_after}=                                                                Get Element Count    xpath:${target_children_xpath}
    Should Be Equal As Integers                                                              ${target_children_after}    ${target_children_before}
    Verify TC9 TST Target Signal Snapshot                                                    ${target_device_id}

Decline TC9 Duplicate Device Programming
    [Arguments]                                                                              ${device_id}
    ${device_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                      replacing_value={name}    new_value=${device_id}
    Decline Duplicate Device Programming                                                    ${device_xpath}
    Verify TC9 TST Target Signal Snapshot                                                    ${device_id}

Verify TC9 TST Target Signal Snapshot
    [Arguments]                                                                              ${device_id}
    Wait Until Keyword Succeeds                                                              3x    1s    Open TC9 Parent Device Detail    ${device_id}
    ${target_digital_join}=                                                                  Get TC9 Device Signal Text    TST-1080    I1L1    Digital
    ${target_analog_join}=                                                                   Get TC9 Device Signal Text    TST-1080    I2L1    Analog
    ${target_serial_join}=                                                                   Get TC9 Device Signal Text    TST-1080    I3L1    Serial
    Should Be Equal As Strings                                                               ${target_digital_join}    ${TC9_TST_TARGET_DIGITAL}
    Should Be Equal As Strings                                                               ${target_analog_join}    ${TC9_TST_TARGET_ANALOG}
    Should Be Equal As Strings                                                               ${target_serial_join}    ${TC9_TST_TARGET_SERIAL}
    Should Not Be Equal As Strings                                                           ${target_digital_join}    ${TC9_TST_SOURCE_DIGITAL}
    Should Not Be Equal As Strings                                                           ${target_analog_join}    ${TC9_TST_SOURCE_ANALOG}
    Should Not Be Equal As Strings                                                           ${target_serial_join}    ${TC9_TST_SOURCE_SERIAL}
    Close Device Logic Module

Verify TC9 TST Target Signals Match Source
    [Arguments]                                                                              ${source_device_id}    ${target_device_id}
    Wait Until Keyword Succeeds                                                              3x    1s    Open TC9 Parent Device Detail    ${source_device_id}
    ${source_digital}=                                                                       Get TC9 Device Signal Text    TST-1080    I1L1    Digital
    ${source_analog}=                                                                        Get TC9 Device Signal Text    TST-1080    I2L1    Analog
    ${source_serial}=                                                                        Get TC9 Device Signal Text    TST-1080    I3L1    Serial
    Close Device Logic Module
    Wait Until Keyword Succeeds                                                              3x    1s    Open TC9 Parent Device Detail    ${target_device_id}
    ${target_digital}=                                                                       Get TC9 Device Signal Text    TST-1080    I1L1    Digital
    ${target_analog}=                                                                        Get TC9 Device Signal Text    TST-1080    I2L1    Analog
    ${target_serial}=                                                                        Get TC9 Device Signal Text    TST-1080    I3L1    Serial
    Should Be Equal As Strings                                                               ${target_digital}    ${source_digital}
    Should Be Equal As Strings                                                               ${target_analog}    ${source_analog}
    Should Be Equal As Strings                                                               ${target_serial}    ${source_serial}
    Should Not Be Equal As Strings                                                           ${target_digital}    ${TC9_TST_TARGET_DIGITAL}
    Should Not Be Equal As Strings                                                           ${target_analog}    ${TC9_TST_TARGET_ANALOG}
    Should Not Be Equal As Strings                                                           ${target_serial}    ${TC9_TST_TARGET_SERIAL}
    Close Device Logic Module

Verify TC9 Device Signal Names Match Source
    [Arguments]                                                                              ${source_device_id}    ${target_device_id}
    ...                                                                                      ${device_name}    ${signal_side}    ${signal_type}    ${target_only_name}=${EMPTY}
    Wait Until Keyword Succeeds                                                              3x    1s    Open TC9 Parent Device Detail    ${source_device_id}
    ${source_signal}=    Wait Until Keyword Succeeds    10s    500ms    Get TC9 Device Signal Text    ${device_name}    ${signal_side}    ${signal_type}
    Close Device Logic Module
    Wait Until Keyword Succeeds                                                              3x    1s    Open TC9 Parent Device Detail    ${target_device_id}
    ${target_signal}=    Wait Until Keyword Succeeds    10s    500ms    Get TC9 Device Signal Text    ${device_name}    ${signal_side}    ${signal_type}
    Should Be Equal As Strings                                                               ${target_signal}    ${source_signal}
    IF    $target_only_name != ''
        Should Not Be Equal As Strings                                                       ${target_signal}    ${target_only_name}
    END
    Close Device Logic Module

Get TC9 Device Signal Text
    [Arguments]                                                                              ${device_name}    ${signal_side}    ${signal_type}
    IF    '${device_name}' != 'CLX-1DIM4'
        ${signal_type_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[signals][signal_type_button]
        ...    replacing_value={type}    new_value=${signal_type}
        Click Element    xpath:${signal_type_xpath}
    END
    ${signal_text}=                                                                           Get Signal Text    ${device_name}    ${signal_side}
    RETURN                                                                                   ${signal_text}

Verify TC9 Solution Dirty State
    [Arguments]                                                                              ${expected_dirty}
    ${title}=                                                                                SeleniumLibrary.Get Title
    IF    ${expected_dirty}
        Should Contain                                                                       ${title}    *
    ELSE
        Should Not Contain                                                                   ${title}    *
    END

Set TC9 Device Comment
    [Arguments]                                                                              ${device_name}    ${instance_index}    ${comment}
    ${device_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=${device_name}
    ${device_xpath}=                                                                         Set Variable    (${device_xpath})[${instance_index}]
    Wait Until Element Is Visible                                                            xpath:${device_xpath}    timeout=10s
    Click Element                                                                            xpath:${device_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    timeout=10s
    Clear Element Text                                                                        ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Input Text                                                                               ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ${comment}
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${actual_comment}=                                                                       Get Element Attribute
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    ...                                                                                      value
    Should Be Equal As Strings                                                               ${actual_comment}    ${comment}

Create TC9 UI Project Fixture
    [Arguments]                                                                              ${project_name}    ${page_name}
    Custom Add UI Project                                                                    sol_name=${project_name}
    ${project_xpath}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}    new_value=${project_name}
    Wait Until Element Is Visible                                                            ${project_xpath}    timeout=10s
    ${collapsed_expander_xpath}=                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][ui_project_row_expander_collapsed_by_name]
    ...                                                                                      replacing_value={project_name}    new_value=${project_name}
    ${expanded_expander_xpath}=                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][ui_project_row_expander_expanded_by_name]
    ...                                                                                      replacing_value={project_name}    new_value=${project_name}
    ${is_collapsed}=                                                                         Run Keyword And Return Status    Element Should Be Visible    xpath:${collapsed_expander_xpath}
    IF    ${is_collapsed}
        Click Element                                                                        xpath:${collapsed_expander_xpath}
        Wait Until Element Is Visible                                                        xpath:${expanded_expander_xpath}    timeout=10s
    END
    Open Context Menu                                                                        ${project_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][hamburger_menu_unorderd_list]    timeout=5s
    Wait Until Element Is Enabled                                                            ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_create][page_name]    timeout=10s
    Input Text                                                                               ${CCIDE_Locators}[solution_create][page_name]    ${page_name}
    Wait Until Element Is Enabled                                                            ${CCIDE_Locators}[solution_create][create_page]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_create][create_page]
    ${page_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_create][ui_page]
    ...                                                                                      replacing_value={project_name}    new_value=${project_name}
    ${page_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${page_xpath}
    ...                                                                                      replacing_value={page_name}    new_value=${page_name}
    Wait Until Element Is Visible                                                            xpath:${page_xpath}    timeout=10s
    Drag and Drop Components                                                                 @{TC9_COMPONENTS}
    ${page_close_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[canvas][page_tab_close]
    ...                                                                                      replacing_value=PAGENAME    new_value=${page_name}
    Wait Until Element Is Visible                                                            ${page_close_xpath}    timeout=10s
    Click Element                                                                            ${page_close_xpath}
    ${save_dialog_visible}=                                                                  Run Keyword And Return Status
    ...                                                                                      Wait Until Element Is Visible    ${CCIDE_Locators}[close_page_dialog][title]    timeout=5s
    IF    ${save_dialog_visible}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[close_page_dialog][confirm_save]    timeout=5s
        Click Element                                                                        ${CCIDE_Locators}[close_page_dialog][confirm_save]
        Wait Until Element Is Not Visible                                                    ${CCIDE_Locators}[close_page_dialog][title]    timeout=10s
    END
    Wait Until Element Is Not Visible                                                        ${page_close_xpath}    timeout=10s

Get TC9 Device Tree Identifier
    [Arguments]                                                                              ${device_name}    ${instance_index}
    ${device_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=${device_name}
    ${device_xpath}=                                                                         Set Variable    (${device_xpath})[${instance_index}]
    Wait Until Element Is Visible                                                            xpath:${device_xpath}    timeout=10s
    ${device_id}=                                                                            Get Element Attribute    xpath:${device_xpath}    id
    RETURN                                                                                   ${device_id}

Get TC9 Device Tree Identifiers
    [Arguments]    ${device_name}
    ${device_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    @{device_nodes}=    Get WebElements    xpath:${device_xpath}
    @{device_ids}=    Create List
    FOR    ${device_node}    IN    @{device_nodes}
        ${device_id}=    Get Element Attribute    ${device_node}    id
        Append To List    ${device_ids}    ${device_id}
    END
    RETURN    ${device_ids}

Set TC9 Device Comment By Identifier
    [Arguments]    ${device_id}    ${comment}
    Click Element    xpath://div[@id='${device_id}']
    Wait Until Element Is Visible    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    timeout=10s
    Clear Element Text    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Input Text    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ${comment}
    SeleniumLibrary.Press Keys    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    Wait Until Keyword Succeeds    5s    500ms    Verify TC9 Selected Device Comment    ${comment}

Verify TC9 Selected Device Comment
    [Arguments]    ${expected_comment}
    ${actual_comment}=    Get Element Attribute    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    value
    Should Be Equal As Strings    ${actual_comment}    ${expected_comment}

Verify TC9 Device Comment By Identifier
    [Arguments]    ${device_id}    ${expected_comment}
    Click Element    xpath://div[@id='${device_id}']
    Wait Until Element Is Visible    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    timeout=10s
    ${actual_comment}=    Get Element Attribute    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    value
    Should Be Equal As Strings    ${actual_comment}    ${expected_comment}

Set TC9 Device UI Project
    [Arguments]                                                                              ${device_id}    ${ui_project}
    ${device_xpath}=                                                                         Set Variable    xpath://div[@id='${device_id}']/div[@data-ridetype='Simpl.Base.ProjectItem' and @draggable='True']
    Wait For Project Explorer Element With Scroll Fallback                                   ${device_xpath}    timeout=10s
    Scroll Element Into View                                                                 ${device_xpath}
    Safe Click Element                                                                       ${device_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    timeout=10s
    Select From List By Label                                                                ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    ${ui_project}
    ${selected_project}=                                                                     Get Selected List Label    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]
    Should Be Equal As Strings                                                               ${selected_project}    ${ui_project}
    Close Device Logic Module
    
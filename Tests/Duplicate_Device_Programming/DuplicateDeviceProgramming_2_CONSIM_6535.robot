
*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/SolutionSaveAs.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_6535
${PROJECT_NAME}                                                                              CONSIM_6535
${PROJECT_NAME_1}                                                                            CONSIM_6535-1
${PROJECT_NAME_2}                                                                            CONSIM_6535-2

*** Test Cases ***
DuplicateDeviceProgramming_2_CONSIM_6535
    [Documentation]    Validates device extenders and Duplicate Device Programming across compatible and mixed hardware.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run2    tag6
    [Teardown]                                                                               Close All Browsers

    #Step 1 - Create a new SIMPL project in Construct using CP4 hardware.
    Launch CCIDE Application
    
    ${run_stamp}=                                                                            Get Current Date    result_format=%Y%m%d%H%M%S
    ${run_solution_name}=                                                                    Catenate    SEPARATOR=_    TC2    ${run_stamp}
    ${run_project_name}=                                                                     Set Variable    ${run_solution_name}
    ${solutions_root}=                                                                       Get User Solutions Directory
    ${original_solution_file}=                                                               Join Path    ${solutions_root}    ${run_solution_name}    ${run_solution_name}.csln
    Custom Create SIMPLE Solution                                                            sol_name=${run_project_name}
    ...                                                                                      proj_name=${run_project_name}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    ...                                                                                      solution_directory=${solutions_root}

    Sleep                                                                                    2s

    #Step 2 - Add and label each source/target pair so duplicate DM-MD8x8 instances remain unambiguous.
    @{tc10_devices}=    Create List    TST-1080    TSW-1070    CLX-1DIM8    CLX-1DIM4    DM-MD8x8    DM-MD8x8
    Add Devices    @{tc10_devices}
    Set TC10 Device Comment    TST-1080    1    TC10_TST1080_SOURCE
    Set TC10 Device Comment    TSW-1070    1    TC10_TSW1070_TARGET
    Set TC10 Device Comment    CLX-1DIM8    1    TC10_CLX1DIM8_SOURCE
    Set TC10 Device Comment    CLX-1DIM4    1    TC10_CLX1DIM4_TARGET
    Set TC10 Device Comment    DM-MD8x8    1    TC10_DMMD8X8_SOURCE
    Set TC10 Device Comment    DM-MD8x8    2    TC10_DMMD8X8_TARGET
    ${tst_source_id}=    Get TC10 Device Tree Identifier    TST-1080    1
    ${tsw_target_id}=    Get TC10 Device Tree Identifier    TSW-1070    1
    ${clx_source_id}=    Get TC10 Device Tree Identifier    CLX-1DIM8    1
    ${clx_target_id}=    Get TC10 Device Tree Identifier    CLX-1DIM4    1
    ${dm_source_id}=    Get TC10 Device Tree Identifier    DM-MD8x8    1
    ${dm_target_id}=    Get TC10 Device Tree Identifier    DM-MD8x8    2
    Should Contain    ${tst_source_id}    TST-1080
    Should Contain    ${tsw_target_id}    TSW-1070
    Should Contain    ${clx_source_id}    CLX-1DIM8
    Should Contain    ${clx_target_id}    CLX-1DIM4
    Should Not Be Equal As Strings    ${dm_source_id}    ${dm_target_id}

    #Step 3 - On TST-1080 Source, add common and TST-1080-only device extenders. Program the parent and extenders.
    @{tc10_tst_extenders}=    Create List    Activity Detection.    Ethernet Offline Manager.    TST-1080 App Control    TST-1080 Audio Reserved Joins
    FOR    ${extender_name}    IN    @{tc10_tst_extenders}
        Add TC10 Device Extender    ${tst_source_id}    TST-1080    ${extender_name}
    END
    Program TC10 Device And Extenders    ${tst_source_id}    @{tc10_tst_extenders}
    Open TC10 Device Logic Module    ${tst_source_id}    TST-1080
    Add Signal Name to Device    Digital    I1L1    TST-1080    TC10_TST_SOURCE_INPUT
    Close Device Logic Module
    ${tst_source_input}=    Get TC10 Device Signal Text    ${tst_source_id}    TST-1080    I1L1    Digital
    Should Be Equal As Strings    ${tst_source_input}    TC10_TST_SOURCE_INPUT

    #Step 4 - Add the TSW-1070-only extender and target programming; verify TST-only entries are unavailable.
    Add TC10 Device Extender    ${tsw_target_id}    TSW-1070    TSW-1070 App Control
    Verify TC10 Extender Is Not Available    ${tsw_target_id}    TSW-1070    TST-1080 App Control
    Verify TC10 Extender Is Not Available    ${tsw_target_id}    TSW-1070    TST-1080 Audio Reserved Joins
    Program TC10 Device And Extenders    ${tsw_target_id}    TSW-1070 App Control
    Open TC10 Device Logic Module    ${tsw_target_id}    TSW-1070
    Add Signal Name to Device    Digital    I1L1    TSW-1070    TC10_TSW_TARGET_INPUT
    Close Device Logic Module
    ${tsw_target_input_before}=    Get TC10 Device Signal Text    ${tsw_target_id}    TSW-1070    I1L1    Digital
    Should Be Equal As Strings    ${tsw_target_input_before}    TC10_TSW_TARGET_INPUT
    Click On Save in ToolBar Menu

    #Step 5 - Continue through the DDP confirmation and child-removal list, then keep exact source names.
    Copy TC10 Device Programming Source    ${tst_source_id}
    ${tsw_target_xpath}=    Set Variable    xpath://div[@id='${tsw_target_id}']
    Complete TC10 Duplicate Device Programming    ${tsw_target_xpath}    TSW-1070 App Control
    
    #Step 6 - Only common extenders transfer; target-only and unsupported TST-only extenders are absent.
    Verify TC10 Device Extender Present    ${tsw_target_id}    Activity Detection.
    Verify TC10 Device Extender Present    ${tsw_target_id}    Ethernet Offline Manager.
    Verify TC10 Device Extender Absent    ${tsw_target_id}    TSW-1070 App Control
    Verify TC10 Device Extender Absent    ${tsw_target_id}    TST-1080 App Control
    Verify TC10 Device Extender Absent    ${tsw_target_id}    TST-1080 Audio Reserved Joins
    ${tsw_target_input_after}=    Get TC10 Device Signal Text    ${tsw_target_id}    TSW-1070    I1L1    Digital
    Should Be Equal As Strings    ${tsw_target_input_after}    ${tst_source_input}
    
    #Step 7 - Give the two DM-MD8x8 instances different, non-fixed input-card and endpoint chains.
    Add TC10 DM Input Card And Endpoint    ${dm_source_id}    DMC-C    HDBT Transmitter (DM Endpoint)
    Add TC10 DM Input Card And Endpoint    ${dm_target_id}    DMC-4K-C    DM-TX-200-C-2G (DM Endpoint)
    Verify TC10 DM Input Card And Endpoint    ${dm_source_id}    DMC-C    HDBT Transmitter
    Verify TC10 DM Input Card And Endpoint    ${dm_target_id}    DMC-4K-C    DM-TX-200-C-2G
    
    #Step 8 - Open DDP on the second DM-MD8x8 and verify its initial confirmation is displayed.
    Copy TC10 Device Programming Source    ${dm_source_id}
    ${dm_target_xpath}=    Set Variable    xpath://div[@id='${dm_target_id}']
    Open Duplicate Device Programming For Target    ${dm_target_xpath}
    Element Should Be Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_yes_button]
    Element Should Be Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_no_button]

    #Step 9 - Proceed past the first confirmation and verify the target-child removal list.
    ${dm_target_children_before_cancel}=    Get TC10 Device Child Snapshot    ${dm_target_id}
    Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_yes_button]
    ${dm_ddp_dialog_xpath}=    Set Variable
    ...    xpath://div[@role='dialog'][.//div[@data-rideid='title' and normalize-space(.)='Duplicate Device Programming']]
    Wait Until Element Is Visible    ${dm_ddp_dialog_xpath}//div[@data-rideid='prompt-list-items']    timeout=10s
    Wait Until Element Is Visible    ${dm_ddp_dialog_xpath}//div[@data-rideid='prompt-list-items']//li[contains(normalize-space(.),'DMC-4K-C')]    timeout=10s
    Wait Until Element Is Visible    ${dm_ddp_dialog_xpath}//div[@data-rideid='prompt-list-items']//li[contains(normalize-space(.),'DM-TX-200-C-2G')]    timeout=10s
    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][removal_continue_button]    timeout=10s
    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][removal_cancel_button]    timeout=10s

    #Step 10 - Click CANCEL and verify the target card/endpoint tree is unchanged.
    Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][removal_cancel_button]
    Wait Until Element Is Not Visible    ${dm_ddp_dialog_xpath}    timeout=10s
    ${dm_target_children_after_cancel}=    Get TC10 Device Child Snapshot    ${dm_target_id}
    Should Be Equal    ${dm_target_children_after_cancel}    ${dm_target_children_before_cancel}
    Verify TC10 DM Input Card And Endpoint    ${dm_target_id}    DMC-4K-C    DM-TX-200-C-2G

    #Step 11 - Invoke DDP again, CONTINUE through child removal, and complete naming options.
    Copy TC10 Device Programming Source    ${dm_source_id}
    ${dm_target_xpath}=    Set Variable    xpath://div[@id='${dm_target_id}']
    Complete TC10 Duplicate Device Programming    ${dm_target_xpath}    DMC-4K-C
    Verify TC10 DM Input Card And Endpoint    ${dm_target_id}    DMC-C    HDBT Transmitter
    ${old_dm_card_count}=    Get Element Count
    ...    xpath://div[@id='${dm_target_id}']/ancestor::li[1]//div[contains(@id,'Input 1: DMC-4K-C')]
    Should Be Equal As Integers    ${old_dm_card_count}    0

    #Step 12 - Generate source names and duplicate CLX-1DIM8 programming onto CLX-1DIM4.
    Program Signal Names For Symbol    ${clx_source_id}
    ${clx_source_digital}=    Get TC10 Device Signal Text    ${clx_source_id}    CLX-1DIM8    I1L1    Digital
    ${clx_target_tree_xpath}=    Set Variable    //div[@id='${clx_target_id}']
    Expand Tree Node By XPath    ${clx_target_tree_xpath}
    ${clx_target_fixed_children_before}=    Get TC10 Device Child Snapshot    ${clx_target_id}
    Should Not Be Empty    ${clx_target_fixed_children_before}    CLX-1DIM4 target should expose its built-in children before DDP.
    Copy TC10 Device Programming Source    ${clx_source_id}
    ${clx_target_xpath}=    Set Variable    xpath://div[@id='${clx_target_id}']
    Confirm Duplicate Device Programming    ${clx_target_xpath}
    # CLX-1DIM8 -> CLX-1DIM4 is a partial mapping: the app may skip the naming dialog and go straight to the warning toast.
    ${naming_shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]    timeout=5s
    IF    ${naming_shown}
        Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s
    END
    ${partial_mapping_toast_xpath}=    Set Variable
    ...    xpath://div[contains(@class,'k-notification-content') and (contains(translate(normalize-space(.),'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz'),'not all') or contains(translate(normalize-space(.),'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz'),'could not'))]
    Wait Until Element Is Visible    ${partial_mapping_toast_xpath}    timeout=10s
    ${partial_mapping_message}=    Get Text    ${partial_mapping_toast_xpath}
    Should Not Be Empty    ${partial_mapping_message}
    ${clx_target_digital_after}=    Get TC10 Device Signal Text    ${clx_target_id}    CLX-1DIM4    I1L1    Digital
    Should Be Equal As Strings    ${clx_target_digital_after}    ${clx_source_digital}

    #Step 13 - Verify the untouched CLX-1DIM4 built-in children survived the DDP operation.
    Expand Tree Node By XPath    ${clx_target_tree_xpath}
    ${clx_target_fixed_children_after}=    Get TC10 Device Child Snapshot    ${clx_target_id}
    FOR    ${fixed_child_id}    IN    @{clx_target_fixed_children_before}
        List Should Contain Value    ${clx_target_fixed_children_after}    ${fixed_child_id}
    END


*** Keywords ***
Set TC10 Device Comment
    [Arguments]    ${device_name}    ${instance_index}    ${comment}
    ${device_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    ${device_xpath}=    Set Variable    (${device_xpath})[${instance_index}]
    Wait Until Element Is Visible    xpath:${device_xpath}    timeout=10s
    Click Element    xpath:${device_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    timeout=10s
    Clear Element Text    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Input Text    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ${comment}
    SeleniumLibrary.Press Keys    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${actual_comment}=    Get Element Attribute    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    value
    Should Be Equal As Strings    ${actual_comment}    ${comment}

Get TC10 Device Tree Identifier
    [Arguments]    ${device_name}    ${instance_index}
    ${device_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    ${device_xpath}=    Set Variable    (${device_xpath})[${instance_index}]
    Wait Until Element Is Visible    xpath:${device_xpath}    timeout=10s
    ${device_id}=    Get Element Attribute    xpath:${device_xpath}    id
    RETURN    ${device_id}

Add TC10 Device Extender
    [Arguments]    ${device_id}    ${device_name}    ${extender_name}
    ${device_xpath}=    Set Variable    //div[@id='${device_id}']
    Open Extender Picker For Tree Node    ${device_xpath}    ${device_name}
    ${picker_item_xpath}=    Set Variable    xpath://div[@id='prompt-dlg-content' and normalize-space(.)='${extender_name}']
    Wait Until Element Is Visible    ${picker_item_xpath}    timeout=10s
    Click Element    ${picker_item_xpath}
    Click Element    ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][ok_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s
    Click On Save in ToolBar Menu
    Verify TC10 Device Extender Present    ${device_id}    ${extender_name}

Verify TC10 Extender Is Not Available
    [Arguments]    ${device_id}    ${device_name}    ${extender_name}
    ${device_xpath}=    Set Variable    //div[@id='${device_id}']
    Open Extender Picker For Tree Node    ${device_xpath}    ${device_name}
    ${picker_item_xpath}=    Set Variable    xpath://div[@id='prompt-dlg-content' and normalize-space(.)='${extender_name}']
    Element Should Not Be Visible    ${picker_item_xpath}
    Click Element    ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][cancel_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s

Verify TC10 Device Extender Present
    [Arguments]    ${device_id}    ${extender_name}
    ${extender_xpath}=    Get TC10 Device Extender XPath    ${device_id}    ${extender_name}
    Wait Until Element Is Visible    ${extender_xpath}    timeout=10s

Verify TC10 Device Extender Absent
    [Arguments]    ${device_id}    ${extender_name}
    ${extender_xpath}=    Get TC10 Device Extender XPath    ${device_id}    ${extender_name}
    Element Should Not Be Visible    ${extender_xpath}

Get TC10 Device Extender XPath
    [Arguments]    ${device_id}    ${extender_name}
    ${instance_id}=    Evaluate    $device_id.split(':', 1)[0]
    ${extenders_folder_xpath}=    Set Variable
    ...    xpath://div[@id='${device_id}']/ancestor::li[1]//div[@id='Extenders: ${instance_id}']
    Wait Until Element Is Visible    ${extenders_folder_xpath}    timeout=10s
    Scroll Element Into View    ${extenders_folder_xpath}
    Expand Tree Node By XPath    ${extenders_folder_xpath}
    ${extender_xpath}=    Set Variable
    ...    ${extenders_folder_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and @id='${extender_name}']
    RETURN    ${extender_xpath}

Program TC10 Device And Extenders
    [Arguments]    ${device_id}    @{extender_names}
    Program Signal Names For Symbol    ${device_id}
    FOR    ${extender_name}    IN    @{extender_names}
        ${extender_xpath}=    Get TC10 Device Extender XPath    ${device_id}    ${extender_name}
        Wait Until Element Is Visible    ${extender_xpath}    timeout=10s
        ${extender_id}=    Get Element Attribute    ${extender_xpath}    id
        Program Signal Names For Symbol    ${extender_id}
    END

Get TC10 Device Signal Text
    [Arguments]    ${device_id}    ${device_name}    ${signal_side}    ${signal_type}
    Open TC10 Device Logic Module    ${device_id}    ${device_name}
    ${signal_type_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_type_button]
    ...    replacing_value={type}    new_value=${signal_type}
    # Some devices (e.g. CLX dimmers) show a single signal list without Digital/Analog/Serial tabs.
    ${has_type_tab}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${signal_type_xpath}
    IF    ${has_type_tab}    Click Element    xpath:${signal_type_xpath}
    ${signal_text}=    Get Signal Text    ${device_name}    ${signal_side}
    Close Device Logic Module
    RETURN    ${signal_text}

Open TC10 Device Logic Module
    [Arguments]    ${device_id}    ${device_name}
    # Exact id match: the shared contains() locator also hits children like 'TSW-1070 Buttons'.
    ${device_xpath}=    Set Variable    xpath://div[@id='${device_id}']
    ${pin_div}=    Dynamic XPath Change for Signals    ${device_name}    I1L1
    ${pin_span}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device]
    ...    replacing_value={device_name}    new_value=${device_name}
    ${pin_span}=    Custom Dynamically Change the XPath    ${pin_span}    replacing_value={signal_side}    new_value=I1L1
    FOR    ${attempt}    IN RANGE    1    4
        Wait Until Element Is Visible    ${device_xpath}    timeout=10s
        Scroll Element Into View    ${device_xpath}
        # Tree rows can shift after expand/DDP re-render; select first so the double-click hits a settled row.
        Click Element    ${device_xpath}
        Sleep    1s
        IF    ${attempt} == 1
            Double Click Element    ${device_xpath}
        ELSE
            Open Context Menu    ${device_xpath}
            Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
            Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        END
        # Child symbols such as '<device> Buttons' have no I1L1 input, so this proves the device symbol opened.
        ${opened}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    xpath:${pin_div} | ${pin_span}    timeout=5s
        IF    ${opened}    RETURN
        Log    Attempt ${attempt}: wrong symbol opened for ${device_id}, retrying.    console=yes
        Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        Sleep    1s
    END
    Fail    Could not open the logic module for '${device_id}'.

Copy TC10 Device Programming Source
    [Arguments]    ${device_id}
    ${device_xpath}=    Set Variable    xpath://div[@id='${device_id}']
    Wait Until Element Is Visible    ${device_xpath}    timeout=10s
    Click Element    ${device_xpath}
    Press Copy Shortcut

Complete TC10 Duplicate Device Programming
    [Arguments]    ${target_device_xpath}    ${expected_removed_child}
    Open Duplicate Device Programming For Target    ${target_device_xpath}
    Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_yes_button]
    ${ddp_dialog_xpath}=    Set Variable
    ...    xpath://div[@role='dialog'][.//div[@data-rideid='title' and normalize-space(.)='Duplicate Device Programming']]
    Wait Until Element Is Visible    ${ddp_dialog_xpath}//div[@data-rideid='prompt-list-items']    timeout=10s
    Wait Until Element Is Visible    ${ddp_dialog_xpath}//div[@data-rideid='prompt-list-items']//li[contains(normalize-space(.),'${expected_removed_child}')]    timeout=10s
    Click Element    ${ddp_dialog_xpath}//div[@data-rideid='ok' and normalize-space(.)='CONTINUE']/ancestor::button[1]
    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]    timeout=10s
    Verify Duplicate Device Programming Naming Controls
    Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s

Get TC10 Device Child Snapshot
    [Arguments]    ${device_id}
    ${children_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][device_child_project_items_by_id]
    ...    replacing_value={device_id}    new_value=${device_id}
    @{child_elements}=    Get WebElements    xpath:${children_xpath}
    @{child_ids}=    Create List
    FOR    ${child_element}    IN    @{child_elements}
        ${child_id}=    Get Element Attribute    ${child_element}    id
        Append To List    ${child_ids}    ${child_id}
    END
    Sort List    ${child_ids}
    RETURN    ${child_ids}

Add TC10 DM Input Card And Endpoint
    [Arguments]    ${device_id}    ${card_name}    ${endpoint_name}
    ${device_xpath}=    Set Variable    //div[@id='${device_id}']
    Expand Tree Node By XPath    ${device_xpath}
    # DragNDrop() evaluates raw XPath, so these must not carry the 'xpath:' prefix.
    # The drop handler lives on the inner ProjectItem div, not the outer 'Input 1: ...' row.
    ${empty_input_slot_xpath}=    Set Variable
    ...    (${device_xpath}/ancestor::li[1]//div[@data-rideid='{Empty DM Input Card Expansion Slot}' and @data-ridetype='Simpl.Base.ProjectItem'])[1]
    Wait Until Element Is Visible    xpath:${empty_input_slot_xpath}    timeout=15s
    Scroll Element Into View    xpath:${empty_input_slot_xpath}
    Search Device    ${card_name}
    ${card_source_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${card_name}
    ${drag_script}=    Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript    ${drag_script}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${card_source_xpath}    ${empty_input_slot_xpath}
    ${card_xpath}=    Set Variable
    ...    ${device_xpath}/ancestor::li[1]//div[contains(@id,'Input 1:') and contains(@id,'${card_name}') and not(contains(@id,'{Empty'))]
    Wait Until Element Is Visible    xpath:${card_xpath}    timeout=15s
    Expand Tree Node By XPath    ${card_xpath}
    ${advanced_xpath}=    Set Variable
    ...    ${device_xpath}/ancestor::li[1]//div[contains(@id,'${card_name} Advanced')]
    Wait Until Element Is Visible    xpath:${advanced_xpath}    timeout=15s
    Expand Tree Node By XPath    ${advanced_xpath}
    ${empty_endpoint_xpath}=    Set Variable    (${advanced_xpath}/ancestor::li[1]//div[contains(@id,'{Empty DM Endpoint Slot')])[1]
    Wait Until Element Is Visible    xpath:${empty_endpoint_xpath}    timeout=15s
    Scroll Element Into View    xpath:${empty_endpoint_xpath}
    Click Element    xpath:${empty_endpoint_xpath}
    Add Device Without Title Verification    ${endpoint_name}    0
    # The tree shows endpoints without the catalog's ' (DM Endpoint)' suffix.
    ${endpoint_tree_name}=    Replace String    ${endpoint_name}    ${SPACE}(DM Endpoint)    ${EMPTY}
    Wait Until Element Is Visible    xpath:${advanced_xpath}/ancestor::li[1]//div[contains(@id,'${endpoint_tree_name}')]    timeout=15s

Verify TC10 DM Input Card And Endpoint
    [Arguments]    ${device_id}    ${card_name}    ${endpoint_fragment}
    ${device_xpath}=    Set Variable    //div[@id='${device_id}']
    ${card_xpath}=    Set Variable
    ...    (${device_xpath}/ancestor::li[1]//div[contains(@id,'Input 1:') and contains(@id,'${card_name}') and not(contains(@id,'{Empty'))])[1]
    Wait Until Element Is Visible    xpath:${card_xpath}    timeout=10s
    # Endpoints live under '<card> Advanced', which is collapsed (not rendered) after DDP or reload.
    Expand Tree Node By XPath    ${card_xpath}
    ${advanced_xpath}=    Set Variable    (${card_xpath}/ancestor::li[1]//div[contains(@id,'${card_name} Advanced')])[1]
    Wait Until Element Is Visible    xpath:${advanced_xpath}    timeout=10s
    Expand Tree Node By XPath    ${advanced_xpath}
    Wait Until Element Is Visible    xpath:${advanced_xpath}/ancestor::li[1]//div[contains(@id,'${endpoint_fragment}')]    timeout=10s

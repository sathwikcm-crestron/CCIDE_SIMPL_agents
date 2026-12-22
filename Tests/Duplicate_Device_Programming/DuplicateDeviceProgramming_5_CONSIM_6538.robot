*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/SolutionSaveAs.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_6538
${PROJECT_NAME}                                                                              CONSIM_6538
${LOGIC_NAME}                                                                                Interlock
${MODULE_NAME}                                                                               AccuWater R116 (cm)
${DM_CHASSIS}                                                                                DM-MD8x8
${DM_CARD}                                                                                   DMC-4K-C
${DM_CARD_SOURCE_COMMENT}                                                                    DDP5_DMC4KC_SOURCE
${DM_CARD_TARGET_COMMENT}                                                                    DDP5_DMC4KC_TARGET

*** Test Cases ***
DuplicateDeviceProgramming_5_CONSIM_6538
    [Documentation]    Validates device extenders and Duplicate Device Programming across compatible and mixed hardware.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run4    tag3
    [Teardown]                                                                               Close All Browsers

    #Step 1 - Create a new SIMPL project in Construct using CP4 hardware.
    Launch CCIDE Application
    
    ${run_stamp}=                                                                            Get Current Date    result_format=%Y%m%d%H
    ${run_solution_name}=                                                                    Catenate    SEPARATOR=_    CON_6538    ${run_stamp}
    ${run_project_name}=                                                                     Set Variable    ${run_solution_name}
    ${solutions_root}=                                                                       Get User Solutions Directory
    ${original_solution_file}=                                                               Join Path    ${solutions_root}    ${run_solution_name}    ${run_solution_name}.csln
    Custom Create SIMPLE Solution                                                            sol_name=${run_project_name}
    ...                                                                                      proj_name=${run_project_name}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    ...                                                                                      solution_directory=${solutions_root}

    #Step 2 - Add TST-1080 Source/Target, CLX-1DIM4, SNMP, a logic symbol, a module, and a DM chassis with two 
    # similar child devices such as identical input cards/endpoints.
    Add Modules    ${MODULE_NAME}
    Add Logic using Double Click    ${LOGIC_NAME}
    Add Devices    TST-1080    TST-1080    CLX-1DIM4    SNMP    ${DM_CHASSIS}
    ${tst_source_xpath}=    Get DDP5 Device XPath    TST-1080    1
    ${tst_target_xpath}=    Get DDP5 Device XPath    TST-1080    2
    Should Not Be Equal As Strings    ${tst_source_xpath}    ${tst_target_xpath}
    Set DDP5 Node Comment    ${tst_source_xpath}    DDP5_TST1080_SOURCE
    Set DDP5 Node Comment    ${tst_target_xpath}    DDP5_TST1080_TARGET
    ${clx_xpath}=    Get DDP5 Device XPath    CLX-1DIM4    1
    ${snmp_xpath}=    Set Variable    (//div[contains(@class,'project-workspace-item') and substring-after(@id,': ')='SNMP'])[1]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${snmp_xpath}    timeout=10s
    ${dm_xpath}=    Get DDP5 Device XPath    ${DM_CHASSIS}    1
    Click On Save in ToolBar Menu
    Add DDP5 DM Input Card    ${dm_xpath}    ${DM_CARD}
    Add DDP5 DM Input Card    ${dm_xpath}    ${DM_CARD}
    ${dm_card_source_xpath}=    Get DDP5 DM Card XPath    ${dm_xpath}    ${DM_CARD}    1
    ${dm_card_target_xpath}=    Get DDP5 DM Card XPath    ${dm_xpath}    ${DM_CARD}    2
    Set DDP5 Node Comment    ${dm_card_source_xpath}    ${DM_CARD_SOURCE_COMMENT}
    Set DDP5 Node Comment    ${dm_card_target_xpath}    ${DM_CARD_TARGET_COMMENT}
    ${logic_xpath}=    Get DDP5 Programming Item XPath    ${LOGIC_NAME}
    ${module_xpath}=    Get DDP5 Programming Item XPath    ${MODULE_NAME}

    #Step 3 - Right-click TST-1080 Target when nothing device-related is copied.
    Verify DDP5 Not Offered    ${tst_target_xpath}
    
    #Step 4 - Copy a signal from a detailed view and right-click TST-1080 Target.
    Copy DDP5 Device Signals    ${tst_source_xpath}    TST-1080    1
    Verify DDP5 Not Offered    ${tst_target_xpath}
    
    #Step 5 - Copy multiple signals and then copy a Programming folder/subsystem or logic symbol. Right-click 
    # TST-1080 Target after each non-device copy.
    Copy DDP5 Device Signals    ${tst_source_xpath}    TST-1080    3
    Verify DDP5 Not Offered    ${tst_target_xpath}
    Copy DDP5 Tree Node    ${logic_xpath}
    Verify DDP5 Not Offered    ${tst_target_xpath}
    
    #Step 6 - Copy TST-1080 Source and right-click TST-1080 Source itself.
    Copy DDP5 Tree Node    ${tst_source_xpath}
    Verify Duplicate Device Programming Availability    xpath:${tst_source_xpath}    ${False}
    
    #Step 7 - With TST-1080 Source still in clipboard, right-click TST-1080 Target.
    Verify Duplicate Device Programming Availability    xpath:${tst_target_xpath}    ${True}
    
    #Step 8 - With TST-1080 Source in clipboard, right-click incompatible targets such as CLX-1DIM4 and SNMP.
    Verify Duplicate Device Programming Availability    xpath:${clx_xpath}    ${False}
    Verify Duplicate Device Programming Availability    xpath:${snmp_xpath}    ${False}
    
    #Step 9 - With a device in the clipboard, right-click a logic symbol and module under the Programming node.
    # TST-1080 Source is still in the clipboard from Step 6; Programming items are incompatible targets.
    Verify Duplicate Device Programming Availability    xpath:${logic_xpath}    ${False}
    Verify Duplicate Device Programming Availability    xpath:${module_xpath}    ${False}
    
    #Step 10 - Press Ctrl+V while focus is on Hardware tree or Programming tree with non-device clipboard content.
    Copy DDP5 Device Signals    ${tst_source_xpath}    TST-1080    1
    Paste DDP5 On Node And Verify No DDP    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]    verify_unchanged=${True}
    Paste DDP5 On Node And Verify No DDP    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    verify_unchanged=${True}
    
    #Step 11 - Copy a child device under the DM chassis and right-click a similar child target device.
    Copy DDP5 Tree Node    ${dm_card_source_xpath}
    Verify Duplicate Device Programming Availability    xpath:${dm_card_target_xpath}    ${True}
    
    #Step 12 - If child-device DDP is enabled, complete the workflow and verify the child target. If disabled, verify no 
    # paste/keyboard workaround can trigger DDP.
    # DMC-4K-C cards have no signals, so success is a clean DDP with the card tree intact.
    ${dm_slots_before}=    Get DDP5 DM Slot Snapshot    ${dm_xpath}
    ${tst_target_before}=    Get DDP5 Signal Snapshot    ${tst_target_xpath}    TST-1080
    Copy DDP5 Tree Node    ${dm_card_source_xpath}
    Run DDP5 Duplicate Device Programming    ${dm_card_target_xpath}
    Verify DDP5 No Failure Notification
    ${source_comment_after}=    Get DDP5 Node Comment    ${dm_card_source_xpath}
    Should Be Equal As Strings    ${source_comment_after}    ${DM_CARD_SOURCE_COMMENT}    msg=Child DDP changed the source card.
    ${target_comment_after}=    Get DDP5 Node Comment    ${dm_card_target_xpath}
    Log    Target ${DM_CARD} comment after DDP: '${target_comment_after}'    console=yes
    ${dm_slots_after}=    Get DDP5 DM Slot Snapshot    ${dm_xpath}
    Should Be Equal    ${dm_slots_after}    ${dm_slots_before}    msg=Child DDP changed the parent ${DM_CHASSIS} card slots.
    ${tst_target_after}=    Get DDP5 Signal Snapshot    ${tst_target_xpath}    TST-1080
    Should Be Equal    ${tst_target_after}    ${tst_target_before}    msg=Child DDP changed an unrelated device.


*** Keywords ***
Get DDP5 Device XPath
    [Arguments]    ${device_name}    ${instance_index}
    ${device_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    ${device_xpath}=    Set Variable    (${device_xpath})[${instance_index}]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${device_xpath}    timeout=10s
    ${device_id}=    Get Element Attribute    xpath:${device_xpath}    id
    RETURN    //div[@id='${device_id}']

Get DDP5 Programming Item XPath
    [Arguments]    ${item_name}
    Toggle Programming
    ${item_xpath}=    Set Variable    (//div[contains(@class,'project-workspace-item') and contains(@id,'${item_name}')])[1]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${item_xpath}    timeout=10s
    RETURN    ${item_xpath}

Get DDP5 DM Card XPath
    [Arguments]    ${dm_xpath}    ${card_name}    ${card_index}
    ${card_xpath}=    Set Variable
    ...    (${dm_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and starts-with(@id,'Input ') and substring-after(@id,': ')='${card_name}'])[${card_index}]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${card_xpath}    timeout=10s
    RETURN    ${card_xpath}

Select DDP5 Tree Node
    [Arguments]    ${node_xpath}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
    Wait Until Keyword Succeeds    10s    500ms    Scroll Element Into View    xpath:${node_xpath}
    Safe Click Element    xpath:${node_xpath}
    Sleep    500ms

Set DDP5 Node Comment
    [Arguments]    ${node_xpath}    ${comment}
    Select DDP5 Tree Node    ${node_xpath}
    ${comment_field}=    Set Variable    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Wait Until Element Is Visible    ${comment_field}    timeout=10s
    Clear Element Text    ${comment_field}
    Input Text    ${comment_field}    ${comment}
    SeleniumLibrary.Press Keys    ${comment_field}    ENTER
    ${actual_comment}=    Get Element Attribute    ${comment_field}    value
    Should Be Equal As Strings    ${actual_comment}    ${comment}

Add DDP5 DM Input Card
    [Arguments]    ${dm_xpath}    ${card_name}
    Expand Tree Node By XPath    ${dm_xpath}
    # The drop handler lives on the inner ProjectItem div, not the outer 'Input N: ...' row.
    ${empty_slot_xpath}=    Set Variable
    ...    (${dm_xpath}/ancestor::li[1]//div[@data-rideid='{Empty DM Input Card Expansion Slot}' and @data-ridetype='Simpl.Base.ProjectItem'])[1]
    # Exact name match: each card renders an 'Input N: <card> Advanced' child once expanded.
    ${cards_xpath}=    Set Variable
    ...    ${dm_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and starts-with(@id,'Input ') and substring-after(@id,': ')='${card_name}']
    ${cards_before}=    Get Element Count    xpath:${cards_xpath}
    Wait Until Element Is Visible    xpath:${empty_slot_xpath}    timeout=15s
    Scroll Element Into View    xpath:${empty_slot_xpath}
    Search Device    ${card_name}
    ${card_source_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${card_name}
    ${drag_script}=    Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript    ${drag_script}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${card_source_xpath}    ${empty_slot_xpath}
    ${expected_cards}=    Evaluate    ${cards_before} + 1
    Wait Until Keyword Succeeds    15s    1s    Page Should Contain Element    xpath:${cards_xpath}    limit=${expected_cards}

Copy DDP5 Tree Node
    [Arguments]    ${node_xpath}
    Select DDP5 Tree Node    ${node_xpath}
    Press Copy Shortcut

Copy DDP5 Device Signals
    [Documentation]    Opens the device detail view, selects ${signal_count} signals from I1L1 and copies them.
    [Arguments]    ${device_xpath}    ${device_title}    ${signal_count}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Select DDP5 Tree Node    ${device_xpath}
    Double Click Element    xpath:${device_xpath}
    Select Signal On A Logic    ${device_title}    I1L1
    ${extend_count}=    Evaluate    ${signal_count} - 1
    FOR    ${_}    IN RANGE    ${extend_count}
        SeleniumLibrary.Press Keys    ${None}    SHIFT+DOWN
    END
    Open Context Menu    ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][copy]    timeout=10s
    Click Element    ${CCIDE_Locators}[signals][right_click][copy]
    Close Device Logic Module

Get DDP5 Context Menu State
    [Documentation]    Returns 'enabled', 'disabled' or 'absent' for the DDP option on ${node_xpath}.
    [Arguments]    ${node_xpath}    ${copy_source_xpath}=${EMPTY}
    IF    $copy_source_xpath != ''
        Copy DDP5 Tree Node    ${copy_source_xpath}
    END
    Open Context Menu for xpath    ${node_xpath}
    ${ddp_count}=    Get Element Count    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]
    ${ddp_disabled_count}=    Get Element Count    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming_disabled]
    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    IF    ${ddp_count} == 0
        RETURN    absent
    ELSE IF    ${ddp_disabled_count} > 0
        RETURN    disabled
    END
    RETURN    enabled

Verify DDP5 Not Offered
    [Arguments]    ${node_xpath}
    ${state}=    Get DDP5 Context Menu State    ${node_xpath}
    Should Not Be Equal As Strings    ${state}    enabled
    ...    msg=Duplicate Device Programming is enabled on ${node_xpath} although the clipboard holds no device.

Paste DDP5 On Node And Verify No DDP
    [Arguments]    ${node_xpath}    ${verify_unchanged}=${False}
    ${items_xpath}=    Set Variable    ${node_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item')]
    ${items_before}=    Get Element Count    xpath:${items_xpath}
    Select DDP5 Tree Node    ${node_xpath}
    Press Paste Shortcut
    ${ddp_opened}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][title]    timeout=3s
    IF    ${ddp_opened}
        Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_no_button]
        Fail    Ctrl+V on ${node_xpath} opened the Duplicate Device Programming workflow.
    END
    Wait For Kendo Overlay To Clear    6s
    IF    ${verify_unchanged}
        ${items_after}=    Get Element Count    xpath:${items_xpath}
        Should Be Equal As Integers    ${items_after}    ${items_before}
        ...    msg=Ctrl+V on ${node_xpath} changed the tree (${items_before} -> ${items_after} items) with non-device clipboard content.
    END

Generate DDP5 Signal Names
    [Arguments]    ${node_xpath}
    Select DDP5 Tree Node    ${node_xpath}
    ${os_name}=    Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        SeleniumLibrary.Press Keys    xpath:${node_xpath}    COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys    xpath:${node_xpath}    CTRL+SHIFT+H
    END
    Sleep    500ms

Open DDP5 Detail
    [Arguments]    ${node_xpath}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]

Get DDP5 Node Comment
    [Arguments]    ${node_xpath}
    Select DDP5 Tree Node    ${node_xpath}
    ${comment_field}=    Set Variable    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Wait Until Element Is Visible    ${comment_field}    timeout=10s
    ${comment}=    Get Element Attribute    ${comment_field}    value
    RETURN    ${comment}

Verify DDP5 No Failure Notification
    ${failure_toast}=    Set Variable
    ...    xpath://div[contains(@class,'k-notification-content') and (contains(translate(normalize-space(.),'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz'),'could not') or contains(translate(normalize-space(.),'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz'),'error'))]
    ${failed}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${failure_toast}    timeout=3s
    IF    ${failed}
        ${message}=    Get Text    ${failure_toast}
        Fail    Duplicate Device Programming reported a failure: ${message}
    END

Get DDP5 DM Slot Snapshot
    [Documentation]    Returns the ids of the DM chassis input/output slot rows (cards and empty slots), ignoring card children.
    [Arguments]    ${dm_xpath}
    Expand Tree Node By XPath    ${dm_xpath}
    @{slots}=    Get WebElements
    ...    xpath:${dm_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and (starts-with(@id,'Input ') or starts-with(@id,'Outputs ')) and not(contains(@id,' Advanced'))]
    @{slot_ids}=    Create List
    FOR    ${slot}    IN    @{slots}
        ${slot_id}=    Get Element Attribute    ${slot}    id
        Append To List    ${slot_ids}    ${slot_id}
    END
    Should Not Be Empty    ${slot_ids}
    RETURN    ${slot_ids}

Get DDP5 Signal Snapshot
    [Documentation]    Opens the node's detail view and returns the text of every rendered join, in pin order.
    [Arguments]    ${node_xpath}    ${symbol_title}
    Open DDP5 Detail    ${node_xpath}
    ${joins_xpath}=    Set Variable
    ...    //div[contains(@title,'${symbol_title}')]//ancestor::div[contains(@id,'DefaultSymbol')][1]//div[starts-with(@id,'join_div_')]
    Wait Until Element Is Visible    xpath:(${joins_xpath})[1]    timeout=10s
    ...    error=${symbol_title} detail view did not render any joins.
    @{joins}=    Get WebElements    xpath:${joins_xpath}
    @{signal_names}=    Create List
    FOR    ${join}    IN    @{joins}
        ${signal_name}=    Get Text    ${join}
        Append To List    ${signal_names}    ${signal_name}
    END
    Close Device Logic Module
    RETURN    ${signal_names}

Run DDP5 Duplicate Device Programming
    [Arguments]    ${target_xpath}
    Confirm Duplicate Device Programming    xpath:${target_xpath}
    # Partial mappings can skip the naming dialog.
    ${naming_shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]    timeout=5s
    IF    ${naming_shown}
        Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s
    END
    Wait For Kendo Overlay To Clear    6s



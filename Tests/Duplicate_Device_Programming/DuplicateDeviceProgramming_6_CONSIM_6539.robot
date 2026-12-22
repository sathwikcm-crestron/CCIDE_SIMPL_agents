*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/SolutionSaveAs.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_6539
${PROJECT_NAME}                                                                              CONSIM_6539
${XPANEL_DEVICE}                                                                             XPanel 3.0 Crestron HTML5
${XPANEL_TREE_NAME}                                                                          XPanel 3.0
${EXTENDER_NAME}                                                                             Simulate Packet Reception
${EXTENDER_SIGNAL}                                                                           DDP6_SPR_SERIAL
${TST_SIGNAL_PREFIX}                                                                         DDP6_TST
${TST_SIGNAL_1}                                                                              DDP6_TST_PRESS1
${TST_SIGNAL_2}                                                                              DDP6_TST_PRESS2
${TST_SIGNAL_3}                                                                              DDP6_TST_PRESS3
${REPLACED_SIGNAL_PREFIX}                                                                    DDP6_SR
${CLX_PASTE_SIGNAL}                                                                          DDP6_CLX_PASTE
${RENAMED_SIGNAL}                                                                            DDP6_RENAMED_PRESS2

*** Test Cases ***
DuplicateDeviceProgramming_6_CONSIM_6539
    [Documentation]    Validates device extenders and Duplicate Device Programming across compatible and mixed hardware.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run3    tag4
    [Teardown]                                                                               Close All Browsers

    #Step 1 - #Step 1 - Create a new SIMPL project in Construct using CP4 hardware.
    Launch CCIDE Application
    
    ${run_stamp}=                                                                            Get Current Date    result_format=%Y%m%d%H
    ${run_solution_name}=                                                                    Catenate    SEPARATOR=_    CON_6539    ${run_stamp}
    ${run_project_name}=                                                                     Set Variable    ${run_solution_name}
    ${solutions_root}=                                                                       Get User Solutions Directory
    ${original_solution_file}=                                                               Join Path    ${solutions_root}    ${run_solution_name}    ${run_solution_name}.csln
    Custom Create SIMPLE Solution                                                            sol_name=${run_project_name}
    ...                                                                                      proj_name=${run_project_name}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    ...                                                                                      solution_directory=${solutions_root}

    #Step 2 - Add CLX-1DIM8 Source, CLX-1DIM4 Target, CNX-B2 Source, CNX-B4 Target, TST-1080 Source, and XPanel Target.
    Add Devices    CLX-1DIM8    CLX-1DIM4    CNX-B2    CNX-B4    TST-1080    ${XPANEL_DEVICE}
    ${clx_source}=    Get DDP6 Device XPath    CLX-1DIM8    1
    ${clx_target}=    Get DDP6 Device XPath    CLX-1DIM4    1
    ${cnx_source}=    Get DDP6 Device XPath    CNX-B2    1
    ${cnx_target}=    Get DDP6 Device XPath    CNX-B4    1
    ${tst_source}=    Get DDP6 Device XPath    TST-1080    1
    ${xpanel_target}=    Get DDP6 Device XPath    ${XPANEL_TREE_NAME}    1
    Set DDP6 Node Comment    ${clx_source}    DDP6_CLX_SOURCE
    Set DDP6 Node Comment    ${clx_target}    DDP6_CLX_TARGET
    Set DDP6 Node Comment    ${cnx_source}    DDP6_CNX_SOURCE
    Set DDP6 Node Comment    ${cnx_target}    DDP6_CNX_TARGET
    Set DDP6 Node Comment    ${tst_source}    DDP6_TST_SOURCE
    Set DDP6 Node Comment    ${xpanel_target}    DDP6_XPANEL_TARGET

    #Step 3 - Program the source devices with representative signals and copy/routing data, then perform DDP to the 
    # corresponding target
    Open DDP6 Detail    ${tst_source}    TST-1080
    Add Signal Name to Device    Digital    I1L1    TST-1080    ${TST_SIGNAL_1}
    Add Signal Name to Device    Digital    I1L2    TST-1080    ${TST_SIGNAL_2}
    Add Signal Name to Device    Digital    I1L3    TST-1080    ${TST_SIGNAL_3}
    # Reusing the I1L1 name on O1L1 routes the two joins together.
    Add Signal Name to Device    Digital    O1L1    TST-1080    ${TST_SIGNAL_1}
    Close Device Logic Module
    Generate DDP6 Signal Names    ${clx_source}
    Generate DDP6 Signal Names    ${cnx_source}
    Run DDP6 Duplicate Device Programming    ${clx_source}    ${clx_target}
    Run DDP6 Duplicate Device Programming    ${cnx_source}    ${cnx_target}
    Run DDP6 Duplicate Device Programming    ${tst_source}    ${xpanel_target}
    Verify DDP6 Signal Matches Source    ${clx_source}    CLX-1DIM8    ${clx_target}    CLX-1DIM4    I1L1
    Verify DDP6 Signal Matches Source    ${cnx_source}    CNX-B2    ${cnx_target}    CNX-B4    I1L1
    ${xpanel_signal}=    Get DDP6 Signal Text    ${xpanel_target}    ${XPANEL_TREE_NAME}    I1L1
    Should Be Equal As Strings    ${xpanel_signal}    ${TST_SIGNAL_1}

    #Step 4 - After DDP, use Hardware tree context menu to add Comment and Extended Comment on a target device.
    Edit DDP6 Comments Via Context Menu    ${xpanel_target}    DDP6_XPANEL_COMMENT    DDP6_XPANEL_EXTENDED_COMMENT

    #Step 5 - Use Show Detail from the target device context menu.
    Open DDP6 Detail    ${xpanel_target}    ${XPANEL_TREE_NAME}
    ${xpanel_pin}=    Dynamic XPath Change for Signals    ${XPANEL_TREE_NAME}    I1L1
    Wait Until Element Is Visible    xpath:${xpanel_pin}    timeout=10s
    ...    error=Show Detail did not open the ${XPANEL_TREE_NAME} target detail view.
    Close Device Logic Module

    #Step 6 - Use Search and Replace from the device context menu or shortcut on a duplicated target.
    Search And Replace On DDP6 Node    ${xpanel_target}    ${TST_SIGNAL_PREFIX}    ${REPLACED_SIGNAL_PREFIX}
    ${replaced_signal}=    Get DDP6 Signal Text    ${xpanel_target}    ${XPANEL_TREE_NAME}    I1L1
    ${expected_replaced}=    Replace String    ${TST_SIGNAL_1}    ${TST_SIGNAL_PREFIX}    ${REPLACED_SIGNAL_PREFIX}
    Should Be Equal As Strings    ${replaced_signal}    ${expected_replaced}

    #Step 7 - Use Paste Programming on a compatible target where clipboard programming is available.
    Open DDP6 Detail    ${clx_source}    CLX-1DIM8
    # CLX symbols have no Digital/Analog/Serial tabs, so name the pin directly.
    Add Signal name to Logic    CLX-1DIM8    I1L1    ${CLX_PASTE_SIGNAL}
    Close Device Logic Module
    Copy DDP6 Tree Node    ${clx_source}
    Paste DDP6 Programming    ${clx_target}
    ${clx_pasted}=    Get DDP6 Signal Text    ${clx_target}    CLX-1DIM4    I1L1
    Should Be Equal As Strings    ${clx_pasted}    ${CLX_PASTE_SIGNAL}

    #Step 8 - Comment out a source device, copy it, and run DDP to a target. Then comment out the target and repeat DDP.
    Toggle DDP6 Comment Out    ${cnx_source}    ${True}
    Run DDP6 Duplicate Device Programming    ${cnx_source}    ${cnx_target}
    Verify DDP6 Signal Matches Source    ${cnx_source}    CNX-B2    ${cnx_target}    CNX-B4    I1L1
    Toggle DDP6 Comment Out    ${cnx_target}    ${True}
    Run DDP6 Duplicate Device Programming    ${cnx_source}    ${cnx_target}
    Verify DDP6 Signal Matches Source    ${cnx_source}    CNX-B2    ${cnx_target}    CNX-B4    I1L1
    Wait For Project Explorer Element With Scroll Fallback    xpath:${cnx_source}    timeout=10s
    Wait For Project Explorer Element With Scroll Fallback    xpath:${cnx_target}    timeout=10s
    Toggle DDP6 Comment Out    ${cnx_source}    ${False}
    Toggle DDP6 Comment Out    ${cnx_target}    ${False}

    #Step 9 - On CNX-B2 Source, add and program a Simulate Packet Reception extender, DDP to CNX-B4 Target, then run 
    # Make Complete on the target.
    Add DDP6 Device Extender    ${cnx_source}    CNX-B2    ${EXTENDER_NAME}
    ${source_extender}=    Get DDP6 Extender XPath    ${cnx_source}    ${EXTENDER_NAME}
    Open DDP6 Detail    ${source_extender}    ${EXTENDER_NAME}
    Add Signal name to Logic    ${EXTENDER_NAME}    I1L1    ${EXTENDER_SIGNAL}
    Close Device Logic Module
    Run DDP6 Duplicate Device Programming    ${cnx_source}    ${cnx_target}
    Make DDP6 Node Complete    ${cnx_target}
    Verify DDP6 No Incomplete Markers    ${cnx_target}
    ${target_extender}=    Get DDP6 Extender XPath    ${cnx_target}    ${EXTENDER_NAME}
    ${target_extender_signal}=    Get DDP6 Signal Text    ${target_extender}    ${EXTENDER_NAME}    I1L1
    Should Be Equal As Strings    ${target_extender_signal}    ${EXTENDER_SIGNAL}

    #Step 10 - Set watch on all signals on TST-1080 Source, DDP to XPanel or compatible target, and inspect duplicated 
    # signals.
    Open DDP6 Detail    ${tst_source}    TST-1080
    Open DDP6 Signal Context Menu    TST-1080    I1L1
    Set Watch on All Signals on Symbol
    Validate Set Watch on a Signal on Symbol    TST-1080    I1L1
    Close Device Logic Module
    Run DDP6 Duplicate Device Programming    ${tst_source}    ${xpanel_target}
    Open DDP6 Detail    ${xpanel_target}    ${XPANEL_TREE_NAME}
    Validate Set Watch on a Signal on Symbol    ${XPANEL_TREE_NAME}    I1L1
    Close Device Logic Module

    #Step 11 - Clear watch on all signals from the source or target and inspect the other detailed view.
    Open DDP6 Detail    ${tst_source}    TST-1080
    Open DDP6 Signal Context Menu    TST-1080    I1L1
    Clear Watch on All Signals on Symbol
    Close Device Logic Module
    Open DDP6 Detail    ${xpanel_target}    ${XPANEL_TREE_NAME}
    Verify DDP6 Watch Cleared    ${XPANEL_TREE_NAME}    I1L1
    Close Device Logic Module

    #Step 12 - In Detailed View, perform single-signal copy/paste Input-to-Output and Output-to-Input on a duplicated 
    # target.
    Open DDP6 Detail    ${xpanel_target}    ${XPANEL_TREE_NAME}
    Copy DDP6 Signals    ${XPANEL_TREE_NAME}    I1L2
    Paste DDP6 Signals    ${XPANEL_TREE_NAME}    O1L2
    Verify DDP6 Signals Equal    ${XPANEL_TREE_NAME}    I1L2    O1L2
    Copy DDP6 Signals    ${XPANEL_TREE_NAME}    O1L2
    Paste DDP6 Signals    ${XPANEL_TREE_NAME}    I1L4
    Verify DDP6 Signals Equal    ${XPANEL_TREE_NAME}    O1L2    I1L4

    #Step 13 - Perform multi-signal copy/paste and drag-and-drop for several selected signals using Ctrl/Shift selection.
    Copy DDP6 Signals    ${XPANEL_TREE_NAME}    I1L1    3
    Paste DDP6 Signals    ${XPANEL_TREE_NAME}    O1L3
    Verify DDP6 Signals Equal    ${XPANEL_TREE_NAME}    I1L1    O1L3
    Verify DDP6 Signals Equal    ${XPANEL_TREE_NAME}    I1L2    O1L4
    Verify DDP6 Signals Equal    ${XPANEL_TREE_NAME}    I1L3    O1L5
    Drag DDP6 Selected Signals    ${XPANEL_TREE_NAME}    I1L1    3    O1L6
    Verify DDP6 Signals Equal    ${XPANEL_TREE_NAME}    I1L1    O1L6
    Close Device Logic Module

    #Step 14 - Use Signal Routing, Rename Signal Globally, and Delete Signal Globally on duplicated target signals, then 
    # rerun DDP with overwrite if prompted.
    Open DDP6 Detail    ${xpanel_target}    ${XPANEL_TREE_NAME}
    ${routed_signal}=    Get Signal Text    ${XPANEL_TREE_NAME}    I1L1
    Open Signal Routing Pane With Shortcut
    Validate Signal Routing Pane Is Visible
    ${routing_detail}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signal_routing][signal_detail]
    ...    replacing_value={name}    new_value=${routed_signal}
    Wait Until Element Is Visible    ${routing_detail}    timeout=10s
    Select Signal On A Logic    ${XPANEL_TREE_NAME}    I1L2
    Rename Signal Globally    ${RENAMED_SIGNAL}
    ${renamed_target}=    Get Signal Text    ${XPANEL_TREE_NAME}    I1L2
    Should Be Equal As Strings    ${renamed_target}    ${RENAMED_SIGNAL}
    Delete DDP6 Signal Globally    ${XPANEL_TREE_NAME}    I1L3
    Close Device Logic Module
    ${renamed_source}=    Get DDP6 Signal Text    ${tst_source}    TST-1080    I1L2
    Should Be Equal As Strings    ${renamed_source}    ${RENAMED_SIGNAL}    msg=Global rename did not reach the shared source signal.
    Run DDP6 Duplicate Device Programming    ${tst_source}    ${xpanel_target}
    Verify DDP6 Signal Matches Source    ${tst_source}    TST-1080    ${xpanel_target}    ${XPANEL_TREE_NAME}    I1L1
    Verify DDP6 Signal Matches Source    ${tst_source}    TST-1080    ${xpanel_target}    ${XPANEL_TREE_NAME}    I1L2

    #Step 15 - Run DDP from one TST-1080 to another, and then try to delete the targeted device.
    Add Devices    TST-1080
    ${tst_target}=    Get DDP6 Device XPath    TST-1080    2
    Run DDP6 Duplicate Device Programming    ${tst_source}    ${tst_target}
    Verify DDP6 Signal Matches Source    ${tst_source}    TST-1080    ${tst_target}    TST-1080    I1L1
    Delete Tree Node Using Context Menu    ${tst_target}
    Page Should Not Contain Element    xpath:${tst_target}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${tst_source}    timeout=10s

    #Step 16 - Build/compile the solution.
    Open Context Menu    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Wait For Kendo Overlay To Clear    6s
    Click On Save in ToolBar Menu
    Compiling the project    type=xpath
    ...    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    ${build_output}=    Verify LPZ Generated In Build Output
    Should Not Contain    ${build_output}    Build Finished with Errors


*** Keywords ***
Get DDP6 Device XPath
    [Arguments]    ${device_name}    ${instance_index}
    # contains() because some catalog devices (e.g. XPanel 3.0) carry extra text after the name in their tree id.
    ${device_xpath}=    Set Variable
    ...    (//div[(starts-with(@id,'IP-ID-') or starts-with(@id,'ID-')) and contains(@id,': ${device_name}') and not(contains(@id,': ${device_name}-'))])[${instance_index}]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${device_xpath}    timeout=10s
    ${device_id}=    Get Element Attribute    xpath:${device_xpath}    id
    RETURN    //div[@id='${device_id}']

Select DDP6 Tree Node
    [Arguments]    ${node_xpath}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
    Wait Until Keyword Succeeds    10s    500ms    Scroll Element Into View    xpath:${node_xpath}
    Safe Click Element    xpath:${node_xpath}
    Sleep    500ms

Set DDP6 Node Comment
    [Arguments]    ${node_xpath}    ${comment}
    Select DDP6 Tree Node    ${node_xpath}
    ${comment_field}=    Set Variable    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Wait Until Element Is Visible    ${comment_field}    timeout=10s
    Clear Element Text    ${comment_field}
    Input Text    ${comment_field}    ${comment}
    SeleniumLibrary.Press Keys    ${comment_field}    ENTER
    ${actual_comment}=    Get Element Attribute    ${comment_field}    value
    Should Be Equal As Strings    ${actual_comment}    ${comment}

Edit DDP6 Comments Via Context Menu
    [Arguments]    ${node_xpath}    ${comment}    ${extended_comment}
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[properties][comment]    timeout=10s
    Clear Element Text    xpath:${CCIDE_Locators}[properties][comment]
    Input Text    xpath:${CCIDE_Locators}[properties][comment]    ${comment}
    SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[properties][comment]    ENTER
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[properties][extended_comment]    timeout=10s
    Clear Element Text    xpath:${CCIDE_Locators}[properties][extended_comment]
    Input Text    xpath:${CCIDE_Locators}[properties][extended_comment]    ${extended_comment}
    SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[properties][extended_comment]    ENTER
    # Re-select the node so the grid reloads saved values rather than the edited inputs.
    Select DDP6 Tree Node    ${node_xpath}
    ${saved_comment}=    Get Element Attribute    xpath:${CCIDE_Locators}[properties][comment]    value
    ${saved_extended}=    Get Element Attribute    xpath:${CCIDE_Locators}[properties][extended_comment]    value
    Should Be Equal As Strings    ${saved_comment}    ${comment}
    Should Be Equal As Strings    ${saved_extended}    ${extended_comment}
    Wait Until Element Is Visible    xpath:${node_xpath}//span[contains(@title,'${comment}')]    timeout=10s
    ...    error=Comment '${comment}' is not reflected on the tree node.

Copy DDP6 Tree Node
    [Arguments]    ${node_xpath}
    Select DDP6 Tree Node    ${node_xpath}
    Press Copy Shortcut

Open DDP6 Detail
    [Arguments]    ${node_xpath}    ${symbol_title}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Wait Until Element Is Visible    xpath://div[contains(@title,'${symbol_title}')]//ancestor::div[contains(@id,'DefaultSymbol')]    timeout=10s

Get DDP6 Signal Text
    [Arguments]    ${node_xpath}    ${symbol_title}    ${signal_side}
    Open DDP6 Detail    ${node_xpath}    ${symbol_title}
    ${signal_text}=    Get Signal Text    ${symbol_title}    ${signal_side}
    Close Device Logic Module
    RETURN    ${signal_text}

Verify DDP6 Signal Matches Source
    [Arguments]    ${source_xpath}    ${source_title}    ${target_xpath}    ${target_title}    ${signal_side}
    ${source_signal}=    Get DDP6 Signal Text    ${source_xpath}    ${source_title}    ${signal_side}
    ${target_signal}=    Get DDP6 Signal Text    ${target_xpath}    ${target_title}    ${signal_side}
    Should Not Be Empty    ${source_signal}    msg=${source_title} ${signal_side} has no programming to compare.
    Should Be Equal As Strings    ${target_signal}    ${source_signal}

Generate DDP6 Signal Names
    [Arguments]    ${node_xpath}
    Select DDP6 Tree Node    ${node_xpath}
    ${os_name}=    Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        SeleniumLibrary.Press Keys    xpath:${node_xpath}    COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys    xpath:${node_xpath}    CTRL+SHIFT+H
    END
    Sleep    500ms

Run DDP6 Duplicate Device Programming
    [Arguments]    ${source_xpath}    ${target_xpath}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Copy DDP6 Tree Node    ${source_xpath}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${target_xpath}    timeout=10s
    Confirm Duplicate Device Programming    xpath:${target_xpath}
    # Partial mappings can skip the naming dialog.
    ${naming_shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]    timeout=5s
    IF    ${naming_shown}
        Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s
    END
    Dismiss Already Exists Notifications
    Wait For Kendo Overlay To Clear    6s

Search And Replace On DDP6 Node
    [Arguments]    ${node_xpath}    ${search_text}    ${replace_text}
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]
    Wait Until Element Is Visible    ${CCIDE_Locators}[search_and_replace][title]    timeout=10s
    Wait Until Element Is Visible    ${CCIDE_Locators}[search_and_replace][search_input]    timeout=10s
    # The dialog only commits a field's value on blur, so TAB out of each field before pressing OK.
    Clear Element Text    ${CCIDE_Locators}[search_and_replace][search_input]
    Input Text    ${CCIDE_Locators}[search_and_replace][search_input]    ${search_text}
    SeleniumLibrary.Press Keys    ${CCIDE_Locators}[search_and_replace][search_input]    TAB
    Click Element    ${CCIDE_Locators}[search_and_replace][replace_input]
    Clear Element Text    ${CCIDE_Locators}[search_and_replace][replace_input]
    Input Text    ${CCIDE_Locators}[search_and_replace][replace_input]    ${replace_text}
    SeleniumLibrary.Press Keys    ${CCIDE_Locators}[search_and_replace][replace_input]    TAB
    Sleep    500ms
    Wait Until Keyword Succeeds    5s    500ms
    ...    Element Attribute Value Should Be    ${CCIDE_Locators}[search_and_replace][search_input]    value    ${search_text}
    Wait Until Keyword Succeeds    5s    500ms
    ...    Element Attribute Value Should Be    ${CCIDE_Locators}[search_and_replace][replace_input]    value    ${replace_text}
    Click Element    ${CCIDE_Locators}[search_and_replace][ok]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[search_and_replace][title]    timeout=10s
    Wait For Kendo Overlay To Clear    6s

Paste DDP6 Programming
    [Arguments]    ${target_xpath}
    Open Context Menu for xpath    ${target_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][hardware][right_click][paste_programming]    timeout=10s
    Element Should Not Be Visible    ${CCIDE_Locators}[solution_explorer][hardware][right_click][paste_programming_disabled]
    ...    message=Paste Programming is disabled although compatible programming is in the clipboard.
    Click Element    ${CCIDE_Locators}[solution_explorer][hardware][right_click][paste_programming]
    Wait Until Element Is Visible    ${CCIDE_Locators}[copy_programming_dialog][title]    timeout=10s
    ...    error=Paste Programming did not show the Copy Programming confirmation.
    Click Element    ${CCIDE_Locators}[copy_programming_dialog][ok_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[copy_programming_dialog][title]    timeout=10s
    Handle DDP6 Overwrite Prompt
    # A toast is expected only if part of the programming cannot be pasted; log it rather than fail.
    ${toast_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath://div[contains(@class,'k-notification-content')]    timeout=3s
    IF    ${toast_visible}
        ${toast_text}=    Get Text    xpath://div[contains(@class,'k-notification-content')]
        Log    Paste Programming toast: ${toast_text}    level=WARN
    END
    Dismiss Already Exists Notifications
    Wait For Kendo Overlay To Clear    6s

Toggle DDP6 Comment Out
    [Documentation]    Sets the node's commented-out state to ${expect_commented}; the menu item toggles, so it is only clicked when needed.
    [Arguments]    ${node_xpath}    ${expect_commented}
    ${commented_marker}=    Set Variable    ${node_xpath}//span[contains(@title,'Symbol is commented out.')]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
    ${is_commented}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${commented_marker}
    Log    ${node_xpath} commented out before toggle: ${is_commented}    console=yes
    IF    ${is_commented} == ${expect_commented}
        Log    ${node_xpath} is already in the requested commented state (${expect_commented}).    level=WARN
        RETURN
    END
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    IF    ${expect_commented}
        Wait Until Element Is Visible    xpath:${commented_marker}    timeout=10s
    ELSE
        Wait Until Element Is Not Visible    xpath:${commented_marker}    timeout=10s
    END

Add DDP6 Device Extender
    [Arguments]    ${device_xpath}    ${device_name}    ${extender_name}
    Open Extender Picker For Tree Node    ${device_xpath}    ${device_name}
    ${picker_item_xpath}=    Set Variable    xpath://div[@id='prompt-dlg-content' and normalize-space(.)='${extender_name}']
    Wait Until Element Is Visible    ${picker_item_xpath}    timeout=10s
    Click Element    ${picker_item_xpath}
    Click Element    ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][ok_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s
    ${extender_xpath}=    Get DDP6 Extender XPath    ${device_xpath}    ${extender_name}
    Wait Until Element Is Visible    xpath:${extender_xpath}    timeout=10s

Get DDP6 Extender XPath
    [Arguments]    ${device_xpath}    ${extender_name}
    ${device_id}=    Get Element Attribute    xpath:${device_xpath}    id
    ${instance_id}=    Evaluate    $device_id.split(':', 1)[0]
    # Extenders folder ids are not unique per device, so scope them under the device row.
    ${folder_xpath}=    Set Variable    (${device_xpath}/ancestor::li[1]//div[@id='Extenders: ${instance_id}'])[1]
    Expand Tree Node By XPath    ${device_xpath}
    Expand Tree Node By XPath    ${folder_xpath}
    RETURN    (${folder_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and @id='${extender_name}'])[1]

Make DDP6 Node Complete
    [Arguments]    ${node_xpath}
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    # Make Complete is disabled when the node has nothing left to complete.
    ${make_complete_disabled}=    Run Keyword And Return Status    Element Should Be Visible
    ...    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]//ancestor::li[contains(@class,'k-disabled')]
    IF    ${make_complete_disabled}
        Log    Make Complete is disabled on ${node_xpath}; nothing to complete.    console=yes
        SeleniumLibrary.Press Keys    ${None}    ESCAPE
    ELSE
        Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    END
    Wait For Kendo Overlay To Clear    6s

Verify DDP6 No Incomplete Markers
    [Arguments]    ${node_xpath}
    Expand Tree Node By XPath    ${node_xpath}
    ${incomplete_xpath}=    Set Variable    ${node_xpath}/ancestor::li[1]//span[contains(@title,'Incomplete')]
    Wait Until Keyword Succeeds    10s    1s    Page Should Not Contain Element    xpath:${incomplete_xpath}
    ...    message=Incomplete indicators remain under the target after Make Complete.

Open DDP6 Signal Context Menu
    [Arguments]    ${symbol_title}    ${signal_side}
    Select Signal On A Logic    ${symbol_title}    ${signal_side}
    Open Context Menu    ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s

Verify DDP6 Watch Cleared
    [Arguments]    ${symbol_title}    ${signal_side}
    ${watch_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][watch_set_signal]
    ...    replacing_value={device_name}    new_value=${symbol_title}
    ${watch_xpath}=    Custom Dynamically Change the XPath    ${watch_xpath}
    ...    replacing_value={signal_side}    new_value=${signal_side}
    Wait Until Keyword Succeeds    10s    1s    Page Should Not Contain Element    xpath:${watch_xpath}
    ...    message=Watch is still set on ${symbol_title} ${signal_side} after Clear Watch on the shared signal.

Copy DDP6 Signals
    [Documentation]    Selects ${count} consecutive signals from ${from_side} (Shift+Down) and copies them.
    [Arguments]    ${symbol_title}    ${from_side}    ${count}=1
    Select Signal On A Logic    ${symbol_title}    ${from_side}
    ${extend_count}=    Evaluate    ${count} - 1
    FOR    ${_}    IN RANGE    ${extend_count}
        SeleniumLibrary.Press Keys    ${None}    SHIFT+DOWN
    END
    Press Copy Shortcut

Paste DDP6 Signals
    [Arguments]    ${symbol_title}    ${to_side}
    Select Signal On A Logic    ${symbol_title}    ${to_side}
    Press Paste Shortcut
    Handle DDP6 Overwrite Prompt

Handle DDP6 Overwrite Prompt
    ${overwrite_shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[overwrite_dialog][confirm_yes]    timeout=3s
    IF    ${overwrite_shown}
        Click Element    ${CCIDE_Locators}[overwrite_dialog][confirm_yes]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[overwrite_dialog][confirm_yes]    timeout=10s
    END

Verify DDP6 Signals Equal
    [Arguments]    ${symbol_title}    ${expected_side}    ${actual_side}
    ${expected}=    Get Signal Text    ${symbol_title}    ${expected_side}
    ${actual}=    Get Signal Text    ${symbol_title}    ${actual_side}
    Should Not Be Empty    ${expected}    msg=${symbol_title} ${expected_side} is empty, nothing to compare.
    Should Be Equal As Strings    ${actual}    ${expected}
    ...    msg=${symbol_title} ${actual_side} ('${actual}') does not match ${expected_side} ('${expected}').

Drag DDP6 Selected Signals
    [Documentation]    Selects ${count} signals from ${from_side} and drags the selection onto ${to_side}.
    [Arguments]    ${symbol_title}    ${from_side}    ${count}    ${to_side}
    Select Signal On A Logic    ${symbol_title}    ${from_side}
    ${extend_count}=    Evaluate    ${count} - 1
    FOR    ${_}    IN RANGE    ${extend_count}
        SeleniumLibrary.Press Keys    ${None}    SHIFT+DOWN
    END
    # Signal pins need real DragEvents (dragndrop_signal.js, as in CONSIM-4852); the tree-item dragndrop.js does nothing here.
    ${source_pin}=    Get DDP6 Signal Drag Handle    ${symbol_title}    ${from_side}
    ${target_pin}=    Get DDP6 Signal Drag Handle    ${symbol_title}    ${to_side}
    ${drag_script}=    Get File    ${EXECDIR}/Resources/Utils/dragndrop_signal.js
    Execute Javascript    ${drag_script}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${source_pin}    ${target_pin}
    Handle DDP6 Overwrite Prompt
    Wait For Kendo Overlay To Clear    6s

Get DDP6 Signal Drag Handle
    [Documentation]    Returns a raw XPath (no 'xpath:' prefix) to the visible signal's text span, or the pin itself.
    [Arguments]    ${symbol_title}    ${signal_side}
    ${pin}=    Dynamic XPath Change for Signals    ${symbol_title}    ${signal_side}
    ${pin}    ${found}=    Get First Visible Match    ${pin}
    Should Be True    ${found}    msg=No visible ${signal_side} pin on ${symbol_title}.
    ${span_count}=    Get Element Count    xpath:${pin}//span
    IF    ${span_count} > 0    RETURN    (${pin}//span)[1]
    RETURN    ${pin}

Delete DDP6 Signal Globally
    [Arguments]    ${symbol_title}    ${signal_side}
    ${signal_before}=    Get Signal Text    ${symbol_title}    ${signal_side}
    Should Not Be Empty    ${signal_before}    msg=${symbol_title} ${signal_side} has no signal to delete globally.
    Open DDP6 Signal Context Menu    ${symbol_title}    ${signal_side}
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_globally]    timeout=10s
    Click Element    ${CCIDE_Locators}[signals][right_click][delete_signal_globally]
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]    timeout=10s
    Click Element    ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    Wait For Kendo Overlay To Clear    6s
    ${signal_after}=    Get Signal Text    ${symbol_title}    ${signal_side}
    Should Not Be Equal As Strings    ${signal_after}    ${signal_before}
    ...    msg=Delete Signal Globally did not remove '${signal_before}' from ${symbol_title} ${signal_side}.
    

    
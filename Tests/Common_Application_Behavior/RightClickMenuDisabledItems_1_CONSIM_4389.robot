*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot



*** Variables ***
@{disabled_fields} =                                                                         ${CCIDE_Locators}[solution_explorer][right_click][export_project]
#...                                                                                          ${CCIDE_Locators}[solution_explorer][right_click][save_as]

@{hw_disabled_fields} =                                                                      ${CCIDE_Locators}[solution_explorer][hardware][right_click][copy]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][edit_commnent_disabled]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][delete]

@{slot_disabled_fields} =                                                                    ${CCIDE_Locators}[solution_explorer][hardware][right_click][copy]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][right_click][delete]
           

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4389
${PROJECT_NAME}                                                                              CONSIM_4389

*** Keywords ***
Verify Search And Replace Dialog
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][search_and_replace]
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][title]    timeout=5s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][cancel]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[search_and_replace][cancel] 


** Test Cases ***
Right Click Menu Disable Items Part1
    [Tags]                                                                                   regression    common_application_behavior    vm1    run3    tag2


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create SIMPL Project in Construct with CP4.
    #Step 2 - Set Default layout in current simpl program.
    
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    
    #Step 3 - Check right-click menu for Solution.
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    
    #Step 4 - Check enabled items are working
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]        timeout=10s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][title]        timeout=10s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][close_dialog]
    Sleep                                                                                    2s
    
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]        timeout=10s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][build][build_link]
    Sleep                                                                                    2s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][build][cancel_build_disable]
    IF                                                                                       ${status}==False
        Click Element                                                                        xpath:${CCIDE_Locators}[menu][build][cancel_build]
    END
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]        timeout=10s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][build][build_link]
    Sleep                                                                                    2s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][build][cancel_build_disable]
    IF                                                                                       ${status}==False
        Click Element                                                                        xpath:${CCIDE_Locators}[menu][build][cancel_build]
    END
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]        timeout=10s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]
    
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]        timeout=10s
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][show_on_disk]        timeout=10s
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    
    #Step 5 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][right_click][export_project]        timeout=10s
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][right_click][save_as_enabled]        timeout=10s
    Sleep                                                                                    2s
    
    FOR                                                                                      ${field}        IN        @{disabled_fields}
        ${status}=                                                                            Run Keyword And Return Status
        ...                                                                                   Click Element        ${field}
        IF                                                                                    ${status}==False
            Log                                                                               Menu Item is Disabled
        ELSE
            Log                                                                               Menu Item is Clickable    
        END    
    END
        
    #Step 6 - Check right-click menu for Hardware.
    ${hardware_xpath}                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    
    Open Context Menu for xpath                                                              ${hardware_xpath}
    
    #Step 7 - Check enabled items are working.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][search_and_replace]        timeout=10s
    Sleep                                                                                    2s
    Verify Search And Replace Dialog
    Sleep                                                                                    2s
    Open Context Menu for xpath                                                              ${hardware_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_folder]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]        timeout=10s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    #Step 8 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${hardware_xpath}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][copy]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][edit_commnent_disabled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete]        timeout=10s
    Sleep                                                                                    2s
    
    FOR                                                                                      ${field}        IN        @{hw_disabled_fields}
        IF    $field == $CCIDE_Locators['solution_explorer']['hardware']['right_click']['paste']
            Blocked Paste Should Not Add Tree Descendants                                    ${hardware_xpath}    Hardware
            ${status}=                                                                       Set Variable    ${False}
        ELSE
            ${status}=                                                                       Run Keyword And Return Status    Click Element    ${field}
        END
        IF                                                                                    ${status}==False
            Log                                                                               Menu Item is Disabled
        ELSE
            Log                                                                               Menu Item is Clickable    
        END    
    END
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        
    #Step 9 - Check right-click menu for Ethernet empty slot.
    ${HW_togg_xpath}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${HW_togg_xpath}                                                                                                           
    IF                                                                                       ${status}==True
        Double Click Element                                                                 ${hardware_xpath}
    END

    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    
    #Step 10 - Check enabled items are working.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_device_extender]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][edit_commnent]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][search_and_replace]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_device]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]        timeout=10s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 11 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete]        timeout=10s
    
    FOR                                                                                      ${field}        IN        @{slot_disabled_fields}
        IF    $field == $CCIDE_Locators['solution_explorer']['hardware']['right_click']['paste']
            Blocked Paste Should Not Add Tree Descendants                                    ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]    Ethernet Slot-02
            ${status}=                                                                       Set Variable    ${False}
        ELSE
            ${status}=                                                                       Run Keyword And Return Status    Click Element    ${field}
        END
        IF                                                                                    ${status}==False
            Log                                                                               Menu Item is Disabled
        ELSE
            Log                                                                               Menu Item is Clickable    
        END    
    END
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 12 - Check right-click menu for Cresnet empty slot.
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
    
    #Step 13 - Check enabled items are working.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_device_extender]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][edit_commnent]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][search_and_replace]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_device]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]        timeout=10s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 14 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][copy]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete]        timeout=10s
    
    FOR                                                                                      ${field}        IN        @{slot_disabled_fields}
        IF    $field == $CCIDE_Locators['solution_explorer']['hardware']['right_click']['paste']
            Blocked Paste Should Not Add Tree Descendants                                    ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]    Cresnet Slot-01
            ${status}=                                                                       Set Variable    ${False}
        ELSE
            ${status}=                                                                       Run Keyword And Return Status    Click Element    ${field}
        END
        IF                                                                                    ${status}==False
            Log                                                                               Menu Item is Disabled
        ELSE
            Log                                                                               Menu Item is Clickable    
        END    
    END
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 15 - Add Device TSW-1070, from Devices using double click.
    Add Device                                                                               TSW-1070        1

    #Step 16 - Check right-click menu for Device TSW-1070 in solution.
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Open Context Menu for xpath                                                              ${device_name_xpath}
    
    #Step 17 - Check enabled items are working.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_device_extender]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][edit_commnent]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][search_and_replace]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail_enabled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_device]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]        timeout=10s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 18 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${device_name_xpath}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete]        timeout=10s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 19 - Add logic interlock, from programming - logic using double click.
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    Open Logic View
    Add Module or Logic				                                                         Interlock
    Verify Module or Logic				                                                     Interlock
   
    #Add Logic using Double Click                                                             text=Interlock        name=Interlock
    
    #Step 20 - Check right-click menu for Programming.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Interlock
    
    Open Context Menu for xpath                                                              ${logic_name_xpath}
    
    #Step 21 - Check enabled items are working.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][edit_commnent]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][search_and_replace]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail_enabled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_symbol]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete_enbled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]        timeout=10s
    
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    #Step 22 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${logic_name_xpath}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    #Check EULA File Exists in the system
    Check EULA File Exists

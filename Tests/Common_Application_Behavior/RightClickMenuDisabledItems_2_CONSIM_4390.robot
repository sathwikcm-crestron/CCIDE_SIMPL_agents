*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot



*** Variables ***
@{MODULE_NAMES}                                                                              Animator v1.1 (cm)


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4390
${PROJECT_NAME}                                                                              CONSIM_4390


** Test Cases ***
Right Click Menu Disable Items Part2
    [Tags]                                                                                   regression    common_application_behavior    vm1    run2    tag3


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create SIMPL Project in Construct with CP4.

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add module Animator v1.1 (cm), from programming - modules using double click.
    Add Modules                                                                              @{MODULE_NAMES}
    
    #Step 3 - Check right-click menu for module Animator v1.1 in solution.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${MODULE_NAMES}[0]
    
    Open Context Menu for xpath                                                              ${logic_name_xpath}
    
    #Step 4 - Check enabled items are working.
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
    
    #Step 5 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${logic_name_xpath}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    Blocked Paste Should Not Add Tree Descendants                                            ${logic_name_xpath}    Animator
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 6 - Check right-click menu for module Animator v1.1 in folder.
    ${folder_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=S-2 : New

    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    2s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    2s
    SeleniumLibrary.Press Keys                                                               ${None}   ALT+s    ENTER
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}   ENTER
    Sleep                                                                                    1s
    Click Element                                                                            ${folder_xpath}
    Sleep                                                                                    2s
    Add Modules on Target                                                                    @{MODULE_NAMES}            target_xpath=${folder_xpath}
    Open Context Menu for xpath                                                              ${logic_name_xpath}
    Sleep                                                                                    2s
    
    #Step 7 - Check enabled items are working.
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
    
    #Step 8 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${logic_name_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    Blocked Paste Should Not Add Tree Descendants                                            ${logic_name_xpath}    nested Animator
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        
    #Step 9 - Add logic Toggle using shortcut key in folder.
    Open Logic View
    Add Module or Logic				                                                         Toggle
    Verify Module or Logic				                                                     Toggle

    #Add Logic using Double Click                                                             text=Toggle        name=Toggle
    
    #Step 10 - Check right-click menu for logic toggle in solution.
    ${toggle_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Toggle

    Open Context Menu for xpath                                                              ${toggle_xpath}
    
    #Step 11 - Check enabled items are working.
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
    
    #Step 12 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${toggle_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    Blocked Paste Should Not Add Tree Descendants                                            ${toggle_xpath}    Toggle
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 13 - Set Default layout in current simpl program.
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                                      timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                    5s
    
    #Step 14 - Add Empty folder, by using shortcut key Alt +S.
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    3s
    SeleniumLibrary.Press Keys                                                               ${None}   ALT+s    ENTER
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}   ENTER
    Sleep                                                                                    1s
    
    #Step 15 - Check right-click menu for Empty folder in solution.
    ${folder_xpath_1}                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=S-4 : New Subsystem

    Open Context Menu for xpath                                                              ${folder_xpath_1}
    
    #Step 16 - Check enabled items are working.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][edit_commnent]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][search_and_replace]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_folder]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]        timeout=10s
    
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 17 - Check disabled items are not working.
    Open Context Menu for xpath                                                              ${folder_xpath_1}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
    Blocked Paste Should Not Add Tree Descendants                                            ${folder_xpath_1}    empty folder
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail]        timeout=10s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete]        timeout=10s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 18 - Add nesting till 5 levels of folder using shortcut key Alt +s.
    #Step 19 - Check right-click menu for Empty folder at all 5 levels.
    #Step 20 - Check enabled items are working.
    #Step 21 - Check disabled items are not working.
    ${level}                                                                                 Convert To Integer        5
    Log                                                                                      ${level}
    ${Base}                                                                                  Set Variable        S-4.1
    ${newval}                                                                                Set Variable        ${Base}

    FOR                                                                                      ${i}      IN RANGE    1    ${level}
        SeleniumLibrary.Press Keys                                                           ${None}        ALT+s        ENTER
        Sleep                                                                                0.2s
        SeleniumLibrary.Press Keys                                                           ${None}   ENTER
        Sleep                                                                                1s
        ${nested_folder_xpath}=                                                              Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${newval} : New Subsystem
        Wait Until Element Is Visible                                                        ${nested_folder_xpath}    timeout=3s
        Sleep                                                                                1s
        #Click Element                                                                        xpath://div[(@id='${newval} : New Subsystem')]
        Open Context Menu                                                                    ${nested_folder_xpath}
        Sleep                                                                                2s

        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][edit_commnent]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][programming][search_and_replace]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_folder]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]        timeout=10s
        Blocked Paste Should Not Add Tree Descendants                                        ${nested_folder_xpath}    ${newval} : New Subsystem
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][show_detail]        timeout=10s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][make_complete]        timeout=10s
    
        Click Element                                                                        xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
        ${newval}                                                                            Set Variable        ${newval}.1
    END
    Sleep                                                                                    2s
    
    
    #Check EULA File Exists in the system
    Check EULA File Exists

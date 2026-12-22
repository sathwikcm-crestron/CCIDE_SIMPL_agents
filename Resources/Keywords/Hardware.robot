*** Settings ***
Resource                                                                                      Resources/Keywords/CompilationLogic.robot

*** Keywords ***

Verify Duplicate Device Programming Availability
    [Arguments]    ${device_xpath}    ${available}
    Open Context Menu for xpath    ${device_xpath}
    IF    ${available}
        Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]    timeout=10s
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming_disabled]    timeout=5s
    ELSE
        Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming_disabled]    timeout=10s
        Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]    timeout=5s
    END
    SeleniumLibrary.Press Keys    ${None}    ESCAPE

Open Duplicate Device Programming For Target
    [Arguments]    ${target_device_xpath}
    Click Element    ${target_device_xpath}
    Sleep    1s
    Open Context Menu for xpath    ${target_device_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]
    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][title]    timeout=10s
    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_yes_button]    timeout=10s
    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_no_button]    timeout=10s

Decline Duplicate Device Programming
    [Arguments]    ${target_device_xpath}
    Open Duplicate Device Programming For Target    ${target_device_xpath}
    Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_no_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][title]    timeout=10s

Confirm Duplicate Device Programming
    [Arguments]    ${target_device_xpath}
    Open Duplicate Device Programming For Target    ${target_device_xpath}
    Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_yes_button]
    ${removal_dialog_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][removal_list]    timeout=5s
    IF    ${removal_dialog_visible}
        ${removal_child_count}=    Get Element Count    ${CCIDE_Locators}[device_duplicate_programming_dialog][removal_list]//li
        Should Be True    ${removal_child_count} > 0    Device removal dialog must list the children to remove.
        Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][removal_continue_button]    timeout=5s
        Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][removal_continue_button]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][removal_list]    timeout=10s
    END

Confirm Duplicate Device Programming With Exact Names
    [Arguments]    ${target_device_xpath}
    Confirm Duplicate Device Programming    ${target_device_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]    timeout=10s
    Verify Duplicate Device Programming Naming Controls
    Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s

Verify Duplicate Device Programming Naming Controls
    Verify Duplicate Device Programming Naming Option
    ...    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]
    ...    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_textbox]
    Verify Duplicate Device Programming Naming Option
    ...    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_suffix_checkbox]
    ...    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_suffix_textbox]
    Verify Duplicate Device Programming Naming Option
    ...    ${CCIDE_Locators}[device_duplicate_programming_dialog][replace_signal_name_checkbox]
    ...    ${CCIDE_Locators}[device_duplicate_programming_dialog][replace_signal_name_textbox]
    ...    ${CCIDE_Locators}[device_duplicate_programming_dialog][with_signal_name_textbox]

Verify Duplicate Device Programming Naming Option
    [Arguments]    ${checkbox}    ${textbox}    ${second_textbox}=${EMPTY}
    Wait Until Element Is Visible    ${checkbox}    timeout=5s
    Checkbox Should Not Be Selected    ${checkbox}
    Element Should Be Disabled    ${textbox}
    IF    $second_textbox != ''
        Element Should Be Disabled    ${second_textbox}
    END
    Click Element    ${checkbox}
    Wait Until Element Is Enabled    ${textbox}    timeout=5s
    IF    $second_textbox != ''
        Wait Until Element Is Enabled    ${second_textbox}    timeout=5s
    END
    Unselect Checkbox    ${checkbox}
    Wait Until Keyword Succeeds    5x    200ms    Element Should Be Disabled    ${textbox}
    IF    $second_textbox != ''
        Wait Until Keyword Succeeds    5x    200ms    Element Should Be Disabled    ${second_textbox}
    END

Verify the ATC AudioNet Transport Control
    [Arguments]                                                                               ${parent_control}       ${child_control}        
    ...                                                                                       ${node}        ${index}    ${second_child_control}=${None}    
    ${ipid03_centrack_xpath}=                                                                 Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][tree_node_by_id]
    ...                                                                                       replacing_value={node_id}
    ...                                                                                       new_value=${parent_control}
    Expand Tree Node By XPath                                                                 ${ipid03_centrack_xpath}

    ${slot01_under_ipid03_xpath}=                                                             Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_parent]
    ...                                                                                       replacing_value={parent_id}
    ...                                                                                       new_value=${parent_control}
    
    ${slot01_under_ipid03_xpath}=                                                             Custom Dynamically Change the XPath
    ...                                                                                       ${slot01_under_ipid03_xpath}
    ...                                                                                       replacing_value={child_text}
    ...                                                                                       new_value=${child_control}
    
    ${slot01_under_ipid03_xpath}=                                                             Custom Dynamically Change the XPath
    ...                                                                                       ${slot01_under_ipid03_xpath}
    ...                                                                                       replacing_value={index}
    ...                                                                                       new_value=${index}
    Expand Tree Node By XPath                                                                 ${slot01_under_ipid03_xpath}

    ${atc_control_node_xpath}=                                                                Set Variable
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_parent]
    ${atc_control_node_xpath}=                                                                Custom Dynamically Change the XPath
    ...                                                                                       ${atc_control_node_xpath}
    ...                                                                                       replacing_value={parent_id}
    ...                                                                                       new_value=${parent_control}
    ${atc_control_node_xpath}=                                                                Custom Dynamically Change the XPath
    ...                                                                                       ${atc_control_node_xpath}
    ...                                                                                       replacing_value={child_text}
    ...                                                                                       new_value=${child_control}
    ${atc_control_node_xpath}=                                                                Custom Dynamically Change the XPath
    ...                                                                                       ${atc_control_node_xpath}
    ...                                                                                       replacing_value={index}
    ...                                                                                       new_value=${index}
    Wait Until Element Is Visible                                                             xpath:${atc_control_node_xpath}    timeout=10s

    Expand Tree Node By XPath                                                                 ${atc_control_node_xpath}

    IF    '${second_child_control}' != 'None'
        ${second_child_xpath}=                                                                Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_parent]
        ...                                                                                   replacing_value={parent_id}
        ...                                                                                   new_value=${parent_control}
        ${second_child_xpath}=                                                                Custom Dynamically Change the XPath
        ...                                                                                   ${second_child_xpath}
        ...                                                                                   replacing_value={child_text}
        ...                                                                                   new_value=${second_child_control}
        ${second_child_xpath}=                                                                Custom Dynamically Change the XPath
        ...                                                                                   ${second_child_xpath}
        ...                                                                                   replacing_value={index}
        ...                                                                                   new_value=${index}
        Wait Until Element Is Visible                                                         xpath:${second_child_xpath}    timeout=10s
        Expand Tree Node By XPath                                                             ${second_child_xpath}
    END

    ${transport_controls_xpath}=                                                              Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][tree_node_by_id]
    ...                                                                                       replacing_value={node_id}
    ...                                                                                       new_value=${node}
    Wait Until Element Is Visible                                                             xpath:${transport_controls_xpath}    timeout=10s
    Click Element                                                                             xpath:${transport_controls_xpath}
    
    Program Signal Names For Symbol                                                           ATC-AUDIONET Transport Controls

Verify Add Device
    [Arguments]                                                                              ${device_name}    ${verify_device_xpath}        ${device_index}=1
    ${device_xpath}=                                                                         Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=${device_name}
    Wait Until Element Is Visible                                                            ${device_xpath}    timeout=10s

    Open Context Menu                                                                        ${device_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]

    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s

    ${add_device_dialog}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][device_item_index]
    ...                                                                                      replacing_value={index}
    ...                                                                                      new_value=${device_index}
    Wait Until Element Is Visible                                                            ${add_device_dialog}    timeout=10s
    Double Click Element                                                                     ${add_device_dialog}

    Wait Until Element Is Visible                                                           ${verify_device_xpath}    timeout=15s
    
Hardware Context Menu Add Device Validation
    [Arguments]                                                                              ${control_system}        ${device_name}
    Toggle Hardware Expand                                                                   control_system=${control_system}
    ${hardware_row_legacy}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${control_system}
    Wait Until Element Is Visible                                                            ${hardware_row_legacy}    timeout=10s
    Open Context Menu                                                                        ${hardware_row_legacy}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]

    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s

    ${bacnet_dialog_item}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][device_ites]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${device_name}
    Wait Until Element Is Visible                                                            ${bacnet_dialog_item}    timeout=10s
    Double Click Element                                                                     ${bacnet_dialog_item}

    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][bacnet_1.0_device_slot]    timeout=15s
    
    ${extender_count}=                                                                       Open Extender Picker For Tree Node
    ...                                                                                      node_xpath=${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                      expected_title=Ethernet Devices
    Should Be True                                                                           ${extender_count}>0
    Select Extender From Picker By Index                                                     index=1
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][ok_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s
    Verify Extenders Visible Under Device Slot                                               ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]

    Toggle Hardware Expand                                                                   control_system=${control_system}
    ${hardware_row_legacy}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${control_system}
    Wait Until Element Is Visible                                                            ${hardware_row_legacy}    timeout=10s
    Open Context Menu                                                                        ${hardware_row_legacy}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][title]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][search_input]    timeout=10s
    Clear Element Text                                                                       ${CCIDE_Locators}[search_and_replace][search_input]
    Sleep                                                                                    1s
    Input Text                                                                               ${CCIDE_Locators}[search_and_replace][search_input]    text=ORIGINAL_VALUE
    ${replaced_value}=                                                                       Catenate    SEPARATOR=    ORIGINAL_VALUE    _HW_SR
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][replace_input]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[search_and_replace][replace_input]
    Clear Element Text                                                                       ${CCIDE_Locators}[search_and_replace][replace_input]
    Sleep                                                                                    1s
    Input Text                                                                               ${CCIDE_Locators}[search_and_replace][replace_input]    text=${replaced_value}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][ok]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[search_and_replace][ok]
    
    ${xpanel_xpath}=                                                                         Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=XPanel
    
    Scroll Project Explorer Container
    Scroll Element Into View                                                                 ${xpanel_xpath}
    Wait Until Element Is Visible                                                            ${xpanel_xpath}    timeout=10s
    Click Element                                                                            ${xpanel_xpath}
    Sleep                                                                                    1s
    Open Context Menu                                                                        ${xpanel_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]        timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    1s
    Verify Device Logic Module Is Open using Context Menu                                    XPanel        XPanel

    ${xpanel_i1l1_xpath}=                                                                    Dynamic XPath Change for Signals
    ...                                                                                      device_logic_module_name=XPanel
    ...                                                                                      signal_side=I1L1       
    
    Wait Until Element Is Visible                                                            ${xpanel_i1l1_xpath}    timeout=10s
    ${xpanel_i1l1_replaced_value}=                                                           SeleniumLibrary.Get Text    xpath:${xpanel_i1l1_xpath}
    ${xpanel_i1l1_replaced_value}=                                                           Strip String    ${xpanel_i1l1_replaced_value}
    Should Be Equal As Strings                                                               ${xpanel_i1l1_replaced_value}    ${replaced_value}

    Wait Until Element Is Visible                                                            ${hardware_row_legacy}    timeout=10s
    Open Context Menu                                                                        ${hardware_row_legacy}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]   timeout=10s

    Wait Until Element Is Visible                                                            ${hardware_row_legacy}    timeout=10s
    Open Context Menu                                                                        ${hardware_row_legacy}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]   timeout=10s

    Wait Until Element Is Visible                                                            ${hardware_row_legacy}    timeout=10s
    Open Context Menu                                                                        ${hardware_row_legacy}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    
    ${sym_incomplete}                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_incomplete]
    ...                                                                                      replacing_value={logic_name}
    ...                                                                                      new_value=Hardware

    Wait Until Element Is Not Visible                                                        ${sym_incomplete}        timeout=10s
    Wait Until Element Is Visible                                                            ${hardware_row_legacy}    timeout=10s
    Open Context Menu                                                                        ${hardware_row_legacy}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][number_of_watchisset_signals]    timeout=10s

    Wait Until Element Is Visible                                                            ${hardware_row_legacy}    timeout=10s
    Open Context Menu                                                                        ${hardware_row_legacy}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[signals][number_of_watchisset_signals]    timeout=10s
    Close Device Logic Module
    
    ${subsystem_count_before}=                                                               Get Element Count    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Scroll Project Explorer Container
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]
    Sleep                                                                                    1s
    SeleniumLibrary.Press Keys                                                               ${None}        ENTER
    Sleep                                                                                    1s
    ${subsystem_count_after}=                                                                Get Element Count    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    #Should Be True                                                                           ${subsystem_count_after}>${subsystem_count_before}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]    timeout=10s
    Sleep                                                                                    500ms

    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][title]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][search_input]    timeout=10s
    Clear Element Text                                                                       ${CCIDE_Locators}[search_and_replace][search_input]
    Sleep                                                                                    1s
    Input Text                                                                               ${CCIDE_Locators}[search_and_replace][search_input]    text=NEW_VALUE
    ${replace_value}=                                                                        Catenate    SEPARATOR=    NEW_VALUE    _HW_SR
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][replace_input]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[search_and_replace][replace_input]
    Clear Element Text                                                                       ${CCIDE_Locators}[search_and_replace][replace_input]
    Sleep                                                                                    1s
    Input Text                                                                               ${CCIDE_Locators}[search_and_replace][replace_input]    text=${replace_value}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[search_and_replace][ok]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[search_and_replace][ok]
    
    ${interlock_logic_xpath}=                                                                Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=Interlock
    Wait Until Element Is Visible                                                            ${interlock_logic_xpath}    timeout=10s

    Scroll Project Explorer Container
    Wait Until Element Is Visible                                                            ${interlock_logic_xpath}    timeout=10s
    Click Element                                                                            ${interlock_logic_xpath}
    Open Context Menu                                                                        ${interlock_logic_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    1s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Verify Device Logic Module Is Open using Context Menu                                    Interlock        Interlock
    Verify Device Logic Module Is Open using Double Click                                    Interlock        Interlock
    
    ${interlock_i1l3_xpath}=                                                                 Dynamic XPath Change for Signals
    ...                                                                                      device_logic_module_name=Interlock
    ...                                                                                      signal_side=I1L3       

    Sleep                                                                                    1s
    Wait Until Keyword Succeeds                                                              20s    1s    Verify Signal Text After Rerender
    ...                                                                                      signal_xpath=${interlock_i1l3_xpath}
    ...                                                                                      expected_text=${replace_value}
    Close Device Logic Module

Verify Signal Text After Rerender
    [Arguments]                                                                              ${signal_xpath}    ${expected_text}
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}    timeout=3s
    ${signal_value}=                                                                          SeleniumLibrary.Get Text    xpath:${signal_xpath}
    ${signal_value}=                                                                          Strip String    ${signal_value}
    Should Be Equal As Strings                                                               ${signal_value}    ${expected_text}

Verify Comment Out On Programming Tree
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]   timeout=10s

    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]   timeout=10s


Verify Comment Out On Programming Tree Using Keyboard Shortcut
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    ALT+F1
    ELSE
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    ALT+F1
    END
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]   timeout=10s

    # toggle back off using the same shortcut
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    ALT+F1
    ELSE
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    ALT+F1
    END
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]   timeout=10s


Verify Set Watch On All Signals On Programming Tree
    [Arguments]                                                                              ${control_to_check}
    
    ${logic_xpath}=                                                                          Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=${control_to_check}
    Wait Until Element Is Visible                                                            ${logic_xpath}    timeout=10s

    Scroll Project Explorer Container
    Wait Until Element Is Visible                                                            ${logic_xpath}    timeout=10s
    Click Element                                                                            ${logic_xpath}
    Open Context Menu                                                                        ${logic_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    1s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    1s
    
    Verify Device Logic Module Is Open using Context Menu                                    logic=${control_to_check}        title=${control_to_check}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][number_of_watchisset_signals]    timeout=10s
    
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[signals][number_of_watchisset_signals]    timeout=10s
    Close Device Logic Module
    
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    500ms
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                    500ms


Verify Imported Device Property Fields
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][general_property]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][general_prop][name]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][general_prop][comment]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment]    timeout=10s


Verify Imported Program Header Fields
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][program_header]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][program_header_prop][programmer]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][program_header_prop][dealer]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][program_header_prop][program_id_tag]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][program_header_prop][commnet]    timeout=10s


Verify Imported Serial Property Fields
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][connection_prop][baud_rate]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][connection_prop][data_bits]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][connection_prop][stop_bits]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][connection_prop][parity]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][connection_prop][pacing]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][connection_prop][hwhandsshaking]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][connection_prop][swhandsshaking]    timeout=10s


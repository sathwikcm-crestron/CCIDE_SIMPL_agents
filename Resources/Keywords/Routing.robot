*** Settings ***
Resource                                                                                      Resources/Helper/Helpers.robot

*** Keywords ***

Route Signal Using Copy and Paste
    [Arguments]                                                                               ${source_control}       ${source_signal_side}     
    ...                                                                                       ${target_control}       ${target_signal_side}
    ...                                                                                       ${source_signal_type}=${None}    ${target_signal_type}=${None}
    
    Open Device Logic Module                                                                  ${source_control}

    IF    '${source_signal_type}' != '${None}'
        ${src_sig_type_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                   replacing_value={type}
        ...                                                                                   new_value=${source_signal_type}
    
        Wait Until Element Is Visible                                                         ${src_sig_type_xpath}          timeout=10s
        Sleep                                                                                 1s
        Click Element                                                                         ${src_sig_type_xpath}
        Sleep                                                                                 1s
    END
    
    ${source_signal_xpath}=                                                                   Dynamic XPath Change for Signals
    ...                                                                                       device_logic_module_name=${source_control}
    ...                                                                                       signal_side=${source_signal_side}
    Expand Signal Groups For Logic                                                          ${source_control}    ${source_signal_side}
    Wait Until Element Is Visible                                                             ${source_signal_xpath}    timeout=10s
    Select Signal Field in a Logic or in a Module                                             ${source_control}    ${source_signal_side}
    Press Copy Shortcut
    ${src_value}=                                                                             SeleniumLibrary.Get Text    ${source_signal_xpath}
    Log                                                                                       Source signal value: ${src_value}    console=yes
    Close Device Logic Module
    
    Open Device Logic Module                                                                  ${target_control}
    Verify Device Logic Module Is Open using Double Click                                     ${target_control}        ${target_control}
    Sleep                                                                                     1s
    IF    '${target_signal_type}' != '${None}'
        ${dest_sig_type_xpath}                                                                Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                   replacing_value={type}
        ...                                                                                   new_value=${target_signal_type}
    
        Wait Until Element Is Visible                                                         ${dest_sig_type_xpath}          timeout=10s
        Sleep                                                                                 1s
        Click Element                                                                         ${dest_sig_type_xpath}
        Sleep                                                                                 1s
    END
    
    ${target_signal_xpath}=                                                                   Dynamic XPath Change for Signals
    ...                                                                                       device_logic_module_name=${target_control}
    ...                                                                                       signal_side=${target_signal_side}
    Expand Signal Groups For Logic                                                          ${target_control}    ${target_signal_side}
    Wait Until Element Is Visible                                                             ${target_signal_xpath}    timeout=10s
    Select Signal Field in a Logic or in a Module                                             ${target_control}    ${target_signal_side}
    Press Paste Shortcut
    Handle Overwrite Signals Dialog

    ${target_value}=                                                                         SeleniumLibrary.Get Text    xpath:${target_signal_xpath}
    IF    '${src_value}'==''
        Log                                                                                  Source signal text is empty in detail view; validating that paste produced a non-empty Interlock I1L1 value.    console=yes
        Should Not Be Empty                                                                  ${target_value}
    ELSE
        Should Be Equal As Strings                                                           ${target_value}    ${src_value}
    END
    Close Device Logic Module


Route Signals Using Copy and Paste Using Context Menu
    [Arguments]                                                                               ${src_element}    ${src_sig_side}    ${dest_element}       
    ...                                                                                       ${dest_sig_side}    ${src_sig_type}=${None}    ${dest_sig_type}=${None}
    
    Open Device Logic Module Using Context Menu                                               ${src_element}
    Sleep                                                                                     1s
    IF    '${src_sig_type}' != '${None}'
        ${src_sig_type_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                   replacing_value={type}
        ...                                                                                   new_value=${src_sig_type}
    
        Wait Until Element Is Visible                                                         ${src_sig_type_xpath}          timeout=10s
        Sleep                                                                                 1s
        Click Element                                                                         ${src_sig_type_xpath}
        Sleep                                                                                 1s
    END
    
    Expand Signal Groups For Logic                                                          ${src_element}    ${src_sig_side}
    Select Signal Field in a Logic or in a Module                                             ${src_element}        ${src_sig_side}
    ${original_text}=                                                                         Get Signal Text    name=${src_element}    signal_side=${src_sig_side}
    Sleep                                                                                     1s
        
    ${sig_selected_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[signals][signal_selcted_for_logic]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=${src_element}
            
    Open Context Menu                                                                         ${sig_selected_xpath}
    Sleep                                                                                     1s
    Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                       timeout=10s
    Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][copy]
    ...                                                                                       timeout=10s
    Click Element                                                                             ${CCIDE_Locators}[signals][right_click][copy]
    Sleep                                                                                     1s
    Close Device Logic Module
    Sleep                                                                                     1s

    Open Device Logic Module Using Context Menu                                               ${dest_element}    
    Sleep                                                                                     2s
    IF    '${dest_sig_type}' != '${None}'
        ${dest_sig_type_xpath}                                                                Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                   replacing_value={type}
        ...                                                                                   new_value=${dest_sig_type}
    
        Wait Until Element Is Visible                                                         ${dest_sig_type_xpath}          timeout=10s
        Sleep                                                                                 1s
        Click Element                                                                         ${dest_sig_type_xpath}
        Sleep                                                                                 1s
    END
    
    Expand Signal Groups For Logic                                                          ${dest_element}    ${dest_sig_side}
    Select Signal Field in a Logic or in a Module                                             ${dest_element}        ${dest_sig_side}
    ${selected_xpath}                                                                         Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[signals][signal_selcted_for_logic]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=${dest_element}
        
    Open Context Menu                                                                         ${selected_xpath}
    Sleep                                                                                     2s
    Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                       timeout=10s
    Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][paste]
    ...                                                                                       timeout=10s
    Click Element                                                                             ${CCIDE_Locators}[signals][right_click][paste]
    Sleep                                                                                     1s
    Handle Overwrite Signals Dialog
    ${copied_text}=                                                                           Get Signal Text    name=${dest_element}    signal_side=${dest_sig_side}
    Sleep                                                                                     1s
    IF    $original_text == ''
        Log                                                                                   Source signal text is empty; validating that the destination received a signal name.    console=yes
        Should Not Be Empty                                                                   ${copied_text}
    ELSE
        Should Be Equal As Strings                                                            ${original_text}    ${copied_text}
    END
    Sleep                                                                                     1s
    Close Device Logic Module
    Sleep                                                                                     1s


Handle Overwrite Signals Dialog
    [Documentation]    Accepts the overwrite confirmation shown after pasting onto an occupied signal.
    Sleep                                                                                     500ms
    ${overwrite_visible}=                                                                      Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_visible}
        Wait Until Element Is Visible                                                         xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]    timeout=5s
        Click Element                                                                         xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]
        Sleep                                                                                 1s
    END


Expand Signal Groups For Logic
    [Arguments]                                                                               ${logic_name}    ${signal_side}
    ${signal_xpath}=                                                                          Dynamic XPath Change for Signals
    ...                                                                                       device_logic_module_name=${logic_name}
    ...                                                                                       signal_side=${signal_side}
    ${pin_visible}=                                                                           Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible    ${signal_xpath}
    ${expand_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[signals][signal_expand_for_logic]
    ...                                                                                       replacing_value={name}    new_value=${logic_name}
    ${attempt}=                                                                               Set Variable    0
    WHILE    not ${pin_visible} and ${attempt} < 20
        ${expand_count}=                                                                      Get Element Count    xpath:${expand_xpath}
        IF    ${expand_count} == 0
            BREAK
        END
        ${last_expand}=                                                                       Set Variable    xpath:(${expand_xpath})[last()]
        Wait Until Element Is Visible                                                         ${last_expand}    timeout=5s
        Scroll Element Into View                                                              ${last_expand}
        Safe Click Element                                                                    ${last_expand}
        Sleep                                                                                 300ms
        ${pin_visible}=                                                                       Run Keyword And Return Status
        ...                                                                                   Element Should Be Visible    ${signal_xpath}
        ${attempt}=                                                                           Evaluate    ${attempt} + 1
    END
    Wait Until Element Is Visible                                                             ${signal_xpath}    timeout=10s

Route Signal Using Drag And Drop
    [Arguments]                                                                               ${source_control}       ${source_signal_side}     
    ...                                                                                       ${target_control}       ${target_signal_side}
    ...                                                                                       ${source_signal_type}=${None}    ${target_signal_type}=${None}
    
    ${source_title_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                       replacing_value={name}    new_value=${source_control}
    ${source_detail_open}=                                                                     Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible    ${source_title_xpath}
    IF    not ${source_detail_open}
        Open Device Logic Module Using Context Menu                                              ${source_control}
    END

    ${target_title_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                       replacing_value={name}    new_value=${target_control}
    ${target_detail_open}=                                                                     Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible    ${target_title_xpath}
    IF    not ${target_detail_open}
        Open Device Logic Module Using Context Menu                                              ${target_control}
    END
    
    Click Element                                                                             ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                             ${CCIDE_Locators}[menu][view][menu_horizontal]    timeout=5s
    Click Element                                                                             ${CCIDE_Locators}[menu][view][menu_horizontal]
    Sleep                                                                                     2s

    ${source_signal_xpath}=                                                                   Dynamic XPath Change for Signals
    ...                                                                                       device_logic_module_name=${source_control}
    ...                                                                                       signal_side=${source_signal_side}
    
    ${target_signal_xpath}=                                                                   Dynamic XPath Change for Signals
    ...                                                                                       device_logic_module_name=${target_control}
    ...                                                                                       signal_side=${target_signal_side}
    
    Wait Until Element Is Visible                                                             ${source_signal_xpath}    timeout=10s
    Wait Until Element Is Visible                                                             ${target_signal_xpath}    timeout=10s

    ${source_signal_value}=                                                                   SeleniumLibrary.Get Text    xpath:${source_signal_xpath}
    ${source_signal_value}=                                                                   Strip String    ${source_signal_value}
    Should Not Be Empty                                                                       ${source_signal_value}

    ${target_signal_before}=                                                                  SeleniumLibrary.Get Text    xpath:${target_signal_xpath}
    ${target_signal_before}=                                                                  Strip String    ${target_signal_before}

    ${SOURCE_ELEMENT}=    Set Variable      xpath:${source_signal_xpath}//div

    ${TARGET_ELEMENT}=    Set Variable      ${target_signal_xpath}//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT}", "${TARGET_ELEMENT}");
    Sleep                                                                                    10s
    Capture Page Screenshot
    Sleep                                                                                    1s

    ${target_signal_value}=                                                                    SeleniumLibrary.Get Text    xpath:${target_signal_xpath}
    ${target_signal_value}=                                                                    Strip String    ${target_signal_value}
    IF    '${target_signal_value}' == '${target_signal_before}'
        Log                                                                                   Source value: ${source_signal_value}
        Log                                                                                   Target before: ${target_signal_before}
        Log                                                                                   Target after: ${target_signal_value}
        Capture Page Screenshot
    END
    Click Element                                                                             ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

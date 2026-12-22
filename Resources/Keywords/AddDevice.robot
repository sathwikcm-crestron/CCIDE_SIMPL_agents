*** Settings ***
Library                                                                                                       SeleniumLibrary
Resource                                                                                                      Resources/Helper/Helpers.robot


*** Keywords ***

# GENERIC — can be moved to Helpers.robot after approval
Add Device To Slot Via Double Click
    [Documentation]                                                                                           Expands the Hardware tree (if collapsed), double-clicks the given slot locator to open
    ...                                                                                                       the Add Device dialog, types the device prefix via real key presses to highlight the
    ...                                                                                                       matching row, arrow-downs to exact match if needed, then confirms with Enter.
    [Arguments]                                                                                               ${slot_locator}    ${device_name}
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
    END
    Wait Until Element Is Visible                                                                             xpath:${slot_locator}    timeout=10s
    Double Click Element                                                                                      xpath:${slot_locator}
    ${is_dialog_open}=                                                                                        Run Keyword And Return Status
    ...                                                                                                       Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=5s
    IF    not ${is_dialog_open}
        Log                                                                                                   Add Device dialog did not open on double-click; retrying via right-click context menu.    WARN
        Open Context Menu for xpath                                                                           ${slot_locator}
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    END
    ${first_item}=                                                                                            Set Variable    (//div[@id='prompt-dlg-content'])[1]
    Wait Until Element Is Visible                                                                             xpath:${first_item}    timeout=10s
    Click Element                                                                                             xpath:${first_item}
    Sleep                                                                                                     0.3s
    ${prefix}=                                                                                                Evaluate    '${device_name}'.split(' ')[0]
    @{chars}=                                                                                                 Evaluate    list('${prefix}')
    FOR    ${char}    IN    @{chars}
        SeleniumLibrary.Press Keys                                                                            ${None}    ${char}
    END
    Sleep                                                                                                     0.5s
    ${selected_text}=                                                                                         Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
    IF    '${selected_text}' != '${device_name}'
        FOR    ${i}    IN RANGE    50
            SeleniumLibrary.Press Keys                                                                        ${None}    ARROW_DOWN
            Sleep                                                                                             0.1s
            ${selected_text}=                                                                                 Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
            IF    '${selected_text}' == '${device_name}'
                BREAK
            END
        END
    END
    SeleniumLibrary.Press Keys                                                                                ${None}    RETURN
    Wait Until Element Is Not Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    Wait For Kendo Overlay To Clear                                                                           6s
    ${device_node_xpath}=                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${device_name}
    ${is_device_present}=                                                                                     Run Keyword And Return Status
    ...                                                                                                       Wait Until Element Is Visible    xpath:${device_node_xpath}    timeout=4s
    IF    not ${is_device_present}
        ${is_hw_collapsed}=                                                                                   Run Keyword And Return Status
        ...                                                                                                   Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        IF    ${is_hw_collapsed}
            Click Element                                                                                     xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
            Wait Until Element Is Visible                                                                     xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
        END
        ${slot_toggle}=                                                                                       Set Variable
        ...                                                                                                   ${slot_locator}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
        ${is_slot_toggle}=                                                                                    Run Keyword And Return Status
        ...                                                                                                   Element Should Be Visible    xpath:${slot_toggle}
        IF    ${is_slot_toggle}
            Click Element                                                                                     xpath:${slot_toggle}
            Sleep                                                                                             1s
        END
        Wait Until Element Is Visible                                                                         xpath:${device_node_xpath}    timeout=15s
    END


# GENERIC — can be moved to Helpers.robot after approval
Add Device To Slot Via Right Click
    [Documentation]                                                                                           Right-clicks the given slot locator, selects 'Add Device' from the context menu,
    ...                                                                                                       types the device prefix via real key presses to highlight the matching row,
    ...                                                                                                       arrow-downs to exact match if needed, then confirms with OK.
    [Arguments]                                                                                               ${slot_locator}    ${device_name}
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
    END
    Open Context Menu for xpath                                                                               ${slot_locator}
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    ${first_item}=                                                                                            Set Variable    (//div[@id='prompt-dlg-content'])[1]
    Wait Until Element Is Visible                                                                             xpath:${first_item}    timeout=10s
    Click Element                                                                                             xpath:${first_item}
    Sleep                                                                                                     0.3s
    ${prefix}=                                                                                                Evaluate    '${device_name}'.split(' ')[0]
    @{chars}=                                                                                                 Evaluate    list('${prefix}')
    FOR    ${char}    IN    @{chars}
        SeleniumLibrary.Press Keys                                                                            ${None}    ${char}
    END
    Sleep                                                                                                     0.5s
    ${selected_text}=                                                                                         Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
    IF    '${selected_text}' != '${device_name}'
        FOR    ${i}    IN RANGE    50
            SeleniumLibrary.Press Keys                                                                        ${None}    ARROW_DOWN
            Sleep                                                                                             0.1s
            ${selected_text}=                                                                                 Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
            IF    '${selected_text}' == '${device_name}'
                BREAK
            END
        END
    END
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][ok_button]
    Wait Until Element Is Not Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    Wait For Kendo Overlay To Clear                                                                           6s
    ${device_node_xpath}=                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${device_name}
    ${is_device_present}=                                                                                     Run Keyword And Return Status
    ...                                                                                                       Wait Until Element Is Visible    xpath:${device_node_xpath}    timeout=4s
    IF    not ${is_device_present}
        ${is_hw_collapsed}=                                                                                   Run Keyword And Return Status
        ...                                                                                                   Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        IF    ${is_hw_collapsed}
            Click Element                                                                                     xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
            Wait Until Element Is Visible                                                                     xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
        END
        ${slot_toggle}=                                                                                       Set Variable
        ...                                                                                                   ${slot_locator}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
        ${is_slot_toggle}=                                                                                    Run Keyword And Return Status
        ...                                                                                                   Element Should Be Visible    xpath:${slot_toggle}
        IF    ${is_slot_toggle}
            Click Element                                                                                     xpath:${slot_toggle}
            Sleep                                                                                             1s
        END
        Wait Until Element Is Visible                                                                         xpath:${device_node_xpath}    timeout=15s
    END


# Variant that skips tree verification — for COM port devices whose tree node ID differs from dialog name
Add Device To Slot Via Right Click No Verify
    [Documentation]                                                                                           Same as Add Device To Slot Via Right Click but skips tree node verification.
    ...                                                                                                       Use when the device tree node ID does not match the dialog specname.
    [Arguments]                                                                                               ${slot_locator}    ${device_name}
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
    END
    Wait Until Element Is Visible                                                                             xpath:${slot_locator}    timeout=10s
    ${el}=                                                                                                    Get WebElement    xpath:${slot_locator}
    Execute Javascript                                                                                        arguments[0].scrollIntoView({block:'center'});    ARGUMENTS    ${el}
    Sleep                                                                                                     0.3s
    Open Context Menu for xpath                                                                               ${slot_locator}
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    ${first_item}=                                                                                            Set Variable    (//div[@id='prompt-dlg-content'])[1]
    Wait Until Element Is Visible                                                                             xpath:${first_item}    timeout=10s
    Click Element                                                                                             xpath:${first_item}
    Sleep                                                                                                     0.3s
    ${prefix}=                                                                                                Evaluate    '${device_name}'.split(' ')[0]
    @{chars}=                                                                                                 Evaluate    list('${prefix}')
    FOR    ${char}    IN    @{chars}
        SeleniumLibrary.Press Keys                                                                            ${None}    ${char}
    END
    Sleep                                                                                                     0.5s
    ${selected_text}=                                                                                         Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
    IF    '${selected_text}' != '${device_name}'
        FOR    ${i}    IN RANGE    50
            SeleniumLibrary.Press Keys                                                                        ${None}    ARROW_DOWN
            Sleep                                                                                             0.1s
            ${selected_text}=                                                                                 Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
            IF    '${selected_text}' == '${device_name}'
                BREAK
            END
        END
    END
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][ok_button]
    Wait Until Element Is Not Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    Wait For Kendo Overlay To Clear                                                                           6s


# GENERIC — can be moved to Helpers.robot after approval
Delete Devices From Hardware Tree Via Context Menu
    [Documentation]                                                                                           Deletes each device in the given list from the hardware tree using right-click context menu.
    [Arguments]                                                                                               @{device_names}
    FOR    ${device_name}    IN    @{device_names}
        ${device_xpath}=                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                   replacing_value={name}
        ...                                                                                                   new_value=${device_name}
        Wait Until Element Is Visible                                                                         xpath:${device_xpath}    timeout=10s
        Execute Javascript                                                                                    var el=document.querySelector('div[id*="${device_name}"]'); if(el) el.scrollIntoView({block:'center'});
        Sleep                                                                                                 0.3s
        Open Context Menu for xpath                                                                           ${device_xpath}
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]    timeout=10s
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]
        Confirm Any Delete Dialog
    END


# GENERIC — can be moved to Helpers.robot after approval
Delete Devices From Hardware Tree Via Keyboard
    [Documentation]                                                                                           Deletes each device in the given list from the hardware tree using the keyboard DELETE key.
    [Arguments]                                                                                               @{device_names}
    FOR    ${device_name}    IN    @{device_names}
        ${device_xpath}=                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                   replacing_value={name}
        ...                                                                                                   new_value=${device_name}
        Wait Until Element Is Visible                                                                         xpath:${device_xpath}    timeout=10s
        Execute Javascript                                                                                    var el=document.querySelector('div[id*="${device_name}"]'); if(el) el.scrollIntoView({block:'center'});
        Wait Until Element Is Visible                                                                         xpath:${device_xpath}
        Click Element                                                                                         xpath:${device_xpath}
        SeleniumLibrary.Press Keys                                                                            xpath:${device_xpath}        DELETE
        Confirm Any Delete Dialog
    END


# GENERIC — can be moved to Helpers.robot after approval
Verify Add Device Dialog Shows Same Device List Via Both Methods
    [Documentation]                                                                                           Opens the Add Device dialog on the given slot via right-click, checks that each device
    ...                                                                                                       in the expected list is present by specname, cancels, then repeats via double-click
    ...                                                                                                       and verifies the same devices are still present. Confirms both entry points show
    ...                                                                                                       the same filtered list.
    [Arguments]                                                                                               ${slot_locator}    @{expected_specnames}
    # --- Open via right-click ---
    Open Context Menu for xpath                                                                               ${slot_locator}
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    FOR    ${specname}    IN    @{expected_specnames}
        Page Should Contain Element                                                                           xpath://div[@id='prompt-dlg-content' and @specname='${specname}']
    END
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][cancel_button]
    Wait Until Element Is Not Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    Sleep                                                                                                     1s
    # --- Open via double-click ---
    Wait Until Element Is Visible                                                                             xpath:${slot_locator}    timeout=10s
    Double Click Element                                                                                      xpath:${slot_locator}
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    FOR    ${specname}    IN    @{expected_specnames}
        Page Should Contain Element                                                                           xpath://div[@id='prompt-dlg-content' and @specname='${specname}']
    END
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][cancel_button]
    Wait Until Element Is Not Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s


Verify Add Device Dialog Is Filtered By Slot Type
    [Documentation]                                                                                           Opens the Add Device dialog for the given slot via right-click and verifies that
    ...                                                                                                       a device known to belong to this slot type IS present, and a device known NOT to
    ...                                                                                                       belong IS absent. Confirms the dialog filters by slot type.
    [Arguments]                                                                                               ${slot_locator}    ${device_that_should_be_present}    ${device_that_should_be_absent}
    Wait Until Element Is Visible                                                                             xpath:${slot_locator}    timeout=10s
    Execute Javascript                                                                                        var el=document.evaluate("${slot_locator}", document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue; if(el) el.scrollIntoView({block:'center'});
    Sleep                                                                                                     0.5s
    Click Element                                                                                             xpath:${slot_locator}
    Open Context Menu                                                                                         locator=xpath:${slot_locator}
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    Page Should Contain Element                                                                               xpath://div[@id='prompt-dlg-content' and @specname='${device_that_should_be_present}']
    Page Should Not Contain Element                                                                           xpath://div[@id='prompt-dlg-content' and @specname='${device_that_should_be_absent}']
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][cancel_button]
    Wait Until Element Is Not Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s


# GENERIC — can be moved to Helpers.robot after approval
Change Device IPID
    [Documentation]                                                                                           Clicks the device in the hardware tree to load its properties, changes the IP ID
    ...                                                                                                       dropdown to the given value, and verifies the tree node updates to reflect the new ID.
    [Arguments]                                                                                               ${device_name}    ${new_ipid}
    ${device_xpath}=                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${device_name}
    Wait Until Element Is Visible                                                                             xpath:${device_xpath}    timeout=10s
    Execute Javascript                                                                                        var el=document.querySelector('div[id*="${device_name}"]'); if(el) el.scrollIntoView({block:'center'});
    Click Element                                                                                             xpath:${device_xpath}
    Sleep                                                                                                     1s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][device_ip_id]    timeout=10s
    Select From List By Label                                                                                 id=connectionAddressId    ${new_ipid}
    Sleep                                                                                                     1s
    # Verify tree node now shows the new IP ID
    ${new_node_xpath}=                                                                                        Set Variable    //div[contains(@id,'IP-ID-${new_ipid}') and contains(@id,'${device_name}')]
    Wait Until Element Is Visible                                                                             xpath:${new_node_xpath}    timeout=10s


Verify LPZ File Generated
    [Documentation]                                                                                           Verifies the .lpz file was generated by checking the build console output contains
    ...                                                                                                       the project name followed by .lpz — the same way all existing compile tests verify it.
    [Arguments]                                                                                               ${project_name}
    Check Console Output Finished                                                                             ${project_name}


Generate Signal Names For Devices
    [Documentation]                                                                                           Clicks each device and generates signal names.
    ...                                                                                                       Windows: CTRL+SHIFT+H. Mac: tries COMMAND+SHIFT+H first,
    ...                                                                                                       falls back to COMMAND+SHIFT+B if signals were not generated.
    [Arguments]                                                                                               @{device_names}
    ${os_name}=                                                                                               Get Operating System Name
    FOR    ${device_name}    IN    @{device_names}
        ${device_xpath}=                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                   replacing_value={name}
        ...                                                                                                   new_value=${device_name}
        Wait Until Element Is Visible                                                                         xpath:${device_xpath}    timeout=10s
        Execute Javascript                                                                                    var el=document.querySelector('div[id*="${device_name}"]'); if(el) el.scrollIntoView({block:'center'});
        Sleep                                                                                                 0.5s
        Click Element                                                                                         xpath:${device_xpath}
        Sleep                                                                                                 0.5s
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                        ${None}        COMMAND+SHIFT+B
        ELSE
            SeleniumLibrary.Press Keys                                                                        xpath:${device_xpath}        CTRL+SHIFT+H
        END
    END


Copy Input Signals And Paste To Device Output
    [Documentation]                                                                                           Opens ${source_device} detail view, selects ${num_signals} input signals starting
    ...                                                                                                       from I1L1 using Shift+Down, copies them, then opens ${dest_device} detail view,
    ...                                                                                                       selects O1L1, and pastes. Used to route signals so colour turns black from red.
    [Arguments]                                                                                               ${source_device}    ${dest_device}    ${num_signals}=5
    # --- Open source device and select input signals ---
    ${source_xpath}=                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${source_device}
    Wait Until Element Is Visible                                                                             xpath:${source_xpath}    timeout=10s
    Execute Javascript                                                                                        var el=document.querySelector('div[id*="${source_device}"]'); if(el) el.scrollIntoView({block:'center'});
    Double Click Element                                                                                      xpath:${source_xpath}
    Select Signal On A Logic                                                                                  ${source_device}    I1L1
    # Extend selection to active focused element — ${None} ensures SHIFT+DOWN reaches the grid cell
    ${extend_count}=                                                                                          Evaluate    ${num_signals} - 1
    FOR    ${i}    IN RANGE    ${extend_count}
        SeleniumLibrary.Press Keys                                                                            ${None}        SHIFT+DOWN
    END
    # Copy selected signals via context menu
    Open Context Menu                                                                                         ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][copy]    timeout=10s
    Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][copy]
    Click Element                                                                                             dom:${CCIDE_ShadowRoot}[close]
    # --- Open destination device and paste onto O1L1 ---
    ${dest_xpath}=                                                                                            Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${dest_device}
    Wait Until Element Is Visible                                                                             xpath:${dest_xpath}    timeout=10s
    Execute Javascript                                                                                        var el=document.querySelector('div[id*="${dest_device}"]'); if(el) el.scrollIntoView({block:'center'});
    Double Click Element                                                                                      xpath:${dest_xpath}
    Select Signal On A Logic                                                                                  ${dest_device}    O1L1
    Open Context Menu                                                                                         ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][paste]    timeout=10s
    Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][paste]
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[overwrite_dialog][confirm_yes]    timeout=10s
    Click Element                                                                                             ${CCIDE_Locators}[overwrite_dialog][confirm_yes]
    Click Element                                                                                             dom:${CCIDE_ShadowRoot}[close]


# Copies digital input signals from COM device (starting at I1L2, skipping serial I1L1) to TSW output
Copy COM Input Signals To Device Output
    [Documentation]                                                                                           Opens ${source_device} detail view, selects ${num_signals} digital input signals
    ...                                                                                                       (skipping serial at I1L1), copies them, then opens ${dest_device} detail view,
    ...                                                                                                       selects O1L1, and pastes. Uses aria-label to find COM device detail views.
    [Arguments]                                                                                               ${source_device}    ${dest_device}    ${num_signals}=4
    # Open source COM device detail view
    ${source_xpath}=                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${source_device}
    Wait Until Element Is Visible                                                                             xpath:${source_xpath}    timeout=10s
    Execute Javascript                                                                                        var el=document.querySelector('div[id*="${source_device}"]'); if(el) el.scrollIntoView({block:'center'});
    Double Click Element                                                                                      xpath:${source_xpath}
    Sleep                                                                                                     2s
    # Click the second input signal (first digital) — skip I1L1 serial, click on I1L1 then press DOWN
    ${first_signal}=                                                                                          Set Variable    //div[contains(@aria-label,'${source_device}')]//div[contains(@id,'I1L1')]
    Wait Until Element Is Visible                                                                             xpath:${first_signal}    timeout=10s
    Click Element                                                                                             xpath:${first_signal}
    SeleniumLibrary.Press Keys                                                                                ${None}    DOWN
    Sleep                                                                                                     0.3s
    # Extend selection for remaining digital signals
    ${extend_count}=                                                                                          Evaluate    ${num_signals} - 1
    FOR    ${i}    IN RANGE    ${extend_count}
        SeleniumLibrary.Press Keys                                                                            ${None}        SHIFT+DOWN
    END
    # Copy via context menu
    Open Context Menu                                                                                         ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][copy]    timeout=10s
    Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][copy]
    Click Element                                                                                             dom:${CCIDE_ShadowRoot}[close]
    # Open dest device and paste onto O1L1
    ${dest_xpath}=                                                                                            Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${dest_device}
    Wait Until Element Is Visible                                                                             xpath:${dest_xpath}    timeout=10s
    Execute Javascript                                                                                        var el=document.querySelector('div[id*="${dest_device}"]'); if(el) el.scrollIntoView({block:'center'});
    Double Click Element                                                                                      xpath:${dest_xpath}
    Select Signal On A Logic                                                                                  ${dest_device}    O1L1
    Open Context Menu                                                                                         ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][paste]    timeout=10s
    Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][paste]
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[overwrite_dialog][confirm_yes]    timeout=10s
    Click Element                                                                                             ${CCIDE_Locators}[overwrite_dialog][confirm_yes]
    Click Element                                                                                             dom:${CCIDE_ShadowRoot}[close]


# GENERIC — can be moved to Helpers.robot after approval
Expand Slot3 COM Ports If Collapsed
    [Documentation]                                                                                           Expands Slot-03: COM Ports tree node if it is currently collapsed.
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][slot3_com_port_toggle_right]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][slot3_com_port_toggle_right]
        Sleep                                                                                                 1s
    END


# Generates signal names and makes complete for each COM port device
Generate Signals And Complete COM Port Devices
    [Documentation]                                                                                           Opens the detail view of each given device, generates signal names
    ...                                                                                                       (CTRL+SHIFT+H), then makes complete (CTRL+I).
    [Arguments]                                                                                               @{device_ids}
    ${os_name}=                                                                                               Get Operating System Name
    FOR    ${device_id}    IN    @{device_ids}
        ${device_xpath}=                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                   replacing_value={name}
        ...                                                                                                   new_value=${device_id}
        Wait Until Element Is Visible                                                                         xpath:${device_xpath}    timeout=10s
        ${el}=                                                                                                Get WebElement    xpath:${device_xpath}
        Execute Javascript                                                                                    arguments[0].scrollIntoView({block:'center'});    ARGUMENTS    ${el}
        Double Click Element                                                                                  xpath:${device_xpath}
        Sleep                                                                                                 2s
        # Generate signal names
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                        ${None}    COMMAND+SHIFT+B
        ELSE
            SeleniumLibrary.Press Keys                                                                        xpath:${device_xpath}    CTRL+SHIFT+H
        END
        Sleep                                                                                                 1s
        # Make complete
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                        ${None}    COMMAND+i
        ELSE
            SeleniumLibrary.Press Keys                                                                        xpath:${device_xpath}    CTRL+i
        END
        Sleep                                                                                                 1s
        # Close the detail view to avoid focus issues
        Click Element                                                                                         dom:${CCIDE_ShadowRoot}[close]
        Sleep                                                                                                 0.5s
    END


# GENERIC — can be moved to Helpers.robot after approval
Add Device To Empty COM Port Via Double Click
    [Documentation]                                                                                           Clicks on Slot-03: COM Ports, presses Down arrow ${down_count} times to navigate
    ...                                                                                                       to the target empty port, then double-clicks it to open Add Device dialog,
    ...                                                                                                       selects the device, and confirms.
    [Arguments]                                                                                               ${down_count}    ${device_name}
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
    END
    Expand Slot3 COM Ports If Collapsed
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][slot3_com_port_devices]    timeout=10s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][slot3_com_port_devices]
    FOR    ${i}    IN RANGE    ${down_count}
        SeleniumLibrary.Press Keys                                                                            ${None}    ARROW_DOWN
    END
    Sleep                                                                                                     0.3s
    # Double-click the focused node via keyboard Enter Enter (simulates double-click activation)
    SeleniumLibrary.Press Keys                                                                                ${None}    ENTER
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    ${first_item}=                                                                                            Set Variable    (//div[@id='prompt-dlg-content'])[1]
    Wait Until Element Is Visible                                                                             xpath:${first_item}    timeout=10s
    Click Element                                                                                             xpath:${first_item}
    Sleep                                                                                                     0.3s
    ${prefix}=                                                                                                Evaluate    '${device_name}'.split(' ')[0]
    @{chars}=                                                                                                 Evaluate    list('${prefix}')
    FOR    ${char}    IN    @{chars}
        SeleniumLibrary.Press Keys                                                                            ${None}    ${char}
    END
    Sleep                                                                                                     0.5s
    ${selected_text}=                                                                                         Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
    IF    '${selected_text}' != '${device_name}'
        FOR    ${i}    IN RANGE    50
            SeleniumLibrary.Press Keys                                                                        ${None}    ARROW_DOWN
            Sleep                                                                                             0.1s
            ${selected_text}=                                                                                 Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
            IF    '${selected_text}' == '${device_name}'
                BREAK
            END
        END
    END
    SeleniumLibrary.Press Keys                                                                                ${None}    RETURN
    Wait Until Element Is Not Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    Wait For Kendo Overlay To Clear                                                                           6s


# GENERIC — can be moved to Helpers.robot after approval
Verify Add Device Is Disabled In Context Menu
    [Documentation]                                                                                           Right-clicks the given locator, verifies the 'Add Device' option is disabled
    ...                                                                                                       in the context menu, then closes the menu.
    [Arguments]                                                                                               ${slot_locator}
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
    END
    Wait Until Element Is Visible                                                                             xpath:${slot_locator}    timeout=10s
    Open Context Menu                                                                                         xpath:${slot_locator}
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice_disabled]    timeout=10s
    SeleniumLibrary.Press Keys                                                                                ${None}    ESCAPE


# GENERIC — can be moved to Helpers.robot after approval
Verify Add Device Rejected No Available Addresses
    [Documentation]                                                                                           Opens Add Device dialog via right-click on the given slot, selects the specified
    ...                                                                                                       device, clicks OK, and verifies a toast notification about no available addresses
    ...                                                                                                       appears. Used when all ports in the slot are already occupied.
    [Arguments]                                                                                               ${slot_locator}    ${device_name}
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
    END
    Wait Until Element Is Visible                                                                             xpath:${slot_locator}    timeout=10s
    Open Context Menu                                                                                         xpath:${slot_locator}
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    ${first_item}=                                                                                            Set Variable    (//div[@id='prompt-dlg-content'])[1]
    Wait Until Element Is Visible                                                                             xpath:${first_item}    timeout=10s
    Click Element                                                                                             xpath:${first_item}
    Sleep                                                                                                     0.3s
    ${prefix}=                                                                                                Evaluate    '${device_name}'.split(' ')[0]
    @{chars}=                                                                                                 Evaluate    list('${prefix}')
    FOR    ${char}    IN    @{chars}
        SeleniumLibrary.Press Keys                                                                            ${None}    ${char}
    END
    Sleep                                                                                                     0.5s
    ${selected_text}=                                                                                         Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
    IF    '${selected_text}' != '${device_name}'
        FOR    ${i}    IN RANGE    50
            SeleniumLibrary.Press Keys                                                                        ${None}    ARROW_DOWN
            Sleep                                                                                             0.1s
            ${selected_text}=                                                                                 Execute Javascript    return ((document.querySelector('.spec-container-selected')||{}).textContent||'').trim();
            IF    '${selected_text}' == '${device_name}'
                BREAK
            END
        END
    END
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][ok_button]
    # Verify toast notification about no available addresses
    ${toast_xpath}=                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[signals][notification]
    ...                                                                                                       replacing_value={type}
    ...                                                                                                       new_value=no available addresses
    Wait Until Element Is Visible                                                                             xpath:${toast_xpath}    timeout=10s
    # Dismiss toast
    ${has_cancel}=                                                                                            Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    ${CCIDE_Locators}[signals][cancel_popup]
    IF    ${has_cancel}
        Click Element                                                                                         ${CCIDE_Locators}[signals][cancel_popup]
    END
    # Close dialog if still open
    ${dialog_open}=                                                                                           Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]
    IF    ${dialog_open}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][cancel_button]
        Wait Until Element Is Not Visible                                                                     xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    END
    Wait For Kendo Overlay To Clear                                                                           6s


# GENERIC — can be moved to Helpers.robot after approval
Verify Add Device Is Enabled In Context Menu
    [Documentation]                                                                                           Right-clicks the given slot locator, verifies the 'Add Device' option is present
    ...                                                                                                       and NOT disabled in the context menu, then closes the menu.
    [Arguments]                                                                                               ${slot_locator}
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
    END
    Wait Until Element Is Visible                                                                             xpath:${slot_locator}    timeout=10s
    Open Context Menu                                                                                         xpath:${slot_locator}
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Element Should Not Be Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice_disabled]
    SeleniumLibrary.Press Keys                                                                                ${None}    ESCAPE


# GENERIC — can be moved to Helpers.robot after approval
Verify Device Not In Add Device Dialog
    [Documentation]                                                                                           Opens the Add Device dialog via right-click on the given slot, verifies the specified
    ...                                                                                                       device is NOT present in the dialog list, then cancels the dialog.
    [Arguments]                                                                                               ${slot_locator}    ${device_name}
    ${is_collapsed}=                                                                                          Run Keyword And Return Status
    ...                                                                                                       Element Should Be Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${is_collapsed}
        Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Wait Until Element Is Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_expanded]    timeout=10s
    END
    Wait Until Element Is Visible                                                                             xpath:${slot_locator}    timeout=10s
    Open Context Menu                                                                                         xpath:${slot_locator}
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    Page Should Not Contain Element                                                                           xpath://div[@id='prompt-dlg-content' and @specname='${device_name}']
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][cancel_button]
    Wait Until Element Is Not Visible                                                                         xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s

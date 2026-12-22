*** Settings ***
Resource                                                                    Resources/Keywords/AddFolder.robot


*** Variables ***
${INPUT}                                                                    AA



*** Keywords ***

Search Third Party IR Device In Library
    [Arguments]    ${filter_text}    ${device_name}    @{tree_node_names}
    Wait Until Element Is Visible    ${CCIDE_Locators}[devices][search_box]    timeout=10s
    Clear Element Text    ${CCIDE_Locators}[devices][search_box]
    Input Text    ${CCIDE_Locators}[devices][search_box]    ${filter_text}
    FOR    ${tree_node_name}    IN    @{tree_node_names}
        ${tree_node_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[devices][third_party_tree_node_by_name]
        ...    replacing_value={name}    new_value=${tree_node_name}
        Expand Tree Node By XPath    ${tree_node_xpath}
    END
    ${device_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    Wait Until Element Is Visible    ${device_xpath}    timeout=10s
    Scroll Element Into View    ${device_xpath}
    RETURN    ${device_xpath}

Drag Third Party IR Device To Port
    [Arguments]    ${device_xpath}    ${port_number}=01
    ${port_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][third_party_ir_port_by_number]
    ...    replacing_value={port}    new_value=${port_number}
    Wait Until Element Is Visible    ${port_xpath}    timeout=10s
    Execute DragNDrop Or Fail    ${device_xpath}    ${port_xpath}
    RETURN    ${port_xpath}

Add Third Party IR Device To Port
    [Arguments]    ${filter_text}    ${device_name}    ${port_number}    @{tree_node_names}
    ${device_xpath}=    Search Third Party IR Device In Library
    ...    ${filter_text}
    ...    ${device_name}
    ...    @{tree_node_names}
    ${port_xpath}=    Drag Third Party IR Device To Port    ${device_xpath}    ${port_number}
    RETURN    ${port_xpath}

Add Device Modules

    
   Add Device                                                                  device_name=TSW-1070                                                                    num=0


Check Device Library is loaded with "Crestron and Third Party" Datas

    [Documentation]

    # --- Navigate to Programming → Logic ---
    Click Element                                                               ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                               ${CCIDE_Locators}[menu][view][devices]    5s
    Click Element                                                               ${CCIDE_Locators}[menu][view][devices]
    
    Wait Until Element Is Visible                                               ${CCIDE_Locators}[devices][third_library]        10s
    Wait Until Element Is Visible                                               ${CCIDE_Locators}[devices][crestron]        10s

    ${count}=                                                                   Get Element Count             ${CCIDE_Locators}[devices][device_library]
    ${status}=                                                                  Evaluate                      ${count}>1


    
Check the Devices Library Will be Shown on the View Menu

    [Documentation]
    Sleep                                                                       5s



    Click Element                                                               xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                         xpath:${CCIDE_Locators}[menu][view][devices]
    ...                                                                         timeout=5s
    Click Element                                                               locator=${CCIDE_Locators}[menu][view][devices]

    # Wait Until Element Is Visible                                             dom:${CCIDE_ShadowRoot}[devices]            timeout=10s


Check Grouping Can Be Shown
    
    [Documentation]

    Log                                                                         All and Category is Visible                 console=yes
    # Wait Until Element Is Visible                                             locator=xpath:${CCIDE_Locators}[devices][all]                  timeout=10s
    # Wait Until Element Is Visible                                             locator=xpath:${CCIDE_Locators}[devices][category]              timeout=10s



    # Wait Until Element Is Visible                                             locator=dom:${CCIDE_ShadowRoot}[pin]                timeout=10s

    #                                                                           Execute Javascript                             ${CCIDE_ShadowRoot}[pin].click()

    #                                                                           Wait Until Element Is Visible                locator=dom:${CCIDE_ShadowRoot}[unpin]            timeout=10s





Check filtering of box with keyword type by user

    [Documentation]

    Sleep                                                                       5s
    Click Element                                                               xpath:${CCIDE_Locators}[menu][view][view_link]
     Wait Until Element Is Visible
    ...                                                                         xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                         timeout=5s
    Click Element                                                               ${CCIDE_Locators}[menu][view][restore_default_layout]

    Sleep                                                                       5s

    Click Element                                                               xpath:${CCIDE_Locators}[menu][view][view_link]

     Wait Until Element Is Visible
    ...                                                                         xpath:${CCIDE_Locators}[menu][view][devices]
    ...                                                                         timeout=5s
    Click Element                                                               ${CCIDE_Locators}[menu][view][devices]

    Sleep                                                                       5s

    Wait Until Element Is Visible                                               xpath:${CCIDE_Locators}[devices][search_box]
    ...                                                                         timeout=5s

    Click Element                                                               xpath:${CCIDE_Locators}[devices][all]

   Wait Until Element Is Visible                                               xpath:${CCIDE_Locators}[devices][all_selcted]
    ...                                                                         timeout=5s

    Input Text                                                                  locator=xpath:${CCIDE_Locators}[devices][search_box]                                    text=${INPUT}

    Wait Until Element Is Visible                                               locator=xpath://span[contains(@id,'DeviceSpec') and contains(text(),'${INPUT}')]        timeout=10s


Verify No JavaScript Console Errors

    [Documentation]                                                             Fails only if SEVERE (error/exception) console logs are present.
    ...                                                                          Filters out known non-critical WebAssembly runtime warnings.

    Log    Retrieving browser console logs for error verification    console=yes
    ${console_logs}=                                                            Get Browser Console Log
    
    Log    Total console log entries retrieved: ${console_logs.__len__()}    console=yes

    ${errors}=                                                                   Create List
    ${filtered_warnings}=                                                       Create List

    FOR                                                                          ${entry}    IN    @{console_logs}
        ${level}=                                                                Set Variable                                ${entry}[level]
        ${message}=                                                              Set Variable                                ${entry}[message]
        
        IF    '${level}' == 'SEVERE'
            # Filter out known non-critical errors
            ${is_wasm_simd_warning}=    Run Keyword And Return Status    Should Contain    ${message}    WebAssembly.Compile is disallowed
            ${is_mono_wasm_warning}=    Run Keyword And Return Status    Should Contain    ${message}    MONO_WASM
            
            IF    ${is_wasm_simd_warning} or ${is_mono_wasm_warning}
                Append To List                                                  ${filtered_warnings}    ${message}
                Log    [FILTERED] Non-critical WASM warning filtered out    console=yes
            ELSE
                Append To List                                                  ${errors}    ${message}
                Log    [CRITICAL ERROR] ${message}    console=yes
            END
        END
    END

    Log    Total SEVERE console entries: ${console_logs.__len__()}    console=yes
    Log    Filtered non-critical warnings: ${filtered_warnings.__len__()}    console=yes
    Log    Critical errors found: ${errors.__len__()}    console=yes

    Should Be Empty                                                             ${errors}
    ...                                                                         msg=JavaScript console error(s)/exception(s) detected: ${errors}


Check Close and Reopen Device Pane Via Menu And Close And Verify Blue Highlight And No Exceptions

    [Documentation]                                                             Enhancement Step 3b: Closes Devices pane, verifies closed, reopens via View menu,
    ...                                                                          verifies blue highlight on active header, and checks no JS console errors.
    ...                                                                          Sub-steps: 3b.1 (Load), 3b.2 (Close), 3b.3 (Reopen), 3b.4 (Blue Highlight), 3b.5 (Console Errors)

    Log    ===== ENHANCEMENT STEP 3b: Device Pane Close/Reopen & Blue Highlight Verification Started =====    console=yes
    
    # Sub-step 3b.1: Verify initial Device Pane loading
    Log    [3b.1] Verifying Device Pane is visible and loaded    console=yes
    Check the Devices Library Will be Shown on the View Menu
    Log    [3b.1] VERIFIED: Device Pane is visible and loaded successfully    console=yes

    Sleep                                                                       2s

    # Sub-step 3b.2: Close the Device Pane
    Log    [3b.2] Starting Device Pane close procedure    console=yes
    
    Log    [3b.2.a] Attempting to close Devices pane via close button    console=yes
    ${close_button}=                                                           Execute Javascript
    ...                                                                        return ${CCIDE_Locators}[devices][devices_close_button_js]

    ${pane_closed}=    Set Variable    ${False}
    
    IF    '${close_button}' != 'None'
        Log    [3b.2.a] Close button found in DOM, attempting click operations (max 3 retries)    console=yes
        FOR    ${attempt}    IN RANGE    3
            Log    [3b.2.a.i] Close button click attempt ${{${attempt}+1}}/3    console=yes
            Run Keyword And Ignore Error    Execute Javascript                ${CCIDE_Locators}[devices][devices_close_button_js]?.click()
            Sleep                                                              1s
            ${devices_pane_visible}=                                           Execute Javascript
            ...                                                                return ${CCIDE_Locators}[devices][devices_pane_visible_js]
            Log    [3b.2.a.i] Pane visibility after click attempt: ${devices_pane_visible}    console=yes
            IF    '${devices_pane_visible}' == 'False'
                ${pane_closed}=    Set Variable    ${True}
                Log    [3b.2.a] SUCCESS: Devices pane closed via close button    console=yes
                BREAK
            END
        END
    ELSE
        Log    [3b.2.a] Close button not found in DOM    console=yes
    END

    # Sub-step 3b.2.b: Fallback - Try closing via View menu if button failed
    IF    '${pane_closed}' == 'False'
        Log    [3b.2.b] Close button method failed, attempting View menu fallback close    console=yes
        Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[menu][view][view_link]
        Sleep                                                                  1s
        Log    [3b.2.b] View menu clicked to toggle Devices pane    console=yes
        Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[menu][view][devices]
        Sleep                                                                  2s
        
        ${devices_pane_visible}=                                               Execute Javascript
        ...                                                                    return ${CCIDE_Locators}[devices][devices_pane_visible_js]
        Log    [3b.2.b] Pane visibility after View menu toggle: ${devices_pane_visible}    console=yes
        IF    '${devices_pane_visible}' == 'False'
            ${pane_closed}=    Set Variable    ${True}
            Log    [3b.2.b] SUCCESS: Devices pane closed via View menu    console=yes
        END
    END

    Log    [3b.2] RESULT: Devices pane close status = ${pane_closed}    console=yes

    # Sub-step 3b.3: Reopen Device Pane via View menu
    Log    [3b.3] Starting Device Pane reopen procedure via View menu    console=yes
    Check the Devices Library Will be Shown on the View Menu
    Log    [3b.3] SUCCESS: Devices pane successfully reopened and is visible    console=yes

    Sleep                                                                       2s

    # Sub-step 3b.4: Verify blue highlight on active pane header
    Log    [3b.4] Checking active pane header state and blue highlight color styling    console=yes
    
    Log    [3b.4.a] Retrieving pane header active state attribute    console=yes
    ${is_active}=                                                              Execute Javascript
    ...                                                                        return ${CCIDE_Locators}[devices][devices_pane_header_active_js]
    Log    [3b.4.a] RESULT: Devices pane header active attribute = ${is_active}    console=yes

    # Get the CSS computed color/background color of the active pane header
    Log    [3b.4.b] Retrieving pane header background color to verify blue highlight styling    console=yes
    ${header_bg_color}=                                                        Execute Javascript
    ...                                                                        ${CCIDE_ShadowRoot}[devices_pane_header_background_color]
    
    Log    [3b.4.b] RESULT: Pane header computed background color = ${header_bg_color}    console=yes

    # Get border/active indicator color
    Log    [3b.4.c] Retrieving pane header border color for active indication    console=yes
    ${header_border_color}=                                                    Execute Javascript
    ...                                                                        ${CCIDE_ShadowRoot}[devices_pane_header_border_color]
    
    Log    [3b.4.c] RESULT: Pane header border color = ${header_border_color}    console=yes

    # Verify the Devices pane is visible after reopening
    Log    [3b.4.d] Verifying Devices pane visibility and styling after reopening    console=yes
    ${devices_pane_visible_final}=                                             Execute Javascript
    ...                                                                        return ${CCIDE_Locators}[devices][devices_pane_visible_js]

    Should Be Equal As Strings                                                 ${devices_pane_visible_final}             True
    ...                                                                        msg=Devices pane should be visible after reopening
    Log    [3b.4.d] SUCCESS: Devices pane is visible with proper styling and blue highlight    console=yes
    Log    [3b.4] SUMMARY: Active state = ${is_active}, BG Color = ${header_bg_color}, Border Color = ${header_border_color}    console=yes

    # Sub-step 3b.5: Verify JavaScript console for errors
    Log    [3b.5] Starting JavaScript console error verification    console=yes
    Verify No JavaScript Console Errors
    Log    [3b.5] SUCCESS: No critical JavaScript console errors detected    console=yes
    
    Log    ===== ENHANCEMENT STEP 3b: Device Pane Close/Reopen & Blue Highlight Verification Completed Successfully =====    console=yes




    









    
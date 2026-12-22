*** Settings ***
Resource                                                                                          Resources/Helper/Helpers.robot
Resource                                                                                          Resources/Keywords/SignalRoutingPane.robot



*** Variables ***

@{LOGICS_LIST}                                                                                    Analog Buffer
...                                                                                               Analog Flip
...                                                                                               AND
...                                                                                               Toggle
...                                                                                               Delay
...                                                                                               When
...                                                                                               Stepper with Progress & Reset

@{MODULE_NAMES}                                                                                   Analog to Digital Pulses (2 digits) v1.1 (cm)
...                                                                                               System Conduit v1.0 (cm)
...                                                                                               MODEM (cm)
...                                                                                               Analog to Serial v1.0 (cm)
...                                                                                               Address Book Manager v1.0.0 (cm)
...                                                                                               Animator v1.1 (cm)            

@{DEVICE_LIST}                                                                                    TSW-1070
...                                                                                               XPanel

@{STEP4_DEVICE_LIST}                                                                              TSW-1070


${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_4854
${PROJECT_NAME}                                                                                   CONSIM_4854
${PROJECT_B_NAME}                                                                                 CONSIM_4854_B
${UI_PROJECT_NAME}                                                                                ui_proj_4854
${UI_PAGE_NAME}                                                                                   page1
${PROJECT_B_SIGNAL}                                                                               PROJ_B_SIGNAL

${SIGNAL_ROUTING_PANE_TITLE}                                                                      xpath:${CCIDE_Locators}[signal_routing][pane_container]
${SIGNAL_ROUTING_TABLE_BODY}                                                                      xpath:${CCIDE_Locators}[signal_routing][grid_table_body]
${SIGNAL_ROUTING_DESTINATION_TABLE_BODY}                                                          xpath:${CCIDE_Locators}[signal_routing][destination_table_body]
${SIGNAL_ROUTING_TABLE_ROWS}                                                                      xpath:${CCIDE_Locators}[signal_routing][grid_rows]
${SIGNAL_ROUTING_TABLE_HEADERS}                                                                   xpath:${CCIDE_Locators}[signal_routing][header_row]//th[@role='columnheader']
${SIGNAL_ROUTING_FIRST_ROW}                                                                       xpath:(${CCIDE_Locators}[signal_routing][grid_rows])[1]
${SIGNAL_ROUTING_SELECTED_ROW}                                                                    xpath:${CCIDE_Locators}[signal_routing][grid_selected_row]
${SIGNAL_ROUTING_CHECKBOXES}                                                                      xpath:${CCIDE_Locators}[signal_routing][track_signal_checkbox] | ${CCIDE_Locators}[signal_routing][always_open_symbol_checkbox] | ${CCIDE_Locators}[signal_routing][do_not_go_to_symbol_checkbox]
${SIGNAL_ROUTING_BUTTONS}                                                                         xpath:${CCIDE_Locators}[signal_routing][goto_button] | ${CCIDE_Locators}[signal_routing][comment_out_button] | ${CCIDE_Locators}[signal_routing][open_all_button]

*** Test Cases ***
Support Signal Routing Pane Part1

    [Tags]                                                                                        regression    panes    vm1    run4    tag1
    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Launch SIMPL Windows and create a new solution with a SIMPL Project, filling in all required project details.

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    #Step 2 - Navigate to the device section. . Click on Slot which has Ethernet Devices. In the device selection dialog under programming, 
    # locate and select TSW-1070.Double-click the selected device to add it to the list of hardware [ add 5 devices minimum]
    Add Devices                                                                                   @{DEVICE_LIST}
    
    #Step 3 - Navigate to Programming, add logic and module'. Double-click the selected logic and module to add it to the list of logics and modules. 
    # Expand the Logic, and double click on added logic and module to open [add minimum 5 of each]. Modules with/without parameters: 
    # Analog to Digital Pulses (2 digits) v1.1, System Conduit v1.0 (cm), MODEM (cm), Analog to Serial v1.0 (cm), Address Book Manager v1.0.0 (cm), 
    # Animator v1.1 (cm). Logics with/without parameters: Analog Buffer, Analog Flip, AND, Toggle, Delay, When, Stepper with Progress and Reset.
    Add Logic using Double Click                                                                  @{LOGICS_LIST}
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #Step 4 - Program all four types of signals i.e. digital, analog, serial and ambiguous signal using Ctrl+Shift+H. Also check that 
    # programming is retained after different actions are performed like opening and closing of symbol, solution..
    Program Signal Names For Symbols                                                              @{STEP4_DEVICE_LIST}
    Click On Save in ToolBar Menu
    Sleep                                                                                         0.2s
    ${detail_status}=                                                                             Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${detail_status}==True
        Close Device Logic Module
    END
    Sleep                                                                                         0.5s

    Verify Signal Names Added In All Tabs For Symbol                                              symbol_name=TSW-1070
    
    Close Solution With Save
    Sleep                                                                                         3s
    Open Solution From MRU    ${SOLUTION_NAME}    
    Sleep                                                                                         5s
    
    ${hardware_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                           replacing_value={control_system-name}
    ...                                                                                           new_value=${CONTROL_SYSTEM}
    
    ${HW_togg_xpath}=                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    ...                                                                                           replacing_value={control_system-name}
    ...                                                                                           new_value=${CONTROL_SYSTEM}
    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${HW_togg_xpath}                                                                                                           
    IF                                                                                            ${status}==True
        Double Click Element                                                                      ${hardware_xpath}
    END
    Sleep                                                                                         1s
        
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_device_togl_right]                                                                                                           
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_device_togl_right]
    END
    Sleep                                                                                         1s
    Verify Signal Names Added In All Tabs For Symbol                                              symbol_name=TSW-1070
        

    ${dev_name_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=TSW-1070

    Wait Until Element Is Visible                                                                 ${dev_name_xpath}    timeout=10s
    Scroll Element Into View                                                                      ${dev_name_xpath}
    Sleep                                                                                         1s
    Double Click Element                                                                          ${dev_name_xpath}
    Sleep                                                                                         1s
    ${din_text1}=                                                                                 Get Signal Text    name=TSW-1070    signal_side=I1L1
    Sleep                                                                                         0.5s                
    ${din_text2}=                                                                                 Get Signal Text    name=TSW-1070    signal_side=I1L2
    Sleep                                                                                         0.5s                
    ${dout_text1}=                                                                                Get Signal Text    name=TSW-1070    signal_side=O1L1
    Sleep                                                                                         0.5s                
    ${dout_text2}=                                                                                Get Signal Text    name=TSW-1070    signal_side=O1L2
    Sleep                                                                                         0.5s                
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][signal_analog_button]  
    ${ain_text1}=                                                                                 Get Signal Text    name=TSW-1070    signal_side=I2L1
    Sleep                                                                                         0.5s                
    ${aout_text1}=                                                                                Get Signal Text    name=TSW-1070    signal_side=O2L1
    Sleep                                                                                         0.5s                
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][signal_serial_button]
    Sleep                                                                                         0.5s
    ${detail_status}=                                                                             Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${detail_status}==True
        Close Device Logic Module
    END
    Sleep                                                                                         0.5s
    
    Route The Signal                                                                              Analog Buffer    I1L1    ${din_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text1}    2
    
    Route The Signal                                                                              Analog Buffer    I1L2    ${ain_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${ain_text1}    2
    
    Route The Signal                                                                              Analog Buffer    O1L1    ${aout_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Source    ${aout_text1}    2
    
    Route The Signal                                                                              Toggle    I1L1    ${din_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text1}    3
    
    Route The Signal                                                                              Toggle    I1L2    ${din_text2}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text2}    2
    
    Route The Signal                                                                              Toggle    O1L1    ${dout_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Source    ${dout_text1}    2
    
    Route The Signal                                                                              Analog Flip    I1L1    ${ain_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${ain_text1}    3
    
    Route The Signal                                                                              Analog Flip    O1L1    ${ain_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Source    ${ain_text1}    1
    
    Route The Signal                                                                              Animator    O1L1    ${ain_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Source    ${ain_text1}    2
    
    Route The Signal                                                                              Animator    I1L1    ${din_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text1}    4
    
    Route The Signal                                                                              Animator    I1L2    ${din_text2}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text2}    3
    
    
    #Step 5 - Open Signal Routing Pane by pressing ''Option 2" key.
    Open Signal Routing Pane With Shortcut
    Validate Signal Routing Pane Is Visible

    #Step 6 - Open Signal Routing Pane by right click and application menu.
    Click Element                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    ${opened_from_menu}=                                                                          Run Keyword And Return Status
    ...                                                                                           Click Element
    ...                                                                                           xpath://a[contains(@id,'Signal Routing') or normalize-space()='Signal Routing']
    IF                                                                                            ${opened_from_menu}==False
        Select Signal On A Logic                                                                  Delay        I1L1
        Open Context Menu                                                                         ${CCIDE_Locators}[signals][signal_selcted]
        ${opened_from_context}=                                                                   Run Keyword And Return Status
        ...                                                                                       Click Element
        ...                                                                                       xpath://*[contains(@id,'Signal Routing') or normalize-space()='Signal Routing']
        Log                                                                                       Opened Signal Routing from context menu: ${opened_from_context}
    END
    Validate Signal Routing Pane Is Visible

    #Step 7 - Validate the name of Routing pane and colums presence.
    Validate Signal Routing Pane Columns

    #Step 8 - Check sorting by column headers and resizing columns; verify scrollbars appear when needed.
    Validate Signal Routing Sort And Scroll

    #Step 9 - Single-click and double-click rows in Signal Routing table.
    # Sorting in Step 8 forces the Kendo virtual-scroll grid to re-render its rows, so the
    # destination grid can briefly show only headers. Close Block Manager (if open) to give
    # the Signal Routing pane full width so the grid has room to render its rows, then nudge
    # it to repaint and retry instead of a single-shot wait.
    Run Keyword And Ignore Error                                                                   Click Element    dom:${CCIDE_ShadowRoot}[close_pane_block_manager]
    Sleep                                                                                         0.5s
    Scroll Signal Routing Destination Grid To Top
    Wait Until Keyword Succeeds                                                                    10s    1s    Element Should Be Visible    (${CCIDE_Locators}[signal_routing][destination_table_row_count])[1]
    Click Element                                                                                 (${CCIDE_Locators}[signal_routing][destination_table_row_count])[1]
    Double Click Element                                                                          (${CCIDE_Locators}[signal_routing][destination_table_row_count])[1]
    # Wait Until Keyword Succeeds                                                                   10s    500ms    Page Should Contain Element    ${SIGNAL_ROUTING_SELECTED_ROW}
    
    #Step 10 - Press 'Option 2'key again when the pane is already open
    Open Signal Routing Pane With Shortcut
    ${pane_count}=                                                                                Get Element Count    ${SIGNAL_ROUTING_PANE_TITLE}
    Should Be True                                                                                ${pane_count}==1

    #Step 11 - Observe the details view of the Signal Routing pane.
    ${detail_status}=                                                                             Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    Log                                                                                           Detail view visible after row interaction: ${detail_status}

    #Step 12 - Select a row in the Signal Routing pane that corresponds to a symbol in the solution.
    ${symbol_row_xpath}=                                                                          Set Variable
    ...                                                                                           xpath:${CCIDE_Locators}[signal_routing][pane_container]//tr[@role='row' and .//td[@data-col-index='2']//span[contains(normalize-space(.),'TSW-1070')]]
    ${symbol_row_found}=                                                                          Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${symbol_row_xpath}
    IF                                                                                            ${symbol_row_found}==True
        Click Element                                                                             ${symbol_row_xpath}
    ELSE
        Click Element                                                                             (${CCIDE_Locators}[signal_routing][destination_table_row_count])[1]
    END
    Wait Until Keyword Succeeds                                                                   10s    500ms    Element Should Be Visible    ${SIGNAL_ROUTING_SELECTED_ROW}
    
    #Step 13 - Click the displayed function (Ã¢â‚¬Å“Comment Out SymbolÃ¢â‚¬Â or Ã¢â‚¬Å“Uncomment Out SymbolÃ¢â‚¬Â).
    ${comment_button_visible}=                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signal_routing][comment_out_button]
    IF                                                                                            ${comment_button_visible}==True
        Click Element                                                                             ${CCIDE_Locators}[signal_routing][comment_out_button]
    END

    #Step 14 - Check the presence of checkboxes.
    ${check_count}=                                                                               Get Element Count    ${SIGNAL_ROUTING_CHECKBOXES}
    Should Be True                                                                                ${check_count}>0

    #Step 15 - Check the presence of buttons.
    ${button_count}=                                                                              Get Element Count    ${SIGNAL_ROUTING_BUTTONS}
    Should Be True                                                                                ${button_count}>0

    #Step 16 - Check for the presence of sections with pane.
    # Selecting a row in Step 12 can force the Kendo grid to re-render, briefly hiding the
    # table body. Nudge the source/destination grids to repaint and retry, same as Step 9.
    # The generic grid_table_body locator matches BOTH the Source and Destination grid
    # tbody elements; Element Should Be Visible only checks the first DOM match, so if the
    # selected symbol has no Source-side signals (empty Source grid), this check can fail
    # even though the Destination grid is visible and populated. Check the Destination grid
    # body specifically, since it is the one guaranteed to have rows in this flow.
    Element Should Be Visible                                                                     ${CCIDE_Locators}[signal_routing][pane_title]
    Element Should Be Visible                                                                     ${CCIDE_Locators}[signal_routing][grid_table]
    Scroll Signal Routing Grids To Top
    Wait Until Keyword Succeeds                                                                   15s    1s    Element Should Be Visible    ${SIGNAL_ROUTING_DESTINATION_TABLE_BODY}
    Element Should Be Visible                                                                     ${CCIDE_Locators}[signal_routing][header_row]

    #Step 17 - Click Ã¢â‚¬ËœOpen All SymbolsÃ¢â‚¬â„¢ button and observe arrangement of opened windows.
    ${open_all_enabled}=                                                                          Run Keyword And Return Status
    ...                                                                                           Element Should Be Enabled
    ...                                                                                           ${CCIDE_Locators}[signal_routing][open_all_button]
    IF                                                                                            ${open_all_enabled}==True
        Click Element                                                                             ${CCIDE_Locators}[signal_routing][open_all_button]
        Sleep                                                                                     1s
        ${tab_count}=                                                                             Get Element Count    //span[contains(@slot,'unpinnedHdr')]
        Should Be True                                                                            ${tab_count}>=1
    ELSE
        ${open_all_disabled}=                                                                     Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       ${CCIDE_Locators}[signal_routing][open_all_button_disabled]
        Should Be True                                                                            ${open_all_disabled}
    END

    #Step 18 - Open SIMPL Project A with Signal Routing Pane visible and populated. Switch to a UI Editor project in the same solution. 
    # Check the pane.
    Run Keyword And Ignore Error                                                                  Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Open Symbol Signal In Signal Routing Pane                                                     TSW-1070    I1L2
    ${project_a_detail}=                                                                          Get Signal Routing Detail Text
    ${project_a_rows}=                                                                            Get Signal Routing Rows Text
    Should Not Be Empty                                                                           ${project_a_rows}
    Create UI Project And Add Page                                                                ${UI_PROJECT_NAME}    ${UI_PAGE_NAME}
    Sleep                                                                                         2s
    Signal Routing Pane Should Be Visible
    Signal Routing Detail Should Be Unchanged                                                     ${project_a_detail}
    Page Should Not Contain Element                                                               xpath://div[contains(@class,'k-notification-error')]
    #Step 19 - Close Project A Ã¢â€ â€™ Open SIMPL Project B (different project). Check Signal Routing Pane content.
    Run Keyword And Ignore Error                                                                  Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                         1s
    Custom Add SIMPL Project                                                                      ${PROJECT_B_NAME}    ${CONTROL_SYSTEM}    Audio_Distribution
    Sleep                                                                                         3s
    Add Logic To Project                                                                          ${PROJECT_B_NAME}    Analog Buffer
    Double Click Element                                                                          xpath:(//div[contains(@class,'project-workspace-item') and contains(@id,' : Analog Buffer')])[last()]
    Sleep                                                                                         1s
    Add Signal name to Logic                                                                      Analog Buffer    I1L1    ${PROJECT_B_SIGNAL}
    Open Signal Routing Pane With Shortcut
    Validate Signal Routing Pane Is Visible
    Wait Until Keyword Succeeds                                                                   10s    1s    Signal Routing Detail Should Contain    : ${PROJECT_B_SIGNAL}
    ${project_b_rows}=                                                                            Get Signal Routing Rows Text
    Should Contain                                                                                ${project_b_rows}    /Analog Buffer/
    Should Not Contain                                                                            ${project_b_rows}    |    msg=Stale Project A rows in the pane: ${project_b_rows}
    Should Not Contain                                                                            ${project_b_rows}    TSW-1070    msg=Stale Project A rows in the pane: ${project_b_rows}


*** Keywords ***
Add Logic To Project
    [Arguments]                                                                                   ${project_name}    ${logic_name}
    ${project_xpath}=                                                                             Set Variable    //div[contains(@title,'${project_name}')]
    ${project_toggle}=                                                                            Set Variable    ${project_xpath}//parent::div/preceding-sibling::span[contains(@class,'right')]
    ${collapsed}=                                                                                 Run Keyword And Return Status    Element Should Be Visible    ${project_toggle}
    IF                                                                                            ${collapsed}
        Click Element                                                                             ${project_toggle}
    END
    Sleep                                                                                         2s
    ${programming_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][project_wise_prg_folder]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${project_name}
    Wait Until Element Is Visible                                                                 ${programming_xpath}    timeout=10s
    Click Element                                                                                 ${programming_xpath}
    Add Logic using Double Click                                                                  ${logic_name}

Verify Signal Names Added In All Tabs For Symbol
    [Arguments]                                                                                   ${symbol_name}

    ${symbol_xpath}=                                                                              Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${symbol_name}

    Scroll Element Into View                                                                      ${symbol_xpath}
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    timeout=10s
    Double Click Element                                                                          ${symbol_xpath}
    Sleep                                                                                         1s

    FOR                                                                                            ${signal_type}    IN    Digital    Analog    Serial
        ${tab_xpath}=                                                                             Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                       replacing_value={type}
        ...                                                                                       new_value=${signal_type}
        Wait Until Element Is Visible                                                             xpath:${tab_xpath}    timeout=10s
        Click Element                                                                             xpath:${tab_xpath}
        Sleep                                                                                     0.5s

        ${named_signal_count}=                                                                    Get Element Count
        ...                                                                                       xpath://div[contains(@title,'${symbol_name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]//span[normalize-space(.)!='']
        Should Be True                                                                            ${named_signal_count}>0
    END

    ${detail_status}=                                                                             Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                             ${detail_status}==True
        Close Device Logic Module
    END

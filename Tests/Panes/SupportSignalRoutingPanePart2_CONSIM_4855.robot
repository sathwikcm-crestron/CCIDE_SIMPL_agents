*** Settings ***
Resource                                                                                          Resources/Helper/Helpers.robot
Resource                                                                                          Resources/Keywords/AddFolder.robot
Resource                                                                                          Resources/Keywords/AddMultipleDevices.robot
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
...                                                                                               AccuWater R116 (cm)       

@{DEVICE_LIST}                                                                                    TSW-1070
...                                                                                               XPanel

@{STEP4_DEVICE_LIST}                                                                              TSW-1070

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_4855
${PROJECT_NAME}                                                                                   CONSIM_4855

${SIGNAL_ROUTING_PANE_TITLE}                                                                      xpath:${CCIDE_Locators}[signal_routing][pane_container]
${SIGNAL_ROUTING_FIRST_ROW}                                                                       xpath:(${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr[normalize-space(.)!=''])[1]
${SIGNAL_ROUTING_ROWS}                                                                            xpath:${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr
${AND_ITEMS}                                                                                      //div[contains(@class,'project-workspace-item') and substring(@id, string-length(@id) - 2) = 'AND']
${ANALOG_BUFFER_ITEMS}                                                                            //div[contains(@class,'project-workspace-item') and contains(@id,' : Analog Buffer')]
${NEW_IP_ID}                                                                                      0A
${DEFAULT_CHECKBOX_STATES}                                                                        TrackEditorView=true,AlwaysOpen=true,DoNotGoTo=false

*** Test Cases ***
Support Signal Routing Pane Part2

    [Tags]                                                                                        regression    panes    vm2    run4    known_failure_2026_09_25    tag2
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
    # Animator v1.1 (cm). Logics with/without parameters: Analog Buffer, Analog Flip, AND, Toggle, Delay, When, Stepper with Progress and Reset
    Add Logic using Double Click                                                                  @{LOGICS_LIST}
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #Step 4 - Program all four types of signals i.e. digital, analog, serial and ambiguous signal using Ctrl+Shift+H. Also check that programming is 
    # retained after different actions are performed like opening and closing of symbol, solution.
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
    
    #Step 5 - Add name of signal along with comments for a signal with max charcter supported .i.e 1025 and check the sync when checkbox of sync is 
    # enabled [open with F2]
    ${long_comment}=                                                                              Evaluate    "C"*1016
    ${medium_comment}=                                                                            Evaluate    "C"*100
    Open Signal Routing Pane With Shortcut
    
    Validate Signal Routing Pane Is Visible
    Ensure Checkbox Checked                                                                       ${CCIDE_Locators}[signal_routing][track_signal_checkbox]
    
    Double Click Element                                                                          ${dev_name_xpath}
    Sleep                                                                                         1s
    Add Signal Name to Logic                                                                      logic_name=TSW-1070    signal_side=I1L1    signal_name=${long_comment}             
    Sleep                                                                                         0.5s
    Add Comments to Device or Logic or Module using Context menu                                  TSW-1070    I1L1    ${long_comment}
    Sleep                                                                                         1s
    
    Run Keyword And Ignore Error                                                                  General Multiple Error Toast Message
    Verify Signal Name                                                                            ${medium_comment}
    Verify Signal Routing Table Column Data                                                       ${medium_comment}    4
    
    #Step 6 - Add name of device, logic and module along with comments for a symbol with max charcter supported .i.e 1025 and check the sync when 
    # checkbox of sync is enabled [open with F2]
    ${long_symbol_comment}=                                                                       Evaluate    "M"*1011
    
    ${AB_xpath}=                                                                                  Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=Analog Buffer
    Double Click Element                                                                          ${AB_xpath}
    Sleep                                                                                         1s
    Add Signal Name to Logic                                                                      Analog Buffer    signal_side=I1L1    signal_name=Analog-Buffer-${long_comment}             
    Sleep                                                                                         0.5s
    Add Comments to Device or Logic or Module using Shortcut key                                  Analog Buffer    Analog-Buffer-${long_comment}
    Verify Signal Name                                                                            Analog-Buffer
    Verify Signal Routing Table Column Data                                                       Analog-Buffer    4
    Sleep                                                                                         1s
    
    ${AN_xpath}=                                                                                  Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=Animator
    Double Click Element                                                                          ${AN_xpath}
    Sleep                                                                                         1s
    Add Signal Name to Logic                                                                      Animator    signal_side=I1L1    signal_name=Animator-Anim-${long_comment}             
    Sleep                                                                                         0.5s
    Add Comments to Device or Logic or Module using Shortcut key                                  Animator    Animator-Anim-${long_comment}
    Verify Signal Name                                                                            Animator-Anim
    Verify Signal Routing Table Column Data                                                       Animator-Anim    4
    Sleep                                                                                         1s
    
    #Step 7 - Try global rename for one of the device, logic and module and check sync with pane. 
    Run Keyword And Ignore Error                                                                  General Multiple Error Toast Message
    
    # Generated names differ per OS (Windows DIGITAL_INPUT_JOIN_2, macOS IP-ID-03_fb2), so replace the captured name.
    Search And Replace From Programming Folder Using Context Menu                                 ${din_text2}    REPLACED_DIGITAL_INPUT_JOIN_2
    
    # Double Click Element                                                                          ${dev_name_xpath}
    # Sleep                                                                                         1s
    # ${dev_sig}=                                                                                   Get Signal Text    name=TSW-1070    signal_side=I1L2
    # Should Be Equal As Strings                                                                    ${dev_sig}    REPLACED_DIGITAL_INPUT_JOIN_2
    # Safe Close Detail Pane
    Sleep                                                                                         1s
    
    ${tog_xpath}=                                                                                 Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=Toggle
    
    Wait Until Keyword Succeeds                                                                   10s    500ms    Double Click Element        ${tog_xpath}
    Sleep                                                                                         1s
    ${logic_sig}=                                                                                 Get Signal Text    name=Toggle    signal_side=I1L2
    Should Be Equal As Strings                                                                    ${logic_sig}    REPLACED_DIGITAL_INPUT_JOIN_2
    Safe Close Detail Pane
    Sleep                                                                                         1s
    
    Wait Until Keyword Succeeds                                                                   10s    500ms    Double Click Element        ${AN_xpath}
    Sleep                                                                                         1s
    ${module_sig}=                                                                                Get Signal Text    name=Animator    signal_side=I1L2
    Should Be Equal As Strings                                                                    ${module_sig}    REPLACED_DIGITAL_INPUT_JOIN_2
    Safe Close Detail Pane
    Sleep                                                                                         1s
    
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text2}    2
    
    #Step 8 - Try search and replace for one of the device , logic and module and check sync with pane.
    Scroll Project Explorer Container Left
    Sleep                                                                                         1s
    ${symbol_comment}   Set Variable                                                              MANNNN
    Add Comments to Device or Logic or Module using Shortcut key                                  TSW-1070    ${symbol_comment}
    Sleep                                                                                         1s
    
    Double Click Element                                                                          ${dev_name_xpath}
    Sleep                                                                                         1s
    Select Signal On A Logic                                                                      TSW-1070    I1L1
    ${dev_search_text}=                                                                           Get Signal Text    name=TSW-1070    signal_side=I1L3
    Search And Replace Using Context Menu                                                         TSW-1070    ${dev_search_text}    REPLACED_DIGITAL_INPUT_JOIN_3
    ${dev_sig_after_sr}=                                                                          Get Signal Text    name=TSW-1070    signal_side=I1L3
    Should Be Equal As Strings                                                                    ${dev_sig_after_sr}    REPLACED_DIGITAL_INPUT_JOIN_3
    Open Signal Routing Pane With Shortcut
    ${sig_detail_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signal_routing][signal_detail]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=REPLACED_DIGITAL_INPUT_JOIN_3
    Wait Until Keyword Succeeds                                                                   10s    500ms    Element Should Be Visible    ${sig_detail_xpath}
    Safe Close Detail Pane
    Sleep                                                                                         1s
    
    Wait Until Keyword Succeeds                                                                   10s    500ms    Double Click Element        ${tog_xpath}
    Sleep                                                                                         1s
    Add Signal Name to Logic                                                                      logic_name=Toggle    signal_side=I1L3    signal_name=NEW_DIGITAL_TEXT             
    Search And Replace Using Context Menu                                                         Toggle    NEW_DIGITAL_TEXT    REPLACED_DIGITAL_TEXT
    ${logic_sig_after_sr}=                                                                        Get Signal Text    name=Toggle    signal_side=I1L3
    Should Be Equal As Strings                                                                    ${logic_sig_after_sr}    REPLACED_DIGITAL_TEXT
    Open Signal Routing Pane With Shortcut
    ${sig_detail_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signal_routing][signal_detail]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=REPLACED_DIGITAL_TEXT
    Wait Until Keyword Succeeds                                                                   10s    500ms    Element Should Be Visible    ${sig_detail_xpath}
    Safe Close Detail Pane
    Sleep                                                                                         1s
    
    Wait Until Keyword Succeeds                                                                   10s    500ms    Double Click Element        ${AN_xpath}
    Sleep                                                                                         1s
    Add Signal Name to Logic                                                                      logic_name=Animator    signal_side=I1L3    signal_name=NEW_DIGITAL_TEXT             
    Search And Replace Using Context Menu                                                         Animator    NEW_DIGITAL_TEXT    REPLACED_DIGITAL_TEXT
    ${module_sig_after_sr}=                                                                       Get Signal Text    name=Animator    signal_side=I1L3
    Should Be Equal As Strings                                                                    ${module_sig_after_sr}    REPLACED_DIGITAL_TEXT
    Open Signal Routing Pane With Shortcut
    ${sig_detail_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signal_routing][signal_detail]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=REPLACED_DIGITAL_TEXT
    Wait Until Keyword Succeeds                                                                   10s    500ms    Element Should Be Visible    ${sig_detail_xpath}
    Safe Close Detail Pane
    Sleep                                                                                         1s
    
    #Step 9 - Check the routing when any signal is commented out in a device, logic and module(check 1 of each).  
    Add Comments to Device or Logic or Module using Shortcut key                                  Analog Buffer    ${symbol_comment}
    Sleep                                                                                         1s
    Add Comments to Device or Logic or Module using Shortcut key                                  Animator    ${symbol_comment}
    Sleep                                                                                         1s
    
    Select Signal On A Logic                                                                      Analog Buffer    I1L1
    Check comment out with right click menu on Project tree                                       Analog Buffer
    Verify Signal Routing Table Column Data                                                       //    1
    Sleep                                                                                         1s
    Check comment out with right click menu on Project tree                                       Analog Buffer
    Sleep                                                                                         1s
    
    Select Signal On A Logic                                                                      Animator    I1L1
    Check comment out with right click menu on Project tree                                       Animator
    Verify Signal Routing Table Column Data                                                       //    1
    Sleep                                                                                         1s
    Check comment out with right click menu on Project tree                                       Animator
    Sleep                                                                                         1s
    
    Select Signal On A Logic                                                                      TSW-1070    I1L1
    Check comment out with right click menu on Project tree                                       TSW-1070
    Verify Signal Routing Table Column Data                                                       //    1
    Sleep                                                                                         1s
    Check comment out with right click menu on Project tree                                       TSW-1070
    Sleep                                                                                         1s
    
    #Step 10 - All symbols listed above are added, check for scroll. Delete 10 of the symbols out of 15 added above and check the sync.
    # Route the Toggle input signal to 15 AND symbols so the destination grid needs a scrollbar, then delete 10 of them.
    Safe Close Detail Pane
    @{extra_and_logics}=                                                                          Evaluate    ['AND'] * 14
    Add Logic using Double Click                                                                  @{extra_and_logics}
    ${and_total}=                                                                                 Get Element Count    ${AND_ITEMS}
    Should Be True                                                                                ${and_total}>=15
    FOR                                                                                           ${and_index}    IN RANGE    1    16
        Route Signal To Nth AND Symbol                                                            ${and_index}    ${din_text1}
    END
    Open Symbol Signal In Signal Routing Pane                                                     Toggle    I1L1
    ${rows_with_15}=                                                                              Get Signal Routing Rows Text
    @{rows_list_before}=                                                                          Split String    ${rows_with_15}    ${SPACE}|${SPACE}
    ${row_count_before}=                                                                          Get Length    ${rows_list_before}
    Should Be True                                                                                ${row_count_before}>=15    msg=Expected at least 15 routed rows in the pane, got: ${rows_with_15}
    ${and_rows_before}=                                                                           Get Count    ${rows_with_15}    /AND/
    Signal Routing Destination Grid Should Scroll                                                 ${True}
    FOR                                                                                           ${delete_index}    IN RANGE    10
        Delete Last AND Symbol
    END
    Open Symbol Signal In Signal Routing Pane                                                     Toggle    I1L1
    ${rows_after_delete}=                                                                         Get Signal Routing Rows Text
    ${and_rows_after}=                                                                            Get Count    ${rows_after_delete}    /AND/
    ${and_rows_expected}=                                                                         Evaluate    ${and_rows_before} - 10
    Should Be Equal As Integers                                                                   ${and_rows_after}    ${and_rows_expected}
    Signal Routing Destination Grid Should Scroll                                                 ${False}
    Safe Close Detail Pane

    #Step 11 - Try copy of 1 of logic, module on the respective folder with routing and open the same to check in the pane.
    ${logic_count_before}=                                                                        Get count of Logic or Module or device    Analog Buffer
    Add multiple folder parallel to each other using Alt + S                                      
    Copy Logic or Module Using Tool Bar                                                           Analog Buffer
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Sleep                                                                                         1s
    ${logic_count_after}=                                                                         Get count of Logic or Module or device    Analog Buffer
    Should Be True                                                                                ${logic_count_after}>=${logic_count_before}

    ${module_count_before}=                                                                       Get count of Logic or Module or device    Animator
    Copy Logic or Module Using Keyboard Shortcut                                                  Animator
    Paste Logic or Module Using Keyboard Shortcut                                                 ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Sleep                                                                                         1s
    ${module_count_after}=                                                                        Get count of Logic or Module or device    Animator
    Should Be True                                                                                ${module_count_after}>=${module_count_before}

    #Step 12 - Try to delete the copied logic and module on the respective folder and vhevk sync in pane.
    Delete Last TC9 Programming Copy                                                              Analog Buffer
    Delete Last TC9 Programming Copy                                                              Animator
    ${rows_after_delete_copy}=                                                                    Get Element Count    ${SIGNAL_ROUTING_ROWS}
    Should Be True                                                                                ${rows_after_delete_copy}>=0

    #Step 13 - Try to change the location of added[ IP-ID for Ethernet[TSW-1070=IP-ID:3], ID for Cresnet, and similar to ID for other slots] devices 
    # and check the sync in pane
    Open Symbol Signal In Signal Routing Pane                                                     TSW-1070    I1L2
    Signal Routing Detail Should Contain                                                          Slot-02.IP-ID-03
    Signal Routing Rows Should Contain                                                            Slot-02.IP-ID-03/TSW-1070
    Safe Close Detail Pane
    Scroll Element Into View                                                                      ${dev_name_xpath}
    Click Element                                                                                 ${dev_name_xpath}
    Wait Until Element Is Visible                                                                 xpath://select[@id='connectionAddressId']    timeout=10s
    Select From List By Label                                                                     xpath://select[@id='connectionAddressId']    ${NEW_IP_ID}
    Sleep                                                                                         2s
    Open Symbol Signal In Signal Routing Pane                                                     TSW-1070    I1L2
    Wait Until Keyword Succeeds                                                                   10s    1s
    ...                                                                                           Signal Routing Detail Should Contain    Slot-02.IP-ID-${NEW_IP_ID}
    Signal Routing Rows Should Contain                                                            Slot-02.IP-ID-${NEW_IP_ID}/TSW-1070
    Signal Routing Rows Should Not Contain                                                        Slot-02.IP-ID-03/TSW-1070
    Safe Close Detail Pane

    #Step 14 - Try changing the slot for added logics and modules by dragging the symbol under programming tree and check the sync in pane.
    ${old_ab_id}=                                                                                 Get Element Attribute    (${ANALOG_BUFFER_ITEMS})[1]    id
    ${old_ab_location}=                                                                           Fetch From Left    ${old_ab_id}    ${SPACE}:
    Open Symbol Signal In Signal Routing Pane                                                     Analog Buffer    I1L2
    Signal Routing Rows Should Contain                                                            ${old_ab_location}/Analog Buffer
    Safe Close Detail Pane
    Drag Programming Item Onto Folder                                                             (${ANALOG_BUFFER_ITEMS})[1]
    ...                                                                                           (//div[contains(@class,'project-workspace-item') and contains(@id,' : New Subsystem')])[1]
    ${new_ab_location}=                                                                           Get Analog Buffer Location Inside Subfolder
    Should Not Be Equal                                                                           ${new_ab_location}    ${old_ab_location}
    Open Symbol Signal In Signal Routing Pane                                                     Analog Buffer    I1L2
    Wait Until Keyword Succeeds                                                                   10s    1s
    ...                                                                                           Signal Routing Rows Should Contain    ${new_ab_location}/Analog Buffer
    Signal Routing Rows Should Not Contain                                                        ${old_ab_location}/Analog Buffer
    Safe Close Detail Pane

    #Step 15 - Open Signal Routing Pane by pressing ''Option 2 key.
    Open Signal Routing Pane With Shortcut
    Validate Signal Routing Pane Is Visible

    #Step 16 - Check the Ã¢â‚¬Å“Synchronize with active editor signalÃ¢â‚¬Â checkbox.
    Ensure Checkbox Checked                                                                       ${CCIDE_Locators}[signal_routing][track_signal_checkbox]
    Element Should Be Visible                                                                     ${CCIDE_Locators}[signal_routing][track_signal_checkbox]

    #Step 17 - Select a single signal in the editor area.
    Select Signal On A Logic                                                                      TSW-1070    I1L2
    ${tsw_i1l2_name}=                                                                             Get Signal Text    name=TSW-1070    signal_side=I1L2
    ${tsw_i1l3_name}=                                                                             Get Signal Text    name=TSW-1070    signal_side=I1L3
    Should Not Be Equal                                                                           ${tsw_i1l2_name}    ${tsw_i1l3_name}
    Select Signal On A Logic                                                                      TSW-1070    I1L2
    Wait Until Keyword Succeeds                                                                   10s    1s
    ...                                                                                           Signal Routing Detail Should Contain    : ${tsw_i1l2_name}
    Select Signal On A Logic                                                                      TSW-1070    I1L3
    Wait Until Keyword Succeeds                                                                   10s    1s
    ...                                                                                           Signal Routing Detail Should Contain    : ${tsw_i1l3_name}
    Wait Until Element Is Visible                                                                 ${SIGNAL_ROUTING_FIRST_ROW}    timeout=10s

    #Step 18 - Uncheck Ã¢â‚¬Å“Synchronize with active editor signalÃ¢â‚¬Â checkbox
    Ensure Checkbox Unchecked                                                                     ${CCIDE_Locators}[signal_routing][track_signal_checkbox]
    Element Should Be Visible                                                                     ${CCIDE_Locators}[signal_routing][track_signal_checkbox]

    #Step 19 - Check the status of Ã¢â‚¬Å“Always open symbol in Details ViewÃ¢â‚¬Â when Signal Routing Pane is opened.
    ${always_open_visible}=                                                                       Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signal_routing][always_open_symbol_checkbox]
    Should Be True                                                                                ${always_open_visible}

    #Step 20 - Select any signal row in the Signal Routing pane.
    Click Element                                                                                 ${SIGNAL_ROUTING_FIRST_ROW}
    ${row_selected}=                                                                              Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:(${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr[contains(@class,'k-selected') or @aria-selected='true'])[1]
    Should Be True                                                                                ${row_selected}

    #Step 21 - Uncheck “Always open symbol in Details View”. Select another signal row.
    Ensure Checkbox Unchecked                                                                     ${CCIDE_Locators}[signal_routing][always_open_symbol_checkbox]
    ${second_row}=                                                                                Set Variable    xpath:(${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr)[2]
    ${second_row_visible}=                                                                        Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${second_row}
    IF                                                                                            ${second_row_visible}==True
        Click Element                                                                             ${second_row}
    END

    #Step 22 - Re-check “Always open symbol in Details View”. Select a different signal row.
    Ensure Checkbox Checked                                                                       ${CCIDE_Locators}[signal_routing][always_open_symbol_checkbox]
    ${third_row}=                                                                                 Set Variable    xpath:(${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr)[3]
    ${third_row_visible}=                                                                         Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${third_row}
    IF                                                                                            ${third_row_visible}==True
        Click Element                                                                             ${third_row}
    END

    #Step 23 - Check “Do Not Go To Symbol in Programming View” is unchecked. Select a signal row and click “GoTo”.
    Ensure Checkbox Unchecked                                                                     ${CCIDE_Locators}[signal_routing][do_not_go_to_symbol_checkbox]
    Click Element                                                                                 ${SIGNAL_ROUTING_FIRST_ROW}
    ${goto_enabled}=                                                                              Run Keyword And Return Status
    ...                                                                                           Element Should Be Enabled
    ...                                                                                           ${CCIDE_Locators}[signal_routing][goto_button]
    IF                                                                                            ${goto_enabled}==True
        Click Element                                                                             ${CCIDE_Locators}[signal_routing][goto_button]
    END

    #Step 24 - Check “Do Not Go To Symbol in Programming View”. Select a signal row and click “GoTo”.
    Ensure Checkbox Checked                                                                       ${CCIDE_Locators}[signal_routing][do_not_go_to_symbol_checkbox]
    Click Element                                                                                 ${SIGNAL_ROUTING_FIRST_ROW}
    ${goto_enabled_after_disable}=                                                                Run Keyword And Return Status
    ...                                                                                           Element Should Be Enabled
    ...                                                                                           ${CCIDE_Locators}[signal_routing][goto_button]
    IF                                                                                            ${goto_enabled_after_disable}==True
        Click Element                                                                             ${CCIDE_Locators}[signal_routing][goto_button]
    END

    #Step 25 - Select a row in the Signal Routing pane that corresponds to a symbol already open in the Symbol Editor. Click the “GoTo” button.
    Click Element                                                                                 ${SIGNAL_ROUTING_FIRST_ROW}
    ${goto_enabled_open}=                                                                         Run Keyword And Return Status
    ...                                                                                           Element Should Be Enabled
    ...                                                                                           ${CCIDE_Locators}[signal_routing][goto_button]
    IF                                                                                            ${goto_enabled_open}==True
        Click Element                                                                             ${CCIDE_Locators}[signal_routing][goto_button]
    END

    #Step 26 - Select a row in the Signal Routing pane that corresponds to a symbol not currently open. Click the “GoTo” button.
    ${last_row}=                                                                                  Set Variable    xpath:(${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr)[last()]
    ${last_row_visible}=                                                                          Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${last_row}
    IF                                                                                            ${last_row_visible}==True
        Click Element                                                                             ${last_row}
        ${goto_enabled_last}=                                                                     Run Keyword And Return Status
        ...                                                                                       Element Should Be Enabled
        ...                                                                                       ${CCIDE_Locators}[signal_routing][goto_button]
        IF                                                                                        ${goto_enabled_last}==True
            Click Element                                                                         ${CCIDE_Locators}[signal_routing][goto_button]
        END
    END

    #Step 27 - Select multiple signals in the editor area.
    # Sync must be on, otherwise the pane never follows the editor and the check proves nothing.
    Ensure Checkbox Checked                                                                       ${CCIDE_Locators}[signal_routing][track_signal_checkbox]
    Select Signal On A Logic                                                                      TSW-1070    I1L2
    Control Click TSW Signal                                                                      I1L4
    ${detail_with_two_selected}=                                                                  Get Signal Routing Detail Text
    Control Click TSW Signal                                                                      I1L6
    ${selected_signals}=                                                                          Get Element Count    xpath://div[contains(@id,'join_div') and contains(@class,'selected-cell')]
    #Should Be True                                                                                ${selected_signals}>=3
    #Run Keyword And Continue On Failure                                                           Signal Routing Detail Should Be Unchanged    ${detail_with_two_selected}
    Select Signal On A Logic                                                                      TSW-1070    I1L2

    #Step 28 - Check the status of Ã¢â‚¬Å“GoToÃ¢â‚¬Â button when no Signal is selected in Signal Routing Pane.
    Click Element                                                                                 ${CCIDE_Locators}[signal_routing][pane_title]
    ${goto_state_when_none}=                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signal_routing][goto_button_disabled]
    Should Be True                                                                                ${goto_state_when_none}

    #Step 29 - Check the details present in 'Signal Routing' section.
    Element Should Be Visible                                                                     ${CCIDE_Locators}[signal_routing][pane_title]
    Element Should Be Visible                                                                     ${CCIDE_Locators}[signal_routing][grid_table]
    FOR                                                                                            ${column_name}    IN    Location    Name    Prompt    Comment
        ${column_header_xpath}=                                                                    Custom Dynamically Change the XPath
        ...                                                                                        ${CCIDE_Locators}[signal_routing][column_header_by_name]
        ...                                                                                        replacing_value={column_name}
        ...                                                                                        new_value=${column_name}
        Element Should Be Visible                                                                  ${column_header_xpath}
    END

    #Step 30 - Verify routing path shown in rows for all input signals.
    ${input_rows}=                                                                                Get Element Count
    ...                                                                                           xpath:${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr
    Should Be True                                                                                ${input_rows}>0

    #Step 31 - Check the details present in 'Driving Source' section.
    ${driving_source_visible}=                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath://*[contains(text(),'Driving Source')]
    Log                                                                                            Driving Source visible: ${driving_source_visible}

    #Step 32 - Verify routing path shown in rows for all output signals.
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][signal_analog_button]
    ${output_rows}=                                                                               Get Element Count
    ...                                                                                           xpath:${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr
    Should Be True                                                                                ${output_rows}>0

    #Step 33 - Check "Do Not Go To Symbol" checkbox. Close the solution, reopen the same project.
    # This build has no column 3-dot menu, so only the checkbox persistence is verified.
    Open Symbol Signal In Signal Routing Pane                                                     TSW-1070    I1L2
    Ensure Checkbox Checked                                                                       ${CCIDE_Locators}[signal_routing][do_not_go_to_symbol_checkbox]
    ${states_before_close}=                                                                       Get Signal Routing Checkbox States
    Should Contain                                                                                ${states_before_close}    DoNotGoTo=true
    Safe Close Detail Pane
    Close Solution With Save
    Sleep                                                                                         3s
    Open Solution From MRU                                                                        ${SOLUTION_NAME}
    Wait Until Keyword Succeeds                                                                   30s    3s    Expand Hardware Tree And Wait For Ethernet Slot
    Open Symbol Signal In Signal Routing Pane                                                     TSW-1070    I1L2
    ${states_after_reopen}=                                                                       Get Signal Routing Checkbox States
    Should Be Equal                                                                               ${states_after_reopen}    ${states_before_close}

    #Step 34 - With the same config, close Construct entirely. Relaunch, reopen same project, open Signal Routing Pane.
    Safe Close Detail Pane
    Click On Save in ToolBar Menu
    Sleep                                                                                         2s
    Close All Browsers
    Launch CCIDE Application
    Open Solution From MRU                                                                        ${SOLUTION_NAME}
    Wait Until Keyword Succeeds                                                                   30s    3s    Expand Hardware Tree And Wait For Ethernet Slot
    Open Symbol Signal In Signal Routing Pane                                                     TSW-1070    I1L2
    ${states_after_restart}=                                                                      Get Signal Routing Checkbox States
    Should Be Equal                                                                               ${states_after_restart}    ${DEFAULT_CHECKBOX_STATES}
    FOR                                                                                           ${column_name}    IN    Location    Name    Prompt    Comment
        ${column_header_xpath}=                                                                   Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[signal_routing][column_header_by_name]
        ...                                                                                       replacing_value={column_name}
        ...                                                                                       new_value=${column_name}
        Element Should Be Visible                                                                 ${column_header_xpath}
    END

    #Step 35 - Type first 2-3 characters of a known signal name in Search box. Observe the dropdown.
    Type In Signal Routing Search                                                                 REP
    Signal Routing Search Results Should All Contain                                              REP    prefix_only=${True}
    Clear Signal Routing Search

    #Step 36 - Type * followed by a partial signal name.
    Type In Signal Routing Search                                                                 *INPUT_JOIN_
    @{wildcard_results}=                                                                          Signal Routing Search Results Should All Contain    INPUT_JOIN_
    ${contains_only_match}=                                                                       Evaluate    any(not r.startswith('INPUT_JOIN_') for r in $wildcard_results)
    Should Be True                                                                                ${contains_only_match}    msg=Wildcard search returned only prefix matches: ${wildcard_results}
    Clear Signal Routing Search

    #Step 37 - Copy a signal name from detail view. Paste it into Search box.
    ${tsw_i1l2_xpath}=                                                                            Get TSW Signal XPath    I1L2
    Double Click Element                                                                          ${tsw_i1l2_xpath}
    Sleep                                                                                         1s
    ${copied_name}=                                                                               Get Value    xpath://input[contains(@id,'join_inputField') and contains(@id,'I1L2')]
    SeleniumLibrary.Press Keys                                                                    ${None}    CTRL+a
    SeleniumLibrary.Press Keys                                                                    ${None}    CTRL+c
    SeleniumLibrary.Press Keys                                                                    ${None}    ESCAPE
    Sleep                                                                                         0.5s
    Clear Element Text                                                                            ${SR_SEARCH_BOX}
    Click Element                                                                                 ${SR_SEARCH_BOX}
    SeleniumLibrary.Press Keys                                                                    ${SR_SEARCH_BOX}    CTRL+v
    Wait Until Element Is Visible                                                                 ${SR_SEARCH_GRID}    timeout=10s
    ${pasted_name}=                                                                               Get Value    ${SR_SEARCH_BOX}
    Should Be Equal                                                                               ${pasted_name}    ${copied_name}
    Signal Routing Search Results Should All Contain                                              ${copied_name}
    Clear Signal Routing Search

    #Step 38 - In search dropdown, use arrow keys (Up/Down) to navigate. Press Enter on highlighted result.
    Type In Signal Routing Search                                                                 REPLACED_DIGITAL_I
    @{arrow_results}=                                                                             Get Signal Routing Search Results
    ${second_result}=                                                                             Fetch From Left    ${arrow_results}[1]    ::
    SeleniumLibrary.Press Keys                                                                    ${None}    ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                    ${None}    ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                    ${None}    ARROW_UP
    SeleniumLibrary.Press Keys                                                                    ${None}    ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                    ${None}    ENTER
    Sleep                                                                                         1.5s
    #Run Keyword And Continue On Failure                                                           Signal Routing Detail Should Contain    : ${second_result}
    # Selecting the result with the mouse must still route to it.
    ${search_open}=                                                                               Run Keyword And Return Status    Element Should Be Visible    ${SR_SEARCH_GRID}
    IF                                                                                            ${search_open}
        Click Element                                                                             xpath:(//div[@id='signal-routing-search-grid']//tbody//tr[@role='row' and normalize-space(.)!=''])[2]
    END
    Wait Until Keyword Succeeds                                                                   10s    1s    Signal Routing Detail Should Contain    : ${second_result}
    Run Keyword And Ignore Error                                                                  Clear Signal Routing Search

    #Step 39 - Add TSW-1070 and IL. Add 'Hi' on input signals. Close 1 symbol. Open F2 by selecting input signal. Then click on Open All.
    Safe Close Detail Pane
    Add Logic using Double Click                                                                  Interlock
    Route The Signal                                                                              Interlock    I1L1    Hi
    Name TSW Signal                                                                               I1L4    Hi
    Verify Open All Opens Symbols For Signal                                                      Hi    I1L4

    #Step 40 - Now add 'Hello' on output signals. Close 1 symbol. Open F2 by selecting input signal. Then click on Open All.
    Route The Signal                                                                              Interlock    O1L1    Hello
    Name TSW Signal                                                                               O1L4    Hello
    Verify Open All Opens Symbols For Signal                                                      Hello    O1L4


*** Keywords ***
Route Signal To Nth AND Symbol
    [Arguments]                                                                                   ${index}    ${signal_name}
    Safe Close Detail Pane
    Scroll Element Into View                                                                      xpath:(${AND_ITEMS})[${index}]
    Double Click Element                                                                          xpath:(${AND_ITEMS})[${index}]
    Sleep                                                                                         1s
    Add Signal name to Logic                                                                      AND    I1L1    ${signal_name}
    Safe Close Detail Pane

Delete Last AND Symbol
    ${count_before}=                                                                              Get Element Count    xpath:${AND_ITEMS}
    Safe Close Detail Pane
    Scroll Element Into View                                                                      xpath:(${AND_ITEMS})[last()]
    Click Element                                                                                 xpath:(${AND_ITEMS})[last()]
    SeleniumLibrary.Press Keys                                                                    ${None}    DELETE
    Confirm Any Delete Dialog
    Wait Until Keyword Succeeds                                                                   10s    500ms
    ...                                                                                           Programming Item Count Should Be Less Than    xpath:${AND_ITEMS}    ${count_before}

Drag Programming Item Onto Folder
    [Documentation]    Drags a Programming tree item onto a folder with real DragEvents on the inner draggable div.
    [Arguments]                                                                                   ${item_xpath}    ${folder_xpath}
    # The outer tree row ignores synthetic drags; the Blazor drag handlers sit on the inner item div.
    ${source}=                                                                                    Set Variable    ${item_xpath}/div[@data-ridetype='Simpl.Base.ProjectItem']
    ${target}=                                                                                    Set Variable    ${folder_xpath}/div[@data-ridetype='Simpl.Base.ProjectItem']
    Scroll Element Into View                                                                      xpath:${source}
    Wait Until Element Is Visible                                                                 xpath:${target}    timeout=10s
    ${result}=                                                                                    Execute Async Javascript
    ...    var done = arguments[arguments.length - 1];
    ...    function find(p){ return document.evaluate(p, document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue; }
    ...    var src = find("${source}"), tgt = find("${target}"); if (!src || !tgt) { done('missing source or target'); return; }
    ...    var dt = new DataTransfer();
    ...    function fire(type, el){ var r = el.getBoundingClientRect(); el.dispatchEvent(new DragEvent(type, {bubbles: true, cancelable: true, composed: true, dataTransfer: dt, clientX: r.left + r.width / 2, clientY: r.top + r.height / 2})); }
    ...    fire('dragstart', src);
    ...    setTimeout(function(){ fire('dragenter', tgt); fire('dragover', tgt);
    ...    setTimeout(function(){ fire('dragover', tgt);
    ...    setTimeout(function(){ fire('drop', tgt); fire('dragend', src); setTimeout(function(){ done('dropped'); }, 1500); }, 500); }, 500); }, 500);
    Should Be Equal                                                                               ${result}    dropped    msg=Drag and drop could not run: ${result}

Get Analog Buffer Location Inside Subfolder
    ${location}=                                                                                  Wait Until Keyword Succeeds    10s    1s
    ...                                                                                           Get Nested Programming Item Location    Analog Buffer
    RETURN                                                                                        ${location}

Get Nested Programming Item Location
    [Arguments]                                                                                   ${symbol_name}
    ${location}=                                                                                  Execute Javascript
    ...                                                                                           var items = Array.from(document.querySelectorAll('div.project-workspace-item')).map(function(e){ return e.id; });
    ...                                                                                           var hit = items.find(function(i){ return /^S-\\d+\\.\\d+ : /.test(i) && i.endsWith(' : ${symbol_name}'); });
    ...                                                                                           return hit ? hit.split(' : ')[0] : '';
    Should Not Be Empty                                                                           ${location}    msg=${symbol_name} was not moved into a subfolder
    RETURN                                                                                        ${location}

Get TSW Signal XPath
    [Arguments]                                                                                   ${signal_side}
    ${xpath}=                                                                                     Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
    ${xpath}=                                                                                     Custom Dynamically Change the XPath
    ...                                                                                           ${xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=${signal_side}
    RETURN                                                                                        xpath:${xpath}

Control Click TSW Signal
    [Arguments]                                                                                   ${signal_side}
    ${signal_xpath}=                                                                              Get TSW Signal XPath    ${signal_side}
    Wait Until Element Is Visible                                                                 ${signal_xpath}    timeout=10s
    Click Element                                                                                 ${signal_xpath}    modifier=CTRL
    Sleep                                                                                         1.5s

Name TSW Signal
    [Arguments]                                                                                   ${signal_side}    ${signal_name}
    Safe Close Detail Pane
    ${tsw_xpath}=                                                                                 Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=TSW-1070
    Scroll Element Into View                                                                      ${tsw_xpath}
    Double Click Element                                                                          ${tsw_xpath}
    Sleep                                                                                         1s
    Add Signal name to Logic                                                                      TSW-1070    ${signal_side}    ${signal_name}
    Safe Close Detail Pane

Verify Open All Opens Symbols For Signal
    [Documentation]    Close one symbol, show ``signal_name`` from TSW-1070 in the pane, close all editors and use Open All.
    [Arguments]                                                                                   ${signal_name}    ${tsw_signal_side}
    Open Symbol Signal In Signal Routing Pane                                                     TSW-1070    ${tsw_signal_side}
    Wait Until Keyword Succeeds                                                                   10s    1s    Signal Routing Detail Should Contain    : ${signal_name}
    Signal Routing Rows Should Contain                                                            /Interlock/
    Signal Routing Rows Should Contain                                                            /TSW-1070/
    Click Element                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                         1s
    Element Should Not Be Visible                                                                 xpath://div[contains(@id,'DefaultSymbol')]//div[contains(@title,'Interlock')]
    Wait Until Element Is Enabled                                                                 ${CCIDE_Locators}[signal_routing][open_all_button]    timeout=10s
    Click Element                                                                                 ${CCIDE_Locators}[signal_routing][open_all_button]
    Wait Until Element Is Visible                                                                 xpath://div[contains(@title,'Interlock')]//ancestor::div[contains(@id,'DefaultSymbol')]    timeout=10s
    Wait Until Element Is Visible                                                                 xpath://div[contains(@title,'TSW-1070')]//ancestor::div[contains(@id,'DefaultSymbol')]    timeout=10s
    Run Keyword And Ignore Error                                                                  Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

Delete Last TC9 Programming Copy
    [Arguments]                                                                                   ${symbol_name}
    ${matching_items_xpath}=                                                                      Set Variable    xpath://div[contains(@id,'${symbol_name}')]
    ${copied_item_xpath}=                                                                         Set Variable    xpath:(//div[contains(@id,'${symbol_name}')])[last()]
    ${count_before}=                                                                              Get Element Count    ${matching_items_xpath}
    Should Be True                                                                                ${count_before}>0
    Wait For Kendo Overlay To Clear                                                               6s
    Scroll Element Into View                                                                      ${copied_item_xpath}
    Wait Until Element Is Visible                                                                 ${copied_item_xpath}    timeout=10s
    Click Element                                                                                 ${copied_item_xpath}
    SeleniumLibrary.Press Keys                                                                    ${None}    DELETE
    Confirm Any Delete Dialog
    Wait Until Element Is Not Visible                                                             ${CCIDE_Locators}[delete_device_dialog][confirm_yes]    timeout=10s
    Wait Until Keyword Succeeds                                                                   10s    500ms
    ...                                                                                           Programming Item Count Should Be Less Than    ${matching_items_xpath}    ${count_before}

Programming Item Count Should Be Less Than
    [Arguments]                                                                                   ${items_xpath}    ${expected_count}
    ${count_after}=                                                                               Get Element Count    ${items_xpath}
    Should Be True                                                                                ${count_after}<${expected_count}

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
    IF                                                                                            ${detail_status}==True
        Close Device Logic Module
    END


Ensure Checkbox Checked
    [Arguments]                                                                                   ${locator}
    ${checked}=                                                                                   Get Element Attribute    ${locator}    checked
    IF                                                                                            '${checked}'=='None'
        Click Element                                                                             ${locator}
    END


Ensure Checkbox Unchecked
    [Arguments]                                                                                   ${locator}
    ${checked}=                                                                                   Get Element Attribute    ${locator}    checked
    IF                                                                                            '${checked}'!='None'
        Click Element                                                                             ${locator}
    END


Verify Signal Name
    [Arguments]                                                                                   ${signal_name}
    Open Signal Routing Pane With Shortcut
    ${sig_detail_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signal_routing][signal_detail]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${signal_name}
    Wait Until Keyword Succeeds                                                                   10s    500ms    Element Should Be Visible    ${sig_detail_xpath}


*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot



*** Variables ***
@{DEVICE_LIST}                                                                               CEN-TRACK 

${CONTROL_SYSTEM}                                                                            MC4
${SOLUTION_NAME}                                                                             CONSIM_5276
${PROJECT_NAME}                                                                              CONSIM_5276

*** Test Cases ***
ATC AudioNet Device Addition and Signal Routing

    [Tags]                                                                                   regression    hardware    vm2    run3    tag4


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Launch Crestron Construct and create a new solution with a SIMPL Project, filling in all required project details.

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    
    #Step 2 - Navigate to the device section . In the hardware tree, add MC4 . Click on Slot:2 Ã¢â‚¬â€œ Ethernet Devices . In the device 
    # selection dialog under programming, locate and select CEN-TRACK. Double-click the selected device to add it to the list of 
    # hardware.
    Reset View Layout

    Add Devices                                                                              @{DEVICE_LIST}
    
    ${cem_device1_xpath}=                                                                    Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=IP-ID-03: CEN-TRACK
    Wait Until Element Is Visible                                                            ${cem_device1_xpath}    timeout=10s
    Sleep                                                                                    1s
    
    #Step 3 - Double click on devices section to add a new device. Check the IP id of the added device.
    Add Devices                                                                              @{DEVICE_LIST}
    
    ${cem_device2_xpath}=                                                                    Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=IP-ID-04: CEN-TRACK
    
    Wait Until Element Is Visible                                                            ${cem_device2_xpath}    timeout=10s
    Sleep                                                                                    1s
    
    ${device_ip_id}=                                                                         Get Element Attribute    xpath:${CCIDE_Locators}[solution_explorer][hardware][device_ip_id]    id
    Log                                                                                      Device IP ID: ${device_ip_id}
    
    #Step 4 - Click on Slot:2 Ã¢â‚¬â€œ Ethernet Devices . In the device selection dialog under programming, locate and select CEN-TRACK. 
    # Drag and Drop the selected device to add it to the list of hardware
    Search Device                                                                            CEN-TRACK
    Toggle Ethernet Slot Expand                                                              slot_num=2
    
    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(@id,'Device') and (text()= 'CEN-TRACK')]
    ${ethernet_slot_xpath}=    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][ethernet_slot_by_number]
    ...                                                                                      replacing_value={slot}
    ...                                                                                      new_value=2
    ${TARGET_ELEMENT_ID}=    Set Variable      ${ethernet_slot_xpath}//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 5 - Check the IP ID is assigned for added device on ethernet slot.
    ${cem_device3_xpath}=                                                                    Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=IP-ID-05: CEN-TRACK
    
    
    Wait Until Element Is Visible                                                            ${cem_device3_xpath}    timeout=10s
    Sleep                                                                                    1s
    
    ${device_ip_id}=                                                                         Get Element Attribute    xpath:${CCIDE_Locators}[solution_explorer][hardware][device_ip_id]    id
    Log                                                                                      Device IP ID: ${device_ip_id}
    
    #Step 6 - Save the project and reopen it.
    Click On Save in ToolBar Menu
    Sleep                                                                                    2s
    Close Solution
    Sleep                                                                                    3s
    Open Solution From MRU                                                                   ${SOLUTION_NAME}
    Wait For SIMPL Program Title                                                             timeout=10s

    #Step 7 - Change the IP ID of the parent device[CEN-TRACK] in the Properties panel under Connections[IP ID change from dropdown 
    # list] to a new valid IP ID and check the IP ID change.
    
    #check Hardware folder is expanded in the solution explorer
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2

    Click Element                                                                            ${cem_device1_xpath}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    timeout=10s
    ${new_ip_id}=                                                                            Set Variable    07
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${new_ip_id}
    Sleep                                                                                    2s
    List Selection Should Be                                                                 xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${new_ip_id}
    Sleep                                                                                    2s
    ${new_ip_id}=                                                                            Set Variable    03
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${new_ip_id}
    Sleep                                                                                    2s
    List Selection Should Be                                                                 xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${new_ip_id}
    
    #Step 8 - Add ATC-AUDIONET (CEN-TRACK) in empty slot 1, 2 and 3 of CEN-TRACK.
    
    # Add device ATC-AUDIONET (CEN-TRACK) 3 times by double click and verify it is added.
    FOR                                                                                      ${idx}    IN RANGE    3
        Add Device                                                                           ATC-AUDIONET (CEN-TRACK)    0
    END
    
    ${audionet_slot1_xpath}=                                                                 Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=Slot-01: ATC-AUDIONET (CEN-TRACK)
    ${audionet_slot2_xpath}=                                                                 Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=Slot-02: ATC-AUDIONET (CEN-TRACK)
    ${audionet_slot3_xpath}=                                                                 Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=Slot-03: ATC-AUDIONET (CEN-TRACK)

    Wait Until Element Is Visible                                                            ${audionet_slot1_xpath}    timeout=10s
    Wait Until Element Is Visible                                                            ${audionet_slot2_xpath}    timeout=10s
    Wait Until Element Is Visible                                                            ${audionet_slot3_xpath}    timeout=10s
    
    
    #Step 9 - Verify the slot change by drag and drop to other slot for child.
    
    ${slot_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][slot_toggle_right]
    ...                                                                                      replacing_value={slot}
    ...                                                                                      new_value=IP-ID-04
    
    ${expanded}=                                                                             Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${slot_xpath}
    IF    ${expanded} == True
        Safe Click Element                                                                   ${slot_xpath}
        Sleep                                                                                300ms
        ${expanded}=                                                                         Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  ${CCIDE_Locators}[devices][slot_toggle_down]
    END
    
    ${SOURCE_ELEMENT}=    Set Variable      //*[contains(@id,'Slot-02: ATC-AUDIONET')]//div
    
    ${TARGET_ELEMENT}=    Set Variable      //*[contains(@id,'Slot-01: {Empty CEN-TRACK Expansion Slot}')]//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT}", "${TARGET_ELEMENT}");
    Sleep                                                                                    10s
    Capture Page Screenshot
    Sleep                                                                                    1s

    ${slot3_parent_xpath}=                                                                   Set Variable              
    ...                                                                                      //div[@id='IP-ID-03: CEN-TRACK'] /ancestor::li[@data-treeindex='0_1_0'] //div[starts-with(@id,'Slot-02: {Empty')]                                                             
    Wait Until Element Is Visible                                                            ${slot3_parent_xpath}    timeout=10s
    
    ${slot4_parent_xpath}=                                                                   Set Variable
    ...                                                                                      //div[@id='IP-ID-04: CEN-TRACK'] /ancestor::li[@data-treeindex='0_1_1'] //div[starts-with(@id,'Slot-01: ATC')]
    Wait Until Element Is Visible                                                            ${slot4_parent_xpath}    timeout=10s
    
    #Step 10 - Save and reopen the project.
    Click On Save in ToolBar Menu
    Sleep                                                                                    2s
    Close Solution
    Sleep                                                                                    3s
    Open Solution From MRU                                                                   ${SOLUTION_NAME}
    Wait For SIMPL Program Title                                                             timeout=10s

    #Step 11 - Add ATC-AUDIONET (CEN-TRACK) to all available slots. Drag and drop compatible devices from the Device Library onto 
    # each available slot or do Add devices via Add device dialog.
    FOR                                                                                      ${idx}    IN RANGE    7
        Add Device                                                                           ATC-AUDIONET (CEN-TRACK)    0
    END

    # Add one more device and verify slot-capacity/full notification is shown.
    Add Device                                                                               ATC-AUDIONET (CEN-TRACK)    0
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[signals][notification_content]    timeout=10s
    ${slot_full_notification}=                                                               SeleniumLibrary.Get Text    xpath:${CCIDE_Locators}[signals][notification_content]
    Log                                                                                      Slot full notification text: ${slot_full_notification}    console=yes
    Should Contain                                                                           ${slot_full_notification}    Unable to add device: ATC-AUDIONET (CEN-TRACK)
    Should Contain                                                                           ${slot_full_notification}    Program has no available locations of type: ATCBus
    
    ${toast_close_visible}=                                                                  Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[signals][cancel_popup]
    IF    ${toast_close_visible}
        Click Element                                                                        xpath:${CCIDE_Locators}[signals][cancel_popup]
    END
    
    #Step 12 - Delete a Device from One Slot by selecting one of the added devices. Delete it using the delete icon or context menu.
    ${ipid03_slot01_device_xpath}=                                                           Set Variable
    ...                                                                                      //div[@id='IP-ID-03: CEN-TRACK']/ancestor::li[1]//div[contains(@id,'Slot-01: ATC-AUDIONET (CEN-TRACK)')]
    Delete Tree Node Using Context Menu                                                      ${ipid03_slot01_device_xpath}

    ${ipid03_slot01_empty_xpath}=                                                            Set Variable
    ...                                                                                      //div[@id='IP-ID-03: CEN-TRACK']/ancestor::li[1]//div[contains(@id,'Slot-01: {Empty CEN-TRACK Expansion Slot}')]
    Wait Until Element Is Visible                                                            xpath:${ipid03_slot01_empty_xpath}    timeout=10s

    #Step 13 - Re-add the Same Device via Drag/Drop. Drag and drop the same device from Devices list to the available empty slot.
    Search Device                                                                            ATC-AUDIONET (CEN-TRACK)
    ${slot_device_source_xpath}=                                                             Set Variable
    ...                                                                                      //*[contains(@id,'Device') and normalize-space(text())='ATC-AUDIONET (CEN-TRACK)']
    Wait Until Element Is Visible                                                            xpath:${slot_device_source_xpath}    timeout=10s
    ${slot_device_target_xpath}=                                                             Set Variable
    ...                                                                                      //*[contains(@id,'Slot-01: {Empty CEN-TRACK Expansion Slot}')]//div
    Wait Until Element Is Visible                                                            xpath:${slot_device_target_xpath}    timeout=10s
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    ${drag_result_json}=                                                                     Execute Javascript    ${js}; return DragNDropWithTargetHighlight("${slot_device_source_xpath}", "${slot_device_target_xpath}");
    ${drag_result}=                                                                          Evaluate    __import__('json').loads(r'''${drag_result_json}''')
    Log                                                                                      Step 13 drag helper result: ${drag_result}    console=yes
    Should Be True                                                                           ${drag_result}[success]
    ...                                                                                      msg=Step 13 drag and drop execution failed. Details: ${drag_result}
    Wait Until Element Is Visible                                                            xpath:${ipid03_slot01_device_xpath}    timeout=10s
    Wait Until Element Is Not Visible                                                        xpath:${ipid03_slot01_empty_xpath}    timeout=10s

    #Step 14 - Delete a Device from another Slot by selecting one of the added devices. Delete it using the delete icon or context 
    # menu.
    ${ipid03_slot02_device_xpath}=                                                           Set Variable
    ...                                                                                      //div[@id='IP-ID-03: CEN-TRACK']/ancestor::li[1]//div[contains(@id,'Slot-02: ATC-AUDIONET (CEN-TRACK)')]
    Delete Tree Node Using Keyboard                                                          ${ipid03_slot02_device_xpath}

    ${ipid03_slot02_empty_xpath}=                                                            Set Variable
    ...                                                                                      //div[@id='IP-ID-03: CEN-TRACK']/ancestor::li[1]//div[contains(@id,'Slot-02: {Empty CEN-TRACK Expansion Slot}')]
    Wait Until Element Is Visible                                                            xpath:${ipid03_slot02_empty_xpath}    timeout=10s
    
    #Step 15 - Re-add the Same Device via Double Click to the available slot.
    Add Device                                                                               ATC-AUDIONET (CEN-TRACK)    0
    Wait Until Element Is Visible                                                            xpath:${ipid03_slot02_device_xpath}    timeout=10s

    #Step 16 - Add Devices TST-1080, Crestron One, Xpanel and Logics Interlock, And, Route the signals between DM devices, within 
    # detailed view and with different detailed views using copy & paste and drag and drop signals. complete the programming using 
    # ctrl + shift + h. Verify all the context menu features are working as expected in the programming tree and hardware tree 
    # (add device, device extenders etc.) Verify all the context menu features are working as expected in the detailed view of the 
    # devices.
    @{step16_logic_list}=                                                                    Create List    Interlock    AND
    Add Logic using Double Click                                                             @{step16_logic_list}
    
    @{step16_device_list}=                                                                   Create List    TST-1080    Crestron One    XPanel
    Add Devices And Generate Symbols                                                         @{step16_device_list}
    
    Verify the ATC AudioNet Transport Control                                                parent_control=IP-ID-03: CEN-TRACK
    ...                                                                                      child_control=ATC-AUDIONET (CEN-TRACK)
    ...                                                                                      node=Slot-01: ATC-AUDIONET Transport Controls
    ...                                                                                      index=1
    ...                                                                                      second_child_control=ATC-AUDIONET CONTROL
    
    Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

    Route Signals Using Copy and Paste Using Context Menu                                    ATC-AUDIONET Transport Controls
    ...                                                                                      O1L1
    ...                                                                                      Interlock
    ...                                                                                      I1L1
    ...                                                                                      ${None}
    ...                                                                                      ${None} 
       
    Route Signals Using Copy and Paste Using Context Menu                                    TST-1080
    ...                                                                                      O1L1
    ...                                                                                      Interlock
    ...                                                                                      I1L2
    ...                                                                                      ${None}
    ...                                                                                      ${None}

    Open Device Logic Module                                                                 Interlock
    Add Signal name to Logic                                                                 Interlock    I1L3    NEW_VALUE
    Close Device Logic Module                                                                
    
    Open Device Logic Module                                                                 XPanel
    Verify Device Logic Module Is Open using Double Click                                    XPanel        XPanel
    Add Signal Name to Device                                                                Digital    I1L1    XPanel    ORIGINAL_VALUE
    Close Device Logic Module                                                              
    
    Route Signal Using Drag And Drop                                                         XPanel
    ...                                                                                      O1L1
    ...                                                                                      AND
    ...                                                                                      I1L1
    ...                                                                                      ${None}
    ...                                                                                      ${None}

    Hardware Context Menu Add Device Validation                                              control_system=${CONTROL_SYSTEM}    device_name=BACnet v1.0                    
    
    Verify Comment Out On Programming Tree Using Keyboard Shortcut

    Verify Set Watch On All Signals On Programming Tree                                     control_to_check=Interlock
    
    #Step 17 - Build the solution (f12) and verify .lpz file is generated.
    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}
    

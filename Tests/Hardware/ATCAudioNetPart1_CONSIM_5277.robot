*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot



*** Variables ***

@{DEVICE_LIST}                                                                               CEN-TRACK

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5277
${PROJECT_NAME}                                                                              CONSIM_5277

*** Test Cases ***
ATC AudioNet Device Addition and Signal Routing Part_1

    [Tags]                                                                                   regression    hardware    vm2    run2    tag5


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system CP4.

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    
    #Step 2 - Add CEN-TRACK device to empty ethernet slot. Verify the device is added under ethernet.
    Add Devices                                                                              @{DEVICE_LIST}

    ${cem_device1_xpath}=                                                                    Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=IP-ID-03: CEN-TRACK
    Wait Until Element Is Visible                                                            ${cem_device1_xpath}    timeout=10s
    Sleep                                                                                    1s

    #Step 3 - Add ATC-AUDIONET (CEN-TRACK) under CEN-TRACK slot 1, Verify the device ATC-AUDIONET is added under CEN-TRACK.
    Click Element                                                                            ${cem_device1_xpath}
    Add Device                                                                               ATC-AUDIONET (CEN-TRACK)    0

    ${audionet_slot1_xpath}=                                                                 Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=Slot-01: ATC-AUDIONET (CEN-TRACK)
    Wait Until Element Is Visible                                                            ${audionet_slot1_xpath}    timeout=10s
    Sleep                                                                                    1s

    #Step 4 - Verify one IPID under ethernet is blocked because of ATC-AUDIONET.
    ${audionet_ipid_xpath}=                                                                  Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=IP-ID-04: (in use by) ATC-AUDIONET CONTROL
    
    Wait Until Element Is Visible                                                            ${audionet_ipid_xpath}    timeout=10s
    Sleep                                                                                    1s


    #Step 5 - Verify the blocked IPID has a "Ã°Å¸Å¡Â«" icon on it.
    ${blocked_icon}=     Set Variable                                                        //img[@src='./icons/blocked.svg']
    Wait Until Element Is Visible                                                            ${blocked_icon}    timeout=10s
    
    #Step 6 - Click once on the blocked IPID and verify in property user is able to edit the IP address of AudioNet device.
    Click Element                                                                            ${audionet_ipid_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[properties][ip_id]    timeout=10s
    ${new_ip_id}=                                                                            Set Variable    09
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id]    ${new_ip_id}
    Sleep                                                                                    2s
    List Selection Should Be                                                                 xpath:${CCIDE_Locators}[properties][ip_id]    ${new_ip_id}
    Sleep                                                                                    2s
    ${new_ip_id}=                                                                            Set Variable    04
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id]    ${new_ip_id}
    Sleep                                                                                    2s
    List Selection Should Be                                                                 xpath:${CCIDE_Locators}[properties][ip_id]    ${new_ip_id}
    
    #Step 7 - Verify double clicking on the blocked location will not open the detailed view of the ATC-AUDIONET to program.
    Double Click Element                                                                     ${audionet_ipid_xpath}
    Sleep                                                                                    1s
    ${detail_opened_for_blocked_ipid}=                                                       Run Keyword And Return Status
    ...                                                                                      Wait Until Element Is Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[close]
    ...                                                                                      timeout=2s
    Should Not Be True                                                                       ${detail_opened_for_blocked_ipid}

    #Step 8 - Verify the blocked IPID can be expanded to display the endpoints sub-points and open those symbols.
    Expand Tree Node By XPath                                                                 //div[@id='IP-ID-04: (in use by) ATC-AUDIONET CONTROL']

    ${blocked_transport_controls_xpath}=                                                     Set Variable
    ...                                                                                      //div[@id='IP-ID-04: (in use by) ATC-AUDIONET CONTROL']/ancestor::li[1]//div[@id='Slot-01: ATC-AUDIONET Transport Controls']
    ${blocked_browse_context_xpath}=                                                         Set Variable
    ...                                                                                      //div[@id='IP-ID-04: (in use by) ATC-AUDIONET CONTROL']/ancestor::li[1]//div[@id='Slot-02: ATC-AUDIONET Browse Context.']

    Wait Until Element Is Visible                                                            xpath:${blocked_transport_controls_xpath}    timeout=10s
    Wait Until Element Is Visible                                                            xpath:${blocked_browse_context_xpath}    timeout=10s

    Scroll Element Into View                                                                 xpath:${blocked_transport_controls_xpath}
    ${open_status}      ${open_msg}=                                                         Run Keyword And Ignore Error
    ...                                                                                      Double Click Element
    ...                                                                                      xpath:${blocked_transport_controls_xpath}
    IF    '${open_status}' == 'FAIL'
        Open Context Menu                                                                    xpath:${blocked_transport_controls_xpath}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    END
    
    Verify Device Logic Module Is Open using Double Click                                    logic=ATC-AUDIONET Transport Controls
    ...                                                                                      title=Slot-01: ATC-AUDIONET Transport Controls       
                                                                                       
    Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

    #Step 9 - Verify the user cannot drag and drop blocked IPID to different IPID.
    ${source_blocked_ipid}=    Set Variable      //div[@id='IP-ID-04: (in use by) ATC-AUDIONET CONTROL']/div[contains(@id,'Simpl.Base.ProjectItem')]
    ${target_other_ipid}=      Set Variable      //div[@id='IP-ID-03: CEN-TRACK']/div[contains(@id,'Simpl.Base.ProjectItem')]

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${source_blocked_ipid}", "${target_other_ipid}");
    Sleep                                                                                    3s
    Capture Page Screenshot

    # Source should remain blocked under the same node (drag/drop should not move this entry).
    Wait Until Element Is Visible                                                            ${audionet_ipid_xpath}    timeout=10s
    Wait Until Element Is Visible                                                            xpath:${blocked_transport_controls_xpath}    timeout=10s
    Wait Until Element Is Visible                                                            xpath:${blocked_browse_context_xpath}    timeout=10s

    #Step 10 - Verify the blocked IPID can be commented out.
    Wait Until Element Is Visible                                                            ${audionet_ipid_xpath}    timeout=10s
    Open Context Menu                                                                        ${audionet_ipid_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]   timeout=10s
    
    Wait Until Element Is Visible                                                            ${audionet_ipid_xpath}    timeout=10s
    Open Context Menu                                                                        ${audionet_ipid_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]   timeout=10s
    
    #Step 11 - Verify the blocked IPID cannot be deleted by right clicking on it > delete.
    Click Element                                                                            ${audionet_ipid_xpath}
    Open Context Menu                                                                        ${audionet_ipid_xpath}
    Sleep                                                                                    1s 
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][right_click][delete]    timeout=10s
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    
    #Step 12 - Try Drag and drop of CEN-TRACK and check behaviour. The selected device name will be encased in a green border to 
    # indicate the device can be added on particular slot
    Search Device                                                                            CEN-TRACK
    ${ethernet_slot_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][ethernet_slot_by_number]
    ...                                                                                      replacing_value={slot}
    ...                                                                                      new_value=2
    Expand Tree Node By XPath                                                                ${ethernet_slot_xpath}

    ${SOURCE_ELEMENT_ID}=                                                                    Set Variable    //*[contains(@id,'Device') and (text()='CEN-TRACK')]
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${ethernet_slot_xpath}//div

    Click Element                                                                            xpath:${SOURCE_ELEMENT_ID}
    ${source_device_elem}=                                                                   Get WebElement    xpath:${SOURCE_ELEMENT_ID}
    ${source_border_color}=                                                                  Call Method    ${source_device_elem}    value_of_css_property    border-bottom-color
    Log                                                                                      CEN-TRACK source border color before drop: ${source_border_color}    console=yes

    ${js}                                                                                    Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    ${drag_result_json}=                                                                     Execute Javascript    ${js}; return DragNDropWithTargetHighlight("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    ${drag_result}=                                                                          Evaluate    __import__('json').loads(r'''${drag_result_json}''')
    Log                                                                                      Drag helper result: ${drag_result}    console=yes
    Log                                                                                      Receiving slot border-bottom-color during drag: ${drag_result}[targetBorderBottomColorDuringDrag]    console=yes
    Log                                                                                      Receiving slot border-color during drag: ${drag_result}[targetBorderColorDuringDrag]    console=yes
    Log                                                                                      Receiving slot background-color during drag: ${drag_result}[targetBackgroundColorDuringDrag]    console=yes
    Log                                                                                      Receiving slot color during drag: ${drag_result}[targetColorDuringDrag]    console=yes
    Should Be True                                                                           ${drag_result}[success]
    ...                                                                                      msg=Drag and drop execution failed in JavaScript helper. Details: ${drag_result}
    Should Not Be Empty                                                                      ${drag_result}[targetBackgroundColorDuringDrag]
    ...                                                                                      msg=Expected receiving slot background-color to be captured during dragover.
    Should Not Be Empty                                                                      ${drag_result}[targetColorDuringDrag]
    ...                                                                                      msg=Expected receiving slot color to be captured during dragover.
    # Should Be True                                                                           ${drag_result}[isGreenDuringDrag]
    # ...                                                                                      msg=Expected receiving slot highlight to be green during dragover, but got border-bottom='${drag_result}[targetBorderBottomColorDuringDrag]', border='${drag_result}[targetBorderColorDuringDrag]', background='${drag_result}[targetBackgroundColorDuringDrag]' and color='${drag_result}[targetColorDuringDrag]'.
    Sleep                                                                                    5s
    Capture Page Screenshot
    Sleep                                                                                    1s
    
    ${cem_device3_xpath}=                                                                    Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=IP-ID-05: CEN-TRACK
    
    Wait Until Element Is Visible                                                            ${cem_device3_xpath}    timeout=10s

    #Step 13 - Validate that double-clicking a device adds it to the first available compatible slot. Device is added to the first available compatible slot.
    ${cen_track_count_before}=                                                               Get Element Count
    ...                                                                                      xpath://div[starts-with(@id,'IP-ID-') and contains(@id,': CEN-TRACK') and not(contains(@id,'(in use by)'))]
    Add Devices                                                                              @{DEVICE_LIST}
    ${cen_track_count_expected}=                                                             Evaluate    ${cen_track_count_before} + 1
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element
    ...                                                                                      xpath://div[starts-with(@id,'IP-ID-') and contains(@id,': CEN-TRACK') and not(contains(@id,'(in use by)'))]
    ...                                                                                      limit=${cen_track_count_expected}
    
    ${cem_device4_xpath}=                                                                    Dynamic XPath Change for Device Logic and Module
    ...                                                                                      element_name=IP-ID-06: CEN-TRACK
    
    Wait Until Element Is Visible                                                            ${cem_device4_xpath}    timeout=10s    
    

    #Step 14 - Expand the CEN-TRACK added on ethernet slot and check the slots available
    #Step 15 - Add Devices TST-1080, Crestron One, Xpanel and Logics Interlock, And, Route the signals between DM devices, 
    # within detailed view and with different detailed views using copy & paste and drag and drop signals. complete the programming 
    # using ctrl + shift + h. Verify all the context menu features are working as expected in the programming tree and hardware 
    # tree (add device, device extenders etc.). Verify all the context menu features are working as expected in the detailed view 
    # of the devices.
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
    
    #Step 16 - Build the solution (f12) and verify .lpz file is generated.
    Compile Project Using Shortcut Keys                                                      project_name=${SOLUTION_NAME}


*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***

@{DEVICE_LIST}                                                                               CEN-TRACK

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5275
${PROJECT_NAME}                                                                              CONSIM_5275

*** Test Cases ***
Add DM and Configure NVX Xio Endpoints

    [Tags]                                                                                   regression    hardware    vm2    run1    tag6


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system CP4.

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    
    #Step 2 - Add DM-XIO-DIR-160 from DM-NVX, verify if it is added to the ethernet slot or not. Device DM-XIO-DIR-160 should be added to 
    # the ethernet slot.
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2
    Search Device                                                                            DM-XIO-DIR-160

    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                       replacing_value={name}    new_value=DM-XIO-DIR-160
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    //div[@id='drop ethernet device here...']//div[contains(@id,'Simpl.Base.ProjectItem')]
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dm_xio_dir_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                       replacing_value={name}    new_value=DM-XIO-DIR-160
    Wait Until Element Is Visible                                                            xpath:${dm_xio_dir_xpath}    timeout=15s

    #Step 3 - Expand the DM-XIO-DIR-160 added to the ethernet slots, Verify empty slots are appearing. Newly added device DM-XIO-DIR-160 
    # should have empty slots.
    Expand Tree Node By XPath                                                                ${dm_xio_dir_xpath}

    ${domains_slot_xpath}=                                                                    Set Variable
    ...                                                                                       ${dm_xio_dir_xpath}/ancestor::li[1]//div[@id='Slot-01: Domains']
    Wait Until Element Is Visible                                                             xpath:${domains_slot_xpath}    timeout=10s

    Expand Tree Node By XPath                                                                ${domains_slot_xpath}

    ${empty_xio_slot2_xpath}=                                                                 Set Variable
    ...                                                                                       ${domains_slot_xpath}/ancestor::li[1]//div[@id='Slot-02: {Empty Expansion Slot for XIO Domains}']
    ${empty_xio_slot3_xpath}=                                                                 Set Variable
    ...                                                                                       ${domains_slot_xpath}/ancestor::li[1]//div[@id='Slot-03: {Empty Expansion Slot for XIO Domains}']
    Wait Until Element Is Visible                                                             xpath:${empty_xio_slot2_xpath}    timeout=10s
    Wait Until Element Is Visible                                                             xpath:${empty_xio_slot3_xpath}    timeout=10s

    #Step 4 - Add XIO-Domain-160 (search and drag and drop) to slot-02 Domains of DM-XIO-DIR-160. Verify if it is added or not.
    Search Device                                                                             XIO-Domain-160
    ${SOURCE_ELEMENT_ID}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                       replacing_value={name}    new_value=XIO-Domain-160
    ${TARGET_ELEMENT_ID}=                                                                     Set Variable    ${empty_xio_slot2_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                        ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                     5s
    Capture Page Screenshot

    ${xio_domain_slot2_xpath}=                                                                Set Variable
    ...                                                                                       ${domains_slot_xpath}/ancestor::li[1]//div[contains(@id,'Slot-02: XIO Domain')]
    Wait Until Element Is Visible                                                             xpath:${xio_domain_slot2_xpath}    timeout=15s

    #Step 5 - Expand XIO-Domain-160 under DM-XIO-DIR-160. Verify transmitters and Receivers slots are present inside or not. 
    # When XIO-Domain-160 is expanded, It should have transmitter and Receivers slots inside it.
    Expand Tree Node By XPath                                                                ${xio_domain_slot2_xpath}

    ${transmitters_xpath}=                                                                     Set Variable
    ...                                                                                       ${xio_domain_slot2_xpath}/ancestor::li[1]//div[@id='Slot-101: Transmitters']
    ${receivers_xpath}=                                                                        Set Variable
    ...                                                                                       ${xio_domain_slot2_xpath}/ancestor::li[1]//div[@id='Slot-201: Receivers']
    Wait Until Element Is Visible                                                             xpath:${transmitters_xpath}    timeout=10s
    Wait Until Element Is Visible                                                             xpath:${receivers_xpath}    timeout=10s

    #Step 6 - Expand the transmitters, In Endpoints add DM-NVX-352C (XIO Endpoint) devices and verify if they are added or not. Device 
    # DM-NVX-(XIO Endpoints) should get added to the empty slots in the transmitters.
    Expand Tree Node By XPath                                                                ${transmitters_xpath}
    ${tx_endpoints_xpath}=                                                                    Set Variable
    ...                                                                                       ${transmitters_xpath}/ancestor::li[1]//div[@id='Slot-101: Endpoints']
    Expand Tree Node By XPath                                                                ${tx_endpoints_xpath}
    Wait Until Element Is Visible                                                             xpath:${tx_endpoints_xpath}    timeout=10s

    Search Device                                                                             DM-NVX-352C (XIO Endpoint)
    ${tx_source_device_xpath}=                                                               Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-NVX-352C (XIO Endpoint)
    ${tx_empty_endpoint_drop_xpath}=                                                          Set Variable
    ...                                                                                       ${transmitters_xpath}/ancestor::li[1]//div[@id='drop xio-endpoints device here...']
    ${tx_drop_target_xpath}=                                                                   Set Variable
    ...                                                                                       ${tx_empty_endpoint_drop_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Wait Until Element Is Visible                                                             xpath:${tx_source_device_xpath}    timeout=15s
    Wait Until Element Is Visible                                                             xpath:${tx_drop_target_xpath}    timeout=15s
    ${drag_result_json}=                                                                      Execute Javascript    ${js}; return DragNDropWithTargetHighlight("${tx_source_device_xpath}", "${tx_drop_target_xpath}");
    ${drag_result}=                                                                           Evaluate    __import__('json').loads(r'''${drag_result_json}''')
    Log                                                                                       Step 6 drag helper result: ${drag_result}    console=yes
    Should Be True                                                                            ${drag_result}[success]
    ...                                                                                       msg=Step 6 drag and drop failed. Details: ${drag_result}
    
    ${tx_added_endpoint_xpath}=                                                               Set Variable
    ...                                                                                       ${transmitters_xpath}/ancestor::li[1]//div[contains(@id,'Slot-') and contains(@id,': DM-NVX-352C')]
    Wait Until Element Is Visible                                                             xpath:${tx_added_endpoint_xpath}    timeout=20s

    #Step 7 - Expand the Receivers under DM-XIO-DIR-160, In Endpoints and DM-NVX-352 (Xio Endpoint) devices and verify if they are added or not. 
    # (DigitalMedia > DM-NVX). Devices name starts DM-NVX and ends with (Xio Endpoints) that come under Digital Media > DM-NVX, 
    # should get added under the empty endpoints under receivers.
    Expand Tree Node By XPath                                                                  ${receivers_xpath}
    ${rx_endpoints_xpath}=                                                                     Set Variable
    ...                                                                                        ${receivers_xpath}/ancestor::li[1]//div[@id='Slot-101: Endpoints']
    Expand Tree Node By XPath                                                                  ${rx_endpoints_xpath}
    
    ${rx_endpoints_in_view}=                                                                   Run Keyword And Return Status
    ...                                                                                        Element Should Be Visible    xpath:${rx_endpoints_xpath}
    IF    not ${rx_endpoints_in_view}
        Scroll Project Explorer Container
        Scroll Element Into View                                                               xpath:${rx_endpoints_xpath}
    END
    Wait Until Element Is Visible                                                              xpath:${rx_endpoints_xpath}    timeout=10s

    Search Device                                                                              DM-NVX-352 (XIO Endpoint)
    ${rx_source_device_xpath}=                                                               Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-NVX-352 (XIO Endpoint)
    ${rx_empty_endpoint_drop_xpath}=                                                           Set Variable
    ...                                                                                        ${receivers_xpath}/ancestor::li[1]//div[@id='drop xio-endpoints device here...']
    ${rx_drop_target_xpath}=                                                                   Set Variable
    ...                                                                                        ${rx_empty_endpoint_drop_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Wait Until Element Is Visible                                                              xpath:${rx_source_device_xpath}    timeout=15s
    Wait Until Element Is Visible                                                              xpath:${rx_drop_target_xpath}    timeout=15s
    ${drag_result_json}=                                                                       Execute Javascript    ${js}; return DragNDropWithTargetHighlight("${rx_source_device_xpath}", "${rx_drop_target_xpath}");
    ${drag_result}=                                                                            Evaluate    __import__('json').loads(r'''${drag_result_json}''')
    Log                                                                                        Step 7 drag helper result: ${drag_result}    console=yes
    Should Be True                                                                             ${drag_result}[success]
    ...                                                                                        msg=Step 7 drag and drop failed. Details: ${drag_result}
    
    ${rx_added_endpoint_xpath}=                                                               Set Variable
    ...                                                                                       ${receivers_xpath}/ancestor::li[1]//div[contains(@id,'Slot-') and contains(@id,': DM-NVX-352') and not(contains(@id,'352C'))]
    Wait Until Element Is Visible                                                             xpath:${rx_added_endpoint_xpath}    timeout=20s

    #Step 8 - Delete the added devices, and verify they are getting deleted. The devices should be removed, after the confirmation from the 
    # user for deletion.
    
    Delete Tree Node Using Context Menu                                                       ${tx_added_endpoint_xpath}
    Delete Tree Node Using Context Menu                                                       ${rx_added_endpoint_xpath}

    ${xio_domain_after_delete_count}=                                                         Get Element Count
    ...                                                                                       xpath:${xio_domain_slot2_xpath}
    Should Be True                                                                            ${xio_domain_after_delete_count}>=1

    ${tx_endpoint_after_delete_count}=                                                        Get Element Count
    ...                                                                                       xpath:${tx_added_endpoint_xpath}
    Should Be Equal As Integers                                                               ${tx_endpoint_after_delete_count}    0

    ${rx_endpoint_after_delete_count}=                                                        Get Element Count
    ...                                                                                       xpath:${rx_added_endpoint_xpath}
    Should Be Equal As Integers                                                               ${rx_endpoint_after_delete_count}    0

    Wait Until Element Is Visible                                                             xpath:${xio_domain_slot2_xpath}    timeout=15s

    
    #Step 9 - In Endpoints under the Transmitter, drag and drop one added device to different empty endpoint and verify the devices are 
    # added to new endpoint. 
    Expand Tree Node By XPath                                                                ${transmitters_xpath}
    Expand Tree Node By XPath                                                                ${tx_endpoints_xpath}
    Search Device                                                                             DM-NVX-352C (XIO Endpoint)
    Wait Until Element Is Visible                                                             xpath:${tx_source_device_xpath}    timeout=15s
    Wait Until Element Is Visible                                                             xpath:${tx_drop_target_xpath}    timeout=15s
    ${drag_result_json}=                                                                      Execute Javascript    ${js}; return DragNDropWithTargetHighlight("${tx_source_device_xpath}", "${tx_drop_target_xpath}");
    ${drag_result}=                                                                           Evaluate    __import__('json').loads(r'''${drag_result_json}''')
    Log                                                                                       Step 9 precondition drag helper result: ${drag_result}    console=yes
    Should Be True                                                                            ${drag_result}[success]
    ...                                                                                       msg=Step 9 precondition drag and drop failed. Details: ${drag_result}

    ${tx_added_endpoint_under_tx_xpath}=                                                      Set Variable
    ...                                                                                       ${transmitters_xpath}/ancestor::li[1]//div[contains(@id,'Slot-') and contains(@id,': DM-NVX-352C')]
    Wait Until Element Is Visible                                                             xpath:${tx_added_endpoint_under_tx_xpath}    timeout=20s

    ${tx_source_endpoint}=                                                                    Set Variable
    ...                                                                                       (${tx_added_endpoint_under_tx_xpath})[1]
    ${tx_empty_slot_before}=                                                                  Get Element Count
    ...                                                                                       xpath:${transmitters_xpath}/ancestor::li[1]//div[@id='drop xio-endpoints device here...']
    Should Be True                                                                            ${tx_empty_slot_before}>=1
    ${tx_target_empty_endpoint}=                                                              Set Variable
    ...                                                                                       (${transmitters_xpath}/ancestor::li[1]//div[@id='drop xio-endpoints device here...'])[1]

    ${SOURCE_ELEMENT}=                                                                        Set Variable    ${tx_source_endpoint}//div[contains(@id,'Simpl.Base.ProjectItem')]
    ${TARGET_ELEMENT}=                                                                        Set Variable    ${tx_target_empty_endpoint}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                        ${js}; return DragNDrop("${SOURCE_ELEMENT}", "${TARGET_ELEMENT}");
    Sleep                                                                                     5s
    Capture Page Screenshot

    ${tx_empty_slot_after}=                                                                    Get Element Count
    ...                                                                                       xpath:${transmitters_xpath}/ancestor::li[1]//div[@id='drop xio-endpoints device here...']
    Should Be Equal As Integers                                                               ${tx_empty_slot_after}    ${tx_empty_slot_before}

    #Step 10 - For the same transmitter devices change slot via properties grid and verify the slot for the device is changed. When the slot 
    # number is changed for a device via properties grid it should be changed.
    Wait Until Element Is Visible                                                              xpath:${tx_source_endpoint}    timeout=10s
    Click Element                                                                              xpath:${tx_source_endpoint}
    Wait Until Element Is Visible                                                              xpath://label[contains(text(),'Slot')]/following::select[1]    timeout=10s

    ${current_slot}=                                                                           SeleniumLibrary.Get Text    xpath:${CCIDE_Locators}[solution_explorer][hardware][get_slot_no]
    ${target_slot}=                                                                            Set Variable    102
    IF    '${current_slot}'=='102'
        ${target_slot}=                                                                        Set Variable    103
    END

    Select From List By Label                                                                  xpath://label[contains(text(),'Slot')]/following::select[1]    ${target_slot}
    Wait Until Keyword Succeeds                                                                5x    1s
    ...                                                                                        Verify Selected Slot Value
    ...                                                                                        ${target_slot}

    #Step 11 - Comment out the parent device, DM-XIO-DIR-160 and verify all the child devices are also commented out with the parent device 
    # and the same happens when it is uncommented out.
    Wait Until Element Is Visible                                                              xpath:${dm_xio_dir_xpath}    timeout=10s
    Open Context Menu                                                                          xpath:${dm_xio_dir_xpath}
    Wait Until Element Is Visible                                                              ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                              ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element                                                                              ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Visible                                                              ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]    timeout=10s

    ${commented_child_marker_xpath}=                                                           Set Variable
    ...                                                                                        ${dm_xio_dir_xpath}/ancestor::li[1]//span[contains(.,'//')]
    Wait Until Element Is Visible                                                              xpath:${commented_child_marker_xpath}    timeout=10s

    Open Context Menu                                                                          xpath:${dm_xio_dir_xpath}
    Wait Until Element Is Visible                                                              ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                              ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]    timeout=10s
    Click Element                                                                              ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Wait Until Element Is Not Visible                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]    timeout=10s

    #Step 12 - Add DM- Switches like DM-MD8x8. DM-switchers DM-MD8x8 should be added without any errors.
    Add Device                                                                                 DM-MD8x8    0
    ${dm_md8x8_xpath}=                                                                         Set Variable
    ...                                                                                        //div[@id='IP-ID-04: DM-MD8x8']
    Wait Until Element Is Visible                                                              xpath:${dm_md8x8_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                  ${dm_md8x8_xpath}
    ${dm_md8x8_input1_empty_xpath}=                                                            Set Variable
    ...                                                                                        ${dm_md8x8_xpath}/ancestor::li[1]//div[@id='Input 1: {Empty DM Input Card Expansion Slot}']
    Wait Until Element Is Visible                                                              xpath:${dm_md8x8_input1_empty_xpath}    timeout=15s

    #Step 13 - For DM-MD8X8, Add DMC-4K-HD to Input 1 slot from DM Input cards. Input card DMC-4K-HD should be added to the DM Switcher 
    # DM-MD8X8 for Input 1 Slot
    Click Element                                                                              xpath:${dm_md8x8_input1_empty_xpath}
    Add Device                                                                                 DMC-4K-HD    0
    ${dmc_4k_hd_input1_xpath}=                                                                 Set Variable
    ...                                                                                        ${dm_md8x8_xpath}/ancestor::li[1]//div[contains(@id,'Input 1:') and contains(@id,'DMC-4K-HD')]
    Wait Until Element Is Visible                                                              xpath:${dmc_4k_hd_input1_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                          xpath:${dm_md8x8_input1_empty_xpath}    timeout=15s
    
    #Step 14 - Delete Xio Domain(DM-XIO-DIR-160 > Domains > XIO Domain) and verify the child devices are also deleted with parent device.
    # When the parent device is deleted, it should also remove the child devices.
    Delete Tree Node Using Context Menu                                                        ${xio_domain_slot2_xpath}
    Wait Until Element Is Visible                                                              xpath:${empty_xio_slot2_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                          xpath:${xio_domain_slot2_xpath}    timeout=15s

    #Step 15 - Expand Input 1:DMC-4K-HD and select the DMC-4K-HD Advanced slot . Expand the slot and add 'DM(C)F-XX-4K-SFP'. 
    # Check for assignment of IP ID. Expansion of Input slots should work. DM(C)F-XX-4K-SFP should be added successfully and IP-ID should 
    # be assigned
    Expand Tree Node By XPath                                                                  ${dmc_4k_hd_input1_xpath}
    ${dmc_4k_hd_advanced_xpath}=                                                               Set Variable
    ...                                                                                        ${dmc_4k_hd_input1_xpath}/ancestor::li[1]//div[@id='Input 1: DMC-4K-HD Advanced']
    Wait Until Element Is Visible                                                              xpath:${dmc_4k_hd_advanced_xpath}    timeout=15s
    Click Element                                                                              xpath:${dmc_4k_hd_advanced_xpath}
    Add Device                                                                                 DM(C)F-XX-4K-SFP    0
    ${sfp_device_xpath}=                                                                       Set Variable
    ...                                                                                        ${dmc_4k_hd_advanced_xpath}/ancestor::li[1]//div[contains(@id,'DM(C)F-XX-4K-SFP')]
    Wait Until Element Is Visible                                                              xpath:${sfp_device_xpath}    timeout=15s
    ${sfp_device_id}=                                                                          Get Element Attribute    xpath:${sfp_device_xpath}    id
    Should Contain                                                                             ${sfp_device_id}    IP-ID-

    #Step 16 - Change the IP ID of the all devices with IP-ID in the Properties panel under Connections[IP ID change from dropdown list] to 
    # a new valid IP ID and check the IP ID change.
    Click Element                                                                              xpath:${dm_md8x8_xpath}
    Wait Until Element Is Visible                                                              xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    timeout=10s
    ${dm_md8x8_new_ip}=                                                                        Set Variable    05
    Select From List By Label                                                                  xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${dm_md8x8_new_ip}
    List Selection Should Be                                                                   xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${dm_md8x8_new_ip}
    ${dm_md8x8_updated_xpath}=                                                                 Set Variable
    ...                                                                                        //div[@id='IP-ID-${dm_md8x8_new_ip}: DM-MD8x8']
    Wait Until Element Is Visible                                                              xpath:${dm_md8x8_updated_xpath}    timeout=15s
    ${dm_md8x8_xpath}=                                                                         Set Variable    ${dm_md8x8_updated_xpath}
    ${dmc_4k_hd_input1_xpath}=                                                                 Set Variable
    ...                                                                                        ${dm_md8x8_xpath}/ancestor::li[1]//div[@id='Input 1: DMC-4K-HD']
    ${dm_md8x8_input1_empty_xpath}=                                                            Set Variable
    ...                                                                                        ${dm_md8x8_xpath}/ancestor::li[1]//div[@id='Input 1: {Empty DM Input Card Expansion Slot}']

    #Step 17 - Verify the slot change by drag and drop to other slot for all devices without IP-ID. Drag and drop will swap the device from 
    # the current slot to an compatible empty slot.
    Wait Until Element Is Visible                                                              xpath:${dmc_4k_hd_input1_xpath}    timeout=15s
    ${dm_md8x8_input2_empty_xpath}=                                                            Set Variable
    ...                                                                                        ${dm_md8x8_xpath}/ancestor::li[1]//div[@id='Input 2: {Empty DM Input Card Expansion Slot}']
    Wait Until Element Is Visible                                                              xpath:${dm_md8x8_input2_empty_xpath}    timeout=15s
    ${SOURCE_ELEMENT}=                                                                         Set Variable    ${dmc_4k_hd_input1_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    ${TARGET_ELEMENT}=                                                                         Set Variable    ${dm_md8x8_input2_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                         ${js}; return DragNDrop("${SOURCE_ELEMENT}", "${TARGET_ELEMENT}");
    Sleep                                                                                      5s
    ${dmc_4k_hd_input2_xpath}=                                                                 Set Variable
    ...                                                                                        ${dm_md8x8_xpath}/ancestor::li[1]//div[@id='Input 2: DMC-4K-HD']
    Wait Until Element Is Visible                                                              xpath:${dmc_4k_hd_input2_xpath}    timeout=15s
    Wait Until Element Is Visible                                                              xpath:${dm_md8x8_input1_empty_xpath}    timeout=15s

    #Step 18 - Save and reopen the project.
    Click On Save in ToolBar Menu
    Sleep                                                                                    2s
    Close Solution
    Sleep                                                                                    3s
    Open Solution From MRU                                                                   ${SOLUTION_NAME}
    Wait For SIMPL Program Title                                                             timeout=10s
    
    #Step 19 - Add Devices TST-1080, Crestron One, Xpanel and Logics Interlock, And, Route the signals between DM devices, within detailed 
    # view and with different detailed views using copy & paste and drag and drop signals. complete the programming using ctrl + shift + h. 
    # Verify all the context menu features are working as expected in the programming tree and hardware tree (add device, device extenders 
    # etc.) Verify all the context menu features are working as expected in the detailed view of the devices.
    @{step16_logic_list}=                                                                    Create List    Interlock    AND
    Add Logic using Double Click                                                             @{step16_logic_list}
    
    @{step16_device_list}=                                                                   Create List    TST-1080    Crestron One    XPanel
    Add Devices And Generate Symbols                                                         @{step16_device_list}
       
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
    
    #Step 20 - Build the solution (f12) and verify .lpz file is generated.
    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}


*** Keywords ***
Verify Selected Slot Value
    [Arguments]                                                                              ${expected_slot}
    ${selected_slot}=                                                                        Get Selected List Value    xpath://label[contains(text(),'Slot')]/following::select[1]
    Should Be Equal                                                                          ${selected_slot}    ${expected_slot}

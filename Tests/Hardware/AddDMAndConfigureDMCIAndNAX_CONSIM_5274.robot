*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***

@{DEVICE_LIST}                                                                               DMCI-DMC-4K-C
...                                                                                          DMCI-DMC-4K-C-DSP
...                                                                                          DMCI-DMC-4K-HD
...                                                                                          DMCI-DMC-4K-HD-DSP
...                                                                                          DMCI-DMC-4KZ-C
...                                                                                          DMCI-DMC-4KZ-C-DSP
...                                                                                          DMCI-DMC-4KZ-HD
...                                                                                          DMCI-DMC-4KZ-HD-DSP
...                                                                                          DMCI-DMC-C
...                                                                                          DMCI-DMC-C-DSP

# DM-NAX devices to add to ethernet slots in Step 8 Ã¢â‚¬â€ update names to match device library
@{NAX_DEVICE_LIST}                                                                           DM-NAX-16AIN
...                                                                                          DM-NAX-2XLRI-1G-Commercial
...                                                                                          DM-NAX-2XLRI-1G-Residential
...                                                                                          DM-NAX-4ZSA-50
...                                                                                          DM-NAX-4ZSP
...                                                                                          DM-NAX-8ZSA
...                                                                                          DM-NAX-AMP-X300-Commercial
...                                                                                          DM-NAX-AMP-X300-Residential
...                                                                                          DM-NAX-AUD-IO-Commercial
...                                                                                          DM-NAX-AUD-IO-Residential

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5274
${PROJECT_NAME}                                                                              CONSIM_5274

*** Test Cases ***
Add DM and Configure DMCI and NAX
    [Tags]                                                                                   regression    hardware    vm2    run2    known_failure_2026_09_25    tag2


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system CP4.

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution    
    
    #Step 2 - In Device Library, Digital Media > DMCI > Add first 10 devices to cresnet empty slots and verify if they are getting added or 
    # not. All 10 devices should be added to cresnet empty slots.
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Add Devices                                                                              @{DEVICE_LIST}
    Expand Tree Node By XPath                                                                ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
    FOR    ${device}    IN    @{DEVICE_LIST}
        ${cresnet_device_xpath}=                                                             Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
        ...                                                                                  ${device}
        Wait Until Element Is Visible                                                        xpath:${cresnet_device_xpath}    timeout=15s
    END

    #Step 3 - Add Device DMCI-DMC-STR(Ethernet) by double clicking on it, verify it is getting added to the ethernet empty slot. 
    # DMCI-DMC-STR(Ethernet) should be added to the empty slots under ethernet not cresnet.
    Add Device                                                                               DMCI-DMC-STR (Ethernet)    0
    Toggle Ethernet Slot Expand                                                              slot_num=2
    ${eth_str_xpath}=                                                                        Set Variable    //div[contains(@id,'DMCI-DMC-STR') and starts-with(@id,'IP-ID-')]
    Wait Until Element Is Visible                                                            xpath:${eth_str_xpath}    timeout=15s
    ${eth_str_in_eth_slot}=                                                                  Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]/ancestor::li[1]//div[contains(@id,'DMCI-DMC-STR')]
    Should Be True                                                                           ${eth_str_in_eth_slot}
    ...                                                                                      msg=DMCI-DMC-STR (Ethernet) was not added to the ethernet slot

    #Step 4 - Delete the devices added to the cresnet slot, Verify the devices added to the cresnet are deleted. The devices added should 
    # get deleted from the cresnet slots.
    Expand Tree Node By XPath                                                                ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
    FOR    ${device}    IN    @{DEVICE_LIST}
        ${cresnet_device_xpath}=                                                             Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
        ...                                                                                  ${device}
        ${device_visible}=                                                                   Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    xpath:${cresnet_device_xpath}
        IF    ${device_visible}
            Delete Tree Node Using Context Menu                                              ${cresnet_device_xpath}
        END
    END
    ${remaining_cresnet_count}=                                                              Get Element Count
    ...                                                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]/ancestor::li[1]//div[contains(@id,'ID-') and contains(@id,': DMCI-')]
    Should Be Equal As Integers                                                              ${remaining_cresnet_count}    0

    #Step 5 - Drag and drop the already existing devices in cresnet slots to empty slots. Verify if the device is moved to dropped slot or 
    # not. The device should move to the slot it was dropped.
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    FOR    ${device}    IN    @{DEVICE_LIST}
        Search Device                                                                        ${device}
        ${src_lib_xpath}=                                                                    Set Variable
        ...                                                                                  //*[contains(@id,'Device') and normalize-space(.)='${device}']
        ${cresnet_drop_target}=                                                              Set Variable
        ...                                                                                  (${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]/ancestor::li[1]//div[@id='drop cresnet device here...'])[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
        Wait Until Element Is Visible                                                        xpath:${src_lib_xpath}    timeout=15s
        Wait Until Element Is Visible                                                        xpath:${cresnet_drop_target}    timeout=15s
        Execute Javascript                                                                   ${js}; return DragNDrop("${src_lib_xpath}", "${cresnet_drop_target}");
        Sleep                                                                                5s
        Capture Page Screenshot
        ${added_xpath}=                                                                      Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
        ...                                                                                  ${device}
        Wait Until Element Is Visible                                                        xpath:${added_xpath}    timeout=15s
    END

    #Step 6 - For each device added in cresnet, via properties grid change the IPID and verify if the device is getting the particular 
    # IP-IP that was changed to. IP ID of the device should be changed accordingly when changed via properties grid.
    FOR    ${device}    IN    @{DEVICE_LIST}
        ${cresnet_device_xpath}=                                                             Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
        ...                                                                                  ${device}
        ${in_view}=                                                                          Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    xpath:${cresnet_device_xpath}
        IF    not ${in_view}
            Scroll Element Into View                                                         xpath:${cresnet_device_xpath}
        END
        Click Element                                                                        xpath:${cresnet_device_xpath}
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    timeout=10s
        ${current_ip}=                                                                       Get Selected List Value    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]
        ${ip_options}=                                                                       Get List Items    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]
        ${new_ip}=                                                                           Set Variable    ${ip_options}[0]
        IF    '${current_ip}' == '${ip_options}[0]'
            ${new_ip}=                                                                       Set Variable    ${ip_options}[1]
        END
        Select From List By Label                                                            xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${new_ip}
        # Changing the IP ID moves the device and re-renders the Properties grid.
        Wait Until Keyword Succeeds    5x    1s    List Selection Should Be                      xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${new_ip}
        ${cresnet_device_xpath}=                                                             Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
        ...                                                                                  ${device}
        Wait Until Element Is Visible                                                        xpath:${cresnet_device_xpath}    timeout=15s
    END

    #Step 7 - Drag and drop random DMCI Devices Except for DMCI-DMC-STR(Ethernet) on empty ethernet slots and verify the devices are not 
    # getting added. Select any 3 devices under DMCI to drag and drop. The devices except for DMCI-DMC-STR(Ethernet) should not get added to 
    # empty slots under ethernet.
    @{dmci_cresnet_only_devices}=                                                            Create List    DMCI-DMC-4K-C    DMCI-DMC-4K-HD    DMCI-DMC-4K-C-DSP
    Toggle Ethernet Slot Expand                                                              slot_num=2
    FOR    ${dmci_device}    IN    @{dmci_cresnet_only_devices}
        ${eth_drop_count_before}=                                                            Get Element Count    xpath://div[@id='drop ethernet device here...']
        Search Device                                                                        ${dmci_device}
        ${dmci_src_xpath}=                                                                   Set Variable
        ...                                                                                  //*[contains(@id,'Device') and normalize-space(.)='${dmci_device}']
        ${eth_drop_xpath}=                                                                   Set Variable
        ...                                                                                  //div[@id='drop ethernet device here...']//div[contains(@id,'Simpl.Base.ProjectItem')]
        Wait Until Element Is Visible                                                        xpath:${dmci_src_xpath}    timeout=15s
        Wait Until Element Is Visible                                                        xpath:${eth_drop_xpath}    timeout=15s
        Execute Javascript                                                                   ${js}; return DragNDrop("${dmci_src_xpath}", "${eth_drop_xpath}");
        Sleep                                                                                5s
        Capture Page Screenshot
        ${eth_drop_count_after}=                                                             Get Element Count    xpath://div[@id='drop ethernet device here...']
        Should Be Equal As Integers                                                          ${eth_drop_count_after}    ${eth_drop_count_before}
        ...                                                                                  msg=DMCI cresnet device '${dmci_device}' was incorrectly added to the ethernet slot
    END

    #Step 8 - In Device Library, Digital Media > DM-NAX > Add 10 devices randomly to ethernet empty slots by drag and drop and verify if 
    # they are getting added or not. All 10 devices should be added to ethernet empty slots.
    Toggle Ethernet Slot Expand                                                              slot_num=2
    FOR    ${nax_device}    IN    @{NAX_DEVICE_LIST}
        Search Device                                                                        ${nax_device}
        ${nax_src_xpath}=                                                                    Set Variable
        ...                                                                                  //*[contains(@id,'Device') and normalize-space(.)='${nax_device}']
        ${eth_nax_drop_xpath}=                                                               Set Variable
        ...                                                                                  (//div[@id='drop ethernet device here...'])[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
        Wait Until Element Is Visible                                                        xpath:${nax_src_xpath}    timeout=15s
        Wait Until Element Is Visible                                                        xpath:${eth_nax_drop_xpath}    timeout=15s
        Execute Javascript                                                                   ${js}; return DragNDrop("${nax_src_xpath}", "${eth_nax_drop_xpath}");
        Sleep                                                                                5s
        Capture Page Screenshot
        ${nax_added_xpath}=                                                                  Set Variable
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]/ancestor::li[1]//div[contains(@id,'${nax_device}') and starts-with(@id,'IP-ID-')]
        Wait Until Element Is Visible                                                        xpath:${nax_added_xpath}    timeout=15s
    END

    #Step 9 - Delete the devices added to the ethernet slot, Verify the devices added to the ethernet are deleted.
    FOR    ${nax_device}    IN    @{NAX_DEVICE_LIST}
        ${nax_eth_xpath}=                                                                    Set Variable
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]/ancestor::li[1]//div[contains(@id,'${nax_device}') and starts-with(@id,'IP-ID-')]
        ${nax_visible}=                                                                      Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    xpath:${nax_eth_xpath}
        IF    ${nax_visible}
            Delete Tree Node Using Context Menu                                              ${nax_eth_xpath}
        END
    END
    ${nax_count_after_delete}=                                                               Get Element Count
    ...                                                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]/ancestor::li[1]//div[starts-with(@id,'IP-ID-') and contains(@id,'DM-NAX-')]
    Should Be Equal As Integers                                                              ${nax_count_after_delete}    0
    
    #Step 10 - Click on any device added and in properties grid > IP ID change the number and verify the IP-ID for the device changed 
    # accordingly. The IP-ID should change accordingly when it is changed via properties grid.
    ${in_view}=                                                                              Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible    xpath:${eth_str_xpath}
    IF    not ${in_view}
        Scroll Element Into View                                                             xpath:${eth_str_xpath}
    END
    Click Element                                                                            xpath:${eth_str_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    timeout=10s
    ${current_ip}=                                                                           Get Selected List Value    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]
    ${ip_options}=                                                                           Get List Items    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]
    ${new_ip}=                                                                               Set Variable    ${ip_options}[0]
    IF    '${current_ip}' == '${ip_options}[0]'
        ${new_ip}=                                                                           Set Variable    ${ip_options}[2]
    END
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${new_ip}
    Wait Until Keyword Succeeds    5x    1s    List Selection Should Be                          xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${new_ip}
    Wait Until Element Is Visible                                                            xpath:${eth_str_xpath}    timeout=15s
    
    #Step 11 - Click on device DM-NAX-16AIN (already added), and double click on Naming slot and verify detailed view for naming is 
    # opened or not. Do the same for multiple devices. The detailed for slot : 01 Naming should open when double clicked on it.
    @{nax_naming_devices}=                                                                   Create List    DM-NAX-16AIN    DM-NAX-4ZSP    DM-NAX-8ZSA
    Toggle Ethernet Slot Expand                                                              slot_num=2
    Add Devices                                                                              @{nax_naming_devices}        
    
    FOR    ${nax_dev}    IN    @{nax_naming_devices}
        
        ${nax_dev_xpath}=                                                                    Set Variable
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]/ancestor::li[1]//div[contains(@id,'${nax_dev}') and starts-with(@id,'IP-ID-')]
        Wait Until Element Is Visible                                                        xpath:${nax_dev_xpath}    timeout=15s
        Expand Tree Node By XPath                                                            ${nax_dev_xpath}
        ${naming_slot_xpath}=                                                                Set Variable
        ...                                                                                  ${nax_dev_xpath}/ancestor::li[1]//div[contains(@id,'Naming')]
        Wait Until Element Is Visible                                                        xpath:${naming_slot_xpath}    timeout=15s
        Double Click Element                                                                 xpath:${naming_slot_xpath}
        Sleep                                                                                2s
        ${detail_view_title}=                                                                Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[logics][generic_logic_title]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=Naming
        Wait Until Element Is Visible                                                        ${detail_view_title}    timeout=10s
        Sleep                                                                                1s
    END


    #Step 12 - Maximize the detailed views opened for all the detailed views. Press tile vertical and tile horizontal and verify all 
    # the tiles are resizing accordingly. 
    Click Element                                                                            dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                    1s

    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][view][menu_vertical]    timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][menu_vertical]
    Sleep                                                                                    2s
    ${aria_orientation}=                                                                     Execute JavaScript    return ${CCIDE_ShadowRoot}[splitter_aria_orientation]
    Should Be Equal As Strings                                                               ${aria_orientation}    horizontal                                                                               1
    Log                                                                                      Tabs Orientation is: Verical

    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][view][menu_horizontal]    timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][menu_horizontal]
    Sleep                                                                                    2s
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                               ${aria_orientation}    vertical                                                                               1
    Log                                                                                      Tabs Orientation is: Horizontal
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                    1s

    #Step 13 - Add Devices TST-1080, Crestron One, Xpanel and Logics Interlock, And, Route the signals between DM devices, within detailed 
    # view and with different detailed views using copy & paste and drag and drop signals.complete the programming using ctrl + shift + h. 
    # Verify all the context menu features are working as expected in the programming tree and hardware tree (add device, device extenders 
    # etc.) Verify all the context menu features are working as expected in the detailed view of the devices.
    @{logic_list}=                                                                           Create List    Interlock    AND
    Add Logic using Double Click                                                             @{logic_list}
    
    @{device_list}=                                                                          Create List    TST-1080    Crestron One    XPanel
    Add Devices And Generate Symbols                                                         @{device_list}
       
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
    
    #Step 14 - Build the solution (f12) and verify .lpz file is generated.
    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}

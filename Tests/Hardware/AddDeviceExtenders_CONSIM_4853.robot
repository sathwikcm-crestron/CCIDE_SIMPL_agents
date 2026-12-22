*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot
Resource                                                                                          Resources/Helper/Helpers.robot


*** Variables ***
&{CONTROL_1}                                                                                 component=dpad         left=20    top=20      name=Dpad
&{CONTROL_2}                                                                                 component=toggle       left=300   top=50      name=Toggle

@{CONTROL_LIST}                                                                              &{CONTROL_1}
...                                                                                          &{CONTROL_2}

@{LOGIC_LIST}                                                                                Analog Preset
...                                                                                          Analog Initialize

@{DEVICE_LIST}                                                                               TSW-1070
...                                                                                          XPanel

@{HARDWARE_SLOTS}                                                                            ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][slot3_com_port_devices]
...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][slot6_ir_outputs]

@{HARDWARE_SLOT_LABEL}                                                                       Cresnet Devices
...                                                                                          Ethernet Devices
...                                                                                          COM Port
...                                                                                          IR Outputs

&{HARDWARE_SLOT_DELETE_ID_1}                                                                 slot=Slot-01        id_name=Shade Group                    
&{HARDWARE_SLOT_DELETE_ID_2}                                                                 slot=Slot-02        id_name=Ethernet Information           
&{HARDWARE_SLOT_DELETE_ID_3}                                                                 slot=Slot-02        id_name=Simulate Packet Reception      
&{HARDWARE_SLOT_DELETE_ID_4}                                                                 slot=Slot-03        id_name=Packet Transmission
&{HARDWARE_SLOT_DELETE_ID_5}                                                                 slot=Slot-03        id_name=Simulate Packet Reception

@{HARDWARE_SLOT_DELETE_IDS}                                                                  &{HARDWARE_SLOT_DELETE_ID_1}
...                                                                                          &{HARDWARE_SLOT_DELETE_ID_2}
...                                                                                          &{HARDWARE_SLOT_DELETE_ID_3}
# ...                                                                                          &{HARDWARE_SLOT_DELETE_ID_4}
# ...                                                                                          &{HARDWARE_SLOT_DELETE_ID_5}
                                                        
${CONTROL_SYSTEM}                                                                            MC4
${SOLUTION_NAME}                                                                             CONSIM_4853
${PROJECT_NAME}                                                                              CONSIM_4853

${UI_PROJ_1}                                                                                 ui_proj_1
${UI_PAGE_1}                                                                                 page1
${TOAST_MSG_1}                                                                               A new contract file has been created

*** Test Cases ***
Add Device Extenders

    [Tags]                                                                                   regression    hardware    vm1    run4    tag1

    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Launch SIMPL Windows and create a new solution with a SIMPL Project, filling in all required project details.

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    #Step 2 - Navigate to the device section . In the hardware tree, add MC4 and MC3. Right-click on each slot Devices and select Add. 
    # In the device selection dialog, locate and select all devices. Double-click the selected device to add it to the list of 
    # hardware[Test with atleast 5-6 devices].
    Add Devices                                                                              @{DEVICE_LIST}
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    
    #Step 3 - Open the Devices pane and right-click the added slots. Verify that the 'Insert Device Extender' icons are visible for all 
    # the added devices and slots, and that clicking the 'Insert Device Extender' will show a list of extenders that can be added
    FOR                                                                                       ${index}    ${device}    IN ENUMERATE    @{HARDWARE_SLOTS}
        Toggle Hardware Expand                                                                control_system=${CONTROL_SYSTEM}
        Open Context Menu for xpath                                                           ${device}
        Wait Until Element Is Visible                                                         ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][device_extender]
        Sleep                                                                                 1s
        Click Element                                                                         ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][device_extender]
        Wait Until Element Is Visible                                                         ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s
        ${AR_xpath}                                                                           Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][second_title]
        ...                                                                                   replacing_value={name}
        ...                                                                                   new_value=${HARDWARE_SLOT_LABEL}[${index}]
        Wait Until Element Is Visible                                                         xpath:${AR_xpath}    timeout=10s
        Sleep                                                                                 1s
        Click Element                                                                         ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][cancel_button]
            
    END
    
    #Step 4 - Add multiple extenders from the list of extenders listed and same should be visible under added devices and slots.
    FOR                                                                                       ${index}    ${slot_xpath}    IN ENUMERATE    @{HARDWARE_SLOTS}
        Add Extender From Tree Node                                                           node_xpath=${slot_xpath}
        ...                                                                                   expected_title=${HARDWARE_SLOT_LABEL}[${index}]
        Verify Already Exists Notification Not Visible
        #Delete Extenders Folder For Slot                                                      expected_title=${HARDWARE_SLOT_LABEL}[${index}]
    END
    
        
    #Step 5 - Try adding Multiple device extenders of same type in the list.
    Add Extender From Tree Node                                                               node_xpath=${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                       expected_title=Ethernet Devices
    Verify Already Exists Notification Visible
    Add Extender From Tree Node                                                               node_xpath=${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                       expected_title=Ethernet Devices
    Verify Already Exists Notification Visible
    Click On Save in ToolBar Menu
    #Step 6 - Delete the device extender via right click and click on Delete symbol for the added symbol and add again the same extender 
    # symbol Delete the device extender via keyboard delete key and confirm the delete popup for the added symbol and add again the same 
    # extender symbol.
    FOR                                                                                       ${slot_delete_data}    IN    @{HARDWARE_SLOT_DELETE_IDS}
        Delete Extender Leaf Node From Slot                                                   ${slot_delete_data}
    END
    Sleep                                                                                     1s
        
    #Step 7 - Double click on all the added extenders and route all the signals respectively and compile.
    Add Extender From Tree Node                                                               node_xpath=${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                       expected_title=Ethernet Devices
    #Verify Already Exists Notification Not Visible
    
    ${dev_name_xpath}                                                                         Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=TSW-1070

    Wait Until Element Is Visible                                                             ${dev_name_xpath}    timeout=10s

    Scroll Element Into View                                                                  ${dev_name_xpath}
    Sleep                                                                                     1s
    Double Click Element                                                                      ${dev_name_xpath}
    Sleep                                                                                     0.5s
    Add Signal name to Logic                                                                  TSW-1070    I1L1    ONEE
    Sleep                                                                                     0.5s                
    
    Click Element                                                                             xpath:${CCIDE_Locators}[signals][signal_serial_button]
    Sleep                                                                                     0.5s
    Add Signal name to Logic                                                                  TSW-1070    O3L1    TWOO
    Sleep                                                                                     0.5s                
    ${detail_status}=                                                                         Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                        ${detail_status}==True
        Close Device Logic Module
    END
    
    ${extenders_collapsed_xpath}=                                                             Set Variable
    ...                                                                                       //li[.//div[@id='Extenders: Slot-02'] and @aria-expanded='false']
    ${is_collapsed}=                                                                          Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       xpath:${extenders_collapsed_xpath}
    IF                                                                                        ${is_collapsed}==True
        # Click the toggle to expand
        ${toggle_xpath}=                                                                      Set Variable
        ...                                                                                   ${extenders_collapsed_xpath}//preceding-sibling::span[contains(@class, 'toggle')]
        Click Element                                                                         xpath:${toggle_xpath}
        Sleep                                                                                 1s
    END
    
    ${ethernet_info_xpath}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=Ethernet Information

    Wait Until Element Is Visible                                                             xpath:${ethernet_info_xpath}    timeout=10s
    
    Scroll Element Into View                                                                  xpath:${ethernet_info_xpath}
    Double Click Element                                                                      xpath:${ethernet_info_xpath}
    Sleep                                                                                     1s
    Add Signal name to Logic                                                                  Ethernet Information    O1L3    ONEE
    ${bg_color}=                                                                              Get Color Of the Signal    Digital
    Validate Color Of signlas                                                                 Digital     ${bg_color}
    ${detail_status}=                                                                         Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                        ${detail_status}==True
        Close Device Logic Module
    END

    ${simulate_packet_xpath}=                                                                 Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=Simulate Packet Reception
    Wait Until Element Is Visible                                                             xpath:${simulate_packet_xpath}    timeout=10s
    Scroll Element Into View                                                                  xpath:${simulate_packet_xpath}
    Double Click Element                                                                      xpath:${simulate_packet_xpath}
    Sleep                                                                                     1s
    Add Signal name to Logic                                                                  Simulate Packet Reception    I1L1    TWOO
    ${bg_color}=                                                                              Get Color Of the Signal    Serial
    Validate Color Of signlas                                                                 Serial     ${bg_color}

    ${detail_status}=                                                                         Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                        ${detail_status}==True
        Close Device Logic Module
    END

    compile the project without any Warnings
    Sleep                                                                                     2s
    WHILE    True
        ${popup_count}=    Get Element Count                                                  ${CCIDE_Locators}[signals][cancel_popup]
        Log To Console                                                                        Found ${popup_count} popup(s)
        
        Exit For Loop If    ${popup_count} == 0

        ${popup_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][cancel_popup]    timeout=3s
        IF    ${popup_visible} == True
            Click Element                                                                     ${CCIDE_Locators}[signals][cancel_popup]
            Log To Console                                                                    Clicked cancel button for popup
            Sleep                                                                             0.5s
        ELSE
            Log To Console                                                                    Popup or cancel button not visible. Skipping...
            Sleep                                                                             1s
        END
    END
    Sleep                                                                                     2s
    
    #Step 8 - Add multiple device extenders from the list of extenders listed and same should be visible under added devices.
    Scroll Project Explorer Container
    Add Extender From Tree Node                                                               node_xpath=${CCIDE_Locators}[solution_explorer][hardware][slot8_RF_devices]
    ...                                                                                       expected_title=RF Gateway
    Verify Already Exists Notification Not Visible
    Verify Extenders Visible Under Device Slot                                                slot_xpath=${CCIDE_Locators}[solution_explorer][hardware][slot8_RF_devices]
        
    #Step 9 - Add multiple GUI extenders from the list of extenders different ways listed and same should be visible under added devices.
    Add One Extender From Tree Node By Leaf Name                                              node_xpath=${dev_name_xpath}
    ...                                                                                       expected_title=TSW-1070
    ...                                                                                       leaf_name=Ethernet Offline Manager.
    
    Verify Already Exists Notification Not Visible
    
    Create UI Project And Add Page                                                           ${UI_PROJ_1}        ${UI_PAGE_1}
    Drag and Drop Components                                                                 @{CONTROL_LIST}
    Sleep                                                                                    5s
    Click On Save in ToolBar Menu
    Sleep                                                                                    0.2s
    ${notify_path}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=${TOAST_MSG_1}
    Wait Until Element Is Visible                                                            ${notify_path}          timeout=5s
    
    Double Click Element                                                                     ${dev_name_xpath}
    Sleep                                                                                    2s
    Click Element                                                                            ${dev_name_xpath}
    Sleep                                                                                    2s
    Select From List By Label                                                                id=UIProjectSolutionProjectId        ${UI_PROJ_1}
    Sleep                                                                                    2s
    Capture Page Screenshot
    Sleep                                                                                    2s
    Close Device Logic Module
    
    #Step 10 - The order of Device Extender and GUI extender should be maintained and grouped.
    ${device_ext_count}=                                                                      Get Element Count    xpath://div[contains(@id,'Extender')]
    Should Be True                                                                            ${device_ext_count}>0
    ${gui_slot_visible}=                                                                      Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]
    IF                                                                                        ${gui_slot_visible}==True
        Verify GUI Extender Below Extenders
        ${gui_toggle_visible}=                                                                Run Keyword And Return Status
        ...                                                                                   Element Should Be Visible
        ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
        IF                                                                                    ${gui_toggle_visible}==True
            Click Element                                                                     ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
        END
    END

    #Step 11 - Remove and re-add both Device extender and GUI extender and check the order and grouping.
    ${gui_extenders_collapsed_xpath}=                                                          Set Variable
    ...                                                                                       //li[.//div[@id='GUI Extenders'] and @aria-expanded='false']
    ${gui_collapsed}=                                                                         Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       xpath:${gui_extenders_collapsed_xpath}
    IF                                                                                        ${gui_collapsed}==True
        ${gui_toggle_xpath}=                                                                  Set Variable
        ...                                                                                   ${gui_extenders_collapsed_xpath}//preceding-sibling::span[contains(@class, 'toggle')]
        Click Element                                                                         xpath:${gui_toggle_xpath}
        Sleep                                                                                 1s
    END

    ${gui_node_xpath}=                                                                        Set Variable
    ...                                                                                       //div[@id='IP-ID-03.3: page1']
    ${gui_folder_xpath}=                                                                      Set Variable
    ...                                                                                       //div[@id='GUI Extenders']
    Wait Until Element Is Visible                                                             xpath:${gui_folder_xpath}    timeout=10s
    Click Element                                                                             xpath:${gui_folder_xpath}
    SeleniumLibrary.Press Keys                                                                xpath:${gui_folder_xpath}    ARROW_RIGHT
    Sleep                                                                                     1s
    Wait Until Element Is Visible                                                             locator=xpath:${gui_node_xpath}    timeout=10s
    Delete Tree Node Using Context Menu                                                       node_xpath=${gui_node_xpath}

    ${extenders_collapsed_xpath}=                                                             Set Variable
    ...                                                                                       //li[.//div[@id='Extenders: IP-ID-03'] and @aria-expanded='false']
    ${extenders_collapsed}=                                                                   Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       xpath:${extenders_collapsed_xpath}
    IF                                                                                        ${extenders_collapsed}==True
        ${extenders_toggle_xpath}=                                                            Set Variable
        ...                                                                                   ${extenders_collapsed_xpath}//preceding-sibling::span[contains(@class, 'toggle')]
        Click Element                                                                         xpath:${extenders_toggle_xpath}
        Sleep                                                                                 1s
    END

    ${ethernet_offline_manager_xpath}=                                                        Set Variable
    ...                                                                                       //li[.//div[@id='Extenders: IP-ID-03']]//div[@id='Ethernet Offline Manager.']
    Wait Until Element Is Visible                                                             xpath:${ethernet_offline_manager_xpath}    timeout=10s
    Delete Tree Node Using Context Menu                                                       node_xpath=${ethernet_offline_manager_xpath}

    # Re-add deleted device extender leaf under Extenders: IP-ID-03
    Add One Extender From Tree Node By Leaf Name                                              node_xpath=${dev_name_xpath}
    ...                                                                                       expected_title=TSW-1070
    ...                                                                                       leaf_name=Ethernet Offline Manager.

    # Re-add deleted GUI extender node (IP-ID-03.3: page1)
    Double Click Element                                                                       ${dev_name_xpath}
    Sleep                                                                                     1s
    Click Element                                                                             ${dev_name_xpath}
    Sleep                                                                                     1s
    Select From List By Label                                                                 id=UIProjectSolutionProjectId        ${UI_PROJ_1}
    Sleep                                                                                     1s
    Click On Save in ToolBar Menu
    Sleep                                                                                     1s

    # Verify both nodes are re-added and the folder order is maintained
    Wait Until Element Is Visible                                                             xpath:${gui_folder_xpath}    timeout=10s
    ${gui_verify_collapsed_xpath}=                                                            Set Variable
    ...                                                                                       //li[.//div[@id='GUI Extenders'] and @aria-expanded='false']
    ${gui_verify_collapsed}=                                                                  Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       xpath:${gui_verify_collapsed_xpath}
    IF                                                                                        ${gui_verify_collapsed}==True
        ${gui_verify_toggle_xpath}=                                                           Set Variable
        ...                                                                                   ${gui_verify_collapsed_xpath}//preceding-sibling::span[contains(@class, 'toggle')]
        Click Element                                                                         xpath:${gui_verify_toggle_xpath}
        Sleep                                                                                 1s
    END
    ${extenders_folder_xpath}=                                                                Set Variable
    ...                                                                                       //div[@id='Extenders: IP-ID-03']
    Wait Until Element Is Visible                                                             xpath:${extenders_folder_xpath}    timeout=10s
    ${ext_verify_collapsed_xpath}=                                                            Set Variable
    ...                                                                                       //li[.//div[@id='Extenders: IP-ID-03'] and @aria-expanded='false']
    ${ext_verify_collapsed}=                                                                  Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible
    ...                                                                                       xpath:${ext_verify_collapsed_xpath}
    IF                                                                                        ${ext_verify_collapsed}==True
        ${ext_verify_toggle_xpath}=                                                           Set Variable
        ...                                                                                   ${ext_verify_collapsed_xpath}//preceding-sibling::span[contains(@class, 'toggle')]
        Click Element                                                                         xpath:${ext_verify_toggle_xpath}
        Sleep                                                                                 1s
    END
    Wait Until Element Is Visible                                                             locator=xpath:${gui_node_xpath}    timeout=10s
    Wait Until Element Is Visible                                                             locator=xpath:${ethernet_offline_manager_xpath}    timeout=10s
    Verify GUI Extender Below Extenders

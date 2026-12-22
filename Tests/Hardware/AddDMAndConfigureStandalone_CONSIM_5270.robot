*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5270
${PROJECT_NAME}                                                                              CONSIM_5270


*** Test Cases ***
Add DM and Configure Standalone
    [Tags]                                                                                   regression    hardware    vm2    run4    known_failure_2026_09_25    tag1


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system CP4

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution    
    
    #Step 2 - In device library > DigitalMedia > DM Receivers> add devices DM-RMC-100-STR, DM-TX-100, DM-TX-100-F, DM-TX-200, 
    # DM-TX-200-2G, DM-TX-200-C-2G, DM-TX-200-C2-2G to empty ethernet slots by drag and drop or double clicking and verify if 
    # the devices are added or not.
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2
    @{step2_devices}=                                                                        Create List    DM-RMC-100-STR    DM-TX-100    DM-TX-100-F    DM-TX-200    DM-TX-200-2G    DM-TX-200-C-2G    DM-TX-200-C2-2G
    Add Devices                                                                              @{step2_devices}

    #Step 3 - In device library > DigitalMedia > DM Transmitters > add devices DM-TX-201-C, DM-TX-201-C2, DM-TX-201-S, 
    # DM-TX-201-S2, DM-TX-300-N, DM-TX-300-N-F, DM-TX-401-C/S/S2 to empty ethernet slots by drag and drop or double clicking 
    # and verify if the devices are added or not.
    @{step3_devices}=                                                                        Create List    DM-TX-201-C    DM-TX-201-C2    DM-TX-201-S    DM-TX-201-S2    DM-TX-300N    DM-TX-300N-F    DM-TX-401-C    DM-TX-401-S    DM-TX-401-S2
    Add Devices                                                                              @{step3_devices}

    #Step 4 - In device library > DigitalMedia > DM Transmitters > add devices DM-TX-400-3G, DM-TX-4K-100-C-1G, DM-TX-4K-202-C,
    # DM-TX-4K-302-C, DM-TX-4K-302-C, DM-TX-4kZ-100-C-1G, DM-TX-4KZ-100-C-1G to empty ethernet slots by drag and drop or 
    # double clicking and verify if the devices are added or not.
    @{step4_devices}=                                                                        Create List    DM-TX-400-3G    DM-TX-4K-202-C    DM-TX-4K-302-C    DM-TX-4KZ-100-C-1G
    Add Devices                                                                              @{step4_devices}

    #Step 5 - In device library > DigitalMedia > DM Transmitters > add devices DM-TX-4KZ-202-C, DM-TX-4KZ-302-C, 
    # DM-TXRX-100-STR to empty ethernet slots by drag and drop or double clicking and verify if the devices are added or not.
    @{step5_devices}=                                                                        Create List    DM-TX-4KZ-202-C    DM-TX-4KZ-302-C    DM-TXRX-100-STR
    Add Devices                                                                              @{step5_devices}

    #Step 6 - In device library > Digital Media > DM Receivers > add devices DM-RMC-100, DM-RMC-100-C/F/S, DM-RMC-200-C/S/S2, 
    # DM-RMC-4k-100-C, DM-RMC-4k-SCALER-C, DM-RMC-4kZ-100-C, DM-RMC-SCALER-C/S/S2, DM-TX-4k-100-C to empty ethernet slots by 
    # drag and drop or double clicking and verify if the devices are added or not.
    @{step6_devices}=                                                                        Create List    DM-RMC-100    DM-RMC-100-C    DM-RMC-100-F    DM-RMC-100-S    DM-RMC-200-C    DM-RMC-200-S    DM-RMC-200-S2    DM-RMC-4K-100-C    DM-RMC-4K-SCALER-C    DM-RMC-4KZ-100-C    DM-RMC-SCALER-C    DM-RMC-SCALER-S    DM-RMC-SCALER-S2    DM-TX-4K-202-C
    Add Devices                                                                              @{step6_devices}

    #Step 7 - On the added device, right click on any of the devices and select show Edit comment and add a comment and 
    # press enter. verify the comment is reflected in the programming tree or not. Open the detailed view of the device 
    # and press control + R, and verify the comment field is highlighted and on focus and add another comment and press 
    # enter, verify the same is reflected in the programming tree.
    Scrll project Explorer Container Up Input Based                                          1300
    ${dm_rmc_100_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name_match]
    ...                                                                                      replacing_value={name}    new_value=DM-RMC-100
    Scroll Element Into View                                                                 xpath:${dm_rmc_100_xpath}
    Add Comments to Device or Logic or Module using Shortcut key                             DM-RMC-100    Standalone device comment
    Add Comments to Device or Logic or Module using Shortcut key                             DM-RMC-100    Standalone keyboard comment

    #Step 8 - On the added device, right click on any of the devices and select "search and replace" or F9, and perform 
    # the action and verify the changes are happening to the device detailed view signals or not. Open the detailed view 
    # of the device and press f9 when the focus is on any of the signal and verify search and replace works as expected.
    #Search And Replace Using Context Menu                                                    DM-RMC-100    ORIGINAL_VALUE    STANDALONE_REPLACED_VALUE

    #Step 9 - On the added device DM-RMC-100, right click device and select copy option. (Before copying program the 
    # detailed view of DM-RMC-100 using control + Shift + B). Right click on the device DM-RMC-100-C (if not present add 
    # the device) click on paste programming.
    Generate Names to Signal                                                                 DM-RMC-100 
    Click Element                                                                            xpath:${dm_rmc_100_xpath}
    Open Context Menu                                                                        xpath:${dm_rmc_100_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]
    ${paste_device_xpath}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name_match]
    ...                                                                                      replacing_value={name}    new_value=DM-RMC-100-F
    Wait Until Element Is Visible                                                            xpath:${paste_device_xpath}    timeout=10s
    Scroll Element Into View                                                                 xpath:${paste_device_xpath}
    Click Element                                                                            xpath:${paste_device_xpath}
    Open Context Menu                                                                        xpath:${paste_device_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][right_click][paste_programming]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][hardware][right_click][paste_programming]

    #Step 10 - On the added device, right click on any of the devices and select "Comment Out Device" or "Alt + F1" . 
    # verify the device is commented out in the programming tree. Open the detailed view of the device and right click on 
    # any signal and do comment out symbol, and verify it is reflected in the symbol detailed view and also in the 
    # programming tree.
    Check comment out with right click menu on Project tree                                  name=DM-RMC-100

    #Step 11 - On the added devices, right click on any of the devices and select insert device extender and add any device 
    # extender visible in the list displayed. program the device extender using copy and paste or drag and drop signals from 
    # the original selected device to device extender.
    Add First Extender From Tree Node                                                        node_xpath=${paste_device_xpath}    expected_title=DM-RMC-100-F

    #Step 12 - On the added device, right click on any of the devices and select show detail or "control + D" verify the 
    # detailed view is opened or not. Right click on any signal and click on "Pin Symbol" option and verify the symbol is 
    # now pinned. Right click on any signal and verify delete signal globally and rename signal globally works as expected. 
    # Click on any signal and click on "Close detail" and verify the detailed view is closed or not.
    ${detail_device_xpath}=                                                                  Set Variable    ${dm_rmc_100_xpath}
    Wait Until Element Is Visible                                                            xpath:${detail_device_xpath}    timeout=10s
    Wait Until Keyword Succeeds                                                              10s    1s    Scroll Element Into View    xpath:${detail_device_xpath}
    Wait Until Keyword Succeeds                                                              10s    1s    Click Element    xpath:${detail_device_xpath}
    Wait Until Keyword Succeeds                                                              10s    1s    Open Context Menu    xpath:${detail_device_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Wait Until Element Is Visible                                                            dom:${CCIDE_ShadowRoot}[maximize]    timeout=10s
    Close Device Logic Module

    #Step 13 - Click on DM-TX-100 device that has been added, from Properties grid in Connection section, change the IP ID 
    # and verify if the device is moved to that IP-ID in Solution explorer.
    ${dm_tx_100_xpath}=                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name_match]
    ...                                                                                      replacing_value={name}    new_value=DM-TX-100
    Click Element                                                                            xpath:${dm_tx_100_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    timeout=10s
    ${dm_tx_100_ip_options}=                                                                 Get List Items    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${dm_tx_100_ip_options}[-1]
    # Changing the IP ID moves the device and re-renders the Properties grid.
    Wait Until Keyword Succeeds    5x    1s    List Selection Should Be                          xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${dm_tx_100_ip_options}[-1]

    #Step 14 - Add Devices with "(DM Endpoint)" and "(DMNet)" written at the end of the names and verify that they are not 
    # getting added to the ethernet slots.
    @{invalid_devices}=                                                                      Create List    DM-RMC-100-C (DM Endpoint)    DM-TX-200-C2-2G (DM Endpoint)    DM-RMC-100-C (DMNet)    DM-TX-200-C-2G (DMNet)
    FOR    ${invalid_device}    IN    @{invalid_devices}
        ${invalid_device_xpath}=                                                             Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name_match]
        ...                                                                                  replacing_value={name}    new_value=${invalid_device}
        ${invalid_count_before}=                                                             Get Element Count    xpath:${invalid_device_xpath}
        Add Device Without Title Verification                                                ${invalid_device}    0
        ${invalid_count_after}=                                                              Get Element Count    xpath:${invalid_device_xpath}
        Should Be Equal As Integers                                                          ${invalid_count_after}    ${invalid_count_before}
    END

    #Step 15 - Add Devices TST-1080, Crestron One, Xpanel and Logics Interlock, And, Route the signals between DM devices 
    # within the same detailed views and the above symbols use drag and drop and copy and paste signals within detailed 
    # view and from other symbol detailed view also. complete the programming using ctrl + shift + h.
    @{logic_list}=                                                                           Create List    Interlock    AND
    Add Logic using Double Click                                                             @{logic_list}
    @{device_list}=                                                                          Create List    TST-1080    Crestron One    XPanel
    Add Devices And Generate Symbols                                                         @{device_list}
    Route Signals Using Copy and Paste Using Context Menu                                    TST-1080    O1L1    Interlock    I1L2    ${None}    ${None}
    Open Device Logic Module                                                                 Interlock
    Verify Device Logic Module Is Open using Double Click                                    Interlock    Interlock
    Add Signal name to Logic                                                                 Interlock    I1L3    NEW_VALUE
    Close Device Logic Module
    Open Device Logic Module                                                                 XPanel
    Verify Device Logic Module Is Open using Double Click                                    XPanel    XPanel
    Add Signal Name to Device                                                                Digital    I1L1    XPanel    ORIGINAL_VALUE
    Close Device Logic Module
    Route Signal Using Drag And Drop                                                         XPanel    O1L1    AND    I1L1    ${None}    ${None}

    #Step 16 - Build the solution (f12) and verify .lpz file is generated.
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                    0.5s
    
    ${hardware_row}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    Wait Until Element Is Visible                                                            ${hardware_row}    timeout=10s
    Open Context Menu                                                                        ${hardware_row}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    
    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}

    #Step 17 - Delete the added devices, and verify they are getting deleted.
    @{devices_to_delete}=                                                                    Create List    DM-RMC-100-STR    DM-TX-100    DM-TX-100-F    DM-TX-200    DM-TX-200-2G    DM-TX-200-C-2G    DM-TX-200-C2-2G    DM-TX-201-C    DM-TX-201-C2    DM-TX-201-S    DM-TX-201-S2    DM-TX-300N    DM-TX-300N-F    DM-TX-401-C    DM-TX-401-S    DM-TX-401-S2    DM-TX-400-3G    DM-TX-4K-302-C    DM-TX-4KZ-100-C-1G    DM-TX-4KZ-202-C    DM-TX-4KZ-302-C    DM-TXRX-100-STR    DM-RMC-100    DM-RMC-100-C    DM-RMC-100-S    DM-RMC-200-C    DM-RMC-200-S    DM-RMC-200-S2    DM-RMC-4K-100-C    DM-RMC-4K-SCALER-C    DM-RMC-4KZ-100-C    DM-RMC-SCALER-C    DM-RMC-SCALER-S    DM-RMC-SCALER-S2
    FOR    ${device_to_delete}    IN    @{devices_to_delete}
        ${device_to_delete_xpath}=                                                           Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name_match]
        ...                                                                                  replacing_value={name}    new_value=${device_to_delete}
        ${device_visible}=                                                                   Run Keyword And Return Status    Wait Until Element Is Visible    xpath:${device_to_delete_xpath}    timeout=3s
        IF    ${device_visible}
            Delete Tree Node Using Context Menu                                              node_xpath=${device_to_delete_xpath}
        END
    END

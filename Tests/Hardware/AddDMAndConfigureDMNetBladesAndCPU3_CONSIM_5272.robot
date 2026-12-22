*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***

@{DM_TX_DMNET_LIST}                                                                          DM-TX-200-C-2G (DMNet)
...                                                                                          DM-TX-200-C2-2G (DMNet)
...                                                                                          DM-TX-201-C (DMNet)
...                                                                                          DM-TX-201-C2 (DMNet)
...                                                                                          DM-TX-401-C (DMNet)
...                                                                                          DM-TX-4K-202-C DMNet
...                                                                                          DM-TX-4KZ-100-C-1G (DMNet)

@{DM_RX_DMNET_LIST}                                                                          DM-RMC-100-C (DMNet)
...                                                                                          DM-RMC-200-C (DMNet)
...                                                                                          DM-RMC-4K-100-C (DMNet)
...                                                                                          DM-RMC-4K-100-C-1G (DMNet)
...                                                                                          DM-RMC-4K-SCALER-C (DMNet)
...                                                                                          DM-RMC-4K-SCALER-C-DSP (DMNet)
...                                                                                          DM-RMC-4KZ-100-C (DMNet)
...                                                                                          DM-RMC-4KZ-SCALER-C (DMNet)

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5272
${PROJECT_NAME}                                                                              CONSIM_5272


*** Test Cases ***
Add DM and Configure DM Net Blades and CPU3
    [Tags]                                                                                   regression    hardware    vm2    run3    tag4


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system CP4

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution    

    #Step 2 - Add DM Switchers (DM-MD128x128, DM-MD64x64) and verify they are getting added or not. Right click on 
    # the devices and verify context menu features are working as expected. (even for child devices ex: Transmitters).
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2

    @{DM_SWITCHER_LIST}=                                                                     Create List    DM-MD128x128    DM-MD64x64
    FOR    ${switcher}    IN    @{DM_SWITCHER_LIST}
        Add Device                                                                           ${switcher}    0
        ${switcher_xpath}=                                                                   Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
        ...                                                                                  replacing_value={name}    new_value=${switcher}
        Wait Until Element Is Visible                                                        xpath:${switcher_xpath}    timeout=15s
        Open Context Menu                                                                    xpath:${switcher_xpath}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
        SeleniumLibrary.Press Keys                                                           ${None}    ESC
    END

    #Step 3 - In DM-MD128x128, Expand Input blades: 1: DM128x128 Input Blades, From DM Input blades drag 
    # DMB-4k-I-C (1-8) (Note: 1-8 is important while dropping it should be dropped to the corresponding slot that 
    # has the same number), Drop it on the Input blade : 1(1-8). Verify the Input blade is added or not.
    ${dm_md128x128_xpath}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-MD128x128
    Expand Tree Node By XPath                                                                ${dm_md128x128_xpath}
    ${dm128_input_blade_row1_xpath}=                                                         Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_md128x128_xpath}    Input Blades-01: DM128x128 Input Blades
    Wait Until Element Is Visible                                                            xpath:${dm128_input_blade_row1_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm128_input_blade_row1_xpath}
    ${dm128_input_slot_1_8_empty_xpath}=                                                     Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm128_input_blade_row1_xpath}    Input Blade-01: {Empty DM Input Blade Cardslot for inputs 1-8}
    Wait Until Element Is Visible                                                            xpath:${dm128_input_slot_1_8_empty_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-I-C (1-8)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-I-C (1-8)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm128_input_slot_1_8_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmb_4k_i_c_1_8_xpath}=                                                                 Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
    ...                                                                                      ${dm128_input_blade_row1_xpath}    DMB-4K-I-C (1-8)
    Wait Until Element Is Visible                                                            xpath:${dmb_4k_i_c_1_8_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm128_input_slot_1_8_empty_xpath}    timeout=15s
    ${dmb_4k_i_c_1_8_xpath}=                                                                 Set Variable    //div[contains(@id,'Input Blade-01:') and contains(@id,'DMB-4K-I-C')]

    #Step 4 - In the added Input blade DMB-4k-I-C (1-8), expand and verify there are empty slots or not.
    Expand Tree Node By XPath                                                                ${dmb_4k_i_c_1_8_xpath}
    ${dmb_i_c_1_8_empty_slot_xpath}=                                                         Set Variable
    ...                                                                                      ${dmb_4k_i_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:${dmb_i_c_1_8_empty_slot_xpath}    timeout=15s
    ${empty_tx_slot_count}=                                                                  Get Element Count    xpath:${dmb_i_c_1_8_empty_slot_xpath}
    Should Be True                                                                           ${empty_tx_slot_count} > 0
    ...                                                                                      msg=No empty slots found in DMB-4K-I-C (1-8)

    #Step 5 - In DM Transmitters, Add Transmitter DM-TX-200-C-2G (DMNet).
    Click Element                                                                            xpath:${dmb_4k_i_c_1_8_xpath}
    Click Element                                                                            xpath:(${dmb_i_c_1_8_empty_slot_xpath})[1]
    Add Device Without Title Verification                                                    DM-TX-200-C-2G (DMNet)    0
    ${dm_tx_200_c_2g_xpath}=                                                                 Set Variable
    ...                                                                                      ${dmb_4k_i_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'DM-TX-200-C-2G')]
    Wait Until Element Is Visible                                                            xpath:${dm_tx_200_c_2g_xpath}    timeout=15s
    Open Context Menu                                                                        xpath:${dm_tx_200_c_2g_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    SeleniumLibrary.Press Keys                                                               ${None}    ESC

    #Step 6 - In DM-MD128x128, Expand Output blades: 1: DM128x128 output Blades, From DM output blades drag 
    # DMB-4k-O-C (1-8) (Note: 1-8 is important while dropping it should be dropped to the corresponding slot that 
    # has the same number), Drop it on the output blade : 1(1-8).
    ${dm128_output_blade_row1_xpath}=                                                        Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_md128x128_xpath}    Output Blades-02: DM128x128 Output Blades
    Scroll Project Explorer Container Input Based                                            700
    Wait Until Element Is Visible                                                            xpath:${dm128_output_blade_row1_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm128_output_blade_row1_xpath}
    ${dm128_output_slot_1_8_empty_xpath}=                                                     Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm128_output_blade_row1_xpath}    Output Blade-01: {Empty DM Output Blade Cardslot for outputs 1-8}
    Wait Until Element Is Visible                                                            xpath:${dm128_output_slot_1_8_empty_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-O-C (1-8)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-O-C (1-8)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm128_output_slot_1_8_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot
    ${dmb_4k_o_c_1_8_xpath}=                                                                 Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
    ...                                                                                      ${dm128_output_blade_row1_xpath}    DMB-4K-O-C (1-8)
    Wait Until Element Is Visible                                                            xpath:${dmb_4k_o_c_1_8_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm128_output_slot_1_8_empty_xpath}    timeout=15s
    ${dmb_4k_o_c_1_8_xpath}=                                                                 Set Variable    //div[contains(@id,'Output Blade-01:') and contains(@id,'DMB-4K-O-C')]

    #Step 7 - In the added Output blade DMB-4k-O-C (1-8), expand and verify there are empty slots or not.
    Expand Tree Node By XPath                                                                ${dmb_4k_o_c_1_8_xpath}
    ${dmb_o_c_1_8_empty_slot_xpath}=                                                         Set Variable
    ...                                                                                      ${dmb_4k_o_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:${dmb_o_c_1_8_empty_slot_xpath}    timeout=15s
    ${empty_rx_slot_count}=                                                                  Get Element Count    xpath:${dmb_o_c_1_8_empty_slot_xpath}
    Should Be True                                                                           ${empty_rx_slot_count} > 0
    ...                                                                                      msg=No empty slots found in DMB-4K-O-C (1-8)

    #Step 8 - Add device DM-RMC-100-C that end with (DMNet) to the empty slots in the output blade DMB-4k-O-C (1-8).
    Search Device                                                                            DM-RMC-100-C (DMNet)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-RMC-100-C (DMNet)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    (${dmb_o_c_1_8_empty_slot_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dm_rmc_100_c_xpath}=                                                                   Set Variable
    ...                                                                                      ${dmb_4k_o_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'DM-RMC-100-C')]
    Wait Until Element Is Visible                                                            xpath:${dm_rmc_100_c_xpath}    timeout=15s
    ${remaining_rx_empty_slot_count}=                                                        Get Element Count    xpath:${dmb_o_c_1_8_empty_slot_xpath}
    Should Be True                                                                            ${remaining_rx_empty_slot_count} < ${empty_rx_slot_count}
    ...                                                                                       msg=DM-RMC-100-C was not added to an empty slot in DMB-4K-O-C (1-8)

    #Step 9 - For the DM Switcher DM-MD128x128, add multiple input blades but make sure the number matches 
    # or the input blade DMB-4k-I-C (17-24) should be added to the third input slot where it says 17-24.
    ${dm128_input_slot_17_24_empty_xpath}=                                                   Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm128_input_blade_row1_xpath}    Input Blade-03: {Empty DM Input Blade Cardslot for inputs 17-24}
    Wait Until Element Is Visible                                                            xpath:${dm128_input_slot_17_24_empty_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-I-C (17-24)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-I-C (17-24)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm128_input_slot_17_24_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmb_4k_i_c_17_24_xpath}=                                                               Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
    ...                                                                                      ${dm128_input_blade_row1_xpath}    DMB-4K-I-C (17-24)
    Wait Until Element Is Visible                                                            xpath:${dmb_4k_i_c_17_24_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm128_input_slot_17_24_empty_xpath}    timeout=15s
    # Re-anchor to absolute xpath so Expand Tree Node By XPath resolves ancestor::li correctly
    ${dmb_4k_i_c_17_24_xpath}=                                                               Set Variable    //div[contains(@id,'Input Blade-03:') and contains(@id,'DMB-4K-I-C')]

    #Step 10 - For the DM Switcher DM-MD128x128, add multiple output blades but make sure the number matches for the input blade 
    # DMB-4k-O-C(17-24) should be added to the third input slot where it says 17-24.
    ${dm128_output_slot_17_24_empty_xpath}=                                                  Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm128_output_blade_row1_xpath}    Output Blade-03: {Empty DM Output Blade Cardslot for outputs 17-24}
    Wait Until Element Is Visible                                                            xpath:${dm128_output_slot_17_24_empty_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-O-C (17-24)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-O-C (17-24)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm128_output_slot_17_24_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmb_4k_o_c_17_24_xpath}=                                                               Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
    ...                                                                                      ${dm128_output_blade_row1_xpath}    DMB-4K-O-C (17-24)
    Wait Until Element Is Visible                                                            xpath:${dmb_4k_o_c_17_24_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm128_output_slot_17_24_empty_xpath}    timeout=15s
    # Re-anchor to absolute xpath so Expand Tree Node By XPath resolves ancestor::li correctly
    ${dmb_4k_o_c_17_24_xpath}=                                                               Set Variable    //div[contains(@id,'Output Blade-03:') and contains(@id,'DMB-4K-O-C')]

    #Step 11 - Choose any Input blade added in the Switcher, and add any device from DM Transmitters that ends with "DMNet", the 
    # transmitter device should be added.
    Expand Tree Node By XPath                                                                ${dmb_4k_i_c_17_24_xpath}
    ${dmb_17_24_tx_empty_slot_xpath}=                                                         Set Variable
    ...                                                                                      ${dmb_4k_i_c_17_24_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmb_17_24_tx_empty_slot_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${dmb_17_24_tx_empty_slot_xpath})[1]
    Add Device Without Title Verification                                                    DM-TX-200-C-2G (DMNet)    0

    ${dmb_17_24_tx_added_xpath}=                                                             Set Variable
    ...                                                                                      //div[contains(@id,'DM-TX-200-C-2G')]
    Wait Until Element Is Visible                                                            xpath:${dmb_17_24_tx_added_xpath}    timeout=15s

    #Step 12 - Choose any output blade added in the Switcher, and add any device from DM Receivers that ends with "DMNet", the receiver 
    # device should be added.
    Expand Tree Node By XPath                                                                ${dmb_4k_o_c_17_24_xpath}
    ${dmb_17_24_rx_empty_slot_xpath}=                                                         Set Variable
    ...                                                                                      ${dmb_4k_o_c_17_24_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmb_17_24_rx_empty_slot_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${dmb_17_24_rx_empty_slot_xpath})[1]
    Add Device Without Title Verification                                                    DM-RMC-100-C (DMNet)    0

    ${dmb_17_24_rx_added_xpath}=                                                             Set Variable
    ...                                                                                      //div[contains(@id,'DM-RMC-100-C')]
    Wait Until Element Is Visible                                                            xpath:${dmb_17_24_rx_added_xpath}    timeout=15s

    #Step 13 - Add DM-Switchers with CPU3 chassis like DM-MD16x16-CPU3, DM-MD16x16-CPU3 with RPS, DM-MD8x8-CPU3, DM-MD8x8-CPU3 with 
    # RPS, etc. Verify if the DM switchers are added to the ethernet slots or not.
    @{DM_CPU3_SWITCHER_LIST}=                                                                Create List
    ...                                                                                      DM-MD16x16-CPU3
    ...                                                                                      DM-MD16x16-CPU3 with RPS
    ...                                                                                      DM-MD8x8-CPU3
    ...                                                                                      DM-MD8x8-CPU3 with RPS
    FOR    ${cpu3_switcher}    IN    @{DM_CPU3_SWITCHER_LIST}
        Add Device                                                                           ${cpu3_switcher}    0
        ${cpu3_switcher_xpath}=                                                              Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
        ...                                                                                  replacing_value={name}    new_value=${cpu3_switcher}
        Wait Until Element Is Visible                                                        xpath:${cpu3_switcher_xpath}    timeout=15s
    END

    #Step 14 - Go to DM-MD16x16CPU3 DM Switcher, Add DM Input card DMC-4K-C. (note the "." will be present) by dragging and dropping 
    # on the DM Switcher empty Input slot.
    ${dm_md16x16_cpu3_xpath}=                                                                Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-MD16x16-CPU3
    Expand Tree Node By XPath                                                                ${dm_md16x16_cpu3_xpath}
    # Card group naming under the CPU3 chassis is unverified, so the empty-slot locator matches on '{Empty' + 'Input' rather than a literal group id
    ${dm_md16x16_cpu3_input_empty_xpath}=                                                    Set Variable
    ...                                                                                      ${dm_md16x16_cpu3_xpath}/ancestor::li[1]//div[contains(@id,'{Empty') and contains(@id,'Input')]
    Wait Until Element Is Visible                                                            xpath:(${dm_md16x16_cpu3_input_empty_xpath})[1]    timeout=15s

    Search Device                                                                            DMC-4K-C.
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMC-4K-C.
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    (${dm_md16x16_cpu3_input_empty_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmc_4k_c_dot_xpath}=                                                                   Set Variable
    ...                                                                                      ${dm_md16x16_cpu3_xpath}/ancestor::li[1]//div[contains(@id,'DMC-4K-C') and not(contains(@id,'Advanced'))]
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_c_dot_xpath}    timeout=15s
    ${dmc_4k_c_dot_xpath}=                                                                   Set Variable    //div[contains(@id,': DMC-4K-C') and not(contains(@id,'Advanced'))]

    #Step 15 - Expand the input card and then From DM Transmitters, try adding all the devices That end with "DMNet" to the input card 
    # DMC-4K-C. , verify all the devices can be added or not.
    ${dmc_4k_c_advanced_xpath}=                                                              Set Variable
    ...                                                                                      //div[@id='Input 1: DMC-4K-C Advanced']
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_c_advanced_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmc_4k_c_advanced_xpath}
    ${dmc_4k_c_dot_empty_slot_xpath}=                                                        Set Variable
    ...                                                                                      ${dmc_4k_c_advanced_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmc_4k_c_dot_empty_slot_xpath})[1]    timeout=15s
    
    #Drag and Drop DM-TX-200-C-2G (DMNet) to the empty slot in the input card DMC-4K-C.
    ${source_element_id}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-TX-200-C-2G (DMNet)
    ${target_element_id}=                                                                    Set Variable    (${dmc_4k_c_dot_empty_slot_xpath})[1]//div[contains(@id,"Simpl.Base.ProjectItem")]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${source_element_id}    ${target_element_id}
    Sleep                                                                                    3s
    Capture Page Screenshot
    
    ${dm_tx_200_c_2g_xpath}=                                                                 Set Variable
    ...                                                                                      //div[contains(@id,'DM-TX-200-C-2G')]
    Wait Until Element Is Visible                                                            xpath:${dm_tx_200_c_2g_xpath}    timeout=15s
    
    #Step 16 - Go to DM-MD16x16CPU3 DM Switcher, Add DM Output card DMC-4K-CO-HD' (note the ' will be present) by dragging and dropping 
    # on the DM Switcher empty output slot.
    # Card group naming under the CPU3 chassis is unverified, so the empty-slot locator matches on '{Empty' + 'Output' rather than a literal group id
    ${dm_md16x16_cpu3_output_empty_xpath}=                                                   Set Variable
    ...                                                                                      ${dm_md16x16_cpu3_xpath}/ancestor::li[1]//div[contains(@id,'{Empty') and contains(@id,'Output')]
    Wait Until Element Is Visible                                                            xpath:(${dm_md16x16_cpu3_output_empty_xpath})[1]    timeout=15s

    Search Device                                                                            DMC-4K-CO-HD'
    # # Device name contains an apostrophe; the XPath literal switches to concat() and the JS call to single quotes to avoid quote collisions
    ${SOURCE_ELEMENT_ID}=                                                                    Set Variable    //*[contains(@id,"Device") and normalize-space(.)=concat("DMC-4K-CO-HD", "'")]
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    (${dm_md16x16_cpu3_output_empty_xpath})[1]//div[contains(@id,"Simpl.Base.ProjectItem")]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${SOURCE_ELEMENT_ID}    ${TARGET_ELEMENT_ID}
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmc_4k_co_hd_apos_xpath}=                                                              Set Variable
    ...                                                                                      //div[@data-rideid='DMC-4K-CO-HD']
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_co_hd_apos_xpath}    timeout=15s
    
    #Step 17 - Expand the output card and then From DM Receivers, try adding all the devices That end with "DMNet" to the output 
    # card DMC-4K-CO-HD'. , verify all the devices can be added or not.
    Expand Tree Node By XPath                                                                ${dmc_4k_co_hd_apos_xpath}
    ${dmc_4k_co_hd_output_1_xpath}=                                                          Set Variable
    ...                                                                                      ${dmc_4k_co_hd_apos_xpath}/ancestor::li[1]//div[@id='Output 1: DMC-4K-CO-HD Output 1']
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_co_hd_output_1_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmc_4k_co_hd_output_1_xpath}
    ${dmc_4k_co_hd_apos_empty_slot_xpath}=                                                   Set Variable
    ...                                                                                      ${dmc_4k_co_hd_apos_xpath}/ancestor::li[1]//div[@data-rideid='{Empty DM 8G STP Receiver Slot}']
    Wait Until Element Is Visible                                                            xpath:(${dmc_4k_co_hd_apos_empty_slot_xpath})[1]    timeout=15s
    ${dmc_4k_co_hd_apos_empty_count_before}=                                                 Get Element Count    xpath:${dmc_4k_co_hd_apos_empty_slot_xpath}
    
    #drag and drop DM-RMC-100-C (DMNet)
    Search Device                                                                            DM-RMC-100-C (DMNet)
    ${dm_rmc_100_c_source_xpath}=                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-RMC-100-C (DMNet)
    ${dm_rmc_100_c_target_xpath}=                                                            Set Variable
    ...                                                                                      (${dmc_4k_co_hd_apos_empty_slot_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${dm_rmc_100_c_source_xpath}    ${dm_rmc_100_c_target_xpath}
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dm_rmc_100_c_xpath}=                                                                   Set Variable
    ...                                                                                      //div[contains(@id,'DM-RMC-100-C')]
    Wait Until Element Is Visible                                                            xpath:${dm_rmc_100_c_xpath}    timeout=15s
    
    #Step 18 - Add Devices TST-1080, Crestron One, Xpanel and Logics Interlock, And, Route the signals between DM devices using drag and 
    # drop and copy and paste, complete the remaining programming using ctrl + shift + h. Verify for all the parent and child devices 
    # for detailed view context menu features are working as expected.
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
    Verify Device Logic Module Is Open using Double Click                                    Interlock    Interlock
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
    

    #Step 19 - Build the solution (f12) and verify .lpz file is generated.
    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}


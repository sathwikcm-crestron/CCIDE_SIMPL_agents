*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***

# DMNet receivers to fill all 8 slots in DMB-4K-O-C (1-8) â€“ update if device names differ in your library
@{DM_TX_DMNET_LIST}                                                                          DM-TX-200-C-2G (DMNet)
...                                                                                          DM-TX-200-C2-2G (DMNet)
...                                                                                          DM-TX-201-C (DMNet)
...                                                                                          DM-TX-201-C2 (DMNet)
...                                                                                          DM-TX-401-C (DMNet)
...                                                                                          DM-TX-4K-202-C DMNet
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
${SOLUTION_NAME}                                                                             CONSIM_5273
${PROJECT_NAME}                                                                              CONSIM_5273




*** Test Cases ***
Add DM and Configure HDBT Endpoints
    [Tags]                                                                                   regression    hardware    vm2    run2    known_failure_2026_09_25    tag5


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system CP4

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution    
    
    #Step 2 - Add DM- Switches like DM-MD8x8, DM-MD16x16, DM-MD32x32 etc.
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2

    @{DM_SWITCHER_LIST}=                                                                     Create List    DM-MD8x8    DM-MD16x16    DM-MD32x32
    FOR    ${switcher}    IN    @{DM_SWITCHER_LIST}
        Add Device                                                                           ${switcher}    0
        ${switcher_xpath}=                                                                   Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
        ...                                                                                  replacing_value={name}    new_value=${switcher}
        Wait Until Element Is Visible                                                        xpath:${switcher_xpath}    timeout=15s
    END

    #Step 3 - IN DM-MD8x8 switcher, add Input card DMC-C from DM Input cards drag and drop it on the switcher and verify the input card is 
    # added or not.
    ${dm_md8x8_xpath}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-MD8x8
    Expand Tree Node By XPath                                                                ${dm_md8x8_xpath}
    ${dm_md8x8_input1_empty_xpath}=                                                          Set Variable
    ...                                                                                      ${dm_md8x8_xpath}/ancestor::li[1]//div[@id='Input 1: {Empty DM Input Card Expansion Slot}']
    Wait Until Element Is Visible                                                            xpath:${dm_md8x8_input1_empty_xpath}    timeout=15s

    Search Device                                                                            DMC-C
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMC-C
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm_md8x8_input1_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmc_c_input1_xpath}=                                                                   Set Variable
    ...                                                                                      ${dm_md8x8_xpath}/ancestor::li[1]//div[contains(@id,'Input 1:') and contains(@id,'DMC-C') and not(contains(@id,'Advanced'))]
    Wait Until Element Is Visible                                                            xpath:${dmc_c_input1_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm_md8x8_input1_empty_xpath}    timeout=15s

    #Step 4 - Add HDBT Transmitter (DM Endpoint) to the added input card DMC-C and verify if it is added or not.
    Expand Tree Node By XPath                                                                ${dmc_c_input1_xpath}
    ${dmc_c_advanced_xpath}=                                                                 Set Variable
    ...                                                                                      ${dmc_c_input1_xpath}/ancestor::li[1]//div[@id='Input 1: DMC-C Advanced']
    Wait Until Element Is Visible                                                            xpath:${dmc_c_advanced_xpath}    timeout=15s
    Click Element                                                                            xpath:${dmc_c_advanced_xpath}
    Add Device Without Title Verification                                                    HDBT Transmitter (DM Endpoint)    0

    ${hdbt_transmitter_xpath}=                                                               Set Variable
    ...                                                                                      ${dmc_c_advanced_xpath}/ancestor::li[1]//div[contains(@id,'HDBT Transmitter')]
    Wait Until Element Is Visible                                                            xpath:${hdbt_transmitter_xpath}    timeout=15s

    #Step 5 - Add Output card to DM-MD8x8 switcher, drag and drop the DMC-4K-CO-HD from DM Output cards to the Switcher and verify if the 
    # output card is added or not.
    ${dm_md8x8_output_xpath}=                                                                Set Variable
    ...                                                                                      ${dm_md8x8_xpath}/ancestor::li[1]//div[@id='Outputs 1 - 4: DM Outputs']
    Wait Until Element Is Visible                                                            xpath:${dm_md8x8_output_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm_md8x8_output_xpath}
    ${output_empty_slot_xpath}=                                                              Set Variable
    ...                                                                                      ${dm_md8x8_output_xpath}/ancestor::li[1]//div[@id='Outputs 1 - 2: {Empty DM Output Card Expansion Slot}']
    Wait Until Element Is Visible                                                            xpath:${output_empty_slot_xpath}    timeout=15s

    Search Device                                                                            DMC-4K-CO-HD
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMC-4K-CO-HD
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${output_empty_slot_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmc_4k_co_hd_xpath}=                                                                   Set Variable
    ...                                                                                      ${dm_md8x8_output_xpath}/ancestor::li[1]//div[contains(@id,'Outputs') and contains(@id,'DMC-4K-CO-HD')]
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_co_hd_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${output_empty_slot_xpath}    timeout=15s
    # Re-anchor to absolute xpath so Expand Tree Node By XPath resolves ancestor::li correctly
    # Include 'Outputs' to exclude the blocked 'IP-ID-07: (in use by) DMC-4K-CO-HD' entry at ethernet slot level
    ${dmc_4k_co_hd_xpath}=                                                                   Set Variable
    ...                                                                                      //div[contains(@id,'Outputs') and contains(@id,'DMC-4K-CO-HD')]

    #Step 6 - Add HDBT Receiver (DM Endpoint) to the output card DMC-4K-CO-HD and verify if the device is added or not.
    # DM-MD8x8 and its Outputs group may have collapsed after the drag-drop tree refresh
    Expand Tree Node By XPath                                                                ${dm_md8x8_xpath}
    Expand Tree Node By XPath                                                                //div[@id='Outputs 1 - 4: DM Outputs']
    Sleep                                                                                    1s
    Scroll Project Explorer Container Input Based                                            100
    Scroll Element Into View                                                                 xpath:${dmc_4k_co_hd_xpath}
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_co_hd_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmc_4k_co_hd_xpath}
    ${dmc_4k_co_hd_output1_xpath}=                                                           Set Variable
    ...                                                                                      ${dmc_4k_co_hd_xpath}/ancestor::li[1]//div[@id='Output 1: DMC-4K-CO-HD Output 1']
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_co_hd_output1_xpath}    timeout=15s
    Click Element                                                                            xpath:${dmc_4k_co_hd_output1_xpath}
    Add Device Without Title Verification                                                    HDBT Receiver (DM Endpoint)    0

    ${hdbt_receiver_xpath}=                                                                  Set Variable
    ...                                                                                      ${dmc_4k_co_hd_output1_xpath}/ancestor::li[1]//div[contains(@id,'HDBT Receiver')]
    Wait Until Element Is Visible                                                            xpath:${hdbt_receiver_xpath}    timeout=15s

    #Step 7 - After Adding HDBT Receiver and Transmitter, Verify the specific IPIDs are blocked and displayed in the programming tree
    ${blocked_dmc_c_xpath}=                                                                  Set Variable    //div[contains(@id,'(in use by) DMC-C')]
    ${blocked_dmc_4k_co_hd_xpath}=                                                           Set Variable    //div[contains(@id,'(in use by) DMC-4K-CO-HD')]
    Wait Until Element Is Visible                                                            xpath:${blocked_dmc_c_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${blocked_dmc_4k_co_hd_xpath}    timeout=15s
    ${blocked_tx_id}=                                                                        Get Element Attribute    xpath:${blocked_dmc_c_xpath}    id
    Log                                                                                      HDBT Transmitter blocked IP-ID entry: ${blocked_tx_id}    console=yes
    Should Contain                                                                           ${blocked_tx_id}    IP-ID-
    ${blocked_rx_id}=                                                                        Get Element Attribute    xpath:${blocked_dmc_4k_co_hd_xpath}    id
    Log                                                                                      HDBT Receiver blocked IP-ID entry: ${blocked_rx_id}    console=yes
    Should Contain                                                                           ${blocked_rx_id}    IP-ID-

    #Step 8 - Add DM Switchers (DM-MD128x128, DM-MD64x64) and verify they are getting added or not.
    Add Device                                                                               DM-MD128x128    0
    ${dm_md128x128_xpath}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-MD128x128
    Wait Until Element Is Visible                                                            xpath:${dm_md128x128_xpath}    timeout=15s

    Add Device                                                                               DM-MD64x64    0
    ${dm_md64x64_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-MD64x64
    Wait Until Element Is Visible                                                            xpath:${dm_md64x64_xpath}    timeout=15s

    #Step 9 - In DM-MD128x128, Expand Input blades: 1: DM128x128 Input Blades, From DM Input blades drag DMB-4k-I-C (1-8)
    # (Note: 1-8 is important, drop on the slot that says the same number). Verify the Input blade is added or not.
    Click Element                                                                            xpath:${dm_md128x128_xpath}
    Expand Tree Node By XPath                                                                ${dm_md128x128_xpath}
    ${dm128_input_blade_row1_xpath}=                                                          Set Variable
    ...                                                                                      ${dm_md128x128_xpath}/ancestor::li[1]//div[@id='Input Blades-01: DM128x128 Input Blades']
    Wait Until Element Is Visible                                                            xpath:${dm128_input_blade_row1_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm128_input_blade_row1_xpath}

    ${dm128_input_slot_1_8_empty_xpath}=                                                      Set Variable
    ...                                                                                      ${dm128_input_blade_row1_xpath}/ancestor::li[1]//div[@id='Input Blade-01: {Empty DM Input Blade Cardslot for inputs 1-8}']
    Wait Until Element Is Visible                                                            xpath:${dm128_input_slot_1_8_empty_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-I-C (1-8)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-I-C (1-8)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm128_input_slot_1_8_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmb_4k_i_c_1_8_xpath}=                                                                 Set Variable
    ...                                                                                      ${dm128_input_blade_row1_xpath}/ancestor::li[1]//div[contains(@id,'Input Blade-01:') and contains(@id,'DMB-4K-I-C')]
    Wait Until Element Is Visible                                                            xpath:${dmb_4k_i_c_1_8_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm128_input_slot_1_8_empty_xpath}    timeout=15s
    # Re-anchor to absolute xpath so Expand Tree Node By XPath resolves ancestor::li correctly
    ${dmb_4k_i_c_1_8_xpath}=                                                                 Set Variable    //div[contains(@id,'Input Blade-01:') and contains(@id,'DMB-4K-I-C')]

    #Step 10 - In the added Input blade DMB-4k-I-C (1-8), expand and verify there are empty slots or not.
    Expand Tree Node By XPath                                                                ${dmb_4k_i_c_1_8_xpath}
    ${dmb_i_c_1_8_empty_slot_xpath}=                                                         Set Variable
    ...                                                                                      ${dmb_4k_i_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:${dmb_i_c_1_8_empty_slot_xpath}    timeout=15s
    ${empty_tx_slot_count}=                                                                  Get Element Count    xpath:${dmb_i_c_1_8_empty_slot_xpath}
    Should Be True                                                                           ${empty_tx_slot_count} > 0
    ...                                                                                      msg=No empty slots found in DMB-4K-I-C (1-8)

    #Step 11 - In DM Transmitters, Add all devices that end with (DMNet) to the empty slots in the input blade DMB-4k-I-C (1-8).
    Click Element                                                                            xpath:${dmb_4k_i_c_1_8_xpath}
    FOR    ${tx_device}    IN    @{DM_TX_DMNET_LIST}
        ${tx_empty_exists}=                                                                  Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  xpath:${dmb_i_c_1_8_empty_slot_xpath}
        Exit For Loop If                                                                     not ${tx_empty_exists}
        Add Device Without Title Verification                                                ${tx_device}    0
        Sleep                                                                                2s
    END
    #${tx_empty_remaining}=                                                                   Get Element Count    xpath:${dmb_i_c_1_8_empty_slot_xpath}
    #Should Be Equal As Integers                                                              ${tx_empty_remaining}    0
    #...                                                                                      msg=Not all transmitter slots were filled in DMB-4K-I-C (1-8)

    #Step 12 - In DM-MD128x128, Expand Output blades: 1: DM128x128 Output Blades, drag DMB-4k-O-C (1-8) to output blade : 1(1-8).
    Click Element                                                                            xpath:${dm_md128x128_xpath}
    ${dm128_output_blade_row1_xpath}=                                                        Set Variable
    ...                                                                                      ${dm_md128x128_xpath}/ancestor::li[1]//div[@id='Output Blades-02: DM128x128 Output Blades']
    Scroll Project Explorer Container Input Based                                            700
    Wait Until Element Is Visible                                                            xpath:${dm128_output_blade_row1_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm128_output_blade_row1_xpath}

    ${dm128_output_slot_1_8_empty_xpath}=                                                     Set Variable
    ...                                                                                      ${dm128_output_blade_row1_xpath}/ancestor::li[1]//div[@id='Output Blade-01: {Empty DM Output Blade Cardslot for outputs 1-8}']
    Wait Until Element Is Visible                                                            xpath:${dm128_output_slot_1_8_empty_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-O-C (1-8)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-O-C (1-8)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm128_output_slot_1_8_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmb_4k_o_c_1_8_xpath}=                                                                 Set Variable
    ...                                                                                      ${dm128_output_blade_row1_xpath}/ancestor::li[1]//div[contains(@id,'Output Blade-01:') and contains(@id,'DMB-4K-O-C')]
    Wait Until Element Is Visible                                                            xpath:${dmb_4k_o_c_1_8_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm128_output_slot_1_8_empty_xpath}    timeout=15s
    # Re-anchor to absolute xpath so Expand Tree Node By XPath resolves ancestor::li correctly
    ${dmb_4k_o_c_1_8_xpath}=                                                                 Set Variable    //div[contains(@id,'Output Blade-01:') and contains(@id,'DMB-4K-O-C')]

    #Step 13 - In the added Output blade DMB-4k-O-C (1-8), expand and verify there are empty slots or not.
    Expand Tree Node By XPath                                                                ${dmb_4k_o_c_1_8_xpath}
    ${dmb_o_c_1_8_empty_slot_xpath}=                                                         Set Variable
    ...                                                                                      ${dmb_4k_o_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:${dmb_o_c_1_8_empty_slot_xpath}    timeout=15s
    ${empty_rx_slot_count}=                                                                  Get Element Count    xpath:${dmb_o_c_1_8_empty_slot_xpath}
    Should Be True                                                                           ${empty_rx_slot_count} > 0
    ...                                                                                      msg=No empty slots found in DMB-4K-O-C (1-8)

    #Step 14 - In DM Receivers, Add all devices that end with (DMNet) to the empty slots in the output blade DMB-4k-O-C (1-8).
    Click Element                                                                            xpath:${dmb_4k_o_c_1_8_xpath}
    FOR    ${rx_device}    IN    @{DM_RX_DMNET_LIST}
        ${rx_empty_exists}=                                                                  Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  xpath:${dmb_o_c_1_8_empty_slot_xpath}
        Exit For Loop If                                                                     not ${rx_empty_exists}
        Add Device Without Title Verification                                                ${rx_device}    0
        Sleep                                                                                2s
    END
    #${rx_empty_remaining}=                                                                   Get Element Count    xpath:${dmb_o_c_1_8_empty_slot_xpath}
    #Should Be Equal As Integers                                                              ${rx_empty_remaining}    0
    #...                                                                                      msg=Not all receiver slots were filled in DMB-4K-O-C (1-8)

    #Step 15 - For the DM Switcher DM-MD128x128, add multiple input blades: DMB-4k-I-C(17-24) to the third input slot (17-24).
    ${dm128_input_slot_17_24_empty_xpath}=                                                    Set Variable
    ...                                                                                      ${dm128_input_blade_row1_xpath}/ancestor::li[1]//div[@id='Input Blade-03: {Empty DM Input Blade Cardslot for inputs 17-24}']
    Wait Until Element Is Visible                                                            xpath:${dm128_input_slot_17_24_empty_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-I-C (17-24)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-I-C (17-24)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm128_input_slot_17_24_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmb_4k_i_c_17_24_xpath}=                                                               Set Variable
    ...                                                                                      ${dm128_input_blade_row1_xpath}/ancestor::li[1]//div[contains(@id,'Input Blade-03:') and contains(@id,'DMB-4K-I-C')]
    Wait Until Element Is Visible                                                            xpath:${dmb_4k_i_c_17_24_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm128_input_slot_17_24_empty_xpath}    timeout=15s
    # Re-anchor to absolute xpath so Expand Tree Node By XPath resolves ancestor::li correctly
    ${dmb_4k_i_c_17_24_xpath}=                                                               Set Variable    //div[contains(@id,'Input Blade-03:') and contains(@id,'DMB-4K-I-C')]

    #Step 16 - For the DM Switcher DM-MD128x128, add multiple output blades: DMB-4k-O-C(17-24) to the third output slot (17-24).
    ${dm128_output_slot_17_24_empty_xpath}=                                                   Set Variable
    ...                                                                                      ${dm128_output_blade_row1_xpath}/ancestor::li[1]//div[@id='Output Blade-03: {Empty DM Output Blade Cardslot for outputs 17-24}']
    Wait Until Element Is Visible                                                            xpath:${dm128_output_slot_17_24_empty_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-O-C (17-24)
    ${SOURCE_ELEMENT_ID}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-O-C (17-24)
    ${TARGET_ELEMENT_ID}=                                                                    Set Variable    ${dm128_output_slot_17_24_empty_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot

    ${dmb_4k_o_c_17_24_xpath}=                                                               Set Variable
    ...                                                                                      ${dm128_output_blade_row1_xpath}/ancestor::li[1]//div[contains(@id,'Output Blade-03:') and contains(@id,'DMB-4K-O-C')]
    Wait Until Element Is Visible                                                            xpath:${dmb_4k_o_c_17_24_xpath}    timeout=15s
    Wait Until Element Is Not Visible                                                        xpath:${dm128_output_slot_17_24_empty_xpath}    timeout=15s
    # Re-anchor to absolute xpath so Expand Tree Node By XPath resolves ancestor::li correctly
    ${dmb_4k_o_c_17_24_xpath}=                                                               Set Variable    //div[contains(@id,'Output Blade-03:') and contains(@id,'DMB-4K-O-C')]

    #Step 17 - Choose any Input blade added in the Switcher, and add any device from DM Transmitters that ends with "DMNet".
    Expand Tree Node By XPath                                                                ${dmb_4k_i_c_17_24_xpath}
    ${dmb_17_24_tx_empty_slot_xpath}=                                                         Set Variable
    ...                                                                                      ${dmb_4k_i_c_17_24_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmb_17_24_tx_empty_slot_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${dmb_17_24_tx_empty_slot_xpath})[1]
    Add Device Without Title Verification                                                    ${DM_TX_DMNET_LIST}[0]    0

    ${dmb_17_24_tx_added_xpath}=                                                             Set Variable
    ...                                                                                      ${dmb_4k_i_c_17_24_xpath}/ancestor::li[1]//div[not(contains(@id,'{Empty')) and contains(@id,'Slot-')]
    Wait Until Element Is Visible                                                            xpath:${dmb_17_24_tx_added_xpath}    timeout=15s

    #Step 18 - Choose any output blade added in the Switcher, and add any device from DM Receivers that ends with "DMNet".
    Expand Tree Node By XPath                                                                ${dmb_4k_o_c_17_24_xpath}
    ${dmb_17_24_rx_empty_slot_xpath}=                                                         Set Variable
    ...                                                                                      ${dmb_4k_o_c_17_24_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmb_17_24_rx_empty_slot_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${dmb_17_24_rx_empty_slot_xpath})[1]
    Add Device Without Title Verification                                                    ${DM_RX_DMNET_LIST}[0]    0

    ${dmb_17_24_rx_added_xpath}=                                                             Set Variable
    ...                                                                                      ${dmb_4k_o_c_17_24_xpath}/ancestor::li[1]//div[not(contains(@id,'{Empty')) and contains(@id,'Slot-')]
    Wait Until Element Is Visible                                                            xpath:${dmb_17_24_rx_added_xpath}    timeout=15s

    #Step 19 - Verify all the context menu features work for devices added (hardware tree context menu features: Add device, Paste, copy, 
    # paste programming etc. ) Add Devices TST-1080, Crestron One, Xpanel and Logics Interlock, And, Route the signals between the DM 
    # devices using copy & paste and drag and drop signals within the detailed view and with other detailed views. Verify all the detailed 
    # view context menu features works as expected in the DM Devices.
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
    
    #Step 20 - Build the solution (f12) and verify .lpz file is generated.
    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}


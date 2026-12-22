*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***

#${PROJECT_NAME}                                                                              DM_One
${legacy_lpz_path}                                                                           ${EXECDIR}/Data/LPZ/DM_One/DM_One.lpz
${legacy_lpz_debug_file_path}                                                                ${EXECDIR}/Data/LPZ/DM_One/dump/DM_One_SymbolDebugDump.txt

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4569
${PROJECT_NAME}                                                                              CONSIM_4569


*** Test Cases ***
DM Devices Dump Utility
    [Tags]                                                                                   regression    hardware    vm2    run1    known_failure_2026_09_25    tag1


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a SIMPL program with CP4N

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    
    #Step 2 - Add DMNet, DMEndpoints, DM Standalone, AudioNet Device below: DMNet: DM-MD128x128-> Input Blade: DMB-4K-I-C (1-8)
    # -> Transmitter: DM-TX-200-C-2G-> Child Device: DM-TT-1XX. Output Blade: DMB-4K-O-C (1-8)-> Transmitter: DM-RMC-100-C (DMNet)
    # DMEndPoint: DM-MD8x8Ã¢â€ â€™ Input Card: DMC-4K-CÃ¢â€ â€™ Transmitter: DM-TX-200-C-2G (DM Endpoint)Ã¢â€ â€™ Output Card: DMC-4K-CO-HD
    # Ã¢â€ â€™ Receiver: DM-RMC-100-C (DM Endpoint)
    # DM Standalone: DM-TX-200-C-2G: Directly under ethernet slot.
    # AudioNet: CEN-TRACKÃ¢â€ â€™ ATC - AUDIONET (CEN-TRACK)
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop.js

    # --- DMNet: DM-MD128x128 -> Input Blade DMB-4K-I-C (1-8) -> Transmitter DM-TX-200-C-2G -> Child DM-TT-1XX
    #     Output Blade DMB-4K-O-C (1-8) -> Receiver DM-RMC-100-C (DMNet)
    Add Device                                                                               DM-MD128x128    0
    ${dm128_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-MD128x128
    Wait Until Element Is Visible                                                            xpath:${dm128_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           DM-MD128x128
    Sleep                                                                                    0.5s
    Expand Tree Node By XPath                                                                ${dm128_xpath}

    ${dm128_input_blade_xpath}=                                                              Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm128_xpath}    Input Blades-01: DM128x128 Input Blades
    Wait Until Element Is Visible                                                            xpath:${dm128_input_blade_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm128_input_blade_xpath}
    ${dm128_input_slot_1_8_xpath}=                                                           Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm128_input_blade_xpath}    Input Blade-01: {Empty DM Input Blade Cardslot for inputs 1-8}
    Wait Until Element Is Visible                                                            xpath:${dm128_input_slot_1_8_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-I-C (1-8)
    ${dmnet_input_blade_source_xpath}=                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-I-C (1-8)
    ${dmnet_input_blade_target_xpath}=                                                       Set Variable    ${dm128_input_slot_1_8_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${dmnet_input_blade_source_xpath}    ${dmnet_input_blade_target_xpath}
    Sleep                                                                                    5s
    Generate Names to Signal using Control Shift H                                           DMB-4K-I-C (1-8)
    Sleep                                                                                    0.5s
    ${dmb_i_c_1_8_xpath}=                                                                    Set Variable    //div[contains(@id,'Input Blade-01:') and contains(@id,'DMB-4K-I-C')]
    Wait Until Element Is Visible                                                            xpath:${dmb_i_c_1_8_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmb_i_c_1_8_xpath}
    ${dmb_i_c_1_8_empty_xpath}=                                                              Set Variable    ${dmb_i_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmb_i_c_1_8_empty_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${dmb_i_c_1_8_empty_xpath})[1]
    Add Device Without Title Verification                                                    DM-TX-200-C-2G (DMNet)    0
    ${dmnet_tx_xpath}=                                                                       Set Variable    ${dmb_i_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'DM-TX-200-C-2G')]
    Wait Until Element Is Visible                                                            xpath:${dmnet_tx_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           DM-TX-200-C-2G
    
    Expand Tree Node By XPath                                                                ${dmnet_tx_xpath}
    Generate Names to Signal using Control Shift H                                           C2I-DMTX200-C-2G-HDMI
    Sleep                                                                                    0.5s
    Generate Names to Signal using Control Shift H                                           C2I-DMTX200-C-2G-VGA
    Sleep                                                                                    0.5s
    
    ${dmnet_tx_empty_xpath}=                                                                 Set Variable    ${dmnet_tx_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmnet_tx_empty_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${dmnet_tx_empty_xpath})[1]
    Add Device Without Title Verification                                                    DM-TT-1XX    0
    ${dmnet_child_xpath}=                                                                    Set Variable    ${dmnet_tx_xpath}/ancestor::li[1]//div[contains(@id,'DM-TT-1XX')]
    Wait Until Element Is Visible                                                            xpath:${dmnet_child_xpath}    timeout=15s
    
    ${dm128_output_blade_xpath}=                                                             Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm128_xpath}    Output Blades-02: DM128x128 Output Blades
    Scroll Project Explorer Container Input Based                                            700
    Wait Until Element Is Visible                                                            xpath:${dm128_output_blade_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm128_output_blade_xpath}
    ${dm128_output_slot_1_8_xpath}=                                                          Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm128_output_blade_xpath}    Output Blade-01: {Empty DM Output Blade Cardslot for outputs 1-8}
    Wait Until Element Is Visible                                                            xpath:${dm128_output_slot_1_8_xpath}    timeout=15s

    Search Device                                                                            DMB-4K-O-C (1-8)
    ${dmnet_output_blade_source_xpath}=                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMB-4K-O-C (1-8)
    ${dmnet_output_blade_target_xpath}=                                                      Set Variable    ${dm128_output_slot_1_8_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${dmnet_output_blade_source_xpath}    ${dmnet_output_blade_target_xpath}
    Sleep                                                                                    5s
    ${dmb_o_c_1_8_xpath}=                                                                    Set Variable    //div[contains(@id,'Output Blade-01:') and contains(@id,'DMB-4K-O-C')]
    Wait Until Element Is Visible                                                            xpath:${dmb_o_c_1_8_xpath}    timeout=15s
    Click On Save in ToolBar Menu
    # Double-click expands the blade and lands on its empty receiver slot (opens Add Device); single-click + shortcut instead.
    Generate Names to Signal using Control Shift H with XAPTH Match                          DMB-4K-O-C (1-8)    logic_xpath=xpath:${dmb_o_c_1_8_xpath}
    
    Expand Tree Node By XPath                                                                ${dmb_o_c_1_8_xpath}
    ${dmb_o_c_1_8_empty_xpath}=                                                              Set Variable    ${dmb_o_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmb_o_c_1_8_empty_xpath})[1]    timeout=15s

    Search Device                                                                            DM-RMC-100-C (DMNet)
    ${dmnet_rx_source_xpath}=                                                                Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-RMC-100-C (DMNet)
    ${dmnet_rx_target_xpath}=                                                                Set Variable    (${dmb_o_c_1_8_empty_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${dmnet_rx_source_xpath}    ${dmnet_rx_target_xpath}
    Sleep                                                                                    5s
    ${dmnet_rx_xpath}=                                                                       Set Variable    ${dmb_o_c_1_8_xpath}/ancestor::li[1]//div[contains(@id,'DM-RMC-100-C')]
    Wait Until Element Is Visible                                                            xpath:${dmnet_rx_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           DM-RMC-100-C

    Expand Tree Node By XPath                                                                ${dmnet_rx_xpath}
    ${dmnet_rx_com_slot_xpath}=                                                              Set Variable    ${dmnet_rx_xpath}/ancestor::li[1]//div[@id='Slot-01: C2I-DMRMC100-COM1-232']
    Wait Until Element Is Visible                                                            xpath:${dmnet_rx_com_slot_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmnet_rx_com_slot_xpath}
    ${dmnet_rx_com_driver_xpath}=                                                            Set Variable    ${dmnet_rx_com_slot_xpath}/ancestor::li[1]//div[@id='COM-01: DM-RMC Two-way serial driver']
    Wait Until Element Is Visible                                                            xpath:${dmnet_rx_com_driver_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           DM-RMC Two-way serial driver
    
    
    # --- DMEndpoint: DM-MD8x8 -> Input Card DMC-4K-C -> Transmitter DM-TX-200-C-2G (DM Endpoint)
    #     Output Card DMC-4K-CO-HD -> Receiver DM-RMC-100-C (DM Endpoint)
    Add Device                                                                               DM-MD8x8    0
    ${dm8x8_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-MD8x8
    Wait Until Element Is Visible                                                            xpath:${dm8x8_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H with XAPTH Match                          IP-ID-04: DM-MD8x8
    
    Expand Tree Node By XPath                                                                ${dm8x8_xpath}
    ${dm8x8_input_slot_xpath}=                                                               Set Variable    ${dm8x8_xpath}/ancestor::li[1]//div[@data-rideid='{Empty DM Input Card Expansion Slot}' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:(${dm8x8_input_slot_xpath})[1]    timeout=15s

    Search Device                                                                            DMC-4K-C
    ${dmendpoint_input_source_xpath}=                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMC-4K-C
    ${dmendpoint_input_target_xpath}=                                                        Set Variable    (${dm8x8_input_slot_xpath})[1]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${dmendpoint_input_source_xpath}    ${dmendpoint_input_target_xpath}
    Sleep                                                                                    5s
    ${dmc_4k_c_xpath}=                                                                       Set Variable    ${dm8x8_xpath}/ancestor::li[1]//div[contains(@id,'DMC-4K-C') and not(contains(@id,'{Empty'))]
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_c_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmc_4k_c_xpath}
    Generate Names to Signal using Control Shift H                                           DMC-4K-C Advanced

    ${dmc_4k_c_advanced_xpath}=                                                              Set Variable    ${dmc_4k_c_xpath}/ancestor::li[1]//div[@data-rideid='DMC-4K-C Advanced' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_c_advanced_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmc_4k_c_advanced_xpath}
    ${dmc_4k_c_empty_xpath}=                                                                 Set Variable    ${dmc_4k_c_advanced_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmc_4k_c_empty_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${dmc_4k_c_empty_xpath})[1]
    Add Device Without Title Verification                                                    DM-TX-200-C-2G (DM Endpoint)    0
    ${dmendpoint_tx_xpath}=                                                                  Set Variable    ${dmc_4k_c_advanced_xpath}/ancestor::li[1]//div[@data-rideid='DM-TX-200-C-2G' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dmendpoint_tx_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           Input 1: DM-TX-200-C-2G

    Expand Tree Node By XPath                                                                ${dmendpoint_tx_xpath}
    ${dmendpoint_tx_hdmi_xpath}=                                                             Set Variable    ${dmendpoint_tx_xpath}/ancestor::li[1]//div[@data-rideid='C2I-DMTX200-C-2G-HDMI' and @data-ridetype='Simpl.Base.ProjectItem']
    ${dmendpoint_tx_vga_xpath}=                                                              Set Variable    ${dmendpoint_tx_xpath}/ancestor::li[1]//div[@data-rideid='C2I-DMTX200-C-2G-VGA' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dmendpoint_tx_hdmi_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${dmendpoint_tx_vga_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H with XAPTH Match                          Slot-02: C2I-DMTX200-C-2G-HDMI    logic_xpath=xpath:${dmendpoint_tx_hdmi_xpath}
    Generate Names to Signal using Control Shift H with XAPTH Match                          Slot-03: C2I-DMTX200-C-2G-VGA     logic_xpath=xpath:${dmendpoint_tx_vga_xpath}
    
    
    ${dm8x8_outputs_xpath}=                                                                  Set Variable    ${dm8x8_xpath}/ancestor::li[1]//div[@id='Outputs 1 - 4: DM Outputs']
    Wait Until Element Is Visible                                                            xpath:${dm8x8_outputs_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm8x8_outputs_xpath}
    ${dm8x8_output_slot_xpath}=                                                              Set Variable    ${dm8x8_outputs_xpath}/ancestor::li[1]//div[contains(@id,'{Empty DM Output Card Expansion Slot')]
    Wait Until Element Is Visible                                                            xpath:(${dm8x8_output_slot_xpath})[1]    timeout=15s

    Search Device                                                                            DMC-4K-CO-HD
    ${dmendpoint_output_source_xpath}=                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMC-4K-CO-HD
    ${dmendpoint_output_target_xpath}=                                                        Set Variable    (${dm8x8_output_slot_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${dmendpoint_output_source_xpath}    ${dmendpoint_output_target_xpath}
    Sleep                                                                                    5s
    ${dmc_4k_co_hd_xpath}=                                                                   Set Variable    ${dm8x8_xpath}/ancestor::li[1]//div[contains(@id,'DMC-4K-CO-HD')]
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_co_hd_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           Output 1: DMC-4K-CO-HD Output 1
    
    Expand Tree Node By XPath                                                                ${dmc_4k_co_hd_xpath}
    ${dmc_4k_co_hd_output1_xpath}=                                                           Set Variable    ${dmc_4k_co_hd_xpath}/ancestor::li[1]//div[@id='Output 1: DMC-4K-CO-HD Output 1']
    Wait Until Element Is Visible                                                            xpath:${dmc_4k_co_hd_output1_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmc_4k_co_hd_output1_xpath}
    ${dmc_4k_co_hd_empty_xpath}=                                                             Set Variable    ${dmc_4k_co_hd_output1_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${dmc_4k_co_hd_empty_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${dmc_4k_co_hd_empty_xpath})[1]
    Add Device Without Title Verification                                                    DM-RMC-100-C (DM Endpoint)    0
    ${dmendpoint_rx_xpath}=                                                                  Set Variable    ${dmc_4k_co_hd_output1_xpath}/ancestor::li[1]//div[@data-rideid='DM-RMC-100-C' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dmendpoint_rx_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           IP-ID-05: Output 1: DM-RMC-100-C

    Expand Tree Node By XPath                                                                ${dmendpoint_rx_xpath}
    ${dmendpoint_rx_com_slot_xpath}=                                                         Set Variable    //div[@id='Slot-01: C2I-DMRMC100-COM1-232']
    Wait Until Element Is Visible                                                            xpath:${dmendpoint_rx_com_slot_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dmendpoint_rx_com_slot_xpath}
    ${dmendpoint_rx_com_driver_xpath}=                                                       Set Variable    ${dmendpoint_rx_com_slot_xpath}/ancestor::li[1]//div[@id='COM-01: DM-RMC Two-way serial driver']
    Wait Until Element Is Visible                                                            xpath:${dmendpoint_rx_com_driver_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H with XAPTH Match                          COM-01: DM-RMC Two-way serial driver        ${dmendpoint_rx_com_driver_xpath}    

   Generate Names to Signal using Control Shift H                                            Output 2: DMC-4K-CO-HD Output 2 
    
    # --- DM Standalone: DM-TX-200-C-2G directly under ethernet slot.
    @{standalone_devices}=                                                                   Create List    DM-TX-200-C-2G
    Add Devices                                                                              @{standalone_devices}
    Generate Names to Signal using Control Shift H                                           IP-ID-06: DM-TX-200-C-2G
    
    # --- AudioNet: CEN-TRACK -> ATC-AUDIONET (CEN-TRACK)
    @{audionet_devices}=                                                                     Create List    CEN-TRACK
    Add Devices                                                                              @{audionet_devices}
    ${cen_track_xpath}=                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=CEN-TRACK
    Wait Until Element Is Visible                                                            xpath:${cen_track_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H with XAPTH Match                          IP-ID-07: CEN-TRACK
    
    Click Element                                                                            xpath:${cen_track_xpath}
    Add Device                                                                               ATC-AUDIONET (CEN-TRACK)    0
    ${atc_audionet_xpath}=                                                                   Set Variable    ${cen_track_xpath}/ancestor::li[1]//div[@data-rideid='ATC-AUDIONET (CEN-TRACK)' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${atc_audionet_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${atc_audionet_xpath}
    ${atc_audionet_control_xpath}=                                                           Set Variable    ${atc_audionet_xpath}/ancestor::li[1]//div[@data-rideid='ATC-AUDIONET CONTROL' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${atc_audionet_control_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${atc_audionet_control_xpath}
    ${atc_audionet_transport_xpath}=                                                         Set Variable    ${atc_audionet_control_xpath}/ancestor::li[1]//div[@data-rideid='ATC-AUDIONET Transport Controls' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${atc_audionet_transport_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           ATC-AUDIONET Transport Controls
    ${cen_track_system_controls_xpath}=                                                      Set Variable    ${cen_track_xpath}/ancestor::li[1]//div[@data-rideid='CEN-TRACK System Controls' and @data-ridetype='Simpl.Base.ProjectItem']
    Scroll Project Explorer Container Input Based                                            200
    Wait Until Element Is Visible                                                            xpath:${cen_track_system_controls_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           CEN-TRACK System Controls
    
    #Step 3 - Add TSW -1070, 3 logics (IL, MSSEND, Analog Init)
    #Step 4 - Give signal names to all dm devices.
    @{step3_devices}=                                                                        Create List    TSW-1070
    Add Devices                                                                              @{step3_devices}
    
    @{step3_logics}=                                                                         Create List    Interlock    Multiple Serial Send    Analog Initialize
    Add Logic using Double Click                                                             @{step3_logics}


    #Step 5 - Do necessary routing for DM devices with different touchpanels and logics.
    # Double-click expands TSW-1070 and can land on 'TSW-1070 Buttons'; open the exact device node via Show Detail.
    ${tsw_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=TSW-1070
    Wait Until Element Is Visible                                                            xpath:${tsw_xpath}    timeout=15s
    Scroll Element Into View                                                                 xpath:${tsw_xpath}
    Click Element                                                                            xpath:${tsw_xpath}
    Open Context Menu                                                                        xpath:${tsw_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Verify Device Logic Module Is Open using Context Menu                                    TSW-1070        TSW-1070
    ${tsw_signal_xpath}=                                                                     Dynamic XPath Change for Signals    TSW-1070    I1L1
    Wait Until Element Is Visible                                                            xpath:${tsw_signal_xpath}    timeout=15s
    Add Signal name to Logic                                                                 TSW-1070    I1L1    DIGITAL_OUTPUT_JOIN_1
    Add Signal name to Logic                                                                 TSW-1070    I1L2    DIGITAL_OUTPUT_JOIN_2
    Add Signal name to Logic                                                                 TSW-1070    I1L3    DIGITAL_OUTPUT_JOIN_3
    Add Signal name to Logic                                                                 TSW-1070    I1L4    DIGITAL_OUTPUT_JOIN_4
    Add Signal name to Logic                                                                 TSW-1070    I1L5    DIGITAL_OUTPUT_JOIN_5
    Add Signal name to Logic                                                                 TSW-1070    I1L6    DIGITAL_OUTPUT_JOIN_11
    Add Signal name to Logic                                                                 TSW-1070    I1L7    DIGITAL_OUTPUT_JOIN_13
    Add Signal name to Logic                                                                 TSW-1070    I1L8    DIGITAL_OUTPUT_JOIN_15
    Add Signal name to Logic                                                                 TSW-1070    I1L9    DIGITAL_OUTPUT_JOIN_17
    Add Signal name to Logic                                                                 TSW-1070    I1LA    DIGITAL_OUTPUT_JOIN_19
    Add Signal name to Logic                                                                 TSW-1070    I1LB    DIGITAL_OUTPUT_JOIN_20
    Add Signal name to Logic                                                                 TSW-1070    I1LC    DIGITAL_OUTPUT_JOIN_21
    Add Signal name to Logic                                                                 TSW-1070    I1LD    DIGITAL_OUTPUT_JOIN_22
    Add Signal name to Logic                                                                 TSW-1070    I1LE    DIGITAL_OUTPUT_JOIN_23
    Add Signal name to Logic                                                                 TSW-1070    I1LF    DIGITAL_OUTPUT_JOIN_25
    
    Add Signal name to Logic                                                                 TSW-1070    O1L1    DIGITAL_INPUT_JOIN_1
    Add Signal name to Logic                                                                 TSW-1070    O1L2    DIGITAL_INPUT_JOIN_2
    Add Signal name to Logic                                                                 TSW-1070    O1L3    DIGITAL_INPUT_JOIN_3
    Add Signal name to Logic                                                                 TSW-1070    O1L4    DIGITAL_INPUT_JOIN_4
    Add Signal name to Logic                                                                 TSW-1070    O1L5    DIGITAL_INPUT_JOIN_5
    Add Signal name to Logic                                                                 TSW-1070    O1L6    DIGITAL_INPUT_JOIN_6
    Add Signal name to Logic                                                                 TSW-1070    O1L7    DIGITAL_INPUT_JOIN_7
    Add Signal name to Logic                                                                 TSW-1070    O1L8    DIGITAL_INPUT_JOIN_8
    Add Signal name to Logic                                                                 TSW-1070    O1L9    DIGITAL_INPUT_JOIN_9
    Add Signal name to Logic                                                                 TSW-1070    O1LA    DIGITAL_INPUT_JOIN_10
    Add Signal name to Logic                                                                 TSW-1070    O1LB    DIGITAL_INPUT_JOIN_12
    Add Signal name to Logic                                                                 TSW-1070    O1LC    DIGITAL_INPUT_JOIN_13
    Add Signal name to Logic                                                                 TSW-1070    O1LD    DIGITAL_INPUT_JOIN_15
    Add Signal name to Logic                                                                 TSW-1070    O1LE    DIGITAL_INPUT_JOIN_16
    Add Signal name to Logic                                                                 TSW-1070    O1LF    DIGITAL_INPUT_JOIN_17
    Add Signal name to Logic                                                                 TSW-1070    O1L10    DIGITAL_INPUT_JOIN_19
    Add Signal name to Logic                                                                 TSW-1070    O1L11    DIGITAL_INPUT_JOIN_20
    Add Signal name to Logic                                                                 TSW-1070    O1L12    DIGITAL_INPUT_JOIN_21
    
    Add Signal Name to Device                                                                Analog    I2L1    TSW-1070    ANALOG_OUTPUT_JOIN_3
    Add Signal Name to Device                                                                Analog    I2L2    TSW-1070    ANALOG_OUTPUT_JOIN_4
    Add Signal Name to Device                                                                Analog    I2L3    TSW-1070    ANALOG_OUTPUT_JOIN_105
    Add Signal Name to Device                                                                Analog    I2L4    TSW-1070    ANALOG_OUTPUT_JOIN_559
    Add Signal Name to Device                                                                Analog    I2L5    TSW-1070    ANALOG_OUTPUT_JOIN_560
    
    Add Signal Name to Device                                                                Analog    O2L1    TSW-1070    ANALOG_INPUT_JOIN_1
    Add Signal Name to Device                                                                Analog    O2L2    TSW-1070    ANALOG_INPUT_JOIN_2
    Add Signal Name to Device                                                                Analog    O2L3    TSW-1070    ANALOG_INPUT_JOIN_3
    Add Signal Name to Device                                                                Analog    O2L4    TSW-1070    ANALOG_INPUT_JOIN_3
    Add Signal Name to Device                                                                Analog    O2L5    TSW-1070    ANALOG_INPUT_JOIN_4
    
    Close Device Logic Module
    
    Open Device Logic Module                                                                 Interlock
    Verify Device Logic Module Is Open using Double Click                                    Interlock    Interlock
    Add Signal name to Logic                                                                 Interlock    I1L1    DIGITAL_INPUT_JOIN_1
    Add Signal name to Logic                                                                 Interlock    I1L2    DIGITAL_INPUT_JOIN_2
    Add Signal name to Logic                                                                 Interlock    I1L3    DIGITAL_INPUT_JOIN_3
    
    Add Signal name to Logic                                                                 Interlock    O1L1    DIGITAL_OUTPUT_JOIN_1
    Close Device Logic Module
    
    Open Device Logic Module                                                                 Multiple Serial Send
    Verify Device Logic Module Is Open using Double Click                                    Multiple Serial Send    Multiple Serial Send
    Add Signal name to Logic                                                                 Multiple Serial Send    I1L1    DIGITAL_INPUT_JOIN_1
    Add Signal name to Logic                                                                 Multiple Serial Send    O1L1    SERIAL_OUTPUT_JOIN_1
    Add Signal name to Logic                                                                 Multiple Serial Send    P1    0d
    
    Close Device Logic Module
    
    Open Device Logic Module                                                                 Analog Initialize
    Verify Device Logic Module Is Open using Double Click                                    Analog Initialize    Analog Initialize
    Add Signal name to Logic                                                                 Analog Initialize    I1L1    DIGITAL_INPUT_JOIN_1
    Add Signal name to Logic                                                                 Analog Initialize    O1L1    ANALOG_OUTPUT_JOIN_1
    Add Signal name to Logic                                                                 Analog Initialize    P1    0d
    Close Device Logic Module

    #Step 6 - Compile the program
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]    timeout=10s
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Wait Until Element Is Enabled                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]

    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}

    #Step 7 - Create a similar program in legacy simpl and compile it But keep in mind: IDs must match (IPÃ¢â‚¬â€˜ID for Ethernet devices,
    # Cresnet Net ID for Cresnet devices) Signal names and join numbers must match Device structure must match (same devices + 
    # same children where applicable)
    #Step 8 - Using dump utility compare both programs
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        ${directory_path}=                                                                       Catenate        /Users/%{USER}/Documents/Crestron/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/${PROJECT_NAME}.lpz
        Remote Connect And validate in MAC                                                       ${directory_path}   
    ELSE
        ${directory_path}=                                                                       Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/${PROJECT_NAME}.lpz
        ${dump_file_path}=                                                                       Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/dump/${PROJECT_NAME}_SymbolDebugDump.txt
        Run Dump Untility And Validate in Windows                                                ${directory_path}    ${legacy_lpz_path}    ${legacy_lpz_debug_file_path}    ${dump_file_path}
    END
    
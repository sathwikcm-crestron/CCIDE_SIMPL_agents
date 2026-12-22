*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5271
${PROJECT_NAME}                                                                              CONSIM_5271


*** Test Cases ***
Add DM and Configure DM Endpoints
    [Tags]                                                                                   regression    hardware    vm2    run1    tag3


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system CP4

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution    

    #Step 2 - Add DM Switchers(DM-MD32x32, DM-MD16x16, DM-MD8x8, DM-MD16x16 with RPS, DM-MD32x32 with RPS) verify 
    # they are getting added or not. On right click all the option are working as expected. 
    # (copy, paste programming, Add device, insert device extender, Set watch, search and replace and etc.)
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2
    @{dm_switchers}=                                                                         Create List    DM-MD32x32    DM-MD16x16    DM-MD8x8    DM-MD16x16 with RPS    DM-MD32x32 with RPS
    FOR    ${switcher}    IN    @{dm_switchers}
        Add Device                                                                           ${switcher}    0
        ${switcher_xpath}=                                                                   Set Variable    //div[@data-rideid='${switcher}' and @data-ridetype='Simpl.Base.ProjectItem']
        Wait Until Element Is Visible                                                        xpath:${switcher_xpath}    timeout=15s
    END

    ${rps_xpath}=                                                                            Set Variable    //div[@data-rideid='DM-MD16x16 with RPS' and @data-ridetype='Simpl.Base.ProjectItem']
    ${input_slot_xpath}=                                                                     Set Variable    ${rps_xpath}/ancestor::li[1]//div[@data-rideid='{Empty DM Input Card Expansion Slot}' and @data-ridetype='Simpl.Base.ProjectItem']
    Scroll Project Explorer Container Input Based                                            200            
    Wait Until Element Is Visible                                                            xpath:(${input_slot_xpath})[1]    timeout=15s
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop.js

    
    #Step 3 - Go to DM-MD16x16 with RPS DM Switcher, Add DM Input card DMC-4K-C-DSP by dragging and dropping on the 
    # DM Switcher.
    Search Device                                                                            DMC-4K-C-DSP
    ${source_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                       replacing_value={name}    new_value=DMC-4K-C-DSP
    ${target_xpath}=                                                                         Set Variable    (${input_slot_xpath})[1]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${source_xpath}    ${target_xpath}
    Sleep                                                                                    5s
    ${dsp_xpath}=                                                                            Set Variable    ${rps_xpath}/ancestor::li[1]//div[@data-rideid='DMC-4K-C-DSP Advanced' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dsp_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dsp_xpath}
    ${dsp_empty_xpath}=                                                                      Set Variable    ${dsp_xpath}/ancestor::li[1]//div[@data-rideid='{Empty DM Endpoint Slot}' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:(${dsp_empty_xpath})[1]    timeout=15s

    #Step 4 - From DM Transmitters, Drag and drop DM-TX-200-C-2G (DM Endpoint) on the input card DMC-4K-C-DSP. 
    # Verify the transmitter is added or not.
    Search Device                                                                            DM-TX-200-C-2G (DM Endpoint)
    ${txmitter_source_xpath}=                                                                Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                       replacing_value={name}    new_value=DM-TX-200-C-2G (DM Endpoint)
    ${txmitter_target_xpath}=                                                                Set Variable    (${dsp_empty_xpath})[1]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${txmitter_source_xpath}    ${txmitter_target_xpath}
    Sleep                                                                                    5s
    Wait Until Element Is Visible                                                            xpath:${dsp_xpath}/ancestor::li[1]//div[@data-rideid='DM-TX-200-C-2G' and @data-ridetype='Simpl.Base.ProjectItem']    timeout=15s

    #Step 5 - For DM-MD-16x16 with RPS DM Switcher, add input card as DMC-4K-C, DMC-4K-C, DMC-4KZ-C, DMC-C and 
    # verify the all input cards were added or not.
    @{input_cards}=                                                                          Create List    DMC-4K-C    DMC-4KZ-C    DMC-C
    FOR    ${slot_num}    ${card}    IN ENUMERATE    @{input_cards}    start=2
        # DMC-4K-C, DMC-4KZ-C, DMC-C map to Input 2, 3, 4 respectively
        ${card_slot_xpath}=                                                                  Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'Input ${slot_num}:') and contains(@id,'{Empty')]
        Wait Until Element Is Visible                                                        xpath:${card_slot_xpath}    timeout=15s
        Search Device                                                                        ${card}
        ${card_source_xpath}=                                                                Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[devices][device_spec_by_name]
        ...                                                                                  replacing_value={name}    new_value=${card}
        ${card_target_xpath}=                                                                Set Variable    ${card_slot_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
        Execute Javascript                                                                   ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${card_source_xpath}    ${card_target_xpath}
        Sleep                                                                                4s
        ${card_xpath}=                                                                       Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'Input ${slot_num}:') and contains(@id,'${card}') and not(contains(@id,'{Empty'))]
        Wait Until Element Is Visible                                                        xpath:${card_xpath}    timeout=15s
    END

    #Step 6 - For added input cards add the below Transmitters: 
    # For DMC-4K-C the input card: DM-TX-200-C2-2G (DM Endpoint)
    # For DMC-4KZ-C the input card :DM-TX-201-C (DM Endpoint)
    # For DMC-C: the input card: DM-TX-201-C2 (DM Endpoint)
    @{input_transmitters}=                                                                   Create List    DM-TX-200-C2-2G (DM Endpoint)    DM-TX-201-C (DM Endpoint)    DM-TX-201-C2 (DM Endpoint)
    FOR    ${slot_num}    ${card}    IN ENUMERATE    @{input_cards}    start=2
        ${card_xpath}=                                                                       Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'Input ${slot_num}:') and contains(@id,'${card}') and not(contains(@id,'{Empty'))]
        Wait Until Element Is Visible                                                        xpath:${card_xpath}    timeout=15s
        Expand Tree Node By XPath                                                            ${card_xpath}
        ${card_advanced_xpath}=                                                              Set Variable    ${card_xpath}/ancestor::li[1]//div[@data-rideid='${card} Advanced' and @data-ridetype='Simpl.Base.ProjectItem']
        Wait Until Element Is Visible                                                        xpath:${card_advanced_xpath}    timeout=15s
        Expand Tree Node By XPath                                                            ${card_advanced_xpath}
        ${card_empty_xpath}=                                                                 Set Variable    ${card_advanced_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
        Wait Until Element Is Visible                                                        xpath:(${card_empty_xpath})[1]    timeout=15s
        Click Element                                                                        xpath:(${card_empty_xpath})[1]
        IF    '${card}' == 'DMC-4K-C'
            Add Device Without Title Verification                                            ${input_transmitters}[0]    0
        ELSE IF    '${card}' == 'DMC-4KZ-C'
            Add Device Without Title Verification                                            ${input_transmitters}[1]    0
        ELSE
            Add Device Without Title Verification                                            ${input_transmitters}[2]    0
        END
        Wait Until Element Is Visible                                                        xpath:${card_advanced_xpath}/ancestor::li[1]//div[contains(@id,'DM-TX-') or contains(@id,'DM-X-')]    timeout=15s
    END

    #Step 7 - Collapse the DM Switcher DM-MD16x16 with RPS from programming tree and verify there are 4 Blocked 
    # IPIDs present under DM-MD16x16 because of the transmitters added. Double click on one of the Blocked IPIDs.
    ${blocked_xpath}=                                                                        Set Variable    //div[contains(@id,'(in use by)')]
    Wait Until Element Is Visible                                                            xpath:${blocked_xpath}    timeout=15s
    ${blocked_count}=                                                                        Get Element Count    xpath:${blocked_xpath}
    Should Be True                                                                           ${blocked_count} >= 4
    Double Click Element                                                                     xpath:(${blocked_xpath})[1]

    #Step 8 - From DM Output Cards, Drag and drop DMC-4k-CO-HD to the "Outputs 1 - 4: DM Outputs" slot in the 
    # DM Switcher.
    ${output_group_xpath}=                                                                   Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'Outputs 1 - 4: DM Outputs')]
    Wait Until Element Is Visible                                                            xpath:${output_group_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${output_group_xpath}
    ${output_slot_xpath}=                                                                    Set Variable    ${output_group_xpath}/ancestor::li[1]//div[contains(@id,'{Empty DM Output Card Expansion Slot')]
    Wait Until Element Is Visible                                                            xpath:(${output_slot_xpath})[1]    timeout=15s
    
    #Step 9 - From DM Receivers, drag and drop DM-RMC-100-C (DM Endpoint) on the output card(expand the output card) 
    # DMC-4k-CO-HD drop on the empty IP-ID inside Output card slot.
    Search Device                                                                            DMC-4K-CO-HD
    ${output_source_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMC-4K-CO-HD
    ${output_target_xpath}=                                                                  Set Variable    (${output_slot_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${output_source_xpath}    ${output_target_xpath}
    Sleep                                                                                    5s
    ${output_card_xpath}=                                                                    Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'Outputs') and contains(@id,'DMC-4K-CO-HD')]
    Wait Until Element Is Visible                                                            xpath:${output_card_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${output_card_xpath}
    ${output1_xpath}=                                                                        Set Variable    ${output_card_xpath}/ancestor::li[1]//div[@id='Output 1: DMC-4K-CO-HD Output 1']
    Wait Until Element Is Visible                                                            xpath:${output1_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${output1_xpath}
    ${receiver_slot_xpath}=                                                                  Set Variable    ${output1_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:(${receiver_slot_xpath})[1]    timeout=15s
    Click Element                                                                            xpath:(${receiver_slot_xpath})[1]
    Add Device Without Title Verification                                                    DM-RMC-100-C (DM Endpoint)    0
    ${receiver_xpath}=                                                                       Set Variable    ${output1_xpath}/ancestor::li[1]//div[contains(@id,'DM-RMC-100-C')]
    Wait Until Element Is Visible                                                            xpath:${receiver_xpath}    timeout=15s
    
    #Step 10 - Click on the added receiver DM-RMC-100-C, In Properties grid > Connection > Change the IP-ID to 
    # different number.
    Click Element                                                                            xpath:${receiver_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    timeout=10s
    ${ip_options}=                                                                           Get List Items    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${ip_options}[1]
    
    #Step 11 - Try add devices that end with a "." (e.g., DMC-4k-C. , DMC-4KZ-C. ) to the DM Switchers and verify they are not 
    # getting added to the system. Try add devices that end with a " ' " the devices that end with a " ' " 
    # (e.g., DMC-4K-CO-HD' , DMC-4KZ-CO-HD' ) to the DM Switchers verify they are not getting added to the system..
    
    @{invalid_devices}=                                                                      Create List    DMC-4K-C.    DMC-4KZ-C.    DMC-4K-CO-HD'    DMC-4KZ-CO-HD'
    FOR    ${invalid_device}    IN    @{invalid_devices}
        Search Device                                                                        ${invalid_device}
        ${invalid_source_xpath}=                                                             Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[devices][device_spec_by_name]
        ...                                                                                  replacing_value={name}    new_value=${invalid_device}
        ${invalid_target_xpath}=                                                             Set Variable    (${input_slot_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
        ${before_count}=                                                                     Get Element Count    xpath:${rps_xpath}/ancestor::li[1]//div[contains(@id,"${invalid_device}")]
        Execute Javascript                                                                   ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${invalid_source_xpath}    ${invalid_target_xpath}
        Sleep                                                                                3s
        ${after_count}=                                                                      Get Element Count    xpath:${rps_xpath}/ancestor::li[1]//div[contains(@id,"${invalid_device}")]
        Should Be Equal As Integers                                                          ${after_count}    ${before_count}
    END
    
    #Step 12 - For DM-MD-16x16 with RPS DM Switcher, add input card as DMC-4K-C and verify the input card was added or not.
    ${input5_slot_xpath}=                                                                     Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'Input 5:') and contains(@id,'{Empty')]
    Wait Until Element Is Visible                                                            xpath:${input5_slot_xpath}    timeout=15s
    Search Device                                                                            DMC-4K-C
    ${input5_source_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMC-4K-C
    ${input5_target_xpath}=                                                                  Set Variable    ${input5_slot_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${input5_source_xpath}    ${input5_target_xpath}
    Sleep                                                                                    4s
    ${input5_card_xpath}=                                                                    Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'Input 5:') and contains(@id,'DMC-4K-C') and not(contains(@id,'{Empty'))]
    Wait Until Element Is Visible                                                            xpath:${input5_card_xpath}    timeout=15s

    #Step 13 - From DM Output cards, add DMC-4k-CO-HD to the DM outputs in the DM-MD16x16 with RSP DM Switcher. Verify if the 
    # output card is added to the switcher or not.
    ${output_group2_xpath}=                                                                  Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'Outputs 5 - 8: DM Outputs')]
    Wait Until Element Is Visible                                                            xpath:${output_group2_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${output_group2_xpath}
    ${output_slot2_xpath}=                                                                    Set Variable    ${output_group2_xpath}/ancestor::li[1]//div[contains(@id,'{Empty DM Output Card Expansion Slot')]
    Wait Until Element Is Visible                                                            xpath:(${output_slot2_xpath})[1]    timeout=15s
    Search Device                                                                            DMC-4K-CO-HD
    ${output2_source_xpath}=                                                                 Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[devices][device_spec_by_name]
    ...                                                                                      replacing_value={name}    new_value=DMC-4K-CO-HD
    ${output2_target_xpath}=                                                                 Set Variable    (${output_slot2_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
    Execute Javascript                                                                       ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${output2_source_xpath}    ${output2_target_xpath}
    Sleep                                                                                    5s
    ${output_card2_xpath}=                                                                    Set Variable    ${output_group2_xpath}/ancestor::li[1]//div[contains(@id,'Outputs') and contains(@id,'DMC-4K-CO-HD')]
    Wait Until Element Is Visible                                                            xpath:${output_card2_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${output_card2_xpath}

    #Step 14 - From DM Receivers, add all the devices that end with "DM Endpoints "to the output card DMC-4K-CO-HD, Verify all 
    # the devices are getting added or not.
    @{output_groups}=                                                                        Create List    Outputs 9 - 12: DM Outputs    Outputs 13 - 16: DM Outputs
    FOR    ${group_name}    IN    @{output_groups}
        ${output_groupN_xpath}=                                                              Set Variable    ${rps_xpath}/ancestor::li[1]//div[contains(@id,'${group_name}')]
        Wait Until Element Is Visible                                                        xpath:${output_groupN_xpath}    timeout=15s
        Expand Tree Node By XPath                                                            ${output_groupN_xpath}
        ${output_slotN_xpath}=                                                               Set Variable    ${output_groupN_xpath}/ancestor::li[1]//div[contains(@id,'{Empty DM Output Card Expansion Slot')]
        Wait Until Element Is Visible                                                        xpath:(${output_slotN_xpath})[1]    timeout=15s
        Search Device                                                                        DMC-4K-CO-HD
        ${outputN_source_xpath}=                                                             Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[devices][device_spec_by_name]
        ...                                                                                  replacing_value={name}    new_value=DMC-4K-CO-HD
        ${outputN_target_xpath}=                                                             Set Variable    (${output_slotN_xpath})[1]//div[contains(@id,'Simpl.Base.ProjectItem')]
        Execute Javascript                                                                   ${js}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${outputN_source_xpath}    ${outputN_target_xpath}
        Sleep                                                                                5s
        ${output_cardN_xpath}=                                                               Set Variable    ${output_groupN_xpath}/ancestor::li[1]//div[contains(@id,'Outputs') and contains(@id,'DMC-4K-CO-HD')]
        Wait Until Element Is Visible                                                        xpath:${output_cardN_xpath}    timeout=15s
        Expand Tree Node By XPath                                                            ${output_cardN_xpath}
    END

    #Step 15 - Change the switcher IP-ID beyond the blocked entries and restore it.
    # Step 15: move the RPS switcher IP-ID beyond the blocked entries, then restore it.
    Click Element                                                                            xpath:${rps_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    timeout=10s
    ${rps_ip_options}=                                                                       Get List Items    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]
    ${rps_original_ip}=                                                                      Get Selected List Value    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${rps_ip_options}[-1]
    Wait Until Keyword Succeeds                                                              5s    500ms
    ...                                                                                      List Selection Should Be    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${rps_ip_options}[-1]
    Select From List By Label                                                                xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${rps_original_ip}
    Wait Until Keyword Succeeds                                                              5s    500ms
    ...                                                                                      List Selection Should Be    xpath:${CCIDE_Locators}[properties][ip_id_dropdown]    ${rps_original_ip}

    #Step 16 - Add programming devices, logic, and signal routes.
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

    #Step 17 - Build the solution (f12) and verify .lpz file is generated.
    Open Context Menu                                                                        xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                    1s

    Open Context Menu                                                                        xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                    1s

    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}

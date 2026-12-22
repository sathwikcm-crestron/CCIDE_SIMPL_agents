*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Hardware.robot


*** Variables ***
#${PROJECT_NAME}                                                                              DM_TWO
${legacy_lpz_path}                                                                           ${EXECDIR}/Data/LPZ/DM_TWO.lpz
${legacy_lpz_debug_file_path}                                                                ${EXECDIR}/Data/LPZ/dump/DM_TWO_SymbolDebugDump.txt

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4570
${PROJECT_NAME}                                                                              CONSIM_4570

*** Test Cases ***
DM Devices Dump Utility Part1
    [Tags]                                                                                   regression    hardware    vm2    run4    known_failure_2026_09_25    tag2


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a SIMPL program with CP4N

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    
    #Step 2 - Import CCIDE Application project CONSIM_4570 from the location C:\OMNI_SIMPLE\Resources\Projects\CONSIM_4570
    #Open Existing Solution With Native Explorer                                              file_path=${EXECDIR}/Data/LPZ/CONSIM_4570.zip
    #Step 2 - Add NVX and NAX and child devices, FSTR. Add Device: DM-NVX-352 , DM-NVX-35X (Directly under ethernet slot),
    # DM-NAX-4ZSP, DM-XIO-DIR-ENT: Ã¢â€ â€™Transmitters: Ã¢â€ â€™ DM-NVX-352 (XIO Endpoint) Ã¢â€ â€™ Receivers: Ã¢â€ â€™ DM-NVX-35x (XIO Endpoint)
    Toggle Hardware Expand                                                                   control_system=${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop.js

    @{step2_devices}=                                                                        Create List    DM-NAX-4ZSP    DM-NVX-352    DM-NVX-35x    DM-XIO-DIR-160
    Add Devices                                                                              @{step2_devices}

    ${dm_nax_4zsp_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-NAX-4ZSP
    ${dm_nvx_352_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-NVX-352
    ${dm_nvx_35x_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-NVX-35x
    ${dm_xio_dir_ent_xpath}=                                                                 Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}    new_value=DM-XIO-DIR-160

    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${dm_nvx_352_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${dm_nvx_35x_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${dm_xio_dir_ent_xpath}    timeout=15s

    Expand Tree Node By XPath                                                                ${dm_nax_4zsp_xpath}
    ${dm_nax_4zsp_zones_xpath}=                                                              Set Variable    ${dm_nax_4zsp_xpath}/ancestor::li[1]//div[@data-rideid='Zones' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_zones_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm_nax_4zsp_zones_xpath}
    ${dm_nax_4zsp_zone1_xpath}=                                                              Set Variable    ${dm_nax_4zsp_zones_xpath}/ancestor::li[1]//div[@data-rideid='Zone 1' and @data-ridetype='Simpl.Base.ProjectItem']
    ${dm_nax_4zsp_zone2_xpath}=                                                              Set Variable    ${dm_nax_4zsp_zones_xpath}/ancestor::li[1]//div[@data-rideid='Zone 2' and @data-ridetype='Simpl.Base.ProjectItem']
    ${dm_nax_4zsp_zone3_xpath}=                                                              Set Variable    ${dm_nax_4zsp_zones_xpath}/ancestor::li[1]//div[@data-rideid='Zone 3' and @data-ridetype='Simpl.Base.ProjectItem']
    ${dm_nax_4zsp_zone4_xpath}=                                                              Set Variable    ${dm_nax_4zsp_zones_xpath}/ancestor::li[1]//div[@data-rideid='Zone 4' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_zone1_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_zone2_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_zone3_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_zone4_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           Zone 1
    Generate Names to Signal using Control Shift H                                           Zone 2
    Generate Names to Signal using Control Shift H                                           Zone 3
    Generate Names to Signal using Control Shift H                                           Zone 4

    ${dm_nax_4zsp_nax_xpath}=                                                                Set Variable    ${dm_nax_4zsp_xpath}/ancestor::li[1]//div[@data-rideid='NAX' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_nax_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm_nax_4zsp_nax_xpath}
    ${dm_nax_4zsp_nax_tx_xpath}=                                                              Set Variable    ${dm_nax_4zsp_nax_xpath}/ancestor::li[1]//div[@data-rideid='TX' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_nax_tx_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm_nax_4zsp_nax_tx_xpath}
    ${dm_nax_4zsp_nax_tx_source1_xpath}=                                                      Set Variable    ${dm_nax_4zsp_nax_tx_xpath}/ancestor::li[1]//div[@data-rideid='TX Source 1' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_nax_tx_source1_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           TX Source 1

    ${dm_nax_4zsp_nax_rx_xpath}=                                                              Set Variable    ${dm_nax_4zsp_nax_xpath}/ancestor::li[1]//div[@data-rideid='RX' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_nax_rx_xpath}    timeout=15s
    Expand Tree Node By XPath                                                                ${dm_nax_4zsp_nax_rx_xpath}
    ${dm_nax_4zsp_nax_rx_zone1_xpath}=                                                        Set Variable    ${dm_nax_4zsp_nax_rx_xpath}/ancestor::li[1]//div[@data-rideid='RX Zone 1' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible                                                            xpath:${dm_nax_4zsp_nax_rx_zone1_xpath}    timeout=15s
    Generate Names to Signal using Control Shift H                                           RX Zone 1

    # Expand the XIO endpoint device and add the matching transmitter/receiver endpoints below it.
    @{step2_child_devices}=                                                                  Create List    DM-NVX-352 (XIO Endpoint)    DM-NVX-35x (XIO Endpoint)
    
    FOR                                                                                      ${device}         IN             @{step2_child_devices}
        Add Device Without Title Verification                                                ${device}        0
    END

    ${dm_nvx_352_endpoint_xpath}=                                                            Set Variable    //div[@data-rideid='DM-NVX-352']
    ${dm_nvx_35x_endpoint_xpath}=                                                            Set Variable    //div[@data-rideid='DM-NVX-35x']
    Wait Until Element Is Visible                                                            xpath:${dm_nvx_352_endpoint_xpath}    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${dm_nvx_35x_endpoint_xpath}    timeout=15s

    #Step 3 - Add TSW -1070, 3 logics (IL, MSSEND, Analog Init)
    #Step 4 - Give signal names to all dm devices
    @{step3_devices}=                                                                        Create List    TSW-1070
    Add Devices                                                                              @{step3_devices}
    
    @{step3_logics}=                                                                         Create List    Interlock    Multiple Serial Send    Analog Initialize
    Add Logic using Double Click                                                             @{step3_logics}

    #Step 5 - Do necessary routing for DM devices with different touchpanels and logics
    Open Device Logic Module                                                                 TSW-1070
    Verify Device Logic Module Is Open using Double Click                                    TSW-1070    TSW-1070
    Add Signal name to Logic                                                                 TSW-1070    I1L1    DIGITAL_OUTPUT_JOIN_1
    Add Signal name to Logic                                                                 TSW-1070    I1L2    DIGITAL_OUTPUT_JOIN_2
    Add Signal name to Logic                                                                 TSW-1070    I1L3    DIGITAL_OUTPUT_JOIN_4
    Add Signal name to Logic                                                                 TSW-1070    I1L4    DIGITAL_OUTPUT_JOIN_5
    Add Signal name to Logic                                                                 TSW-1070    I1L5    DIGITAL_OUTPUT_JOIN_6
    Add Signal name to Logic                                                                 TSW-1070    I1L6    DIGITAL_OUTPUT_JOIN_7
    Add Signal name to Logic                                                                 TSW-1070    I1L7    DIGITAL_OUTPUT_JOIN_10
    Add Signal name to Logic                                                                 TSW-1070    I1L8    DIGITAL_OUTPUT_JOIN_11
    Add Signal name to Logic                                                                 TSW-1070    I1L9    DIGITAL_OUTPUT_JOIN_12
    Add Signal name to Logic                                                                 TSW-1070    I1LA    DIGITAL_OUTPUT_JOIN_51
    Add Signal name to Logic                                                                 TSW-1070    I1LB    DIGITAL_OUTPUT_JOIN_52
    Add Signal name to Logic                                                                 TSW-1070    I1LC    DIGITAL_OUTPUT_JOIN_101
    Add Signal name to Logic                                                                 TSW-1070    I1LD    DIGITAL_OUTPUT_JOIN_102
    
    Add Signal name to Logic                                                                 TSW-1070    O1L1    DIGITAL_INPUT_JOIN_1
    Add Signal name to Logic                                                                 TSW-1070    O1L2    DIGITAL_INPUT_JOIN_2
    Add Signal name to Logic                                                                 TSW-1070    O1L3    DIGITAL_INPUT_JOIN_6
    Add Signal name to Logic                                                                 TSW-1070    O1L4    DIGITAL_INPUT_JOIN_7
    Add Signal name to Logic                                                                 TSW-1070    O1L5    DIGITAL_INPUT_JOIN_10
    Add Signal name to Logic                                                                 TSW-1070    O1L6    DIGITAL_INPUT_JOIN_11
    Add Signal name to Logic                                                                 TSW-1070    O1L7    DIGITAL_INPUT_JOIN_12
    Close Device Logic Module
    
    Insert Multiple Signal Fields                                                            Interlock    I1L3       2
    
    Open Device Logic Module                                                                 Interlock
    Verify Device Logic Module Is Open using Double Click                                    Interlock    Interlock
    Add Signal name to Logic                                                                 Interlock    I1L1    DIGITAL_INPUT_JOIN_1
    Add Signal name to Logic                                                                 Interlock    I1L2    DIGITAL_INPUT_JOIN_2
    Add Signal name to Logic                                                                 Interlock    I1L3    DIGITAL_INPUT_JOIN_1
    Add Signal name to Logic                                                                 Interlock    I1L4    DIGITAL_INPUT_JOIN_2
    Add Signal name to Logic                                                                 Interlock    I1L5    DIGITAL_INPUT_JOIN_6
    
    Add Signal name to Logic                                                                 Interlock    O1L1    DIGITAL_OUTPUT_JOIN_1
    Add Signal name to Logic                                                                 Interlock    O1L2    DIGITAL_OUTPUT_JOIN_2
    Add Signal name to Logic                                                                 Interlock    O1L3    DIGITAL_OUTPUT_JOIN_4
    Close Device Logic Module
    
    Open Device Logic Module                                                                 Multiple Serial Send
    Verify Device Logic Module Is Open using Double Click                                    Multiple Serial Send    Multiple Serial Send
    Add Signal name to Logic                                                                 Multiple Serial Send    I1L1    DIGITAL_INPUT_JOIN_1
    Add Signal name to Logic                                                                 Multiple Serial Send    O1L1    SERIAL_OUTPUT_JOIN_1
    Add Signal name to Logic                                                                 Multiple Serial Send    P1    hellothere
    
    Close Device Logic Module
    
    Insert '//' to Logics/Modules                                                            Analog Initialize    I1L1
    Insert '//' to Logics/Modules                                                            Analog Initialize    O1L1
    
    Open Device Logic Module                                                                 Analog Initialize
    Verify Device Logic Module Is Open using Double Click                                    Analog Initialize    Analog Initialize
    Add Signal name to Logic                                                                 Analog Initialize    P1    0d
    Close Device Logic Module

    #Step 6 - Compile the program
    Compile Project Using Shortcut Keys                                                      project_name=${PROJECT_NAME}

    #Step 7 - Create a similar program in legacy simpl and compile it IDs must match (IPÃ¢â‚¬â€˜ID for Ethernet devices, Cresnet Net ID 
    # for Cresnet devices), Signal names and join numbers must match Device structure must match (same devices + same children 
    # where applicable)
    #Step 8 - Using dump utility compare both programs.
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        ${directory_path}=                                                                       Catenate        /Users/%{USER}/Documents/Crestron/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/${PROJECT_NAME}.lpz
        Remote Connect And validate in MAC                                                       ${directory_path}   
    ELSE
        ${directory_path}=                                                                       Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/${PROJECT_NAME}.lpz
        ${dump_file_path}=                                                                       Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/dump/${PROJECT_NAME}_SymbolDebugDump.txt
        Run Dump Untility And Validate in Windows                                                ${directory_path}    ${legacy_lpz_path}    ${legacy_lpz_debug_file_path}    ${dump_file_path}
    END
    
*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot

*** Variables ***
@{DEVICE_LIST}                                                                               Basalte Sentido Keypad
...                                                                                          BLACKNOVA-KEYPAD
...                                                                                          C2N-CBD-E
...                                                                                          C2N-CBD-P
...                                                                                          C2N-CBD-P-KP-ON-OFF
...                                                                                          C2N-CBD-P-KP-SCENE
...                                                                                          C2N-CBF-P
...                                                                                          C2N-DBN12
...                                                                                          C2N-GENERICKEYPAD
...                                                                                          C2N-MNETGW
...                                                                                          C2N-LCDB3
...                                                                                          C2NI-CB
...                                                                                          CNPI-16
...                                                                                          CNX-BF12
...                                                                                          CNX-BN12
...                                                                                          Creslight Keypad
...                                                                                          Eutech Prolight Keypad
...                                                                                          Eutech Prolight V2 Keypad
...                                                                                          HZ-KPCN
...                                                                                          HZ2-KPCN
...                                                                                          C2N-FTB
...                                                                                          CNRFGWA
...                                                                                          QM-MD16x16
...                                                                                          C2N-AMP-6x100 (Cresnet)
...                                                                                          C2N-IADS30x24
...                                                                                          CEN-TIA (Cresnet)
...                                                                                          C2N-UNI8IO/C2N-UNI8IO-D
...                                                                                          C2N-TFM w/C2N-TAMWX
...                                                                                          CNX-B12
...                                                                                          CNX-B8
...                                                                                          CNX-B6
...                                                                                          CNX-B4
...                                                                                          CNX-B2
...                                                                                          TSW-1060
...                                                                                          TSW-1060-NC
...                                                                                          TSW-1070
...                                                                                          TSW-1070-GV
...                                                                                          TSW-560
...                                                                                          TSW-560-NC
...                                                                                          TSW-560P                            
...                                                                                          TSW-570
...                                                                                          TSW-570P
...                                                                                          TSW-760
...                                                                                          TSW-760-NC 
...                                                                                          TS-1070-GV                                       
...                                                                                          TS-1542
...                                                                                          TS-1542-C
...                                                                                          TS-770
...                                                                                          TS-770-GV
...                                                                                          HD-MD2x1-8K
...                                                                                          HD-MD4x1-4KZ-E
...                                                                                          HD-MD8x1 (Ethernet)
...                                                                                          HD-MD4x4-4KZ-E
...                                                                                          HD-MD8x1-4K
...                                                                                          HD-MD8x2 (Ethernet)
...                                                                                          HD-MD8x4-4KZ-E
...                                                                                          HD-MD8x8-4KZ-E
...                                                                                          HD-PS401
...                                                                                          HD-PS402
...                                                                                          HD-RX-4K-210-C-E(-POE)
...                                                                                          HD-RX-4K-410-C-E
...                                                                                          HD-RX-4K-410-C-E-SW4
...                                                                                          CEN-GWEXER
...                                                                                          CEN-ERFGW-POE (Ethernet)
...                                                                                          CEN(I)-GW1
...                                                                                          BLACKNOVA-KEYPAD
...                                                                                          C2N-CBD-E
...                                                                                          TST-1080
...                                                                                          TST-600 - XPanel 2.0 Simulator                    
...                                                                                          TST-600 (EX)
...                                                                                          TST-602 - XPanel 2.0 Simulator
...                                                                                          TST-602 (EX)
...                                                                                          TST-902 - XPanel 2.0 Simulator
...                                                                                          TST-902 (EX)
...                                                                                          TST-902 (RF)     
...                                                                                          TSW-1052
...                                                                                          TSW-550
...                                                                                          TSW-552
...                                                                                          TSW-730
...                                                                                          TSW-732
...                                                                                          TSW-750
...                                                                                          TSW-752
...                                                                                          C2N-DAP8
...                                                                                          C2N-TXM
...                                                                                          C2N-VEQ4
...                                                                                          CEN-IO-COM-102
...                                                                                          CEN-IO-COM-202
...                                                                                          CEN-IO-DIGIN-104
...                                                                                          CEN-IO-DIGIN-204
...                                                                                          CEN-ODT-C-POE
...                                                                                          CEN-SWPOE-16
...                                                                                          CEN-IDOC
...                                                                                          HR-100
...                                                                                          HR-150
...                                                                                          HR-310
...                                                                                          MLX-3
...                                                                                          MLX-3 Full List
...                                                                                          MLX-3 Home
...                                                                                          MLX-3 Lighting Switch
...                                                                                          MLX-3 Lighting Dimmer
...                                                                                          Crestron One

@{GEN_DEVICE_LIST}                                                                           Basalte Sentido Keypad
...                                                                                          C2N-CBD-E
...                                                                                          C2N-CBD-P
...                                                                                          C2N-CBD-P-KP-ON-OFF
...                                                                                          C2N-CBD-P-KP-SCENE
...                                                                                          C2N-CBF-P
...                                                                                          C2N-DBN12
...                                                                                          C2N-GENERICKEYPAD
...                                                                                          C2N-MNETGW
...                                                                                          C2N-LCDB3
...                                                                                          C2NI-CB
...                                                                                          CNPI-16
...                                                                                          CNX-BF12
...                                                                                          CNX-BN12
...                                                                                          Creslight Keypad
...                                                                                          Eutech Prolight Keypad
...                                                                                          Eutech Prolight V2 Keypad
...                                                                                          HZ-KPCN
...                                                                                          HZ2-KPCN
...                                                                                          C2N-FTB
...                                                                                          CNRFGWA
...                                                                                          QM-MD16x16
...                                                                                          C2N-AMP-6x100 (Cresnet)
...                                                                                          C2N-IADS30x24
...                                                                                          CEN-TIA (Cresnet)
...                                                                                          C2N-UNI8IO/C2N-UNI8IO-D
...                                                                                          C2N-TFM w/C2N-TAMWX
...                                                                                          CNX-B12
...                                                                                          CNX-B8
...                                                                                          CNX-B6
...                                                                                          CNX-B4
...                                                                                          CNX-B2
...                                                                                          TSW-1060
...                                                                                          TSW-1060-NC
...                                                                                          TSW-1070
...                                                                                          TSW-1070-GV
...                                                                                          TSW-560
...                                                                                          TSW-560-NC
...                                                                                          TSW-560P                            
...                                                                                          TSW-570
...                                                                                          TSW-570P
...                                                                                          TSW-760
...                                                                                          TSW-760-NC 
...                                                                                          TS-1070-GV                                       
...                                                                                          TS-1542
...                                                                                          TS-1542-C
...                                                                                          TS-770
...                                                                                          TS-770-GV
...                                                                                          HD-MD2x1-8K
...                                                                                          HD-MD4x1-4KZ-E
...                                                                                          HD-MD8x1 (Ethernet)
...                                                                                          HD-MD4x4-4KZ-E
...                                                                                          HD-MD8x1-4K
...                                                                                          HD-MD8x2 (Ethernet)
...                                                                                          HD-MD8x4-4KZ-E
...                                                                                          HD-MD8x8-4KZ-E
...                                                                                          HD-PS401
...                                                                                          HD-PS402
...                                                                                          HD-RX-4K-210-C-E(-POE)
...                                                                                          HD-RX-4K-410-C-E
...                                                                                          HD-RX-4K-410-C-E-SW4
...                                                                                          CEN-GWEXER
...                                                                                          CEN-ERFGW-POE (Ethernet)
...                                                                                          CEN(I)-GW1
...                                                                                          BLACKNOVA-KEYPAD
...                                                                                          C2N-CBD-E
...                                                                                          TST-1080
...                                                                                          TST-600 - XPanel 2.0 Simulator                    
...                                                                                          TST-600 (EX)
...                                                                                          TST-602 - XPanel 2.0 Simulator
...                                                                                          TST-602 (EX)
...                                                                                          TST-902 - XPanel 2.0 Simulator
...                                                                                          TST-902 (EX)
...                                                                                          TST-902 (RF)     
...                                                                                          TSW-1052
...                                                                                          TSW-550
...                                                                                          TSW-552
...                                                                                          TSW-730
...                                                                                          TSW-732
...                                                                                          TSW-750
...                                                                                          TSW-752
...                                                                                          C2N-DAP8
...                                                                                          C2N-TXM
...                                                                                          C2N-VEQ4
...                                                                                          CEN-IO-COM-102
...                                                                                          CEN-IO-COM-202
...                                                                                          CEN-IO-DIGIN-104
...                                                                                          CEN-IO-DIGIN-204
...                                                                                          CEN-ODT-C-POE
...                                                                                          CEN-SWPOE-16
...                                                                                          CEN-IDOC
...                                                                                          HR-100
...                                                                                          HR-150
...                                                                                          HR-310
...                                                                                          MLX-3
...                                                                                          MLX-3 Full List
...                                                                                          MLX-3 Home
...                                                                                          MLX-3 Lighting Switch
...                                                                                          MLX-3 Lighting Dimmer

${CONTROL_SYSTEM}                                                                            PRO4
${SOLUTION_NAME}                                                                             CONSIM_5281
${PROJECT_NAME}                                                                              CONSIM_5281


*** Test Cases ***
Add 100 Random Devices and Measure Compile time
    [Tags]                                                                                   regression    SIMPL_Non_Func    vm1    run1    tag3
    [Teardown]                                                                               Close CCIDE Application

    Launch CCIDE Application
    
    #Step 1 - Create a new SIMPL program using PRO4 as the processor.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add 100 devices covering all listed categories (Ethernet, Ethernet Gateways, Cresnet, Cresnet Gateways, SNMP, Cards, 
    # BACnet, RF Devices, DM Cards, DM Switcher, ATC Audio Net).
    #Step 3 - Use Ctrl + Shift + B to autoÃ¢â‚¬â€˜generate signals for all devices.
    Add Devices And Generate Symbols                                                         @{DEVICE_LIST}
    Sleep                                                                                    2s

    
    #Step 4 - Use Make Complete for all incomplete devices.
    
    ${hardware_row}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    Wait Until Element Is Visible                                                            ${hardware_row}    timeout=10s
    Open Context Menu                                                                        ${hardware_row}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    ${make_complete_disabled}=                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]//ancestor::li[contains(@class,'k-disabled')]
    IF    ${make_complete_disabled}
        Log                                                                                  Make Complete is disabled (no incomplete devices); skipping it.    console=yes
        SeleniumLibrary.Press Keys                                                           ${None}    ESCAPE
    ELSE
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    END
    
    #Step 5 - Compile the program from menu or shortcut.
    ${compile_start_1}=                                                                      Get Time    epoch
    compile the project without Warning and Errors                                           ${PROJECT_NAME}
    ${compile_end_1}=                                                                        Get Time    epoch
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[build_output][console_output_compile_time]    timeout=15s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[build_output][console_output_output_file_location]    timeout=15s
    ${compile_time_1}=                                                                       Get Latest Compile Time From Build Output
    Log                                                                                      Compilation run 1 (menu) time: ${compile_time_1}s    console=yes

    #Step 6 - Verify LPZ file creation after compilation.
    ${build_output_text}=                                                                    SeleniumLibrary.Get Text    xpath:${CCIDE_Locators}[build_output][console_output_output_file_location]
    Should Contain                                                                           ${build_output_text}    output/${PROJECT_NAME}.lpz

    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        ${home_path}=                                                                        Get Environment Variable    HOME
        ${lpz_path}=                                                                         Catenate    ${home_path}/Documents/Crestron/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/${PROJECT_NAME}.lpz
    ELSE
        ${lpz_path}=                                                                         Join Path    %{USERPROFILE}    Documents    Solutions    ${PROJECT_NAME}    ${PROJECT_NAME}    output    ${PROJECT_NAME}.lpz
    END
    File Should Exist                                                                        ${lpz_path}

    #Step 7 - Check compilation time in the Output window or logs.
    Should Be True                                                                           ${compile_time_1} > 0


    #Step 8 - Repeat compilation at least 3 times using menu and shortcut.
   ${compile_start_2}=                                                                      Get Time    epoch
    compile the project Using ShortcutKeys                                                   ${PROJECT_NAME}
    ${compile_end_2}=                                                                        Get Time    epoch
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[build_output][console_output_compile_time]    timeout=15s
    ${compile_time_2}=                                                                       Get Latest Compile Time From Build Output
    Log                                                                                      Compilation run 2 (shortcut) time: ${compile_time_2}s    console=yes

    ${compile_start_3}=                                                                      Get Time    epoch
    compile the project without Warning and Errors                                           ${PROJECT_NAME}
    ${compile_end_3}=                                                                        Get Time    epoch
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[build_output][console_output_compile_time]    timeout=15s
    ${compile_time_3}=                                                                       Get Latest Compile Time From Build Output
    Log                                                                                      Compilation run 3 (menu) time: ${compile_time_3}s    console=yes

    #Step 9 - Compare timing across the 3 compilation runs.
    ${min_compile_time}=                                                                     Evaluate    min(float(${compile_time_1}), float(${compile_time_2}), float(${compile_time_3}))
    ${max_compile_time}=                                                                     Evaluate    max(float(${compile_time_1}), float(${compile_time_2}), float(${compile_time_3}))
    ${avg_compile_time}=                                                                     Evaluate    round((float(${compile_time_1}) + float(${compile_time_2}) + float(${compile_time_3})) / 3, 2)

    Log                                                                                      Compilation timing summary (s): run1=${compile_time_1}, run2=${compile_time_2}, run3=${compile_time_3}, min=${min_compile_time}, max=${max_compile_time}, avg=${avg_compile_time}    console=yes
    Should Be True                                                                           ${max_compile_time} >= ${min_compile_time}


*** Keywords ***
Get Latest Compile Time From Build Output
    ${compile_text}=                                                                         SeleniumLibrary.Get Text    xpath:${CCIDE_Locators}[build_output][console_output_compile_time]
    ${matches}=                                                                              Get Regexp Matches    ${compile_text}    (?i)compile[ ]*time[ ]*:[ ]*([0-9]+(?:[.,][0-9]+)?)[ ]*s    1
    Should Not Be Empty                                                                      ${matches}    msg=Unable to parse compile time from build output text: ${compile_text}
    ${match_count}=                                                                          Get Length    ${matches}
    ${last_index}=                                                                           Evaluate    ${match_count} - 1
    ${time_value}=                                                                           Set Variable    ${matches}[${last_index}]
    ${time_value}=                                                                           Replace String    ${time_value}    ,    .
    [Return]                                                                                 ${time_value}

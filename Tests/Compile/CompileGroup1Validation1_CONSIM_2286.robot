*** Settings ***
Resource                                                                                         Resources/Keywords/CompilationLogic.robot
Resource                                                                                         Resources/Helper/Helpers.robot
Library                                                                                          Resources/Utils/power_shell.py
Library                                                                                          SSHLibrary


*** Variables ***

@{LOGIC_LIST}                                                                                    Serial RAM
...                                                                                              Analog Buffer
...                                                                                              Analog Scaling Buffer
...                                                                                              Intersystem Communications
...                                                                                              Serial Buffer
...                                                                                              Serial I/O
...                                                                                              Analog Scaler w/o Zero Pass
...                                                                                              Serial to Analog
...                                                                                              Serial Queue
...                                                                                              Stepper

@{LOGIC_NAMES}                                                                                   Serial RAM
...                                                                                              Analog Buffer
...                                                                                              Serial Buffer
...                                                                                              Serial I/O
...                                                                                              Analog Scaler w/o Zero Pass
...                                                                                              Serial to Analog
...                                                                                              Serial Queue
...                                                                                              Stepper

@{DEVICE_LIST}                                                                                   XPanel 3.0 Crestron HTML5
...                                                                                              TSW-1070
...                                                                                              CNMK

${legacy_lpz_path}                                                                               ${EXECDIR}/Data/LPZ/Compiler_1_Simpl_LPZ/SET4/SET4.lpz
${legacy_lpz_debug_file_path}                                                                    ${EXECDIR}/Data/LPZ/Compiler_1_Simpl_LPZ/SET4/dump/SET4_SymbolDebugDump.txt

${REMOTE_PATH_OLD}                                                                               C:/DataShare/OLDLPZ
${REMOTE_PATH_NEW}                                                                               C:/DataShare/NEWLPZ

${CONTROL_SYSTEM}                                                                                RMC3
${SOLUTION_NAME}                                                                                 CONSIM_2286
${PROJECT_NAME}                                                                                  CONSIM_2286

        
*** Test Cases ***
Compilation validation with hamburger menu part_1
    [Documentation]
        
    [Tags]                                                                                       regression    compile    vm1    run1    known_failure_2026_09_25    tag1
    [Teardown]                                                                                   Close All Browsers

    #Step 1- Launch CCIDE Application
    Launch CCIDE Application
    
    Custom Create SIMPLE Solution                                                                sol_name=${SOLUTION_NAME}
    ...                                                                                          proj_name=${PROJECT_NAME}
    ...                                                                                          content_type=${CONTROL_SYSTEM}
    ...                                                                                          programming_type=Audio_Distribution
    
    Add Devices                                                                                  @{DEVICE_LIST}
    Sleep                                                                                        1s
    Generate Names to Signal                                                                     TSW-1070
    Sleep                                                                                        1s
    Generate Names to Signal                                                                     CNMK
    Sleep                                                                                        1s

    Add Logic using Double Click                                                                 @{LOGIC_LIST}
    
    Open Device Logic Module                                                                     Serial RAM
    Add Signal name to Logic                                                                     Serial RAM    P1    5d
    Close Device Logic Module                                                                                             
    
    Open Device Logic Module                                                                     Intersystem Communications
    Add Signal name to Logic                                                                     Intersystem Communications    P1    5d
    Add Signal name to Logic                                                                     Intersystem Communications    P2    10d
    Close Device Logic Module                                                                   
    
    Insert Multiple Signal Fields                                                                Serial RAM                        I1L4       998
    Insert Multiple Signal Fields                                                                Analog Buffer                     I1L2       6
    Insert Multiple Signal Fields                                                                Analog Scaling Buffer             I1L2       12
    Insert Multiple Signal Fields                                                                Intersystem Communications        I1L2       2
    Insert Multiple Signal Fields                                                                Intersystem Communications        O1L2       2
    Insert Multiple Signal Fields                                                                Intersystem Communications        I2L1       1002
    Insert Multiple Signal Fields                                                                Intersystem Communications        O2L1       2
    Insert Multiple Signal Fields                                                                Serial Buffer                     I1L2       4
    Insert Multiple Signal Fields                                                                Serial I/O                        I1L3       2
    Insert Multiple Signal Fields                                                                Serial I/O                        O1L2       2
    Insert Multiple Signal Fields                                                                Serial to Analog                  O1L1       2
    Insert Multiple Signal Fields                                                                Stepper                           O1L2       2
    
    FOR                                                                                          ${sig_name}        IN        @{LOGIC_NAMES}
        Generate Names to Signal                                                                 ${sig_name}    
    END
    
    Open Device Logic Module                                                                     Serial RAM
    Click Element                                                                                dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                        1s
    Scrll Editor Down Custom                                                                     10000
    Scrll Editor Down Custom                                                                     10000
    Scrll Editor Down
    Add Signal name to Logic                                                                     Serial RAM    I1L3E8    S-1_select997_1
    Close Device Logic Module                                                                                             
    

    Route Signal Using Copy and Paste                                                           Serial RAM    I1L1    XPanel 3.0 Crestron HTML5    I3L1    ${None}    Serial
    Route Signal Using Copy and Paste                                                           XPanel 3.0 Crestron HTML5    I3L1    XPanel 3.0 Crestron HTML5    O3L1    Serial    Serial
    Route Signal Using Copy and Paste                                                           Serial RAM    I1L2    XPanel 3.0 Crestron HTML5    O1L1    ${None}    ${None}
    Route Signal Using Copy and Paste                                                           Serial RAM    I1L3    XPanel 3.0 Crestron HTML5    O1L2    ${None}    ${None}
    Route Signal Using Copy and Paste                                                           Serial RAM    I1L4    XPanel 3.0 Crestron HTML5    O1L3    ${None}    ${None}
    Route Signal Using Copy and Paste                                                           Serial RAM    I1L5    XPanel 3.0 Crestron HTML5    O1L4    ${None}    ${None}
    Route Signal Using Copy and Paste                                                           Serial RAM    I1L6    XPanel 3.0 Crestron HTML5    O1L5    ${None}    ${None}
    
    Insert '//' to Logics/Modules                                                                Analog Buffer        I1L5
    Insert '//' to Logics/Modules                                                                Analog Buffer        O1L4
    Insert '//' to Logics/Modules                                                                Analog Buffer        I1L6
    Insert '//' to Logics/Modules                                                                Analog Buffer        O1L5
    Insert '//' to Logics/Modules                                                                Analog Buffer        I1L7
    Insert '//' to Logics/Modules                                                                Analog Buffer        O1L6
    Insert '//' to Logics/Modules                                                                Analog Buffer        I1L8
    Insert '//' to Logics/Modules                                                                Analog Buffer        O1L7
    
    Route Signal Using Copy and Paste                                                           Analog Buffer    I1L1    XPanel 3.0 Crestron HTML5    O1L6    ${None}    ${None}
    Route Signal Using Copy and Paste                                                           Analog Buffer    I1L2    XPanel 3.0 Crestron HTML5    O2L1    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Buffer    I1L3    XPanel 3.0 Crestron HTML5    O2L2    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Buffer    I1L4    XPanel 3.0 Crestron HTML5    O2L3    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Buffer    O1L1    XPanel 3.0 Crestron HTML5    I2L1    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Buffer    O1L2    XPanel 3.0 Crestron HTML5    I2L2    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Buffer    O1L3    XPanel 3.0 Crestron HTML5    I2L3    ${None}    Analog
    
    ${ASB_xpath}                                                                                 Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=Analog Scaling Buffer
    
    Scroll Project Explorer Container
    Wait Until Element Is Visible                                                                ${ASB_xpath}
    ...                                                                                          timeout=10s
    Open Context Menu                                                                            ${ASB_xpath}
    Sleep                                                                                        2s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                          timeout=10s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    ...                                                                                          timeout=5s
    Sleep                                                                                        1s
    Click Element                                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                        1s
    
    Open Device Logic Module                                                                                  Analog Scaling Buffer
    Add Signal name to Logic                                                                     Analog Scaling Buffer    I1L1    S-3_scale_factor
    Add Signal name to Logic                                                                     Analog Scaling Buffer    I1L2    S-3_ain1
    Add Signal name to Logic                                                                     Analog Scaling Buffer    I1L3    S-3_ain2
    Add Signal name to Logic                                                                     Analog Scaling Buffer    I1L4    S-3_ain3
    Add Signal name to Logic                                                                     Analog Scaling Buffer    O1L1    S-3_aout1
    Add Signal name to Logic                                                                     Analog Scaling Buffer    O1L2    S-3_aout2
    Add Signal name to Logic                                                                     Analog Scaling Buffer    O1L3    S-3_aout3
    Close Device Logic Module                                                                    
    
    Route Signal Using Copy and Paste                                                           Analog Scaling Buffer    I1L1    XPanel 3.0 Crestron HTML5    O2L4    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Scaling Buffer    I1L2    XPanel 3.0 Crestron HTML5    O2L5    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Scaling Buffer    I1L3    XPanel 3.0 Crestron HTML5    O2L6    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Scaling Buffer    I1L4    XPanel 3.0 Crestron HTML5    O2L7    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Scaling Buffer    O1L1    XPanel 3.0 Crestron HTML5    I2L5    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Scaling Buffer    O1L2    XPanel 3.0 Crestron HTML5    I2L6    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Scaling Buffer    O1L3    XPanel 3.0 Crestron HTML5    I2L7    ${None}    Analog
    
    ${ISC_xpath}                                                                                 Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=Intersystem Communications
        
    Open Context Menu                                                                            ${ISC_xpath}
    Sleep                                                                                        2s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                          timeout=10s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    ...                                                                                          timeout=5s
    Sleep                                                                                        1s
    Click Element                                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                        1s
    
    Open Device Logic Module                                                                     Intersystem Communications
    Add Signal name to Logic                                                                     Intersystem Communications    I1L1    S-4_rx$
    Add Signal name to Logic                                                                     Intersystem Communications    I1L2    S-4_ain1
    Add Signal name to Logic                                                                     Intersystem Communications    I1L3    S-4_ain2
    Add Signal name to Logic                                                                     Intersystem Communications    I1L4    S-4_ain3
    
    Add Signal name to Logic                                                                     Intersystem Communications    O1L1    S-4_tx$
    Add Signal name to Logic                                                                     Intersystem Communications    O1L2    S-4_aout1
    Add Signal name to Logic                                                                     Intersystem Communications    O1L3    S-4_aout2
    Add Signal name to Logic                                                                     Intersystem Communications    O1L4    S-4_aout3
    
    Add Signal name to Logic                                                                     Intersystem Communications    I2L1    S-4_dig_in1
    Add Signal name to Logic                                                                     Intersystem Communications    I2L2    S-4_dig_in2
    Add Signal name to Logic                                                                     Intersystem Communications    I2L3    S-4_dig_in3
    
    Add Signal name to Logic                                                                     Intersystem Communications    O2L1    S-4_dig_out1
    Add Signal name to Logic                                                                     Intersystem Communications    O2L2    S-4_dig_out2
    Add Signal name to Logic                                                                     Intersystem Communications    O2L3    S-4_dig_out3
    Close Device Logic Module                                                               
    
    Route Signal Using Copy and Paste                                                           Intersystem Communications    I1L1    XPanel 3.0 Crestron HTML5    O3L2    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Intersystem Communications    I1L2    XPanel 3.0 Crestron HTML5    O3L3    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Intersystem Communications    I1L3    XPanel 3.0 Crestron HTML5    O3L4    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Intersystem Communications    I1L4    XPanel 3.0 Crestron HTML5    O3L5    ${None}    Serial
    
    Route Signal Using Copy and Paste                                                           Intersystem Communications    O1L1    XPanel 3.0 Crestron HTML5    I3L2    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Intersystem Communications    O1L2    XPanel 3.0 Crestron HTML5    I3L3    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Intersystem Communications    O1L3    XPanel 3.0 Crestron HTML5    I3L4    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Intersystem Communications    O1L4    XPanel 3.0 Crestron HTML5    I3L5    ${None}    Serial
    
    Route Signal Using Copy and Paste                                                           Intersystem Communications    I2L1    XPanel 3.0 Crestron HTML5    O1L7    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Intersystem Communications    I2L2    XPanel 3.0 Crestron HTML5    O1L8    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Intersystem Communications    I2L3    XPanel 3.0 Crestron HTML5    O1L9    ${None}    Digital
    
    Route Signal Using Copy and Paste                                                           Intersystem Communications    O2L1    XPanel 3.0 Crestron HTML5    I1L7    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Intersystem Communications    O2L2    XPanel 3.0 Crestron HTML5    I1L8    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Intersystem Communications    O2L3    XPanel 3.0 Crestron HTML5    I1L9    ${None}    Digital
    
    Route Signal Using Copy and Paste                                                           Serial Buffer    I1L1    XPanel 3.0 Crestron HTML5    O1LA    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Serial Buffer    I1L2    XPanel 3.0 Crestron HTML5    O3L6    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Serial Buffer    I1L3    XPanel 3.0 Crestron HTML5    O3L7    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Serial Buffer    I1L4    XPanel 3.0 Crestron HTML5    O3L8    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Serial Buffer    I1L5    XPanel 3.0 Crestron HTML5    O3L9    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Serial Buffer    I1L6    XPanel 3.0 Crestron HTML5    O3LA    ${None}    Serial
    
    Route Signal Using Copy and Paste                                                           Serial Buffer    O1L1    XPanel 3.0 Crestron HTML5    I3L6    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Serial Buffer    O1L2    XPanel 3.0 Crestron HTML5    I3L7    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Serial Buffer    O1L3    XPanel 3.0 Crestron HTML5    I3L8    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Serial Buffer    O1L4    XPanel 3.0 Crestron HTML5    I3L9    ${None}    Serial
    Route Signal Using Copy and Paste                                                           Serial Buffer    O1L5    XPanel 3.0 Crestron HTML5    I3LA    ${None}    Serial
    
    Open Device Logic Module                                                                    Serial I/O
    Add Signal name to Logic                                                                     Serial I/O    P2    text1
    Add Signal name to Logic                                                                     Serial I/O    P3    text2
    Add Signal name to Logic                                                                     Serial I/O    P4    text3
    Add Signal name to Logic                                                                     Serial I/O    P5    text4
    Add Signal name to Logic                                                                     Serial I/O    P6    text5
    Add Signal name to Logic                                                                     Serial I/O    P7    text6
    Add Signal name to Logic                                                                     Serial I/O    P1    ,
    Close Device Logic Module                                                               
    
    Open Device Logic Module                                                                    Analog Scaler w/o Zero Pass
    Add Signal name to Logic                                                                     Analog Scaler w/o Zero Pass    P1    5%
    Add Signal name to Logic                                                                     Analog Scaler w/o Zero Pass    P2    10%
    Add Signal name to Logic                                                                     Analog Scaler w/o Zero Pass    P3    4%
    Close Device Logic Module                                                              
    
    Route Signal Using Copy and Paste                                                           Analog Scaler w/o Zero Pass    I1L1    XPanel 3.0 Crestron HTML5    O2L8    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Analog Scaler w/o Zero Pass    O1L1    XPanel 3.0 Crestron HTML5    I2L8    ${None}    Analog
    
    Open Device Logic Module                                                                    Serial to Analog
    Add Signal name to Logic                                                                     Serial to Analog    P1    5h
    Close Device Logic Module
    
    Route Signal Using Copy and Paste                                                           Serial to Analog    O1L1    XPanel 3.0 Crestron HTML5    I2L9    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Serial to Analog    O1L2    XPanel 3.0 Crestron HTML5    I2LA    ${None}    Analog
    Route Signal Using Copy and Paste                                                           Serial to Analog    O1L3    XPanel 3.0 Crestron HTML5    I2LB    ${None}    Analog
    
    Route Signal Using Copy and Paste                                                           Serial to Analog    I1L1    XPanel 3.0 Crestron HTML5    O3LB    ${None}    Serial
    
    Open Device Logic Module                                                                    Serial Queue
    Add Signal name to Logic                                                                     Serial Queue    P1    5d
    Close Device Logic Module
    
    Route Signal Using Copy and Paste                                                           Serial Queue    I1L2    XPanel 3.0 Crestron HTML5    O1L10    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Serial Queue    I1L3    XPanel 3.0 Crestron HTML5    O1L11    ${None}    Digital
    
    Open Device Logic Module                                                                    Stepper
    Add Signal name to Logic                                                                     Stepper    P1    1s
    Add Signal name to Logic                                                                     Stepper    P2    5s
    Add Signal name to Logic                                                                     Stepper    P3    2s
    Add Signal name to Logic                                                                     Stepper    P4    10s
    Add Signal name to Logic                                                                     Stepper    P5    3s
    Add Signal name to Logic                                                                     Stepper    P6    15s
    Close Device Logic Module                                                                
    
    Route Signal Using Copy and Paste                                                           Stepper    O1L1    XPanel 3.0 Crestron HTML5    I1LB    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Stepper    O1L2    XPanel 3.0 Crestron HTML5    I1LC    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Stepper    O1L3    XPanel 3.0 Crestron HTML5    I1LD    ${None}    Digital
    Route Signal Using Copy and Paste                                                           Stepper    O1L4    XPanel 3.0 Crestron HTML5    I1LE    ${None}    Digital
    Sleep                                                                                        1s 
    Click On Save in ToolBar Menu
    Sleep                                                                                        1s 
    
    Compiling the project
    ...                                                                                          type=xpath
    ...                                                                                          locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Log                                                                                          before            console=yes  
   
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        ${directory_path}=                                                                       Catenate        /Users/%{USER}/Documents/Crestron/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/${PROJECT_NAME}.lpz
        Remote Connect And validate in MAC                                                       ${directory_path}   
    ELSE
        ${directory_path}=                                                                       Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/${PROJECT_NAME}.lpz
        ${dump_file_path}=                                                                       Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions/${PROJECT_NAME}/${PROJECT_NAME}/output/dump/${PROJECT_NAME}_SymbolDebugDump.txt
        Run Dump Untility And Validate in Windows                                                ${directory_path}       ${legacy_lpz_path}    ${legacy_lpz_debug_file_path}     ${dump_file_path}
    END
    #Step 2 - Open the solution for CLX-1DIM8
    
   #Check EULA File Exists in the system
    Check EULA File Exists


 

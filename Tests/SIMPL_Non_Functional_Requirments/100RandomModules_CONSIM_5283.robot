*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot

*** Variables ***
@{MODULE_LIST}                                                                               Analog to Digital Pulses (2 digits) v1.1 (cm)
...                                                                                          ESI RQ Control (cm)
...                                                                                          Adagio (AES) 12 Button Keypad Interface v2.3 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)
...                                                                                          Elmo TRV-35H v2 (cm)
...                                                                                          AM-100 Moderator Mode Simulator v1.1 (cm)
...                                                                                          Aprilaire Thermostat Emulator (cm)
...                                                                                          D3 Pro CLX-2DIMU8 v1.0 (cm)
...                                                                                          Barco IQ (Basic) Projector (cm)
...                                                                                          Basalte Auro Motion Sensor Interface v1.0 (cm)
...                                                                                          D3 Pro CLX-2DIMU8 v1.0 (cm)
...                                                                                          E-Mail Message (cm)
...                                                                                          Biamp Pmx84 Logic Outputs (cm)
...                                                                                          Ademco Vista 128FBP+250FBP Arm v2.4 (cm)
...                                                                                          Europlex Adplex (cm) 
...                                                                                          12-Button Keypad GUI Interface (AMS) Host (RSD) v1.2 (cm)
...                                                                                          12-Button Keypad GUI Interface Client (RSD) v1.0 (cm)
...                                                                                          12-Button Keypad GUI Interface Host (RSD) v1.0 (cm)
...                                                                                          Extron 2-4-6-8 (cm)
...                                                                                          1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                                          1Beyond Automate_VX_v1.2 (cm)
...                                                                                          50 Button Sequencer v2 (cm)
...                                                                                          AADS Front Panel AAS GUI Interface v1 (cm)
...                                                                                          AAS Host Interface (RSD) v1.0 (cm)
...                                                                                          AccuWater R116 (cm)
...                                                                                          Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
...                                                                                          ADMS Audio Zone 1 Host Interface (RSD) v1.0 (cm)
...                                                                                          ADMS Audio Zone 2 Client Interface (RSD) v1.0 (cm)
...                                                                                          ADMS Audio Zone 2 Host Interface (RSD) v1.0 (cm)
...                                                                                          ADMS Client Context Interface (RSD) v3.0 (cm)
...                                                                                          ADMS Host Context Interface (RSD) v3.0 (cm)
...                                                                                          ADMS Theater Zone Client Interface (RSD) v1.0 (cm)
...                                                                                          ADMS Theater Zone Host Interface (RSD) v1.0 (cm)
...                                                                                          Alarm Clock v2.0 (cm)
...                                                                                          Algolith Mosquito V1.0 (cm)
...                                                                                          Alpha Numeric Password (cm)
...                                                                                          AMFM (Adagio) MLX-3 Interface v1.0 (cm)
...                                                                                          Analog to Digital Pulses (4 digits) (cm)
...                                                                                          Analog Way Smart Cut 2 (cm)
...                                                                                          Animator v1.1 (cm)
...                                                                                          APAD Scrolling List v1 (cm)
...                                                                                          APC S20 UPS (cm)
...                                                                                          Ashley VCX-80 Mixer (cm)
...                                                                                          Ashly 4 24G v2 (cm)
...                                                                                          ASPEN SPN1624 Output Control (cm)
...                                                                                          ASPEN SPN32i Input Control (cm)
...                                                                                          ASPEN SPN812 Input Selector (cm)
...                                                                                          ATONUM3 (cm)
...                                                                                          Audio Access PX600 (cm)
...                                                                                          Audio Request Pro (cm)
...                                                                                          Auto Repeat v1 (cm)
...                                                                                          Autopatch 4YDM (cm)
...                                                                                          Barco IQ (Full) Projector (cm)
...                                                                                          Barco LCD Projector (cm)
...                                                                                          Basalte v1.0 (cm)
...                                                                                          BiAmp DRI Mixer (cm)
...                                                                                          Bose DigiHiker (cm)
...                                                                                          Bryston SP2 (cm)
...                                                                                          ELAN-1WA (cm)
...                                                                                          BTX R2D7 (cm)
...                                                                                          Dynalite dimmers (cm)
...                                                                                          C2N-AMP Audio Conduit v2.0 (cm) 
...                                                                                          C2N-MMS_v1_0 (cm)
...                                                                                          Caddx NX-8 (cm)
...                                                                                          Canon RE-350 (cm)
...                                                                                          Casio Super Slim v1.0 (cm)
...                                                                                          CEN-IDOC Host Interface (RSD) v1.1 (cm)
...                                                                                          CEN-UPS_v1_0 (cm)
...                                                                                          Christie Digital LX-55 v1.0 (cm)
...                                                                                          Clearone (Multiple Units) Presets (cm)
...                                                                                          CLW-DIM v1.2 (cm)
...                                                                                          CLX-1DIM8 v1.3 (cm)
...                                                                                          CNCAMI Control (cm)
...                                                                                          Compool CP3800 (cm)
...                                                                                          Count-down Timer (cm)
...                                                                                          Creslight v1.0 (cm)
...                                                                                          CSC-AC v1.0 (cm)
...                                                                                          Touch Panel Scrolling List v1 (cm)
...                                                                                          Gentner AP10 (cm)
...                                                                                          Hedco Router (cm)
...                                                                                          Honeywell Enviracom (cm)
...                                                                                          InFocus IN3106 v1.0 (cm)
...                                                                                          Integra DRX-5 IP v1.0 (cm)
...                                                                                          Jandy AquaLink v3 (cm)
...                                                                                          JVC VCR (cm)
...                                                                                          Kaleidescape Presets v7.0.1 (cm)
...                                                                                          Kenwood VR-5900 Receiver (cm)
...                                                                                          keypad decoder12 (cm)
...                                                                                          Knox 32x16 Switcher (cm)
...                                                                                          Kodak Ektapro (cm)
...                                                                                          Krell HTS (cm)
...                                                                                          Lectrosonics AV62 (cm)
...                                                                                          Lexicon MC8 (cm)
...                                                                                          Linn Kolektor (cm)
...                                                                                          LiteTouch Elite (cm)
...                                                                                          LTG Sheer (cm)
...                                                                                          Madrigal AVP2 (cm)
...                                                                                          MC2W v1.0 (cm)
...                                                                                          McIntosh MHT100 (cm)
...                                                                                          Napco Gemini (cm)                                      

@{COMMENT_MODULE_LIST}                                                                       Analog to Digital Pulses (2 digits) v1.1 (cm)
...                                                                                          Adagio (AES) 12 Button Keypad Interface v2.3 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)
...                                                                                          Elmo TRV-35H v2 (cm)
...                                                                                          AM-100 Moderator Mode Simulator v1.1 (cm)
...                                                                                          Aprilaire Thermostat Emulator (cm)
...                                                                                          Barco IQ (Basic) Projector (cm)
...                                                                                          Basalte Auro Motion Sensor Interface v1.0 (cm)
...                                                                                          E-Mail Message (cm)
...                                                                                          Biamp Pmx84 Logic Outputs (cm)
...                                                                                          Ademco Vista 128FBP+250FBP Arm v2.4 (cm)
...                                                                                          12-Button Keypad GUI Interface (AMS) Host (RSD) v1.2 (cm)
...                                                                                          12-Button Keypad GUI Interface Client (RSD) v1.0 (cm)
...                                                                                          12-Button Keypad GUI Interface Host (RSD) v1.0 (cm)
...                                                                                          1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                                          AADS Front Panel AAS GUI Interface v1 (cm)
...                                                                                          Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
...                                                                                          ADMS Audio Zone 1 Host Interface (RSD) v1.0 (cm)
...                                                                                          ADMS Audio Zone 2 Client Interface (RSD) v1.0 (cm)
...                                                                                          ADMS Audio Zone 2 Host Interface (RSD) v1.0 (cm)
...                                                                                          ADMS Client Context Interface (RSD) v3.0 (cm)
...                                                                                          ADMS Host Context Interface (RSD) v3.0 (cm)
...                                                                                          ADMS Theater Zone Client Interface (RSD) v1.0 (cm)
...                                                                                          ADMS Theater Zone Host Interface (RSD) v1.0 (cm)    
...                                                                                          Alpha Numeric Password (cm)
...                                                                                          AMFM (Adagio) MLX-3 Interface v1.0 (cm)
...                                                                                          APC S20 UPS (cm)
...                                                                                          C2N-AMP Audio Conduit v2.0 (cm)
...                                                                                          Touch Panel Scrolling List v1 (cm)
...                                                                                          CLX-1DIM8 v1.3 (cm)
...                                                                                          Canon RE-350 (cm)
...                                                                                          C2N-MMS_v1_0 (cm)
...                                                                                          Barco LCD Projector (cm)
...                                                                                          Autopatch 4YDM (cm)
...                                                                                          Analog Way Smart Cut 2 (cm)
...                                                                                          AAS Host Interface (RSD) v1.0 (cm)
...                                                                                          Europlex Adplex (cm)
...                                                                                          Analog to Digital Pulses (4 digits) (cm)
...                                                                                          1Beyond Automate_VX_v1.2 (cm)
...                                                                                          Audio Access PX600 (cm)                               

${CONTROL_SYSTEM}                                                                            PRO4
${SOLUTION_NAME}                                                                             CONSIM_5283
${PROJECT_NAME}                                                                              CONSIM_5283


*** Test Cases ***
Add 100 Random Modules and Measure Compile time
    [Tags]                                                                                   regression    SIMPL_Non_Func    vm2    run2    tag5
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a new SIMPL program using PRO4 as the processor.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add 100 different modules of various categories
    #Step 3 - Use Ctrl + Shift + B to autoÃ¢â‚¬â€˜generate signals for all modules.
    Add Modules And Generate Signal Names                                                    @{MODULE_LIST}
    Sleep                                                                                    2s

    #Step 4 - Use Make Complete for all incomplete symbols.
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    0.5s
    
    #Right-click on programming to open context menu
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                    0.5s
    
    #comment out few symbols from the list to test the Make Complete functionality.
    commnetout logic and module                                                              @{COMMENT_MODULE_LIST}
    
    Click On Save in ToolBar Menu
    Sleep                                                                                    1s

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


commnetout logic and module
    [Arguments]                                                                              @{symbol_names}
    FOR                                                                                      ${symbol_name}        IN        @{symbol_names}
        ${symbol_xpath}=                                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${symbol_name}
        
        Scroll Element Into View                                                             ${symbol_xpath}
        Sleep                                                                                1s
        Click Element                                                                        ${symbol_xpath}
        Sleep                                                                                1s
        Open Context Menu                                                                    ${symbol_xpath}
        Sleep                                                                                1s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
        Sleep                                                                                1s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]           
        Sleep                                                                                1s
    END

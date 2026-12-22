*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot


*** Variables ***

@{DEVICE_NAMES}                                                                                   TSW-1070
...                                                                                               CEN-GWEXER
...                                                                                               TSR-302 (EX)

@{MODULE_NAMES}                                                                                   Ademco Vista 128FBP+250FBP Arm v2.4 (cm)
...                                                                                               ADMS Client Context Interface (RSD) v3.0 (cm)
...                                                                                               Analog to Digital Pulses (2 digits) v1.1 (cm)
...                                                                                               AM-100 Moderator Mode Simulator v1.1 (cm)
...                                                                                               Aprilaire Thermostat Emulator (cm)
...                                                                                               ASPEN SPN812 - SPN1612 - SPN2412 Output Selector (cm)
...                                                                                               Barco IQ (Basic) Projector (cm)
...                                                                                               Basalte Auro Motion Sensor Interface v1.0 (cm)
...                                                                                               D3 Pro CLX-2DIMU8 v1.0 (cm)
...                                                                                               E-Mail Message (cm)
...                                                                                               Biamp Pmx84 Logic Outputs (cm)             

@{MODULE_NAMES_1}                                                                                 Ademco Vista 128FBP+250FBP Arm v2.4 (cm)
...                                                                                               Aprilaire Thermostat Emulator (cm)
...                                                                                               ASPEN SPN812 - SPN1612 - SPN2412 Output Selector (cm)
...                                                                                               Barco IQ (Basic) Projector (cm)
...                                                                                               Biamp Pmx84 Logic Outputs (cm)             

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3978
${PROJECT_NAME}                                                                                   CONSIM_3978

${LONG_NAME}                                                                                     s1_abcdeakinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345_1 

*** Test Cases ***
Module Compilation

    [Tags]                                                                                        regression    compile    vm2    run3    tag3


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system Mc4 in construct simpl plugin app
    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    
    #Step 2 - Drag and drop following modules Ademco Vista 128FBP+250FBP Arm 2.4 (cm),  ADMS Client Context Interface (RSD) v3.0 (cm), 
    # Analog to Digital Pulses (2 digits) v1.1 (cm), AM-100 Moderator Mode Simulator v1.1 (cm), Aprilaire Thermostat Emulator (cm), 
    # ASPEN SPN812 - SPN1612 - SPN2412 Output Selector (cm), Barco IQ (Basic) Projector (cm), Basalte Auro Motion Sensor Interface v1.0 (cm), 3 Pro CLX-2DIMU8 v1.0 (cm), 
    # E-Mail Message (cm), Biamp Pmx84 Logic Outputs (cm)
    Add Modules                                                                                   @{MODULE_NAMES}

    #Step 3 - Give atleast one signal name with 0, Give atleast one signal name with 1, Give atleast one signal name with 256 char long name, 
    # Give atleast one signal name with special chars ; : , ' \t \n \r \", Give atleast one signal having // in beggining signal name, 
    # Delete now all earlier given signal names and use Ctrl + Shift + B
    FOR                                                                                           ${module_name}        IN        @{MODULE_NAMES_1}
        Scroll Element Into View                                                                  locator=xpath://div[contains(@id,'${module_name}')]
        Double Click Element                                                                      locator=xpath://div[contains(@id,'${module_name}')]  
        Sleep                                                                                     3s
        Add Signal Name to Logic                                                                  logic_name=${module_name}    signal_side=I1L1    signal_name=0
        Sleep                                                                                     3s
        Add Signal Name to Logic                                                                  logic_name=${module_name}    signal_side=I1L1    signal_name=1
        Sleep                                                                                     3s
        Add Signal Name to Logic                                                                  logic_name=${module_name}    signal_side=I1L1    signal_name=${LONG_NAME}
        Sleep                                                                                     3s
        Add Signal Name to Logic                                                                  logic_name=${module_name}    signal_side=I1L3    signal_name=;
        Sleep                                                                                     3s
        Close Device Logic Module
        Sleep                                                                                     3s
        Insert '//' to Logics/Modules                                                             ${module_name}        I1L1
    END
    #Step 4 - Add module with drag and drop ADMS Client Context Interface(RSD) v3.0 (cm)
    Add Modules                                                                                   ADMS Client Context Interface (RSD) v3.0 (cm)
    

    #Step 5 - comment out module ADMS Client Context Interface(RSD) v3.0 (cm)
    Check comment out with right click menu on Project tree                                       name=ADMS Client Context Interface (RSD) v3.0 (cm)

    #Step 6 - Add module with double click Biamp AudiaFlex + Nexia Preset Control, Copy and paste module Biamp AudiaFlex + Nexia Preset Control
    Add Modules                                                                                   Biamp AudiaFlex + Nexia Preset Control v7.1 (cm)
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         3s
    Copy Logic or Module Using Tool Bar                                                           Biamp AudiaFlex + Nexia Preset Control v7.1 (cm)
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${count}=        Get count of Logic or Module or device                                       Biamp AudiaFlex + Nexia Preset Control v7.1 (cm)
    Should Be Equal As Integers                                                                   ${count}    2
    
    #Step 7 - Delete pasted module Biamp AudiaFlex + Nexia Preset Control
    SeleniumLibrary.Press Keys                                                                    //div[contains(@id, "S-14")]     DELETE
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]          timeout=5s
    Click Element                                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    Sleep                                                                                         3s
    
    #Step 8 - Make symbol complete for remaining module Biamp AudiaFlex + Nexia Preset Control
    Complete Logics/Modules                                                                       Biamp AudiaFlex + Nexia Preset Control v7.1 (cm)   


    #Step 9 - Add module with double click Animator v1.1 (cm)
    Add Modules                                                                                   Animator v1.1 (cm)
    
    #Step 10 - Add device TSW-1070, Add device CEN-GWEXER, Add device TSR-302(EX)
    Add Devices                                                                                   @{DEVICE_NAMES}
        
    #Step 11 - Use Ctrl+Shift+B on module Animator v1.1 (cm)
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    ${os_name}=    Get Operating System Name
    ${ctrl}=    Set Variable If    '${os_name}' == 'Darwin'    COMMAND    CTRL
    SeleniumLibrary.Press Keys                                                                    //div[contains(@id,'Animator v1.1 (cm)')]    ${ctrl}+SHIFT+b     ENTER
    
    #Step 12 - Drag 5 digital joins and drop first 5 Digital joins of TSW-1070 on opposite que
    Wait Until Element Is Visible    (//igc-dockmanager)[1]//div[@id='solution-explorer-pane']//div[@class='project-details-visible']//li//div[contains(@id,'Hardware')]    timeout=10s
    SeleniumLibrary.Click Element    (//igc-dockmanager)[1]//div[@id='solution-explorer-pane']//div[@class='project-details-visible']//li//div[contains(@id,'Hardware')]
    Sleep  1s
    Scroll Element Into View         (//igc-dockmanager)[1]//div[@id='solution-explorer-pane']//div[@class='project-details-visible']//li//div[@id='Programming']
    SeleniumLibrary.Click Element    (//igc-dockmanager)[1]//div[@id='solution-explorer-pane']//div[@class='project-details-visible']//li//div[@id='Programming']
    
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    Drag and Drop Signal from Device/Logic/Module to Device/Logic/Module                          TSW-1070        
    ...                                                                                           Animator v1.1 (cm)      
    ...                                                                                           I1L1        
    ...                                                                                           I1L1     
    

    #Step 13 - Drag 1 Analog join and drop it to first analog join of TSR-302(EX) on opposite que
    Drag and Drop Signal from Device/Logic/Module to Device/Logic/Module                          TSR-302 (EX)        
    ...                                                                                           Animator v1.1 (cm)      
    ...                                                                                           I1L1        
    ...                                                                                           I1L3     
    
    
    #Step 14 - Make the programming complete from the Programming node context menu, compile and verify the .lpz file
    Open Context Menu for xpath                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Safe Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Wait Until Element Is Not Visible                                                             ${CCIDE_Locators}[speed_key][incomplete]    timeout=30s
    ...                                                                                           error=Programming still shows Incomplete Descendants after Make Complete.
    ${build_start}=    Evaluate    time.time()    modules=time
    Click Element                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    ${build_output}=    Verify LPZ Generated In Build Output
    Should Contain                                                                                ${build_output}    ${PROJECT_NAME}.lpz
    ${lpz_path}=    Find LPZ Written Since                                                        ${build_start}    ${SOLUTION_NAME}
    Should End With                                                                               ${lpz_path}    ${PROJECT_NAME}.lpz

    #Step 15 - Make identical project in simpl
    #Step 16 - Compare Construct lpz file with simpl construct lpz using dump utility
    
    #Check EULA File Exists in the system
    Check EULA File Exists

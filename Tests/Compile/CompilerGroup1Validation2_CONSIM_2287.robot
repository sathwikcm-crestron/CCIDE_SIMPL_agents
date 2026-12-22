*** Settings ***
Resource                                                                                         Resources/Keywords/CompilationLogic.robot
Library                                                                                          Resources/Utils/power_shell.py
Library                                                                                          SSHLibrary


*** Variables ***

@{DEVICE_LIST}                                                                                   HZ2-KPCN
...                                                                                              C2N-CBD-E
...                                                                                              CLX-1DIM8
...                                                                                              TSW-1070
...                                                                                              Crestron One

@{DEVICE_NAME_LIST}                                                                              HZ2-KPCN Button/LED Functions
...                                                                                              HZ2-KPCN Advanced Button Events
...                                                                                              HZ2-KPCN Backlight LED Settings
...                                                                                              HZ2-KPCN Versiport
...                                                                                              C2N-CBD-E
...                                                                                              C2N-CBD Advanced Button Events
...                                                                                              C2N-CBD-E Brightness and Bargraph Functions
...                                                                                              CLX-1DIM8
...                                                                                              TSW-1070
...                                                                                              Crestron One

${legacy_lpz_path}                                                                               ${EXECDIR}/Data/LPZ/Compilier_2_Simpl_LPZ/set5/set5_devices.lpz
${legacy_lpz_debug_file_path}                                                                    ${EXECDIR}/Data/LPZ/Compilier_2_Simpl_LPZ/set5/dump/set5_devices_SymbolDebugDump.txt

${HOST}                                                                                          10.88.2.29
${USERNAME}                                                                                      qeadmin
${PASSWORD}                                                                                      Cr3$tr0n321!

${REMOTE_PATH_OLD}                                                                               C:/DataShare/OLDLPZ
${REMOTE_PATH_NEW}                                                                               C:/DataShare/NEWLPZ

${CONTROL_SYSTEM}                                                                                MC4
${SOLUTION_NAME}                                                                                 CONSIM_2287
${PROJECT_NAME}                                                                                  CONSIM_2287


*** Keywords ***
Generate Names to Signal
    [Arguments]                                                                                  ${logic}
    ${logic_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${logic}
    
    # Sleep                                                                                        1s
    # Scroll Element Into View                                                                     ${logic_xpath}
    Sleep                                                                                        1s
    Double Click Element                                                                         ${logic_xpath}
    Sleep                                                                                        1s
    Click Element                                                                                ${logic_xpath}
    Sleep                                                                                        1s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    CTRL+SHIFT+B
    END
    Sleep                                                                                        1s
    
    ${exists}=    Run Keyword And Return Status    Element Should Be Visible                     dom:${CCIDE_ShadowRoot}[close]
    IF    ${exists}
        Close Device Logic Module
    END
    Sleep                                                                                        1s
Open Signal
    [Arguments]                                                                                  ${logic}
    ${logic_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${logic}

    Scroll Element Into View                                                                     ${logic_xpath}
    Sleep                                                                                        1s
    Double Click Element                                                                         ${logic_xpath}
    Sleep                                                                                        1s

Close Signal
    [Arguments]                                                                                  ${logic}
    ${logic_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${logic}

    Scroll Element Into View                                                                     ${logic_xpath}
    Sleep                                                                                        1s
    Close Device Logic Module

Open Symbol Until Pin Visible
    # The title check in 'Verify Device Logic Module Is Open' also matches the tree node, so confirm via the symbol's own pin.
    [Arguments]                                                                                  ${logic}    ${signal_side}
    ${pin_xpath}=                                                                                Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                          replacing_value={device_name}
    ...                                                                                          new_value=${logic}
    ${pin_xpath}=                                                                                Custom Dynamically Change the XPath
    ...                                                                                          ${pin_xpath}
    ...                                                                                          replacing_value={signal_side}
    ...                                                                                          new_value=${signal_side}
    ${logic_xpath}=                                                                              Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${logic}
    FOR    ${attempt}    IN RANGE    1    5
        ${pin_visible}=                                                                          Run Keyword And Return Status
        ...                                                                                      Wait Until Element Is Visible    ${pin_xpath}    timeout=5s
        IF    ${pin_visible}    RETURN
        Log                                                                                      Attempt ${attempt}: ${logic} editor not active, reopening via Show Detail.    console=yes
        Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        Sleep                                                                                    1s
        Click Element                                                                            ${logic_xpath}
        Open Context Menu                                                                        ${logic_xpath}
        Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
        Safe Click Element                                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                    2s
    END
    Wait Until Element Is Visible                                                                ${pin_xpath}    timeout=10s
    ...                                                                                          error=${logic} detail view did not open (pin ${signal_side} not visible).
    Sleep                                                                                        1s

Update Value to Parameter Field
    [Arguments]                                                                                  ${device_name}    ${parameter_filed_name}        ${parameter_value}        
    ${signal_name_xpath}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                          replacing_value={device_name}
    ...                                                                                          new_value=${device_name}

    ${signal_xpath}=                                                                             Custom Dynamically Change the XPath
    ...                                                                                          ${signal_name_xpath}
    ...                                                                                          replacing_value={signal_side}
    ...                                                                                          new_value=${parameter_filed_name}
    
    Click Element                                                                                ${signal_xpath}
    Sleep                                                                                        1s
    Double Click Element                                                                         ${signal_xpath}
    Sleep                                                                                        1s
    Click Element                                                                                ${signal_xpath}
    Sleep                                                                                        1s
    Wait Until Page Contains                                                                     ${parameter_value}    10s
    Click Element                                                                                //*[normalize-space(.)='${parameter_value}']
    Sleep                                                                                        1s
    

*** Test Cases ***
Compilation validation with hamburger menu part_2
    [Documentation]
        
    [Tags]                                                                                       regression    compile    vm2    run1    known_failure_2026_09_25    tag2
    [Teardown]                                                                                   Close All Browsers

    #Step 1- Launch CCIDE Application
    Launch CCIDE Application
    
    Custom Create SIMPLE Solution                                                                sol_name=${SOLUTION_NAME}
    ...                                                                                          proj_name=${PROJECT_NAME}
    ...                                                                                          content_type=${CONTROL_SYSTEM}
    ...                                                                                          programming_type=Audio_Distribution
    
    Add Devices                                                                                  @{DEVICE_LIST}
    
    FOR                                                                                          ${dev_name}        IN        @{DEVICE_NAME_LIST}
        Generate Names to Signal                                                                 ${dev_name}    
    END
    
    # ---------- Resolve Signal XPath (Device 1) ----------
    
    
    Open Signal                                                                                  CLX-1DIM8
    Sleep                                                                                        1s
    #Verify Device Logic Module Is Open using Double Click                                        CLX-1DIM8    CLX-1DIM8
    Update Value to Parameter Field                                                              CLX-1DIM8    P1        incandescent [1d]
    Update Value to Parameter Field                                                              CLX-1DIM8    P2        non-dim [0d]
    Update Value to Parameter Field                                                              CLX-1DIM8    P3        fluorescent [2d]
    Update Value to Parameter Field                                                              CLX-1DIM8    P4        cold-cathode [3d]
    Update Value to Parameter Field                                                              CLX-1DIM8    P5        neon [4d]
    Update Value to Parameter Field                                                              CLX-1DIM8    P6        magnetic-low-voltage [6d]
    Update Value to Parameter Field                                                              CLX-1DIM8    P7        non-dim [0d]
    Update Value to Parameter Field                                                              CLX-1DIM8    P8        incandescent [1d]
    Close Device Logic Module                           
    Sleep                                                                                        1s
    # A stale CLX-1DIM8 editor header can stay docked and cover the next editor; clear all editors first.
    Click Element                                                                                ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                        1s
    
    Open Signal                                                                                  Project Name
    Open Symbol Until Pin Visible                                                                Project Name    P1
    Add Signal name to Logic                                                                     Project Name    P1    test-project
    Close Device Logic Module
    Click Element                                                                                ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    Route Signal Using Copy and Paste                                                            HZ2-KPCN Versiport    I1L22    HZ2-KPCN Versiport    O1L1    ${None}    ${None}
    Route Signal Using Copy and Paste                                                            HZ2-KPCN Versiport    I1L23    HZ2-KPCN Versiport    O1L2    ${None}    ${None}
    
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


 

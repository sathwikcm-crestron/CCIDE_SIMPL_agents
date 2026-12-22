*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot

*** Variables ***
@{LOGIC_LIST}                                                                                Analog Preset 
...                                                                                          Analog Buffer
...                                                                                          Analog Ramp
...                                                                                          Serial I/O
...                                                                                          Toggle    
...                                                                                          AND                                                                             


@{DEVICE_LIST}                                                                               TSW-1060
...                                                                                          TSW-1070
...                                                                                          TST-1080
...                                                                                          CEN-SWPOE-16                                

@{MODULE_LIST}                                                                               AAE Hardware Interface v1.0 (cm)
...                                                                                          AAS Client Interface (RSD) v1.4 (cm)                                     


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5286
${PROJECT_NAME}                                                                              CONSIM_5286


** Test Cases ***
Paste Special Different Ways
    [Tags]                                                                                   regression    application_operation    vm2    run4    tag1
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a SIMPL Project with CP4 Hardware.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s

    #Step 2 - Add devices TSW-1060, TSW-1070, TST-1080 to the project. Add modules AAE Hardware interface v1.0 (cm) and 
    # AAS client interface (RSD) V1.4 (cm). Verify if the modules are added.
    Add Devices                                                                              @{DEVICE_LIST}
    
    Add Modules                                                                              @{MODULE_LIST}

    Sleep                                                                                    2s
    
    #Step 3 - Open the detailed view of the AAE Hardware interface v1.0 (cm), and AAS client interface (RSD) V1.4 (cm) click on any output signal 
    # and program 1 output signal(name: a1b1) and copy 1 signal. Also verify when the user copies multiple signals, paste special option is disabled.
    # Open AAE Hardware Interface
    ${aae_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=AAE Hardware Interface v1.0 (cm)
    
    Scroll Element Into View                                                                 ${aae_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${aae_xpath}
    Sleep                                                                                    2s
    
    Add Signal name to Logic                                                                 AAE Hardware Interface v1.0 (cm)    I1L6    a1b1
    
    Add Signal name to Logic                                                                 AAE Hardware Interface v1.0 (cm)    I1L7    a2b1
    
    Select Signal On A Logic                                                                 AAE Hardware Interface v1.0 (cm)    I1L6
    Select Multiple Signals                                                                  number=1                            
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[tool_bar][tool_bar_paste_special_button_disabled]    timeout=10s
    Sleep                                                                                    0.5s
    
    #Step 4 - Open the detailed view of TSW-1060, and paste special the copied signal with keyboard shortcut "ctrl + shift + v", verify a prompt 
    # for paste special is displayed.
    Select Signal On A Logic                                                                 AAE Hardware Interface v1.0 (cm)    I1L6
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    Close Device Logic Module
    Sleep                                                                                    1s
    
    ${tsw_1060_xpath}                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1060
    
    Scroll Element Into View                                                                 ${tsw_1060_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tsw_1060_xpath}
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 TSW-1060    I1L1
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    

    #Step 5 - Verify the prompt for paste special contains these details: 2 radio buttons for "Increment First Numeric Component" and 
    # "Increment Last Numeric Component". Choose "Increment First Numeric component". "Number of copies" option and the user should be able to 
    # change the value using arrows or by entering the values manually. Give value as 5.
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Sleep                                                                                    0.5s
    
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    COMMAND+a    BACKSPACE
    ELSE
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    CTRL+a    BACKSPACE
    END
    
    Sleep                                                                                    0.5s
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    5
    Sleep                                                                                    0.5s
    
    #Step 6 - Give "Number of copies" as 5 and click OK and verify the 5 signals are added.
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][cancel_button]
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    ${sig_1}=                                                                                Get Signal Text    name=TSW-1060    signal_side=I1L1
    ${sig_2}=                                                                                Get Signal Text    name=TSW-1060    signal_side=I1L2
    ${sig_3}=                                                                                Get Signal Text    name=TSW-1060    signal_side=I1L3
    ${sig_4}=                                                                                Get Signal Text    name=TSW-1060    signal_side=I1L4
    ${sig_5}=                                                                                Get Signal Text    name=TSW-1060    signal_side=I1L5
    
    Should Be Equal As Strings                                                               ${sig_1}    a2b1
    Should Be Equal As Strings                                                               ${sig_2}    a3b1
    Should Be Equal As Strings                                                               ${sig_3}    a4b1
    Should Be Equal As Strings                                                               ${sig_4}    a5b1
    Should Be Equal As Strings                                                               ${sig_5}    a6b1
    Close Device Logic Module
    Sleep                                                                                    1s

    #Step 7 - Open the detailed view of AAS client interface (RSD) V1.4 (cm) module(if not add this module to the project).
    # Open AAS Client Interface
    ${aas_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=AAS Client Interface (RSD) v1.4 (cm)
    
    Scroll Element Into View                                                                 ${aas_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${aas_xpath}
    Sleep                                                                                    2s
    Click Element                                                                            dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                    0.5s
    
    #Step 8 - Click on any input signal, paste the copied signal in empty signal via Application menu > edit > Paste special and verify a prompt 
    # is displayed
    Select Signal On A Logic                                                                 AAS Client Interface (RSD) v1.4 (cm)    I1L1
    # Use Edit menu for paste special
    Click Element                                                                            ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                    0.5s
    Click Element                                                                            ${CCIDE_Locators}[menu][Edit][paste_special]
    Sleep                                                                                    1s
        
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
        
    #Step 9 - Verify the prompt for paste special contains these details: 2 radio buttons for "Increment First Numeric Component" and 
    # "Increment Last Numeric Component". Choose "Increment First Numeric component". "Number of copies" option and the user should be able to 
    # change the value using arrows or by entering the values manually. Give value as 5.
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Sleep                                                                                    0.5s
    
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    COMMAND+a    BACKSPACE
    ELSE
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    CTRL+a    BACKSPACE
    END
    
    Sleep                                                                                    0.5s
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    5
    Sleep                                                                                    0.5s
    
    #Step 10 - Give "Number of copies" as 5 and click OK and verify the 5 signals are added.
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][cancel_button]
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    ${sig_1}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=I1L1
    ${sig_2}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=I1L2
    ${sig_3}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=I1L3
    ${sig_4}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=I1L4
    ${sig_5}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=I1L5
    
    Should Be Equal As Strings                                                               ${sig_1}    a2b1
    Should Be Equal As Strings                                                               ${sig_2}    a3b1
    Should Be Equal As Strings                                                               ${sig_3}    a4b1
    Should Be Equal As Strings                                                               ${sig_4}    a5b1
    Should Be Equal As Strings                                                               ${sig_5}    a6b1
    
    #Step 11 - Click on any output signal ,paste the copied signal in empty signal via Application menu > edit > Paste special and verify a prompt 
    # is displayed
    Select Signal On A Logic                                                                 AAS Client Interface (RSD) v1.4 (cm)    O1L1
    # Use Edit menu for paste special
    Click Element                                                                            ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                    0.5s
    Click Element                                                                            ${CCIDE_Locators}[menu][Edit][paste_special]
    Sleep                                                                                    1s
        
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    
    #Step 12 - Verify the prompt for paste special contains these details: 2 radio buttons for "Increment First Numeric Component" and 
    # "Increment Last Numeric Component". Choose "Increment Last Numeric component". "Number of copies" option and the user should be able to 
    # change the value using arrows or by entering the values manually. Give value as 5.
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    Sleep                                                                                    0.5s
    
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    COMMAND+a    BACKSPACE
    ELSE
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    CTRL+a    BACKSPACE
    END
    
    Sleep                                                                                    0.5s
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    5
    Sleep                                                                                    0.5s
    
    #Step 13 - Give "Number of copies" as 5 and click OK and verify the 5 signals are added.
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][cancel_button]
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    ${sig_1}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=O1L1
    ${sig_2}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=O1L2
    ${sig_3}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=O1L3
    ${sig_4}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=O1L4
    ${sig_5}=                                                                                Get Signal Text    name=AAS Client Interface (RSD) v1.4 (cm)    signal_side=O1L5
    
    Should Be Equal As Strings                                                               ${sig_1}    a1b2
    Should Be Equal As Strings                                                               ${sig_2}    a1b3
    Should Be Equal As Strings                                                               ${sig_3}    a1b4
    Should Be Equal As Strings                                                               ${sig_4}    a1b5
    Should Be Equal As Strings                                                               ${sig_5}    a1b6
    
    
    Close Device Logic Module
    Sleep                                                                                    1s

    #Step 14 - open detailed view of TSW-1070 device, and click on the first input signal and do paste special, Toolbar > Paste special button 
    # (next to paste button). Verify a prompt for paste special is displayed.
    ${tsw_1070_xpath}                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Scroll Element Into View                                                                 ${tsw_1070_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tsw_1070_xpath}
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 TSW-1070    I1L1
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    
    #Step 15 - Verify the prompt for paste special contains these details: 2 radio buttons for "Increment First Numeric Component" and 
    # "Increment Last Numeric Component". Choose "Increment Last Numeric component". "Number of copies" option and the user should be able to 
    # change the value using arrows or by entering the values manually. Give value as 5.
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    Sleep                                                                                    0.5s
    
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    COMMAND+a    BACKSPACE
    ELSE
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    CTRL+a    BACKSPACE
    END
    
    Sleep                                                                                    0.5s
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    5
    Sleep                                                                                    0.5s
    
    #Step 16 - Give "Number of copies" as 5 and click OK and verify the 5 signals are added.
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][cancel_button]
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    ${sig_1}=                                                                                Get Signal Text    name=TSW-1070     signal_side=I1L1
    ${sig_2}=                                                                                Get Signal Text    name=TSW-1070     signal_side=I1L2
    ${sig_3}=                                                                                Get Signal Text    name=TSW-1070     signal_side=I1L3
    ${sig_4}=                                                                                Get Signal Text    name=TSW-1070     signal_side=I1L4
    ${sig_5}=                                                                                Get Signal Text    name=TSW-1070     signal_side=I1L5
    
    Should Be Equal As Strings                                                               ${sig_1}    a1b2
    Should Be Equal As Strings                                                               ${sig_2}    a1b3
    Should Be Equal As Strings                                                               ${sig_3}    a1b4
    Should Be Equal As Strings                                                               ${sig_4}    a1b5
    Should Be Equal As Strings                                                               ${sig_5}    a1b6
    
    #Step 17 - Do the remaining necessary programming for the symbols in current SIMPL project and build it. Verify the .lpz file is generated.
    Click On Save in ToolBar Menu
    Sleep                                                                                    2s
    
    ${programming_xpath}=                                                                    Set Variable    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Click Element                                                                            ${programming_xpath}
    Sleep                                                                                    0.5s
    
    # Right-click on programming to open context menu
    Open Context Menu                                                                        ${programming_xpath}
    Sleep                                                                                    1s
    
    # Verify paste special menu item is disabled (paste special should be disabled for folders)
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    
    # Build the solution
    compile the project without Warning and Errors                                           ${PROJECT_NAME} 
    Sleep                                                                                    2s
    
   
*** Keywords ***
Press Copy Shortcut
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    1s
        Press Copy Shortcut ActionChain
    ELSE
        Sleep    1s
        SeleniumLibrary.Press Keys                                                                                ${None}        CTRL+c
    END
    Sleep                                                                                                         1s
    
    
Press Paste Special Shortcut
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    1s
        Press Paste Special Shortcut ActionChain
    ELSE
        Sleep    1s
        SeleniumLibrary.Press Keys                                                                                ${None}         CTRL+SHIFT+v
    END
    Sleep                                                                                                         1s
    
    
Clear Input Field
    [Arguments]                                                                              ${locator}
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           ${locator}    COMMAND+a    BACKSPACE
    ELSE
        SeleniumLibrary.Press Keys                                                           ${locator}    CTRL+a    BACKSPACE
    END



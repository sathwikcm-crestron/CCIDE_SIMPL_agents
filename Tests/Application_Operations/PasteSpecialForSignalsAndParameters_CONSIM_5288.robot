*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
@{LOGIC_LIST}                                                                                Analog Preset 
...                                                                                          Analog Buffer
...                                                                                          Interlock
...                                                                                          Serial I/O
...                                                                                          AND
...                                                                                          Analog RAM
...                                                                                          Analog Initialize
...                                                                                          Analog Ramp                                                                                                                                        


@{DEVICE_LIST}                                                                               TSW-1060
...                                                                                          TSW-1070
...                                                                                          TST-1080
...                                                                                          CEN-SWPOE-16                                

@{MODULE_LIST}                                                                               AAS Host Interface (RSD) v1.0 (cm)          

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5288
${PROJECT_NAME}                                                                              CONSIM_5288


** Test Cases ***
Paste Special For Signals And Parameters
    [Tags]                                                                                   regression    application_operation    vm1    run3    tag3
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a SIMPL Project with CP4 Hardware. Add devices TSW-1060, TSW-1070, TST-1080 to the project. Add logic symbols 
    # Analog preset, Analog Buffer, Analog Ramp, Serial I/O, Toggle. Verify if the logic symbols are added. 
    # Add Module: AAS Host Interface (RSD) v1.0 (cm)
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    3s
    
    Add Devices                                                                              @{DEVICE_LIST}
    
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    
    Add Modules                                                                              @{MODULE_LIST}

    Sleep                                                                                    2s
    
    #Step 2 - Open the detailed view of the TSW-1070, and click on any input signal and program 1 input signal(name: a1b1) and copy that 
    # signal.
    ${tsw_1070_xpath}                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Scroll Element Into View                                                                 ${tsw_1070_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tsw_1070_xpath}
    Sleep                                                                                    1s
    
    Add Signal name to Logic                                                                 TSW-1070    I1L1    a1b1
    Sleep                                                                                    1s
    
    Select Signal On A Logic                                                                 TSW-1070    I1L1
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 3 - Click on any empty input signals in the same TSW-1060 symbol. And press command + shift + v(paste special) and verify 
    # there is a prompt shown to the user.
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
    
    #Step 4 - Verify the prompt for paste special contains these details: 2 radio buttons for "Increment First Numeric Component" and 
    # "Increment Last Numeric Component". Select "Increment First Numeric Component" option. "Number of copies" option and the user 
    # should be able to change the value using arrows or by entering the values manually. Give 5..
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
    
    #Step 5 - Verify the prompt has options "OK" and "Cancel", verify when user pressed "OK" signal is pasted to the targeted signal. 
    # Verify the signals are incremented accordingly ex: a2b1, a3b1Ã¢â‚¬Â¦ (5 signals should be pasted) Verify the same for the last increment 
    # also. Verify when the user presses "Cancel" the signal is not pasted to the targeted signal.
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

    # Test with increment last
    Select Signal On A Logic                                                                 TSW-1070    I1L1
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    Close Device Logic Module
    Sleep                                                                                    1s

    Select Signal On A Logic                                                                 TSW-1060    I1L7
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    3
    Sleep                                                                                    0.5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    ${sig_6}=                                                                                Get Signal Text    name=TSW-1060    signal_side=I1L7
    ${sig_7}=                                                                                Get Signal Text    name=TSW-1060    signal_side=I1L8
    ${sig_8}=                                                                                Get Signal Text    name=TSW-1060    signal_side=I1L9
    
    Should Be Equal As Strings                                                               ${sig_6}    a1b2
    Should Be Equal As Strings                                                               ${sig_7}    a1b3
    Should Be Equal As Strings                                                               ${sig_8}    a1b4
    
    # Test Cancel button
    Select Signal On A Logic                                                                 TSW-1060    I1L10
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][cancel_button]
    Sleep                                                                                    0.5s
    
    ${sig_10}=                                                                               Get Signal Text    name=TSW-1060    signal_side=I1L10
    Should Be Empty                                                                          ${sig_10}
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 6 - Open the detailed view of "AND" click any signal. Copy any signal from TSW-1070 (a1b1). Click on first input signal in "AND" 
    # and perform paste special operation. Give "First Increment" and Number of copies as 10. Verify "No room for resizing" dialog is 
    # displayed on clicking "OK". Click "Yes" and verify the 3 signals are pasted..
    ${and_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=AND
    
    Scroll Element Into View                                                                 ${and_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${and_xpath}
    Sleep                                                                                    1s
    
    Select Signal On A Logic                                                                 AND    I1L1
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    10
    Sleep                                                                                    0.5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    ${no_room_visible}=                                                                      Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[expand_signal_dialog][title]
    
    IF                                                                                       ${no_room_visible}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep                                                                                1s
    END
    
    ${and_sig_1}=                                                                            Get Signal Text    name=AND    signal_side=I1L1
    ${and_sig_2}=                                                                            Get Signal Text    name=AND    signal_side=I1L2
    ${and_sig_3}=                                                                            Get Signal Text    name=AND    signal_side=I1L3
    
    Should Be Equal As Strings                                                               ${and_sig_1}    a2b1
    Should Be Equal As Strings                                                               ${and_sig_2}    a3b1
    Should Be Equal As Strings                                                               ${and_sig_3}    a4b1
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 7 - Open the detailed view TSW-1070, Program the detailed view using control + shift + H, go to analog tab and copy the 
    # first analog signal. (ANALOG_OUTPUT_JOIN_1) Open the detailed view of Analog Buffer. click on the first input ambiguous signal 
    # and press control + shift + v. Give "First Increment" and number of copies as 10. Verify the all 10 signals are pasted to the 
    # detailed view and all are analog signals.
    Scroll Element Into View                                                                 ${tsw_1070_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tsw_1070_xpath}
    Sleep                                                                                    1s
    
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           ${tsw_1070_xpath}    COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys                                                           ${tsw_1070_xpath}    CTRL+SHIFT+H
    END
    Sleep                                                                                    2s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[signals][signal_analog_button]
    Sleep                                                                                    1s
    
    Select Signal On A Logic                                                                 TSW-1070    O2L1
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    ${analog_buffer_xpath}                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Buffer
    
    Scroll Element Into View                                                                 ${analog_buffer_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${analog_buffer_xpath}
    Sleep                                                                                    1s
    
    Select Signal On A Logic                                                                 Analog Buffer    I1L2
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    10
    Sleep                                                                                    0.5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    2s
    
    ${no_room_visible}=                                                                      Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[expand_signal_dialog][title]
    
    IF                                                                                       ${no_room_visible}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep                                                                                1s
    END
    
    ${buffer_count}=                                                                         Get Element Count    ${CCIDE_Locators}[signals][number_of_signals]
    Should Be True                                                                           ${buffer_count}>=10
    
    FOR    ${i}    IN RANGE    2    9
        ${signal_side}=                                                                      Set Variable    I1L${i}
        ${buffer_sig}=                                                                       Get Signal Text    name=Analog Buffer    signal_side=${signal_side}
        Should Not Be Empty                                                                  ${buffer_sig}
    END
    Close Device Logic Module
    Sleep                                                                                    1s

    #Step 8 - Click on the empty output signal in Analog buffer, copy a serial signal from TSW-1070 (SERIAL_OUTPUT_JOIN_1) and try to 
    # perform paste special. (Make sure TSW-1070 is programmed using control + shift + H). Verify the dialog for paste special is 
    # displayed. When the user gives an input for number of copies as "5", toast notifications should be displayed saying cannot 
    # route signals.
    
    Scroll Element Into View                                                                 ${tsw_1070_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tsw_1070_xpath}
    Sleep                                                                                    1s
    
    # Click on serial tab
    Click Element                                                                            xpath:${CCIDE_Locators}[signals][signal_serial_button]
    Sleep                                                                                    1s
    
    Select Signal On A Logic                                                                 TSW-1070    O3L1
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    Scroll Element Into View                                                                 ${analog_buffer_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${analog_buffer_xpath}
    Sleep                                                                                    1s
    
    Select Signal On A Logic                                                                 Analog Buffer    O1L2
    Sleep                                                                                    0.5s
    ${toast_baseline}=                                                                       Close All Toast Notifications
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    2s
    
    ${over_write_visible}=                                                                   Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[overwrite_dialog][title]
    
    IF                                                                                       ${over_write_visible}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]
        Sleep                                                                                1s
    END
    
    # One 'Cannot route signal' toast per copy (5).
    Wait Until Keyword Succeeds                                                              10s    250ms    Cannot Route Notification Count Should Be    5    ${toast_baseline}
    Close All Toast Notifications
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 9 - Open the detailed view of TSW-1070(programmed). Copy one signal (DIGITAL_INPUT_JOIN_1) and click on the join Press1 and 
    # perform paste special from toolbar on the already existing signal (DIGITAL_OUTPUT_JOIN_1). Verify Paste Special Dialog is 
    # displayed. In Number of copies enter "45" and first increment and press enter. Verify Overwrite dialog is displayed and on 
    # pressing "Yes" verify the signals are getting expanded and the symbol is expanding to occupy all signals.
    Scroll Element Into View                                                                 ${tsw_1070_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tsw_1070_xpath}
    Sleep                                                                                    1s
    
    # Switch to digital tab
    Click Element                                                                            xpath:${CCIDE_Locators}[signals][signal_digital_button]
    Sleep                                                                                    1s
    
    Select Signal On A Logic                                                                 TSW-1070    I1L1
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    # Click on Press1 join (O1L1)
    Select Signal On A Logic                                                                 TSW-1070    O1L1
    Sleep                                                                                    0.5s
    
    # Use toolbar paste special button
    Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_paste_special_button]
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    45
    Sleep                                                                                    0.5s
    
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Sleep                                                                                    1s
    
    # Check for expand signals dialog
    ${expand_visible}=                                                                       Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[expand_signal_dialog][title]
    
    IF                                                                                       ${expand_visible}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep                                                                                2s
    END
    
    # Check for overwrite dialog
    ${overwrite_visible}=                                                                    Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[overwrite_dialog][title]
    
    IF                                                                                       ${overwrite_visible}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]
        Sleep                                                                                1s
    END
    
    # Check for expand signals dialog
    ${expand_visible}=                                                                       Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[expand_signal_dialog][title]
    
    IF                                                                                       ${expand_visible}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep                                                                                2s
    END
    
    # Verify signals are expanded
    ${signal_count}=                                                                         Get Element Count    ${CCIDE_Locators}[signals][number_of_signals]
    Should Be True                                                                           ${signal_count}>=40
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 10 - Open the detailed view of Interlock, click on the signal 'i1' while the signal is still in clipboard (DIGITAL_INPUT_JOIN_1), 
    # perform paste special via edit menu. Verify Paste Special dialog is displayed to the user or not. In number of copies give "25" 
    # and verify the symbol expands to accommodate all the signals. Repeat the same steps with symbols: Analog RAM, Analog Preset, 
    # Serial I/O, Analog Initialize.    
    @{step10_logics}=                                                                        Create List    Interlock    Analog Ramp    Analog Preset    Serial I/O
    
    FOR    ${logic_name}    IN    @{step10_logics}
        ${logic_step10_xpath}=                                                               Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Scroll Element Into View                                                             ${logic_step10_xpath}
        Sleep                                                                                1s
        Double Click Element                                                                 ${logic_step10_xpath}
        Sleep                                                                                1s
        
        Select Signal On A Logic                                                             ${logic_name}    I1L1
        Sleep                                                                                0.5s
        
        # Use Edit menu for paste special
        Wait Until Keyword Succeeds    15s    1s    Open Edit Menu Paste Special
        
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
        Click Element                                                                        xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
        Sleep                                                                                0.5s
        
        ${os_name}=                                                                          Get Operating System Name
        IF    '${os_name}'=='Darwin'
            Sleep                                                                            0.5s
            SeleniumLibrary.Press Keys                                                       xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    COMMAND+a    BACKSPACE
        ELSE
            Sleep                                                                            0.5s
            SeleniumLibrary.Press Keys                                                       xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    CTRL+a    BACKSPACE
        END
        
        Sleep                                                                                0.5s
        Input Text                                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    25
        Sleep                                                                                0.5s
        
        Click Element                                                                        xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
        Sleep                                                                                1s
        
        # Check for expand signals dialog
        ${no_room_visible}=                                                                 Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
        
        IF                                                                                   ${no_room_visible}==True
            Click Element                                                                    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
            Sleep                                                                            2s
        END
        
        # Check for overwrite dialog
        ${overwrite_visible}=                                                                Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  xpath:${CCIDE_Locators}[overwrite_dialog][title]
    
        IF                                                                                   ${overwrite_visible}==True
            Click Element                                                                    xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]
            Sleep                                                                            1s
        END
    
        # Check for expand signals dialog
        ${expand_logic_visible}=                                                             Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  xpath:${CCIDE_Locators}[expand_signal_dialog][title]
        
        IF                                                                                   ${expand_logic_visible}==True
            Click Element                                                                    xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
            Sleep                                                                            2s
        END
        
        # Verify signals are pasted
        ${logic_signal_count}=                                                               Get Element Count    ${CCIDE_Locators}[signals][number_of_signals]
        IF    "${logic_name}" == "Analog Preset"
            Should Be True                                                                   ${logic_signal_count}>=2
        ELSE IF    "${logic_name}" == "Analog Ramp"
            Should Be True                                                                   ${logic_signal_count}>=3
        ELSE IF    "${logic_name}" == "Serial I/O"
            Should Be True                                                                   ${logic_signal_count}>=20
        ELSE IF    "${logic_name}" == "Interlock"
            Should Be True                                                                   ${logic_signal_count}>=25
        END
        
        Close Device Logic Module
        Sleep                                                                                1s
    END
    
    #Step 11 - Open the detailed view of Serial I/O, Click on the first digital input signal and expand to four signals. Program all 
    # 4 signals, copy one signal (h1n1) and click on the same signal and perform paste special using keyboard shortcut. Give the Number 
    # of copies as "25". Verify all overwrite dialog is triggered after saying "Yes" all "25" signals are pasted in the symbol.
    ${serial_io_step11_xpath}=                                                               Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Serial I/O
    
    Scroll Element Into View                                                                 ${serial_io_step11_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${serial_io_step11_xpath}
    Sleep                                                                                    1s
    
    # Select first input and expand 4 times
    Select Signal On A Logic                                                                 Serial I/O    I1L1
    Sleep                                                                                    0.5s
    
    # ALT+ADD on the focused element (None) blows up the editor rendering instead of expanding the symbol.
    FOR    ${i}    IN RANGE    4
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[signals][signal_selcted]    ALT+ADD
        Sleep                                                                                0.3s
    END
    Sleep                                                                                    0.5s
    
    # Program all 4 signals
    FOR    ${i}    IN RANGE    1    5
        ${signal_side}=                                                                      Set Variable    I1L${i}
        ${signal_name}=                                                                      Set Variable    h${i}n1
        Add Signal name to Logic                                                             Serial I/O    ${signal_side}    ${signal_name}
        Sleep                                                                                0.3s
    END
    
    # Copy first signal
    Select Signal On A Logic                                                                 Serial I/O    I1L1
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    # Paste special on same signal using keyboard shortcut
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    25
    Sleep                                                                                    0.5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    # Expand Signals? and Overwrite Signals? both appear; an unconfirmed prompt leaves the paste unfinished.
    ${step11_prompts}=                                                                       Confirm Paste Special Prompts
    List Should Contain Value                                                                ${step11_prompts}    overwrite_dialog
    ...                                                                                      msg=Overwrite Signals? dialog was not shown.

    # Verify all 25 signals are pasted; the signal list is virtualized, so count via the Inputs Count property.
    ${step11_sig_2}=                                                                         Get Signal Text    name=Serial I/O    signal_side=I1L2
    ${step11_sig_5}=                                                                         Get Signal Text    name=Serial I/O    signal_side=I1L5
    # Paste special increments before pasting: h2n1 lands on I1L1 (rejected, it is serial [rx$]), h3n1 on I1L2, ...
    Should Be Equal As Strings                                                               ${step11_sig_2}    h3n1
    Should Be Equal As Strings                                                               ${step11_sig_5}    h6n1
    # Inputs Count is per join group: rx$ (1) + enable (1) + the expandable 'in' list, so 25 inputs = Count 23 on I1L3+.
    Wait Until Keyword Succeeds    30s    3s    Serial IO Input Count Should Be At Least    23
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 12 - Add Module AAE hardware Interface v1.0 (cm) to the project. Open the detailed view of TSW-1070 copy a digital signal 
    # (DIGITAL_INPUT_JOIN_1) (Make sure the TSW-1070 is programmed using control + shift + H), Open the detailed view of the module 
    # AAE hardware interface v1.0 (cm). click on the join "Room1_Treble_Up", and perform paste special on that join. Give the number 
    # of copies as "10". Verify all the signals are pasted or not.
    
    # Add AAE Hardware Interface module
    Add Modules                                                                              AAE Hardware Interface v1.0 (cm)
    
    # Copy digital signal from TSW-1070
    Scroll Element Into View                                                                 ${tsw_1070_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tsw_1070_xpath}
    Sleep                                                                                    1s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[signals][signal_digital_button]
    Sleep                                                                                    1s
    
    Select Signal On A Logic                                                                 TSW-1070    I1L1
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    # Open AAE Hardware Interface
    ${aae_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=AAE Hardware Interface v1.0 (cm)
    
    Scroll Element Into View                                                                 ${aae_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${aae_xpath}
    Sleep                                                                                    2s
    Click Element                                                                            dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                    0.5s
    
    # Click on Room1_Treble_Up join - need to find this signal
    # Using search or scrolling to find the signal
    Select Signal On A Logic                                                                 AAE Hardware Interface v1.0 (cm)    I1L18
    Sleep                                                                                    0.5s
    ${toast_baseline}=                                                                       Close All Toast Notifications
    
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    10
    Sleep                                                                                    0.5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    2s
    
    # The 2 analog joins in the range are skipped, each with a 'Cannot route signal' toast.
    Wait Until Keyword Succeeds                                                               10s    250ms    Cannot Route Notification Count Should Be    2    ${toast_baseline}
    Close All Toast Notifications
    # a5b1/a6b1 land on the analog joins I1L1B/I1L1C and are skipped; every other copy is pasted.
    Symbol Signals Should Be                                                                  AAE Hardware Interface v1.0 (cm)
    ...    I1L18=a2b1    I1L19=a3b1    I1L1A=a4b1    I1L1B=${EMPTY}    I1L1C=${EMPTY}
    ...    I1L1F=a7b1    I1L20=a8b1    I1L21=a9b1    I1L22=a10b1    I1L23=a11b1
    Sleep                                                                                     1s
    
    # Step 13 - In detailed view of AAE Hardware Interface V1.0 (cm) to the project. Click on the first parameter (RampTime) and 
    # copy it. Click on the same parameter again and perform paste special operation. Give number of copies as "5". Verify the 
    # "Skip incompatible Parameters" is displayed to the user.
    
    Scrll Editor Down Custom                                                                  8000                               
    Sleep                                                                                     1s
    
    ${aae_params_before}=                                                                     Get Symbol Named Signals    AAE Hardware Interface v1.0 (cm)
    # Select first parameter (RampTime or P1)
    Select Signal On A Logic                                                                  AAE Hardware Interface v1.0 (cm)    P1
    Sleep                                                                                     0.5s
    
    Press Copy Shortcut
    Sleep                                                                                     0.5s
    Select Signal On A Logic                                                                  AAE Hardware Interface v1.0 (cm)    P2
    Sleep                                                                                     0.5s
    
    # Paste special on same parameter
    Press Paste Special Shortcut
    Sleep                                                                                     1s
    
    Wait Until Element Is Visible                                                             xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    Click Element                                                                             xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Sleep                                                                                     0.5s
    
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
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[skip_incompatible_parameters_dialog][title]    timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[skip_incompatible_parameters_dialog][cancel]
    Sleep                                                                                    2s
    ${aae_params_after}=                                                                     Get Symbol Named Signals    AAE Hardware Interface v1.0 (cm)
    Dictionaries Should Be Equal                                                             ${aae_params_after}    ${aae_params_before}
    ...                                                                                      msg=AAE parameters changed after cancelling Skip Incompatible Parameters.
    
    Close Device Logic Module
    Sleep                                                                                    1s

    # Step 14 - Open the detailed view of symbol "Analog Preset" and click on the first output signal using alt shift + expand by the 
    # signal by 5 signals. enter the first parameter as 5% and copy it. Click on the second parameter and perform paste special and 
    # Give "Number of Copies" as 10. Verify all the parameters are pasted and symbol expands to accommodate all the parameters.
    
    ${analog_preset_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset
    
    Scroll Element Into View                                                                 ${analog_preset_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${analog_preset_xpath}
    Sleep                                                                                    1s
    
    # Click on first output signal and expand by 5 using ALT+SHIFT+ADD
    Select Signal On A Logic                                                                 Analog Preset    O1L1
    Sleep                                                                                    0.5s
    
    FOR    ${i}    IN RANGE    5
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[signals][signal_selcted]    ALT+ADD
        Sleep                                                                                0.3s
    END
    Sleep                                                                                    0.5s
    
    # Enter first parameter as 5%
    Add Signal name to Logic                                                                 Analog Preset    P2    5%
    Sleep                                                                                    0.5s
    
    # Copy first parameter
    Select Signal On A Logic                                                                 Analog Preset    P2
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    # Click on second parameter and paste special
    Select Signal On A Logic                                                                 Analog Preset    P3
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    10
    Sleep                                                                                    0.5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    # Check for expand dialog
    ${expand_preset_visible}=                                                                Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[expand_signal_dialog][parameter_title]
    
    IF                                                                                       ${expand_preset_visible}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep                                                                                2s
    END
    
    # Verify parameters are pasted
    ${preset_param_count}=                                                                   Get Element Count    ${CCIDE_Locators}[signals][signal_parameter_input]
    Should Be True                                                                           ${preset_param_count}>=10
    # Parameter sides are hex: P10..P12 in decimal are PA..PC.
    Symbol Signals Should Be                                                                 Analog Preset
    ...    P2=5%    P3=6%    P4=7%    P5=8%    P6=9%    P7=10%    P8=11%    P9=12%    PA=13%    PB=14%    PC=15%
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    # Step 15 - Open the detailed view of symbol "Serial I/O" and click on the first output signal using alt shift + expand by the 
    # signal by 5 signals. enter the first parameter as "p1n1" and copy it. Click on the second parameter and perform paste special 
    # and Give "Number of Copies" as 10. Verify all the parameters are pasted and symbol expands to accommodate all the parameters. 
    # Repeat the same steps for "Last Increment" and verify the last numeric part of the parameter is getting incremented or not.
    
    ${serial_io_step15_xpath}=                                                               Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Serial I/O
    
    Scroll Element Into View                                                                 ${serial_io_step15_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${serial_io_step15_xpath}
    Sleep                                                                                    1s
    
    # Click on first output signal and expand by 5 using ALT+SHIFT+ADD
    Select Signal On A Logic                                                                 Serial I/O    O1L1
    Sleep                                                                                    0.5s
    
    FOR    ${i}    IN RANGE    5
        SeleniumLibrary.Press Keys                                                           ${None}    ALT+SHIFT+ADD
        Sleep                                                                                0.3s
    END
    Sleep                                                                                    0.5s
    
    Scrll Editor Down Custom                                                                number=7000

    # Enter first parameter as p1n1; the shared pin lookup's contains('P1') can land on P10 instead.
    Name Exact Pin                                                                           Serial I/O    P1    p1n1
    Sleep                                                                                    0.5s
    
    # Copy first parameter
    Select Exact Pin                                                                         Serial I/O    P1
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    # Click on second parameter and paste special with First Increment
    Select Signal On A Logic                                                                 Serial I/O    P2
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    10
    Sleep                                                                                    0.5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    # Check for expand dialog
    ${expand_serial_visible}=                                                                Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[expand_signal_dialog][parameter_title]
    
    IF                                                                                       ${expand_serial_visible}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep                                                                                2s
    END
    
    # Verify parameters are pasted with first increment (p2n1, p3n1, etc.)
    ${serial_param_count}=                                                                   Get Element Count    ${CCIDE_Locators}[signals][number_of_signals]
    Should Be True                                                                           ${serial_param_count}>=10
    Symbol Signals Should Be                                                                 Serial I/O
    ...    P1=p1n1    P2=p2n1    P3=p3n1    P4=p4n1    P5=p5n1    P6=p6n1    P7=p7n1    P8=p8n1    P9=p9n1    PA=p10n1    PB=p11n1
    
    # Now test Last Increment
    # Enter parameter p1m1
    Select Signal On A Logic                                                                 Serial I/O    P12
    Sleep                                                                                    0.5s
    Add Signal name to Logic                                                                 Serial I/O    P12    p1m1
    Sleep                                                                                    0.5s
    
    # Copy parameter
    Select Signal On A Logic                                                                 Serial I/O    P12
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    # Paste special on next parameter with Last Increment
    Select Signal On A Logic                                                                 Serial I/O    P13
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s
    
    # Verify last increment (p1m2, p1m3, etc.)
    Confirm Paste Special Prompts
    Symbol Signals Should Be                                                                 Serial I/O
    ...    P12=p1m1    P13=p1m2    P14=p1m3    P15=p1m4    P16=p1m5    P17=p1m6
    
    Close Device Logic Module
    Sleep                                                                                    1s

    # Step 16 - Add Device "CEN-SWPOE-16" to the project. Open the child device under "CEN-SWPOE-16" . While the detailed view is 
    # opened, do not expand the signal groups, Open the detailed view of TST-1080 and copy a digital signal (DIGITAL_INPUT_10). click 
    # on the detailed view (not on + icon) while the detailed view is still closed perform paste special on the signal group and 
    # verify the operation expands the groups and pastes the signals accordingly.
    
    # Get TST-1080 xpath and copy a digital signal
    ${tst_1080_xpath}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TST-1080
    
    Scroll Element Into View                                                                 ${tst_1080_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tst_1080_xpath}
    Sleep                                                                                    1s
    
    # Switch to digital tab
    Click Element                                                                            xpath:${CCIDE_Locators}[signals][signal_digital_button]
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 TST-1080    I1L1
    Sleep                                                                                    0.5s
    
    # Program TST-1080 (not TSW-1070) so DIGITAL_INPUT_JOIN_10 exists on I1LA before it is copied.
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           ${tst_1080_xpath}    COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys                                                           ${tst_1080_xpath}    CTRL+SHIFT+H
    END
    Sleep                                                                                    2s
    
    Click Element                                                                            dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                    0.5s
    # Copy DIGITAL_INPUT_10 (I1LA)
    Select Signal On A Logic                                                                 TST-1080    I1LA
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    # Find and open child device under CEN-SWPOE-16
    ${cen_swpoe_xpath}=                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Slot-01: CEN-SWPOE-16 Port Settings
    
    Scroll Element Into View                                                                 ${cen_swpoe_xpath}
    Sleep                                                                                    1s
    Sleep                                                                                    1s
    Double Click Element                                                                     ${cen_swpoe_xpath}
    Sleep                                                                                    1s
    
    # Right-click the collapsed signal group's + icon (do not expand it) and use Paste Special from the context menu.
    ${port_settings_plus}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_expand_for_logic]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=CEN-SWPOE-16 Port Settings
    Wait Until Element Is Visible                                                            xpath:(${port_settings_plus})[1]    timeout=10s
    ${collapsed_before}=                                                                     Get Element Count    xpath:${port_settings_plus}
    # Right-click only: a left click on + would expand the group before the paste.
    Scroll Element Into View                                                                 xpath:(${port_settings_plus})[1]
    Wait For Kendo Overlay To Clear                                                          6s
    Open Context Menu                                                                        xpath:(${port_settings_plus})[1]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=5s
    ${still_collapsed}=                                                                      Get Element Count    xpath:${port_settings_plus}
    Should Be Equal As Integers                                                              ${still_collapsed}    ${collapsed_before}
    ...                                                                                      msg=Right-clicking + expanded the signal group before Paste Special.
    # The signal-group context menu has no Paste Special entry; close it and use the shortcut on the selected group.
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
        
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Confirm Paste Special Prompts
        
    # A successful paste special into a collapsed group must expand that group.
    ${collapsed_after}=                                                                      Get Element Count    xpath:${port_settings_plus}
    Should Be True                                                                           ${collapsed_after} < ${collapsed_before}
    ...                                                                                      msg=Signal group was not expanded after Paste Special (${collapsed_before} collapsed groups before, ${collapsed_after} after).
    # 5 copies of DIGITAL_INPUT_JOIN_10 with first increment: _11 .. _15, each pasted once.
    ${port_named}=                                                                           Get Symbol Named Signals    CEN-SWPOE-16 Port Settings
    ${port_pasted}=                                                                          Evaluate    sorted(v for v in $port_named.values() if v.startswith('DIGITAL_INPUT_JOIN_'))
    @{port_expected}=                                                                        Evaluate    sorted('DIGITAL_INPUT_JOIN_%d' % n for n in range(11, 16))
    Lists Should Be Equal                                                                    ${port_pasted}    ${port_expected}
    ...                                                                                      msg=Signals pasted into the collapsed group differ from expected.
    Sleep                                                                                    0.5s
    
    
    # Step 17 - Open the detailed view of CEN-SWPOE-16 Port Settings. Expand the first signal group "Port Enable" by clicking on 
    # the "+" icon. Click on the signal "Port_Enabled_15_F" join while the copied signal is still in clipboard (DIGITAL_INPUT_10) and 
    # perform paste special on that join and give the number of copies as "10" and press enter. Verify all the signals are pasted also expands 
    # the next signal group "Port Disable" also in order to accommodate the signals. Verify the number matches and there is no gap in the 
    # signals increment between the signal groups.
    
    Select Signal On A Logic                                                                 CEN-SWPOE-16 Port Settings    O1L10
    Sleep                                                                                    0.5s
    
    # Paste special with 10 copies
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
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
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    10
    Sleep                                                                                    0.5s
    
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Confirm Paste Special Prompts
    
    # Verify signals are pasted across multiple groups
    ${sig1_text}=                                                                            Get Signal Text    name=CEN-SWPOE-16 Port Settings    signal_side=O1L10
    ${sig2_text}=                                                                            Get Signal Text    name=CEN-SWPOE-16 Port Settings    signal_side=O1L15
    ${sig3_text}=                                                                            Get Signal Text    name=CEN-SWPOE-16 Port Settings    signal_side=O1L1B
    Should Be Equal As Strings                                                               ${sig1_text}       DIGITAL_INPUT_JOIN_11
    Should Be Equal As Strings                                                               ${sig2_text}       DIGITAL_INPUT_JOIN_13
    Should Be Equal As Strings                                                               ${sig3_text}       DIGITAL_INPUT_JOIN_19
    Sleep                                                                                    0.5s
    
    Close Device Logic Module
    Sleep                                                                                    1s


*** Keywords ***
Select Exact Pin
    [Documentation]    Clicks the pin whose id ends with ``_${side}``, so P1 never resolves to P10..P1F.
    [Arguments]    ${symbol}    ${side}
    ${pin}=    Set Variable
    ...    //div[contains(@title,'${symbol}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[(contains(@id,'join_div') or contains(@id,'param')) and substring(@id, string-length(@id) - string-length('_${side}') + 1) = '_${side}']
    Wait Until Page Contains Element    xpath:${pin}    timeout=10s
    Scroll Element Into View    xpath:(${pin})[1]
    ${pin}    ${found}=    Get First Visible Match    ${pin}
    Should Be True    ${found}    msg=Pin ${side} of ${symbol} is not visible.
    Center Element In View    xpath:${pin}
    Safe Click Element    xpath:${pin}
    RETURN    ${pin}

Name Exact Pin
    [Arguments]    ${symbol}    ${side}    ${name}
    ${pin}=    Select Exact Pin    ${symbol}    ${side}
    Wait Until Keyword Succeeds    3x    1s    Clear And Type Signal Name    xpath:${pin}    ${name}
    SeleniumLibrary.Press Keys    ${CCIDE_Locators}[signals][input_field_signal]    ENTER
    Sleep    0.5s

Get Symbol Named Signals
    [Documentation]    Returns ``{pin_side: text}`` for every named signal/parameter on the open symbol whose title contains ${symbol}.
    [Arguments]    ${symbol}
    ${named}=    Execute Javascript
    ...    var s = Array.from(document.querySelectorAll("div[title*='${symbol}']")).map(function(e){ return e.closest("div[id*='DefaultSymbol']"); }).find(function(x){ return x; });
    ...    var out = {}; if (s) Array.from(s.querySelectorAll("div[id*='join_div'], div[id*='param']")).forEach(function(p){ var t = p.innerText.trim(); if (t) out[p.id.split('_').pop()] = t; }); return out;
    Log    ${symbol} named pins: ${named}
    RETURN    ${named}

Symbol Signals Should Be
    [Documentation]    Compares the given ``side=value`` pairs against the open symbol in one assertion; an empty value means the pin is unnamed.
    [Arguments]    ${symbol}    &{expected}
    ${named}=    Get Symbol Named Signals    ${symbol}
    ${actual}=    Evaluate    (lambda named, expected: {side: named.get(side, '') for side in expected})($named, $expected)
    Dictionaries Should Be Equal    ${actual}    ${expected}    msg=${symbol} pins differ from expected.

Cannot Route Notification Count Should Be
    [Arguments]    ${expected}    ${baseline}=0
    ${count}=    Get Element Count    xpath:${CCIDE_Locators}[notification][cannot_route]
    ${new}=    Evaluate    ${count} - ${baseline}
    Should Be Equal As Integers    ${new}    ${expected}    msg=Expected ${expected} new 'Cannot route signal' notifications, found ${new}.

Close All Toast Notifications
    [Documentation]    Closes open toasts and returns how many 'Cannot route signal' toasts are still in the DOM, as a baseline for counting new ones.
    Execute Javascript
    ...    document.querySelectorAll('.k-notification-close-action, .k-notification-actions').forEach(function(e){ e.click(); });
    Sleep    1s
    ${baseline}=    Get Element Count    xpath:${CCIDE_Locators}[notification][cannot_route]
    RETURN    ${baseline}

Open Edit Menu Paste Special
    # The Edit dropdown sometimes does not render on the first click.
    ${open}=    Run Keyword And Return Status    Element Should Be Visible    ${CCIDE_Locators}[menu][Edit][paste_special]
    IF    not ${open}    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][paste_special]    timeout=3s
    Click Element    ${CCIDE_Locators}[menu][Edit][paste_special]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s

Serial IO Input Count Should Be At Least
    [Arguments]    ${expected}    ${signal_side}=I1L5
    # I1L1 ([rx$]) and I1L2 ([enable]) are single-join groups (Count 1); the expandable 'in' list starts at I1L3.
    Select Signal On A Logic    Serial I/O    ${signal_side}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]    timeout=5s
    ${count}=    Get Value    xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]
    Log    Serial I/O Inputs Count (${signal_side}) = ${count}    console=yes
    Should Be True    ${count} >= ${expected}    msg=Serial I/O Inputs Count is ${count}, expected at least ${expected}.

Confirm Paste Special Prompts
    [Documentation]    Clicks Yes on every paste prompt until none is left and returns the prompts that were shown.
    @{shown}=    Create List
    FOR    ${_}    IN RANGE    6
        Sleep    2s
        ${handled}=    Set Variable    ${False}
        FOR    ${dialog}    IN    overwrite_dialog    expand_signal_dialog    no_room_for_resizing_dialog
            ${open}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${CCIDE_Locators}[${dialog}][title]
            IF    ${open}
                Append To List    ${shown}    ${dialog}
                Click Element    xpath:${CCIDE_Locators}[${dialog}][confirm_yes]
                ${handled}=    Set Variable    ${True}
            END
        END
        IF    not ${handled}    BREAK
    END
    RETURN    ${shown}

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



*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot

*** Variables ***
@{LOGIC_LIST}                                                                                Analog Preset
...                                                                                          Analog Initialize

@{DEVICE_LIST}                                                                               TSW-1070
...                                                                                          XPanel

@{MODULE_NAMES}                                                                              Analog to Digital Pulses (2 digits) v1.1 (cm)           

${CONTROL_SYSTEM}                                                                            MC4
${SOLUTION_NAME}                                                                             CONSIM_4852
${PROJECT_NAME}                                                                              CONSIM_4852


** Test Cases ***
Arrow Key Logic Symbols
    [Tags]                                                                                   regression    application_operation    vm2    run3    tag6
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Launch SIMPL Windows and create a new solution with a SIMPL Project, filling in all required project details.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    2s

    #Step 2 - Navigate to the device section . In the hardware tree, add MC4 . Click on Slot:2 Ã¢â‚¬â€œ Ethernet Devices . In the device selection dialog under programming, 
    # locate and select TSW-1070. Double-click the selected device to add it to the list of hardware [ add 5 devices minimum]
    Add Devices                                                                              @{DEVICE_LIST}

    #Step 3 - Navigate to Programming ,add logic and module'. Double-click the selected logic and module to add it to the list of logics and modules. Expand the 
    # Logic, and double click on added logic and module to open[add minimum 5 of each ]
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    Add Modules                                                                              @{MODULE_NAMES}
    
    #Step 4 - Configure all four types of signals i.e. digital, analog , serial and ambiguous signal
    ${dev_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070

    Scroll Element Into View                                                                 ${dev_xpath}
    Sleep                                                                                    1s    
    Double Click Element                                                                     ${dev_xpath}   
    Sleep                                                                                    1s
    Add Signal name to Logic                                                                 TSW-1070    I1L1    DIGITAL_INPUT_JOIN_1
    Sleep                                                                                    1s    
     

    #Step 5 - select any 1 symbol and use shift + down arrow key from top signal till 10 signal number
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[maximize]
    IF                                                                                       ${status}==True
        Click Element                                                                        dom:${CCIDE_ShadowRoot}[maximize]   
    END

    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 TSW-1070        I1L2
    Sleep                                                                                    1s
    
    FOR                                                                                      ${i}            IN RANGE       1             9
        SeleniumLibrary.Press Keys                                                           ${None}                     SHIFT+ARROW_DOWN
    END
    ${count}=                                                                                Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                Evaluate                    ${count}==9
    IF                                                                                       ${status}==False
       Log Screenshot and Fail                                                               message=Not selecting multiple signals. 
    END 
    
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    5s
        SeleniumLibrary.Press Keys                                                           ${None}    F4
    ELSE
        Sleep    5s
        SeleniumLibrary.press Keys                                                           ${None}    F4     
    END                                                                                                  
    
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 TSW-1070        I1L1
    Sleep                                                                                    1s
    
    FOR                                                                                      ${i}            IN RANGE       1             10
        SeleniumLibrary.Press Keys                                                           ${None}                     SHIFT+ARROW_DOWN
    END
    ${count}=                                                                                Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                Evaluate                    ${count}==10
    IF                                                                                       ${status}==False
       Log Screenshot and Fail                                                               message=Not selecting multiple signals. 
    END 
    
    #Step 6 - Drag and drop the selected signals
    ${SOURCE_ELEMENT_ID}=    Set Variable      //div[@data-rideid='signal_fb1']//span
    ${TARGET_ELEMENT_ID}=    Set Variable      //div[@data-rideid='signal_press1']//span
    
    #RPA.Desktop.Drag And Drop            ${SOURCE_ELEMENT_ID}        ${TARGET_ELEMENT_ID}
    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop_signal.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                    5s
    Capture Page Screenshot
    Sleep                                                                                    1s
    
    FOR                                                                                      ${i}            IN RANGE       1             10
        ${combined_string_input}=    Set Variable                                            I1L${i}    
        ${combined_string_output}=    Set Variable                                           O1L${i}    
        Select Signal On A Logic                                                             TSW-1070        ${combined_string_input}
        Sleep                                                                                1s
        ${org_text}=                                                                         Get Signal Text    name=TSW-1070    signal_side=${combined_string_input}
        Sleep                                                                                1s
        Select Signal On A Logic                                                             TSW-1070        I1L1
        Sleep                                                                                1s
        ${copied_text}=                                                                      Get Signal Text    name=TSW-1070    signal_side=${combined_string_output}
        Sleep                                                                                1s
        Should Be Equal As Strings                                                           ${org_text}    ${copied_text}
        Sleep                                                                                1s
        
    END
    
    #Step 7 - Select signals using Shift+down and then use Ctrl+C and Ctrl+V
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 TSW-1070        O1L1
    Sleep                                                                                    1s
    
    FOR                                                                                      ${i}            IN RANGE       1             10
        SeleniumLibrary.Press Keys                                                           ${None}                     SHIFT+ARROW_DOWN
    END
    Sleep                                                                                    2s      
    SeleniumLibrary.Press Keys                                                               ${None}                     DELETE
    
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 TSW-1070        I1L1
    Sleep                                                                                    1s
    
    FOR                                                                                      ${i}            IN RANGE       1             10
        SeleniumLibrary.Press Keys                                                           ${None}                     SHIFT+ARROW_DOWN
    END
    Sleep                                                                                    2s      
    Press Copy Shortcut
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 TSW-1070        O1L1
    Press Paste Shortcut
    Sleep                                                                                    1s
    FOR                                                                                      ${i}            IN RANGE       1             10
        ${combined_string_input}=    Set Variable                                            I1L${i}    
        ${combined_string_output}=    Set Variable                                           O1L${i}    
        Select Signal On A Logic                                                             TSW-1070        ${combined_string_input}
        Sleep                                                                                1s
        ${org_text}=                                                                         Get Signal Text    name=TSW-1070    signal_side=${combined_string_input}
        Sleep                                                                                1s
        Select Signal On A Logic                                                             TSW-1070        I1L1
        Sleep                                                                                1s
        ${copied_text}=                                                                      Get Signal Text    name=TSW-1070    signal_side=${combined_string_output}
        Sleep                                                                                1s
        Should Be Equal As Strings                                                           ${org_text}    ${copied_text}
        Sleep                                                                                1s   
    END
    
    #Step 8 - Use Shift+Down from 2nd signal to 11th with all signal types and check type change.
    FOR    ${sig_type}    IN    Digital    Analog    Serial
        Select Signal Type Tab                                                              ${sig_type}
        IF    '${sig_type}' == 'Digital'
            ${start_signal}=    Set Variable                                                I1L2
        ELSE IF    '${sig_type}' == 'Analog'
            ${start_signal}=    Set Variable                                                I2L2
        ELSE
            ${start_signal}=    Set Variable                                                I3L2
        END
        Select Signal On A Logic                                                            TSW-1070        ${start_signal}
        Select Consecutive Rows Using Shift Down                                            9
        Validate Selected Row Count                                                         10
    END

    #Step 9 - Use Ctrl + Shift + H and check the sequencing of signal numbers
    Select Signal Type Tab                                                                   Digital
    Select Signal On A Logic                                                                 TSW-1070        I1L2
    Press Configure Shortcut
    Sleep                                                                                    1s
    FOR    ${i}    IN RANGE    2    9
        ${signal_side}=                                                                      Set Variable    I1L${i}
        ${expected_name}=                                                                    Set Variable    DIGITAL_INPUT_JOIN_${i}
        ${expected_name_mac}=                                                                Set Variable    IP-ID-03_fb${i}
        ${actual_name}=                                                                      Get Signal Text    name=TSW-1070    signal_side=${signal_side}
        ${os_name}=                                                                              Get Operating System Name
        IF    '${os_name}' == 'Darwin'
            Should Be Equal As Strings                                                           ${actual_name}    ${expected_name_mac}
        ELSE
            Should Be Equal As Strings                                                           ${actual_name}    ${expected_name}
        END
    END
    
    #Step 10 - Select all signals with Ctrl+A from 1 symbol and try pasting to another symbol of same type
    Select Signal On A Logic                                                                 TSW-1070        I1L1
    Sleep                                                                                    0.5s
    ${src}=                                                                                  Get Signal Text    name=TSW-1070    signal_side=I1L1
    Press Select All Shortcut
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    Close Device Logic Module
    Sleep                                                                                    1s
    
    ${dev_1_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=XPanel
    Scroll Element Into View                                                                 ${dev_1_xpath}
    Sleep                                                                                    1s    
    Double Click Element                                                                     ${dev_1_xpath}   
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 XPanel        I1L1
    Sleep                                                                                    1s
    Press Paste Shortcut
    Confirm Prompts If Shown
    ${dst}=                                                                                  Get Signal Text    name=XPanel      signal_side=I1L1
    Should Be Equal As Strings                                                               ${src}    ${dst}
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 11 - select any 1 symbol and use shift + up arrow key from bottom signal till 10 signal number
    Scroll Element Into View                                                                 ${dev_xpath}
    Sleep                                                                                    1s    
    Double Click Element                                                                     ${dev_xpath}   
    Sleep                                                                                    1s
    Select Signal Type Tab                                                                   Digital
    Select Signal On A Logic                                                                 TSW-1070        I1L12
    Select Consecutive Rows Using Shift Up                                                   9
    Validate Selected Row Count                                                              10

    #Step 12 - Try using shift + up key from 2nd last signal till 11th signal with all the types of signals i.e. digital, analog, serial and ambigious and check the signal 
    # type change
    FOR    ${sig_type}    IN    Digital    Analog    Serial
        Select Signal Type Tab                                                              ${sig_type}
        IF    '${sig_type}' == 'Digital'
            ${start_signal}=    Set Variable                                                I1L9
        ELSE IF    '${sig_type}' == 'Analog'
            ${start_signal}=    Set Variable                                                I2L9
        ELSE
            ${start_signal}=    Set Variable                                                I3L9
        END
        Select Signal On A Logic                                                             TSW-1070        ${start_signal}
        Select Consecutive Rows Using Shift Up                                               8
        Validate Selected Row Count                                                          9
    END
    Press Configure Shortcut
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 13 - select any 1 symbol and use shift + up arrow key from bottom signal till 10 parameter number for parameters.
    Insert Multiple Parameter Fields Using Keyboard Shortcut                                 Analog Preset    P2    12
    ${AP_xpath}                                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset

    Scroll Element Into View                                                                 ${AP_xpath}
    Double Click Element                                                                     ${AP_xpath}
    
    Select Signal On A Logic                                                                 Analog Preset    PD
    Select Consecutive Rows Using Shift Up                                                   9
    Validate Selected Row Count                                                              10

    #Step 14 - Try using Shift + Up Arrow Key from 2nd last parameter to 11th with dynamic and fixed types.
    Select Signal On A Logic                                                                 Analog Preset    PC
    Select Consecutive Rows Using Shift Up                                                   10
    Validate Selected Row Count                                                              11

    #Step 15 - select any 1 parameter and use shift + down arrow key from top parameter till 10 parameter number.
    Select Signal On A Logic                                                                 Analog Preset    P2
    Select Consecutive Rows Using Shift Down                                                 9
    Validate Selected Row Count                                                              10

    #Step 16 - Select parameters using Shift+down and then use Ctrl+C and Ctrl+V.
    FOR                                                                                      ${i}            IN RANGE       2             5
        ${combined_string_input}=    Set Variable                                            P${i}    
        Sleep                                                                                1s
        Add Signal name to Logic                                                             Analog Preset    ${combined_string_input}    ${i}
        Sleep                                                                                1s     
    END
    
    Select Signal On A Logic                                                                 Analog Preset    P2
    Sleep                                                                                    1s     
    Select Consecutive Rows Using Shift Down                                                 3
    Press Copy Shortcut
    Select Signal On A Logic                                                                 Analog Preset    P5
    Press Paste Shortcut
    
    ${actual}=                                                                               Get Signal Text    name=Analog Preset    signal_side=P2
    Sleep                                                                                    0.5s                
    ${sig_1}=                                                                                Get Signal Text    name=Analog Preset    signal_side=P5
    Should Be Equal As Strings                                                               ${actual}    ${sig_1}
    
    #Step 17 - Try using shift + down key from 2nd parameter till 11th parameter with all the types of paramters i.e. dynamic and fixed 
    # and also check the parameter type works.
    Select Signal On A Logic                                                                 Analog Preset    P2
    Select Consecutive Rows Using Shift Down                                                 10
    Validate Selected Row Count                                                              11

    #Step 18 - Select all parameters using Shift + arrow key from 1 symbol's parameter and try pasting to another symbol's parameters of same type
    Select Signal On A Logic                                                                 Analog Preset    P2
    Sleep                                                                                    1s     
    Select Consecutive Rows Using Shift Down                                                 5
    Press Copy Shortcut
    Close Device Logic Module
    Sleep                                                                                    1s
    ${AI_xpath}                                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Initialize

    Scroll Element Into View                                                                 ${AI_xpath}
    Double Click Element                                                                     ${AI_xpath}
    Sleep                                                                                    1s     
    Select Signal On A Logic                                                                 Analog Initialize    P1
    Sleep                                                                                    0.5s
    Press Paste Shortcut
    Wait Until Element Is Visible    ${CCIDE_Locators}[expand_signal_dialog][parameter_title]    timeout=10s
    ...    error=Expand Parameters prompt was not shown after the paste.
    Confirm Prompts If Shown
    FOR                                                                                      ${i}            IN RANGE       1             3
        ${num}=                                                                              Evaluate                    ${i}+1
        ${combined_string_input}=    Set Variable                                            P${i}   
        Wait Until Keyword Succeeds    10x    1s
        ...    Signal Text Should Be    Analog Initialize    ${combined_string_input}    ${num}%
        Sleep                                                                                1s     
    END
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 19 - After using Ctrl+ up/down key highlight of signal, use Ctrl+Space to select a signal.
    Scroll Element Into View                                                                 ${dev_xpath}
    Sleep                                                                                    1s    
    Double Click Element                                                                     ${dev_xpath}   
    Sleep                                                                                    1s
    
    Select Signal Type Tab                                                                   Analog
    Select Signal On A Logic                                                                 TSW-1070        I2L1
    Select Multiple Signals Using Spacebar                                                   1 
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count}>=1
    
    #Step 20 - Drag and drop the selected signals.
    ${SOURCE_ELEMENT_ID}=    Set Variable                                                    //div[@data-rideid='signal_an_fb1']//span
    ${TARGET_ELEMENT_ID}=    Set Variable                                                    //div[@data-rideid='signal_an_act1']//span
    ${js}=                                                                                   Get File    ${EXECDIR}/Resources/Utils/dragndrop_signal.js
    Execute Javascript                                                                       ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Confirm Prompts If Shown
    
    FOR                                                                                      ${i}            IN RANGE       1             3
        ${combined_string_input}=    Set Variable                                            I2L${i}    
        ${combined_string_output}=    Set Variable                                           O2L${i}    
        Select Signal On A Logic                                                             TSW-1070        ${combined_string_input}
        Sleep                                                                                1s
        ${org_text}=                                                                         Get Signal Text    name=TSW-1070    signal_side=${combined_string_input}
        Sleep                                                                                1s
        Select Signal On A Logic                                                             TSW-1070        ${combined_string_output}
        Sleep                                                                                1s
        ${copied_text}=                                                                      Get Signal Text    name=TSW-1070    signal_side=${combined_string_output}
        Sleep                                                                                1s
        Should Be Equal As Strings                                                           ${org_text}    ${copied_text}
        Sleep                                                                                1s
        
    END
    #Step 21 - Use Ctrl + Shift + H and validate DIGITAL_INPUT_JOIN sequence for 10 signals.
    Select Signal Type Tab                                                                   Digital
    Select Signal On A Logic                                                                 TSW-1070        I1L1
    Select Consecutive Rows Using Shift Down                                                 9
    Validate Selected Row Count                                                              10
    Press Configure Shortcut
    Sleep                                                                                    1s
    ${overlay_present}=                                                                      Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath://div[contains(@class,'k-overlay')]
    IF    ${overlay_present}==True
        Wait Until Element Is Not Visible                                                    xpath://div[contains(@class,'k-overlay')]    timeout=10s
    END
    FOR    ${i}    IN RANGE    2    9
        ${signal_side}=                                                                      Set Variable    I1L${i}
        ${expected_name}=                                                                    Set Variable    DIGITAL_INPUT_JOIN_${i}
        ${expected_name_mac}=                                                                Set Variable    IP-ID-03_fb${i}
        ${actual_name}=                                                                      Get Signal Text    name=TSW-1070    signal_side=${signal_side}
        ${os_name}=                                                                          Get Operating System Name
        IF    '${os_name}' == 'Darwin'
            Should Be Equal As Strings                                                       ${actual_name}    ${expected_name_mac}
        ELSE
            Should Be Equal As Strings                                                       ${actual_name}    ${expected_name}
        END
    END
    
    #Step 22 - Select all signals with Ctrl+A from 1 symbol and try pasting to another symbol of same type
    Select Signal Type Tab                                                                   Analog
    Select Signal On A Logic                                                                 TSW-1070        I2L1
    Sleep                                                                                    0.5s
    ${src}=                                                                                  Get Signal Text    name=TSW-1070    signal_side=I2L1
    Press Select All Shortcut
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    Close Device Logic Module
    Sleep                                                                                    1s
    
    Scroll Element Into View                                                                 ${dev_1_xpath}
    Sleep                                                                                    1s    
    Double Click Element                                                                     ${dev_1_xpath}   
    Sleep                                                                                    1s
    Select Signal Type Tab                                                                   Analog
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 XPanel        I2L1
    Sleep                                                                                    1s
    Press Paste Shortcut
    Confirm Prompts If Shown
    ${dst}=                                                                                  Get Signal Text    name=XPanel      signal_side=I2L1
    Should Be Equal As Strings                                                               ${src}    ${dst}
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 23 - After using Ctrl+ up/down key highlight of parameter, use Ctrl+Space to select a parameter
    Scroll Element Into View                                                                 ${AI_xpath}
    Double Click Element                                                                     ${AI_xpath}
    Sleep                                                                                    1s     
    Select Signal On A Logic                                                                 Analog Initialize    P1
    Select Multiple Signals Using Spacebar                                                   1
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count}>=1
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 24 - Select all signals with Ctrl+A from 1 symbol and try pasting to another symbol of same type
    Scroll Element Into View                                                                 ${dev_xpath}
    Sleep                                                                                    1s    
    Double Click Element                                                                     ${dev_xpath}   
    Sleep                                                                                    1s
    
    Select Signal Type Tab                                                                   Serial
    Select Signal On A Logic                                                                 TSW-1070        I3L1
    Sleep                                                                                    0.5s
    ${src}=                                                                                  Get Signal Text    name=TSW-1070    signal_side=I3L1
    Press Select All Shortcut
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    Close Device Logic Module
    Sleep                                                                                    1s
    
    Scroll Element Into View                                                                 ${dev_1_xpath}
    Sleep                                                                                    1s    
    Double Click Element                                                                     ${dev_1_xpath}   
    Sleep                                                                                    1s
    Select Signal Type Tab                                                                   Serial
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 XPanel        I3L1
    Sleep                                                                                    1s
    Press Paste Shortcut
    Confirm Prompts If Shown
    ${dst}=                                                                                  Get Signal Text    name=XPanel      signal_side=I3L1
    Should Be Equal As Strings                                                               ${src}    ${dst}
    Close Device Logic Module
    Sleep                                                                                    1s

    #Step 25 - Variable parameter multi-selection with Shift+Down. Fixed params should be skipped.
    Scroll Element Into View                                                                 ${AP_xpath}
    Double Click Element                                                                     ${AP_xpath}
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 Analog Preset    P2
    Select Consecutive Rows Using Shift Down                                                 3
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count} >= 3
    Close Device Logic Module
    Sleep                                                                                    1s

    #Step 26 - After Ctrl+Arrow navigation, press Space bar to toggle selection on a signal.
    Scroll Element Into View                                                                 ${dev_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${dev_xpath}
    Sleep                                                                                    1s
    Select Signal Type Tab                                                                   Digital
    Select Signal On A Logic                                                                 TSW-1070        I1L1
    Sleep                                                                                    0.5s
    Navigate With Ctrl Arrow                                                                 DOWN
    Press Space Toggle
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count} >= 1

    #Step 27 - Shift+Right/Left selects/deselects. Ctrl+Right/Left moves border without selection change.
    Select Signal On A Logic                                                                 TSW-1070        I1L1
    Sleep                                                                                    0.5s
    SeleniumLibrary.Press Keys                                                               ${None}    SHIFT+ARROW_RIGHT
    Sleep                                                                                    0.5s
    ${count_after_right}=                                                                    Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count_after_right} >= 1
    SeleniumLibrary.Press Keys                                                               ${None}    SHIFT+ARROW_LEFT
    Sleep                                                                                    0.5s
    Navigate With Ctrl Arrow                                                                 RIGHT
    Navigate With Ctrl Arrow                                                                 LEFT
    Validate Active Cell Exists

    #Step 28 - Shift+Right/Left and Ctrl+Right/Left for parameters.
    Close Device Logic Module
    Sleep                                                                                    1s
    Scroll Element Into View                                                                 ${AP_xpath}
    Double Click Element                                                                     ${AP_xpath}
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 Analog Preset    P2
    Sleep                                                                                    0.5s
    SeleniumLibrary.Press Keys                                                               ${None}    SHIFT+ARROW_RIGHT
    Sleep                                                                                    0.5s
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count} >= 1
    SeleniumLibrary.Press Keys                                                               ${None}    SHIFT+ARROW_LEFT
    Sleep                                                                                    0.5s
    Navigate With Ctrl Arrow                                                                 RIGHT
    Navigate With Ctrl Arrow                                                                 LEFT
    Validate Active Cell Exists
    Close Device Logic Module
    Sleep                                                                                    1s

    #Step 29 - Page Down/Up, Home, End for signals across all signal types.
    Scroll Element Into View                                                                 ${dev_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${dev_xpath}
    Sleep                                                                                    1s
    FOR    ${sig_type}    IN    Digital    Analog    Serial
        Select Signal Type Tab                                                               ${sig_type}
        IF    '${sig_type}' == 'Digital'
            ${start_signal}=    Set Variable                                                 I1L5
        ELSE IF    '${sig_type}' == 'Analog'
            ${start_signal}=    Set Variable                                                 I2L5
        ELSE
            ${start_signal}=    Set Variable                                                 I3L5
        END
        Select Signal On A Logic                                                             TSW-1070    ${start_signal}
        Sleep                                                                                0.5s
        SeleniumLibrary.Press Keys                                                           ${None}    PAGE_DOWN
        Sleep                                                                                0.5s
        Validate Active Cell Exists
        SeleniumLibrary.Press Keys                                                           ${None}    PAGE_UP
        Sleep                                                                                0.5s
        Validate Active Cell Exists
        SeleniumLibrary.Press Keys                                                           ${None}    END
        Sleep                                                                                0.5s
        Validate Active Cell Exists
        SeleniumLibrary.Press Keys                                                           ${None}    HOME
        Sleep                                                                                0.5s
        Validate Active Cell Exists
    END

    #Step 30 - Shift+Page Down/Up and Shift+Home/End for multi-selection on signals.
    Select Signal Type Tab                                                                   Digital
    Select Signal On A Logic                                                                 TSW-1070        I1L1
    Sleep                                                                                    0.5s
    SeleniumLibrary.Press Keys                                                               ${None}    SHIFT+PAGE_DOWN
    Sleep                                                                                    0.5s
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count} > 1
    Select Signal On A Logic                                                                 TSW-1070        I1L5
    Sleep                                                                                    0.5s
    SeleniumLibrary.Press Keys                                                               ${None}    SHIFT+HOME
    Sleep                                                                                    0.5s
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count} > 1
    Select Signal On A Logic                                                                 TSW-1070        I1L1
    Sleep                                                                                    0.5s
    SeleniumLibrary.Press Keys                                                               ${None}    SHIFT+END
    Sleep                                                                                    0.5s
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be True                                                                           ${count} > 1
    Close Device Logic Module
    Sleep                                                                                    1s

    #Step 31 - Page Down/Up, Home, End for parameters.
    Scroll Element Into View                                                                 ${AP_xpath}
    Double Click Element                                                                     ${AP_xpath}
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 Analog Preset    P3
    Sleep                                                                                    0.5s
    SeleniumLibrary.Press Keys                                                               ${None}    PAGE_DOWN
    Sleep                                                                                    0.5s
    Validate Active Cell Exists
    SeleniumLibrary.Press Keys                                                               ${None}    PAGE_UP
    Sleep                                                                                    0.5s
    Validate Active Cell Exists
    SeleniumLibrary.Press Keys                                                               ${None}    HOME
    Sleep                                                                                    0.5s
    Validate Active Cell Exists
    SeleniumLibrary.Press Keys                                                               ${None}    END
    Sleep                                                                                    0.5s
    Validate Active Cell Exists
    Close Device Logic Module
    Sleep                                                                                    1s


*** Keywords ***

Select Signal Type Tab
    [Arguments]                                                                              ${signal_type}
    IF    '${signal_type}' == 'Digital'
        Click Element                                                                        xpath:${CCIDE_Locators}[signals][signal_digital_button]
    ELSE IF    '${signal_type}' == 'Analog'
        Click Element                                                                        xpath:${CCIDE_Locators}[signals][signal_analog_button]
    ELSE IF    '${signal_type}' == 'Serial'
        Click Element                                                                        xpath:${CCIDE_Locators}[signals][signal_serial_button]
    END
    Sleep                                                                                    1s


Select Consecutive Rows Using Shift Down
    [Arguments]                                                                              ${steps}
    FOR    ${i}    IN RANGE    0    ${steps}
        SeleniumLibrary.Press Keys                                                           ${None}    SHIFT+ARROW_DOWN
    END


Select Consecutive Rows Using Shift Up
    [Arguments]                                                                              ${steps}
    FOR    ${i}    IN RANGE    0    ${steps}
        SeleniumLibrary.Press Keys                                                           ${None}    SHIFT+ARROW_UP
    END


Validate Selected Row Count
    [Arguments]                                                                              ${expected_count}
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[signals][signal_selcted]
    Should Be Equal As Integers                                                              ${count}    ${expected_count}


Navigate With Ctrl Arrow
    [Arguments]                                                                              ${direction}
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        SeleniumLibrary.Press Keys                                                           ${None}    COMMAND+SHIFT+ARROW_${direction}
    ELSE
        SeleniumLibrary.Press Keys                                                           ${None}    CTRL+ARROW_${direction}
    END
    Sleep                                                                                    0.5s


Press Space Toggle
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        SeleniumLibrary.Press Keys                                                           ${None}    COMMAND+SHIFT+SPACE
    ELSE
        SeleniumLibrary.Press Keys                                                           ${None}    CTRL+SPACE
    END
    Sleep                                                                                    0.5s


Validate Active Cell Exists
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[signals][signal_activate]    timeout=5s


Add Mac Only Delay
    # Extra settle time for osascript paste latency on macOS; no-op on Windows.
    [Arguments]                                                                             ${seconds}=3s
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        Sleep                                                                               ${seconds}
    END


Confirm Prompts If Shown
    [Documentation]    Answers YES on each paste/drop prompt (Overwrite, Expand, ...) that appears within ``wait``, until none is left.
    [Arguments]    ${wait}=5s
    ${title_xpath}=    Set Variable    xpath:(//div[@role='dialog' and contains(@class,'k-dialog')]//div[@data-rideid='title'])[1]
    FOR    ${_}    IN RANGE    4
        ${shown}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${title_xpath}    timeout=${wait}
        IF    not ${shown}    RETURN
        ${title}=    SeleniumLibrary.Get Text    ${title_xpath}
        Confirm Prompt    ${title}
    END
    Fail    Prompts kept appearing after answering 4 of them.

Confirm Prompt
    [Arguments]    ${title}
    ${title}=    Strip String    ${title}
    ${dialog}=    Set Variable    //div[@role='dialog'][.//div[@data-rideid='title' and normalize-space(.)='${title}']]
    # On macOS the prompt is still animating in after the osascript paste, so the first click can be lost.
    FOR    ${_}    IN RANGE    3
        Sleep    1s
        Run Keyword And Ignore Error    Click Element    xpath:${dialog}//div[@data-rideid='ok']/ancestor::button[1]
        ${closed}=    Run Keyword And Return Status    Wait Until Element Is Not Visible    xpath:${dialog}    timeout=3s
        IF    ${closed}    RETURN
    END
    Fail    '${title}' prompt is still open after clicking YES 3 times.

Signal Text Should Be
    # Values render a moment after an Expand Parameters paste, so callers poll this.
    [Arguments]                                                                              ${name}    ${signal_side}    ${expected}
    ${actual}=                                                                               Get Signal Text    name=${name}    signal_side=${signal_side}
    Should Be Equal As Strings                                                               ${expected}    ${actual}






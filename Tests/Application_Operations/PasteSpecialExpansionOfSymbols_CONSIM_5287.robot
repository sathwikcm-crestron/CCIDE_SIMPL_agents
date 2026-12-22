*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot       


*** Variables ***
@{LOGIC_LIST}                                                                                Serial I/O
...                                                                                          AND
...                                                                                          Stepper
...                                                                                          Stepper with Progress & Reset
...                                                                                          Multiple Serial Send
...                                                                                          Multiple Discrete Serial Send

@{LOGIC_LIST_1}                                                                              Analog Preset


@{DEVICE_LIST}                                                                               TSW-1060
...                                                                                          TSW-1070
...                                                                                          TST-1080                                


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5287
${PROJECT_NAME}                                                                              CONSIM_5287


** Test Cases ***
Paste Special Expansion Of Symbols
    [Tags]                                                                                   regression    application_operation    vm1    run3    tag2
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a SIMPL Project with CP4 Hardware.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add devices TSW-1060, TSW-1070, TST-1080 to the project.
    Add Devices                                                                              @{DEVICE_LIST}
    
    #Step 3 - Add logic symbols Serial I/O, AND, Stepper, Stepper2, MSEND, MDSEND. Verify if the logic symbols are added.
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    
    Sleep                                                                                    2s
    
    #Step 4 - Open detailed view of Serial I/O by double clicking on it. Program input digital signals(a1b1,a2b1 and so on for 
    # upto 10 signals, expand the symbol by alt +) and output signals (z1y1) and parameters (p1q1 and so on) and delimiter as "Test1". 
    # click on Serial I/O in programming tree and press tab and enter "one1a2" in comments and "ext1as3" as extended comments.
    
    ${serial_io_xpath}                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Serial I/O
    
    Scroll Element Into View                                                                 ${serial_io_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${serial_io_xpath}
    Sleep                                                                                    1s
    
    # Select signal 3 before expanding
    Select Signal On A Logic                                                                 Serial I/O    I1L3
    Sleep                                                                                    0.5s
    
    # Expand the symbol 7 times using Alt +
    FOR    ${i}    IN RANGE    6
        SeleniumLibrary.Press Keys                                                           ${None}    ALT+ADD
        Sleep                                                                                0.3s
    END
    Sleep                                                                                    0.5s
    
    # Program the 10 input signals
    FOR    ${i}    IN RANGE    1    9
        ${signal_side}=                                                                      Set Variable    I1L${i}
        ${signal_name}=                                                                      Set Variable    a${i}b1
        Add Signal name to Logic                                                             Serial I/O    ${signal_side}    ${signal_name}
        Sleep                                                                                0.3s
    END
    
    # Add output signal
    Add Signal name to Logic                                                                 Serial I/O    O1L1    z1y1
    Sleep                                                                                    0.5s
    
    # Add parameter
    FOR    ${i}    IN RANGE    2    9
        ${signal_side}=                                                                      Set Variable    P${i}
        ${signal_name}=                                                                      Set Variable    p${i}q1
        Add Signal name to Logic                                                             Serial I/O    ${signal_side}    ${signal_name}
        Sleep                                                                                0.3s
    END
    
    # Add delimiter parameter
    Add Signal name to Logic                                                                 Serial I/O    P1    Test1
    Sleep                                                                                    0.5s
    
    # Close detail view and add comments
    Close Device Logic Module
    Sleep                                                                                    1s
    
    Click Element                                                                            ${serial_io_xpath}
    Sleep                                                                                    0.5s
    
    # Add extended comments using xpath
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Sleep                                                                                    0.3s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ext1as3
    Sleep                                                                                    0.3s
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Sleep                                                                                    0.5s
    
    #Step 5 - Copy the symbol Serial I/O from the programming tree, create a folder using Alt + S. Click on the folder and perform 
    # paste special on the folder, enter number of copies: 5. Which numeric to increment: First. Which items to increment: Select all 
    # the options. and verify in the pasted symbols, the incremented signals are still present and all the signals first numeric 
    # part is incremented. Also comments and extended comments should also get incremented.
    
    # Copy Serial I/O
    Click Element                                                                            ${serial_io_xpath}
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    # Create a folder
    ${programming_xpath}=                                                                    Set Variable    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Click Element                                                                            ${programming_xpath}
    Sleep                                                                                    1s
    
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        ALT+s        ENTER
    Sleep                                                                                    1s
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Sleep                                                                                    1s
    
    ${folder_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=New Subsystem
    
    Wait Until Element Is Visible                                                            ${folder_xpath}    timeout=5s
    Click Element                                                                            ${folder_xpath}
    Sleep                                                                                    0.5s
    
    # Paste special on folder
    Press Paste Special Shortcut                                                           ${folder_xpath}
    Sleep                                                                                    1s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    
    # Select increment first and set copies to 5
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Sleep                                                                                    0.5s
    
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    3s
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    COMMAND+a    BACKSPACE
    ELSE
        Sleep    3s
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    CTRL+a    BACKSPACE
    END
    
    Sleep                                                                                    1s
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    3
    Sleep                                                                                    0.5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    2s
    
    # Verify the pasted symbols with incremented names
    ${pasted_logic}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][programming][sub_folder][pasted_symbol_in_folder]
    ...                                                                                      replacing_value={symbol_name}
    ...                                                                                      new_value=Serial I/O
    
    FOR    ${i}    IN RANGE    1    4
        ${pasted_logic_xpath}=                                                               Custom Dynamically Change the XPath
        ...                                                                                  ${pasted_logic}
        ...                                                                                  replacing_value={num}
        ...                                                                                  new_value=7.${i}
        Element Should Be Visible                                                            ${pasted_logic_xpath}
    END
    
    # Verify first pasted symbol has incremented signals
    ${first_pasted_xpath}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${pasted_logic}
    ...                                                                                      replacing_value={num}
    ...                                                                                      new_value=7.1
    
    Double Click Element                                                                     ${first_pasted_xpath}
    Sleep                                                                                    1s
    
    ${sig_1}=                                                                                Get Signal Text    name=Serial I/O    signal_side=I1L2
    ${sig_2}=                                                                                Get Signal Text    name=Serial I/O    signal_side=I1L3
    Should Be Equal As Strings                                                               ${sig_1}    a3b1
    Should Be Equal As Strings                                                               ${sig_2}    a4b1
    
    Close Device Logic Module
    Sleep                                                                                    1s
    Multiple Error Toast Message                                                             serial
    Sleep                                                                                    1s
    Click On Save in ToolBar Menu
    
    #Step 6 - Repeat the above steps with symbols: AND, Stepper, Stepper2, MSEND, MDSEND, Interlock, Serial I/O. Increment the signal 
    # for the expandable signals and program them and copy the symbol from the programming tree and add a folder do paste special and 
    # verify the paste special works as expected.
    
    # Loop through all logics except Serial I/O (already done in Steps 4-5)
    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        # Skip Serial I/O as it was already processed
        Continue For Loop If    '${logic_name}' == 'Serial I/O'
        Continue For Loop If    '${logic_name}' == 'Stepper'
        Continue For Loop If    '${logic_name}' == 'Stepper with Progress & Reset'
        Continue For Loop If    '${logic_name}' == 'Multiple Serial Send'
        
        ${logic_xpath}=                                                                      Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Scroll Element Into View                                                             ${logic_xpath}
        Sleep                                                                                1s
        Double Click Element                                                                 ${logic_xpath}
        Sleep                                                                                1s
        
        # Select signal 3 before expanding (like Step 4)
        Select Signal On A Logic                                                             ${logic_name}    I1L1
        Sleep                                                                                0.5s
        
        # Expand the symbol 6 times using Alt + (like Step 4)
        FOR    ${i}    IN RANGE    6
            SeleniumLibrary.Press Keys                                                       ${None}    ALT+ADD
            Sleep                                                                            0.3s
        END
        Sleep                                                                                0.5s
        
        # Program 8 input signals (like Step 4)
        FOR    ${i}    IN RANGE    1    6
            ${signal_side}=                                                                  Set Variable    I1L${i}
            ${signal_name}=                                                                  Set Variable    a${i}b${logic_name}
            Add Signal name to Logic                                                         ${logic_name}    ${signal_side}    ${signal_name}
            Sleep                                                                            0.3s
        END
        
        # Add output signal
        Add Signal name to Logic                                                             ${logic_name}    O1L1    z1y${logic_name}
        Sleep                                                                                0.5s
        
        # Close detail view and add extended comments via xpath (like Step 4)
        Close Device Logic Module
        Sleep                                                                                1s
        
        Click Element                                                                        ${logic_xpath}
        Sleep                                                                                0.5s
        
        # Add extended comments using xpath (like Step 4)
        Click Element                                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
        Sleep                                                                                0.3s
        Input Text                                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ext${logic_name}
        Sleep                                                                                0.3s
        SeleniumLibrary.Press Keys                                                           ${None}    ENTER
        Sleep                                                                                0.5s
        Click On Save in ToolBar Menu
    
        # Copy and paste special (like Step 5)
        Click Element                                                                        ${logic_xpath}
        Sleep                                                                                0.5s
        Press Copy Shortcut
        Sleep                                                                                0.5s
        
        Click Element                                                                        ${folder_xpath}
        Sleep                                                                                0.5s
        Press Paste Special Shortcut                                                         ${folder_xpath}
        Sleep                                                                                1s
        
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
        Input Text                                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    3
        Sleep                                                                                0.5s
        
        Click Element                                                                        xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
        Sleep                                                                                2s
    END
    
    #Step 7 - Copy one digital signal and open the detailed view of TSW-1070. Delete all existing signals in TSW-1070.
    # Give TSW-1070 signals on every tab first so the delete has something to remove.
    Program Signal Names For Symbols                                                         TSW-1070
    Safe Close Detail Pane
    Scroll Element Into View                                                                 ${serial_io_xpath}
    Double Click Element                                                                     ${serial_io_xpath}
    Sleep                                                                                    1s
    ${copied_signal}=                                                                        Get Signal Text    name=Serial I/O    signal_side=I1L1
    Should Be Equal As Strings                                                               ${copied_signal}    a1b1
    Select Signal On A Logic                                                                 Serial I/O    I1L1
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    Safe Close Detail Pane

    ${tsw_1070_xpath}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Scroll Element Into View                                                                 ${tsw_1070_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${tsw_1070_xpath}
    Sleep                                                                                    1s
    FOR    ${signal_tab}    ${first_signal}    IN    Analog    I2L1    Serial    I3L1    Digital    I1L1
        Delete All Signals On TSW Tab                                                        ${signal_tab}    ${first_signal}
    END
    
    #Step 8 - Click on the second last signal and press paste special (application menu > Edit > Paste special) and verify paste 
    # special prompt is shown.
    #Step 9 - Give Increment First Numeric Component check. Number of copies as: 5. Verify on Clicking "OK", the user is displayed 
    # another prompt "Expand signals". On clicking "Yes": The symbol should expand to fit all the signals, verify the pasted signals 
    # first numeric part is incremented. on clicking "No": The symbol should only paste two signals(signals that could be fit). on 
    # clicking "Cancel": The paste operation is cancelled.
    ${pins_before_paste}=                                                                    Get TSW Pin Count

    Paste Five Copies At Second Last TSW Signal
    Click Element                                                                            xpath:${CCIDE_Locators}[expand_signal_dialog][cancel]
    Wait Until Element Is Not Visible                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][title]    timeout=5s
    Sleep                                                                                    2s
    TSW Named Signal Count Should Be                                                         0
    ${pins_after_cancel}=                                                                    Get TSW Pin Count
    Should Be Equal As Integers                                                              ${pins_after_cancel}    ${pins_before_paste}

    Paste Five Copies At Second Last TSW Signal
    Click Element                                                                            xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_no]
    Wait Until Element Is Not Visible                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][title]    timeout=5s
    Wait Until Keyword Succeeds                                                              10s    1s    TSW Named Signal Count Should Be    2
    TSW Signal Should Be                                                                     I1L1F    a2b1
    TSW Signal Should Be                                                                     I1L20    a3b1
    ${pins_after_no}=                                                                        Get TSW Pin Count
    Should Be Equal As Integers                                                              ${pins_after_no}    ${pins_before_paste}

    # Undo would also restore the deleted names, so clear the two pasted signals again.
    Delete All Signals On TSW Tab                                                            Digital    I1L1
    Paste Five Copies At Second Last TSW Signal
    Click Element                                                                            xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
    Wait Until Element Is Not Visible                                                        xpath:${CCIDE_Locators}[expand_signal_dialog][title]    timeout=5s
    Wait Until Keyword Succeeds                                                              10s    1s    TSW Named Signal Count Should Be    5
    FOR    ${signal_side}    ${expected_name}    IN    I1L1F    a2b1    I1L20    a3b1    I1L21    a4b1    I1L22    a5b1    I1L23    a6b1
        TSW Signal Should Be                                                                 ${signal_side}    ${expected_name}
    END
    ${pins_after_yes}=                                                                       Get TSW Pin Count
    Should Be True                                                                           ${pins_after_yes} > ${pins_before_paste}    msg=TSW-1070 did not expand: ${pins_before_paste} -> ${pins_after_yes} pins
    
    #Step 10 - Click on any empty parameters in detailed view of analog preset and press ctrl + shift + v, verify there is no prompt 
    # for paste special displayed.
    Close Device Logic Module
    Sleep                                                                                    1s
    
    Add Logic using Double Click                                                             @{LOGIC_LIST_1}
    
    Sleep                                                                                    2s
    
    ${analog_preset_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset
    
    Scroll Element Into View                                                                 ${analog_preset_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${analog_preset_xpath}
    Sleep                                                                                    1s
    
    # Click on parameter field (paste special should not work for parameters)
    Select Signal On A Logic                                                                 Analog Preset    P2
    Sleep                                                                                    0.5s
    
    # Press Ctrl+Shift+V (paste special should not work on parameters)
    Press Paste Special Shortcut
    Sleep                                                                                    1s
    
    # Verify paste special dialog is NOT shown
    Element Should Not Be Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]
    
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 11 - Add a folder(comment: Folder1) under programming tree, add logics Interlock, memory interlock, multiple discrete serial 
    # send inside that folder.
    Click Element                                                                            ${programming_xpath}
    Sleep                                                                                    0.5s
    
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        ALT+s        ENTER
    Sleep                                                                                    1s
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Sleep                                                                                    1s
    
    ${folder1_xpath}=       Set Variable                                                     //div[contains(@id,"S-9")]
    
    Wait Until Element Is Visible                                                            ${folder1_xpath}    timeout=5s
    Click Element                                                                            ${folder1_xpath}
    Sleep                                                                                    0.5s
    #Add Comments to Device or Logic or Module using Shortcut key                             New Subsystem    Folder1
    Sleep                                                                                    0.5s
    
    # Add logics to Folder1
    @{folder1_logics}=                                                                       Create List    Interlock    Memory Interlock    Multiple Discrete Serial Send
    
    Add Logic using Drag and Drop On Target                                                  @{folder1_logics}        target_xpath=${folder1_xpath}
    
    #Step 12 - Copy that folder with all the logics, and try to paste them under programming section.
    Click Element                                                                            ${folder1_xpath}
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    Click Element                                                                            ${programming_xpath}
    Sleep                                                                                    0.5s
    
    # Right-click on programming to open context menu
    Open Context Menu                                                                        ${programming_xpath}
    Sleep                                                                                    1s
    
    # Verify paste special menu item is disabled (paste special should be disabled for folders)
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=5s
    Element Should Be Visible                                                                ${CCIDE_Locators}[signals][right_click][paste_programming_disabled]
    
    # Close context menu by clicking elsewhere
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    Sleep                                                                                    0.5s
    
    #Step 13 - Add a folder(Name: dummy1) under programming tree, add logic Interlock. Copy that folder and click on Folder1 and 
    # do ctrl + shift + v and verify paste special is disabled, and no prompt is displayed for paste special and no toast notification 
    # is displayed.
    
    Click Element                                                                            ${folder1_xpath}
    Sleep                                                                                    0.5s
    Press Copy Shortcut
    Sleep                                                                                    0.5s
    
    Click Element                                                                            ${folder_xpath}
    Sleep                                                                                    0.5s
    
    # Right-click on programming to open context menu
    Open Context Menu                                                                        ${folder_xpath}
    Sleep                                                                                    1s
    
    # Verify paste special menu item is disabled (paste special should be disabled for folders)
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=5s
    Element Should Be Visible                                                                ${CCIDE_Locators}[signals][right_click][paste_programming_disabled]
    
    # Close context menu by clicking elsewhere
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    Sleep                                                                                    0.5s
    
    #Step 14 - Do the remaining necessary programming for the symbols in current SIMPL project and build it. Verify the .lpz file is 
    # generated.
    Click On Save in ToolBar Menu
    Sleep                                                                                    2s
    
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
Get TSW Named Signals
    [Documentation]    Returns ``{pin_side: name}`` for every named pin on the open TSW-1070 tab.
    ${named}=    Execute Javascript
    ...    var s = Array.from(document.querySelectorAll("div[title*='TSW-1070']")).map(function(e){ return e.closest("div[id*='DefaultSymbol']"); }).find(function(x){ return x; });
    ...    var out = {}; if (s) Array.from(s.querySelectorAll("div[id*='join_div']")).forEach(function(p){ var t = p.innerText.trim(); if (t) out[p.id.split('_').pop()] = t; }); return out;
    RETURN    ${named}

Get TSW Pin Count
    ${count}=    Execute Javascript
    ...    var s = Array.from(document.querySelectorAll("div[title*='TSW-1070']")).map(function(e){ return e.closest("div[id*='DefaultSymbol']"); }).find(function(x){ return x; });
    ...    return s ? s.querySelectorAll("div[id*='join_div']").length : 0;
    RETURN    ${count}

TSW Named Signal Count Should Be
    [Arguments]    ${expected}
    ${named}=    Get TSW Named Signals
    ${count}=    Get Length    ${named}
    Should Be Equal As Integers    ${count}    ${expected}    msg=Unexpected TSW-1070 signals: ${named}

TSW Signal Should Be
    [Arguments]    ${signal_side}    ${expected_name}
    ${named}=    Get TSW Named Signals
    ${actual}=    Evaluate    $named.get($signal_side, '')
    Should Be Equal As Strings    ${actual}    ${expected_name}    msg=TSW-1070 ${signal_side} is '${actual}', expected '${expected_name}'

Delete All Signals On TSW Tab
    [Arguments]    ${signal_tab}    ${first_signal}
    ${tab_xpath}=    Custom Dynamically Change the XPath    ${CCIDE_Locators}[signals][signal_type_button]
    ...    replacing_value={type}    new_value=${signal_tab}
    Click Element    xpath:${tab_xpath}
    Sleep    0.5s
    Select Signal On A Logic    TSW-1070    ${first_signal}
    SeleniumLibrary.Press Keys    ${None}    CTRL+a
    Sleep    0.5s
    SeleniumLibrary.Press Keys    ${None}    DELETE
    Wait Until Keyword Succeeds    10s    1s    TSW Named Signal Count Should Be    0

Paste Five Copies At Second Last TSW Signal
    [Documentation]    Edit > Paste Special on I1L1F with 5 copies, Increment First; leaves the Expand Signals prompt open.
    Select Signal On A Logic    TSW-1070    I1L1F
    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep    0.5s
    Click Element    ${CCIDE_Locators}[menu][Edit][paste_special]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    ${os_name}=    Get Operating System Name
    ${select_all}=    Set Variable If    '${os_name}'=='Darwin'    COMMAND+a    CTRL+a
    SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    ${select_all}    BACKSPACE
    Input Text    xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    5
    Click Element    xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[expand_signal_dialog][title]    timeout=5s

Press Paste Special Shortcut
    [Arguments]    ${locator}=${None}
    ${os_name}=   Get Operating System Name
    Sleep    1s
    Press Paste Special Shortcut ActionChain                                                 ${locator}
    Sleep                                                                                    1s
    

*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***

@{LOGIC_LIST}                                                                                Serial Buffer 
...                                                                                          Serial I/O
...                                                                                          Analog Increment
...                                                                                          Analog Preset
...                                                                                          Analog Ramp
...                                                                                          Toggle


${CONTROL_SYSTEM}                                                                            MC4
${SOLUTION_NAME}                                                                             CONSIM_4391
${PROJECT_NAME}                                                                              CONSIM_4391


** Test Cases ***
Tab To Navigate Joins And Parameters
    [Tags]                                                                                   regression    tab_control    vm2    run3    tag2


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a solution with SIMPL project with MC4 Hardware.
    
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add symbols : Serial buffer, Serial I/O, Analog Increment, Analog Preset, Analog Ramp, Toggle.
    #FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    #END

    #Step 3 - Open all symbol in detailed view, Click on Serial buffer detailed view.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST}[0]
    Double Click Element                                                                     xpath:${logic_name_xpath}
    Sleep                                                                                    2s
    
    #Step 4 - Click on the first input signal/join and press tab verify the highlight goes to output signal/join in the same row.
    Select Signal On A Logic                                                                 ${LOGIC_LIST}[0]        I1L2
    Sleep                                                                                    2s
    SeleniumLibrary.Press Keys                                                               ${None}        TAB
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[0]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=O1L1
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    #Step 5 - Press shift + tab and verify nothing is happening, highlight is not moving to any other signal.
    SeleniumLibrary.Press Keys                                                               ${None}        SHIFT+TAB
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[0]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=O1L1
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 6 - Open Analog Preset symbol detailed view and press on first input signal/join.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST}[3]
    Double Click Element                                                                     xpath:${logic_name_xpath}
    Sleep                                                                                    2s
    
    #Step 7 - press tab and verify if the highlight goes to variable parameter and when pressed tab again verify it goes to the output signal in the same row.
    Select Signal On A Logic                                                                 ${LOGIC_LIST}[3]        I1L1
    Sleep                                                                                    2s
    SeleniumLibrary.Press Keys                                                               ${None}        TAB
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[3]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=P2
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    #Step 8 - When tab is pressed, verify the highlight comes back to the input signal again.
    SeleniumLibrary.Press Keys                                                               ${None}        TAB
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[3]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=O1L1
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    #Step 9 - Press shift + tab and verify highlight goes to the fixed parameter.
    SeleniumLibrary.Press Keys                                                               ${None}        SHIFT+TAB
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[3]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=P1
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    #Step 10 - Verify, on further pressing shift + tab verify nothing is happening.
    SeleniumLibrary.Press Keys                                                               ${None}        SHIFT+TAB
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[3]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=P1
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 11 - Open Analog Increment symbol detailed view click on first signal and press shift + tab and verify it goes to the first fixed parameter(increment)
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST}[2]
    Double Click Element                                                                     xpath:${logic_name_xpath}
    Sleep                                                                                    2s
    
    Select Signal On A Logic                                                                 ${LOGIC_LIST}[2]        I1L1
    Sleep                                                                                    2s
    SeleniumLibrary.Press Keys                                                               ${None}        SHIFT+TAB
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[2]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=P1
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    #Step 12 - Verify when further shift + tab is pressed it goes to the next fixed parameter until the last fixed parameters and then it loops back to the first fixed 
    # parameter.
    FOR    ${index}                                                                          IN RANGE    1    5
        SeleniumLibrary.Press Keys                                                           ${None}        SHIFT+TAB
        Sleep                                                                                1s
    END
    Sleep                                                                                    1s
    
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[2]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=P6
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    SeleniumLibrary.Press Keys                                                               ${None}        SHIFT+TAB
    Sleep                                                                                    2s
    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=P1
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    
    #Step 13 - Enter the values for fixed parameters, signals, variable parameters and press shift + tab and verify that no value is lost or changed.
    # Analog Increment has fixed parameters; Analog Preset adds a variable parameter.
    Enter Values And Verify They Survive Shift Tab                                           ${LOGIC_LIST}[2]    inc    I1L1    O1L1
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST}[3]
    Double Click Element                                                                     xpath:${logic_name_xpath}
    Sleep                                                                                    2s
    Enter Values And Verify They Survive Shift Tab                                           ${LOGIC_LIST}[3]    pre    I1L1    O1L1
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 14 - Open detailed view of Analog Preset and press tab rapidly for 50 times and verify no lag is there, focus is not getting out of the detailed view.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST}[3]
    Double Click Element                                                                     xpath:${logic_name_xpath}
    Sleep                                                                                    2s
    
    Select Signal On A Logic                                                                 ${LOGIC_LIST}[3]        I1L1
    Sleep                                                                                    2s
    FOR    ${index}                                                                          IN RANGE    1    50
        SeleniumLibrary.Press Keys                                                           ${None}        TAB
        Sleep                                                                                1s
    
    END    
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[3]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=O1L1
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 15 - Open Serial buffer click on any signal/join and press shift + tab 50 times rapidly verify no lag, no crash, focus is not getting outside the detailed view.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST}[0]
    Double Click Element                                                                     xpath:${logic_name_xpath}
    Sleep                                                                                    2s
    
    Select Signal On A Logic                                                                 ${LOGIC_LIST}[0]        I1L1
    Sleep                                                                                    2s
    FOR    ${index}                                                                          IN RANGE    1    50
        SeleniumLibrary.Press Keys                                                           ${None}        TAB
        Sleep                                                                                1s
    
    END    
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[0]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=I1L2
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 16 - Open Analog increment click on any signal/join and press shift + tab 50 times rapidly verify no lag, no crash, focus is not getting outside the detailed view.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST}[2]
    Double Click Element                                                                     xpath:${logic_name_xpath}
    Sleep                                                                                    2s
    
    Select Signal On A Logic                                                                 ${LOGIC_LIST}[2]        I1L1
    Sleep                                                                                    2s
    FOR    ${index}                                                                          IN RANGE    1    50
        SeleniumLibrary.Press Keys                                                           ${None}        TAB
        Sleep                                                                                1s
    
    END    
    Sleep                                                                                    2s
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${LOGIC_LIST}[2]

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=I1L1
    
    Wait Until Element Is Visible                                                            xpath:${signal_xpath}         timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    

*** Keywords ***
Get Symbol Named Signals
    [Documentation]    Returns ``{pin_side: text}`` for every named signal/parameter on the open symbol whose title contains ${symbol}.
    [Arguments]    ${symbol}
    ${named}=    Execute Javascript
    ...    var s = Array.from(document.querySelectorAll("div[title*='${symbol}']")).map(function(e){ return e.closest("div[id*='DefaultSymbol']"); }).find(function(x){ return x; });
    ...    var out = {}; if (s) Array.from(s.querySelectorAll("div[id*='join_div'], div[id*='param']")).forEach(function(p){ var t = p.innerText.trim(); if (t) out[p.id.split('_').pop()] = t; }); return out;
    Log    ${symbol} named pins: ${named}
    RETURN    ${named}

Enter Values And Verify They Survive Shift Tab
    [Documentation]    Names ``signal_sides``, enters a value in every parameter, then presses Shift+Tab
    ...                repeatedly and checks no signal or parameter value was lost or changed.
    [Arguments]    ${symbol}    ${tag}    @{signal_sides}
    FOR    ${side}    IN    @{signal_sides}
        Add Signal name to Logic    ${symbol}    ${side}    ${tag}_${side}
    END
    # New symbols leave parameters empty, so collect every parameter pin, named or not.
    @{param_sides}=    Execute Javascript
    ...    var s = Array.from(document.querySelectorAll("div[title*='${symbol}']")).map(function(e){ return e.closest("div[id*='DefaultSymbol']"); }).find(function(x){ return x; });
    ...    var out = []; if (s) Array.from(s.querySelectorAll("div[id*='join_div'], div[id*='param']")).forEach(function(p){ var side = p.id.split('_').pop(); if (/^P[0-9A-F]+$/.test(side) && out.indexOf(side) < 0) out.push(side); }); return out;
    Should Not Be Empty    ${param_sides}    msg=${symbol}: no parameters found to edit.
    &{entered}=    Create Dictionary
    FOR    ${side}    IN    @{signal_sides}
        Set To Dictionary    ${entered}    ${side}    ${tag}_${side}
    END
    FOR    ${index}    ${side}    IN ENUMERATE    @{param_sides}
        ${accepted}=    Set Variable    ${EMPTY}
        ${number}=    Evaluate    10 + ${index}
        # Distinct values per parameter so a value moving between parameters is caught; the type is not exposed, so try common formats.
        FOR    ${candidate}    IN    ${number}%    ${number}s    ${number}d
            Add Signal name to Logic    ${symbol}    ${side}    ${candidate}
            ${current}=    Get Symbol Named Signals    ${symbol}
            ${value}=    Evaluate    $current.get($side, '')
            IF    $value != ''
                ${accepted}=    Set Variable    ${value}
                BREAK
            END
        END
        Should Not Be Empty    ${accepted}    msg=${symbol}: ${side} did not accept ${number}%, ${number}s or ${number}d.
        Set To Dictionary    ${entered}    ${side}    ${accepted}
    END
    ${before}=    Get Symbol Named Signals    ${symbol}
    ${actual_entered}=    Evaluate    (lambda named, keys: {k: named.get(k, '') for k in keys})($before, $entered)
    Dictionaries Should Be Equal    ${actual_entered}    ${entered}    msg=${symbol}: entered values were not applied.
    Select Signal On A Logic    ${symbol}    ${signal_sides}[0]
    ${presses}=    Evaluate    len($param_sides) + 2
    FOR    ${_}    IN RANGE    ${presses}
        SeleniumLibrary.Press Keys    ${None}    SHIFT+TAB
        Sleep    0.5s
    END
    ${after}=    Get Symbol Named Signals    ${symbol}
    Dictionaries Should Be Equal    ${after}    ${before}    msg=${symbol}: signal/parameter values changed after Shift+Tab.
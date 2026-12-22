*** Settings ***
Library                                                                                      Resources/Utils/keyboard_shortcuts.py
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot

*** Variables ***
@{LOGIC_LIST}                                                                                Analog Preset 
...                                                                                          Intersystem Communications
...                                                                                          Analog Ramp
...                                                                                          Serial I/O

@{MODULE_LIST}                                                                               12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                          AAE Hardware Interface v1.0 (cm)

@{DEVICE_LIST}                                                                               TSW-1060

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_5285
${PROJECT_NAME}                                                                              CONSIM_5285
${EXTENDED_COMMENT}                                                                          ext1comment1
@{PASTE_SPECIAL_LABELS}                                                                      Paste Special    Number Of Copies    Increment Signal Names
...                                                                                          Which Numeric Component to Increment    First    Last    Which Items to Increment
...                                                                                          Inputs    Outputs    Parameters    Symbol Comment    CANCEL    OK
@{ITEM_CHECKBOXES}                                                                           includeInputsCheckbox    includeParametersCheckbox    includeOutputsCheckbox    includeCommentsCheckbox


*** Test Cases ***
Paste Special Symbols Logic Symbols And Modules
    [Tags]                                                                                   regression    application_operation    vm1    run3    tag4
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a SIMPL Project with CP4 Hardware.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    
    #Step 2 - Add devices TSW-1060. Add logic symbols Analog Preset, XSIG, ANALOG RAMP, SIO.
    Add Devices                                                                              @{DEVICE_LIST}
    
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    
    Add Modules                                                                              @{MODULE_LIST}
    
    #Step 3 - Open detailed view of Analog Preset, Give naming to input signal (in1a1) and give naming to output signal 
    # (expand the signals 4 signals by alt +), out1a1, out2a1, out3a1, out4a1.
    ${analog_preset_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset
    
    Scroll Element Into View                                                                 ${analog_preset_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${analog_preset_xpath}
    Sleep                                                                                    2s
    
    Select Signal On A Logic                                                                 Analog Preset    O1L1
    Sleep                                                                                    0.5s
    FOR    ${i}    IN RANGE    4
        SeleniumLibrary.Press Keys                                                           ${None}    ALT+ADD
        Sleep                                                                                0.3s
    END
    Sleep                                                                                    0.5s
    
    Add Signal name to Logic                                                                 Analog Preset    I1L1    in1a1
    Add Signal name to Logic                                                                 Analog Preset    O1L1    out1a1
    Add Signal name to Logic                                                                 Analog Preset    O1L2    out2a1
    Add Signal name to Logic                                                                 Analog Preset    O1L3    out3a1
    Add Signal name to Logic                                                                 Analog Preset    O1L4    out4a1
    Sleep                                                                                    1s
  
    #Step 4 - Give values for parameters 3%, 4%, 5%, 6% and ramp time as 10s. Verify the values are taken.
    @{PARAMETER_VALUES}=                                                                     Create List    3%    4%    5%    6%
    FOR    ${i}    IN RANGE    2    6
        ${index}=                                                                            Evaluate    ${i} - 2
        ${param_value}=                                                                      Set Variable    ${PARAMETER_VALUES}[${index}]
        Add Signal name to Logic                                                             Analog Preset    P${i}    ${param_value}
        Sleep                                                                                0.3s
    END
    Add Signal name to Logic                                                                 Analog Preset    P1    10s
    Sleep                                                                                    0.5s
    
   
    #Step 5 - In programming tree, click on the currently opened Analog preset symbol, right click on it and select option copy or 
    # ctrl + c.
    Copy Logic or Module Using Keyboard Shortcut                                             Analog Preset
    Sleep                                                                                    1s

    #Step 6 - Click on the currently opened Analog preset and press tab button and add a comment "first1comment1".
    Click Element                                                                            ${analog_preset_xpath}
    Sleep                                                                                    0.5s
    Add Comments to Device or Logic or Module using Tab Key                                  Analog Preset    first1comment1
    Sleep                                                                                    1s
    Set Symbol Extended Comment                                                              ${analog_preset_xpath}    ${EXTENDED_COMMENT}
    
    Close Device Logic Module
    Sleep                                                                                    1s
    # The clipboard holds a snapshot, so copy again now that the comments exist.
    Copy Logic or Module Using Keyboard Shortcut                                             Analog Preset
    
    #Step 7 - Click on programming and press ctrl + shift + v or Paste Special button from toolbar or Application Menu > Edit Menu > 
    # Paste Special (try all 3 methods) for paste special and verify Paste special prompt is displayed.
    FOR    ${open_method}    IN    toolbar    menu
        Open Paste Special Dialog On Programming                                             ${open_method}
        Click Element                                                                        xpath:${CCIDE_Locators}[paste_special_dialog][cancel_button]
        Wait Until Element Is Not Visible                                                    xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    END
    Open Paste Special Dialog On Programming                                                 shortcut

    #Step 8 - Verify the UI for the prompt exactly matches the image given on the user story. Verify the labels for the fields are 
    # exactly the same.
    ${dialog_text}=                                                                          Get Paste Special Dialog Text
    FOR    ${label}    IN    @{PASTE_SPECIAL_LABELS}
        List Should Contain Value                                                            ${dialog_text}    ${label}    msg=Paste Special label '${label}' missing: ${dialog_text}
    END
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    Element Should Be Visible                                                                xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]
    
    #Step 9 - For "Number of Copies" give value as 5 manually or use the up arrow to increment the number till 5.
    ${os_name}=                                                                              Get Operating System Name
    Set Paste Special Number Of Copies                                                       5
    
    #Step 10 - For check box "Increment Signal Names", check it (enabled).
    Set Paste Special Checkbox                                                               incrementSignalNameCheckbox    ${True}

    #Step 11 - For "Which Numeric Component to increment" Select "First" and verify if it is selected.
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][numeric_compoenet_increment_first]
    Element Attribute Value Should Be                                                        xpath:${CCIDE_Locators}[paste_special_dialog][numeric_compoenet_increment_first]    aria-checked    true
    Element Attribute Value Should Be                                                        xpath:${CCIDE_Locators}[paste_special_dialog][numeric_compoenet_increment_last]    aria-checked    false

    #Step 12 - For "Which items to increment" Select all four check boxes (enabled), Inputs, Parameters, Outputs, Symbol Comment.
    # Toggle each one off and back on so the click itself is exercised, not just the default state.
    FOR    ${checkbox}    IN    @{ITEM_CHECKBOXES}
        Set Paste Special Checkbox                                                           ${checkbox}    ${False}
        Set Paste Special Checkbox                                                           ${checkbox}    ${True}
    END
    FOR    ${checkbox}    IN    @{ITEM_CHECKBOXES}
        Paste Special Checkbox Should Be                                                     ${checkbox}    ${True}
    END

    #Step 13 - Verify on click "Cancel" No symbols are added to the programming tree.
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][cancel_button]
    Sleep                                                                                    1s
    
    ${count_before_ok}=                                                                      Get count of Logic or Module or device    Analog Preset
    Should Be Equal As Integers                                                              ${count_before_ok}    1
    Sleep                                                                                    0.5s

    #Step 14 - Do Control + Shift + V, again to bring up the paste special dialog. Verify on click "OK" in the prompt, 5 symbols of 
    # analog presets are added under the programming tree in the following sequence with the comments: Analog preset : First2comment1.
    # Analog preset: First3comment1. Analog preset: First4comment1. Analog preset: First5comment1. Analog preset: First6comment1.
    @{analog_preset_ids_before}=                                                             Get Programming Item Ids    Analog Preset
    Open Paste Special Dialog On Programming                                                 shortcut
    Set Paste Special Number Of Copies                                                       5
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    2s
    
    ${count_after_ok}=                                                                       Get count of Logic or Module or device    Analog Preset
    Should Be Equal As Integers                                                              ${count_after_ok}    6
    @{pasted_analog_presets}=                                                                Get New Programming Item Ids    Analog Preset    ${analog_preset_ids_before}
    Length Should Be                                                                         ${pasted_analog_presets}    5
    FOR    ${index}    ${pasted_id}    IN ENUMERATE    @{pasted_analog_presets}    start=2
        Symbol Comments Should Be                                                            ${pasted_id}    first${index}comment1    ext${index}comment1
    END
    Sleep                                                                                    1s

    #Step 15 - Open detailed view of Analog preset: First2comment1, Verify the input signal first numeric component is incremented, 
    # it should be in2a1, and for output signals: out2a1, out3a1, out4a1, out5a1. Parameters: 4%, 5%, 6%, 7% and ramp time: 11s.
    ${analog_preset_2_xpath}=                                                                Set Variable    xpath://div[@id='${pasted_analog_presets}[0]']
    
    Scroll Element Into View                                                                 ${analog_preset_2_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${analog_preset_2_xpath}
    Sleep                                                                                    2s
    
    Verify Analog Preset Signal Names                                                        in2a1    out2a1    out3a1    out4a1    out5a1
    Verify Analog Preset Parameters                                                          4    5    6    7    11
    Sleep                                                                                    1s
    Close Device Logic Module
    Sleep                                                                                    1s

    #Step 16 - Same way, Open detailed view of Analog preset: First3comment1, Verify the input signals, output signals, parameters 
    # first numeric component is incremented when compared with Analog preset: First2comment1 symbol. Input signal: in3a1, output 
    # signals: out3a1, out4a1, out5a1, out6a1. Parameters: 5%, 6%, 7%, 8% and ramp time: 12s.
    ${analog_preset_3_xpath}=                                                                Set Variable    xpath://div[@id='${pasted_analog_presets}[1]']
    
    Scroll Element Into View                                                                 ${analog_preset_3_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${analog_preset_3_xpath}
    Sleep                                                                                    2s
    
    Verify Analog Preset Signal Names                                                        in3a1    out3a1    out4a1    out5a1    out6a1
    Verify Analog Preset Parameters                                                          5    6    7    8    12
    Sleep                                                                                    1s
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 17 - Repeat the same steps to paste special for symbols Analog RAM, XSIG, SIO and modules: 12-Button Keypad GUI 
    # Interface (AMS) Client (RSD) v1.2 (cm), AAE Hardware Interface v1.0 (cm). Also for without numeric component in signals, 
    # comments and extended comments.
    FOR    ${item_name}    ${signal_tag}    IN
    ...    Analog Ramp    ramp
    ...    Intersystem Communications    xsig
    ...    Serial I/O    sio
    ...    12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)    kpd
    ...    AAE Hardware Interface v1.0 (cm)    aae
        Verify Paste Special Increments For Symbol                                           ${item_name}    ${signal_tag}
    END
    Verify Paste Special Keeps Names Without Numeric Component                               Analog Ramp

    #Step 18 - From Step 11 to Step 16, for Analog Preset, choose "last Increment" option and verify the same. Do the remaining 
    # necessary programming for the symbols in current SIMPL project and build it. Verify the .lpz file is generated.
    ${analog_count_before_last}=                                                             Get count of Logic or Module or device    Analog Preset
    Copy Logic or Module Using Keyboard Shortcut                                             Analog Preset
    Sleep                                                                                    0.5s

    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    0.5s
    Press Paste Special Shortcut
    Sleep                                                                                    0.5s

    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    Sleep                                                                                    0.3s

    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    COMMAND+a    BACKSPACE
    ELSE
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    CTRL+a    BACKSPACE
    END
    Input Text                                                                               xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    1
    Sleep                                                                                    0.3s

    Click Element                                                                            xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Sleep                                                                                    1s

    ${analog_count_after_last}=                                                              Get count of Logic or Module or device    Analog Preset
    ${expected_analog_count}=                                                                Evaluate    ${analog_count_before_last} + 1
    Should Be Equal As Integers                                                              ${analog_count_after_last}    ${expected_analog_count}
    
    Click On Save in ToolBar Menu
    Sleep                                                                                    1s
    
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    0.5s
    # Right-click on programming to open context menu
    Open Context Menu                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    
    ${mod_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=S-5 : 12-Button Keypad GUI
    
    Scroll Element Into View                                                                 ${mod_xpath}
    Sleep                                                                                    1s
    Click Element                                                                            ${mod_xpath}
    Sleep                                                                                    2s
    Open Context Menu                                                                        ${mod_xpath}
    Sleep                                                                                    2s 
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Sleep                                                                                    1s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
            
    Sleep                                                                                    1s
    Click On Save in ToolBar Menu
    Sleep                                                                                    1s
    
    # Build the solution
    compile the project without Warning and Errors                                           ${PROJECT_NAME} 
    Sleep                                                                                    2s

*** Keywords ***
Open Paste Special Dialog On Programming
    [Arguments]    ${method}
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep    0.5s
    IF    '${method}' == 'toolbar'
        Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_paste_special_button]
    ELSE IF    '${method}' == 'menu'
        Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
        Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][paste_special]    timeout=5s
        Click Element    ${CCIDE_Locators}[menu][Edit][paste_special]
    ELSE
        Press Paste Special Shortcut
    END
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s

Get Paste Special Dialog Text
    [Documentation]    Returns every visible text line of the Paste Special dialog.
    @{lines}=    Execute Javascript
    ...    var t = document.querySelector("[data-rideid='pastespecial-dialog-title']"); var d = t ? (t.closest('.k-window') || t.closest('.k-dialog')) : null;
    ...    return d ? d.innerText.split('\\n').map(function(s){ return s.trim(); }).filter(function(s){ return s; }) : [];
    RETURN    @{lines}

Set Paste Special Number Of Copies
    [Arguments]    ${copies}
    ${os_name}=    Get Operating System Name
    ${select_all}=    Set Variable If    '${os_name}'=='Darwin'    COMMAND+a    CTRL+a
    Click Element    xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]
    SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    ${select_all}    BACKSPACE
    Input Text    xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    ${copies}
    Textfield Value Should Be    xpath:${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    ${copies}

Paste Special Checkbox Should Be
    [Arguments]    ${checkbox_id}    ${expected}
    ${state}=    Get Element Attribute    id=${checkbox_id}    aria-checked
    ${expected_state}=    Set Variable If    ${expected}    true    false
    Should Be Equal    ${state}    ${expected_state}    msg=Paste Special checkbox '${checkbox_id}' is ${state}, expected ${expected_state}

Set Paste Special Checkbox
    [Arguments]    ${checkbox_id}    ${checked}
    ${state}=    Get Element Attribute    id=${checkbox_id}    aria-checked
    ${is_checked}=    Evaluate    $state == 'true'
    IF    ${is_checked} != ${checked}    Click Element    id=${checkbox_id}
    Wait Until Keyword Succeeds    5s    0.5s    Paste Special Checkbox Should Be    ${checkbox_id}    ${checked}

Get Programming Item Ids
    [Arguments]    ${symbol_name}
    @{ids}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('div.project-workspace-item')).map(function(e){ return e.id; }).filter(function(i){ return /^S-[\\d.]+ : /.test(i) && i.endsWith(' : ${symbol_name}'); });
    RETURN    @{ids}

Get New Programming Item Ids
    [Documentation]    Returns the ids of ``symbol_name`` items that were not in ``ids_before``, in tree order.
    [Arguments]    ${symbol_name}    ${ids_before}
    @{ids_after}=    Get Programming Item Ids    ${symbol_name}
    @{new_ids}=    Evaluate    list(filter(lambda i, before=$ids_before: i not in before, $ids_after))
    RETURN    @{new_ids}

Set Symbol Extended Comment
    [Arguments]    ${symbol_xpath}    ${extended_comment}
    Click Element    ${symbol_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[properties][extended_comment]    timeout=10s
    Input Text    xpath:${CCIDE_Locators}[properties][extended_comment]    ${extended_comment}
    SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[properties][extended_comment]    ENTER
    Sleep    1s
    Textfield Value Should Be    xpath:${CCIDE_Locators}[properties][extended_comment]    ${extended_comment}

Symbol Comments Should Be
    [Arguments]    ${item_id}    ${expected_comment}    ${expected_extended_comment}
    Scroll Element Into View    xpath://div[@id='${item_id}']
    Click Element    xpath://div[@id='${item_id}']
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[properties][comment]    timeout=10s
    ${comment}=    Get Value    xpath:${CCIDE_Locators}[properties][comment]
    ${extended_comment}=    Get Value    xpath:${CCIDE_Locators}[properties][extended_comment]
    Should Be Equal As Strings    ${comment}    ${expected_comment}    msg=${item_id} comment is '${comment}', expected '${expected_comment}'
    Should Be Equal As Strings    ${extended_comment}    ${expected_extended_comment}    msg=${item_id} extended comment is '${extended_comment}', expected '${expected_extended_comment}'

Prepare Symbol For Paste Special
    [Documentation]    Names I1L1, sets comment and extended comment on the first ``symbol_name`` item, then copies it.
    [Arguments]    ${symbol_name}    ${signal_name}    ${comment}    ${extended_comment}
    Safe Close Detail Pane
    ${symbol_xpath}=    Set Variable    xpath:(//div[contains(@class,'project-workspace-item') and contains(@id,' : ${symbol_name}')])[1]
    Scroll Element Into View    ${symbol_xpath}
    Double Click Element    ${symbol_xpath}
    Sleep    1s
    Add Signal name to Logic    ${symbol_name}    I1L1    ${signal_name}
    IF    '${symbol_name}' == 'AAE Hardware Interface v1.0 (cm)'
        Set AAE Max Volume Parameters    70%
    END
    Close Device Logic Module
    Add Comments to Device or Logic or Module using Tab Key    ${symbol_name}    ${comment}
    Set Symbol Extended Comment    ${symbol_xpath}    ${extended_comment}
    Safe Close Detail Pane
    Copy Logic or Module Using Keyboard Shortcut    ${symbol_name}

Paste Special Copies On Programming
    [Documentation]    Pastes ``copies`` with Increment First and all items checked; returns the new item ids.
    [Arguments]    ${symbol_name}    ${copies}
    @{ids_before}=    Get Programming Item Ids    ${symbol_name}
    Open Paste Special Dialog On Programming    shortcut
    Set Paste Special Number Of Copies    ${copies}
    Set Paste Special Checkbox    incrementSignalNameCheckbox    ${True}
    Click Element    xpath:${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    FOR    ${checkbox}    IN    @{ITEM_CHECKBOXES}
        Set Paste Special Checkbox    ${checkbox}    ${True}
    END
    Click Element    xpath:${CCIDE_Locators}[paste_special_dialog][ok_button]
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[paste_special_dialog][title]    timeout=5s
    Sleep    2s
    @{new_ids}=    Get New Programming Item Ids    ${symbol_name}    ${ids_before}
    Length Should Be    ${new_ids}    ${copies}
    RETURN    @{new_ids}

Pasted Symbol Signal Should Be
    [Arguments]    ${item_id}    ${symbol_name}    ${expected_signal}
    Safe Close Detail Pane
    Scroll Element Into View    xpath://div[@id='${item_id}']
    Double Click Element    xpath://div[@id='${item_id}']
    Sleep    1s
    ${signal}=    Get Signal Text    name=${symbol_name}    signal_side=I1L1
    Should Be Equal As Strings    ${signal}    ${expected_signal}    msg=${item_id} I1L1 is '${signal}', expected '${expected_signal}'
    Safe Close Detail Pane

Verify Paste Special Increments For Symbol
    [Arguments]    ${symbol_name}    ${tag}
    Prepare Symbol For Paste Special    ${symbol_name}    ${tag}1sig    ${tag}1cmt    ${tag}ext1
    @{new_ids}=    Paste Special Copies On Programming    ${symbol_name}    2
    FOR    ${number}    ${item_id}    IN ENUMERATE    @{new_ids}    start=2
        Pasted Symbol Signal Should Be    ${item_id}    ${symbol_name}    ${tag}${number}sig
        Symbol Comments Should Be    ${item_id}    ${tag}${number}cmt    ${tag}ext${number}
    END

Scroll To Symbol Parameter
    [Documentation]    Scrolls the open detail view until ``prompt`` is rendered; returns its pin side (e.g. ``P14``).
    [Arguments]    ${prompt}
    FOR    ${attempt}    IN RANGE    60
        ${side}=    Execute Javascript
        ...    var p = document.querySelector("div[id*='DefaultSymbol'] [data-rideid='signal_${prompt}']");
        ...    if (p) { p.scrollIntoView({block: 'center'}); return p.id.split('_').pop(); }
        ...    var el = document.querySelector("div[id*='DefaultSymbol']"); while (el && !(el.scrollHeight > el.clientHeight + 5 && getComputedStyle(el).overflowY !== 'visible')) el = el.parentElement;
        ...    if (el) el.scrollTop = el.scrollTop + 500; return '';
        IF    '${side}' != ''    RETURN    ${side}
        Sleep    0.3s
    END
    Fail    Parameter '${prompt}' was not found in the open detail view.

Set AAE Max Volume Parameters
    [Documentation]    Room1-6MaxVol default to 100% (the maximum), so paste special would push copies out of range.
    [Arguments]    ${value}
    FOR    ${room}    IN RANGE    1    7
        ${side}=    Scroll To Symbol Parameter    Room${room}MaxVol
        Sleep    0.5s
        ${param_xpath}=    Set Variable    xpath://div[contains(@id,'DefaultSymbol')]//div[@data-rideid='signal_Room${room}MaxVol']
        Double Click Element    ${param_xpath}
        Wait Until Element Is Visible    ${CCIDE_Locators}[signals][input_field_signal]    timeout=5s
        SeleniumLibrary.Press Keys    ${CCIDE_Locators}[signals][input_field_signal]    CTRL+a    BACKSPACE
        Input Text    ${CCIDE_Locators}[signals][input_field_signal]    ${value}
        SeleniumLibrary.Press Keys    ${CCIDE_Locators}[signals][input_field_signal]    ENTER
        Sleep    0.5s
        ${actual}=    Execute Javascript    var p = document.querySelector("div[id*='DefaultSymbol'] [data-rideid='signal_Room${room}MaxVol']"); return p ? p.innerText.trim() : '';
        Should Be Equal As Strings    ${actual}    ${value}    msg=Room${room}MaxVol is '${actual}', expected '${value}'
    END

Verify Paste Special Keeps Names Without Numeric Component
    [Arguments]    ${symbol_name}
    Prepare Symbol For Paste Special    ${symbol_name}    plainsig    plaincmt    plainext
    @{new_ids}=    Paste Special Copies On Programming    ${symbol_name}    2
    FOR    ${item_id}    IN    @{new_ids}
        Pasted Symbol Signal Should Be    ${item_id}    ${symbol_name}    plainsig
        Symbol Comments Should Be    ${item_id}    plaincmt    plainext
    END

Press Paste Special Shortcut
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    1s
        Press Paste Special Shortcut ActionChain
    ELSE
        Sleep    1s
        SeleniumLibrary.Press Keys                                                           ${None}         CTRL+SHIFT+v
    END
    Sleep                                                                                    1s


Verify Analog Preset Signal Names
    [Arguments]                                                                              ${in_signal}    ${out1}    ${out2}    ${out3}    ${out4}
    ${in_val}=                                                                               Get Signal Text    name=Analog Preset    signal_side=I1L1
    Should Be Equal As Strings                                                               ${in_val}    ${in_signal}
    Sleep                                                                                    0.3s
    
    ${out1_val}=                                                                             Get Signal Text    name=Analog Preset    signal_side=O1L1
    Should Be Equal As Strings                                                               ${out1_val}    ${out1}
    Sleep                                                                                    0.3s
    
    ${out2_val}=                                                                             Get Signal Text    name=Analog Preset    signal_side=O1L2
    Should Be Equal As Strings                                                               ${out2_val}    ${out2}
    Sleep                                                                                    0.3s
    
    ${out3_val}=                                                                             Get Signal Text    name=Analog Preset    signal_side=O1L3
    Should Be Equal As Strings                                                               ${out3_val}    ${out3}
    Sleep                                                                                    0.3s
    
    ${out4_val}=                                                                             Get Signal Text    name=Analog Preset    signal_side=O1L4
    Should Be Equal As Strings                                                               ${out4_val}    ${out4}
    Sleep                                                                                    0.3s


Verify Analog Preset Parameters
    [Arguments]                                                                              ${param1}    ${param2}    ${param3}    ${param4}    ${ramp_time}
    @{parameter_sides}=                                                                      Create List    P2    P3    P4    P5
    @{expected_parameter_values}=                                                            Create List    ${param1}    ${param2}    ${param3}    ${param4}

    FOR    ${idx}    IN RANGE    0    4
        ${parameter_side}=                                                                   Set Variable    ${parameter_sides}[${idx}]
        ${expected_value}=                                                                   Set Variable    ${expected_parameter_values}[${idx}]
        ${actual_value}=                                                                     Get Signal Text    name=Analog Preset    signal_side=${parameter_side}
        Should Contain                                                                       ${actual_value}    ${expected_value}
        Sleep                                                                                0.2s
    END

    ${actual_ramp_time}=                                                                     Get Signal Text    name=Analog Preset    signal_side=P1
    Should Contain                                                                           ${actual_ramp_time}    ${ramp_time}
    Sleep                                                                                    0.5s


Press Tab Key
    SeleniumLibrary.Press Keys                                                               ${None}    TAB


Press Enter Key
    SeleniumLibrary.Press Keys                                                               ${None}    RETURN

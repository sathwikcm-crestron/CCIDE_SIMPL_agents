*** Settings ***
Resource                                                              Resources/Keywords/SignalPins.robot


*** Variables ***
${CONTROL_SYSTEM}                                                     CP4N
${SOLUTION_NAME}                                                      CONSIM_4315
${PROJECT_NAME}                                                       CONSIM_4315
${TSW}                                                                TSW-1070
@{DEVICE_LIST}                                                        ${TSW}
...                                                                   TSW-1060
...                                                                   XPanel
@{LOGIC_LIST}                                                         Analog Initialize
...                                                                   Analog Ramp
...                                                                   Serial Buffer
...                                                                   Analog Increment
...                                                                   Analog Preset
...                                                                   Serial I/O
...                                                                   Interlock
${AAS_MODULE}                                                         AAS Client Interface (RSD) v1.4 (cm)
${KEYPAD}                                                             12-button Numeric Keypad v1.1 (cm)
@{MODULE_LIST}                                                        ${AAS_MODULE}
...                                                                   ${KEYPAD}
@{NAMES}                                                              ONE    TWO    THREE    FOUR    FIVE

${OVERWRITE}                                                          Overwrite Signals?
${EXPAND}                                                             Expand Signals?
${INCOMPATIBLE}                                                       Skip Incompatible Signals?
${EXPAND_PARAMS}                                                      Expand Parameters?
${PARAM_TOAST}                                                        The selected parameter cannot be pasted due to an incompatible parameter type


*** Test Cases ***
Copy Paste Signals And Parameters
    [Documentation]                                                       Copy/paste of digital, analog and serial signals and of parameters on devices, logics and modules through the
    ...                                                                   shortcut, toolbar, context menu and Edit menu; order of non-contiguous selections; the Overwrite, Expand,
    ...                                                                   Skip Incompatible and Expand Parameters prompts with YES, NO and CANCEL; and a 4000-signal paste.

    [Tags]                                                                regression    application_operation    vm1    run3    tag3

    [Teardown]                                                            Close All Browsers

    #Step 1 - Create a new Solution with a SIMPL Project with CP4N hardware.
    Launch CCIDE Application
    Custom Create SIMPLE Solution                                         sol_name=${SOLUTION_NAME}
    ...                                                                   proj_name=${PROJECT_NAME}
    ...                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                   programming_type=Audio_Distribution

    #Step 2 - Add devices, logic symbols and modules, and open each in the detailed view.
    Add Devices                                                           @{DEVICE_LIST}
    Add Modules                                                           @{MODULE_LIST}
    Add Logic using Double Click                                          @{LOGIC_LIST}
    Tree Items Should Be Present                                          @{DEVICE_LIST}    @{MODULE_LIST}    @{LOGIC_LIST}
    FOR    ${symbol}    IN    @{DEVICE_LIST}    @{MODULE_LIST}    @{LOGIC_LIST}
        Open Symbol                                                       ${symbol}
    END
    Close Device Logic Module

    #Step 3 - Name the first five TSW-1070 inputs and copy one input to the output side with each copy/paste method.
    FOR    ${index}    ${name}    IN ENUMERATE    @{NAMES}    start=1
        Name Pins                                                         ${name}    ${TSW}|I1L${index}|Digital
    END
    FOR    ${index}    ${method}    IN
    ...    1    shortcut
    ...    2    toolbar
    ...    3    context
    ...    4    edit
        Copy Pins                                                         ${TSW}|I1L${index}|Digital    method=${method}
        Paste On Pin                                                      ${TSW}|O1L${index}|Digital    method=${method}
        No Prompt Should Be Open
        Close Device Logic Module
        ${expected}=    Evaluate                                          $NAMES[${index} - 1]
        Pins Should Have Signal                                           ${expected}    ${TSW}|O1L${index}|Digital
    END

    # Analog and serial signals copy and paste to their own type.
    FOR    ${tab}    ${digit}    ${prefix}    IN
    ...    Analog    2    AN
    ...    Serial    3    SR
        FOR    ${row}    IN    1    2    3
            Name Pins                                                     ${prefix}${row}    ${TSW}|I${digit}L${row}|${tab}
        END
        Copy Pins                                                         ${TSW}|I${digit}L1|${tab}    count=3
        Paste On Pin                                                      ${TSW}|O${digit}L1|${tab}
        No Prompt Should Be Open
        Close Device Logic Module
        FOR    ${row}    IN    1    2    3
            Pins Should Have Signal                                       ${prefix}${row}    ${TSW}|O${digit}L${row}|${tab}
        END
    END

    #Step 4 - Copy all five inputs and paste them onto empty outputs: no prompt, all five pasted.
    Copy Pins                                                             ${TSW}|I1L1|Digital    count=5
    Paste On Pin                                                          ${TSW}|O1L6|Digital
    No Prompt Should Be Open
    Close Device Logic Module
    FOR    ${side}    ${name}    IN ZIP    ${{['O1L6', 'O1L7', 'O1L8', 'O1L9', 'O1LA']}}    ${NAMES}
        Pins Should Have Signal                                           ${name}    ${TSW}|${side}|Digital
    END

    #Step 5 - Ctrl-select the 4th, 2nd and 5th inputs: they paste consecutively in input order (TWO, FOUR, FIVE).
    Select Pins With Ctrl                                                 ${TSW}|I1L4|Digital    I1L2    I1L5
    Clipboard Action                                                      Copy    shortcut
    Close Device Logic Module
    Paste On Pin                                                          ${TSW}|O1LB|Digital
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               TWO     ${TSW}|O1LB|Digital
    Pins Should Have Signal                                               FOUR    ${TSW}|O1LC|Digital
    Pins Should Have Signal                                               FIVE    ${TSW}|O1LD|Digital

    #Step 9 - Paste onto existing signals: Overwrite Signals prompt; NO and CANCEL keep them, YES overwrites.
    Copy Pins                                                             ${TSW}|I1L4|Digital    count=2
    FOR    ${button}    IN    no    cancel
        Paste On Pin                                                      ${TSW}|O1L1|Digital
        Answer Prompt                                                     ${OVERWRITE}    ${button}
        No Prompt Should Be Open
        Close Device Logic Module
        Pins Should Have Signal                                           ONE    ${TSW}|O1L1|Digital
        Pins Should Have Signal                                           TWO    ${TSW}|O1L2|Digital
    END
    Paste On Pin                                                          ${TSW}|O1L1|Digital
    Answer Prompt                                                         ${OVERWRITE}    ok
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               FOUR    ${TSW}|O1L1|Digital
    Pins Should Have Signal                                               FIVE    ${TSW}|O1L2|Digital

    #Step 6/7 - Paste five signals onto an expandable logic: Expand Signals prompt; CANCEL pastes nothing, YES expands.
    Copy Pins                                                             ${TSW}|I1L1|Digital    count=5
    ${rows_before}=    Symbol Join Count                                  Analog Initialize
    Paste On Pin                                                          Analog Initialize|I1L1|
    Answer Prompt                                                         ${EXPAND}    cancel
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ${EMPTY}    Analog Initialize|I1L1|
    Paste On Pin                                                          Analog Initialize|I1L1|
    Answer Prompt                                                         ${EXPAND}    ok
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ONE    Analog Initialize|I1L1|
    ${rows_after}=    Symbol Join Count                                   Analog Initialize
    Should Be True    ${rows_after} > ${rows_before}                     msg=Analog Initialize did not expand (${rows_before} -> ${rows_after} joins).

    #Step 8 - Paste onto a symbol that cannot expand enough: No Room For Resizing prompt; CANCEL pastes nothing, YES pastes what fits.
    Paste On Pin                                                          Analog Ramp|I1L1|
    Answer Prompt                                                         No Room For Resizing    cancel
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ${EMPTY}    Analog Ramp|I1L1|
    Paste On Pin                                                          Analog Ramp|I1L1|
    Answer Prompt                                                         No Room For Resizing    ok
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ONE      Analog Ramp|I1L1|
    Pins Should Have Signal                                               TWO      Analog Ramp|I1L2|
    Pins Should Have Signal                                               THREE    Analog Ramp|I1L3|

    #Step 10 - Incompatible signals: digital signals onto analog inputs, and a mixed paste onto a module.
    Copy Pins                                                             ${TSW}|I1L1|Digital    count=3
    Paste On Pin                                                          ${TSW}|I2L4|Analog
    Answer Prompt                                                         ${INCOMPATIBLE}    cancel
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ${EMPTY}    ${TSW}|I2L4|Analog
    Paste On Pin                                                          ${TSW}|I2L4|Analog
    Answer Prompt                                                         ${INCOMPATIBLE}    ok
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ${EMPTY}    ${TSW}|I2L4|Analog
    # The keypad's I1LF/I1L10 are digital and I1L12 serial: only the two digital signals are pasted.
    Paste On Pin                                                          ${KEYPAD}|I1LF|
    Answer Prompt                                                         ${INCOMPATIBLE}    cancel
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ${EMPTY}    ${KEYPAD}|I1LF|
    Paste On Pin                                                          ${KEYPAD}|I1LF|
    Answer Prompt                                                         ${INCOMPATIBLE}    ok
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ONE    ${KEYPAD}|I1LF|
    Pins Should Have Signal                                               TWO    ${KEYPAD}|I1L10|
    Pins Should Have Signal                                               ${EMPTY}    ${KEYPAD}|I1L12|

    #Step 11 - Paste three signals onto the last-but-one join of a device and a logic: Expand Signals prompt with CANCEL, NO and YES.
    Paste On Pin                                                          ${TSW}|I1L1F|Digital
    Answer Prompt                                                         ${EXPAND}    cancel
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ${EMPTY}    ${TSW}|I1L1F|Digital
    Paste On Pin                                                          ${TSW}|I1L1F|Digital
    Answer Prompt                                                         ${EXPAND}    no
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ONE    ${TSW}|I1L1F|Digital
    Pins Should Have Signal                                               TWO    ${TSW}|I1L20|Digital
    Pin Should Not Exist                                                  ${TSW}|I1L21|Digital
    Paste On Pin                                                          ${TSW}|I1L1F|Digital
    Answer Prompt                                                         ${OVERWRITE}    ok
    Answer Prompt                                                         ${EXPAND}    ok
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               THREE    ${TSW}|I1L21|Digital

    Paste On Pin                                                          Interlock|I1L2|
    Answer Prompt                                                         ${EXPAND}    cancel
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ${EMPTY}    Interlock|I1L2|
    Paste On Pin                                                          Interlock|I1L2|
    Answer Prompt                                                         ${EXPAND}    ok
    No Prompt Should Be Open
    Close Device Logic Module
    Pins Should Have Signal                                               ONE      Interlock|I1L2|
    Pins Should Have Signal                                               TWO      Interlock|I1L3|
    Pins Should Have Signal                                               THREE    Interlock|I1L4|

    #Step 13 - Copy one programmed signal and paste it onto several selected empty joins: every join gets the signal.
    Copy Pins                                                             ${TSW}|I2L1|Analog
    Paste On Pins                                                         ${TSW}|O2L5|Analog    count=3
    No Prompt Should Be Open
    Close Device Logic Module
    FOR    ${side}    IN    O2L5    O2L6    O2L7
        Pins Should Have Signal                                           AN1    ${TSW}|${side}|Analog
    END

    #Step 14 - Parameters: incompatible (Hold Time onto a level) shows a toast; compatible values paste with every method;
    # pasting more parameters than fit shows Expand Parameters with CANCEL, NO and YES.
    Set Parameters                                                        Analog Increment    P1=50%    P2=0.5s    P4=10%    P5=90%
    Set Parameters                                                        Analog Preset    P2=75%
    Copy Parameters                                                       Analog Increment|P2
    Clear Notifications
    Paste On Parameter                                                    Analog Preset|P2
    Wait Until Keyword Succeeds    5s    0.5s    Notification Should Contain    ${PARAM_TOAST}
    Close Device Logic Module
    Parameter Should Be                                                   Analog Preset|P2    75%

    FOR    ${source}    ${expected}    ${method}    IN
    ...    P1    50%    context
    ...    P4    10%    toolbar
    ...    P5    90%    edit
        Copy Parameters                                                   Analog Increment|${source}    method=${method}
        Clear Notifications
        Paste On Parameter                                                Analog Preset|P2    method=${method}
        No Prompt Should Be Open
        No Notification Should Be Shown
        Close Device Logic Module
        Parameter Should Be                                               Analog Preset|P2    ${expected}
    END

    Copy Parameters                                                       Analog Increment|P4    count=2
    Paste On Parameter                                                    Analog Preset|P2
    Answer Prompt                                                         ${EXPAND_PARAMS}    cancel
    Close Device Logic Module
    Parameter Should Be                                                   Analog Preset|P2    90%
    Paste On Parameter                                                    Analog Preset|P2
    Answer Prompt                                                         ${EXPAND_PARAMS}    no
    Close Device Logic Module
    Parameter Should Be                                                   Analog Preset|P2    10%
    Parameter Should Not Exist                                            Analog Preset|P3
    Paste On Parameter                                                    Analog Preset|P2
    Answer Prompt                                                         ${EXPAND_PARAMS}    ok
    No Prompt Should Be Open
    Close Device Logic Module
    Parameter Should Be                                                   Analog Preset|P2    10%
    Parameter Should Be                                                   Analog Preset|P3    90%

    #Step 12 - Expand a device to 4000 signals, name them and copy all inputs to the outputs without lag or errors.
    Copy Thousands Of Signals To Outputs
    Save Solution And Verify Clean


*** Keywords ***
Clipboard Action
    [Documentation]    Copies or pastes the current selection with the keyboard shortcut, toolbar, context menu or Edit menu.
    [Arguments]    ${action}    ${method}    ${target}=xpath:${CCIDE_Locators}[signals][signal_selcted]
    ${item}=    Convert To Lower Case    ${action}
    IF    '${method}' == 'shortcut'
        Run Keyword    Press ${action} Shortcut
    ELSE IF    '${method}' == 'toolbar'
        Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_${item}_button]
    ELSE IF    '${method}' == 'edit'
        Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
        Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][${item}_menu]    timeout=5s
        Click Element    ${CCIDE_Locators}[menu][Edit][${item}_menu]
    ELSE
        Open Context Menu    ${target}
        Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][${item}_item]    timeout=5s
        Click Context Menu Item    ${CCIDE_Locators}[signals][right_click][${item}_item]
    END
    Sleep    1s

Selected Join Count
    [Arguments]    ${pin_xpath}
    ${count}=    Execute Javascript
    ...    var pin = document.evaluate(arguments[0], document, null, 9, null).singleNodeValue;
    ...    return pin.closest('[id*=DefaultSymbol]').querySelectorAll('div[id^=join_div_].selected-cell').length;
    ...    ARGUMENTS    ${pin_xpath}
    RETURN    ${count}

Select Pin Range
    [Documentation]    Selects ``count`` joins from ``pin`` down with Shift+Down and checks exactly that many are selected.
    [Arguments]    ${pin}    ${count}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Select Pin    ${pin}
    FOR    ${_}    IN RANGE    ${count} - 1
        SeleniumLibrary.Press Keys    ${None}    SHIFT+ARROW_DOWN
        Sleep    0.3s
    END
    ${pin_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${side}
    ${selected}=    Selected Join Count    ${pin_xpath}
    Should Be Equal As Integers    ${selected}    ${count}    msg=${selected} joins selected from ${pin}, expected ${count}.

Select Pins With Ctrl
    [Documentation]    Selects ``pin`` and Ctrl-clicks the other ``sides`` of the same symbol, in the given order.
    [Arguments]    ${pin}    @{sides}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Select Pin    ${pin}
    ${os_name}=    Get Operating System Name
    ${modifier}=    Set Variable If    '${os_name}' == 'Darwin'    COMMAND    CTRL
    FOR    ${other}    IN    @{sides}
        ${other_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${other}
        Click Element    xpath:${other_xpath}    modifier=${modifier}
        Sleep    0.3s
    END
    ${pin_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${side}
    ${selected}=    Selected Join Count    ${pin_xpath}
    ${expected}=    Get Length    ${sides}
    Should Be Equal As Integers    ${selected}    ${expected + 1}    msg=${selected} joins selected, expected ${expected + 1}.

Copy Pins
    [Arguments]    ${pin}    ${count}=1    ${method}=shortcut
    Wait Until Keyword Succeeds    3x    1s    Select Pin Range    ${pin}    ${count}
    Clipboard Action    Copy    ${method}
    Close Device Logic Module

Paste On Pin
    [Documentation]    Selects ``pin`` and pastes; the symbol stays open so any prompt can be answered.
    [Arguments]    ${pin}    ${method}=shortcut
    Clear Notifications
    Select Pin    ${pin}
    Clipboard Action    Paste    ${method}

Paste On Pins
    [Arguments]    ${pin}    ${count}
    Clear Notifications
    Wait Until Keyword Succeeds    3x    1s    Select Pin Range    ${pin}    ${count}
    Clipboard Action    Paste    shortcut

Pin Should Not Exist
    [Arguments]    ${pin}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Open Symbol    ${symbol}
    Show Signal Tab    ${tab}
    ${pin_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${side}
    Close Device Logic Module
    Should Not Be True    ${found}    msg=${pin} exists; the symbol should not have expanded.

Symbol Join Count
    [Arguments]    ${symbol}
    Open Symbol    ${symbol}
    ${count}=    Execute Javascript
    ...    var t = Array.from(document.querySelectorAll('div[title]')).find(e => e.title.indexOf(arguments[0]) >= 0 && e.closest('[id*=DefaultSymbol]'));
    ...    return t.closest('[id*=DefaultSymbol]').querySelectorAll('div[id^=join_div_]').length;
    ...    ARGUMENTS    ${symbol}
    Close Device Logic Module
    RETURN    ${count}

Parameter Field
    [Documentation]    ``parameter`` is written ``symbol|side``, e.g. ``Analog Preset|P2``.
    [Arguments]    ${parameter}
    ${symbol}    ${side}=    Split String    ${parameter}    |
    ${xpath}=    Replace String    ${CCIDE_Locators}[signals][parameter_field_in_symbol]    {name}    ${symbol}
    ${xpath}=    Replace String    ${xpath}    {parameter_side}    ${side}
    RETURN    ${symbol}    ${side}    xpath:${xpath}

Set Parameters
    [Arguments]    ${symbol}    &{values}
    Open Symbol    ${symbol}
    FOR    ${side}    ${value}    IN    &{values}
        Set Symbol Parameter    ${side}    ${value}    ${symbol}
    END
    Close Device Logic Module

Copy Parameters
    [Arguments]    ${parameter}    ${count}=1    ${method}=shortcut
    ${symbol}    ${side}    ${field}=    Parameter Field    ${parameter}
    Open Symbol    ${symbol}
    Click Element    ${field}
    FOR    ${_}    IN RANGE    ${count} - 1
        SeleniumLibrary.Press Keys    ${None}    SHIFT+ARROW_DOWN
    END
    Clipboard Action    Copy    ${method}    target=${field}
    Close Device Logic Module

Paste On Parameter
    [Arguments]    ${parameter}    ${method}=shortcut
    ${symbol}    ${side}    ${field}=    Parameter Field    ${parameter}
    Open Symbol    ${symbol}
    Clear Notifications
    Click Element    ${field}
    Clipboard Action    Paste    ${method}    target=${field}

Parameter Should Be
    [Arguments]    ${parameter}    ${expected}
    ${symbol}    ${side}    ${field}=    Parameter Field    ${parameter}
    Open Symbol    ${symbol}
    ${value}=    Get Parameter Text    ${side}    ${symbol}
    Close Device Logic Module
    Should Be Equal As Strings    ${value}    ${expected}    msg=${parameter} is '${value}', expected '${expected}'.

Parameter Should Not Exist
    [Arguments]    ${parameter}
    ${symbol}    ${side}    ${field}=    Parameter Field    ${parameter}
    Open Symbol    ${symbol}
    ${count}=    Get Element Count    ${field}
    Close Device Logic Module
    Should Be Equal As Integers    ${count}    0    msg=${parameter} exists; the symbol should not have expanded.

Output Signal Should Match
    [Arguments]    ${device}    ${signal_side}    ${expected}
    ${current_value}=    Get Signal Text    name=${device}    signal_side=${signal_side}
    Should Be Equal As Strings    ${expected}    ${current_value}

Copy Thousands Of Signals To Outputs
    [Documentation]    Expands TSW-1060 to 4000 digital inputs, names them with Auto Increment and pastes them all onto the outputs.
    [Arguments]    ${device}=TSW-1060
    # The device starts with 32 digital inputs; inserting 3968 reaches the 4000-join limit without the past-limit toast.
    # TSW-1070 is avoided: it is heavily edited by now and the generic double-click opener can hit its "Buttons" node.
    Open Symbol    ${device}
    Show Signal Tab    Digital
    Clear Notifications
    Select Signal On A Logic    ${device}    I1L1
    SeleniumLibrary.Press Keys    ${None}    ALT+SHIFT+ADD
    Check Multiple Selction Tab    3968
    Wait Until Keyword Succeeds    90s    3s    Textfield Value Should Be    id=symbolListCurrentId    4000
    Add Signal name to Logic    ${device}    I1L1    DIGITAL_INPUT_JOIN_1
    Sleep    0.5s
    Press Select All Shortcut
    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][auto_incr_last]    timeout=10s
    Click Element    ${CCIDE_Locators}[menu][Edit][auto_incr_last]
    Sleep    3s
    # The Edit menu keeps focus, so return it to the signal grid before selecting all.
    Select Signal On A Logic    ${device}    I1L1
    Press Select All Shortcut
    Press Copy Shortcut
    # Select All scrolls the virtual list to the last join, so the first output is no longer rendered.
    Scroll Symbol To Top    ${device}
    Select Signal On A Logic    ${device}    O1L1
    Press Paste Shortcut
    Handle Overwrite Signals Dialog
    Handle No Room For Resizing Dialog
    ${start_time}=    Get Current Date
    Scroll Symbol To Top    ${device}
    ${expected}=    Get Signal Text    name=${device}    signal_side=I1L3
    Wait Until Keyword Succeeds    50s    0.5s    Output Signal Should Match    ${device}    O1L3    ${expected}
    ${end_time}=    Get Current Date
    ${elapsed}=    Subtract Date From Date    ${end_time}    ${start_time}
    Log    Pasting 4000 signals took ${elapsed} seconds.
    No Notification Should Be Shown
    Close Device Logic Module

Scroll Symbol To Top
    [Arguments]    ${symbol}
    Execute Javascript
    ...    var t = Array.from(document.querySelectorAll('div[title]')).find(e => e.title.indexOf(arguments[0]) >= 0 && e.closest('[id*=DefaultSymbol]'));
    ...    var box = t.closest('[id*=DefaultSymbol]');
    ...    [box].concat(Array.from(box.querySelectorAll('*'))).filter(e => e.scrollHeight > e.clientHeight + 10).forEach(e => e.scrollTop = 0);
    ...    ARGUMENTS    ${symbol}
    Sleep    1s

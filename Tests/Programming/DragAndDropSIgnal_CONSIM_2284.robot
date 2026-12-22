*** Settings ***
Resource                                                              Resources/Keywords/SignalPins.robot
Resource                                                              Resources/Keywords/AddMultipleDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                     MC4
${SOLUTION_NAME}                                                      CONSIM_2284
${PROJECT_NAME}                                                       CONSIM_2284
${DEVICE}                                                             TSW-1070
${SERIAL_LOGIC}                                                       Serial I/O
${SERIAL_EXPAND_LOGIC}                                                Serial Concatenation
@{LOGIC_LIST}                                                         Interlock
...                                                                   Analog Buffer
...                                                                   ${SERIAL_LOGIC}
...                                                                   ${SERIAL_EXPAND_LOGIC}

${EXPAND_PROMPT}                                                      Expand Symbol?
${OVERWRITE_PROMPT}                                                   Confirm Overwrite
${INCOMPATIBLE_PROMPT}                                                Skip Incompatible Signals?


*** Test Cases ***
Drag and Drop Signal Validation
    [Documentation]                                                       Drag and drop digital, analog and serial signals within logic and device symbols: single and multiple
    ...                                                                   copies, the Expand Symbol, Confirm Overwrite and Skip Incompatible Signals prompts, and that the copied
    ...                                                                   signals are retained after saving and reopening the solution in a restarted application.

    [Tags]                                                                regression    programming    vm2    run4    tag5

    [Teardown]                                                            Close All Browsers

    Launch CCIDE Application
    Custom Create SIMPLE Solution                                         sol_name=${SOLUTION_NAME}
    ...                                                                   proj_name=${PROJECT_NAME}
    ...                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                   programming_type=Audio_Distribution
    Add Devices                                                           ${DEVICE}
    Add Logic using Double Click                                          @{LOGIC_LIST}
    Tree Items Should Be Present                                          ${DEVICE}    @{LOGIC_LIST}

    #Step 1 - Drag and drop a single digital, analog and serial signal within a logic symbol.
    Name Pins                                                             DIG_L    Interlock|I1L1|
    Drag Signals And Expect No Prompt                                     Interlock|I1L1|    Interlock|O1L1|
    Pins Should Have Signal                                               DIG_L    Interlock|I1L1|    Interlock|O1L1|

    Name Pins                                                             ANA_L    Analog Buffer|I1L2|
    Drag Signals And Expect No Prompt                                     Analog Buffer|I1L2|    Analog Buffer|O1L1|
    Pins Should Have Signal                                               ANA_L    Analog Buffer|I1L2|    Analog Buffer|O1L1|

    Name Pins                                                             SER_L    ${SERIAL_LOGIC}|I1L1|
    Drag Signals And Expect No Prompt                                     ${SERIAL_LOGIC}|I1L1|    ${SERIAL_LOGIC}|O1L1|
    Pins Should Have Signal                                               SER_L    ${SERIAL_LOGIC}|I1L1|    ${SERIAL_LOGIC}|O1L1|

    #Step 2 - Drag and drop multiple digital, analog and serial signals within a device symbol.
    FOR    ${tab}    ${digit}    ${prefix}    IN
    ...    Digital    1    DIG_D
    ...    Analog     2    ANA_D
    ...    Serial     3    SER_D
        Name Pins                                                         ${prefix}1    ${DEVICE}|I${digit}L2|${tab}
        Name Pins                                                         ${prefix}2    ${DEVICE}|I${digit}L3|${tab}
        Drag Signals And Expect No Prompt                                 ${DEVICE}|I${digit}L2|${tab}    ${DEVICE}|O${digit}L2|${tab}    count=2
        Pins Should Have Signal                                           ${prefix}1    ${DEVICE}|O${digit}L2|${tab}
        Pins Should Have Signal                                           ${prefix}2    ${DEVICE}|O${digit}L3|${tab}
    END

    #Step 3 - Drag and drop digital, analog and serial signals onto the last signal of a logic symbol: Expand Symbol prompt.
    # Analog Buffer and Serial Concatenation get extra joins first so two named signals can be dropped onto an empty last join.
    Add Joins To Symbol                                                   Analog Buffer|I1L2|    2
    Add Joins To Symbol                                                   ${SERIAL_EXPAND_LOGIC}|I1L1|    2

    Name Pins                                                             DIG_E1    Interlock|I1L2|
    Drag Signals                                                          Interlock|I1L1|    Interlock|I1L3|    count=2
    Answer Prompt                                                         ${EXPAND_PROMPT}    cancel
    Finish Drop Without Errors
    Pins Should Have Signal                                               ${EMPTY}    Interlock|I1L3|
    Drag Signals                                                          Interlock|I1L1|    Interlock|I1L3|    count=2
    Answer Prompt                                                         ${EXPAND_PROMPT}    ok
    Finish Drop Without Errors
    Pins Should Have Signal                                               DIG_L     Interlock|I1L3|
    Pins Should Have Signal                                               DIG_E1    Interlock|I1L4|

    Name Pins                                                             ANA_E1    Analog Buffer|I1L3|
    Drag Signals                                                          Analog Buffer|I1L2|    Analog Buffer|I1L4|    count=2
    Answer Prompt                                                         ${EXPAND_PROMPT}    ok
    Finish Drop Without Errors
    Pins Should Have Signal                                               ANA_L     Analog Buffer|I1L4|
    Pins Should Have Signal                                               ANA_E1    Analog Buffer|I1L5|

    Name Pins                                                             SER_C1    ${SERIAL_EXPAND_LOGIC}|I1L1|
    Name Pins                                                             SER_C2    ${SERIAL_EXPAND_LOGIC}|I1L2|
    Drag Signals                                                          ${SERIAL_EXPAND_LOGIC}|I1L1|    ${SERIAL_EXPAND_LOGIC}|I1L3|    count=2
    Answer Prompt                                                         ${EXPAND_PROMPT}    ok
    Finish Drop Without Errors
    Pins Should Have Signal                                               SER_C1    ${SERIAL_EXPAND_LOGIC}|I1L3|
    Pins Should Have Signal                                               SER_C2    ${SERIAL_EXPAND_LOGIC}|I1L4|

    #Step 4 - Drag and drop digital, analog and serial signals onto the last already created signal: Confirm Overwrite prompt.
    Drag Signals                                                          Interlock|I1L1|    Interlock|I1L4|
    Answer Prompt                                                         ${OVERWRITE_PROMPT}    cancel
    Finish Drop Without Errors
    Pins Should Have Signal                                               DIG_E1    Interlock|I1L4|
    Drag Signals                                                          Interlock|I1L1|    Interlock|I1L4|
    Answer Prompt                                                         ${OVERWRITE_PROMPT}    ok
    Finish Drop Without Errors
    Pins Should Have Signal                                               DIG_L    Interlock|I1L4|

    Drag Signals                                                          Analog Buffer|I1L2|    Analog Buffer|I1L5|
    Answer Prompt                                                         ${OVERWRITE_PROMPT}    ok
    Finish Drop Without Errors
    Pins Should Have Signal                                               ANA_L    Analog Buffer|I1L5|

    Drag Signals                                                          ${SERIAL_EXPAND_LOGIC}|I1L1|    ${SERIAL_EXPAND_LOGIC}|I1L4|
    Answer Prompt                                                         ${OVERWRITE_PROMPT}    ok
    Finish Drop Without Errors
    Pins Should Have Signal                                               SER_C1    ${SERIAL_EXPAND_LOGIC}|I1L4|

    #Step 5 - Drag and drop incompatible signals onto the last already created signal: Skip Incompatible Signals prompt.
    # Serial I/O: I1L1 is serial, I1L2/I1L3 are digital. Dropping serial+digital onto I1L2 skips the serial and copies the digital to I1L3.
    Name Pins                                                             SIO_D1    ${SERIAL_LOGIC}|I1L2|
    Name Pins                                                             SIO_D2    ${SERIAL_LOGIC}|I1L3|
    Drag Signals                                                          ${SERIAL_LOGIC}|I1L1|    ${SERIAL_LOGIC}|I1L2|    count=2
    Answer Prompt                                                         ${OVERWRITE_PROMPT}    ok
    Answer Prompt                                                         ${INCOMPATIBLE_PROMPT}    cancel
    Finish Drop Without Errors
    Pins Should Have Signal                                               SIO_D2    ${SERIAL_LOGIC}|I1L3|
    Drag Signals                                                          ${SERIAL_LOGIC}|I1L1|    ${SERIAL_LOGIC}|I1L2|    count=2
    Answer Prompt                                                         ${OVERWRITE_PROMPT}    ok
    Answer Prompt                                                         ${INCOMPATIBLE_PROMPT}    ok
    Finish Drop Without Errors
    Pins Should Have Signal                                               SER_L     ${SERIAL_LOGIC}|I1L1|
    Pins Should Have Signal                                               SIO_D1    ${SERIAL_LOGIC}|I1L2|    ${SERIAL_LOGIC}|I1L3|

    #Step 6 - Save, close and reopen the application with the same solution: the copied signals are retained.
    Save Solution And Verify Clean
    Close All Browsers
    Launch CCIDE Application
    Open Solution From MRU                                                ${SOLUTION_NAME}
    # The reopened solution shows the explorer tree collapsed; symbols are only rendered once expanded.
    Wait Until Keyword Succeeds                                           60s    3s    Expand Tree And Check Items    ${DEVICE}    @{LOGIC_LIST}
    Pins Should Have Signal                                               DIG_L     Interlock|O1L1|    Interlock|I1L3|    Interlock|I1L4|
    Pins Should Have Signal                                               ANA_L     Analog Buffer|O1L1|    Analog Buffer|I1L4|    Analog Buffer|I1L5|
    Pins Should Have Signal                                               SER_L     ${SERIAL_LOGIC}|O1L1|
    Pins Should Have Signal                                               SER_C1    ${SERIAL_EXPAND_LOGIC}|I1L3|    ${SERIAL_EXPAND_LOGIC}|I1L4|
    Pins Should Have Signal                                               SIO_D1    ${SERIAL_LOGIC}|I1L3|
    FOR    ${tab}    ${digit}    ${prefix}    IN
    ...    Digital    1    DIG_D
    ...    Analog     2    ANA_D
    ...    Serial     3    SER_D
        Pins Should Have Signal                                           ${prefix}1    ${DEVICE}|O${digit}L2|${tab}
        Pins Should Have Signal                                           ${prefix}2    ${DEVICE}|O${digit}L3|${tab}
    END


*** Keywords ***
Expand Tree And Check Items
    [Arguments]    @{names}
    Expand Hardware Tree
    Tree Items Should Be Present    @{names}

Add Joins To Symbol
    [Documentation]    Adds ``count`` input/output joins to an expandable symbol with Alt+Add on the given pin.
    [Arguments]    ${pin}    ${count}
    Select Pin    ${pin}
    FOR    ${_}    IN RANGE    ${count}
        SeleniumLibrary.Press Keys    ${None}    ALT+ADD
        Sleep    1s
    END
    Close Device Logic Module

Drag Signals
    [Documentation]    Selects ``count`` signals from ``source`` down and drags them onto ``target`` in the same symbol;
    ...                the symbol stays open so any prompt can be answered.
    [Arguments]    ${source}    ${target}    ${count}=1
    ${symbol}    ${side}    ${tab}=    Split Pin    ${source}
    ${target_symbol}    ${target_side}    ${target_tab}=    Split Pin    ${target}
    Wait Until Keyword Succeeds    3x    1s    Select Signals    ${source}    ${count}
    ${source_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${side}
    Should Be True    ${found}    msg=${source} is not visible.
    ${target_xpath}    ${found}=    Get Exact Visible Pin    ${target_symbol}    ${target_side}
    Should Be True    ${found}    msg=${target} is not visible.
    Dismiss Kendo Notifications
    # Signal pins need real DragEvents; dragndrop.js only works for tree items.
    ${drag_script}=    Get File    ${EXECDIR}/Resources/Utils/dragndrop_signal.js
    Execute Javascript    ${drag_script}; return DragNDrop(arguments[0], arguments[1]);
    ...    ARGUMENTS    (${source_xpath}//span)[1]    (${target_xpath}//span)[1]

Select Signals
    [Documentation]    Selects ``count`` signals from ``pin`` down with Shift+Down and checks exactly that many are selected.
    [Arguments]    ${pin}    ${count}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Select Pin    ${pin}
    FOR    ${_}    IN RANGE    ${count} - 1
        SeleniumLibrary.Press Keys    ${None}    SHIFT+DOWN
        Sleep    0.3s
    END
    ${pin_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${side}
    ${selected}=    Execute Javascript
    ...    var pin = document.evaluate(arguments[0], document, null, 9, null).singleNodeValue;
    ...    return pin.closest('[id*=DefaultSymbol]').querySelectorAll('div[id^=join_div_].selected-cell').length;
    ...    ARGUMENTS    ${pin_xpath}
    Should Be Equal As Integers    ${selected}    ${count}    msg=${selected} signals selected from ${pin}, expected ${count}.

Drag Signals And Expect No Prompt
    [Arguments]    ${source}    ${target}    ${count}=1
    Drag Signals    ${source}    ${target}    count=${count}
    Finish Drop Without Errors

Finish Drop Without Errors
    [Documentation]    Checks no prompt is left open and no error/warning toast is shown, then closes the symbol.
    # The symbol re-renders after an expanding drop; closing it too early can lose the last dropped join.
    Sleep    2s
    ${dialogs}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('.k-dialog')).filter(e => e.offsetParent !== null).map(e => e.innerText.trim()).join(' | ');
    Should Be Empty    ${dialogs}    msg=Unexpected prompt after the drop: ${dialogs}
    ${toasts}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('.k-notification')).filter(e => e.offsetParent !== null).map(e => e.innerText.trim()).join(' | ');
    Should Be Empty    ${toasts}    msg=Unexpected notification after the drop: ${toasts}
    Close Device Logic Module

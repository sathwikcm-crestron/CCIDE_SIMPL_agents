*** Settings ***
Documentation                                                                                Keywords for the IO/Relay device tests (CONSIM-853): third-party Relay and IO devices on the CP4N Relays
...                                                                                          (Slot-05) and I/O Ports (Slot-04) slots and on CEN-IO-RY-104 / C3RY cards, their prefix dialog, drag borders,
...                                                                                          slot/module symbol joins, undo/redo, delete, compile and the Prefix/Suffix options. Locators: \${CCIDE_Locators}[io_relay].
...                                                                                          Verified on Construct 2.7552.39 (specs/CONSIM_853_shared.md).
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/AddMultipleDevices.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/Cut.robot
Resource                                                                                     Resources/Keywords/InlineErrorValidation.robot


*** Variables ***
${IO_RELAY_NO_SLOT_TEXT}                                                                     Unable to add Relay, no available addresses under Relays
${IO_RELAY_DRAGHOVER_JS}                                                                     ${EXECDIR}/Resources/Utils/draghover.js
${IO_RELAY_PORT_ICON}                                                                        ./icons/hardware_port.svg
${IO_RELAY_MAX_ACTION_SECONDS}                                                               5


*** Keywords ***
# ----------------------------------------------------------------------------------------------------------------------
# Locators
# ----------------------------------------------------------------------------------------------------------------------
Get IO Relay Locator
    [Documentation]                                                                          Returns ``\${CCIDE_Locators}[io_relay][<key>]`` with every ``{placeholder}`` replaced by the named
    ...                                                                                      argument of the same name, e.g. ``Get IO Relay Locator | empty_port_row | parent=Slot-05: Relays | port=01``.
    [Arguments]                                                                              ${key}    &{values}
    ${xpath}=                                                                                Set Variable    ${CCIDE_Locators}[io_relay][${key}]
    FOR    ${name}    ${value}    IN    &{values}
        # Values can be numbers (e.g. n=${slot}); the XPath replacement needs text.
        ${value}=                                                                            Convert To String    ${value}
        ${xpath}=                                                                            Custom Dynamically Change the XPath    ${xpath}    replacing_value={${name}}    new_value=${value}
    END
    RETURN                                                                                   ${xpath}

# ----------------------------------------------------------------------------------------------------------------------
# Timing (Excel "no lag": every timed action must finish within ${IO_RELAY_MAX_ACTION_SECONDS} s)
# ----------------------------------------------------------------------------------------------------------------------
Start Action Timer
    [Documentation]                                                                          Returns the current time in seconds (float) to measure an action with "Elapsed Should Be Within".
    ${start}=                                                                                Evaluate    time.time()    modules=time
    RETURN                                                                                   ${start}

Elapsed Should Be Within
    [Documentation]                                                                          Verifies that no more than ``max_seconds`` passed since ``start`` (from "Start Action Timer").
    ...                                                                                      Returns the elapsed seconds.
    [Arguments]                                                                              ${start}    ${max_seconds}=${IO_RELAY_MAX_ACTION_SECONDS}    ${action}=action
    ${elapsed}=                                                                              Evaluate    round(time.time() - ${start}, 2)    modules=time
    Log                                                                                      ${action} took ${elapsed} s    console=yes
    Should Be True                                                                           ${elapsed} <= ${max_seconds}    msg=${action} took ${elapsed} s (more than ${max_seconds} s).
    RETURN                                                                                   ${elapsed}

# ----------------------------------------------------------------------------------------------------------------------
# Device Library
# ----------------------------------------------------------------------------------------------------------------------
Ensure Devices Pane Available
    [Documentation]                                                                          The Devices pane can be missing from the layout after the first new solution (N-0); View > Restore
    ...                                                                                      Default Layout brings it back.
    ${present}=                                                                              Run Keyword And Return Status    Wait Until Element Is Visible    dom:${CCIDE_ShadowRoot}[devices]    timeout=3s
    IF    not ${present}
        Click Element                                                                        ${CCIDE_Locators}[menu][view][view_link]
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[menu][view][restore_default_layout]    timeout=5s
        Click Element                                                                        ${CCIDE_Locators}[menu][view][restore_default_layout]
        Wait Until Element Is Visible                                                        dom:${CCIDE_ShadowRoot}[devices]    timeout=10s
    END

Select Device Library Source
    [Documentation]                                                                          Shows the Devices pane and selects the library source ``Crestron`` or ``ThirdParty``.
    [Arguments]                                                                              ${source}=ThirdParty
    Ensure Devices Pane Available
    # Ensure Devices Panel Visible waits for the All toggle, which only exists in Crestron mode.
    ${switched}=                                                                             Execute Javascript
    ...                                                                                      var r = document.querySelector("#Devices input[value='Crestron']");
    ...                                                                                      if (r && !r.classList.contains('k-checked')) { r.click(); return true; } return false;
    IF    ${switched}    Sleep    1s
    Ensure Devices Panel Visible
    Wait For Kendo Overlay To Clear                                                          6s
    IF    '${source}' == 'ThirdParty'
        Safe Click Element                                                                   ${CCIDE_Locators}[devices][third_library]
    ELSE
        Safe Click Element                                                                   ${CCIDE_Locators}[devices][crestron]
    END
    Sleep                                                                                    1s

Get IO Relay Library Device XPath
    [Documentation]                                                                          Filters the Device Library for ``device`` (exact library name, e.g. 'Fireplace (1 Maintained Relay)')
    ...                                                                                      and returns the locator of the Relay/IO entry, i.e. the entry with the hardware_port.svg icon (IR drivers with the
    ...                                                                                      same name are not matched). The library tree re-renders after tree changes, so it is filtered again every call.
    [Arguments]                                                                              ${device}    ${library}=ThirdParty
    ${found}=                                                                                Run Keyword And Return Status    Get Library Device XPath    ${device}    ${library}
    Should Be True                                                                           ${found}
    ...                                                                                      Device '${device}' is not listed in the ${library} Device Library.
    ${literal}=                                                                              Build XPath String Literal    ${device}
    ${item_xpath}=                                                                           Get IO Relay Locator    library_io_relay_device    name=${literal}
    Wait Until Page Contains Element                                                         ${item_xpath}    timeout=10s
    ...                                                                                      error=Relay/IO device '${device}' (hardware port icon) is not listed in the ${library} Device Library; only other drivers with this name exist.
    RETURN                                                                                   ${item_xpath}

Device Should Be Listed In Library
    [Documentation]                                                                          Verifies ``device`` is listed in the ``library`` source. ``port_icon=${True}`` requires the Relay/IO
    ...                                                                                      entry with the hardware_port.svg icon.
    [Arguments]                                                                              ${device}    ${library}=ThirdParty    ${port_icon}=${True}
    IF    ${port_icon}
        ${item_xpath}=                                                                       Get IO Relay Library Device XPath    ${device}    ${library}
    ELSE
        ${item_xpath}=                                                                       Get Library Device XPath    ${device}    ${library}
    END
    Element Should Be Visible                                                                ${item_xpath}

Device Should Not Be Listed In Library
    [Documentation]                                                                          Filters the ``library`` source for ``device`` and verifies no entry with that exact name is shown.
    ...                                                                                      ``port_icon=${True}`` only looks for the Relay/IO entry (hardware_port.svg), so IR drivers with the same name are allowed.
    [Arguments]                                                                              ${device}    ${library}=Crestron    ${port_icon}=${False}
    Select Device Library Source                                                             ${library}
    IF    '${library}' == 'Crestron'
        ${has_all}=                                                                          Run Keyword And Return Status    Wait Until Element Is Visible    ${CCIDE_Locators}[devices][all]    timeout=2s
        IF    ${has_all}    Safe Click Element    ${CCIDE_Locators}[devices][all]
    END
    Clear Element Text                                                                       ${CCIDE_Locators}[devices][search_box]
    Input Text                                                                               ${CCIDE_Locators}[devices][search_box]    ${device}
    Expand Device Library Tree
    ${literal}=                                                                              Build XPath String Literal    ${device}
    IF    ${port_icon}
        ${item_xpath}=                                                                       Get IO Relay Locator    library_io_relay_device    name=${literal}
    ELSE
        ${item_xpath}=                                                                       Get IO Relay Locator    library_device_any    name=${literal}
    END
    Page Should Not Contain Element                                                          ${item_xpath}
    ...                                                                                      message=Device '${device}' should not be listed in the ${library} Device Library.

Library Device Should Show Hardware Port Icon
    [Documentation]                                                                          Verifies the ``device`` entry in the ``library`` source shows the hardware port icon (hardware_port.svg).
    [Arguments]                                                                              ${device}    ${library}=ThirdParty
    Get IO Relay Library Device XPath                                                        ${device}    ${library}
    ${literal}=                                                                              Build XPath String Literal    ${device}
    ${icon_xpath}=                                                                           Get IO Relay Locator    library_port_device_icon    name=${literal}
    Element Should Be Visible                                                                ${icon_xpath}

Get Third-Party Type Folder Count
    [Documentation]                                                                          Clears the library search and returns the number of top level type folders in the Third-Party source.
    Select Device Library Source                                                             ThirdParty
    Clear Element Text                                                                       ${CCIDE_Locators}[devices][search_box]
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[devices][search_box]    ENTER
    Wait Until Page Contains Element                                                         ${CCIDE_Locators}[io_relay][library_type_folders]    timeout=10s
    Sleep                                                                                    1s
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[io_relay][library_type_folders]
    RETURN                                                                                   ${count}

Third-Party Type Folder Count Should Be
    [Documentation]                                                                          Clears the library search and verifies the number of top level type folders in the Third-Party source.
    [Arguments]                                                                              ${expected}
    Select Device Library Source                                                             ThirdParty
    Clear Element Text                                                                       ${CCIDE_Locators}[devices][search_box]
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[devices][search_box]    ENTER
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element
    ...                                                                                      ${CCIDE_Locators}[io_relay][library_type_folders]    limit=${expected}

# ----------------------------------------------------------------------------------------------------------------------
# "Enter Default Logic Signal Prefix" dialog
# ----------------------------------------------------------------------------------------------------------------------
Type Default Logic Prefix
    [Documentation]                                                                          Types ``prefix`` into the open prefix dialog (empty string = clear the text) and waits until the input
    ...                                                                                      holds it (the dialog traps focus; typing too early lands in the wrong place, B3-14). A short settle
    ...                                                                                      follows: an OK click ~10 ms after typing made the app keep the default prefix (853_17 step 12, 2.7552.58).
    [Arguments]                                                                              ${prefix}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_input]    timeout=5s
    IF    '${prefix}' == '${EMPTY}'
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[io_relay][default_prefix_dialog_input]    CTRL+a    BACKSPACE
    ELSE
        Input Text                                                                           ${CCIDE_Locators}[io_relay][default_prefix_dialog_input]    ${prefix}
    END
    Wait Until Keyword Succeeds                                                              3s    300ms    Textfield Value Should Be
    ...                                                                                      ${CCIDE_Locators}[io_relay][default_prefix_dialog_input]    ${prefix}
    Sleep                                                                                    300ms

Handle Default Logic Prefix Dialog
    [Documentation]                                                                          Waits for the "Enter Default Logic Signal Prefix" dialog, types ``prefix`` (``${None}`` = keep the
    ...                                                                                      default text = module name, empty string = clear it) and closes it with ``button`` OK or Cancel.
    ...                                                                                      Note (N-2): CANCEL still adds the device and its module; only the default-logic signals are skipped.
    [Arguments]                                                                              ${prefix}=${None}    ${button}=OK
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_title]    timeout=10s
    ...                                                                                      error=The "Enter Default Logic Signal Prefix" dialog did not open.
    IF    $prefix is not None    Type Default Logic Prefix    ${prefix}
    IF    '${button}' == 'OK'
        Safe Click Element                                                                   ${CCIDE_Locators}[io_relay][default_prefix_dialog_ok]
    ELSE
        Safe Click Element                                                                   ${CCIDE_Locators}[io_relay][default_prefix_dialog_cancel]
    END
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[io_relay][default_prefix_dialog_title]    timeout=10s

Handle Default Logic Prefix Dialog If Shown
    [Documentation]                                                                          Answers the prefix dialog when it opens within ``timeout`` (it is skipped when the target symbol has no
    ...                                                                                      empty join, B2-1). Returns ${True} when the dialog was shown.
    [Arguments]                                                                              ${prefix}=${None}    ${button}=OK    ${timeout}=3s
    ${shown}=                                                                                Run Keyword And Return Status    Wait Until Element Is Visible
    ...                                                                                      ${CCIDE_Locators}[io_relay][default_prefix_dialog_title]    timeout=${timeout}
    IF    ${shown}    Handle Default Logic Prefix Dialog    ${prefix}    ${button}
    RETURN                                                                                   ${shown}

Handle All Default Logic Prefix Dialogs
    [Documentation]                                                                          Answers every prefix dialog that opens (each within ``timeout``), e.g. after Add Multiple, and returns how
    ...                                                                                      many were shown (the app shows one dialog per batch, B2-3).
    [Arguments]                                                                              ${prefix}=${None}    ${button}=OK    ${timeout}=3s    ${max_dialogs}=10
    ${count}=                                                                                Set Variable    ${0}
    FOR    ${_}    IN RANGE    ${max_dialogs}
        ${shown}=                                                                            Handle Default Logic Prefix Dialog If Shown    ${prefix}    ${button}    ${timeout}
        IF    not ${shown}    BREAK
        ${count}=                                                                            Evaluate    ${count} + 1
    END
    Log                                                                                      ${count} prefix dialog(s) shown.    console=yes
    RETURN                                                                                   ${count}

Confirm Prefix Dialog And Device Should Appear Within
    [Documentation]                                                                          Clicks OK in the open prefix dialog and verifies that within ``max_seconds`` the dialog is closed and
    ...                                                                                      ``device`` is on port ``port`` of ``parent``. Returns the seconds. A plain click is used here, because "Safe Click
    ...                                                                                      Element" first waits up to 6 s for the modal overlay of the dialog to clear.
    [Arguments]                                                                              ${parent}    ${port}    ${device}    ${max_seconds}=${IO_RELAY_MAX_ACTION_SECONDS}
    ${device_xpath}=                                                                         Get IO Relay Locator    device_on_port    parent=${parent}    port=${port}    device=${device}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_ok]    timeout=10s
    ...                                                                                      error=The "Enter Default Logic Signal Prefix" dialog is not open.
    ${start}=                                                                                Start Action Timer
    Click Element                                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_ok]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[io_relay][default_prefix_dialog_title]    timeout=10s
    Wait Until Page Contains Element                                                         ${device_xpath}    timeout=10s
    ...                                                                                      error=Device '${device}' is not on Port-${port} of '${parent}'.
    ${elapsed}=                                                                              Elapsed Should Be Within    ${start}    ${max_seconds}    action=OK until '${device}' shows on Port-${port}
    RETURN                                                                                   ${elapsed}

Default Logic Prefix Dialog Should Not Be Shown
    [Documentation]                                                                          Verifies the prefix dialog does not open within ``wait`` (e.g. rejected drop, no-slot toast).
    [Arguments]                                                                              ${wait}=2s
    Sleep                                                                                    ${wait}
    Element Should Not Be Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_title]
    ...                                                                                      message=The "Enter Default Logic Signal Prefix" dialog opened although no device should be added.

Default Logic Prefix Dialog Should Be Shown
    [Documentation]                                                                          Verifies the "Enter Default Logic Signal Prefix" dialog opens within ``timeout`` (it stays open).
    [Arguments]                                                                              ${timeout}=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_title]    timeout=${timeout}
    ...                                                                                      error=The "Enter Default Logic Signal Prefix" dialog did not open.

No Dialog Should Be Open
    [Documentation]                                                                          Waits ``wait`` and verifies no dialog window (e.g. a Replace Device prompt) is open.
    [Arguments]                                                                              ${wait}=1s
    Sleep                                                                                    ${wait}
    Page Should Not Contain Element                                                          ${CCIDE_Locators}[io_relay][open_dialog]
    ...                                                                                      message=A dialog is open although no dialog was expected.

Default Logic Prefix Should Be
    [Documentation]                                                                          Verifies the default text of the open prefix dialog ('<Full Address> <tree name>' on 2.7552.58, e.g.
    ...                                                                                      'Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)'; the module name on 2.7552.39).
    [Arguments]                                                                              ${expected}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_input]    timeout=10s
    Textfield Value Should Be                                                                ${CCIDE_Locators}[io_relay][default_prefix_dialog_input]    ${expected}

Default Logic Prefix Should Match
    [Documentation]                                                                          Verifies the default text of the open prefix dialog against the glob ``pattern`` (``?`` = one character,
    ...                                                                                      ``*`` = any text), e.g. 'Slot-05.Port-0? (Generic) Fireplace (1 Maintained Relay)' when the port of the
    ...                                                                                      device that owns the dialog is not fixed (Add Multiple). Returns the text.
    [Arguments]                                                                              ${pattern}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_input]    timeout=10s
    ${value}=                                                                                Get Value    ${CCIDE_Locators}[io_relay][default_prefix_dialog_input]
    Should Match                                                                             ${value}    ${pattern}
    ...                                                                                      msg=Default prefix '${value}' does not match '${pattern}'.
    RETURN                                                                                   ${value}

Prefix Should Be Rejected
    [Documentation]                                                                          Types ``prefix`` into the open prefix dialog and verifies an inline error with the text ``error``
    ...                                                                                      (default "Text cannot be empty"; ``\${EMPTY}`` = any error text) and a disabled OK button.
    [Arguments]                                                                              ${prefix}    ${error}=Text cannot be empty
    Type Default Logic Prefix                                                                ${prefix}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_error]    timeout=5s
    ...                                                                                      error=No inline error is shown for prefix '${prefix}'.
    IF    $error != ''
        Element Should Contain                                                               ${CCIDE_Locators}[io_relay][default_prefix_dialog_error]    ${error}
    END
    Page Should Contain Element                                                              ${CCIDE_Locators}[io_relay][default_prefix_dialog_ok_disabled]
    ...                                                                                      message=OK is enabled although prefix '${prefix}' is invalid.

Prefix Should Be Accepted
    [Documentation]                                                                          Types ``prefix`` into the open prefix dialog and verifies there is no inline error and OK is enabled.
    [Arguments]                                                                              ${prefix}
    Type Default Logic Prefix                                                                ${prefix}
    Sleep                                                                                    500ms
    Element Should Not Be Visible                                                            ${CCIDE_Locators}[io_relay][default_prefix_dialog_error]
    ...                                                                                      message=Prefix '${prefix}' shows an inline error.
    Page Should Not Contain Element                                                          ${CCIDE_Locators}[io_relay][default_prefix_dialog_ok_disabled]
    ...                                                                                      message=OK is disabled for prefix '${prefix}'.

# ----------------------------------------------------------------------------------------------------------------------
# Adding devices
# ----------------------------------------------------------------------------------------------------------------------
Add IO Relay Device Via Double Click
    [Documentation]                                                                          Double-clicks the Relay/IO ``device`` in the ``library`` source and answers the prefix dialog
    ...                                                                                      (``prefix``, ``button`` OK/Cancel). ``prefix_dialog=${False}`` when no dialog is expected (e.g. no free port).
    ...                                                                                      The target is decided by the selected tree row (N-3) - use "Select Tree Row" first when it matters.
    [Arguments]                                                                              ${device}    ${prefix}=${None}    ${button}=OK    ${library}=ThirdParty    ${prefix_dialog}=${True}
    ${item_xpath}=                                                                           Get IO Relay Library Device XPath    ${device}    ${library}
    Safe Double Click Element                                                                ${item_xpath}
    IF    ${prefix_dialog}    Handle Default Logic Prefix Dialog    ${prefix}    ${button}
    Sleep                                                                                    1s

Add IO Relay Device Via Double Click Within
    [Documentation]                                                                          Double-clicks the Relay/IO ``device`` (the selected tree row decides the target, N-3), clicks OK in the
    ...                                                                                      prefix dialog and verifies that within ``max_seconds`` from the double-click ``device_on_port`` (incl. manufacturer)
    ...                                                                                      shows on port ``port`` of ``parent`` (Excel "no lag"). The library filter before the double-click is not timed.
    ...                                                                                      Returns the seconds.
    [Arguments]                                                                              ${device}    ${parent}    ${port}    ${device_on_port}    ${max_seconds}=${IO_RELAY_MAX_ACTION_SECONDS}    ${library}=ThirdParty
    ${item_xpath}=                                                                           Get IO Relay Library Device XPath    ${device}    ${library}
    ${start}=                                                                                Start Action Timer
    Safe Double Click Element                                                                ${item_xpath}
    Confirm Prefix Dialog And Device Should Appear Within                                    ${parent}    ${port}    ${device_on_port}    ${max_seconds}
    ${elapsed}=                                                                              Elapsed Should Be Within    ${start}    ${max_seconds}    action=Double-click '${device}' until it shows on Port-${port}
    RETURN                                                                                   ${elapsed}

Open Add Multiple Devices Dialog For IO Relay Device
    [Documentation]                                                                          Holds Shift and double-clicks the Relay/IO ``device`` in the ``library`` source and verifies the "Add
    ...                                                                                      Multiple Devices" dialog opens (the target is decided by the selected tree row).
    [Arguments]                                                                              ${device}    ${library}=ThirdParty
    ${item_xpath}=                                                                           Get IO Relay Library Device XPath    ${device}    ${library}
    Double Click Element With Keys Held                                                      ${item_xpath}    SHIFT
    Add Multiple Devices Dialog Should Be Open

Add Multiple IO Relay Devices Via Shift Double Click
    [Documentation]                                                                          Shift + double-clicks the Relay/IO ``device``, enters ``quantity`` in "Add Multiple Devices" and answers
    ...                                                                                      the single prefix dialog shown for the whole batch (B2-3).
    [Arguments]                                                                              ${device}    ${quantity}    ${prefix}=${None}    ${button}=OK    ${library}=ThirdParty    ${prefix_dialog}=${True}
    Open Add Multiple Devices Dialog For IO Relay Device                                     ${device}    ${library}
    Enter Device Quantity                                                                    ${quantity}
    Confirm Add Multiple Devices
    IF    ${prefix_dialog}    Handle Default Logic Prefix Dialog    ${prefix}    ${button}
    Sleep                                                                                    1s

Drop IO Relay Device On Target
    [Documentation]                                                                          Drags the Relay/IO ``device`` from the ``library`` source onto ``target_xpath`` (a ``*_drop_target``
    ...                                                                                      locator) with the simulated drag of dragndrop.js and answers the prefix dialog. Use ``prefix_dialog=${False}``
    ...                                                                                      for a drop that must be rejected.
    [Arguments]                                                                              ${device}    ${target_xpath}    ${prefix}=${None}    ${button}=OK    ${library}=ThirdParty    ${prefix_dialog}=${True}
    ${item_xpath}=                                                                           Get IO Relay Library Device XPath    ${device}    ${library}
    Wait Until Page Contains Element                                                         ${target_xpath}    timeout=10s
    Execute DragNDrop Or Fail                                                                ${item_xpath}    ${target_xpath}
    IF    ${prefix_dialog}    Handle Default Logic Prefix Dialog    ${prefix}    ${button}
    Sleep                                                                                    1s

Add Crestron Card To Cage Slot
    [Documentation]                                                                          Selects the empty CEN-CI3-3 cage slot ``slot_n`` (1..3) and double-clicks the Crestron ``card``
    ...                                                                                      (e.g. C3RY-8) in the library; verifies the card row 'Slot-0<n>: <card>'.
    [Arguments]                                                                              ${card}    ${slot_n}
    Expand Hardware Tree
    ${empty_slot}=                                                                           Get IO Relay Locator    cage_slot_row    n=${slot_n}    name={Empty CEN-CI3-3 Expansion Slot}
    Wait Until Element Is Visible                                                            ${empty_slot}    timeout=10s
    Safe Click Element                                                                       ${empty_slot}
    ${item_xpath}=                                                                           Get Library Device XPath    ${card}    Crestron
    Safe Double Click Element                                                                ${item_xpath}
    ${card_slot}=                                                                            Get IO Relay Locator    cage_slot_row    n=${slot_n}    name=${card}
    Wait Until Keyword Succeeds                                                              10s    1s    Run Keywords    Expand Hardware Tree    AND
    ...                                                                                      Page Should Contain Element    ${card_slot}

# ----------------------------------------------------------------------------------------------------------------------
# Drag border (hover without drop) - Resources/Utils/draghover.js
# ----------------------------------------------------------------------------------------------------------------------
Start Drag Over Target
    [Documentation]                                                                          Starts a simulated drag of ``source_xpath`` and stops over ``target_xpath`` without dropping
    ...                                                                                      (dragstart + dragenter + dragover). Finish it with "Drop Dragged Item" or "Cancel Drag".
    [Arguments]                                                                              ${source_xpath}    ${target_xpath}
    Wait Until Page Contains Element                                                         ${target_xpath}    timeout=10s
    ${js}=                                                                                   Get File    ${IO_RELAY_DRAGHOVER_JS}
    ${ok}=                                                                                   Execute Javascript    ${js}; return DragHoverStart(arguments[0], arguments[1]);
    ...                                                                                      ARGUMENTS    ${source_xpath}    ${target_xpath}
    Should Be True                                                                           ${ok}    Drag could not start. Source='${source_xpath}', Target='${target_xpath}'.

Start Drag Of IO Relay Device Over Target
    [Documentation]                                                                          Starts a simulated drag of the Relay/IO library ``device`` and stops over ``target_xpath``.
    [Arguments]                                                                              ${device}    ${target_xpath}    ${library}=ThirdParty
    ${item_xpath}=                                                                           Get IO Relay Library Device XPath    ${device}    ${library}
    Start Drag Over Target                                                                   ${item_xpath}    ${target_xpath}

Move Drag To Target
    [Documentation]                                                                          Moves the running simulated drag to ``target_xpath`` (dragleave on the old target, dragenter + dragover on the new one).
    [Arguments]                                                                              ${target_xpath}
    Wait Until Page Contains Element                                                         ${target_xpath}    timeout=10s
    ${js}=                                                                                   Get File    ${IO_RELAY_DRAGHOVER_JS}
    ${ok}=                                                                                   Execute Javascript    ${js}; return DragHoverMoveTo(arguments[0]);    ARGUMENTS    ${target_xpath}
    Should Be True                                                                           ${ok}    Drag could not move to '${target_xpath}'.

Get Target Border
    [Documentation]                                                                          Returns the drop border class of ``target_xpath`` during a drag: ``can-drop``, ``cant-drop`` or ``none``.
    ...                                                                                      The class is set asynchronously, so it is polled for up to ``timeout`` seconds.
    [Arguments]                                                                              ${target_xpath}    ${timeout}=2
    ${can}=                                                                                  Get IO Relay Locator    drop_target_with_state    target=${target_xpath}    state=can-drop
    ${cant}=                                                                                 Get IO Relay Locator    drop_target_with_state    target=${target_xpath}    state=cant-drop
    ${rounds}=                                                                               Evaluate    int(float(${timeout}) * 5)
    FOR    ${_}    IN RANGE    ${rounds}
        ${n}=                                                                                Get Element Count    ${can}
        IF    ${n} > 0    RETURN    can-drop
        ${n}=                                                                                Get Element Count    ${cant}
        IF    ${n} > 0    RETURN    cant-drop
        Sleep                                                                                200ms
    END
    RETURN                                                                                   none

Target Border Should Be
    [Documentation]                                                                          Verifies the drop border of ``target_xpath`` during a drag: ``can-drop`` (green dashed), ``cant-drop``
    ...                                                                                      (red dotted) or ``none`` (no border class).
    [Arguments]                                                                              ${target_xpath}    ${state}
    ${border}=                                                                               Get Target Border    ${target_xpath}
    Should Be Equal                                                                          ${border}    ${state}    msg=Target '${target_xpath}' shows border '${border}', expected '${state}'.

Target Should Have No Border
    [Documentation]                                                                          Verifies ``target_xpath`` has neither the can-drop nor the cant-drop class during a drag.
    [Arguments]                                                                              ${target_xpath}
    Target Border Should Be                                                                  ${target_xpath}    none

Drag Hover Across Rows
    [Documentation]                                                                          Starts a simulated drag of ``source_xpath`` over the first of ``targets``, moves it over the others and
    ...                                                                                      returns the border class seen on each target (list). The drag stays active: finish with "Drop Dragged Item" or "Cancel Drag".
    [Arguments]                                                                              ${source_xpath}    @{targets}
    @{borders}=                                                                              Create List
    FOR    ${index}    ${target}    IN ENUMERATE    @{targets}
        IF    ${index} == 0
            Start Drag Over Target                                                           ${source_xpath}    ${target}
        ELSE
            Move Drag To Target                                                              ${target}
        END
        ${border}=                                                                           Get Target Border    ${target}
        Append To List                                                                       ${borders}    ${border}
    END
    Log                                                                                      Borders: ${borders}    console=yes
    RETURN                                                                                   ${borders}

Drop Dragged Item
    [Documentation]                                                                          Drops the running simulated drag on its current target (dragover + drop + dragend).
    ${js}=                                                                                   Get File    ${IO_RELAY_DRAGHOVER_JS}
    ${ok}=                                                                                   Execute Javascript    ${js}; return DragHoverDrop();
    Should Be True                                                                           ${ok}    No drag in progress to drop.
    Sleep                                                                                    1s

Cancel Drag
    [Documentation]                                                                          Ends the running simulated drag without a drop (dragleave + dragend), like releasing it outside a
    ...                                                                                      target. The Escape key has no handler in the app (B4-15).
    ${js}=                                                                                   Get File    ${IO_RELAY_DRAGHOVER_JS}
    ${ok}=                                                                                   Execute Javascript    ${js}; return DragHoverCancel();
    Should Be True                                                                           ${ok}    No drag in progress to cancel.
    Sleep                                                                                    1s

# ----------------------------------------------------------------------------------------------------------------------
# Hardware tree: rows and ports
# ----------------------------------------------------------------------------------------------------------------------
Select Tree Row
    [Documentation]                                                                          Clicks the Solution Explorer row ``row_id`` (e.g. 'Slot-05: Relays', 'Hardware: CP4N'). The selected row
    ...                                                                                      decides where a library double-click adds the device (N-3) and gives the tree focus for toolbar Undo/Redo (N-9).
    [Arguments]                                                                              ${row_id}
    ${row_xpath}=                                                                            Get IO Relay Locator    tree_row_by_id    row_id=${row_id}
    ${visible}=                                                                              Run Keyword And Return Status    Element Should Be Visible    ${row_xpath}
    IF    not ${visible}    Expand Hardware Tree
    Wait Until Element Is Visible                                                            ${row_xpath}    timeout=10s
    Scroll Element Into View                                                                 ${row_xpath}
    Safe Click Element                                                                       ${row_xpath}
    Sleep                                                                                    500ms

Tree Row Should Be Selected
    [Documentation]                                                                          Verifies the Solution Explorer row ``row_id`` is selected (k-selected).
    [Arguments]                                                                              ${row_id}
    ${selected_xpath}=                                                                       Get IO Relay Locator    selected_tree_row    row_id=${row_id}
    Wait Until Page Contains Element                                                         ${selected_xpath}    timeout=5s    error=Tree row '${row_id}' is not selected.

Select Port Row
    [Documentation]                                                                          Clicks the empty port row ``port`` (01..16) of the slot/card row ``parent`` (e.g. 'Slot-04: I/O Ports'). The
    ...                                                                                      port ids repeat in every slot/card, so the row is scoped to its parent (Select Tree Row would pick the first one).
    [Arguments]                                                                              ${parent}    ${port}
    Expand Hardware Tree
    ${port_xpath}=                                                                           Get IO Relay Locator    empty_port_row    parent=${parent}    port=${port}
    Wait Until Element Is Visible                                                            ${port_xpath}    timeout=10s    error=Port-${port} of '${parent}' is not shown as an empty port.
    Scroll Element Into View                                                                 ${port_xpath}
    Safe Click Element                                                                       ${port_xpath}
    Sleep                                                                                    500ms

Hardware Row Icon Should Be
    [Documentation]                                                                          Verifies the Solution Explorer row ``row_id`` shows the icon ``src`` (e.g. ./icons/blocked.svg).
    [Arguments]                                                                              ${row_id}    ${src}
    Expand Hardware Tree
    ${icon_xpath}=                                                                           Get IO Relay Locator    hardware_row_icon    row_id=${row_id}    src=${src}
    Wait Until Page Contains Element                                                         ${icon_xpath}    timeout=10s
    ...                                                                                      error=Hardware row '${row_id}' does not show the icon '${src}'.

Hardware Device Should Show Hardware Port Icon
    [Documentation]                                                                          Verifies the Solution Explorer row ``row_id`` (e.g. 'Port-01: (Generic) Fireplace (1 Maintained Relay)')
    ...                                                                                      shows the hardware port icon (hardware_port.svg) used by every Relay/IO device.
    [Arguments]                                                                              ${row_id}
    Hardware Row Icon Should Be                                                              ${row_id}    ${IO_RELAY_PORT_ICON}

Device Should Be On Port
    [Documentation]                                                                          Verifies ``device`` (incl. manufacturer, e.g. '(Generic) Fireplace (1 Maintained Relay)') is shown on
    ...                                                                                      port ``port`` (01..16) of the slot/card row ``parent`` (e.g. 'Slot-05: Relays', 'IP-ID-A5: CEN-IO-RY-104').
    [Arguments]                                                                              ${parent}    ${port}    ${device}
    Expand Hardware Tree
    ${device_xpath}=                                                                         Get IO Relay Locator    device_on_port    parent=${parent}    port=${port}    device=${device}
    Wait Until Page Contains Element                                                         ${device_xpath}    timeout=10s
    ...                                                                                      error=Device '${device}' is not on Port-${port} of '${parent}'.

Port Should Be Blocked
    [Documentation]                                                                          Verifies port ``port`` of ``parent`` is 'Port-<port>: BLOCKED' (second port of a 2-relay device).
    [Arguments]                                                                              ${parent}    ${port}
    Expand Hardware Tree
    ${blocked_xpath}=                                                                        Get IO Relay Locator    blocked_port_row    parent=${parent}    port=${port}
    Wait Until Page Contains Element                                                         ${blocked_xpath}    timeout=10s
    ...                                                                                      error=Port-${port} of '${parent}' is not BLOCKED.

Device Should Occupy Ports
    [Documentation]                                                                          Verifies a 2-relay ``device`` sits on ``port`` of ``parent`` and the next port is BLOCKED.
    [Arguments]                                                                              ${parent}    ${port}    ${device}
    Device Should Be On Port                                                                 ${parent}    ${port}    ${device}
    ${next}=                                                                                 Evaluate    '%02d' % (int('${port}') + 1)
    Port Should Be Blocked                                                                   ${parent}    ${next}

Port Should Be Empty
    [Documentation]                                                                          Verifies port ``port`` of ``parent`` is the empty port row 'Port-<port>: ' (no device, not BLOCKED).
    [Arguments]                                                                              ${parent}    ${port}
    Expand Hardware Tree
    ${port_xpath}=                                                                           Get IO Relay Locator    empty_port_row    parent=${parent}    port=${port}
    Wait Until Page Contains Element                                                         ${port_xpath}    timeout=10s
    ...                                                                                      error=Port-${port} of '${parent}' is not empty.

Occupied Port Count Should Be
    [Documentation]                                                                          Verifies how many ports of ``parent`` are not empty (device rows and BLOCKED rows).
    [Arguments]                                                                              ${parent}    ${expected}
    Expand Hardware Tree
    ${occupied_xpath}=                                                                       Get IO Relay Locator    occupied_ports    parent=${parent}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${occupied_xpath}    limit=${expected}

Port Count Should Be
    [Documentation]                                                                          Verifies how many port rows (empty, device and BLOCKED) ``parent`` has, e.g. 4 for CEN-IO-RY-104.
    [Arguments]                                                                              ${parent}    ${expected}
    Expand Hardware Tree
    ${ports_xpath}=                                                                          Get IO Relay Locator    port_rows    parent=${parent}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${ports_xpath}    limit=${expected}

Get Card Row Id Under Slot
    [Documentation]                                                                          Verifies the Ethernet card ``card`` (e.g. CEN-IO-RY-104) is listed under the slot row ``slot``
    ...                                                                                      (e.g. 'Slot-02: Ethernet Devices') and returns its row id (e.g. 'IP-ID-A5: CEN-IO-RY-104'; the IP-ID is dynamic).
    [Arguments]                                                                              ${slot}    ${card}
    Expand Hardware Tree
    ${card_xpath}=                                                                           Get IO Relay Locator    card_under_slot    slot=${slot}    card=${card}
    Wait Until Page Contains Element                                                         ${card_xpath}    timeout=10s    error=Card '${card}' is not listed under '${slot}'.
    ${card_id}=                                                                              Get Element Attribute    ${card_xpath}    id
    RETURN                                                                                   ${card_id}

Ethernet Device Count Should Be
    [Documentation]                                                                          Verifies how many Ethernet devices (rows 'IP-ID-xx: <name>') are under 'Slot-02: Ethernet Devices'.
    [Arguments]                                                                              ${expected}
    Expand Hardware Tree
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element
    ...                                                                                      ${CCIDE_Locators}[io_relay][ethernet_children]    limit=${expected}

Port Device Count Should Be
    [Documentation]                                                                          Verifies how many devices sit on the ports of ``parent`` (BLOCKED rows are not counted).
    [Arguments]                                                                              ${parent}    ${expected}
    Expand Hardware Tree
    ${devices_xpath}=                                                                        Get IO Relay Locator    device_ports    parent=${parent}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${devices_xpath}    limit=${expected}

Port Devices Should Show Icon
    [Documentation]                                                                          Verifies ``parent`` has ``expected`` device rows (BLOCKED rows excluded) and every one of them shows the
    ...                                                                                      icon ``src`` (default hardware_port.svg, the icon of every Relay/IO device).
    [Arguments]                                                                              ${parent}    ${expected}    ${src}=${IO_RELAY_PORT_ICON}
    Port Device Count Should Be                                                              ${parent}    ${expected}
    ${icons_xpath}=                                                                          Get IO Relay Locator    device_ports_with_icon    parent=${parent}    src=${src}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${icons_xpath}    limit=${expected}
    ...                                                                                      message=Not every device row of '${parent}' shows the icon '${src}'.

Row Should Be Incomplete
    [Documentation]                                                                          Verifies the device or module row ``row_id`` shows the Incomplete sign ('*!*').
    [Arguments]                                                                              ${row_id}
    Expand Hardware Tree
    ${xpath}=                                                                                Get IO Relay Locator    row_incomplete    row_id=${row_id}
    Wait Until Page Contains Element                                                         ${xpath}    timeout=10s    error=Row '${row_id}' is not marked Incomplete.

Row Should Not Be Incomplete
    [Documentation]                                                                          Verifies the device or module row ``row_id`` has no Incomplete sign.
    [Arguments]                                                                              ${row_id}
    Expand Hardware Tree
    ${xpath}=                                                                                Get IO Relay Locator    row_incomplete    row_id=${row_id}
    Wait Until Page Does Not Contain Element                                                 ${xpath}    timeout=10s    error=Row '${row_id}' is still marked Incomplete.

# ----------------------------------------------------------------------------------------------------------------------
# Context menu / delete
# ----------------------------------------------------------------------------------------------------------------------
Context Menu Item Should Be Enabled
    [Documentation]                                                                          Right-clicks ``row_xpath``, verifies the menu item ``item`` (id, e.g. Copy, Make Complete) is enabled and
    ...                                                                                      closes the menu with ESC.
    [Arguments]                                                                              ${row_xpath}    ${item}
    Open Context Menu for xpath                                                              ${row_xpath}
    ${item_xpath}=                                                                           Get IO Relay Locator    context_menu_item_enabled    item=${item}
    ${ok}=                                                                                   Run Keyword And Return Status    Wait Until Element Is Visible    ${item_xpath}    timeout=5s
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    Should Be True                                                                           ${ok}    Context menu item '${item}' is not enabled.

Context Menu Item Should Be Disabled
    [Documentation]                                                                          Right-clicks ``row_xpath``, verifies the menu item ``item`` is disabled and closes the menu with ESC.
    [Arguments]                                                                              ${row_xpath}    ${item}
    Open Context Menu for xpath                                                              ${row_xpath}
    ${item_xpath}=                                                                           Get IO Relay Locator    context_menu_item_disabled    item=${item}
    ${ok}=                                                                                   Run Keyword And Return Status    Wait Until Element Is Visible    ${item_xpath}    timeout=5s
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    Should Be True                                                                           ${ok}    Context menu item '${item}' is not disabled.

Click Context Menu Item
    [Documentation]                                                                          Right-clicks ``row_xpath`` and clicks the enabled menu item ``item`` (e.g. Make Complete, Delete, Paste Programming).
    [Arguments]                                                                              ${row_xpath}    ${item}
    Open Context Menu for xpath                                                              ${row_xpath}
    ${item_xpath}=                                                                           Get IO Relay Locator    context_menu_item_enabled    item=${item}
    Wait Until Element Is Visible                                                            ${item_xpath}    timeout=5s    error=Context menu item '${item}' is not enabled.
    Click Element                                                                            ${item_xpath}
    Sleep                                                                                    500ms

Open Delete Device Dialog
    [Documentation]                                                                          Selects the hardware row ``row_xpath`` and opens the "Delete Device" dialog with the DELETE key
    ...                                                                                      (``method=key``) or right-click > Delete (``method=context``). Answer it with "Answer Delete Device Dialog".
    [Arguments]                                                                              ${row_xpath}    ${method}=key
    Wait Until Element Is Visible                                                            ${row_xpath}    timeout=10s
    Scroll Element Into View                                                                 ${row_xpath}
    Safe Click Element                                                                       ${row_xpath}
    IF    '${method}' == 'key'
        SeleniumLibrary.Press Keys                                                           ${row_xpath}    DELETE
    ELSE
        Open Context Menu for xpath                                                          ${row_xpath}
        Safe Click Element                                                                   ${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]
    END
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[delete_device_dialog][title_1]    timeout=10s
    # A YES clicked right after the dialog opens can close it without deleting (B3-13).
    Sleep                                                                                    1s

Answer Delete Device Dialog
    [Documentation]                                                                          Answers the open "Delete Device" dialog with ``button`` YES or CANCEL and waits until it is closed.
    [Arguments]                                                                              ${button}=YES
    IF    '${button}' == 'YES'
        Safe Click Element                                                                   ${CCIDE_Locators}[delete_device_dialog][confirm_yes]
    ELSE
        Safe Click Element                                                                   ${CCIDE_Locators}[delete_device_dialog][cancel]
    END
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[delete_device_dialog][title_1]    timeout=10s
    Sleep                                                                                    1s

Delete Device Dialog Should List Children
    [Documentation]                                                                          Verifies the open "Delete Device" dialog asks for ``row_id`` ("Delete Device: <row_id>?") and lists
    ...                                                                                      every row id in ``children`` under "This will remove the following children devices:" (B4-13).
    [Arguments]                                                                              ${row_id}    @{children}
    ${question_xpath}=                                                                       Get IO Relay Locator    delete_device_dialog_text    row_id=${row_id}
    Wait Until Element Is Visible                                                            ${question_xpath}    timeout=5s    error=The "Delete Device" dialog does not ask for '${row_id}'.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][delete_children_text]    timeout=5s
    ...                                                                                      error=The "Delete Device" dialog does not list children devices.
    FOR    ${child}    IN    @{children}
        Dialog Should Show Text                                                              ${child}
    END

Delete Hardware Device
    [Documentation]                                                                          Deletes the hardware row ``row_xpath`` with the DELETE key (``method=key``) or right-click > Delete
    ...                                                                                      (``method=context``) and answers the "Delete Device" dialog with ``button`` YES or CANCEL.
    [Arguments]                                                                              ${row_xpath}    ${method}=key    ${button}=YES
    Open Delete Device Dialog                                                                ${row_xpath}    ${method}
    Answer Delete Device Dialog                                                              ${button}

Delete Device With Children
    [Documentation]                                                                          Deletes the hardware row ``row_id`` (e.g. 'IP-ID-A5: CEN-IO-RY-104') with right-click > Delete
    ...                                                                                      (``method=context``) or DELETE, verifies the dialog lists the ``children`` row ids, answers YES and verifies the row is
    ...                                                                                      gone (retries once, B3-13).
    [Arguments]                                                                              ${row_id}    @{children}    ${method}=context
    Expand Hardware Tree
    ${row_xpath}=                                                                            Get IO Relay Locator    tree_row_by_id    row_id=${row_id}
    Open Delete Device Dialog                                                                ${row_xpath}    ${method}
    Delete Device Dialog Should List Children                                                ${row_id}    @{children}
    Answer Delete Device Dialog                                                              YES
    ${gone}=                                                                                 Run Keyword And Return Status    Wait Until Page Does Not Contain Element    ${row_xpath}    timeout=3s
    IF    not ${gone}
        Log                                                                                  '${row_id}' still listed after YES - deleting again (B3-13).    WARN
        Delete Hardware Device                                                               ${row_xpath}    ${method}    YES
    END
    Wait Until Page Does Not Contain Element                                                 ${row_xpath}    timeout=10s    error=Row '${row_id}' is still listed after delete.

Delete Device On Port
    [Documentation]                                                                          Deletes ``device`` from port ``port`` of ``parent`` (see "Delete Hardware Device"). With YES it
    ...                                                                                      verifies the device row is gone and retries once (B3-13: YES sometimes closes the dialog without deleting).
    [Arguments]                                                                              ${parent}    ${port}    ${device}    ${method}=key    ${button}=YES
    Expand Hardware Tree
    ${device_xpath}=                                                                         Get IO Relay Locator    device_on_port    parent=${parent}    port=${port}    device=${device}
    Delete Hardware Device                                                                   ${device_xpath}    ${method}    ${button}
    IF    '${button}' == 'YES'
        ${gone}=                                                                             Run Keyword And Return Status    Wait Until Page Does Not Contain Element    ${device_xpath}    timeout=3s
        IF    not ${gone}
            Log                                                                              Device still on Port-${port} after YES - deleting again (B3-13).    WARN
            Delete Hardware Device                                                           ${device_xpath}    ${method}    ${button}
        END
        Wait Until Page Does Not Contain Element                                             ${device_xpath}    timeout=10s
        ...                                                                                  error=Device '${device}' is still on Port-${port} of '${parent}' after delete.
    END

Open Delete Symbol Dialog
    [Documentation]                                                                          Selects the module row ``module`` (full id, e.g. 'S-1 : Generic Relay Control (x1) (cm)'), presses
    ...                                                                                      DELETE and verifies the "Delete Symbol: <module>?" dialog opens (B4-14).
    [Arguments]                                                                              ${module}
    Expand Hardware Tree
    ${row_xpath}=                                                                            Get IO Relay Locator    programming_module_row    module=${module}
    Wait Until Element Is Visible                                                            ${row_xpath}    timeout=10s
    Scroll Element Into View                                                                 ${row_xpath}
    Safe Click Element                                                                       ${row_xpath}
    SeleniumLibrary.Press Keys                                                               ${row_xpath}    DELETE
    ${text_xpath}=                                                                           Get IO Relay Locator    delete_symbol_dialog_text    module=${module}
    Wait Until Element Is Visible                                                            ${text_xpath}    timeout=10s    error=The "Delete Symbol" dialog did not open for '${module}'.

Confirm Delete Symbol Dialog
    [Documentation]                                                                          Clicks YES in the open "Delete Symbol" dialog of ``module`` and verifies the module row is gone.
    [Arguments]                                                                              ${module}
    ${row_xpath}=                                                                            Get IO Relay Locator    programming_module_row    module=${module}
    ${text_xpath}=                                                                           Get IO Relay Locator    delete_symbol_dialog_text    module=${module}
    # A YES clicked right after the dialog opens can close it without deleting (B3-13).
    Sleep                                                                                    1s
    Safe Click Element                                                                       ${CCIDE_Locators}[io_relay][dialog_yes_button]
    Wait Until Element Is Not Visible                                                        ${text_xpath}    timeout=10s
    Wait Until Page Does Not Contain Element                                                 ${row_xpath}    timeout=10s    error=Module '${module}' was not deleted.

Delete Programming Module
    [Documentation]                                                                          Selects the module row ``module`` (full id, e.g. 'S-1 : Generic Relay Control (x1) (cm)'), presses
    ...                                                                                      DELETE, answers "Delete Symbol" with YES and verifies the row is gone.
    [Arguments]                                                                              ${module}
    Open Delete Symbol Dialog                                                                ${module}
    Confirm Delete Symbol Dialog                                                             ${module}

# ----------------------------------------------------------------------------------------------------------------------
# Toasts (they stay until closed and survive File > New Solution - close them with "Close All Notifications" from Cut.robot)
# ----------------------------------------------------------------------------------------------------------------------
Toast Should Be Shown
    [Documentation]                                                                          Verifies a toast containing ``text`` is shown and closes it (``close=${False}`` keeps it).
    [Arguments]                                                                              ${text}    ${close}=${True}
    ${toast_xpath}=                                                                          Get IO Relay Locator    toast_with_text    text=${text}
    ${shown}=                                                                                Run Keyword And Return Status    Wait Until Element Is Visible    ${toast_xpath}    timeout=10s
    IF    not ${shown}
        @{texts}=                                                                            Get Visible Toast Texts
        Fail                                                                                 No toast with text '${text}' was shown. Visible toasts: ${texts}
    END
    IF    ${close}
        ${close_xpath}=                                                                      Custom Dynamically Change the XPath    ${CCIDE_Locators}[signals][notification_cancel]
        ...                                                                                  replacing_value={type}    new_value=${text}
        ${has_close}=                                                                        Run Keyword And Return Status    Element Should Be Visible    ${close_xpath}
        IF    ${has_close}    Click Element    ${close_xpath}
    END

Get Visible Toast Texts
    [Documentation]                                                                          Returns the texts of all toasts (k-notification) shown now, e.g. for a failure message.
    @{elements}=                                                                             Get WebElements    ${CCIDE_Locators}[io_relay][any_toast]
    @{texts}=                                                                                Create List
    FOR    ${element}    IN    @{elements}
        ${text}=                                                                             Get Text    ${element}
        # Hidden (closing) toasts have no visible text.
        IF    $text.strip()    Append To List    ${texts}    ${text}
    END
    RETURN                                                                                   ${texts}

No Slot Toast Should Be Shown
    [Documentation]                                                                          Verifies the toast shown when no free relay port is left (default text of the app:
    ...                                                                                      "Unable to add Relay, no available addresses under Relays") and closes it.
    [Arguments]                                                                              ${text}=${IO_RELAY_NO_SLOT_TEXT}
    Toast Should Be Shown                                                                    ${text}

Toast Should Not Be Shown
    [Documentation]                                                                          Waits ``wait`` and verifies no toast is shown (``text`` empty) or none containing ``text``.
    [Arguments]                                                                              ${text}=${EMPTY}    ${wait}=2s
    Sleep                                                                                    ${wait}
    IF    '${text}' == '${EMPTY}'
        @{texts}=                                                                            Get Visible Toast Texts
        Should Be Empty                                                                      ${texts}    msg=An unexpected toast is shown: ${texts}
    ELSE
        ${toast_xpath}=                                                                      Get IO Relay Locator    toast_with_text    text=${text}
        Page Should Not Contain Element                                                      ${toast_xpath}    message=An unexpected toast '${text}' is shown.
    END

# ----------------------------------------------------------------------------------------------------------------------
# Programming node (device modules). Module numbers S-n are not stable (B2-9) - use module names.
# ----------------------------------------------------------------------------------------------------------------------
Get Programming Module Ids
    [Documentation]                                                                          Expands the tree and returns the ids of all rows under Programming (e.g. 'S-1 : Generic Relay Control (x1) (cm)').
    Expand Hardware Tree
    @{elements}=                                                                             Get WebElements    ${CCIDE_Locators}[io_relay][programming_children]
    @{ids}=                                                                                  Create List
    FOR    ${element}    IN    @{elements}
        ${id}=                                                                               Get Element Attribute    ${element}    id
        Append To List                                                                       ${ids}    ${id}
    END
    RETURN                                                                                   ${ids}

Get Programming Module Id
    [Documentation]                                                                          Returns the full row id ('S-n : <module>') of the ``index``-th (0-based) module named ``module``.
    [Arguments]                                                                              ${module}    ${index}=0
    Expand Hardware Tree
    ${xpath}=                                                                                Get IO Relay Locator    programming_module_by_name    module=${module}
    Wait Until Page Contains Element                                                         ${xpath}    timeout=10s    error=No module '${module}' under Programming.
    @{elements}=                                                                             Get WebElements    ${xpath}
    ${id}=                                                                                   Get Element Attribute    ${elements}[${index}]    id
    RETURN                                                                                   ${id}

Programming Module Count Should Be
    [Documentation]                                                                          Verifies the number of rows (device modules) under the Programming node (expands it first).
    [Arguments]                                                                              ${expected}
    Expand Hardware Tree
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element
    ...                                                                                      ${CCIDE_Locators}[io_relay][programming_children]    limit=${expected}

Module Count By Name Should Be
    [Documentation]                                                                          Verifies how many modules named ``module`` (without 'S-n : ') are under Programming.
    [Arguments]                                                                              ${module}    ${expected}
    Expand Hardware Tree
    ${xpath}=                                                                                Get IO Relay Locator    programming_module_by_name    module=${module}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${xpath}    limit=${expected}

Module Numbers Should Be Unique
    [Documentation]                                                                          Verifies no two Programming rows share the same 'S-n' number (B4-16).
    @{ids}=                                                                                  Get Programming Module Ids
    @{numbers}=                                                                              Evaluate    [i.split(' : ', 1)[0] for i in $ids]
    ${unique}=                                                                               Evaluate    len(set($numbers)) == len($numbers)
    Should Be True                                                                           ${unique}    msg=Duplicate module numbers under Programming: ${ids}

Programming Modules Should Be Complete
    [Documentation]                                                                          Verifies no row under the Programming node shows the Incomplete sign ('*!*').
    Expand Hardware Tree
    ${count}=                                                                                Get Element Count    ${CCIDE_Locators}[io_relay][programming_incomplete_modules]
    IF    ${count} > 0
        @{ids}=                                                                              Get Programming Module Ids
        Fail                                                                                 ${count} module(s) under Programming show the Incomplete sign: ${ids}
    END

Programming Incomplete Module Count Should Be
    [Documentation]                                                                          Verifies exactly ``expected`` rows under the Programming node show the Incomplete sign ('*!*')
    ...                                                                                      (new relay/IO modules are incomplete until Make Complete - by design, user decision 7 Dec).
    [Arguments]                                                                              ${expected}
    Expand Hardware Tree
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element
    ...                                                                                      ${CCIDE_Locators}[io_relay][programming_incomplete_modules]    limit=${expected}
    ...                                                                                      message=Expected ${expected} module(s) under Programming with the Incomplete sign.

Make All Modules Complete
    [Documentation]                                                                          Right-click > Make Complete on every Programming row that shows the Incomplete sign (the build fails on
    ...                                                                                      incomplete symbols, N-11). Rows whose Make Complete is disabled (already complete, B3-18) are skipped.
    Expand Hardware Tree
    @{ids}=                                                                                  Get Programming Module Ids
    FOR    ${id}    IN    @{ids}
        ${incomplete_xpath}=                                                                 Get IO Relay Locator    row_incomplete    row_id=${id}
        ${incomplete}=                                                                       Run Keyword And Return Status    Page Should Contain Element    ${incomplete_xpath}
        IF    not ${incomplete}    CONTINUE
        ${row_xpath}=                                                                        Get IO Relay Locator    programming_module_row    module=${id}
        # A row at the bottom edge of the tree pane sits under the pane's horizontal scrollbar and the right-click misses
        # it (853_13, 9 modules): centre the row first.
        ${row}=                                                                              Get WebElement    ${row_xpath}
        Execute Javascript                                                                   arguments[0].scrollIntoView({block:'center'});    ARGUMENTS    ${row}
        Open Context Menu for xpath                                                          ${row_xpath}
        ${item_xpath}=                                                                       Get IO Relay Locator    context_menu_item_enabled    item=Make Complete
        ${enabled}=                                                                          Run Keyword And Return Status    Wait Until Element Is Visible    ${item_xpath}    timeout=3s
        IF    ${enabled}
            Click Element                                                                    ${item_xpath}
            Wait Until Page Does Not Contain Element                                         ${incomplete_xpath}    timeout=10s
            ...                                                                              error=Module '${id}' is still incomplete after Make Complete.
        ELSE
            SeleniumLibrary.Press Keys                                                       ${None}    ESCAPE
        END
    END

Make Device Complete
    [Documentation]                                                                          Right-click > Make Complete on the device on ``port`` of ``parent`` when it shows the Incomplete sign
    ...                                                                                      (needed when its module is not listed under Programming, e.g. after Undo of a card delete, B4-13). The row is
    ...                                                                                      selected first: Make Complete is enabled on a selected relay device row (B2-10).
    [Arguments]                                                                              ${parent}    ${port}    ${device}
    Expand Hardware Tree
    ${incomplete_xpath}=                                                                     Get IO Relay Locator    row_incomplete    row_id=Port-${port}: ${device}
    ${incomplete}=                                                                           Run Keyword And Return Status    Page Should Contain Element    ${incomplete_xpath}
    IF    not ${incomplete}    RETURN
    ${device_xpath}=                                                                         Get IO Relay Locator    device_on_port    parent=${parent}    port=${port}    device=${device}
    Wait Until Element Is Visible                                                            ${device_xpath}    timeout=10s
    ${row}=                                                                                  Get WebElement    ${device_xpath}
    Execute Javascript                                                                       arguments[0].scrollIntoView({block:'center'});    ARGUMENTS    ${row}
    Safe Click Element                                                                       ${device_xpath}
    Click Context Menu Item                                                                  ${device_xpath}    Make Complete
    Wait Until Page Does Not Contain Element                                                 ${incomplete_xpath}    timeout=10s
    ...                                                                                      error=Device '${device}' on Port-${port} is still incomplete after Make Complete.

# ----------------------------------------------------------------------------------------------------------------------
# Slot / card / module symbols in the detail view
# ----------------------------------------------------------------------------------------------------------------------
Open Slot Symbol Detail View
    [Documentation]                                                                          Closes open symbol panes (a newer pane covers an older one and card symbols share one title), then
    ...                                                                                      double-clicks the tree row ``row_id`` (slot/card e.g. 'Slot-05: Relays', a device row - opens its module - or a
    ...                                                                                      module row 'S-n : …') and waits for the symbol ``symbol_title`` (e.g. 'Relays', 'Generic Relay Control (x1) (cm)').
    ...                                                                                      Does not press Ctrl+Shift+H, because that auto-programs the empty joins.
    [Arguments]                                                                              ${row_id}    ${symbol_title}
    ${close_all_enabled}=                                                                    Run Keyword And Return Status
    ...                                                                                      Element Should Be Enabled    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    IF    ${close_all_enabled}    Close All Symbol Editors
    ${row_xpath}=                                                                            Get IO Relay Locator    tree_row_by_id    row_id=${row_id}
    ${row_visible}=                                                                          Run Keyword And Return Status    Element Should Be Visible    ${row_xpath}
    IF    not ${row_visible}    Expand Hardware Tree
    ${inner_xpath}=                                                                          Get IO Relay Locator    row_drop_target    row_id=${row_id}
    ${has_inner}=                                                                            Run Keyword And Return Status    Page Should Contain Element    ${inner_xpath}
    IF    ${has_inner}
        ${row_xpath}=                                                                        Set Variable    ${inner_xpath}
    END
    ${title_xpath}=                                                                          Get IO Relay Locator    symbol_title    symbol=${symbol_title}
    # A row at the bottom edge of the tree pane can sit under the pane scrollbar: the double-click then misses the row
    # (seen after undo/redo, 853_05). Centre the row first and double-click once more when the symbol does not open.
    FOR    ${attempt}    IN RANGE    2
        ${row}=                                                                              Get WebElement    ${row_xpath}
        Execute Javascript                                                                   arguments[0].scrollIntoView({block:'center'});    ARGUMENTS    ${row}
        Safe Double Click Element                                                            ${row_xpath}
        ${opened}=                                                                           Run Keyword And Return Status    Wait Until Element Is Visible    ${title_xpath}    timeout=5s
        IF    ${opened}    BREAK
        Log                                                                                  Symbol '${symbol_title}' not open after double-clicking '${row_id}' (attempt ${attempt + 1}).    WARN
    END
    Wait Until Element Is Visible                                                            ${title_xpath}    timeout=5s
    ...                                                                                      error=Symbol '${symbol_title}' did not open after double-clicking '${row_id}'.

Open Device Module
    [Documentation]                                                                          Double-clicks the device on ``port`` of ``parent`` and waits for its module symbol ``module_title``
    ...                                                                                      (module name without 'S-n : ').
    [Arguments]                                                                              ${parent}    ${port}    ${device}    ${module_title}
    Open Slot Symbol Detail View                                                             Port-${port}: ${device}    ${module_title}

Scroll Symbol Until Join Rendered
    [Documentation]                                                                          The I/O Ports symbol is virtualised: scrolls the symbol ``symbol`` down step by step until join ``join``
    ...                                                                                      is in the DOM.
    [Arguments]                                                                              ${symbol}    ${join}
    ${join_xpath}=                                                                           Get IO Relay Locator    symbol_join    symbol=${symbol}    join=${join}
    ${container}=                                                                            Get IO Relay Locator    symbol_container    symbol=${symbol}
    Wait Until Page Contains Element                                                         ${container}    timeout=10s
    ${element}=                                                                              Get WebElement    ${container}
    Execute Javascript                                                                       arguments[0].scrollTop = 0;    ARGUMENTS    ${element}
    FOR    ${_}    IN RANGE    40
        ${count}=                                                                            Get Element Count    ${join_xpath}
        IF    ${count} > 0    RETURN
        Execute Javascript                                                                   arguments[0].scrollTop = arguments[0].scrollTop + 120;    ARGUMENTS    ${element}
        Sleep                                                                                250ms
    END
    Fail                                                                                     Join ${join} of '${symbol}' was not rendered after scrolling the symbol.

Get Join Signal Text
    [Documentation]                                                                          Returns the signal name on join ``join`` (e.g. A1, A1_F, i1, Relay_State) of the open symbol ``symbol``.
    [Arguments]                                                                              ${symbol}    ${join}
    ${join_xpath}=                                                                           Get IO Relay Locator    symbol_join    symbol=${symbol}    join=${join}
    ${count}=                                                                                Get Element Count    ${join_xpath}
    IF    ${count} == 0    Scroll Symbol Until Join Rendered    ${symbol}    ${join}
    Wait Until Page Contains Element                                                         ${join_xpath}    timeout=10s
    ${text}=                                                                                 Get Text    ${join_xpath}
    ${text}=                                                                                 Strip String    ${text}
    RETURN                                                                                   ${text}

Join Signal Should Match
    [Documentation]                                                                          Internal check used by "Join Should Show Signal".
    [Arguments]                                                                              ${symbol}    ${join}    ${expected}    ${match}
    ${text}=                                                                                 Get Join Signal Text    ${symbol}    ${join}
    IF    '${match}' == 'starts'
        Should Start With                                                                    ${text}    ${expected}    msg=Join ${join} shows '${text}', expected it to start with '${expected}'.
    ELSE IF    '${match}' == 'ends'
        Should End With                                                                      ${text}    ${expected}    msg=Join ${join} shows '${text}', expected it to end with '${expected}'.
    ELSE IF    '${match}' == 'contains'
        Should Contain                                                                       ${text}    ${expected}    msg=Join ${join} shows '${text}', expected it to contain '${expected}'.
    ELSE
        Should Be Equal                                                                      ${text}    ${expected}    msg=Join ${join} shows '${text}', expected '${expected}'.
    END

Join Should Show Signal
    [Documentation]                                                                          Verifies the signal on join ``join`` of symbol ``symbol``; ``match`` = equals | starts | ends | contains.
    ...                                                                                      Returns the signal text.
    [Arguments]                                                                              ${symbol}    ${join}    ${expected}    ${match}=equals
    Wait Until Keyword Succeeds                                                              10s    1s    Join Signal Should Match    ${symbol}    ${join}    ${expected}    ${match}
    ${text}=                                                                                 Get Join Signal Text    ${symbol}    ${join}
    RETURN                                                                                   ${text}

Join Should Not Show Signal
    [Documentation]                                                                          Verifies join ``join`` of symbol ``symbol`` does not show the signal ``unexpected``.
    [Arguments]                                                                              ${symbol}    ${join}    ${unexpected}
    ${text}=                                                                                 Get Join Signal Text    ${symbol}    ${join}
    Should Not Be Equal                                                                      ${text}    ${unexpected}
    ...                                                                                      msg=Join ${join} of '${symbol}' shows '${unexpected}', expected another signal.

Join Should Be Empty
    [Documentation]                                                                          Verifies join ``join`` of symbol ``symbol`` has no signal.
    [Arguments]                                                                              ${symbol}    ${join}
    Join Should Show Signal                                                                  ${symbol}    ${join}    ${EMPTY}

Join Should Show Error Cell
    [Documentation]                                                                          Verifies join ``join`` of symbol ``symbol`` is shown as an error cell (orphan/undriven signal, red).
    [Arguments]                                                                              ${symbol}    ${join}
    Get Join Signal Text                                                                     ${symbol}    ${join}
    ${xpath}=                                                                                Get IO Relay Locator    join_error_cell    symbol=${symbol}    join=${join}
    Wait Until Page Contains Element                                                         ${xpath}    timeout=5s    error=Join ${join} of '${symbol}' is not an error cell.

Symbol Should Have No Signals
    [Documentation]                                                                          Verifies no join of the open symbol ``symbol`` has a signal. ``scroll=${True}`` for virtualised symbols
    ...                                                                                      (I/O Ports): the symbol is scrolled from top to bottom and every rendered part is checked.
    [Arguments]                                                                              ${symbol}    ${scroll}=${False}
    ${programmed_xpath}=                                                                     Get IO Relay Locator    symbol_programmed_joins    symbol=${symbol}
    IF    not ${scroll}
        Page Should Not Contain Element                                                      ${programmed_xpath}    message=Symbol '${symbol}' still has signals.
        RETURN
    END
    ${container}=                                                                            Get IO Relay Locator    symbol_container    symbol=${symbol}
    Wait Until Page Contains Element                                                         ${container}    timeout=10s
    ${element}=                                                                              Get WebElement    ${container}
    Execute Javascript                                                                       arguments[0].scrollTop = 0;    ARGUMENTS    ${element}
    FOR    ${_}    IN RANGE    60
        Sleep                                                                                250ms
        Page Should Not Contain Element                                                      ${programmed_xpath}    message=Symbol '${symbol}' has signals.
        ${moved}=                                                                            Execute Javascript
        ...                                                                                  var e = arguments[0]; var t = e.scrollTop; e.scrollTop = t + 120; return e.scrollTop > t;
        ...                                                                                  ARGUMENTS    ${element}
        IF    not ${moved}    BREAK
    END

Get Symbol Signals
    [Documentation]                                                                          Returns a dictionary join -> signal (e.g. A1 -> Lamp__A1) of all rendered joins of ``symbol`` that hold a signal.
    [Arguments]                                                                              ${symbol}
    ${xpath}=                                                                                Get IO Relay Locator    symbol_programmed_joins    symbol=${symbol}
    @{elements}=                                                                             Get WebElements    ${xpath}
    &{signals}=                                                                              Create Dictionary
    FOR    ${element}    IN    @{elements}
        ${ride_id}=                                                                          Get Element Attribute    ${element}    data-rideid
        ${join}=                                                                             Evaluate    $ride_id.replace('signal_', '', 1)
        ${text}=                                                                             Get Text    ${element}
        ${text}=                                                                             Strip String    ${text}
        Set To Dictionary                                                                    ${signals}    ${join}    ${text}
    END
    Log                                                                                      ${signals}    console=yes
    RETURN                                                                                   ${signals}

Symbol Signals Should Start With
    [Documentation]                                                                          Verifies the open symbol ``symbol`` holds at least one signal and every signal starts with ``prefix``.
    ...                                                                                      Returns the signals (join -> signal).
    [Arguments]                                                                              ${symbol}    ${prefix}
    &{signals}=                                                                              Get Symbol Signals    ${symbol}
    Should Not Be Empty                                                                      ${signals}    msg=Symbol '${symbol}' holds no signal.
    FOR    ${join}    ${signal}    IN    &{signals}
        Should Start With                                                                    ${signal}    ${prefix}
        ...                                                                                  msg=Join ${join} of '${symbol}' shows '${signal}', expected it to start with '${prefix}'.
    END
    RETURN                                                                                   ${signals}

Programmed Input Join Count Should Be
    [Documentation]                                                                          Verifies how many relay input joins (A1..An, outputs excluded) of ``symbol`` hold a signal.
    [Arguments]                                                                              ${symbol}    ${expected}
    ${xpath}=                                                                                Get IO Relay Locator    symbol_programmed_input_joins    symbol=${symbol}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${xpath}    limit=${expected}

Symbol Input Join Count Should Be
    [Documentation]                                                                          Verifies how many relay input joins (A1..An, outputs excluded, with or without a signal) the open
    ...                                                                                      symbol ``symbol`` shows (Relays 8, CEN-IO-RY-104 4).
    [Arguments]                                                                              ${symbol}    ${expected}
    ${xpath}=                                                                                Get IO Relay Locator    symbol_input_joins    symbol=${symbol}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${xpath}    limit=${expected}

Signal Join Count Should Be
    [Documentation]                                                                          Verifies how many joins of the open symbol ``symbol`` show exactly the signal ``signal``.
    [Arguments]                                                                              ${symbol}    ${signal}    ${expected}=1
    ${xpath}=                                                                                Get IO Relay Locator    symbol_joins_with_signal    symbol=${symbol}    signal=${signal}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${xpath}    limit=${expected}
    ...                                                                                      message=Signal '${signal}' is not on exactly ${expected} join(s) of '${symbol}'.

Select Join
    [Documentation]                                                                          Clicks join ``join`` of symbol ``symbol`` and verifies it is selected.
    [Arguments]                                                                              ${symbol}    ${join}
    ${join_xpath}=                                                                           Get IO Relay Locator    symbol_join    symbol=${symbol}    join=${join}
    Wait Until Element Is Visible                                                            ${join_xpath}    timeout=10s
    Scroll Element Into View                                                                 ${join_xpath}
    Safe Click Element                                                                       ${join_xpath}
    ${selected_xpath}=                                                                       Get IO Relay Locator    symbol_join_selected    symbol=${symbol}    join=${join}
    Wait Until Page Contains Element                                                         ${selected_xpath}    timeout=5s    error=Join ${join} of '${symbol}' is not selected.

Selected Joins Should Be
    [Documentation]                                                                          Verifies exactly the joins ``joins`` of symbol ``symbol`` are selected (highlighted).
    [Arguments]                                                                              ${symbol}    @{joins}
    FOR    ${join}    IN    @{joins}
        ${selected_xpath}=                                                                   Get IO Relay Locator    symbol_join_selected    symbol=${symbol}    join=${join}
        Wait Until Page Contains Element                                                     ${selected_xpath}    timeout=5s    error=Join ${join} of '${symbol}' is not selected.
    END
    ${all_selected_xpath}=                                                                   Get IO Relay Locator    symbol_selected_joins    symbol=${symbol}
    ${count}=                                                                                Get Element Count    ${all_selected_xpath}
    ${expected}=                                                                             Get Length    ${joins}
    Should Be Equal As Integers                                                              ${count}    ${expected}    msg=Expected only joins ${joins} of '${symbol}' to be selected, found ${count} selected.

Reselect Joins
    [Documentation]                                                                          Selects the consecutive joins ``joins`` again (click the first + Shift+Down). Needed after every Edit-menu
    ...                                                                                      action, because the app then moves the focus to the tree and disables the Edit items (B4-4).
    [Arguments]                                                                              ${symbol}    @{joins}
    Select Join                                                                              ${symbol}    ${joins}[0]
    ${extra}=                                                                                Evaluate    len($joins) - 1
    IF    ${extra} > 0    Extend Selection Down    count=${extra}
    Selected Joins Should Be                                                                 ${symbol}    @{joins}

Type Signal On Join
    [Documentation]                                                                          Types ``signal`` on join ``join`` of symbol ``symbol``, commits it with ENTER and verifies it.
    [Arguments]                                                                              ${symbol}    ${join}    ${signal}
    ${join_xpath}=                                                                           Get IO Relay Locator    symbol_join    symbol=${symbol}    join=${join}
    Wait Until Element Is Visible                                                            ${join_xpath}    timeout=10s
    Scroll Element Into View                                                                 ${join_xpath}
    Safe Click Element                                                                       ${join_xpath}
    Wait Until Keyword Succeeds                                                              3x    1s    Clear And Type Signal Name    ${join_xpath}    ${signal}
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Join Should Show Signal                                                                  ${symbol}    ${join}    ${signal}

# ----------------------------------------------------------------------------------------------------------------------
# Signal name editing: prefix/suffix keys, prompts, auto increment/decrement
# ----------------------------------------------------------------------------------------------------------------------
Apply Signal Suffix Key
    [Documentation]                                                                          Presses Alt+``slot`` (Option+``slot`` on macOS) to add the suffix from Options slot 1..5 to the selected signal.
    [Arguments]                                                                              ${slot}
    SeleniumLibrary.Press Keys                                                               ${None}    ALT+${slot}
    Sleep                                                                                    1s

Apply Signal Prefix Key
    [Documentation]                                                                          Presses Alt+Shift+``slot`` (Option+Shift+``slot`` on macOS) to add the prefix from Options slot 1..5 to the selected signal.
    [Arguments]                                                                              ${slot}
    SeleniumLibrary.Press Keys                                                               ${None}    ALT+SHIFT+${slot}
    Sleep                                                                                    1s

Add Signal Suffix With Prompt
    [Documentation]                                                                          Adds ``suffix`` to the selected signal with Edit > "Add Suffix with Prompt ⌥6" and the "Enter new signal
    ...                                                                                      suffix" dialog (the Alt+6 key opens no prompt on 2.7552.39, B4-2).
    [Arguments]                                                                              ${suffix}
    Open Suffix Dialog Via Menu
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][suffix_dialog][suffix_title]    timeout=10s
    Input Text                                                                               ${CCIDE_Locators}[signals][right_click][rename_container][input]    ${suffix}
    Safe Click Element                                                                       ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[signals][suffix_dialog][suffix_title]    timeout=10s
    Sleep                                                                                    1s

Add Signal Prefix With Prompt
    [Documentation]                                                                          Adds ``prefix`` to the selected signal with Edit > "Add Prefix with Prompt ⌥Shift+6" and the "Enter new
    ...                                                                                      signal prefix" dialog (the Alt+Shift+6 key opens no prompt on 2.7552.39, B4-2).
    [Arguments]                                                                              ${prefix}
    Open Prefix Dialog Via Menu
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][prefix_dialog][prefix_title]    timeout=10s
    Input Text                                                                               ${CCIDE_Locators}[signals][right_click][rename_container][input]    ${prefix}
    Safe Click Element                                                                       ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[signals][prefix_dialog][prefix_title]    timeout=10s
    Sleep                                                                                    1s

Auto Increment Or Decrement Via Edit Menu
    [Documentation]                                                                          Runs Edit > Auto Increment/Decrement First/Last on the selected join(s); ``action`` = inc_last (F4),
    ...                                                                                      inc_first (Shift+F4), dec_last (⌘F11) or dec_first (Shift+F11). The menu is used because the F-keys sent by the
    ...                                                                                      test tools have no effect. Afterwards the app moves the focus to the tree: use "Reselect Joins" before the next action.
    [Arguments]                                                                              ${action}
    &{menu_items}=                                                                           Create Dictionary    inc_last=auto_incr_last    inc_first=auto_incr_first
    ...                                                                                      dec_last=auto_decr_last    dec_first=auto_decr_first
    ${item_xpath}=                                                                           Set Variable    ${CCIDE_Locators}[menu][Edit][${menu_items}[${action}]]
    ${disabled_xpath}=                                                                       Set Variable    ${CCIDE_Locators}[menu][Edit][${menu_items}[${action}]_disabled]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][Edit][edit_link]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            ${item_xpath}    timeout=5s
    ${disabled}=                                                                             Run Keyword And Return Status    Page Should Contain Element    ${disabled_xpath}
    IF    ${disabled}
        SeleniumLibrary.Press Keys                                                           ${None}    ESCAPE
        Fail                                                                                 Edit > ${menu_items}[${action}] is disabled (no join selected?).
    END
    Click Element                                                                            ${item_xpath}
    Sleep                                                                                    1s

# ----------------------------------------------------------------------------------------------------------------------
# Tools > Options > Programming Plugin > Program Editing > Prefix/Suffix Setup (a user setting kept across solutions)
# ----------------------------------------------------------------------------------------------------------------------
Open Prefix Suffix Options
    [Documentation]                                                                          Opens Tools > Options and the Programming Plugin > Program Editing page with the Prefix/Suffix Setup.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][Tools][tools_link]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[menu][Tools][tools_link]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][Tools][options]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[menu][Tools][options]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][options_program_editing]    timeout=10s
    Safe Click Element                                                                       ${CCIDE_Locators}[io_relay][options_program_editing]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][options_prefix_suffix_panel]    timeout=10s

Set Prefix Suffix Options
    [Documentation]                                                                          Enters the 5 ``prefixes`` and 5 ``suffixes`` (lists) in the Prefix/Suffix Setup and saves the Options
    ...                                                                                      dialog. The values are a user setting that stays after the solution is closed.
    [Arguments]                                                                              ${prefixes}    ${suffixes}
    Open Prefix Suffix Options
    FOR    ${index}    IN RANGE    5
        ${slot}=                                                                             Evaluate    ${index} + 1
        ${prefix_xpath}=                                                                     Get IO Relay Locator    options_prefix_input    n=${slot}
        ${suffix_xpath}=                                                                     Get IO Relay Locator    options_suffix_input    n=${slot}
        Input Text                                                                           ${prefix_xpath}    ${prefixes}[${index}]
        Input Text                                                                           ${suffix_xpath}    ${suffixes}[${index}]
    END
    # The inputs commit on change (blur), so leave the last field before saving.
    SeleniumLibrary.Press Keys                                                               ${suffix_xpath}    TAB
    Safe Click Element                                                                       ${CCIDE_Locators}[io_relay][options_save_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[io_relay][options_dialog]    timeout=10s

Prefix Suffix Options Should Be
    [Documentation]                                                                          Re-opens the Prefix/Suffix Setup, verifies the saved ``prefixes`` and ``suffixes`` and cancels the dialog.
    [Arguments]                                                                              ${prefixes}    ${suffixes}
    Open Prefix Suffix Options
    FOR    ${index}    IN RANGE    5
        ${slot}=                                                                             Evaluate    ${index} + 1
        ${prefix_xpath}=                                                                     Get IO Relay Locator    options_prefix_input    n=${slot}
        ${suffix_xpath}=                                                                     Get IO Relay Locator    options_suffix_input    n=${slot}
        Textfield Value Should Be                                                            ${prefix_xpath}    ${prefixes}[${index}]
        Textfield Value Should Be                                                            ${suffix_xpath}    ${suffixes}[${index}]
    END
    Safe Click Element                                                                       ${CCIDE_Locators}[io_relay][options_cancel_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[io_relay][options_dialog]    timeout=10s

Clear Prefix Suffix Options
    [Documentation]                                                                          Empties all 10 Prefix/Suffix Setup values and saves (restores the user setting after a test; use it in
    ...                                                                                      the teardown before "Close All Browsers").
    @{empty}=                                                                                Create List    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}
    Set Prefix Suffix Options                                                                ${empty}    ${empty}

# ----------------------------------------------------------------------------------------------------------------------
# Toolbar: undo / redo / save, compile
# ----------------------------------------------------------------------------------------------------------------------
Undo Via Toolbar
    [Documentation]                                                                          Clicks a tree row (``focus_row_id``, default the Programming row) so the toolbar acts on the Solution
    ...                                                                                      Explorer (N-9), then clicks Undo ``times`` times (one device add = 2 undo steps, B2-8). Fails when Undo is disabled.
    ...                                                                                      The Cmd+Z / Ctrl+Z keys sent by the test tools have no effect.
    [Arguments]                                                                              ${times}=1    ${focus_row_id}=Programming
    Select Tree Row                                                                          ${focus_row_id}
    FOR    ${_}    IN RANGE    ${times}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[tool_bar][tool_bar_undo_button]    timeout=10s
        Page Should Not Contain Element                                                      ${CCIDE_Locators}[io_relay][toolbar_undo_disabled]    message=The toolbar Undo button is disabled.
        Click Element                                                                        ${CCIDE_Locators}[tool_bar][tool_bar_undo_button]
        Sleep                                                                                1s
    END

Redo Via Toolbar
    [Documentation]                                                                          Clicks a tree row (``focus_row_id``) and then the toolbar Redo button ``times`` times (one device add = 2
    ...                                                                                      redo steps, B2-8). Fails when Redo is disabled.
    [Arguments]                                                                              ${times}=1    ${focus_row_id}=Programming
    Select Tree Row                                                                          ${focus_row_id}
    FOR    ${_}    IN RANGE    ${times}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[tool_bar][tool_bar_redo_button]    timeout=10s
        Page Should Not Contain Element                                                      ${CCIDE_Locators}[io_relay][toolbar_redo_disabled]    message=The toolbar Redo button is disabled.
        Click Element                                                                        ${CCIDE_Locators}[tool_bar][tool_bar_redo_button]
        Sleep                                                                                1s
    END

Undo Until Disabled
    [Documentation]                                                                          Clicks toolbar Undo until it is disabled (max ``max_clicks``) and returns the number of clicks. A disabled
    ...                                                                                      button is re-checked after a short settle (it can be disabled for a moment while a step is applied).
    [Arguments]                                                                              ${max_clicks}=20    ${focus_row_id}=Programming
    Select Tree Row                                                                          ${focus_row_id}
    FOR    ${count}    IN RANGE    ${max_clicks}
        ${disabled}=                                                                         Undo Button Stays Disabled
        IF    ${disabled}    RETURN    ${count}
        Click Element                                                                        ${CCIDE_Locators}[tool_bar][tool_bar_undo_button]
        Sleep                                                                                1s
    END
    Fail                                                                                     Undo is still enabled after ${max_clicks} clicks.

Redo Until Disabled
    [Documentation]                                                                          Clicks toolbar Redo until it is disabled (max ``max_clicks``) and returns the number of clicks. A disabled
    ...                                                                                      button is re-checked after a short settle (it can be disabled for a moment while a step is applied).
    [Arguments]                                                                              ${max_clicks}=20    ${focus_row_id}=Programming
    Select Tree Row                                                                          ${focus_row_id}
    FOR    ${count}    IN RANGE    ${max_clicks}
        ${disabled}=                                                                         Redo Button Stays Disabled
        IF    ${disabled}    RETURN    ${count}
        Click Element                                                                        ${CCIDE_Locators}[tool_bar][tool_bar_redo_button]
        Sleep                                                                                1s
    END
    Fail                                                                                     Redo is still enabled after ${max_clicks} clicks.

Undo Button Stays Disabled
    [Documentation]                                                                          Returns True when the toolbar Undo button is disabled and still disabled after ``settle``.
    [Arguments]                                                                              ${settle}=2s
    ${disabled}=                                                                             Run Keyword And Return Status    Page Should Contain Element    ${CCIDE_Locators}[io_relay][toolbar_undo_disabled]
    IF    not ${disabled}    RETURN    ${False}
    Sleep                                                                                    ${settle}
    ${disabled}=                                                                             Run Keyword And Return Status    Page Should Contain Element    ${CCIDE_Locators}[io_relay][toolbar_undo_disabled]
    RETURN                                                                                   ${disabled}

Redo Button Stays Disabled
    [Documentation]                                                                          Returns True when the toolbar Redo button is disabled and still disabled after ``settle``.
    [Arguments]                                                                              ${settle}=2s
    ${disabled}=                                                                             Run Keyword And Return Status    Page Should Contain Element    ${CCIDE_Locators}[io_relay][toolbar_redo_disabled]
    IF    not ${disabled}    RETURN    ${False}
    Sleep                                                                                    ${settle}
    ${disabled}=                                                                             Run Keyword And Return Status    Page Should Contain Element    ${CCIDE_Locators}[io_relay][toolbar_redo_disabled]
    RETURN                                                                                   ${disabled}

Log Port Row Ids
    [Documentation]                                                                          Logs (console too) the ids of all port rows of ``parent`` - diagnostic only, no check.
    [Arguments]                                                                              ${parent}
    Expand Hardware Tree
    ${ports_xpath}=                                                                          Get IO Relay Locator    port_rows    parent=${parent}
    @{elements}=                                                                             Get WebElements    ${ports_xpath}
    @{ids}=                                                                                  Create List
    FOR    ${element}    IN    @{elements}
        ${id}=                                                                               Get Element Attribute    ${element}    id
        Append To List                                                                       ${ids}    ${id}
    END
    Log                                                                                      ${parent} ports: ${ids}    console=yes

Undo Should Be Disabled
    [Documentation]                                                                          Verifies the toolbar Undo button is disabled (nothing to undo).
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][toolbar_undo_disabled]    timeout=5s
    ...                                                                                      error=The toolbar Undo button is enabled although nothing should be undoable.

Redo Should Be Disabled
    [Documentation]                                                                          Verifies the toolbar Redo button is disabled (nothing to redo).
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[io_relay][toolbar_redo_disabled]    timeout=5s
    ...                                                                                      error=The toolbar Redo button is enabled although nothing should be redoable.

Title Should Not Show Unsaved Mark
    [Documentation]                                                                          Verifies the window title has no trailing '*' (solution saved).
    ${title}=                                                                                Get Title
    Should Not End With                                                                      ${title}    *    msg=The solution has unsaved changes: '${title}'.

Title Should Show Unsaved Mark
    [Documentation]                                                                          Verifies the window title ends with '*' (unsaved changes).
    ${title}=                                                                                Get Title
    Should End With                                                                          ${title}    *    msg=The title does not show unsaved changes: '${title}'.

Save Program Via Toolbar
    [Documentation]                                                                          Saves with the toolbar Save button (Cmd+S / Ctrl+S sent by the test tools had no effect) and waits
    ...                                                                                      until the window title loses its '*'.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[tool_bar][tool_bar_save_button]    timeout=10s
    Safe Click Element                                                                       ${CCIDE_Locators}[tool_bar][tool_bar_save_button]
    Wait Until Keyword Succeeds                                                              10s    1s    Title Should Not Show Unsaved Mark

Compile And Verify Success
    [Documentation]                                                                          Runs "Make All Modules Complete" (``make_complete``; relay/IO modules are incomplete and the build fails
    ...                                                                                      otherwise, N-11), builds the program (F12 with toolbar Build fallback, .lpz check) and verifies "Compile was
    ...                                                                                      successful" and no "Build Finished with Errors" line in the Build Output.
    [Arguments]                                                                              ${project_name}    ${make_complete}=${True}
    IF    ${make_complete}    Make All Modules Complete
    Compile Project Using Shortcut Keys                                                      ${project_name}
    Wait Until Page Contains Element                                                         ${CCIDE_Locators}[io_relay][build_success]    timeout=30s
    ...                                                                                      error=The Build Output does not show "Compile was successful".
    Page Should Not Contain Element                                                          ${CCIDE_Locators}[build_output][console_output_build_with_errors]
    ...                                                                                      message=The build finished with errors.

Build Output Should Contain
    [Documentation]                                                                          Verifies the Build Output contains ``text`` (e.g. 'WARNING (LGCMCVT102)', 'SimplModules: 1').
    [Arguments]                                                                              ${text}
    ${xpath}=                                                                                Get IO Relay Locator    build_output_text    text=${text}
    Wait Until Page Contains Element                                                         ${xpath}    timeout=30s    error=The Build Output does not contain '${text}'.

Build Output Should Show Module Count
    [Documentation]                                                                          Verifies the Build Output line 'SimplModules: <expected>' (label and value are column-aligned, so the
    ...                                                                                      whitespace between them is ignored).
    [Arguments]                                                                              ${expected}
    ${xpath}=                                                                                Get IO Relay Locator    build_output_module_count    count=${expected}
    Wait Until Page Contains Element                                                         ${xpath}    timeout=30s
    ...                                                                                      error=The Build Output does not show 'SimplModules: ${expected}'.

# ----------------------------------------------------------------------------------------------------------------------
# Close solution / exit / relaunch (853_24, B4-5)
# ----------------------------------------------------------------------------------------------------------------------
Close Solution Via File Menu
    [Documentation]                                                                          File > Close Solution for a saved solution: verifies that no "Close Solution" save prompt opens and that
    ...                                                                                      the start page is shown ("Solutions Quick Links" with the MRU row 'mru-file-<solution_name>', B4-5).
    [Arguments]                                                                              ${solution_name}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][file][file_link]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][file][file_hover][close_solution]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    ${prompt}=                                                                               Run Keyword And Return Status    Wait Until Element Is Visible
    ...                                                                                      ${CCIDE_Locators}[save_changes][save_changes_title_text]    timeout=2s
    Should Not Be True                                                                       ${prompt}    msg=File > Close Solution shows the "Save changes" prompt although the solution was saved.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[top_level][solution_quick_link_title]    timeout=15s
    ...                                                                                      error=The start page ("Solutions Quick Links") is not shown after File > Close Solution.
    Page Should Contain Element                                                              id=OpenExistingSolution
    ${mru_xpath}=                                                                            Custom Dynamically Change the XPath    ${CCIDE_Locators}[top_level][open_recent_solution_name]
    ...                                                                                      replacing_value={solution_name}    new_value=${solution_name}
    Wait Until Element Is Visible                                                            ${mru_xpath}    timeout=10s
    ...                                                                                      error=Solution '${solution_name}' is not listed in the recent solutions of the start page.
    ${title}=                                                                                Get Title
    Should Not Contain                                                                       ${title}    ${solution_name}    msg=The window title still shows the closed solution: '${title}'.

Exit CCIDE And Verify Process Terminated
    [Documentation]                                                                          Quits Crestron Construct ("Close All Browsers": WebDriver session closed, app quit) and verifies within
    ...                                                                                      ``timeout`` that no Construct process and no debug port is left and that no new crash report
    ...                                                                                      (~/Library/Logs/DiagnosticReports/Crestron Construct*.ips) was written. macOS only.
    [Arguments]                                                                              ${timeout}=15s
    ${start}=                                                                                Start Action Timer
    Close All Browsers
    Wait Until Keyword Succeeds                                                              ${timeout}    500ms    CCIDE Processes Should Be Stopped On MAC
    # ReportCrash writes the report a few seconds after a crash.
    Sleep                                                                                    3s
    ${pattern}=                                                                              Evaluate    os.path.expanduser('~/Library/Logs/DiagnosticReports/Crestron Construct*.ips')    modules=os
    @{reports}=                                                                              Evaluate    [p for p in glob.glob($pattern) if os.path.getmtime(p) >= ${start}]    modules=glob, os
    Should Be Empty                                                                          ${reports}    msg=Crestron Construct wrote crash report(s) while exiting: ${reports}

Relaunch CCIDE And Open Recent Solution
    [Documentation]                                                                          Starts Crestron Construct again ("Launch CCIDE Application"), clicks ``solution_name`` in the recent solutions
    ...                                                                                      of the start page (MRU row 'mru-file-<solution_name>') and waits for the tree row 'Hardware: <control_system>'. The
    ...                                                                                      reopened solution shows the Hardware tree collapsed and restores its tree state shortly after loading, so the tree
    ...                                                                                      is expanded after a short settle time. Returns the seconds from the click until the hardware row is shown.
    [Arguments]                                                                              ${solution_name}    ${control_system}
    Launch CCIDE Application
    ${hardware_row}=                                                                         Get IO Relay Locator    tree_row_by_id    row_id=Hardware: ${control_system}
    ${mru_xpath}=                                                                            Custom Dynamically Change the XPath    ${CCIDE_Locators}[top_level][open_recent_solution_name]
    ...                                                                                      replacing_value={solution_name}    new_value=${solution_name}
    Wait Until Element Is Visible                                                            ${mru_xpath}    timeout=15s
    ...                                                                                      error=Solution '${solution_name}' is not listed in the recent solutions of the start page.
    ${start}=                                                                                Start Action Timer
    Click Element                                                                            ${mru_xpath}
    Wait Until Element Is Visible                                                            ${hardware_row}    timeout=60s
    ...                                                                                      error=Solution '${solution_name}' did not open from the recent solutions list.
    ${elapsed}=                                                                              Evaluate    round(time.time() - ${start}, 2)    modules=time
    Log                                                                                      Solution '${solution_name}' reopened in ${elapsed} s.    console=yes
    Sleep                                                                                    3s
    Expand Hardware Tree
    RETURN                                                                                   ${elapsed}

# ----------------------------------------------------------------------------------------------------------------------
# Timed adds and prefix dialog (Excel "no lag" / "closes immediately", 853_17)
# ----------------------------------------------------------------------------------------------------------------------
Add IO Relay Device Within
    [Documentation]                                                                          Adds the Relay/IO ``device`` with a library double-click (``method=double_click``; the selected tree row
    ...                                                                                      decides the target, N-3) or a drop on ``target_xpath`` (``method=drop``), types ``prefix`` (``${None}`` = keep the default),
    ...                                                                                      clicks OK and verifies that within ``max_seconds`` from the double-click/drop ``device_on_port`` shows on port ``port`` of
    ...                                                                                      ``parent``. ``dialog=optional`` when the app may skip the prefix dialog (no empty join on the target symbol, B2-1).
    ...                                                                                      The library filter before the action is not timed. Returns the seconds.
    [Arguments]                                                                              ${device}    ${parent}    ${port}    ${device_on_port}    ${prefix}=${None}    ${dialog}=required
    ...                                                                                      ${method}=double_click    ${target_xpath}=${None}    ${max_seconds}=${IO_RELAY_MAX_ACTION_SECONDS}    ${library}=ThirdParty
    ${item_xpath}=                                                                           Get IO Relay Library Device XPath    ${device}    ${library}
    ${device_xpath}=                                                                         Get IO Relay Locator    device_on_port    parent=${parent}    port=${port}    device=${device_on_port}
    IF    '${method}' == 'drop'    Wait Until Page Contains Element    ${target_xpath}    timeout=10s
    # The prefix dialog opens 0.5-0.9 s after the action (B3-14).
    ${dialog_wait}=                                                                          Set Variable If    '${dialog}' == 'required'    10s    2s
    ${start}=                                                                                Start Action Timer
    IF    '${method}' == 'drop'
        Execute DragNDrop Or Fail                                                            ${item_xpath}    ${target_xpath}
    ELSE
        Safe Double Click Element                                                            ${item_xpath}
    END
    ${shown}=                                                                                Run Keyword And Return Status    Wait Until Element Is Visible
    ...                                                                                      ${CCIDE_Locators}[io_relay][default_prefix_dialog_ok]    timeout=${dialog_wait}
    IF    '${dialog}' == 'required' and not ${shown}
        Fail                                                                                 The "Enter Default Logic Signal Prefix" dialog did not open for '${device}'.
    END
    IF    ${shown}
        IF    $prefix is not None    Type Default Logic Prefix    ${prefix}
        # A plain click: "Safe Click Element" first waits up to 6 s for the modal overlay of the dialog to clear.
        Click Element                                                                        ${CCIDE_Locators}[io_relay][default_prefix_dialog_ok]
        Wait Until Element Is Not Visible                                                    ${CCIDE_Locators}[io_relay][default_prefix_dialog_title]    timeout=10s
    END
    Wait Until Page Contains Element                                                         ${device_xpath}    timeout=10s
    ...                                                                                      error=Device '${device_on_port}' is not on Port-${port} of '${parent}'.
    ${elapsed}=                                                                              Elapsed Should Be Within    ${start}    ${max_seconds}    action=Add '${device}' until it shows on Port-${port}
    # A dialog that opens later than the optional wait must not block the next step.
    IF    not ${shown}    Handle Default Logic Prefix Dialog If Shown    ${prefix}    timeout=1s
    Sleep                                                                                    500ms
    RETURN                                                                                   ${elapsed}

Close Default Logic Prefix Dialog Within
    [Documentation]                                                                          Clicks ``button`` (OK or CANCEL) in the open prefix dialog and verifies the dialog closes within ``max_seconds``.
    ...                                                                                      A plain click is used, see "Confirm Prefix Dialog And Device Should Appear Within". Returns the seconds.
    [Arguments]                                                                              ${button}=CANCEL    ${max_seconds}=${IO_RELAY_MAX_ACTION_SECONDS}
    IF    '${button}' == 'OK'
        ${button_xpath}=                                                                     Set Variable    ${CCIDE_Locators}[io_relay][default_prefix_dialog_ok]
    ELSE
        ${button_xpath}=                                                                     Set Variable    ${CCIDE_Locators}[io_relay][default_prefix_dialog_cancel]
    END
    Wait Until Element Is Visible                                                            ${button_xpath}    timeout=10s    error=The "Enter Default Logic Signal Prefix" dialog is not open.
    ${start}=                                                                                Start Action Timer
    Click Element                                                                            ${button_xpath}
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[io_relay][default_prefix_dialog_title]    timeout=10s
    ${elapsed}=                                                                              Elapsed Should Be Within    ${start}    ${max_seconds}    action=${button} until the prefix dialog closed
    Sleep                                                                                    1s
    RETURN                                                                                   ${elapsed}

# ----------------------------------------------------------------------------------------------------------------------
# Copy / cut / paste (toolbar and Edit menu). The Cmd/Ctrl+C, X, V and Shift+V keys sent by the test tools do not reach
# the app (native menu accelerators, B3-5), so the toolbar buttons are used.
# ----------------------------------------------------------------------------------------------------------------------
Toolbar Button Should Be Enabled
    [Documentation]                                                                          Verifies the toolbar button ``title`` (e.g. Copy, Cut, Paste, Paste Special) is shown and enabled.
    [Arguments]                                                                              ${title}
    ${button_xpath}=                                                                         Get IO Relay Locator    toolbar_button    title=${title}
    ${disabled_xpath}=                                                                       Get IO Relay Locator    toolbar_button_disabled    title=${title}
    Wait Until Element Is Visible                                                            ${button_xpath}    timeout=10s
    Wait Until Page Does Not Contain Element                                                 ${disabled_xpath}    timeout=5s    error=The toolbar button '${title}' is disabled.

Toolbar Button Should Be Disabled
    [Documentation]                                                                          Verifies the toolbar button ``title`` (e.g. Copy, Cut, Paste, Paste Special) is disabled.
    [Arguments]                                                                              ${title}
    ${disabled_xpath}=                                                                       Get IO Relay Locator    toolbar_button_disabled    title=${title}
    Wait Until Page Contains Element                                                         ${disabled_xpath}    timeout=5s    error=The toolbar button '${title}' is enabled.

Click Toolbar Button
    [Documentation]                                                                          Clicks the enabled toolbar button ``title`` (Copy, Cut, Paste, Paste Special) for the selected tree item.
    [Arguments]                                                                              ${title}
    Toolbar Button Should Be Enabled                                                         ${title}
    ${button_xpath}=                                                                         Get IO Relay Locator    toolbar_button    title=${title}
    Click Element                                                                            ${button_xpath}
    Sleep                                                                                    1s

Edit Menu Item State Should Be
    [Documentation]                                                                          Opens the Edit menu, verifies the item ``item`` (Cut, Copy, Paste or Paste Special) is ``state`` (enabled or
    ...                                                                                      disabled) for the selected item and closes the menu again.
    [Arguments]                                                                              ${item}    ${state}
    &{item_keys}=                                                                            Create Dictionary    Cut=cut_menu    Copy=copy_menu    Paste=paste_menu    Paste Special=paste_special
    &{disabled_keys}=                                                                        Create Dictionary    Cut=cut_disabled    Copy=copy_disabled    Paste=paste_disabled
    ...                                                                                      Paste Special=paste_special_disabled
    ${item_xpath}=                                                                           Set Variable    ${CCIDE_Locators}[menu][Edit][${item_keys}[${item}]]
    ${disabled_xpath}=                                                                       Set Variable    ${CCIDE_Locators}[menu][Edit][${disabled_keys}[${item}]]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][Edit][edit_link]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            ${item_xpath}    timeout=5s    error=The Edit menu did not open.
    ${disabled}=                                                                             Run Keyword And Return Status    Page Should Contain Element    ${disabled_xpath}
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    ${closed}=                                                                               Run Keyword And Return Status    Wait Until Element Is Not Visible    ${item_xpath}    timeout=2s
    IF    not ${closed}    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    IF    '${state}' == 'disabled'
        Should Be True                                                                       ${disabled}    msg=Edit > ${item} is enabled, expected disabled.
    ELSE
        Should Be True                                                                       not ${disabled}    msg=Edit > ${item} is disabled, expected enabled.
    END

Tree Row Should Be Listed
    [Documentation]                                                                          Expands the tree and verifies the Solution Explorer row ``row_id`` (e.g. 'S-2 : Generic Relay Control (x1) (cm)') exists.
    [Arguments]                                                                              ${row_id}
    Expand Hardware Tree
    ${row_xpath}=                                                                            Get IO Relay Locator    tree_row_by_id    row_id=${row_id}
    Wait Until Page Contains Element                                                         ${row_xpath}    timeout=10s    error=Tree row '${row_id}' is not listed.

Tree Row Should Not Be Listed
    [Documentation]                                                                          Expands the tree and verifies the Solution Explorer row ``row_id`` (e.g. a deleted card or its child device) is gone.
    [Arguments]                                                                              ${row_id}
    Expand Hardware Tree
    ${row_xpath}=                                                                            Get IO Relay Locator    tree_row_by_id    row_id=${row_id}
    Wait Until Page Does Not Contain Element                                                 ${row_xpath}    timeout=10s    error=Tree row '${row_id}' is still listed.

Module Should Show Cut State
    [Documentation]                                                                          Verifies the Programming row ``row_id`` shows the cut state (dashed border, class cut-state-symbol-element, B3-7).
    [Arguments]                                                                              ${row_id}
    ${xpath}=                                                                                Get IO Relay Locator    module_cut_state    row_id=${row_id}
    Wait Until Page Contains Element                                                         ${xpath}    timeout=5s    error=Row '${row_id}' does not show the cut (dashed) state.

Root Module Count By Name Should Be
    [Documentation]                                                                          Verifies how many modules named ``module`` (without 'S-n : ') sit directly under the Programming node (not in a folder).
    [Arguments]                                                                              ${module}    ${expected}
    Expand Hardware Tree
    ${xpath}=                                                                                Custom Dynamically Change the XPath    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][root_item_by_name]
    ...                                                                                      replacing_value={name}    new_value=${module}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${xpath}    limit=${expected}

# ----------------------------------------------------------------------------------------------------------------------
# Programming folders (Alt+S)
# ----------------------------------------------------------------------------------------------------------------------
Create Programming Folder Via Alt S
    [Documentation]                                                                          Selects the Programming row and presses Alt+S: the app adds 'S-n : New Subsystem' with a focused inline edit box.
    ...                                                                                      ENTER keeps the default name; the folder is then renamed to ``name`` with the Properties Comment field (typing into the
    ...                                                                                      inline edit box does not rename it and the folder menu has no Rename, B3-6). Returns the folder row id ('S-n : <name>').
    [Arguments]                                                                              ${name}
    Select Tree Row                                                                          Programming
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[io_relay][programming_row]    ALT+s
    ${new_folder}=                                                                           Get IO Relay Locator    programming_module_by_name    module=New Subsystem
    Wait Until Page Contains Element                                                         ${new_folder}    timeout=10s    error=Alt+S did not add a folder under Programming.
    ${editing}=                                                                              Run Keyword And Return Status    Wait Until Element Is Visible
    ...                                                                                      ${CCIDE_Locators}[io_relay][inline_edit_textbox]    timeout=3s
    IF    ${editing}
        SeleniumLibrary.Press Keys                                                           ${None}    ENTER
        Run Keyword And Ignore Error                                                         Wait Until Element Is Not Visible    ${CCIDE_Locators}[io_relay][inline_edit_textbox]    timeout=5s
    END
    ${folder_id}=                                                                            Get Element Attribute    ${new_folder}    id
    Select Tree Row                                                                          ${folder_id}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[properties][comment]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[properties][comment]
    Input Text                                                                               ${CCIDE_Locators}[properties][comment]    ${name}
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[properties][comment]    ENTER
    ${folder_xpath}=                                                                         Get IO Relay Locator    programming_module_by_name    module=${name}
    Wait Until Page Contains Element                                                         ${folder_xpath}    timeout=10s    error=The new folder was not renamed to '${name}'.
    ${id}=                                                                                   Get Element Attribute    ${folder_xpath}    id
    RETURN                                                                                   ${id}

Get Folder Child Ids
    [Documentation]                                                                          Expands the tree and returns the row ids of the items inside the Programming folder ``folder`` (full id, e.g.
    ...                                                                                      'S-1 : Relay_Folder'), in tree order.
    [Arguments]                                                                              ${folder}
    Expand Hardware Tree
    ${xpath}=                                                                                Get IO Relay Locator    folder_children    folder=${folder}
    @{elements}=                                                                             Get WebElements    ${xpath}
    @{ids}=                                                                                  Create List
    FOR    ${element}    IN    @{elements}
        ${id}=                                                                               Get Element Attribute    ${element}    id
        Append To List                                                                       ${ids}    ${id}
    END
    RETURN                                                                                   ${ids}

Folder Child Count Should Be
    [Documentation]                                                                          Verifies how many items are inside the Programming folder ``folder`` (full id).
    [Arguments]                                                                              ${folder}    ${expected}
    Expand Hardware Tree
    ${xpath}=                                                                                Get IO Relay Locator    folder_children    folder=${folder}
    Wait Until Keyword Succeeds                                                              10s    1s    Page Should Contain Element    ${xpath}    limit=${expected}

Last Folder Child Should Be
    [Documentation]                                                                          Verifies the last item inside the Programming folder ``folder`` (full id) is a module named ``module`` (without
    ...                                                                                      'S-n : ') and returns its row id.
    [Arguments]                                                                              ${folder}    ${module}
    Expand Hardware Tree
    ${xpath}=                                                                                Get IO Relay Locator    folder_children    folder=${folder}
    Wait Until Page Contains Element                                                         ${xpath}    timeout=10s    error=Folder '${folder}' is empty.
    @{ids}=                                                                                  Get Folder Child Ids    ${folder}
    ${last}=                                                                                 Set Variable    ${ids}[-1]
    ${name}=                                                                                 Evaluate    $last.split(' : ', 1)[-1]
    Should Be Equal                                                                          ${name}    ${module}    msg=The last item in '${folder}' is '${last}', expected a '${module}' module. Items: ${ids}
    RETURN                                                                                   ${last}

# ----------------------------------------------------------------------------------------------------------------------
# Paste Special (B3-8)
# ----------------------------------------------------------------------------------------------------------------------
Open Paste Special Dialog
    [Documentation]                                                                          Presses Ctrl+Shift+V (Cmd+Shift+V on macOS, sent as an OS keystroke) for the selected tree item and waits for the
    ...                                                                                      "Paste Special" dialog. When the key does not reach the app (B3-5) the toolbar Paste Special button is used (logged as a warning).
    Run Keyword And Ignore Error                                                             Press Paste Special Shortcut ActionChain
    ${opened}=                                                                               Run Keyword And Return Status    Wait Until Element Is Visible
    ...                                                                                      ${CCIDE_Locators}[paste_special_dialog][title]    timeout=3s
    IF    not ${opened}
        Log                                                                                  Ctrl/Cmd+Shift+V did not open Paste Special - the toolbar button is used (B3-5).    WARN
        Click Toolbar Button                                                                 Paste Special
    END
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[paste_special_dialog][title]    timeout=10s
    ...                                                                                      error=The "Paste Special" dialog did not open.

Paste Special Component Should Be
    [Documentation]                                                                          Verifies the numeric component radio ``component`` (First or Last) of the open Paste Special dialog is selected.
    [Arguments]                                                                              ${component}
    IF    '${component}' == 'Last'
        ${radio}=                                                                            Set Variable    ${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    ELSE
        ${radio}=                                                                            Set Variable    ${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    END
    ${checked}=                                                                              Get Element Attribute    ${radio}    checked
    Should Be Equal As Strings                                                               ${checked}    true    msg=Increment ${component} Numeric Component is not selected.

Paste Special Dialog Should Show Defaults
    [Documentation]                                                                          Verifies the defaults of the open Paste Special dialog: Number Of Copies ``copies`` (1), Increment Signal Names
    ...                                                                                      checked and the numeric component ``component`` (First) selected (B3-8).
    [Arguments]                                                                              ${copies}=1    ${component}=First
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    timeout=5s
    Textfield Value Should Be                                                                ${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    ${copies}
    Page Should Contain Element                                                              ${CCIDE_Locators}[paste_special_dialog][increment_signal_name_checkbox]
    ...                                                                                      message=Increment Signal Names is not checked.
    Paste Special Component Should Be                                                        ${component}

Set Paste Special Options
    [Documentation]                                                                          Enters ``copies`` in Number Of Copies and selects the numeric component ``component`` (First or Last) in the open
    ...                                                                                      Paste Special dialog; verifies both and that Increment Signal Names stays checked.
    [Arguments]                                                                              ${copies}    ${component}=Last
    # Input Text does not clear the Kendo numeric box (1 + 2 gave 12): select its text, then type over it.
    Click Element                                                                            ${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    CTRL+a
    SeleniumLibrary.Press Keys                                                               ${None}    ${copies}
    Wait Until Keyword Succeeds                                                              3s    300ms    Textfield Value Should Be
    ...                                                                                      ${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    ${copies}
    IF    '${component}' == 'Last'
        Click Element                                                                        ${CCIDE_Locators}[paste_special_dialog][increment_last_radio]
    ELSE
        Click Element                                                                        ${CCIDE_Locators}[paste_special_dialog][increment_first_radio]
    END
    Wait Until Keyword Succeeds                                                              3s    300ms    Paste Special Component Should Be    ${component}
    Page Should Contain Element                                                              ${CCIDE_Locators}[paste_special_dialog][increment_signal_name_checkbox]
    ...                                                                                      message=Increment Signal Names is not checked.
    Textfield Value Should Be                                                                ${CCIDE_Locators}[paste_special_dialog][number_of_copies_input]    ${copies}

Confirm Paste Special
    [Documentation]                                                                          Clicks OK in the open Paste Special dialog and waits until it is closed.
    Click Element                                                                            ${CCIDE_Locators}[paste_special_dialog][ok_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[paste_special_dialog][title]    timeout=10s
    Sleep                                                                                    1s

# ----------------------------------------------------------------------------------------------------------------------
# Paste Programming ("Copy Programming" prompt, B3-9)
# ----------------------------------------------------------------------------------------------------------------------
Dialog Should Show Text
    [Documentation]                                                                          Verifies an open dialog shows ``text`` (no apostrophes) within ``timeout``.
    [Arguments]                                                                              ${text}    ${timeout}=5s
    ${xpath}=                                                                                Get IO Relay Locator    dialog_text    text=${text}
    Wait Until Element Is Visible                                                            ${xpath}    timeout=${timeout}    error=No open dialog shows '${text}'.

Start Paste Programming On Module
    [Documentation]                                                                          Right-clicks the Programming row ``module`` (full id 'S-n : …') and chooses Paste Programming; verifies the "Copy
    ...                                                                                      Programming" prompt opens ("Are you sure you want to overwrite all signals and/or parameters on symbol …", OK/CANCEL).
    [Arguments]                                                                              ${module}
    Expand Hardware Tree
    ${row_xpath}=                                                                            Get IO Relay Locator    programming_module_row    module=${module}
    Click Context Menu Item                                                                  ${row_xpath}    Paste Programming
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[copy_programming_dialog][title]    timeout=10s
    ...                                                                                      error=The "Copy Programming" prompt did not open after Paste Programming on '${module}'.

Answer Copy Programming Prompt
    [Documentation]                                                                          Answers the open "Copy Programming" prompt with ``button`` OK or CANCEL and waits until it is closed.
    [Arguments]                                                                              ${button}=OK
    IF    '${button}' == 'OK'
        Safe Click Element                                                                   ${CCIDE_Locators}[copy_programming_dialog][ok_button]
    ELSE
        Safe Click Element                                                                   ${CCIDE_Locators}[copy_programming_dialog][cancel_button]
    END
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[copy_programming_dialog][title]    timeout=10s
    Sleep                                                                                    1s

# ----------------------------------------------------------------------------------------------------------------------
# Ethernet cards / Duplicate Device Programming (B3-10)
# ----------------------------------------------------------------------------------------------------------------------
Add Ethernet Card Via Double Click
    [Documentation]                                                                          Selects the slot row ``slot`` (default 'Slot-02: Ethernet Devices'), double-clicks the Crestron ``card`` (e.g.
    ...                                                                                      CEN-IO-RY-104) in the library and returns the row id of the new card (e.g. 'IP-ID-03: CEN-IO-RY-104'). IP-IDs are dynamic and
    ...                                                                                      the tree sorts them, so the new id is the one that was not listed before.
    [Arguments]                                                                              ${card}    ${slot}=Slot-02: Ethernet Devices
    Expand Hardware Tree
    @{before}=                                                                               Get Hardware Device Ids    ${card}
    Select Tree Row                                                                          ${slot}
    ${item_xpath}=                                                                           Get Library Device XPath    ${card}    Crestron
    Safe Double Click Element                                                                ${item_xpath}
    FOR    ${_}    IN RANGE    10
        Sleep                                                                                1s
        Expand Hardware Tree
        @{after}=                                                                            Get Hardware Device Ids    ${card}
        @{new}=                                                                              Evaluate    sorted(set($after) - set($before))
        IF    len($new) == 1    RETURN    ${new}[0]
    END
    Fail                                                                                     No new '${card}' row appeared under '${slot}' (before: ${before}).

Start Duplicate Device Programming
    [Documentation]                                                                          Right-clicks the hardware row ``row_id`` (the target device) and chooses Duplicate Device Programming (must be
    ...                                                                                      enabled). An empty target opens the naming dialog directly; a target with programming or child devices first shows a YES/NO
    ...                                                                                      confirmation (B3-10).
    [Arguments]                                                                              ${row_id}
    Expand Hardware Tree
    ${row_xpath}=                                                                            Get IO Relay Locator    tree_row_by_id    row_id=${row_id}
    Wait Until Element Is Visible                                                            ${row_xpath}    timeout=10s
    Open Context Menu for xpath                                                              ${row_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]    timeout=5s
    ${disabled}=                                                                             Run Keyword And Return Status    Page Should Contain Element
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming_disabled]
    IF    ${disabled}
        SeleniumLibrary.Press Keys                                                           ${None}    ESCAPE
        Fail                                                                                 Duplicate Device Programming is disabled for '${row_id}'.
    END
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][duplicate_device_programming]
    Sleep                                                                                    1s

Duplicate Device Programming Naming Dialog Should Be Open
    [Documentation]                                                                          Verifies the Duplicate Device Programming naming dialog (Add Signal Prefix / Add Signal Suffix / Replace string in
    ...                                                                                      signal name, OK / CANCEL) is open.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=10s
    ...                                                                                      error=The Duplicate Device Programming naming dialog is not open.
    Element Should Be Visible                                                                ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]
    Element Should Be Visible                                                                ${CCIDE_Locators}[io_relay][ddp_naming_title]

Duplicate Device Programming Confirmation Should Be Open
    [Documentation]                                                                          Verifies the YES/NO confirmation for a target that already has programming or child devices ("The selected
    ...                                                                                      Target device already has programming and/or children devices …") is open.
    Dialog Should Show Text                                                                  already has programming    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_yes_button]    timeout=5s

Answer Duplicate Device Programming Confirmation
    [Documentation]                                                                          Answers the Duplicate Device Programming confirmation with ``button`` YES or NO.
    [Arguments]                                                                              ${button}=YES
    IF    '${button}' == 'YES'
        Safe Click Element                                                                   ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_yes_button]
    ELSE
        Safe Click Element                                                                   ${CCIDE_Locators}[device_duplicate_programming_dialog][confirmation_no_button]
    END
    ${text_xpath}=                                                                           Get IO Relay Locator    dialog_text    text=already has programming
    Wait Until Element Is Not Visible                                                        ${text_xpath}    timeout=10s

Confirm Duplicate Device Programming Naming
    [Documentation]                                                                          Clicks OK in the open Duplicate Device Programming naming dialog (names unchanged) and waits until it is closed.
    Safe Click Element                                                                       ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s
    Sleep                                                                                    1s

# ----------------------------------------------------------------------------------------------------------------------
# Properties pane (853_30: the I/O ports have no Digital/Analog mode property, B4-12)
# ----------------------------------------------------------------------------------------------------------------------
Get Property Grid Labels
    [Documentation]                                                                          Returns the property names (labels) the Properties pane shows for the selected tree row (empty list when
    ...                                                                                      the pane is empty, e.g. for an empty I/O port).
    @{elements}=                                                                             Get WebElements    ${CCIDE_Locators}[io_relay][property_grid_labels]
    @{labels}=                                                                               Create List
    FOR    ${element}    IN    @{elements}
        ${text}=                                                                             Get Text    ${element}
        IF    $text.strip()    Append To List    ${labels}    ${text.strip()}
    END
    Log                                                                                      Properties shown: ${labels}    console=yes
    RETURN                                                                                   ${labels}

Property Grid Should Show Property
    [Documentation]                                                                          Verifies the Properties pane shows the property ``label`` (e.g. Type, Mode) for the selected tree row.
    ...                                                                                      The failure message lists the properties that are shown.
    [Arguments]                                                                              ${label}    ${timeout}=5s
    ${label_xpath}=                                                                          Get IO Relay Locator    property_grid_label    label=${label}
    ${shown}=                                                                                Run Keyword And Return Status    Wait Until Element Is Visible    ${label_xpath}    timeout=${timeout}
    IF    not ${shown}
        @{labels}=                                                                           Get Property Grid Labels
        Fail                                                                                 The Properties pane shows no property '${label}'. Properties shown: ${labels}
    END

Property Grid Should Not Show Property
    [Documentation]                                                                          Verifies the Properties pane does not show the property ``label`` (e.g. Mode on an I/O port) for the
    ...                                                                                      selected tree row. Waits ``wait`` for the pane to render; the failure message lists the properties shown.
    [Arguments]                                                                              ${label}    ${wait}=2s
    Sleep                                                                                    ${wait}
    ${label_xpath}=                                                                          Get IO Relay Locator    property_grid_label    label=${label}
    ${shown}=                                                                                Run Keyword And Return Status    Element Should Be Visible    ${label_xpath}
    IF    ${shown}
        @{labels}=                                                                           Get Property Grid Labels
        Fail                                                                                 The Properties pane shows the property '${label}' although it should not. Properties shown: ${labels}
    END

Property Should Show Value
    [Documentation]                                                                          Verifies the Properties pane shows the property ``label`` with the value ``value`` (e.g. Mode = Digital Input).
    [Arguments]                                                                              ${label}    ${value}
    Property Grid Should Show Property                                                       ${label}
    ${value_xpath}=                                                                          Get IO Relay Locator    property_grid_value    label=${label}    value=${value}
    Page Should Contain Element                                                              ${value_xpath}    message=Property '${label}' does not show the value '${value}'.

*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_04
${PROJECT_NAME}                                                                              AGT_853_04
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${MOTORIZED_SCREEN}    Generic relay-controlled device (One LOW-Voltage Relay)
...                                                                                          Generic digital input (Digital Input Control)    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Module names (default prefix in the dialog) and the module join that gets the default-logic signal.
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39).
${RELAYS_ADDRESS}                                                                            Slot-05
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
${MODULE_JOIN}                                                                               Relay_State
${PREFIX}                                                                                    Shared_
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
# App text (Excel: no message text).
${NO_SLOT_TEXT}                                                                              Unable to add Relay, no available addresses under Relays


*** Test Cases ***
Negative Verify Multi Relay Limits And That Delete Leaves No Stray Signals
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    #Step 2 - Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree

    #Step 3 - In the Device Library, select the Third-Party source.
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 4 - Double-click Fireplace seven times, type `Shared_` as the prefix, and click OK each time.
    # (The CP4N Relays slot is selected first, then each new device row is selected, so the next one goes to the next port.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    FOR                                                                                      ${_}    IN RANGE    7
        Add IO Relay Device Via Double Click                                                 ${FIREPLACE}    prefix=${PREFIX}    button=OK
    END
    FOR                                                                                      ${port}    IN    01    02    03    04    05    06    07
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    08

    #Step 5 - Drag Motorized Screen over Relay 8.
    # (Red border = class 'cant-drop' on the target row.)
    Close All Notifications
    ${relay_8}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=08
    Start Drag Of IO Relay Device Over Target                                                ${MOTORIZED_SCREEN}    ${relay_8}
    # Expected to fail: Need to raise a bug 2 – a 2-relay device over the last single free port gets the green 'can-drop'
    # border; it is refused only on the drop.
    Run Keyword And Continue On Failure                                                      Target Border Should Be    ${relay_8}    cant-drop

    #Step 6 - Release the mouse on Relay 8.
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    No Slot Toast Should Be Shown                                                            ${NO_SLOT_TEXT}
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    08
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    7

    #Step 7 - Select the Fireplace under Relay 7, and press the DELETE key.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    07    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    07
    Programming Module Count Should Be                                                       6
    # Title "delete leaves no stray signals": the Relay 7 join of the Relays symbol must be empty.
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    # Expected to fail: CONSIM-8124 – delete leaves the device signal on the Relays join A7 (orphan).
    Run Keyword And Continue On Failure                                                      Join Should Be Empty    ${RELAYS_SYMBOL}    A7

    #Step 8 - Drag Motorized Screen over Relay 7.
    ${relay_7}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=07
    Start Drag Of IO Relay Device Over Target                                                ${MOTORIZED_SCREEN}    ${relay_7}
    Target Border Should Be                                                                  ${relay_7}    can-drop

    #Step 9 - Release the mouse on Relay 7, and click OK in the prefix dialog.
    # (The second port of a 2-relay device shows 'Port-08: BLOCKED'.)
    Drop Dragged Item
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-07 ${MOTORIZED_SCREEN_ON_PORT}
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    07    ${MOTORIZED_SCREEN_ON_PORT}

    #Step 10 - Select the Fireplace under Relay 1, and press the DELETE key.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01

    #Step 11 - Select the Fireplace under Relay 2, and press the DELETE key.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    02    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    02

    #Step 12 - Open the module of the Fireplace on Relay 3.
    # (The app adds '_A<n>' to the prefix: 'Shared_' -> 'Shared__A3' on the module join Relay_State.)
    Open Device Module                                                                       ${RELAYS_SLOT}    03    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX}    match=starts

    #Step 13 - Right-click the Fireplace under Relay 3, and choose Delete.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    03    ${FIREPLACE_ON_PORT}    method=context
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    03
    Programming Module Count Should Be                                                       4

    #Step 14 - Expand the Programming node.
    Programming Module Count Should Be                                                       4
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    3
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1

    #Step 15 - Try three other drop orders: drop Motorized Screen on Relay 1, on Relay 2, and on the Relays slot node, and
    # note anything unexpected
    # (Plan 853_04: order Relay 2, Relay 1, slot node. Free ports: Relay 1 to 3. Relay 2 leaves Relay 2 + 3 free -> added;
    # the prefix dialog is skipped when every Relays join already holds a signal (B2-1). Then only Relay 1 is free ->
    # refused with the no-slot toast, on Relay 1 and on the slot node.)
    Close All Notifications
    ${relay_2}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=02
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${relay_2}    prefix_dialog=${False}
    Handle Default Logic Prefix Dialog If Shown                                              button=OK
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    5
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${relay_1}    prefix_dialog=${False}
    Default Logic Prefix Dialog Should Not Be Shown
    No Slot Toast Should Be Shown                                                            ${NO_SLOT_TEXT}
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    5
    ${relays_node}=                                                                          Get IO Relay Locator    row_drop_target    row_id=${RELAYS_SLOT}
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${relays_node}    prefix_dialog=${False}
    Default Logic Prefix Dialog Should Not Be Shown
    No Slot Toast Should Be Shown                                                            ${NO_SLOT_TEXT}
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    5
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    2

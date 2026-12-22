*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_03
${PROJECT_NAME}                                                                              AGT_853_03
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
# App texts.
${NO_SLOT_TEXT}                                                                              Unable to add Relay, no available addresses under Relays
${TARGET_NOT_AVAILABLE_TEXT}                                                                 Unable to add Relay to Relays, target address is not available.


*** Test Cases ***
Verify Delete Removes Relay Devices Modules And Signals But Keeps Shared Signals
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

    #Step 4 - Drag Motorized Screen and drop it on Relay 1.
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${relay_1}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-01 ${MOTORIZED_SCREEN_ON_PORT}

    #Step 5 - Click OK.
    # (The second port of a 2-relay device shows 'Port-02: BLOCKED'.)
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    01    ${MOTORIZED_SCREEN_ON_PORT}

    #Step 6 - Double-click Fireplace, type `Shared_` as the prefix, and click OK.
    # (The app adds '_A<n>' to the prefix: 'Shared_' -> 'Shared__A3' on the module join Relay_State.)
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix=${PREFIX}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    03    ${FIREPLACE_ON_PORT}
    Open Device Module                                                                       ${RELAYS_SLOT}    03    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    ${relay_3_signal}=                                                                       Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX}    match=starts

    #Step 7 - Double-click Fireplace, type `Shared_` as the prefix, and click OK.
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix=${PREFIX}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    04    ${FIREPLACE_ON_PORT}
    Open Device Module                                                                       ${RELAYS_SLOT}    04    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    ${relay_4_signal}=                                                                       Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX}    match=starts
    # By design (confirmed by user, 7 Dec; CONSIM-8110): each device gets its own incremented signal
    # ('Shared__A3' / 'Shared__A4'), never one shared signal.
    Should Not Be Equal                                                                      ${relay_4_signal}    ${relay_3_signal}
    ...                                                                                      msg=Relay 4 module reuses the Relay 3 module signal '${relay_3_signal}'; each device needs its own signal.

    #Step 8 - Expand the Programming node.
    Programming Module Count Should Be                                                       3
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    2

    #Step 9 - Open the module of the Fireplace on Relay 3.
    Open Device Module                                                                       ${RELAYS_SLOT}    03    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${relay_3_signal}
    # By design (CONSIM-8110): the Relay 3 module keeps its own signal, not the Relay 4 one.
    Join Should Not Show Signal                                                              ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${relay_4_signal}

    #Step 10 - Select the Fireplace under Relay 3, and press the DELETE key (existing Delete device feature).
    Delete Device On Port                                                                    ${RELAYS_SLOT}    03    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    03
    Programming Module Count Should Be                                                       2
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 11 - Open the CP4N Relays slot symbol in the detail view
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    # Expected to fail: CONSIM-8124 – delete leaves the device signal on the Relays join A3 (orphan).
    Run Keyword And Continue On Failure                                                      Join Should Be Empty    ${RELAYS_SYMBOL}    A3
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A4    ${relay_4_signal}

    #Step 12 - Open the module of the Fireplace on Relay 4.
    Open Device Module                                                                       ${RELAYS_SLOT}    04    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${relay_4_signal}

    #Step 13 - Expand the Programming node.
    # (Recalculated, plan 853_03: the Motorized Screen module of Relay 1 + 2 is still there, so 2 modules are listed.)
    Programming Module Count Should Be                                                       2
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1

    #Step 14 - Drag Fireplace and drop it on Relay 2, and click OK in the prefix dialog
    # (Recalculated, plan 853_03: Relay 2 is 'Port-02: BLOCKED' by the Motorized Screen, so the drop is refused with the
    # toast "target address is not available" and no prefix dialog; Relay 1 holds the screen.)
    Close All Notifications
    ${relay_2}=                                                                              Get IO Relay Locator    blocked_port_drop_target    parent=${RELAYS_SLOT}    port=02
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${relay_2}
    Target Border Should Be                                                                  ${relay_2}    cant-drop
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Toast Should Be Shown                                                                    ${TARGET_NOT_AVAILABLE_TEXT}
    Port Should Be Blocked                                                                   ${RELAYS_SLOT}    02
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    01    ${MOTORIZED_SCREEN_ON_PORT}
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    03

    #Step 15 - Drag Fireplace onto Relay 5, 6, 7 and 8 one at a time, and click OK in each prefix dialog
    # (Recalculated, plan 853_03: only Relay 3 stays free - Relay 1 + 2 hold the Motorized Screen.)
    FOR                                                                                      ${port}    IN    05    06    07    08
        ${relay}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=${port}
        Drop IO Relay Device On Target                                                       ${FIREPLACE}    ${relay}    button=OK
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    03
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    7

    #Step 16 - Move the mouse over Relay 3
    # (Red border = class 'cant-drop' on the target row.)
    Close All Notifications
    ${relay_3}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=03
    Start Drag Of IO Relay Device Over Target                                                ${MOTORIZED_SCREEN}    ${relay_3}
    # Expected to fail: Need to raise a bug 2 – a 2-relay device over a single free port gets the green 'can-drop' border;
    # it is refused only on the drop.
    Run Keyword And Continue On Failure                                                      Target Border Should Be    ${relay_3}    cant-drop

    #Step 17 - Release the mouse on Relay 3
    # (Recalculated, plan 853_03: Relay 1 holds the Motorized Screen, so only Relay 3 stays empty.)
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    No Slot Toast Should Be Shown                                                            ${NO_SLOT_TEXT}
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    03
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    01    ${MOTORIZED_SCREEN_ON_PORT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    6
    Programming Module Count Should Be                                                       6

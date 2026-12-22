*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_15
${PROJECT_NAME}                                                                              AGT_853_15
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${GARAGE_DOOR}    Relay-Controlled Screen (2 LOW-voltage relays (up, down))
...                                                                                          Generic digital input (Digital Input Control)    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39).
${RELAYS_ADDRESS}                                                                            Slot-05
# Module name and the module join that gets the default-logic signal.
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${MODULE_JOIN}                                                                               Relay_State
${PREFIX}                                                                                    Lounge_FP_
# Signal prefixes of the default logic: the default prefix with its spaces replaced by '_'.
${GARAGE_DOOR_PORT_02_SIGNAL_PREFIX}                                                         Slot-05.Port-02_(Generic)_Generic_relay-controlled_device_(One_LOW-Voltage_Relay)_
${FIREPLACE_PORT_03_SIGNAL_PREFIX}                                                           Slot-05.Port-03_(Generic)_Fireplace_(1_Maintained_Relay)_
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays


*** Test Cases ***
Interaction Verify The Signal Prefix Names Signals And Survives Undo And Redo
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

    #Step 4 - Double-click Fireplace.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-01 ${FIREPLACE_ON_PORT}

    #Step 5 - Replace the prefix with `Lounge_FP_`.
    Prefix Should Be Accepted                                                                ${PREFIX}

    #Step 6 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1

    #Step 7 - Open the Fireplace module under Programming.
    # (The app adds '_A<n>' to the prefix: 'Lounge_FP_' -> 'Lounge_FP__A1' on the module join Relay_State.)
    Open Device Module                                                                       ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    ${relay_1_signal}=                                                                       Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX}    match=starts
    &{signals_before}=                                                                       Symbol Signals Should Start With    ${RELAY_X1_MODULE}    ${PREFIX}

    #Step 8 - Press the Undo key (Project Tree undo/redo).
    # (Toolbar Undo with the tree focused; the Cmd+Z key sent by the test tools has no effect.)
    Undo Via Toolbar                                                                         times=1
    # By design (confirmed by dev, 7 Dec – Undo not fully delivered yet): one device add is 2 undo steps.
    # The 1st Undo removes only the default-logic signals; the device and its module stay until the 2nd Undo.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    # (Recalculated, plan 853_15: a second Undo removes the device and its module.)
    Undo Via Toolbar                                                                         times=1
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Programming Module Count Should Be                                                       0
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Be Empty                                                                     ${RELAYS_SYMBOL}    A1

    #Step 9 - Press the Redo key (Project Tree undo/redo).
    # (Recalculated, plan 853_15: the first Redo brings back the device and its module, the second one the signals.)
    Redo Via Toolbar                                                                         times=2
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    Open Device Module                                                                       ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${relay_1_signal}
    &{signals_after}=                                                                        Symbol Signals Should Start With    ${RELAY_X1_MODULE}    ${PREFIX}
    Dictionaries Should Be Equal                                                             ${signals_after}    ${signals_before}

    #Step 10 - Double-click Garage Door.
    # (The CP4N Relays slot is selected first, so the device goes to the first free relay port.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${GARAGE_DOOR}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-02 ${GARAGE_DOOR_ON_PORT}

    #Step 11 - Click OK without changing the prefix.
    # (The app replaces the spaces of the default prefix '<Full Address> <tree name>' with '_'.)
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    02    ${GARAGE_DOOR_ON_PORT}
    Open Device Module                                                                       ${RELAYS_SLOT}    02    ${GARAGE_DOOR_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${GARAGE_DOOR_PORT_02_SIGNAL_PREFIX}    match=starts
    Symbol Signals Should Start With                                                         ${RELAY_X1_MODULE}    ${GARAGE_DOOR_PORT_02_SIGNAL_PREFIX}

    #Step 12 - Drag another instance of the Fireplace device and drop it onto Relay 2. Click OK to accept the default
    # prefix.
    # (Recalculated, plan 853_15: Relay 2 holds Garage Door since step 11 and refuses the drop, so the next free port
    # Relay 3 is used; Excel Relay 3 of step 14 becomes Relay 4.)
    ${relay_3}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=03
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${relay_3}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    03    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       3
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    3
    Module Numbers Should Be Unique
    Open Device Module                                                                       ${RELAYS_SLOT}    03    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    ${relay_3_signal}=                                                                       Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${FIREPLACE_PORT_03_SIGNAL_PREFIX}    match=starts
    Should Not Be Equal                                                                      ${relay_3_signal}    ${relay_1_signal}
    ...                                                                                      msg=The second Fireplace module uses the same signal as the Relay 1 module: '${relay_3_signal}'.

    #Step 13 - Double-click Fireplace, and replace the prefix with `Lounge_FP_`.
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix_dialog=${False}
    Prefix Should Be Accepted                                                                ${PREFIX}

    #Step 14 - Click OK.
    # (Recalculated, plan 853_15: Relay 4, see step 12.)
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    04    ${FIREPLACE_ON_PORT}

    #Step 15 - Open the Fireplace module for Relay 3.
    # (The module of the Fireplace on Relay 4, see step 12.)
    Open Device Module                                                                       ${RELAYS_SLOT}    04    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Default Logic Prefix Dialog Should Not Be Shown
    ${relay_4_signal}=                                                                       Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX}    match=starts
    # By design (confirmed by user, 7 Dec; CONSIM-8110): the same prefix gives a new incremented signal
    # 'Lounge_FP__A<n>' (here A4), not the Relay 1 signal 'Lounge_FP__A1'.
    Should Not Be Equal                                                                      ${relay_4_signal}    ${relay_1_signal}
    ...                                                                                      msg=The Relay 4 module reuses the Relay 1 signal '${relay_1_signal}'; each device needs its own signal.

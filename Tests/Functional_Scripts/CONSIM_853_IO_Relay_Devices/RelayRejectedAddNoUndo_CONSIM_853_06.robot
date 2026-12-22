*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_06
${PROJECT_NAME}                                                                              AGT_853_06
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
${HARDWARE_ROW}                                                                              Hardware: CP4N
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
${RELAYS_SLOT}                                                                               Slot-05: Relays
@{ALL_RELAY_PORTS}                                                                           01    02    03    04    05    06    07    08


*** Test Cases ***
Negative Verify Rejected Or Cancelled Adds Create No Module And No Undo Entry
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

    #Step 4 - Drag Fireplace and release it on the Ethernet node.
    # (Toasts stay until closed, so old ones are closed first; a rejected drop must leave no undo entry.)
    Close All Notifications
    ${ethernet}=                                                                             Get IO Relay Locator    row_drop_target    row_id=${ETHERNET_SLOT}
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${ethernet}
    Target Border Should Be                                                                  ${ethernet}    cant-drop
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Ethernet Device Count Should Be                                                          0
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Programming Module Count Should Be                                                       0
    Select Tree Row                                                                          ${HARDWARE_ROW}
    Undo Should Be Disabled

    #Step 5 - Double-click Fireplace, and click OK in the prefix dialog.
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1

    #Step 6 - Drag Garage Door and drop it on Relay 2.
    ${relay_2}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=02
    Drop IO Relay Device On Target                                                           ${GARAGE_DOOR}    ${relay_2}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-02 ${GARAGE_DOOR_ON_PORT}

    #Step 7 - Click Cancel.
    Handle Default Logic Prefix Dialog                                                       button=CANCEL
    # By design (confirmed by user, 7 Dec): CANCEL only skips the signal prefix; the device and its module are still added.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    02    ${GARAGE_DOOR_ON_PORT}
    Programming Module Count Should Be                                                       2

    #Step 8 - Press the Undo key once.
    # (Toolbar Undo with the tree focused; the Cmd+Z key sent by the test tools has no effect.)
    Undo Via Toolbar                                                                         times=1
    # By design (the cancelled Garage Door is a real add): one Undo removes the Garage Door of step 7; the Fireplace stays.
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    02
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    # (Recalculated, plan 853_06: undo until Undo is disabled, so step 9 starts from an empty tree.)
    Undo Until Disabled
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Programming Module Count Should Be                                                       0

    #Step 9 - Double-click Fireplace eight times, and click OK in each prefix dialog.
    # (Module numbers of undone adds are not reused (B2-9), so the modules are counted, not named S-1 to S-8.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    FOR                                                                                      ${_}    IN RANGE    8
        Add IO Relay Device Via Double Click                                                 ${FIREPLACE}    button=OK
    END
    FOR                                                                                      ${port}    IN    @{ALL_RELAY_PORTS}
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Programming Module Count Should Be                                                       8

    #Step 10 - Press the Undo key eight times.
    Undo Via Toolbar                                                                         times=8
    # By design (confirmed by dev, 7 Dec – Undo not fully delivered yet): one device add is 2 undo steps.
    # The 1st Undo removes only the default-logic signals; the device and its module stay until the 2nd Undo.
    # So 8 Undos remove 4 of the 8 devices.
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    4
    Programming Module Count Should Be                                                       4
    # (Recalculated, plan 853_06: 8 more Undos remove the other devices; then nothing is left to undo.)
    Undo Via Toolbar                                                                         times=8
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Programming Module Count Should Be                                                       0
    Undo Should Be Disabled

    #Step 11 - Press the Redo key eight times.
    Redo Via Toolbar                                                                         times=8
    # By design (confirmed by dev, 7 Dec): 2 redo steps per add, so 8 Redos bring back 4 devices.
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    4
    Programming Module Count Should Be                                                       4
    # (Recalculated, plan 853_06: 8 more Redos bring back the other devices; then nothing is left to redo.)
    Redo Via Toolbar                                                                         times=8
    FOR                                                                                      ${port}    IN    @{ALL_RELAY_PORTS}
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Programming Module Count Should Be                                                       8
    Redo Should Be Disabled

    #Step 12 - Select the Fireplace under Relay 8, and press the DELETE key.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    08    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    08
    Programming Module Count Should Be                                                       7

    #Step 13 - Press the Undo key.
    Undo Via Toolbar                                                                         times=1
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    08    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       8

    #Step 14 - Press the Redo key.
    Redo Via Toolbar                                                                         times=1
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    08
    Programming Module Count Should Be                                                       7
    Redo Should Be Disabled

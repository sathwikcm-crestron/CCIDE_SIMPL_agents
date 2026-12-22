*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_05
${PROJECT_NAME}                                                                              AGT_853_05
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${MOTORIZED_SCREEN}    ${GARAGE_DOOR}
...                                                                                          Generic digital input (Digital Input Control)    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39).
${RELAYS_ADDRESS}                                                                            Slot-05
# Module names and the default-logic signal of the first Fireplace (module join Relay_State; spaces become '_').
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
${MODULE_JOIN}                                                                               Relay_State
${FIREPLACE_SIGNAL}                                                                          Slot-05.Port-01_(Generic)_Fireplace_(1_Maintained_Relay)_A1
${RELAYS_SLOT}                                                                               Slot-05: Relays


*** Test Cases ***
Interaction Verify Undo And Redo Restore A Device Together With Its Module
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
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-01 ${FIREPLACE_ON_PORT}

    #Step 5 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 6 - Save the program as `IORelay_Test`
    # (The File menu has no Save As and agent solutions must be named AGT_<id>: the solution is saved with the toolbar
    # Save under its own name, plan 853_05 M-saveas.)
    Save Program Via Toolbar
    Title Should Not Show Unsaved Mark

    #Step 7 - Open the Fireplace module, and write down every signal name it shows
    Open Device Module                                                                       ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${FIREPLACE_SIGNAL}
    &{signals_before}=                                                                       Get Symbol Signals    ${RELAY_X1_MODULE}

    #Step 8 - Press the Undo key (Project Tree undo/redo).
    # (Toolbar Undo with the tree focused; the Cmd+Z key sent by the test tools has no effect.)
    Undo Via Toolbar                                                                         times=1
    # By design (confirmed by dev, 7 Dec – Undo not fully delivered yet): one device add is 2 undo steps.
    # The 1st Undo removes only the default-logic signals; the device and its module stay until the 2nd Undo.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    # (Recalculated, plan 853_05: a second Undo removes the device and its module.)
    Undo Via Toolbar                                                                         times=1
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Programming Module Count Should Be                                                       0

    #Step 9 - Press the Redo key (Project Tree undo/redo).
    Redo Via Toolbar                                                                         times=1
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    # (Recalculated, plan 853_05: the second Redo brings back the default-logic signals of the first Redo pair.)
    Redo Via Toolbar                                                                         times=1
    Redo Should Be Disabled

    #Step 10 - Open the Fireplace module, and compare each signal name with the written list
    Open Device Module                                                                       ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${FIREPLACE_SIGNAL}
    &{signals_after}=                                                                        Get Symbol Signals    ${RELAY_X1_MODULE}
    Dictionaries Should Be Equal                                                             ${signals_after}    ${signals_before}

    #Step 11 - Drag Motorized Screen and drop it on Relay 2, and click OK in the prefix dialog.
    # (The second port of a 2-relay device shows 'Port-03: BLOCKED'.)
    ${relay_2}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=02
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${relay_2}    button=OK
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}
    Programming Module Count Should Be                                                       2
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1

    #Step 12 - Select Motorized Screen, and press the DELETE key.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    02
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    03

    #Step 13 - Expand the Programming node.
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 14 - Press the Undo key (Project Tree undo/redo).
    Undo Via Toolbar                                                                         times=1
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}
    Programming Module Count Should Be                                                       2
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1

    #Step 15 - Drag Garage Door and drop it on Relay 4.
    ${relay_4}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=04
    Drop IO Relay Device On Target                                                           ${GARAGE_DOOR}    ${relay_4}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-04 ${GARAGE_DOOR_ON_PORT}

    #Step 16 - Click Cancel.
    Handle Default Logic Prefix Dialog                                                       button=CANCEL
    # By design (confirmed by user, 7 Dec): CANCEL only skips the signal prefix; the device and its module are still added.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    04    ${GARAGE_DOOR_ON_PORT}

    #Step 17 - Expand the Programming node.
    # By design (CANCEL keeps the device): Fireplace, Motorized Screen and the cancelled Garage Door module = 3 modules.
    Programming Module Count Should Be                                                       3
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    2
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1

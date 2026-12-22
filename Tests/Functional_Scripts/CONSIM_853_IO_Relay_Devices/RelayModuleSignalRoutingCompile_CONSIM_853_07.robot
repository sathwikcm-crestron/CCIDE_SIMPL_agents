*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_07
${PROJECT_NAME}                                                                              AGT_853_07
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${DOOR_SENSOR}    Generic relay-controlled device (One LOW-Voltage Relay)
...                                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39). Signals = prefix with spaces as '_' + '_<join>'.
${RELAYS_ADDRESS}                                                                            Slot-05
# Module names, the module join that gets the default-logic signal and the signal names.
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${MODULE_JOIN}                                                                               Relay_State
${FIREPLACE_PORT_01_SIGNAL_PREFIX}                                                           Slot-05.Port-01_(Generic)_Fireplace_(1_Maintained_Relay)_A
${FIREPLACE_PORT_08_SIGNAL_PREFIX}                                                           Slot-05.Port-08_(Generic)_Fireplace_(1_Maintained_Relay)_A
${DOOR_SENSOR_SIGNAL}                                                                        Slot-04.Port-01_(Generic)_Generic_digital_input_(Digital_Input_Control)_i1
${MANUAL_SIGNAL}                                                                             Manual_Sig
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
# Versiports of the Excel = 'Slot-04: I/O Ports' on the CP4N (digital input 1 = output join i1).
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${IO_PORTS_SYMBOL}                                                                           I/O Ports


*** Test Cases ***
Verify Module Signals Route To Card Symbol Joins And The Program Compiles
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

    #Step 3 - Open the CP4N Relays slot symbol in the detail view
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Symbol Input Join Count Should Be                                                        ${RELAYS_SYMBOL}    8
    Symbol Should Have No Signals                                                            ${RELAYS_SYMBOL}

    #Step 4 - Type `Manual_Sig` on the Relay 1 join, and press Enter.
    Type Signal On Join                                                                      ${RELAYS_SYMBOL}    A1    ${MANUAL_SIGNAL}

    #Step 5 - In the Device Library, select the Third-Party source.
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 6 - Double-click Fireplace, and click OK in the prefix dialog.
    # (A double-click adds to the selected tree row, so the symbol is closed and the CP4N Relays slot is selected first.)
    Close All Symbol Editors
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}

    #Step 7 - Open the CP4N Relays slot symbol in the detail view.
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    # Expected to fail: Need to raise a bug 1 – the typed signal stays on Relay 1; the default logic writes the Fireplace
    # signal to the first empty join (A2), not to the join of its port.
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${RELAYS_SYMBOL}    A1    ${FIREPLACE_PORT_01_SIGNAL_PREFIX}    match=starts

    #Step 8 - Expand the Programming node and look for a Fireplace symbol.
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 9 - Drag Door Sensor and drop it on Versiport 1, and click OK in the prefix dialog.
    ${io_port_1}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=01
    Drop IO Relay Device On Target                                                           ${DOOR_SENSOR}    ${io_port_1}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1

    #Step 10 - Open the CP4N Versiports slot symbol in the detail view.
    # (Digital input 1 of the Excel = output join i1 of the I/O Ports symbol.)
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    # Expected to fail: New bug (2.7552.58) – I/O join i1 stays empty and the dig_input module joins get
    # '<prefix>_[~UNUSED3~]'. Same check, only continued so the later relay/compile steps still run.
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${IO_PORTS_SYMBOL}    i1    ${DOOR_SENSOR_SIGNAL}
    # Analog Input 1 [an_in1]: Known limitation – not possible on CP4N (analog devices rejected)

    #Step 11 - Drag Fireplace and drop it on Relay 8.
    ${relay_8}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=08
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${relay_8}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-08 ${FIREPLACE_ON_PORT}

    #Step 12 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    08    ${FIREPLACE_ON_PORT}
    Open Device Module                                                                       ${RELAYS_SLOT}    08    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    ${relay_8_signal}=                                                                       Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${FIREPLACE_PORT_08_SIGNAL_PREFIX}    match=starts

    #Step 13 - Open the CP4N Relays slot symbol in the detail view
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    # Expected to fail: Need to raise a bug 1 – the Relay 8 Fireplace signal goes to the first empty join (A3), not to A8.
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${RELAYS_SYMBOL}    A8    ${relay_8_signal}
    Symbol Input Join Count Should Be                                                        ${RELAYS_SYMBOL}    8

    #Step 14 - Expand the Programming node.
    Programming Module Count Should Be                                                       3
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    2
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1
    # By design (confirmed by user, 7 Dec): new relay/IO modules show the Incomplete sign '*!*' until Make Complete.
    # The dig_input module is created complete (no '*!*', Make Complete disabled – N-5 / B3-18), so only the 2 relay modules.
    Programming Incomplete Module Count Should Be                                            2

    #Step 15 - Save the program.
    Save Program Via Toolbar
    Title Should Not Show Unsaved Mark

    #Step 16 - Press F12 to compile the program (Compile SIMPL modules).
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}

    #Step 17 - Select the Fireplace under Relay 8, and press the DELETE key.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    08    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    08
    Programming Module Count Should Be                                                       2
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 18 - Press F12 to compile the program again (Compile SIMPL modules).
    Compile And Verify Success                                                               ${PROJECT_NAME}

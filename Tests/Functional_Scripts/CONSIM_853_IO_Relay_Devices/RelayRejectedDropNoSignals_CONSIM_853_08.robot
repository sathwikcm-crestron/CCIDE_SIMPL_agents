*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_08
${PROJECT_NAME}                                                                              AGT_853_08
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${DOOR_SENSOR}    Generic relay-controlled device (One LOW-Voltage Relay)
...                                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
# Module name and the module join that gets the default-logic signal. Default prefix = '<Full Address> <tree name>' and the
# signal = prefix with spaces as '_' + '_A<n>', e.g. 'Slot-05.Port-01_(Generic)_Fireplace_(1_Maintained_Relay)_A1' (build 2.7552.58;
# it was the module name on 2.7552.39).
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${MODULE_JOIN}                                                                               Relay_State
${RELAYS_ADDRESS}                                                                            Slot-05
${FIREPLACE_SIGNAL_NAME}                                                                     (Generic)_Fireplace_(1_Maintained_Relay)
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
# Versiports of the Excel = 'Slot-04: I/O Ports' on the CP4N.
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${IO_PORTS_SYMBOL}                                                                           I/O Ports


*** Test Cases ***
Negative Verify Rejected Drops Route No Signals And Full Relay Ports Compile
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

    #Step 4 - Drag Fireplace and release it on Versiport 1.
    Close All Notifications
    ${io_port_1}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${io_port_1}
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    01
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0
    Programming Module Count Should Be                                                       0

    #Step 5 - Open the CP4N Versiports slot symbol in the detail view.
    # (The I/O Ports symbol is virtualised: it is scrolled from top to bottom to check every join.)
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    Symbol Should Have No Signals                                                            ${IO_PORTS_SYMBOL}    scroll=${True}

    #Step 6 - Double-click Fireplace, and click OK in the prefix dialog.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}

    #Step 7 - Expand the Programming node.
    ${module_id}=                                                                            Get Programming Module Id    ${RELAY_X1_MODULE}
    # By design (confirmed by user, 7 Dec): new relay/IO modules show the Incomplete sign '*!*' until Make Complete.
    Row Should Be Incomplete                                                                 ${module_id}

    #Step 8 - Look in the Programming node for a logic symbol named Fireplace.
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 9 - Double-click Fireplace seven times, and click OK in each prefix dialog.
    FOR                                                                                      ${_}    IN RANGE    7
        Add IO Relay Device Via Double Click                                                 ${FIREPLACE}    button=OK
    END
    FOR                                                                                      ${port}    IN    02    03    04    05    06    07    08
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    8

    #Step 10 - Open the CP4N Relays slot symbol in the detail view.
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${RELAYS_ADDRESS}.Port-01_${FIREPLACE_SIGNAL_NAME}_A    match=starts
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A8    ${RELAYS_ADDRESS}.Port-08_${FIREPLACE_SIGNAL_NAME}_A    match=starts

    #Step 11 - Press F12 to compile the program.
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}

    #Step 12 - Open each Fireplace module, and compare its signal to the Relays symbol joins.
    @{module_signals}=                                                                       Create List
    FOR                                                                                      ${port}    IN    01    02    03    04    05    06    07    08
        Open Device Module                                                                   ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
        ${signal}=                                                                           Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${RELAYS_ADDRESS}.Port-${port}_${FIREPLACE_SIGNAL_NAME}_A    match=starts
        Append To List                                                                       ${module_signals}    ${signal}
    END
    List Should Not Contain Duplicates                                                       ${module_signals}
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    FOR                                                                                      ${signal}    IN    @{module_signals}
        Signal Join Count Should Be                                                          ${RELAYS_SYMBOL}    ${signal}    1
    END
    Programmed Input Join Count Should Be                                                    ${RELAYS_SYMBOL}    8

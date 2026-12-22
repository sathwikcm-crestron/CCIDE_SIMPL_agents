*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_24
${PROJECT_NAME}                                                                              AGT_853_24
# Stand-in devices (decision): Motorized Screen and Door Sensor are not in the SDK of 2.7552.39; analog IO device =
# 'Generic analog input (Analog Input Control)' (rejected on CP4N, N-4).
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
${ANALOG_SENSOR}                                                                             Generic analog input (Analog Input Control)
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
${ANALOG_SENSOR_ON_PORT}                                                                     (Generic) Generic analog input (Analog Input Control)
# Module names (default prefix in the dialog) and their joins that get the default-logic signals.
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${PREFIX}                                                                                    WestWing_
# The app adds '_A<n>' / '_i<n>' / '_pu-disable<n>' to the prefix (B3-4, N-6).
${RELAY_1_SIGNAL}                                                                            WestWing__A1
${RELAY_2_SIGNAL}                                                                            WestWing__A2
${RELAY_3_SIGNAL}                                                                            WestWing__A3
${VERSIPORT_1_SIGNAL}                                                                        WestWing__i1
${VERSIPORT_1_PU_SIGNAL}                                                                     WestWing__pu-disable1
# Excel "Slot-03 Relay n" = CP4N 'Slot-05: Relays' Port-0n, "Slot-04 Versiport n" = 'Slot-04: I/O Ports' Port-0n.
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${IO_PORTS_SYMBOL}                                                                           I/O Ports


*** Test Cases ***
Project Persistence And Serialization Lifecycle Across Application Relaunch
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Open a solution with CP4N.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Select Device Library Source                                                             ThirdParty

    # Setup - Slot-03 (Relays) has one 1-relay device (Fireplace) on Relay 1. Custom prefix WestWing_.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    ${PREFIX}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}

    # Setup - Slot-03 (Relays) has one 2-relay device (Screen) on Relay 2–3. Custom prefix WestWing_.
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${MOTORIZED_SCREEN}    ${PREFIX}    button=OK
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}

    # Setup - Slot-04 (Versiports) has one Digital IO device on Versiport 1. Custom prefix WestWing_.
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${DOOR_SENSOR}    ${PREFIX}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}

    # Setup - Slot-04 (Versiports) has one Analog IO device on Versiport 2. Custom prefix WestWing_.
    # Known issue: analog IO devices are rejected on CP4N (no prefix dialog, toast "Unable to add device: AI-Port ...", N-4)
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Run Keyword And Continue On Failure                                                      Add IO Relay Device Via Double Click    ${ANALOG_SENSOR}    ${PREFIX}    button=OK
    Close All Notifications
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${IO_PORTS_SLOT}    02    ${ANALOG_SENSOR_ON_PORT}

    # Setup - the default-logic signals carry the prefix WestWing_.
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${RELAY_1_SIGNAL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A2    ${RELAY_2_SIGNAL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A3    ${RELAY_3_SIGNAL}
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    Join Should Show Signal                                                                  ${IO_PORTS_SYMBOL}    i1    ${VERSIPORT_1_SIGNAL}
    Join Should Show Signal                                                                  ${IO_PORTS_SYMBOL}    pu-disable1    ${VERSIPORT_1_PU_SIGNAL}
    Programming Module Count Should Be                                                       3

    #Step 2 - In Crestron Construct, click File → Save Solution (or press Ctrl+S / Cmd+S).
    # (Cmd+S sent by the test tools has no effect, so the toolbar Save is used. The app shows no status-bar message: the
    # saved state is the window title without '*', B4-5.)
    Title Should Show Unsaved Mark
    Save Program Via Toolbar
    Title Should Not Show Unsaved Mark

    #Step 3 - Click File → Close Solution.
    Close Solution Via File Menu                                                             ${SOLUTION_NAME}

    #Step 4 - Exit/close the Crestron Construct application completely. Verify via Task Manager/Activity Monitor that the
    # process has terminated.
    Exit CCIDE And Verify Process Terminated

    #Step 5 - Relaunch Crestron Construct and open the previously saved solution from the Recent Projects list.
    Relaunch CCIDE And Open Recent Solution                                                  ${SOLUTION_NAME}    ${CONTROL_SYSTEM}
    No Dialog Should Be Open
    Toast Should Not Be Shown

    #Step 6 - In the Hardware Tree, expand Processor → Slot-03 (Relay) and Slot-04 (IO).
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    # Known issue: analog IO devices are rejected on CP4N (the analog device of the setup was never added, Versiport 2 is empty)
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${IO_PORTS_SLOT}    02    ${ANALOG_SENSOR_ON_PORT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    2
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    1
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${RELAY_1_SIGNAL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A2    ${RELAY_2_SIGNAL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A3    ${RELAY_3_SIGNAL}
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    Join Should Show Signal                                                                  ${IO_PORTS_SYMBOL}    i1    ${VERSIPORT_1_SIGNAL}
    Join Should Show Signal                                                                  ${IO_PORTS_SYMBOL}    pu-disable1    ${VERSIPORT_1_PU_SIGNAL}

    #Step 7 - In the Programming Tree, expand the Logic Symbols and verify the generated SIMPL modules.
    Programming Module Count Should Be                                                       3
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1
    Module Numbers Should Be Unique
    # (Bound to the hardware joins: each module holds the signal of its slot join.)
    Open Device Module                                                                       ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    Relay_State    ${RELAY_1_SIGNAL}
    Open Device Module                                                                       ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}    ${RELAY_X2_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X2_MODULE}    Relay_1_State    ${RELAY_2_SIGNAL}
    Join Should Show Signal                                                                  ${RELAY_X2_MODULE}    Relay_2_State    ${RELAY_3_SIGNAL}
    Open Device Module                                                                       ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}    ${DIG_INPUT_MODULE}
    Join Should Show Signal                                                                  ${DIG_INPUT_MODULE}    dig_input_1    ${VERSIPORT_1_SIGNAL}

    #Step 8 - Execute Project → Compile Solution (or press F12).
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}
    Build Output Should Show Module Count                                                    3

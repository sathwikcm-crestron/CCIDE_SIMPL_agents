*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_29
${PROJECT_NAME}                                                                              AGT_853_29
# Stand-in device (decision): Door Sensor is not in the SDK of 2.7552.39.
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
# Tree name = '(Generic) <library name>'.
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
# Module name (default prefix in the dialog).
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
@{IO_PORTS}                                                                                  01    02    03    04    05    06    07    08
# Excel "Slot-04 Versiports 1-8" = CP4N 'Slot-04: I/O Ports' Port-01..08.
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
# App text (toast, no dialog) when no I/O port is free and 'Slot-04: I/O Ports' is selected (B4-11).
${NO_IO_ADDRESS_TEXT}                                                                        Unable to add Versatile-Port, no available addresses under I/O Ports


*** Test Cases ***
Double-Click IO Device When All Versiports Are Fully Occupied
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Solution open with CP4N; Slot-04 (Versiport) contains 8 Versiports.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Port Count Should Be                                                                     ${IO_PORTS_SLOT}    8
    Select Device Library Source                                                             ThirdParty
    Device Should Be Listed In Library                                                       ${DOOR_SENSOR}    ThirdParty

    # Setup - Add devices to Versiports 1 through 8 so no free Versiports remain.
    # (A double-click adds to the selected tree row, so the CP4N I/O Ports slot is selected before each add; default prefix.)
    FOR                                                                                      ${port}    IN    @{IO_PORTS}
        Select Tree Row                                                                      ${IO_PORTS_SLOT}
        Add IO Relay Device Via Double Click                                                 ${DOOR_SENSOR}    button=OK
        Device Should Be On Port                                                             ${IO_PORTS_SLOT}    ${port}    ${DOOR_SENSOR_ON_PORT}
    END
    Programming Module Count Should Be                                                       8

    #Step 2 - In the Hardware Tree, verify all 8 ports under Slot-04 (Versiports 1–8) are occupied.
    Occupied Port Count Should Be                                                            ${IO_PORTS_SLOT}    8
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    8
    Port Devices Should Show Icon                                                            ${IO_PORTS_SLOT}    8

    #Step 3 - In the Device Library, double-click an IO device (e.g., Door Sensor or Temperature Sensor).
    # (The app shows a closable toast instead of an error dialog; its text depends on the selected tree row, B4-11.)
    Close All Notifications
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${DOOR_SENSOR}    prefix_dialog=${False}
    Toast Should Be Shown                                                                    ${NO_IO_ADDRESS_TEXT}    close=${False}
    Default Logic Prefix Dialog Should Not Be Shown
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    8
    Programming Module Count Should Be                                                       8
    # Temperature Sensor: Known limitation – not possible on CP4N (analog devices rejected)

    #Step 4 - Click OK to dismiss the dialog.
    # (The toast is closed with its close button.)
    Close All Notifications
    Toast Should Not Be Shown                                                                ${NO_IO_ADDRESS_TEXT}
    No Dialog Should Be Open
    Occupied Port Count Should Be                                                            ${IO_PORTS_SLOT}    8
    FOR                                                                                      ${port}    IN    @{IO_PORTS}
        Device Should Be On Port                                                             ${IO_PORTS_SLOT}    ${port}    ${DOOR_SENSOR_ON_PORT}
    END
    Programming Module Count Should Be                                                       8
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    8
    Module Numbers Should Be Unique

    #Step 5 - Compile Solution (F12).
    # (The dig_input modules are already complete - Make Complete is skipped for them, B3-18; F12 with the toolbar Build
    # as fallback, N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}
    Build Output Should Show Module Count                                                    8

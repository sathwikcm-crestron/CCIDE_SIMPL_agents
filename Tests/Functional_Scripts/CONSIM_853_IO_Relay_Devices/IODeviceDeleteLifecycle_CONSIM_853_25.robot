*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_25
${PROJECT_NAME}                                                                              AGT_853_25
# Stand-in devices (decision): Door Sensor is not in the SDK of 2.7552.39. Occupancy Sensor = third-party
# Occupancy Sensor > Crestron > Io model (B4-6). Analog stand-ins (rejected on CP4N, N-4): 0-10V Light Sensor =
# 'Photocell (Analog Voltage)', Temperature Sensor = 'Generic analog input (Analog Input Control)'.
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
${OCCUPANCY_SENSOR}                                                                          GLS-ODT-C-NS (GLS Occupancy Sensor)
${LIGHT_SENSOR}                                                                              Photocell (Analog Voltage)
${TEMPERATURE_SENSOR}                                                                        Generic analog input (Analog Input Control)
# Tree names = '<manufacturer> <library name>' (the GLS sensor has manufacturer 'Crestron', not '(Generic)').
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
${OCCUPANCY_SENSOR_ON_PORT}                                                                  Crestron GLS-ODT-C-NS (GLS Occupancy Sensor)
${LIGHT_SENSOR_ON_PORT}                                                                      (Generic) Photocell (Analog Voltage)
${TEMPERATURE_SENSOR_ON_PORT}                                                                (Generic) Generic analog input (Analog Input Control)
# Module names (default prefix in the dialog).
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${OCCUPANCY_MODULE}                                                                          dig_input_dry_contact_x1 (cm)
${DOOR_PREFIX}                                                                               Door_
${OCCUPANCY_PREFIX}                                                                          Occ_
${LIGHT_PREFIX}                                                                              Light_
# The app adds '_i<n>' / '_pu-disable<n>' to the prefix (N-6).
${DOOR_SIGNAL}                                                                               Door__i1
${DOOR_PU_SIGNAL}                                                                            Door__pu-disable1
# Excel "Slot-04 Versiport n" = CP4N 'Slot-04: I/O Ports' Port-0n. Digital join [di1] = output join i1 of the I/O Ports
# symbol (+ pu-disable1 filled by the same device); the symbol has no di/an joins (N-6).
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-04.Port-01 Crestron GLS-ODT-C-NS (GLS Occupancy Sensor)'
# (build 2.7552.58; it was the module name on 2.7552.39).
${IO_PORTS_ADDRESS}                                                                          Slot-04
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${IO_PORTS_SYMBOL}                                                                           I/O Ports


*** Test Cases ***
Full Deletion Lifecycle For Digital And Analog IO Devices
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Solution open with CP4N; Slot-04 (Versiport) available.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    ${DOOR_SENSOR}    ${OCCUPANCY_SENSOR}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    # Setup - Add a Digital IO device (Door Sensor) to Versiport 1 (prefix Door_).
    # (A double-click adds to the selected tree row, so the CP4N I/O Ports slot is selected first.)
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${DOOR_SENSOR}    ${DOOR_PREFIX}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    # Expected to fail: New bug (2.7552.58) – I/O device signals not routed to I/O Ports joins ([~UNUSED3~])
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${IO_PORTS_SYMBOL}    i1    ${DOOR_SIGNAL}
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${IO_PORTS_SYMBOL}    pu-disable1    ${DOOR_PU_SIGNAL}

    # Setup - Add an Analog IO device (0-10V Light Sensor) to Versiport 2 (prefix Light_).
    # Known issue: analog IO devices are rejected on CP4N (no prefix dialog, toast "Unable to add device: AI-Port ...", N-4)
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Run Keyword And Continue On Failure                                                      Add IO Relay Device Via Double Click    ${LIGHT_SENSOR}    ${LIGHT_PREFIX}    button=OK
    Close All Notifications
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${IO_PORTS_SLOT}    02    ${LIGHT_SENSOR_ON_PORT}

    # Setup - Verify both modules exist in Programming.
    # (Only the digital module: the analog device cannot be added.)
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1

    #Step 2 - In Hardware Tree, navigate to Slot-04 → Versiport 1, right-click the Door Sensor device, and select Delete
    # (or press Delete).
    Close All Symbol Editors
    Delete Device On Port                                                                    ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}    method=context
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    01
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0

    #Step 3 - In Hardware Tree, navigate to Slot-04 → Versiport 2, right-click the 0-10V Light Sensor device, and select
    # Delete.
    # Known issue: analog IO devices are rejected on CP4N (the Light Sensor of the setup was never added, nothing to delete)
    Run Keyword And Continue On Failure                                                      Delete Device On Port    ${IO_PORTS_SLOT}    02    ${LIGHT_SENSOR_ON_PORT}    method=context
    Run Keyword And Continue On Failure                                                      Port Should Be Empty    ${IO_PORTS_SLOT}    02

    #Step 4 - Open the Programming Tree and inspect the module logic folders.
    Programming Module Count Should Be                                                       0
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    0

    #Step 5 - Open the Slot-04 Symbol detail view in the Logic/Programming view.
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    # Expected to fail: CONSIM-8124 – the deleted Door Sensor leaves its signals on i1 / pu-disable1 of the I/O Ports symbol.
    # (2.7552.58: the New bug above leaves i1 / pu-disable1 empty from the start, so the CONSIM-8124 I/O orphan cannot be
    # checked on this build – these checks pass without proving the fix.)
    Run Keyword And Continue On Failure                                                      Join Should Be Empty    ${IO_PORTS_SYMBOL}    i1
    Run Keyword And Continue On Failure                                                      Join Should Be Empty    ${IO_PORTS_SYMBOL}    pu-disable1
    # Analog join [an_in2]: Known limitation – not possible on CP4N (analog devices rejected)

    #Step 6 - From the Device Library, drag a new Digital IO device (Occupancy Sensor) onto Versiport 1.
    # (Green border = class 'can-drop' on the target row.)
    Close All Symbol Editors
    ${io_port_1}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${OCCUPANCY_SENSOR}    ${io_port_1}
    Target Border Should Be                                                                  ${io_port_1}    can-drop
    Drop Dragged Item
    Default Logic Prefix Should Be                                                           ${IO_PORTS_ADDRESS}.Port-01 ${OCCUPANCY_SENSOR_ON_PORT}
    Handle Default Logic Prefix Dialog                                                       ${OCCUPANCY_PREFIX}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${OCCUPANCY_SENSOR_ON_PORT}
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${OCCUPANCY_MODULE}    1

    #Step 7 - From the Device Library, drag a new Analog IO device (Temperature Sensor) onto Versiport 2.
    # Known issue: analog IO devices are rejected on CP4N (red border 'cant-drop', drop refused, N-4)
    ${io_port_2}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=02
    Start Drag Of IO Relay Device Over Target                                                ${TEMPERATURE_SENSOR}    ${io_port_2}
    Run Keyword And Continue On Failure                                                      Target Border Should Be    ${io_port_2}    can-drop
    Drop Dragged Item
    # (A successful drop opens the prefix dialog: it is answered with OK so the build step can run.)
    Handle Default Logic Prefix Dialog If Shown                                              button=OK    timeout=5s
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${IO_PORTS_SLOT}    02    ${TEMPERATURE_SENSOR_ON_PORT}

    #Step 8 - Execute Project → Compile Solution.
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    # Expected to fail: CONSIM-8124 – the orphan signal 'Door__i1' left on the I/O Ports symbol stops the build with
    # 'Signal "Door__i1" must be specifically declared ...' + FATAL (LGCMCVT140).
    # (2.7552.58: the build passes – no orphan is written because of the New bug in the setup, so this does not prove
    # CONSIM-8124 fixed for I/O.)
    Run Keyword And Continue On Failure                                                      Compile And Verify Success    ${PROJECT_NAME}

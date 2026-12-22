*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_11
${PROJECT_NAME}                                                                              AGT_853_11
# Stand-in devices (decision): Garage Door, Motorized Screen, Door Sensor and Temperature Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
${MOTION_DETECTOR}                                                                           Motion Detector (Dry Contact (Closes on motion))
${TEMPERATURE_SENSOR}                                                                        Generic analog input (Analog Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${GARAGE_DOOR}    ${MOTORIZED_SCREEN}    ${DOOR_SENSOR}    ${MOTION_DETECTOR}
...                                                                                          ${TEMPERATURE_SENSOR}
# A Crestron device that must be listed in the Crestron source.
${CRESTRON_DEVICE}                                                                           CEN-IO-RY-104
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${MOTION_DETECTOR_ON_PORT}                                                                   (Generic) Motion Detector (Dry Contact (Closes on motion))
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${TEMPERATURE_SENSOR_ON_PORT}                                                                (Generic) Generic analog input (Analog Input Control)
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39).
${IO_PORTS_ADDRESS}                                                                          Slot-04
${RELAYS_ADDRESS}                                                                            Slot-05
# Excel "Versiport" = CP4N Slot-04 I/O Ports, "Relay" = Slot-05 Relays.
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${RELAYS_SLOT}                                                                               Slot-05: Relays
# App icons (Excel: "Default Device icon"): every Relay/IO device shows hardware_port.svg, the second port of a 2-relay
# device is 'Port-0N: BLOCKED' with blocked.svg.
${BLOCKED_ICON}                                                                              ./icons/blocked.svg


*** Test Cases ***
Verify The Third Party List Shows Relay And IO Devices With The Default Device Icon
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

    #Step 3 - In the Device Library, select the Crestron source (Device Library Third-Party filter).
    Select Device Library Source                                                             Crestron
    Device Should Be Listed In Library                                                       ${CRESTRON_DEVICE}    Crestron    port_icon=${False}
    Device Should Not Be Listed In Library                                                   ${FIREPLACE}    Crestron

    #Step 4 - Select the Third-Party source (Device Library Third-Party filter).
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 5 - Look at the icon of each of the six devices in the list.
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Library Device Should Show Hardware Port Icon                                        ${device}    ThirdParty
    END

    #Step 6 - Drag Fireplace and drop it on Relay 1.
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${relay_1}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-01 ${FIREPLACE_ON_PORT}

    #Step 7 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Hardware Device Should Show Hardware Port Icon                                           Port-01: ${FIREPLACE_ON_PORT}

    #Step 8 - Double-click Motion Detector.
    Add IO Relay Device Via Double Click                                                     ${MOTION_DETECTOR}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${IO_PORTS_ADDRESS}.Port-01 ${MOTION_DETECTOR_ON_PORT}

    #Step 9 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${MOTION_DETECTOR_ON_PORT}
    Hardware Device Should Show Hardware Port Icon                                           Port-01: ${MOTION_DETECTOR_ON_PORT}

    #Step 10 - Double-click Temperature Sensor.
    # (A double-click adds to the selected tree row, so the I/O Ports slot is selected first.)
    # Known issue: analog IO devices are rejected on CP4N (no prefix dialog, toast "Unable to add device: AI-Port ...", N-4)
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${TEMPERATURE_SENSOR}    prefix_dialog=${False}
    Run Keyword And Continue On Failure                                                      Default Logic Prefix Should Be    ${IO_PORTS_ADDRESS}.Port-02 ${TEMPERATURE_SENSOR_ON_PORT}

    #Step 11 - Click OK.
    # Known issue: analog IO devices are rejected on CP4N (no prefix dialog to confirm, Versiport 2 stays empty)
    Run Keyword And Continue On Failure                                                      Handle Default Logic Prefix Dialog    button=OK
    Close All Notifications
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${IO_PORTS_SLOT}    02    ${TEMPERATURE_SENSOR_ON_PORT}
    Run Keyword And Continue On Failure                                                      Hardware Device Should Show Hardware Port Icon    Port-02: ${TEMPERATURE_SENSOR_ON_PORT}

    #Step 12 - Drag Motorized Screen and drop it on Relay 2, and click OK in the prefix dialog.
    # (Relay 3 = 'Port-03: BLOCKED', the second port of the 2-relay device.)
    ${relay_2}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=02
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${relay_2}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-02 ${MOTORIZED_SCREEN_ON_PORT}
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}

    #Step 13 - Look at the icons under Relay 2 and Relay 3.
    Hardware Device Should Show Hardware Port Icon                                           Port-02: ${MOTORIZED_SCREEN_ON_PORT}
    Hardware Row Icon Should Be                                                              Port-03: BLOCKED    ${BLOCKED_ICON}

    #Step 14 - Select the Crestron source again (Device Library Third-Party filter).
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Not Be Listed In Library                                               ${device}    Crestron
    END

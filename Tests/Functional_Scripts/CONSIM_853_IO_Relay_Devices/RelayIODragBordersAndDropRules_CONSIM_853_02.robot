*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_02
${PROJECT_NAME}                                                                              AGT_853_02
# Stand-in devices (decision): Garage Door, Motorized Screen, Door Sensor and Temperature Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
${TEMPERATURE_SENSOR}                                                                        Generic analog input (Analog Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${DOOR_SENSOR}    ${GARAGE_DOOR}
...                                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))    Motion Detector (Dry Contact (Closes on motion))
...                                                                                          Generic analog input (Analog Input Control)
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
${TEMPERATURE_SENSOR_ON_PORT}                                                                (Generic) Generic analog input (Analog Input Control)
${HARDWARE_ROW}                                                                              Hardware: CP4N
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
# Excel "Versiport" = CP4N Slot-04 I/O Ports, "Relay" = Slot-05 Relays.
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${RELAYS_SLOT}                                                                               Slot-05: Relays


*** Test Cases ***
Verify Drag Borders And Drop Rules For Relay Digital IO And Analog IO Devices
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

    #Step 4 - Drag Fireplace over Relay 1 of the CP4N Relays slot, and do not release the mouse.
    # (Green border = class 'can-drop' on the target row; the app draws the border on the target, not on the name.)
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${relay_1}
    Target Border Should Be                                                                  ${relay_1}    can-drop

    #Step 5 - Release the mouse on Relay 1, and click OK in the prefix dialog.
    Drop Dragged Item
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}

    #Step 6 - Drag Door Sensor over Versiport 1, and do not release the mouse.
    ${versiport_1}=                                                                          Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${DOOR_SENSOR}    ${versiport_1}
    Target Border Should Be                                                                  ${versiport_1}    can-drop

    #Step 7 - Release the mouse on Versiport 1, and click OK in the prefix dialog.
    Drop Dragged Item
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}

    #Step 8 - Drag Temperature Sensor and drop it on Versiport 2.
    # Known issue: analog IO devices are rejected on CP4N (drop refused, no prefix dialog, N-4)
    ${versiport_2}=                                                                          Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=02
    Drop IO Relay Device On Target                                                           ${TEMPERATURE_SENSOR}    ${versiport_2}    prefix_dialog=${False}
    Run Keyword And Continue On Failure                                                      Default Logic Prefix Dialog Should Be Shown

    #Step 9 - Click OK.
    # Known issue: analog IO devices are rejected on CP4N (no prefix dialog to confirm, Versiport 2 stays empty)
    Run Keyword And Continue On Failure                                                      Handle Default Logic Prefix Dialog    button=OK
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${IO_PORTS_SLOT}    02    ${TEMPERATURE_SENSOR_ON_PORT}

    #Step 10 - Drag Garage Door over Relay 1, which holds Fireplace.
    # (Red border = class 'cant-drop' on the target row.)
    ${relay_1_used}=                                                                         Get IO Relay Locator    device_on_port_drop_target    parent=${RELAYS_SLOT}    port=01
    ...                                                                                      device=${FIREPLACE_ON_PORT}
    Start Drag Of IO Relay Device Over Target                                                ${GARAGE_DOOR}    ${relay_1_used}
    Target Border Should Be                                                                  ${relay_1_used}    cant-drop

    #Step 11 - Release the mouse on Relay 1.
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    1

    #Step 12 - Drag Garage Door over the project root node.
    # By design (confirmed by user, 6 Dec): the Solution Explorer root never shows a drag border for any device.
    ${project_root}=                                                                         Get IO Relay Locator    project_root_drop_target    project_name=${PROJECT_NAME}
    Start Drag Of IO Relay Device Over Target                                                ${GARAGE_DOOR}    ${project_root}
    Target Should Have No Border                                                             ${project_root}

    #Step 13 - Drag Garage Door over the CP4N processor node.
    ${processor}=                                                                            Get IO Relay Locator    row_drop_target    row_id=${HARDWARE_ROW}
    Move Drag To Target                                                                      ${processor}
    Target Border Should Be                                                                  ${processor}    cant-drop

    #Step 14 - Release the mouse on the CP4N processor node.
    # (3 added devices in Excel include the Temperature Sensor of steps 8-9, which CP4N rejects -> 2 devices.)
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    1
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    1
    Ethernet Device Count Should Be                                                          0

    #Step 15 - Expand the Programming node.
    # (One module per added device: 2, see step 14.)
    Programming Module Count Should Be                                                       2

    #Step 16 - Drag Garage Door over the Ethernet node (Add Devices — drag border and drop rules)
    ${ethernet}=                                                                             Get IO Relay Locator    row_drop_target    row_id=${ETHERNET_SLOT}
    Start Drag Of IO Relay Device Over Target                                                ${GARAGE_DOOR}    ${ethernet}
    Target Border Should Be                                                                  ${ethernet}    cant-drop

    #Step 17 - Release the mouse on the Ethernet node (Add Devices — drag border and drop rules)
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Ethernet Device Count Should Be                                                          0
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    1

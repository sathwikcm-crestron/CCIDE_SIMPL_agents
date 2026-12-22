*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_12
${PROJECT_NAME}                                                                              AGT_853_12
# Stand-in devices (decision): Garage Door, Motorized Screen, Door Sensor and Temperature Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
${TEMPERATURE_SENSOR}                                                                        Generic analog input (Analog Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    Generic relay-controlled device (One LOW-Voltage Relay)
...                                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))    ${DOOR_SENSOR}
...                                                                                          Generic analog input (Analog Input Control)    Motion Detector (Dry Contact (Closes on motion))
# Tree name = '(Generic) <library name>'.
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${HARDWARE_ROW}                                                                              Hardware: CP4N
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
${COM_SLOT}                                                                                  Slot-03: COM Ports
# Excel "Versiport" = CP4N Slot-04 I/O Ports; Excel "Slot-03 -> Relay 1" = Slot-05 Relays Port-01 (Slot-03 is COM Ports).
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${RELAYS_SLOT}                                                                               Slot-05: Relays


*** Test Cases ***
Negative Library Source Isolation Invalid Node Drag Borders And Cross Slot Type Rejections
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Create a new Construct SIMPL program selecting the CP4N 4-Series control system; click Create.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree

    #Step 2 - In the Device Library, select the Crestron source filter. Inspect the device catalog.
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Not Be Listed In Library                                               ${device}    Crestron
    END

    #Step 3 - Select the Third-Party source filter. Inspect the catalog.
    # (App icon of every Relay/IO device = hardware_port.svg; Excel: "Default Device icons".)
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
        Library Device Should Show Hardware Port Icon                                        ${device}    ThirdParty
    END
    ${type_folders}=                                                                         Get Third-Party Type Folder Count

    #Step 4 - Rapidly toggle between Crestron and Third-Party sources 3 times.
    # (No lag = each switch within 5 s; consistent = same number of type folders and all six devices every time.)
    FOR                                                                                      ${_}    IN RANGE    3
        ${start}=                                                                            Start Action Timer
        Select Device Library Source                                                         Crestron
        Elapsed Should Be Within                                                             ${start}    action=Switch to Crestron
        ${start}=                                                                            Start Action Timer
        Select Device Library Source                                                         ThirdParty
        Elapsed Should Be Within                                                             ${start}    action=Switch to Third-Party
        Third-Party Type Folder Count Should Be                                              ${type_folders}
        FOR                                                                                  ${device}    IN    @{RELAY_IO_DEVICES}
            Device Should Be Listed In Library                                               ${device}    ThirdParty
        END
    END

    #Step 5 - Drag Fireplace (1-Relay) from the library over the project root node without releasing.
    # By design (confirmed by user, 6 Dec): the Solution Explorer root never shows a drag border for any device.
    ${project_root}=                                                                         Get IO Relay Locator    project_root_drop_target    project_name=${PROJECT_NAME}
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${project_root}
    Target Should Have No Border                                                             ${project_root}

    #Step 6 - Move the dragged cursor over the CP4N processor node.
    ${processor}=                                                                            Get IO Relay Locator    row_drop_target    row_id=${HARDWARE_ROW}
    Move Drag To Target                                                                      ${processor}
    Target Border Should Be                                                                  ${processor}    cant-drop

    #Step 7 - Move the dragged cursor over the CP4N COM slot.
    ${com_slot}=                                                                             Get IO Relay Locator    row_drop_target    row_id=${COM_SLOT}
    Move Drag To Target                                                                      ${com_slot}
    Target Border Should Be                                                                  ${com_slot}    cant-drop

    #Step 8 - Move the dragged cursor over the Ethernet node and release the mouse.
    ${ethernet}=                                                                             Get IO Relay Locator    row_drop_target    row_id=${ETHERNET_SLOT}
    Move Drag To Target                                                                      ${ethernet}
    Target Border Should Be                                                                  ${ethernet}    cant-drop
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Ethernet Device Count Should Be                                                          0
    Programming Module Count Should Be                                                       0

    #Step 9 - Drag Fireplace (1-Relay) over Slot-04 → Versiport 1 and release the mouse.
    ${versiport_1}=                                                                          Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${versiport_1}
    Target Border Should Be                                                                  ${versiport_1}    cant-drop
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    01
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0

    #Step 10 - Drag Door Sensor (Digital IO) over Slot-03 → Relay 1 and release the mouse.
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${DOOR_SENSOR}    ${relay_1}
    Target Border Should Be                                                                  ${relay_1}    cant-drop
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0

    #Step 11 - Drag Temperature Sensor (Analog IO) over Slot-03 → Relay 1 and release the mouse.
    # Known issue: analog IO devices are rejected on CP4N (rejected on every target, N-4; the Excel expects a rejection
    # here, so these checks may pass)
    Start Drag Of IO Relay Device Over Target                                                ${TEMPERATURE_SENSOR}    ${relay_1}
    Run Keyword And Continue On Failure                                                      Target Border Should Be    ${relay_1}    cant-drop
    Drop Dragged Item
    Run Keyword And Continue On Failure                                                      Default Logic Prefix Dialog Should Not Be Shown
    Run Keyword And Continue On Failure                                                      Port Should Be Empty    ${RELAYS_SLOT}    01
    Run Keyword And Continue On Failure                                                      Port Device Count Should Be    ${RELAYS_SLOT}    0

    #Step 12 - Double-click Door Sensor (Digital IO) in the Device Library. Click OK in the prefix dialog.
    Add IO Relay Device Via Double Click                                                     ${DOOR_SENSOR}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1

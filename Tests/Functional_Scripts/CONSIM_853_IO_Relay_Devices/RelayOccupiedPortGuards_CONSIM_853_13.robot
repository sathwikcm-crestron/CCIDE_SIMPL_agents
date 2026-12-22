*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_13
${PROJECT_NAME}                                                                              AGT_853_13
# Stand-in devices (decision): Garage Door and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${GARAGE_DOOR}    ${DOOR_SENSOR}
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
# Module names (default prefix in the dialog).
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
# Excel "Slot-03 Relay n" = CP4N 'Slot-05: Relays' Port-0n, "Versiports / Slot-04" = 'Slot-04: I/O Ports'.
${RELAYS_SLOT}                                                                               Slot-05: Relays
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
# App text with 'Slot-05: Relays' selected (Excel: "No available IO slots are available for this device", B3-2).
${NO_SLOT_TEXT}                                                                              Unable to add Relay, no available addresses under Relays


*** Test Cases ***
Negative Occupied Port Guards Full Card Drop Rejection And System Error Prompts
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

    # Setup - Device Library open with Third-Party filter selected.
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 2 - Drag Garage Door (1 Momentary Relay) onto Slot-03 → Relay 1. Click OK in the prefix dialog.
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Drop IO Relay Device On Target                                                           ${GARAGE_DOOR}    ${relay_1}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${GARAGE_DOOR_ON_PORT}

    #Step 3 - Drag Fireplace over Relay 1 (occupied port) and hold without releasing.
    # (Red border = class 'cant-drop' on the target row.)
    ${relay_1_used}=                                                                         Get IO Relay Locator    device_on_port_drop_target    parent=${RELAYS_SLOT}    port=01
    ...                                                                                      device=${GARAGE_DOOR_ON_PORT}
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${relay_1_used}
    Target Border Should Be                                                                  ${relay_1_used}    cant-drop

    #Step 4 - Release the mouse over Relay 1.
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    No Dialog Should Be Open
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${GARAGE_DOOR_ON_PORT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    1
    Programming Module Count Should Be                                                       1

    #Step 5 - Double-click Fireplace 6 times in succession, clicking OK in each prefix dialog.
    # (A double-click adds to the selected tree row: the CP4N Relays slot is selected first, then each new device row is
    # selected, so the next one goes to the next port.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    FOR                                                                                      ${_}    IN RANGE    6
        Add IO Relay Device Via Double Click                                                 ${FIREPLACE}    button=OK
    END
    FOR                                                                                      ${port}    IN    02    03    04    05    06    07
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    08

    #Step 6 - Drag Garage Door over Relay 8 (the last free port) and hold without releasing.
    # (Green border = class 'can-drop' on the target row.)
    ${relay_8}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=08
    Start Drag Of IO Relay Device Over Target                                                ${GARAGE_DOOR}    ${relay_8}
    Target Border Should Be                                                                  ${relay_8}    can-drop

    #Step 7 - Release the mouse on Relay 8 and click OK in the prefix dialog.
    Drop Dragged Item
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    08    ${GARAGE_DOOR_ON_PORT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    8

    #Step 8 - Inspect the icons across Relays 1 through 8 in the Hardware Tree.
    # (Every Relay/IO device uses the hardware port icon 'hardware_port.svg' of the app, N-1.)
    Port Devices Should Show Icon                                                            ${RELAYS_SLOT}    8

    #Step 9 - Drag Fireplace over the CP4N Relays slot header node (full card drop).
    ${relays_node}=                                                                          Get IO Relay Locator    row_drop_target    row_id=${RELAYS_SLOT}
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${relays_node}
    Target Border Should Be                                                                  ${relays_node}    cant-drop

    #Step 10 - Release the mouse on the CP4N Relays slot header node.
    # (The app also shows the no-slot toast here, B3-1; it is closed before the next step.)
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    No Dialog Should Be Open
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Programming Module Count Should Be                                                       8
    Close All Notifications

    #Step 11 - In the Device Library, double-click Fireplace (attempting to add a 9th relay device).
    # (The app shows a closable toast instead of a dialog; its text depends on the selected tree row, so the CP4N Relays
    # slot is selected first, B3-2.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix_dialog=${False}
    Default Logic Prefix Dialog Should Not Be Shown
    Toast Should Be Shown                                                                    ${NO_SLOT_TEXT}    close=${False}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Programming Module Count Should Be                                                       8

    #Step 12 - Click OK to dismiss the dialog.
    # (The toast is closed with its close button.)
    Close All Notifications
    Toast Should Not Be Shown                                                                ${NO_SLOT_TEXT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    8
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0
    Programming Module Count Should Be                                                       8

    #Step 13 - Drag Door Sensor slowly across the Relays slot header, the Ethernet node, and the Versiports slot header
    # without releasing.
    # (Only the row under the drag holds a border class, B3-3.)
    ${ethernet_node}=                                                                        Get IO Relay Locator    row_drop_target    row_id=${ETHERNET_SLOT}
    ${io_ports_node}=                                                                        Get IO Relay Locator    row_drop_target    row_id=${IO_PORTS_SLOT}
    ${door_sensor_item}=                                                                     Get IO Relay Library Device XPath    ${DOOR_SENSOR}
    @{borders}=                                                                              Drag Hover Across Rows    ${door_sensor_item}    ${relays_node}    ${ethernet_node}    ${io_ports_node}
    @{expected_borders}=                                                                     Create List    cant-drop    cant-drop    can-drop
    Lists Should Be Equal                                                                    ${borders}    ${expected_borders}
    ...                                                                                      msg=Borders over Relays, Ethernet and Versiports: ${borders}, expected ${expected_borders}.
    Target Should Have No Border                                                             ${relays_node}
    Target Should Have No Border                                                             ${ethernet_node}

    #Step 14 - Release the mouse on the Versiports slot header. Click OK in the prefix dialog.
    Drop Dragged Item
    Default Logic Prefix Should Be                                                           ${DIG_INPUT_MODULE}
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}

    #Step 15 - Drag Fireplace slowly across Relay 8, the Versiports slot, and the Ethernet node without releasing.
    ${relay_8_used}=                                                                         Get IO Relay Locator    device_on_port_drop_target    parent=${RELAYS_SLOT}    port=08
    ...                                                                                      device=${GARAGE_DOOR_ON_PORT}
    ${fireplace_item}=                                                                       Get IO Relay Library Device XPath    ${FIREPLACE}
    @{borders}=                                                                              Drag Hover Across Rows    ${fireplace_item}    ${relay_8_used}    ${io_ports_node}    ${ethernet_node}
    @{expected_borders}=                                                                     Create List    cant-drop    cant-drop    cant-drop
    Lists Should Be Equal                                                                    ${borders}    ${expected_borders}
    ...                                                                                      msg=Borders over Relay 8, Versiports and Ethernet: ${borders}, expected ${expected_borders}.

    #Step 16 - Release the mouse on the Ethernet node.
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    No Dialog Should Be Open
    Ethernet Device Count Should Be                                                          0
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    1

    #Step 17 - Expand the Programming tree node and count the generated modules.
    # (The relay modules show '*!*' until Make Complete; that comes from the valid adds. The count shows that no rejected
    # drop left a module.)
    Programming Module Count Should Be                                                       9
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    8
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1
    Module Numbers Should Be Unique

    #Step 18 - Compile Solution (F12).
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}
    Build Output Should Show Module Count                                                    9

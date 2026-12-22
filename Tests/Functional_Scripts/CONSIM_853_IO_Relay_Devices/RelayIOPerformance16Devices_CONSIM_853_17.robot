*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_17
${PROJECT_NAME}                                                                              AGT_853_17
# Stand-in devices (decision): Garage Door, Motorized Screen, Door Sensor and Temperature Sensor are not in the SDK of
# 2.7552.39. CP4N rejects the analog stand-in (N-4): its steps are written as "Known issue" steps (user, 9 Dec).
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
${TEMPERATURE_SENSOR}                                                                        Generic analog input (Analog Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${GARAGE_DOOR}    ${MOTORIZED_SCREEN}    ${DOOR_SENSOR}    ${TEMPERATURE_SENSOR}
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
# Module names (default prefix in the dialog) and the module join that gets the default-logic signal.
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${MODULE_JOIN}                                                                               Relay_State
${PERF_PREFIX}                                                                               Perf_
${STRESS_PREFIX}                                                                             Stress_
# Digital input n = output join i<n> of the I/O Ports symbol. Default signal (build 2.7552.58) = default prefix
# '<Full Address> <tree name>' with spaces replaced by '_' + '_i<n>'.
${DOOR_SENSOR_PORT_08_SIGNAL}                                                                Slot-04.Port-08_(Generic)_Generic_digital_input_(Digital_Input_Control)_i8
# Excel "Slot-03 Relay n" = CP4N 'Slot-05: Relays' Port-0n, "Versiports / Slot-04" = 'Slot-04: I/O Ports'.
${HARDWARE_ROW}                                                                              Hardware: CP4N
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
${COM_SLOT}                                                                                  Slot-03: COM Ports
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${IO_PORTS_SYMBOL}                                                                           I/O Ports
# App texts (Excel: dialog "No available IO slots are available for this device", B3-1 / B3-2).
${RELAYS_FULL_TEXT}                                                                          Unable to add Relay, no available addresses under Relays
${NO_LOCATION_TEXT}                                                                          Unable to add device: Relay. Program has no available locations of type: Fixed


*** Test Cases ***
Performance And UI Responsiveness Single And Multi Relay IO Operations Under Empty And 16 Device Load
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Create a new Construct SIMPL program selecting the CP4N 4-Series control system; fill in all required fields
    # and click Create.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree

    #Step 2 - In the Device Library, select the Third-Party source filter.
    # (Default Device icon = 'hardware_port.svg', the icon of every Relay/IO device in the app, N-1.)
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 3 - Drag Fireplace over Slot-03 → Relay 1 and hold without releasing.
    # (Green border = class 'can-drop' on the target row; old toasts are closed first, B2-7.)
    Close All Notifications
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${relay_1}
    Target Border Should Be                                                                  ${relay_1}    can-drop

    #Step 4 - Move the dragged cursor over the Ethernet node and COM slot without releasing.
    # (Red border = class 'cant-drop'.)
    ${ethernet_node}=                                                                        Get IO Relay Locator    row_drop_target    row_id=${ETHERNET_SLOT}
    ${com_node}=                                                                             Get IO Relay Locator    row_drop_target    row_id=${COM_SLOT}
    Move Drag To Target                                                                      ${ethernet_node}
    Target Border Should Be                                                                  ${ethernet_node}    cant-drop
    Move Drag To Target                                                                      ${com_node}
    Target Border Should Be                                                                  ${com_node}    cant-drop

    #Step 5 - Release the mouse on the Ethernet node.
    Move Drag To Target                                                                      ${ethernet_node}
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    No Dialog Should Be Open
    Toast Should Not Be Shown
    Ethernet Device Count Should Be                                                          0
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Programming Module Count Should Be                                                       0

    #Step 6 - Double-click Fireplace (1 Maintained Relay). In the "Enter Default Logic Signal Prefix" dialog, click Cancel.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix_dialog=${False}
    Close Default Logic Prefix Dialog Within                                                 CANCEL
    # By design (confirmed by user, 7 Dec): CANCEL only skips the signal prefix; the device and its module are still added.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    # (Recalculated, plan 853_17: a cancelled add is one undo step (B2-8); Undo removes it so Relay 1 is free again.)
    Undo Via Toolbar                                                                         times=1
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Programming Module Count Should Be                                                       0

    #Step 7 - Drag Fireplace and drop it onto Relay 1. In the prefix dialog, replace the default prefix with Perf_ and
    # click OK.
    # (No UI freezing = the device shows within 5 s of the drop.)
    Add IO Relay Device Within                                                               ${FIREPLACE}    ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    prefix=${PERF_PREFIX}
    ...                                                                                      method=drop    target_xpath=${relay_1}
    Programming Module Count Should Be                                                       1
    Open Device Module                                                                       ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    # Once (unconfirmed, plan 853_17 B3-17) the module got the default signal instead of 'Perf__A1' after a cancelled add
    # + Undo; a failure here is that finding.
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PERF_PREFIX}    match=starts
    Run Keyword And Continue On Failure                                                      Symbol Signals Should Start With    ${RELAY_X1_MODULE}    ${PERF_PREFIX}

    #Step 8 - Press Ctrl+Z (Windows) or Cmd+Z (macOS) to trigger Undo.
    # (Toolbar Undo with the tree focused; the Cmd+Z key sent by the test tools has no effect.)
    ${start}=                                                                                Start Action Timer
    Undo Via Toolbar                                                                         times=1
    Elapsed Should Be Within                                                                 ${start}    action=Undo
    # By design (confirmed by dev, 7 Dec – Undo not fully delivered yet): one device add is 2 undo steps.
    # The 1st Undo removes only the default-logic signals; the device and its module stay until the 2nd Undo.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    # (Recalculated, plan 853_17: a second Undo removes the device and its module.)
    Undo Via Toolbar                                                                         times=1
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Programming Module Count Should Be                                                       0

    #Step 9 - Double-click Fireplace and accept the default prefix dialog.
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Within                                                               ${FIREPLACE}    ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1

    #Step 10 - Drag Garage Door from the library and drop it onto the CP4N Relays slot header node (not on an individual
    # port). Click OK in the prefix dialog.
    ${relays_node}=                                                                          Get IO Relay Locator    row_drop_target    row_id=${RELAYS_SLOT}
    Add IO Relay Device Within                                                               ${GARAGE_DOOR}    ${RELAYS_SLOT}    02    ${GARAGE_DOOR_ON_PORT}
    ...                                                                                      method=drop    target_xpath=${relays_node}

    #Step 11 - Double-click Fireplace 5 times in succession, clicking OK in each prefix dialog to populate Relays 3
    # through 7.
    FOR                                                                                      ${port}    IN    03    04    05    06    07
        Select Tree Row                                                                      ${RELAYS_SLOT}
        Add IO Relay Device Within                                                           ${FIREPLACE}    ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END

    #Step 12 - Double-click Fireplace to allocate Relay 8 (the 8th relay port). In the prefix dialog, replace the prefix
    # with Stress_ and click OK.
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Within                                                               ${FIREPLACE}    ${RELAYS_SLOT}    08    ${FIREPLACE_ON_PORT}    prefix=${STRESS_PREFIX}
    Open Device Module                                                                       ${RELAYS_SLOT}    08    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    ${relay_8_signal}=                                                                       Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${STRESS_PREFIX}    match=starts
    Symbol Signals Should Start With                                                         ${RELAY_X1_MODULE}    ${STRESS_PREFIX}
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A8    ${relay_8_signal}
    Close All Symbol Editors
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    8
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8

    #Step 13 - Double-click Door Sensor 8 times in succession, clicking OK in each prefix dialog.
    # (The I/O Ports slot is selected before each double-click, so each Door Sensor goes to the next free Versiport.)
    FOR                                                                                      ${port}    IN    01    02    03    04    05    06    07    08
        Select Tree Row                                                                      ${IO_PORTS_SLOT}
        Add IO Relay Device Within                                                           ${DOOR_SENSOR}    ${IO_PORTS_SLOT}    ${port}    ${DOOR_SENSOR_ON_PORT}
    END
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    8
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Programming Module Count Should Be                                                       16

    #Step 14 - Drag Garage Door over Relay 4 (occupied port).
    ${relay_4_used}=                                                                         Get IO Relay Locator    device_on_port_drop_target    parent=${RELAYS_SLOT}    port=04
    ...                                                                                      device=${FIREPLACE_ON_PORT}
    Start Drag Of IO Relay Device Over Target                                                ${GARAGE_DOOR}    ${relay_4_used}
    Target Border Should Be                                                                  ${relay_4_used}    cant-drop
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    04    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       16

    #Step 15 - Drag Temperature Sensor over the full Versiports slot header node.
    # Known issue: analog IO devices are rejected on CP4N (rejected on every target, N-4; the Excel expects a red border
    # and a rejection here, so these checks may pass)
    ${io_ports_node}=                                                                        Get IO Relay Locator    row_drop_target    row_id=${IO_PORTS_SLOT}
    Start Drag Of IO Relay Device Over Target                                                ${TEMPERATURE_SENSOR}    ${io_ports_node}
    Run Keyword And Continue On Failure                                                      Target Border Should Be    ${io_ports_node}    cant-drop
    Drop Dragged Item
    Run Keyword And Continue On Failure                                                      Default Logic Prefix Dialog Should Not Be Shown
    Run Keyword And Continue On Failure                                                      Port Device Count Should Be    ${IO_PORTS_SLOT}    8
    Run Keyword And Continue On Failure                                                      Programming Module Count Should Be    16

    #Step 16 - Drag Garage Door over the CP4N COM slot and Relays slot header node.
    # (The drop on the full Relays header is refused with a toast of the app, B3-1.)
    Close All Notifications
    ${garage_door_item}=                                                                     Get IO Relay Library Device XPath    ${GARAGE_DOOR}
    @{borders}=                                                                              Drag Hover Across Rows    ${garage_door_item}    ${com_node}    ${relays_node}
    @{expected_borders}=                                                                     Create List    cant-drop    cant-drop
    Lists Should Be Equal                                                                    ${borders}    ${expected_borders}
    ...                                                                                      msg=Borders over COM and Relays: ${borders}, expected ${expected_borders}.
    Drop Dragged Item
    Toast Should Be Shown                                                                    ${RELAYS_FULL_TEXT}    close=${False}
    Default Logic Prefix Dialog Should Not Be Shown
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Programming Module Count Should Be                                                       16
    Close All Notifications

    #Step 17 - Double-click Fireplace in the Device Library (attempting to add a 17th device when all 16 ports are full).
    # (The app shows a closable toast instead of a dialog; its text depends on the selected tree row, B3-2.)
    Select Tree Row                                                                          ${HARDWARE_ROW}
    ${fireplace_item}=                                                                       Get IO Relay Library Device XPath    ${FIREPLACE}
    ${start}=                                                                                Start Action Timer
    Safe Double Click Element                                                                ${fireplace_item}
    Toast Should Be Shown                                                                    ${NO_LOCATION_TEXT}    close=${False}
    Elapsed Should Be Within                                                                 ${start}    action=Double-click until the no-slot message
    Default Logic Prefix Dialog Should Not Be Shown
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    8

    #Step 18 - Click OK to dismiss the dialog.
    # (The toast is closed with its close button.)
    ${start}=                                                                                Start Action Timer
    Close All Notifications
    Elapsed Should Be Within                                                                 ${start}    action=Close the no-slot message
    Toast Should Not Be Shown                                                                ${NO_LOCATION_TEXT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    8
    Programming Module Count Should Be                                                       16

    #Step 19 - In the Hardware Tree, select Door Sensor under Versiport 8 and press the DELETE key.
    Delete Device On Port                                                                    ${IO_PORTS_SLOT}    08    ${DOOR_SENSOR_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    08
    Programming Module Count Should Be                                                       15

    #Step 20 - Press Ctrl+Z / Cmd+Z (Undo).
    # (Delete = one undo step, B2-8.)
    ${start}=                                                                                Start Action Timer
    Undo Via Toolbar                                                                         times=1
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    08    ${DOOR_SENSOR_ON_PORT}
    Elapsed Should Be Within                                                                 ${start}    action=Undo of the delete
    Programming Module Count Should Be                                                       16
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    8
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    # Expected to fail: New bug (2.7552.58) – I/O device signals not routed to I/O Ports joins ([~UNUSED3~]): i8 stays
    # empty. Same check, only continued so the later steps still run.
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${IO_PORTS_SYMBOL}    i8    ${DOOR_SENSOR_PORT_08_SIGNAL}
    Close All Symbol Editors

    #Step 21 - Press Ctrl+Y / Cmd+Shift+Z (Redo).
    ${start}=                                                                                Start Action Timer
    Redo Via Toolbar                                                                         times=1
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    08
    Elapsed Should Be Within                                                                 ${start}    action=Redo of the delete
    Programming Module Count Should Be                                                       15

    #Step 22 - Double-click Door Sensor. In the prefix dialog, click Cancel.
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${DOOR_SENSOR}    prefix_dialog=${False}
    Close Default Logic Prefix Dialog Within                                                 CANCEL
    # By design (confirmed by user, 7 Dec): CANCEL only skips the signal prefix; the device and its module are still added.
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    08    ${DOOR_SENSOR_ON_PORT}
    Programming Module Count Should Be                                                       16
    # (Recalculated, plan 853_17: one Undo removes the cancelled add, so Versiport 8 is free again.)
    Undo Via Toolbar                                                                         times=1
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    08
    Programming Module Count Should Be                                                       15

    #Step 23 - Double-click Door Sensor and click OK in the prefix dialog.
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Within                                                               ${DOOR_SENSOR}    ${IO_PORTS_SLOT}    08    ${DOOR_SENSOR_ON_PORT}
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    8
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Programming Module Count Should Be                                                       16

    #Step 24 - In the Hardware Tree under Slot-03, select Fireplace under Relay 1 and press DELETE. Then select Garage
    # Door under Relay 2 and press DELETE.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    method=key
    Delete Device On Port                                                                    ${RELAYS_SLOT}    02    ${GARAGE_DOOR_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    02
    FOR                                                                                      ${port}    IN    03    04    05    06    07    08
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Programming Module Count Should Be                                                       14

    #Step 25 - In the Device Library, locate the 2-Relay device (Motorized Screen). Drag and drop it onto Relay 1. Click
    # OK in the prefix dialog.
    # (The app skips the prefix dialog when the Relays symbol has no empty join: the deleted devices left their signals on
    # A1/A2, B2-1 / B2-2.)
    Add IO Relay Device Within                                                               ${MOTORIZED_SCREEN}    ${RELAYS_SLOT}    01    ${MOTORIZED_SCREEN_ON_PORT}    dialog=optional
    ...                                                                                      method=drop    target_xpath=${relay_1}
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    01    ${MOTORIZED_SCREEN_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1
    Programming Module Count Should Be                                                       15

    #Step 26 - Right-click Motorized Screen under Relay 1 and select Delete.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    01    ${MOTORIZED_SCREEN_ON_PORT}    method=context
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    02
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    0
    Programming Module Count Should Be                                                       14

    #Step 27 - Double-click Fireplace twice, clicking OK in each dialog.
    # (No prefix dialog when no empty join is left, see step 25.)
    FOR                                                                                      ${port}    IN    01    02
        Select Tree Row                                                                      ${RELAYS_SLOT}
        Add IO Relay Device Within                                                           ${FIREPLACE}    ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}    dialog=optional
    END
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    8
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    8
    Programming Module Count Should Be                                                       16

    #Step 28 - Compile Solution (F12).
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    # Expected to fail: Need to raise a bug 4 (2.7552.58) – after the I/O delete/Undo/Redo and cancelled add/Undo of steps
    # 19-23 two modules get the same number (S-19 dig_input + S-19 Generic Relay Control) and the build crashes:
    # KeyNotFoundException in PropagateModuleInfosToEmbeddedModules + 'Index was outside the bounds of the array'.
    # (On 2.7552.39 it failed with CONSIM-8124: orphan i8/pu-disable8 signals -> FATAL LGCMCVT140.)
    Run Keyword And Continue On Failure                                                      Compile And Verify Success    ${PROJECT_NAME}
    Run Keyword And Continue On Failure                                                      Build Output Should Show Module Count    16

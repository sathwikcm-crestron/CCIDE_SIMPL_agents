*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_14
${PROJECT_NAME}                                                                              AGT_853_14
${CARD}                                                                                      CEN-IO-RY-104
# Stand-in devices (decision): Garage Door, Motorized Screen, Door Sensor and Temperature Sensor are not in the SDK of
# 2.7552.39. CP4N rejects the analog stand-in (N-4): its steps are written as "Known issue" steps (user, 9 Dec).
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
${TEMPERATURE_SENSOR}                                                                        Generic analog input (Analog Input Control)
${MOTION_DETECTOR}                                                                           Motion Detector (Dry Contact (Closes on motion))
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${GARAGE_DOOR}    ${MOTORIZED_SCREEN}    ${DOOR_SENSOR}    ${TEMPERATURE_SENSOR}
...                                                                                          ${MOTION_DETECTOR}
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
${TEMPERATURE_SENSOR_ON_PORT}                                                                (Generic) Generic analog input (Analog Input Control)
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-02.IP-ID-A5.Port-01 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39). Signal = prefix with spaces as '_' + '_<join>'. The IP-ID is read from the tree.
# Module names, the module join that gets the default-logic signal and the signal names.
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${MODULE_JOIN}                                                                               Relay_State
${FIREPLACE_SIGNAL_NAME}                                                                     (Generic)_Fireplace_(1_Maintained_Relay)
${GARAGE_DOOR_SIGNAL_NAME}                                                                   (Generic)_Generic_relay-controlled_device_(One_LOW-Voltage_Relay)
# (Only the start of the screen name is checked: how ', ' in '(up, down)' is written was not confirmed on 2.7552.58.)
${MOTORIZED_SCREEN_SIGNAL_START}                                                             Slot-05.Port-01_(Generic)_Relay-Controlled_Screen_(2_LOW-voltage_relays_(up
${DOOR_SENSOR_SIGNAL_NAME}                                                                   (Generic)_Generic_digital_input_(Digital_Input_Control)
${RELAYS_ADDRESS}                                                                            Slot-05
${IO_PORTS_ADDRESS}                                                                          Slot-04
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
# Excel "Slot-03 (Relays)" = CP4N 'Slot-05: Relays', "Slot-04 (Versiports)" = 'Slot-04: I/O Ports' (digital input n = join i<n>).
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${IO_PORTS_SYMBOL}                                                                           I/O Ports
${BLOCKED_ICON}                                                                              ./icons/blocked.svg


*** Test Cases ***
Performance And Integrity Multi Card Expansion Symbol Routing Default Icons And 16 Device Compile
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

    #Step 2 - In the Device Library, select the Crestron source filter and locate CEN-IO-RY-104. Double-click to add it.
    # (Relay 1 to Relay 4 of the card = 'Port-01: ' to 'Port-04: ' under 'IP-ID-<id>: CEN-IO-RY-104'.)
    Select Device Library Source                                                             Crestron
    ${card_item}=                                                                            Get Library Device XPath    ${CARD}    Crestron
    Safe Double Click Element                                                                ${card_item}
    ${card_row}=                                                                             Get Card Row Id Under Slot    ${ETHERNET_SLOT}    ${CARD}
    ${card_address}=                                                                         Evaluate    "Slot-02." + $card_row.split(":")[0]
    Port Count Should Be                                                                     ${card_row}    4
    FOR                                                                                      ${port}    IN    01    02    03    04
        Port Should Be Empty                                                                 ${card_row}    ${port}
    END

    #Step 3 - In the Hardware Tree, right-click Slot-03 (Relays) on CP4N and open its Symbol Detail View.
    # (The slot symbol opens with a double-click on the slot row, N-6.)
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Symbol Input Join Count Should Be                                                        ${RELAYS_SYMBOL}    8
    Symbol Should Have No Signals                                                            ${RELAYS_SYMBOL}

    #Step 4 - Right-click the CEN-IO-RY-104 card in the tree and open its Symbol Detail View.
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    Symbol Input Join Count Should Be                                                        ${CARD}    4
    Symbol Should Have No Signals                                                            ${CARD}

    #Step 5 - In the Device Library, switch the filter to Third-Party.
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 6 - Drag Fireplace (1 Maintained Relay) and drop it onto CEN-IO-RY-104 → Relay 1. Accept default prefix.
    # (No UI freezing = OK until the device shows within 5 s; Default Device icon = 'hardware_port.svg' of the app.)
    ${card_relay_1}=                                                                         Get IO Relay Locator    empty_port_drop_target    parent=${card_row}    port=01
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${card_relay_1}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${card_address}.Port-01 ${FIREPLACE_ON_PORT}
    Confirm Prefix Dialog And Device Should Appear Within                                    ${card_row}    01    ${FIREPLACE_ON_PORT}
    Port Devices Should Show Icon                                                            ${card_row}    1

    #Step 7 - Open the CEN-IO-RY-104 symbol in detail view.
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    Symbol Input Join Count Should Be                                                        ${CARD}    4
    Join Should Show Signal                                                                  ${CARD}    A1    ${card_address}.Port-01_${FIREPLACE_SIGNAL_NAME}_A    match=starts
    FOR                                                                                      ${join}    IN    A2    A3    A4
        Join Should Be Empty                                                                 ${CARD}    ${join}
    END

    #Step 8 - From the library, double-click Door Sensor (Digital IO), then double-click Temperature Sensor (Analog IO),
    # clicking OK in each prefix dialog.
    # (A double-click adds to the selected tree row, so the I/O Ports slot is selected first.)
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click Within                                              ${DOOR_SENSOR}    ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    Port Devices Should Show Icon                                                            ${IO_PORTS_SLOT}    1
    # Known issue: analog IO devices are rejected on CP4N (no prefix dialog, toast "Unable to add device: AI-Port ...", N-4)
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Run Keyword And Continue On Failure                                                      Add IO Relay Device Via Double Click Within    ${TEMPERATURE_SENSOR}    ${IO_PORTS_SLOT}    02    ${TEMPERATURE_SENSOR_ON_PORT}
    Close All Notifications
    Run Keyword And Continue On Failure                                                      Hardware Device Should Show Hardware Port Icon    Port-02: ${TEMPERATURE_SENSOR_ON_PORT}

    #Step 9 - Drag Motorized Screen (2 Relays) and drop it onto CP4N Slot-03 → Relay 1. Accept default prefix.
    # (The second port of a 2-relay device shows 'Port-02: BLOCKED'.)
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${relay_1}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-01 ${MOTORIZED_SCREEN_ON_PORT}
    Confirm Prefix Dialog And Device Should Appear Within                                    ${RELAYS_SLOT}    01    ${MOTORIZED_SCREEN_ON_PORT}
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    01    ${MOTORIZED_SCREEN_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1

    #Step 10 - Drag Fireplace and drop it onto CEN-IO-RY-104 → Relay 4. Accept default prefix.
    ${card_relay_4}=                                                                         Get IO Relay Locator    empty_port_drop_target    parent=${card_row}    port=04
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${card_relay_4}    prefix_dialog=${False}
    Confirm Prefix Dialog And Device Should Appear Within                                    ${card_row}    04    ${FIREPLACE_ON_PORT}
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    # Expected to fail: Need to raise a bug 1 – the default logic writes the signal to the first empty card join (A2), not to
    # the join of the port (A4).
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${CARD}    A4    ${card_address}.Port-04_${FIREPLACE_SIGNAL_NAME}_A    match=starts
    # Expected to fail: Need to raise a bug 1 – Relay 2 holds the Relay 4 signal.
    Run Keyword And Continue On Failure                                                      Join Should Be Empty    ${CARD}    A2
    Join Should Be Empty                                                                     ${CARD}    A3

    #Step 11 - On the CP4N processor: double-click Fireplace 6 times in succession, clicking OK in each prefix dialog.
    # (The CP4N Relays slot is selected first, then each new device row is selected, so the next one goes to the next port.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    FOR                                                                                      ${_}    IN RANGE    6
        Add IO Relay Device Via Double Click                                                 ${FIREPLACE}    button=OK
    END
    FOR                                                                                      ${port}    IN    03    04    05    06    07    08
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    8

    #Step 12 - Drag Garage Door from library and drop it onto the CEN-IO-RY-104 parent node twice, accepting default
    # prefixes.
    # (12 relay devices = 12 used relay ports: 8 on the CP4N incl. the BLOCKED one, 4 on the card.)
    ${card_node}=                                                                            Get IO Relay Locator    row_drop_target    row_id=${card_row}
    FOR                                                                                      ${_}    IN RANGE    2
        Drop IO Relay Device On Target                                                       ${GARAGE_DOOR}    ${card_node}    button=OK
    END
    Device Should Be On Port                                                                 ${card_row}    02    ${GARAGE_DOOR_ON_PORT}
    Device Should Be On Port                                                                 ${card_row}    03    ${GARAGE_DOOR_ON_PORT}
    Occupied Port Count Should Be                                                            ${card_row}    4
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    8

    #Step 13 - Double-click Door Sensor once to populate Versiport 3 (15 devices currently loaded).
    # (Recalculated, plan 853_14: the Temperature Sensor of step 8 cannot be added, so the Door Sensor goes to Versiport 2
    # and step 14 to Versiport 3. Devices: 4 card + 7 CP4N relay (Motorized Screen = 1 device on 2 ports) + 2 I/O = 13.)
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${DOOR_SENSOR}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    02    ${DOOR_SENSOR_ON_PORT}
    Port Device Count Should Be                                                              ${card_row}    4
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    7
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    2

    #Step 14 - Double-click Door Sensor to allocate Versiport 4 (the 16th device across the multi-card solution). Click OK
    # in prefix dialog.
    # (Recalculated, plan 853_14: Versiport 3, the 14th device, see step 13. No lag = shown within 5 s.)
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click Within                                              ${DOOR_SENSOR}    ${IO_PORTS_SLOT}    03    ${DOOR_SENSOR_ON_PORT}
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    3

    #Step 15 - In the Device Library, switch the source filter to Crestron.
    # (No latency = the switch takes at most 5 s.)
    ${start}=                                                                                Start Action Timer
    Select Device Library Source                                                             Crestron
    Elapsed Should Be Within                                                                 ${start}    action=Switch to Crestron
    Device Should Be Listed In Library                                                       ${CARD}    Crestron    port_icon=${False}

    #Step 16 - Switch the Device Library source filter back to Third-Party.
    ${start}=                                                                                Start Action Timer
    Select Device Library Source                                                             ThirdParty
    Elapsed Should Be Within                                                                 ${start}    action=Switch to Third-Party
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 17 - Expand the entire Hardware Tree (CP4N Slot-03, CP4N Slot-04, and Ethernet → CEN-IO-RY-104).
    # (14 devices, see step 13; the BLOCKED port of the Motorized Screen shows the app icon 'blocked.svg'.)
    Expand Hardware Tree
    Port Devices Should Show Icon                                                            ${card_row}    4
    Port Devices Should Show Icon                                                            ${RELAYS_SLOT}    7
    Port Devices Should Show Icon                                                            ${IO_PORTS_SLOT}    3
    Hardware Row Icon Should Be                                                              Port-02: BLOCKED    ${BLOCKED_ICON}

    #Step 18 - Open the CEN-IO-RY-104 Symbol Detail View.
    Open Device Module                                                                       ${card_row}    02    ${GARAGE_DOOR_ON_PORT}    ${RELAY_X1_MODULE}
    ${card_relay_2_signal}=                                                                  Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${card_address}.Port-02_${GARAGE_DOOR_SIGNAL_NAME}_A    match=starts
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    Symbol Input Join Count Should Be                                                        ${CARD}    4
    Programmed Input Join Count Should Be                                                    ${CARD}    4
    # Expected to fail: Need to raise a bug 1 – the card joins follow the order the devices were added, not their ports -
    # Relay 2 holds the signal of the Fireplace on Relay 4.
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${CARD}    A2    ${card_relay_2_signal}

    #Step 19 - Open the CP4N Slot-03 (Relays) Symbol Detail View.
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Symbol Input Join Count Should Be                                                        ${RELAYS_SYMBOL}    8
    Programmed Input Join Count Should Be                                                    ${RELAYS_SYMBOL}    8
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${MOTORIZED_SCREEN_SIGNAL_START}    match=starts
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A2    ${MOTORIZED_SCREEN_SIGNAL_START}    match=starts

    #Step 20 - Open the CP4N Slot-04 (Versiports) Symbol Detail View.
    # (Recalculated, plan 853_14: the Door Sensors are on Versiports 1 to 3, so their signals are on the digital input
    # joins i1, i2 and i3 of the I/O Ports symbol.)
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    FOR                                                                                      ${n}    IN    1    2    3
        # Expected to fail: New bug (2.7552.58) – the I/O joins i1..i3 stay empty and the dig_input module joins get
        # '<prefix>_[~UNUSED3~]'. Same check, only continued so the module/compile steps still run.
        Run Keyword And Continue On Failure                                                  Join Should Show Signal    ${IO_PORTS_SYMBOL}    i${n}    ${IO_PORTS_ADDRESS}.Port-0${n}_${DOOR_SENSOR_SIGNAL_NAME}_i${n}
    END
    # Analog input join [an_in2]: Known limitation – not possible on CP4N (analog devices rejected)

    #Step 21 - In the Programming Tree, inspect all generated SIMPL modules.
    # (Recalculated, plan 853_14: 14 modules, one per device, see step 13.)
    Programming Module Count Should Be                                                       14
    Module Numbers Should Be Unique
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    10
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    3
    # By design (confirmed by user, 7 Dec): new relay/IO modules show the Incomplete sign '*!*' until Make Complete.
    # The 3 dig_input modules are created complete (no '*!*', Make Complete disabled – N-5 / B3-18): 10 + 1 relay modules.
    Programming Incomplete Module Count Should Be                                            11

    #Step 22 - Execute Project → Compile Solution (or press F12).
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}
    Build Output Should Show Module Count                                                    14

*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_10
${PROJECT_NAME}                                                                              AGT_853_10
${CARD}                                                                                      CEN-IO-RY-104
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${DOOR_SENSOR}    ${GARAGE_DOOR}    ${MOTORIZED_SCREEN}
...                                                                                          Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-02.IP-ID-A5.Port-04 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39). Signal = prefix with spaces as '_' + '_A<n>'. The IP-ID is read from the tree.
${FIREPLACE_SIGNAL_NAME}                                                                     (Generic)_Fireplace_(1_Maintained_Relay)
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
# App text when the card has no free relay port.
${CARD_NO_SLOT_TEXT}                                                                         Unable to add Relay, no available addresses under CEN-IO-RY-104
# Excel "within 1 second" (plan 853_10: the device row is already in the tree when the dialog shows).
${MAX_SHOW_SECONDS}                                                                          1


*** Test Cases ***
Negative Verify The CEN-IO-RY-104 Refuses IO Devices And Refuses Drops When Full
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

    #Step 3 - In the Device Library, with the Crestron source selected, double-click CEN-IO-RY-104.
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

    #Step 4 - In the Device Library, select the Third-Party source.
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 5 - Drag Door Sensor over Relay 1 of the CEN-IO-RY-104
    # (Red border = class 'cant-drop' on the target row.)
    Close All Notifications
    ${card_relay_1}=                                                                         Get IO Relay Locator    empty_port_drop_target    parent=${card_row}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${DOOR_SENSOR}    ${card_relay_1}
    Target Border Should Be                                                                  ${card_relay_1}    cant-drop

    #Step 6 - Release the mouse on Relay 1.
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Port Should Be Empty                                                                     ${card_row}    01
    Port Device Count Should Be                                                              ${card_row}    0
    Programming Module Count Should Be                                                       0

    #Step 7 - Open the CEN-IO-RY-104 symbol in the detail view
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    Symbol Input Join Count Should Be                                                        ${CARD}    4
    Symbol Should Have No Signals                                                            ${CARD}

    #Step 8 - Drag Fireplace and drop it on Relay 4 of the CEN-IO-RY-104.
    ${card_relay_4}=                                                                         Get IO Relay Locator    empty_port_drop_target    parent=${card_row}    port=04
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${card_relay_4}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${card_address}.Port-04 ${FIREPLACE_ON_PORT}

    #Step 9 - Click OK, and time how long until Fireplace shows.
    Confirm Prefix Dialog And Device Should Appear Within                                    ${card_row}    04    ${FIREPLACE_ON_PORT}    ${MAX_SHOW_SECONDS}

    #Step 10 - Open the CEN-IO-RY-104 symbol in the detail view
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    # Expected to fail: Need to raise a bug 1 – the default logic writes the signal to the first empty card join (A1), not to
    # the Relay 4 join.
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${CARD}    A4    ${card_address}.Port-04_${FIREPLACE_SIGNAL_NAME}_A    match=starts
    Symbol Input Join Count Should Be                                                        ${CARD}    4

    #Step 11 - Drag Fireplace onto the CEN-IO-RY-104 node three times, and click OK in each prefix dialog.
    ${card_node}=                                                                            Get IO Relay Locator    row_drop_target    row_id=${card_row}
    FOR                                                                                      ${_}    IN RANGE    3
        Drop IO Relay Device On Target                                                       ${FIREPLACE}    ${card_node}    button=OK
    END
    FOR                                                                                      ${port}    IN    01    02    03    04
        Device Should Be On Port                                                             ${card_row}    ${port}    ${FIREPLACE_ON_PORT}
    END

    #Step 12 - Drag Garage Door over the CEN-IO-RY-104 node.
    Close All Notifications
    Start Drag Of IO Relay Device Over Target                                                ${GARAGE_DOOR}    ${card_node}
    Target Border Should Be                                                                  ${card_node}    cant-drop

    #Step 13 - Release the mouse on the CEN-IO-RY-104 node
    # (The app also shows the toast "Unable to add Relay, no available addresses under CEN-IO-RY-104", B2-6.)
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    No Slot Toast Should Be Shown                                                            ${CARD_NO_SLOT_TEXT}
    Port Device Count Should Be                                                              ${card_row}    4
    FOR                                                                                      ${port}    IN    01    02    03    04
        Device Should Be On Port                                                             ${card_row}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Programming Module Count Should Be                                                       4

    #Step 14 - Select the Fireplace under Relay 2 of the CEN-IO-RY-104, and press the DELETE key.
    Delete Device On Port                                                                    ${card_row}    02    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${card_row}    02
    Port Device Count Should Be                                                              ${card_row}    3
    Programming Module Count Should Be                                                       3

    #Step 15 - Drag Motorized Screen over Relay 2 of the CEN-IO-RY-104.
    Close All Notifications
    ${card_relay_2}=                                                                         Get IO Relay Locator    empty_port_drop_target    parent=${card_row}    port=02
    Start Drag Of IO Relay Device Over Target                                                ${MOTORIZED_SCREEN}    ${card_relay_2}
    # Expected to fail: Need to raise a bug 2 – a 2-relay device over a single free port gets the green 'can-drop' border;
    # it is refused only on the drop.
    Run Keyword And Continue On Failure                                                      Target Border Should Be    ${card_relay_2}    cant-drop

    #Step 16 - Release the mouse on Relay 2 of the CEN-IO-RY-104
    # (The app refuses the drop with the toast "Unable to add Relay, no available addresses under CEN-IO-RY-104".)
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    No Slot Toast Should Be Shown                                                            ${CARD_NO_SLOT_TEXT}
    Port Should Be Empty                                                                     ${card_row}    02
    Port Device Count Should Be                                                              ${card_row}    3
    Programming Module Count Should Be                                                       3

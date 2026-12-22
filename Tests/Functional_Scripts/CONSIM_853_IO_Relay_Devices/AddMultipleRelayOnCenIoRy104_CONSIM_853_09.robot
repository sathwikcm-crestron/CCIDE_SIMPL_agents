*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_09
${PROJECT_NAME}                                                                              AGT_853_09
${CARD}                                                                                      CEN-IO-RY-104
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${GARAGE_DOOR}    Relay-Controlled Screen (2 LOW-voltage relays (up, down))
...                                                                                          Generic digital input (Digital Input Control)    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-02.IP-ID-A5.Port-04 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39). Signal = prefix with spaces as '_' + '_A<n>'. The IP-ID is read from the tree.
${FIREPLACE_SIGNAL_NAME}                                                                     (Generic)_Fireplace_(1_Maintained_Relay)
${GARAGE_DOOR_SIGNAL_NAME}                                                                   (Generic)_Generic_relay-controlled_device_(One_LOW-Voltage_Relay)
${RELAYS_ADDRESS}                                                                            Slot-05
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
${RELAYS_SLOT}                                                                               Slot-05: Relays
# Excel "within 1 second" (plan 853_09 measured 0.14 s).
${MAX_SHOW_SECONDS}                                                                          1


*** Test Cases ***
Interaction Verify Add Multiple Places Relay Devices On The CEN-IO-RY-104 With One Prefix Dialog Each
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

    #Step 5 - Drag Fireplace and drop it on Relay 1 of the CEN-IO-RY-104.
    ${card_relay_1}=                                                                         Get IO Relay Locator    empty_port_drop_target    parent=${card_row}    port=01
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${card_relay_1}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${card_address}.Port-01 ${FIREPLACE_ON_PORT}

    #Step 6 - Click OK, and time how long until Fireplace shows in the tree
    Confirm Prefix Dialog And Device Should Appear Within                                    ${card_row}    01    ${FIREPLACE_ON_PORT}    ${MAX_SHOW_SECONDS}

    #Step 7 - Open the CEN-IO-RY-104 symbol in the detail view.
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    Join Should Show Signal                                                                  ${CARD}    A1    ${card_address}.Port-01_${FIREPLACE_SIGNAL_NAME}_A    match=starts

    #Step 8 - Select the CEN-IO-RY-104 node in the Project Tree.
    Select Tree Row                                                                          ${card_row}
    Tree Row Should Be Selected                                                              ${card_row}

    #Step 9 - Hold Shift and double-click Garage Door (Add Multiple (Shift+Double-Click)).
    Open Add Multiple Devices Dialog For IO Relay Device                                     ${GARAGE_DOOR}

    #Step 10 - Enter 3, and click OK.
    Enter Device Quantity                                                                    3
    Confirm Add Multiple Devices
    # (One dialog per batch on this build; the port of the device that owns it is not fixed, so the port digit is a wildcard.)
    Default Logic Prefix Should Match                                                        ${card_address}.Port-0? ${GARAGE_DOOR_ON_PORT}

    #Step 11 - Click OK in each of the 3 prefix dialogs.
    ${dialogs}=                                                                              Handle All Default Logic Prefix Dialogs    button=OK
    # Expected to fail: Need to raise a bug 3 – Add Multiple shows one prefix dialog for the whole batch, not one per device.
    Run Keyword And Continue On Failure                                                      Should Be Equal As Integers    ${dialogs}    3
    ...                                                                                      msg=${dialogs} prefix dialog(s) were shown for 3 devices.
    FOR                                                                                      ${port}    IN    02    03    04
        Device Should Be On Port                                                             ${card_row}    ${port}    ${GARAGE_DOOR_ON_PORT}
    END

    #Step 12 - Open the CEN-IO-RY-104 symbol in the detail view.
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    Symbol Input Join Count Should Be                                                        ${CARD}    4
    # Expected to fail: Need to raise a bug 3 – only the last device of the batch gets a signal, on the first empty card join
    # (A2), so the Relay 4 join stays empty.
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${CARD}    A4    ${card_address}.Port-04_${GARAGE_DOOR_SIGNAL_NAME}_A    match=starts

    #Step 13 - Select the CEN-IO-RY-104 node, hold Shift and double-click Fireplace, enter 2, and click OK (Add Multiple
    # (Shift+Double-Click)).
    Select Tree Row                                                                          ${card_row}
    Open Add Multiple Devices Dialog For IO Relay Device                                     ${FIREPLACE}
    Enter Device Quantity                                                                    2
    Confirm Add Multiple Devices
    Default Logic Prefix Should Match                                                        ${RELAYS_ADDRESS}.Port-0? ${FIREPLACE_ON_PORT}

    #Step 14 - Click OK in each of the 2 prefix dialogs.
    ${dialogs}=                                                                              Handle All Default Logic Prefix Dialogs    button=OK
    # Expected to fail: Need to raise a bug 3 – Add Multiple shows one prefix dialog for the whole batch, not one per device.
    Run Keyword And Continue On Failure                                                      Should Be Equal As Integers    ${dialogs}    2
    ...                                                                                      msg=${dialogs} prefix dialog(s) were shown for 2 devices.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    02    ${FIREPLACE_ON_PORT}

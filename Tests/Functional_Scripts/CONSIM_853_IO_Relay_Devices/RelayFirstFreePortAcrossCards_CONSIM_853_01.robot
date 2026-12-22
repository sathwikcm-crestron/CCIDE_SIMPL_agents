*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_01
${PROJECT_NAME}                                                                              AGT_853_01
${CARD}                                                                                      CEN-IO-RY-104
# Stand-in devices (decision): Garage Door and Motorized Screen are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${GARAGE_DOOR}    ${MOTORIZED_SCREEN}
...                                                                                          Generic digital input (Digital Input Control)    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39).
${RELAYS_ADDRESS}                                                                            Slot-05
${HARDWARE_ROW}                                                                              Hardware: CP4N
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices
${RELAYS_SLOT}                                                                               Slot-05: Relays
# App text (Excel: "No available IO slots are available for this device").
${NO_SLOT_TEXT}                                                                              Unable to add Relay, no available addresses under Relays


*** Test Cases ***
Verify Double Click And Card Drops Use The First Free Relay Port Across Cards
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
    Port Count Should Be                                                                     ${card_row}    4
    FOR                                                                                      ${port}    IN    01    02    03    04
        Port Should Be Empty                                                                 ${card_row}    ${port}
    END

    #Step 4 - In the Device Library, select the Third-Party source.
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 5 - Double-click Fireplace (1 Maintained Relay).
    # (A double-click adds to the selected tree row; the new CEN-IO-RY-104 row is selected, so the CP4N Relays slot is
    # selected first - plan 853_01 step 6.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-01 ${FIREPLACE_ON_PORT}

    #Step 6 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Port Should Be Empty                                                                     ${card_row}    01

    #Step 7 - Drag Garage Door (1 Momentary Relay) and drop it on Relay 3 of the CP4N Relays slot.
    ${relay_3}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=03
    Drop IO Relay Device On Target                                                           ${GARAGE_DOOR}    ${relay_3}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-03 ${GARAGE_DOOR_ON_PORT}

    #Step 8 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    03    ${GARAGE_DOOR_ON_PORT}
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    02

    #Step 9 - Drag Fireplace and drop it on the CP4N Relays slot node, not on a port.
    ${relays_node}=                                                                          Get IO Relay Locator    row_drop_target    row_id=${RELAYS_SLOT}
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${relays_node}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-02 ${FIREPLACE_ON_PORT}

    #Step 10 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    02    ${FIREPLACE_ON_PORT}

    #Step 11 - With Relay 1 Free and Relay 2 Occupied, double-click Motorized Screen (2-Relay device).
    # (Recalculated, plan M1: after step 10 Relay 1 to 3 are used, so the first free contiguous pair is Relay 4 + 5;
    # the second port of a 2-relay device shows 'Port-05: BLOCKED'.)
    Add IO Relay Device Via Double Click                                                     ${MOTORIZED_SCREEN}    button=OK
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    04    ${MOTORIZED_SCREEN_ON_PORT}

    #Step 12 - Double-click Fireplace five times, and click OK in each prefix dialog.
    # (Recalculated, plan M1: Relay 6 to 8 of the CP4N are filled, then Relay 1 and 2 of the CEN-IO-RY-104.)
    FOR                                                                                      ${_}    IN RANGE    5
        Add IO Relay Device Via Double Click                                                 ${FIREPLACE}    button=OK
    END
    FOR                                                                                      ${port}    IN    06    07    08
        Device Should Be On Port                                                             ${RELAYS_SLOT}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    8
    Device Should Be On Port                                                                 ${card_row}    01    ${FIREPLACE_ON_PORT}
    Device Should Be On Port                                                                 ${card_row}    02    ${FIREPLACE_ON_PORT}

    #Step 13 - Double-click Fireplace, and click OK in the prefix dialog.
    # (Recalculated, plan M1: the first free relay port is now Relay 3 of the CEN-IO-RY-104.)
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    button=OK
    Device Should Be On Port                                                                 ${card_row}    03    ${FIREPLACE_ON_PORT}

    #Step 14 - Double-click Fireplace three times, and click OK in each prefix dialog.
    # (Recalculated, plan M1: only Relay 4 of the CEN-IO-RY-104 is still free, so the 2nd and 3rd double-click find no
    # free relay port: no prefix dialog, no-slot message.)
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    button=OK
    FOR                                                                                      ${port}    IN    02    03    04
        Device Should Be On Port                                                             ${card_row}    ${port}    ${FIREPLACE_ON_PORT}
    END
    Close All Notifications
    FOR                                                                                      ${_}    IN RANGE    2
        Add IO Relay Device Via Double Click                                                 ${FIREPLACE}    prefix_dialog=${False}
        Default Logic Prefix Dialog Should Not Be Shown
        No Slot Toast Should Be Shown                                                        ${NO_SLOT_TEXT}
    END

    #Step 15 - Click the Hardware node and look at all relay ports.
    Select Tree Row                                                                          ${HARDWARE_ROW}
    Port Count Should Be                                                                     ${RELAYS_SLOT}    8
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    8
    Port Count Should Be                                                                     ${card_row}    4
    Occupied Port Count Should Be                                                            ${card_row}    4

    #Step 16 - Double-click Fireplace once more (Add Devices — double-click and no-slot message).
    Close All Notifications
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix_dialog=${False}
    Default Logic Prefix Dialog Should Not Be Shown
    No Slot Toast Should Be Shown                                                            ${NO_SLOT_TEXT}

    #Step 17 - Double-click Garage Door (Add Devices — double-click and no-slot message)
    Close All Notifications
    Add IO Relay Device Via Double Click                                                     ${GARAGE_DOOR}    prefix_dialog=${False}
    Default Logic Prefix Dialog Should Not Be Shown
    No Slot Toast Should Be Shown                                                            ${NO_SLOT_TEXT}

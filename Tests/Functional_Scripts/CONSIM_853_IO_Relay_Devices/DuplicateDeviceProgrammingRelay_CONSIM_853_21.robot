*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_21
${PROJECT_NAME}                                                                              AGT_853_21
${CARD}                                                                                      CEN-IO-RY-104
${DIGIN_CARD}                                                                                CEN-IO-DIGIN-104
# Stand-in devices (decision): Garage Door and Motorized Screen are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Module names (default prefix in the dialog).
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
# Cards A, B, C = the CEN-IO-RY-104 cards in the order they are added (IP-IDs are dynamic); Relay n = 'Port-0n: '.
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices


*** Test Cases ***
Interaction Verify Duplicate Device Programming Copies Relay Devices Between CEN IO RY 104 Cards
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

    #Step 3 - With the Crestron source selected, double-click CEN-IO-RY-104 three times and CEN-IO-DIGIN-104 once.
    Select Device Library Source                                                             Crestron
    ${card_a}=                                                                               Add Ethernet Card Via Double Click    ${CARD}
    ${card_b}=                                                                               Add Ethernet Card Via Double Click    ${CARD}
    ${card_c}=                                                                               Add Ethernet Card Via Double Click    ${CARD}
    ${digin_card}=                                                                           Add Ethernet Card Via Double Click    ${DIGIN_CARD}
    Ethernet Device Count Should Be                                                          4
    FOR                                                                                      ${card_row}    IN    ${card_a}    ${card_b}    ${card_c}
        Port Count Should Be                                                                 ${card_row}    4
        Occupied Port Count Should Be                                                        ${card_row}    0
    END

    #Step 4 - Select the Third-Party source, drag Fireplace onto Relay 1 of A, and click OK in the prefix dialog.
    Select Device Library Source                                                             ThirdParty
    ${a_relay_1}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${card_a}    port=01
    Drop IO Relay Device On Target                                                           ${FIREPLACE}    ${a_relay_1}    button=OK
    Device Should Be On Port                                                                 ${card_a}    01    ${FIREPLACE_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 5 - Drag Garage Door onto Relay 2 of A, and click OK in the prefix dialog.
    ${a_relay_2}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${card_a}    port=02
    Drop IO Relay Device On Target                                                           ${GARAGE_DOOR}    ${a_relay_2}    button=OK
    Device Should Be On Port                                                                 ${card_a}    02    ${GARAGE_DOOR_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    2
    Open Slot Symbol Detail View                                                             ${card_a}    ${CARD}
    ${a_signal_1}=                                                                           Get Join Signal Text    ${CARD}    A1
    ${a_signal_2}=                                                                           Get Join Signal Text    ${CARD}    A2
    Should Not Be Empty                                                                      ${a_signal_1}    msg=Relay 1 of A holds no signal.
    Should Not Be Empty                                                                      ${a_signal_2}    msg=Relay 2 of A holds no signal.
    Close All Symbol Editors

    #Step 6 - Drag Motorized Screen onto Relay 3 of C, and click OK in the prefix dialog.
    ${c_relay_3}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${card_c}    port=03
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${c_relay_3}    button=OK
    Device Should Occupy Ports                                                               ${card_c}    03    ${MOTORIZED_SCREEN_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1
    Programming Module Count Should Be                                                       3

    #Step 7 - Select A, and press Ctrl+C (Cmd+C on macOS).
    # (Toolbar Copy; the Cmd+C key sent by the test tools has no effect, B3-5.)
    Select Tree Row                                                                          ${card_a}
    Click Toolbar Button                                                                     Copy

    #Step 8 - Right-click the CEN-IO-DIGIN-104.
    ${digin_row}=                                                                            Get IO Relay Locator    tree_row_by_id    row_id=${digin_card}
    Verify Duplicate Device Programming Availability                                         ${digin_row}    ${False}

    #Step 9 - Right-click B, and choose Duplicate Device Programming.
    # (B is empty, so the app opens the naming dialog directly, without a YES/NO confirmation, B3-10.)
    Start Duplicate Device Programming                                                       ${card_b}
    Duplicate Device Programming Naming Dialog Should Be Open

    #Step 10 - Click OK in the signal naming dialog (Duplicate Device Programming).
    Confirm Duplicate Device Programming Naming
    # Expected to fail: CONSIM-8123 – Duplicate Device Programming copies only the card join signals; the third-party relay
    # devices are not duplicated to B.
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${card_b}    01    ${FIREPLACE_ON_PORT}
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${card_b}    02    ${GARAGE_DOOR_ON_PORT}

    #Step 11 - Expand the Programming node.
    # Expected to fail: CONSIM-8123 – no modules are created for B.
    Run Keyword And Continue On Failure                                                      Module Count By Name Should Be    ${RELAY_X1_MODULE}    4
    Run Keyword And Continue On Failure                                                      Programming Module Count Should Be    5
    Module Numbers Should Be Unique

    #Step 12 - Right-click C, and choose Duplicate Device Programming.
    # (C has a child device, so the app first asks "The selected Target device already has programming and/or children
    # devices ... Do you wish to proceed?" YES / NO.)
    Start Duplicate Device Programming                                                       ${card_c}
    Duplicate Device Programming Confirmation Should Be Open
    # Expected to fail: CONSIM-8123 – the warning lists no devices, so Motorized Screen is not named.
    Run Keyword And Continue On Failure                                                      Dialog Should Show Text    ${MOTORIZED_SCREEN}

    #Step 13 - Click Proceed in the warning.
    # (The app button is YES.)
    Answer Duplicate Device Programming Confirmation                                         YES
    Duplicate Device Programming Naming Dialog Should Be Open

    #Step 14 - Click OK in the signal naming dialog (Duplicate Device Programming).
    Confirm Duplicate Device Programming Naming
    # Expected to fail: CONSIM-8123 – the relay devices of A are not duplicated to C and the Motorized Screen stays on
    # Relay 3/4.
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${card_c}    01    ${FIREPLACE_ON_PORT}
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${card_c}    02    ${GARAGE_DOOR_ON_PORT}
    Run Keyword And Continue On Failure                                                      Port Should Be Empty    ${card_c}    03
    Run Keyword And Continue On Failure                                                      Port Should Be Empty    ${card_c}    04

    #Step 15 - Expand the Programming node (QF-033).
    # Expected to fail: CONSIM-8123 – the Motorized Screen module of C is still listed.
    Run Keyword And Continue On Failure                                                      Module Count By Name Should Be    ${RELAY_X2_MODULE}    0

    #Step 16 - Open the C symbol in the detail view (QF-033).
    # (All cards have the symbol title 'CEN-IO-RY-104'; open symbols are closed first.)
    Open Slot Symbol Detail View                                                             ${card_c}    ${CARD}
    Join Should Be Empty                                                                     ${CARD}    A3
    Join Should Be Empty                                                                     ${CARD}    A4

    #Step 17 - Expand A (Duplicate Device Programming source).
    Device Should Be On Port                                                                 ${card_a}    01    ${FIREPLACE_ON_PORT}
    Device Should Be On Port                                                                 ${card_a}    02    ${GARAGE_DOOR_ON_PORT}
    Port Device Count Should Be                                                              ${card_a}    2

    #Step 18 - Open the A symbol in the detail view (Duplicate Device Programming source).
    Open Slot Symbol Detail View                                                             ${card_a}    ${CARD}
    Join Should Show Signal                                                                  ${CARD}    A1    ${a_signal_1}
    Join Should Show Signal                                                                  ${CARD}    A2    ${a_signal_2}

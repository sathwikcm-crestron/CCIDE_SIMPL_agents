*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_31
${PROJECT_NAME}                                                                              AGT_853_31
${CARD}                                                                                      CEN-IO-RY-104
# Stand-in device (decision): the 2-relay device (Motorized Screen) is not in the SDK of 2.7552.39.
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Tree name = '(Generic) <library name>'.
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Module name (default prefix in the dialog) and its module joins that get the default-logic signals.
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
${MODULE_JOIN_1}                                                                             Relay_1_State
${MODULE_JOIN_2}                                                                             Relay_2_State
${SCREEN_PREFIX}                                                                             Scr_
# The app adds '_A<n>' to the prefix (B2-13).
${SCREEN_SIGNAL_1}                                                                           Scr__A1
${SCREEN_SIGNAL_2}                                                                           Scr__A2
${ETHERNET_SLOT}                                                                             Slot-02: Ethernet Devices


*** Test Cases ***
Deletion Of Parent Expansion Card With Child Devices Attached And Undo Restoration
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Solution open with CP4N and an added CEN-IO-RY-104 card.
    # (Relay 1 to Relay 4 of the card = 'Port-01: ' to 'Port-04: ' under 'IP-ID-<id>: CEN-IO-RY-104'.)
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Select Device Library Source                                                             Crestron
    ${card_row}=                                                                             Add Ethernet Card Via Double Click    ${CARD}    ${ETHERNET_SLOT}
    Port Count Should Be                                                                     ${card_row}    4

    # Setup - Add a 2-relay device to CEN-IO-RY-104 Relays 1–2. Confirm SIMPL module exists in Programming.
    # (The second port of a 2-relay device shows 'Port-02: BLOCKED'.)
    Select Device Library Source                                                             ThirdParty
    ${card_relay_1}=                                                                         Get IO Relay Locator    empty_port_drop_target    parent=${card_row}    port=01
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${card_relay_1}    ${SCREEN_PREFIX}    button=OK
    Device Should Occupy Ports                                                               ${card_row}    01    ${MOTORIZED_SCREEN_ON_PORT}
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    Join Should Show Signal                                                                  ${CARD}    A1    ${SCREEN_SIGNAL_1}
    Join Should Show Signal                                                                  ${CARD}    A2    ${SCREEN_SIGNAL_2}
    Close All Symbol Editors

    #Step 2 - In the Hardware Tree, right-click the parent CEN-IO-RY-104 card and select Delete.
    # (The "Delete Device" dialog lists the child device; answered with YES, B4-13.)
    ${child_row}=                                                                            Set Variable    Port-01: ${MOTORIZED_SCREEN_ON_PORT}
    Delete Device With Children                                                              ${card_row}    ${child_row}    method=context
    Tree Row Should Not Be Listed                                                            ${card_row}
    Tree Row Should Not Be Listed                                                            ${child_row}
    Ethernet Device Count Should Be                                                          0

    #Step 3 - Open the Programming Tree and inspect Logic Symbols.
    Programming Module Count Should Be                                                       0
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    0

    #Step 4 - Press Ctrl+Z (Windows) or Cmd+Z (macOS) to perform Undo.
    # (Toolbar Undo with the tree focused; the Cmd+Z key sent by the test tools has no effect, N-9. A delete = 1 undo step,
    # B2-8.)
    Undo Via Toolbar                                                                         times=1
    ${restored_card_row}=                                                                    Get Card Row Id Under Slot    ${ETHERNET_SLOT}    ${CARD}
    Should Be Equal                                                                          ${restored_card_row}    ${card_row}
    Device Should Occupy Ports                                                               ${card_row}    01    ${MOTORIZED_SCREEN_ON_PORT}
    Ethernet Device Count Should Be                                                          1

    #Step 5 - Inspect the Programming Tree.
    # Expected to fail: CONSIM-8111 – Undo restores the card, the child device and the card signals, but not the child's
    # SIMPL module in the Programming tree.
    Run Keyword And Continue On Failure                                                      Programming Module Count Should Be    1
    Run Keyword And Continue On Failure                                                      Module Count By Name Should Be    ${RELAY_X2_MODULE}    1
    Open Slot Symbol Detail View                                                             ${card_row}    ${CARD}
    Join Should Show Signal                                                                  ${CARD}    A1    ${SCREEN_SIGNAL_1}
    Join Should Show Signal                                                                  ${CARD}    A2    ${SCREEN_SIGNAL_2}
    Open Device Module                                                                       ${card_row}    01    ${MOTORIZED_SCREEN_ON_PORT}    ${RELAY_X2_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X2_MODULE}    ${MODULE_JOIN_1}    ${SCREEN_SIGNAL_1}
    Join Should Show Signal                                                                  ${RELAY_X2_MODULE}    ${MODULE_JOIN_2}    ${SCREEN_SIGNAL_2}
    Close All Symbol Editors

    #Step 6 - Compile Solution (F12).
    # (The app builds incomplete symbols with errors only: Make Complete is run on every module and - because the module
    # is not listed under Programming - on the child device row; F12 with the toolbar Build as fallback, N-11 / B2-10.)
    Make Device Complete                                                                     ${card_row}    01    ${MOTORIZED_SCREEN_ON_PORT}
    Compile And Verify Success                                                               ${PROJECT_NAME}
    # Expected to fail: CONSIM-8111 – the restored child module is missing from the program - the build shows
    # 'SimplModules: 0' and 'Signal "Scr__A1" has no driving source'.
    Run Keyword And Continue On Failure                                                      Build Output Should Show Module Count    1

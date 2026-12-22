*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_28
${PROJECT_NAME}                                                                              AGT_853_28
# Card cage for 3-Series control cards on the CP4N (Ethernet device, dynamic IP-ID) and its cards (B4-10).
${CARD_CAGE}                                                                                 CEN-CI3-3
${C3RY_8}                                                                                    C3RY-8
${C3RY_16}                                                                                   C3RY-16
${C3RY_8_SLOT}                                                                               Slot-01: C3RY-8
${C3RY_16_SLOT}                                                                              Slot-02: C3RY-16
# Stand-in device (decision): Motorized Screen is not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Module names (default prefix in the dialog).
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
${C8_FP_PREFIX}                                                                              C8_FP_
${C8_SCR_PREFIX}                                                                             C8_Scr_
${C16_SCR_PREFIX}                                                                            C16_Scr_
${C8_FP2_PREFIX}                                                                             C8_FP2_
${RELAYS_SLOT}                                                                               Slot-05: Relays


*** Test Cases ***
C3RY-8 And C3RY-16 Modular Card Placement And Allocation
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Crestron Construct open with a modular control system or card cage supporting 3-Series control cards.
    # (CP4N + the CEN-CI3-3 card cage, added from the Crestron library to the Ethernet slot.)
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Select Device Library Source                                                             Crestron
    Add Ethernet Card Via Double Click                                                       ${CARD_CAGE}

    # Setup - Add C3RY-8 (8 relays) into Card Slot 1; add C3RY-16 (16 relays) into Card Slot 2.
    Add Crestron Card To Cage Slot                                                           ${C3RY_8}    1
    Add Crestron Card To Cage Slot                                                           ${C3RY_16}    2
    Port Count Should Be                                                                     ${C3RY_8_SLOT}    8
    Port Count Should Be                                                                     ${C3RY_16_SLOT}    16
    Occupied Port Count Should Be                                                            ${C3RY_8_SLOT}    0
    Occupied Port Count Should Be                                                            ${C3RY_16_SLOT}    0

    #Step 2 - From the Device Library (Third-Party), drag a 1-Relay device (Fireplace) onto C3RY-8 → Relay 1.
    # (Green border = class 'can-drop' on the target row.)
    Select Device Library Source                                                             ThirdParty
    ${c3ry8_relay_1}=                                                                        Get IO Relay Locator    empty_port_drop_target    parent=${C3RY_8_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${c3ry8_relay_1}
    Target Border Should Be                                                                  ${c3ry8_relay_1}    can-drop
    Drop Dragged Item
    Handle Default Logic Prefix Dialog                                                       ${C8_FP_PREFIX}    button=OK
    Device Should Be On Port                                                                 ${C3RY_8_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 3 - Drag a 2-Relay device (Motorized Screen) onto C3RY-8 → Relay 2.
    ${c3ry8_relay_2}=                                                                        Get IO Relay Locator    empty_port_drop_target    parent=${C3RY_8_SLOT}    port=02
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${c3ry8_relay_2}    ${C8_SCR_PREFIX}    button=OK
    Device Should Occupy Ports                                                               ${C3RY_8_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1

    #Step 4 - Drag a 2-Relay device (Motorized Screen) onto C3RY-16 → Relay 15.
    ${c3ry16_relay_15}=                                                                      Get IO Relay Locator    empty_port_drop_target    parent=${C3RY_16_SLOT}    port=15
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${c3ry16_relay_15}    ${C16_SCR_PREFIX}    button=OK
    Device Should Occupy Ports                                                               ${C3RY_16_SLOT}    15    ${MOTORIZED_SCREEN_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    2

    #Step 5 - Double-click a 1-Relay device in the library.
    # (A double-click adds to the selected tree row, so the C3RY-8 card is selected first, N-3 / B4-10.)
    Select Tree Row                                                                          ${C3RY_8_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    ${C8_FP2_PREFIX}    button=OK
    Device Should Be On Port                                                                 ${C3RY_8_SLOT}    04    ${FIREPLACE_ON_PORT}
    Port Device Count Should Be                                                              ${C3RY_8_SLOT}    3
    Port Device Count Should Be                                                              ${C3RY_16_SLOT}    1
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Programming Module Count Should Be                                                       4

    #Step 6 - Compile Solution (F12).
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}
    Build Output Should Show Module Count                                                    4

*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_22
${PROJECT_NAME}                                                                              AGT_853_22
@{PREFIXES}                                                                                  P1_    P2_    P3_    P4_    P5_
@{SUFFIXES}                                                                                  _S1    _S2    _S3    _S4    _S5
${DEVICE}                                                                                    Fireplace (1 Maintained Relay)
${DEVICE_ON_PORT}                                                                            (Generic) Fireplace (1 Maintained Relay)
${DEVICE_PREFIX}                                                                             Lamp_
# The app adds '_A<n>' to the prefix: prefix 'Lamp_' on join A1 -> 'Lamp__A1'.
${SIGNAL}                                                                                    Lamp__A1
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays


*** Test Cases ***
Interaction Verify All Prefix And Suffix Keys Work On A Generated Relay Signal
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Run Keywords    Clear Prefix Suffix Options    AND    Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    #Step 2 - Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    #Step 3 - In Options, SIMPL Plugin, Program Editing, Signal Prefix/Suffix Setup, enter the 5 suffix and 5 prefix values
    # from Test Data, and click OK.
    # (App: Tools > Options > Programming Plugin > Program Editing > Prefix/Suffix Setup, button Save.)
    Set Prefix Suffix Options                                                                ${PREFIXES}    ${SUFFIXES}
    Prefix Suffix Options Should Be                                                          ${PREFIXES}    ${SUFFIXES}

    #Step 4 - In the Device Library, select the Third-Party source, double-click Fireplace, type `Lamp_` as the prefix,
    # and click OK.
    Select Device Library Source                                                             ThirdParty
    Add IO Relay Device Via Double Click                                                     ${DEVICE}    prefix=${DEVICE_PREFIX}    button=OK
    Device Should Be On Port                                                                 parent=${RELAYS_SLOT}    port=01    device=${DEVICE_ON_PORT}

    #Step 5 - Open the CP4N Relays slot symbol in the detail view.
    # (Relay 1 = join A1 of the Relays symbol.)
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${DEVICE_PREFIX}    match=starts
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${SIGNAL}

    #Step 6 - Select the signal on the Relay 1 join.
    Select Join                                                                              ${RELAYS_SYMBOL}    A1
    Selected Joins Should Be                                                                 ${RELAYS_SYMBOL}    A1

    #Step 7 - Press Alt+1 for suffix slot 1 (Signal prefix and suffix keys (Alt+1 to Alt+6, Alt+Shift+1 to Alt+Shift+6)).
    Apply Signal Suffix Key                                                                  1
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${SIGNAL}_S1

    #Step 8 - Press Alt+2 (suffix slot 2).
    Apply Signal Suffix Key                                                                  2
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${SIGNAL}_S1_S2

    #Step 9 - Press Alt+3 (suffix slot 3).
    Apply Signal Suffix Key                                                                  3
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${SIGNAL}_S1_S2_S3

    #Step 10 - Press Alt+4 (suffix slot 4).
    Apply Signal Suffix Key                                                                  4
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${SIGNAL}_S1_S2_S3_S4

    #Step 11 - Press Alt+5 (suffix slot 5).
    Apply Signal Suffix Key                                                                  5
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${SIGNAL}_S1_S2_S3_S4_S5

    #Step 12 - Press Alt+6, type `_S6` in the Add Suffix prompt, and click OK.
    # (Edit > Add Suffix with Prompt opens the same prompt; on 2.7552.39 the Alt+6 key still opens no prompt.)
    Add Signal Suffix With Prompt                                                            _S6
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${SIGNAL}_S1_S2_S3_S4_S5_S6

    #Step 13 - Press Alt+Shift+1 (prefix slot 1).
    # (After the Edit menu prompt the app moves the focus away from the join, so A1 is selected again first.)
    Select Join                                                                              ${RELAYS_SYMBOL}    A1
    Apply Signal Prefix Key                                                                  1
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    P1_${SIGNAL}_S1_S2_S3_S4_S5_S6

    #Step 14 - Press Alt+Shift+2 (prefix slot 2).
    Apply Signal Prefix Key                                                                  2
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    P2_P1_${SIGNAL}_S1_S2_S3_S4_S5_S6

    #Step 15 - Press Alt+Shift+3 (prefix slot 3).
    Apply Signal Prefix Key                                                                  3
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    P3_P2_P1_${SIGNAL}_S1_S2_S3_S4_S5_S6

    #Step 16 - Press Alt+Shift+4 (prefix slot 4).
    Apply Signal Prefix Key                                                                  4
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    P4_P3_P2_P1_${SIGNAL}_S1_S2_S3_S4_S5_S6

    #Step 17 - Press Alt+Shift+5 (prefix slot 5).
    Apply Signal Prefix Key                                                                  5
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    P5_P4_P3_P2_P1_${SIGNAL}_S1_S2_S3_S4_S5_S6

    #Step 18 - Press Alt+Shift+6, type `P6_` in the Add Prefix prompt, and click OK.
    # (Edit > Add Prefix with Prompt opens the same prompt; on 2.7552.39 the Alt+Shift+6 key still opens no prompt.)
    Add Signal Prefix With Prompt                                                            P6_
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    P6_P5_P4_P3_P2_P1_${SIGNAL}_S1_S2_S3_S4_S5_S6


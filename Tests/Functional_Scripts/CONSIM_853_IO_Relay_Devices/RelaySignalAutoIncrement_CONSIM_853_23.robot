*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_23
${PROJECT_NAME}                                                                              AGT_853_23
${DEVICE}                                                                                    Fireplace (1 Maintained Relay)
${DEVICE_ON_PORT}                                                                            (Generic) Fireplace (1 Maintained Relay)
${DEVICE_PREFIX}                                                                             Rm5_Lt5_
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
# Expected values = the app's names (decision: names -> app). The generated signal ends with '_A<n>' (prefix + '_A1'),
# so "Last" changes the A-number and "First" changes 'Rm<n>'; the base is always the join above the (first) selected join.


*** Test Cases ***
Interaction Verify Auto Increment And Decrement Use A Generated Relay Signal
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    #Step 2 - Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    #Step 3 - In the Device Library, select the Third-Party source, double-click Fireplace, type `Rm5_Lt5_` as the prefix,
    # and click OK.
    Select Device Library Source                                                             ThirdParty
    Add IO Relay Device Via Double Click                                                     ${DEVICE}    prefix=${DEVICE_PREFIX}    button=OK
    Device Should Be On Port                                                                 parent=${RELAYS_SLOT}    port=01    device=${DEVICE_ON_PORT}

    #Step 4 - Open the CP4N Relays slot symbol in the detail view.
    # (Relay 1..8 = joins A1..A8 of the Relays symbol.)
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${DEVICE_PREFIX}    match=starts
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    Rm5_Lt5__A1

    #Step 5 - Select the empty Relay 2 join directly below Relay 1 (QF-034).
    Join Should Be Empty                                                                     ${RELAYS_SYMBOL}    A2
    Select Join                                                                              ${RELAYS_SYMBOL}    A2
    Selected Joins Should Be                                                                 ${RELAYS_SYMBOL}    A2

    #Step 6 - Press F4 for Auto Increment Last (Auto increment and decrement) (QF-034).
    # (Edit > "Auto Increment Last F4"; the F-keys sent by the test tools have no effect. Excel: starts with Rm5_Lt6_.)
    Auto Increment Or Decrement Via Edit Menu                                                inc_last
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A2    Rm5_Lt5__A2

    #Step 7 - Select the empty Relay 3 join directly below Relay 2 (QF-035).
    Join Should Be Empty                                                                     ${RELAYS_SYMBOL}    A3
    Select Join                                                                              ${RELAYS_SYMBOL}    A3
    Selected Joins Should Be                                                                 ${RELAYS_SYMBOL}    A3

    #Step 8 - Press Shift+F4 for Auto Increment First (Auto increment and decrement) (QF-035).
    # (Edit > "Auto Increment First Shift+F4". Excel: starts with Rm6_Lt6_.)
    Auto Increment Or Decrement Via Edit Menu                                                inc_first
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A3    Rm6_Lt5__A2

    #Step 9 - Select the empty Relay 4 join directly below Relay 3 (QF-035).
    Join Should Be Empty                                                                     ${RELAYS_SYMBOL}    A4
    Select Join                                                                              ${RELAYS_SYMBOL}    A4
    Selected Joins Should Be                                                                 ${RELAYS_SYMBOL}    A4

    #Step 10 - Press F11, or Option+F11 on macOS, for Auto Decrement Last (Auto increment and decrement) (QF-035).
    # (Edit > "Auto Decrement Last ⌘F11". Excel: starts with Rm6_Lt5_.)
    Auto Increment Or Decrement Via Edit Menu                                                dec_last
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A4    Rm6_Lt5__A1

    #Step 11 - Select the empty Relay 5 join directly below Relay 4 (QF-035).
    Join Should Be Empty                                                                     ${RELAYS_SYMBOL}    A5
    Select Join                                                                              ${RELAYS_SYMBOL}    A5
    Selected Joins Should Be                                                                 ${RELAYS_SYMBOL}    A5

    #Step 12 - Press Shift+F11 for Auto Decrement First (Auto increment and decrement) (QF-035).
    # (Edit > "Auto Decrement First Shift+F11". Excel: starts with Rm5_Lt5_.)
    Auto Increment Or Decrement Via Edit Menu                                                dec_first
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A5    Rm5_Lt5__A1

    #Step 13 - Select the empty Relay 6 join directly below Relay 5 (QF-034).
    Join Should Be Empty                                                                     ${RELAYS_SYMBOL}    A6
    Select Join                                                                              ${RELAYS_SYMBOL}    A6
    Selected Joins Should Be                                                                 ${RELAYS_SYMBOL}    A6

    #Step 14 - Press Shift+Down twice (QF-034).
    Extend Selection Down                                                                    count=2
    Selected Joins Should Be                                                                 ${RELAYS_SYMBOL}    A6    A7    A8

    #Step 15 - Press F4 (Auto increment and decrement) (QF-034).
    # (Base = A5 'Rm5_Lt5__A1'. Excel: Rm5_Lt6_, Rm5_Lt7_, Rm5_Lt8_.)
    Auto Increment Or Decrement Via Edit Menu                                                inc_last
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A6    Rm5_Lt5__A2
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A7    Rm5_Lt5__A3
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A8    Rm5_Lt5__A4

    #Step 16 - Press Shift+F4 with Relay 6 to 8 still selected (Auto increment and decrement) (QF-034).
    # (After an Edit menu action the app moves the focus to the tree and disables the Edit items, so A6-A8 are
    # selected again. Excel: Rm6_Lt5_, Rm7_Lt5_, Rm8_Lt5_.)
    Reselect Joins                                                                           ${RELAYS_SYMBOL}    A6    A7    A8
    Auto Increment Or Decrement Via Edit Menu                                                inc_first
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A6    Rm6_Lt5__A1
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A7    Rm7_Lt5__A1
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A8    Rm8_Lt5__A1

    #Step 17 - Press F11, or Option+F11 on macOS, with Relay 6 to 8 still selected (Auto increment and decrement) (QF-034).
    # (Decrement Last floors at 0, so the app gives three identical names. Excel: Rm5_Lt4_, Rm5_Lt3_, Rm5_Lt2_.)
    Reselect Joins                                                                           ${RELAYS_SYMBOL}    A6    A7    A8
    Auto Increment Or Decrement Via Edit Menu                                                dec_last
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A6    Rm5_Lt5__A0
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A7    Rm5_Lt5__A0
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A8    Rm5_Lt5__A0

    #Step 18 - Press Shift+F11 with Relay 6 to 8 still selected (Auto increment and decrement) (QF-034).
    # (Excel: Rm4_Lt5_, Rm3_Lt5_, Rm2_Lt5_.)
    Reselect Joins                                                                           ${RELAYS_SYMBOL}    A6    A7    A8
    Auto Increment Or Decrement Via Edit Menu                                                dec_first
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A6    Rm4_Lt5__A1
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A7    Rm3_Lt5__A1
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A8    Rm2_Lt5__A1


*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_32
${PROJECT_NAME}                                                                              AGT_853_32
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
# Tree name = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
# Module name (default prefix in the dialog); the app adds '_A<n>' to the prefix (B2-13).
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${FIREPLACE_PREFIX}                                                                          FP_
${FIREPLACE_SIGNAL}                                                                          FP__A1
# Excel "Slot-03 Relay 1" = CP4N 'Slot-05: Relays' Port-01.
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays


*** Test Cases ***
Direct Module Deletion From Programming Node
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Solution open with CP4N; 1-Relay device added to Relay 1 with generated module in Programming.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Select Device Library Source                                                             ThirdParty
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    ${FIREPLACE_PREFIX}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${FIREPLACE_SIGNAL}
    Close All Symbol Editors

    # Setup - Expand Programming Tree to view the generated module for the Relay 1 device.
    Programming Module Count Should Be                                                       1
    ${module_id}=                                                                            Get Programming Module Id    ${RELAY_X1_MODULE}

    #Step 2 - In the Programming Tree, select the generated SIMPL module and press Delete.
    # (The app shows the generic "Delete Symbol: <module>?" confirmation without a hardware-link warning, B4-14.)
    Open Delete Symbol Dialog                                                                ${module_id}

    #Step 3 - Confirm deletion if a confirmation dialog appears.
    Confirm Delete Symbol Dialog                                                             ${module_id}
    # By design (confirmed by user, 7 Dec): no hardware-link warning follows the module delete.
    No Dialog Should Be Open
    Programming Module Count Should Be                                                       0
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    0

    #Step 4 - Inspect Slot-03 → Relay 1 in the Hardware Tree.
    # By design (confirmed by user, 7 Dec): deleting the module shows no warning; the device stays on Relay 1 and its signal stays on the Relays slot join.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${FIREPLACE_SIGNAL}
    Close All Symbol Editors
    # (No crash: the tree still reacts.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Tree Row Should Be Selected                                                              ${RELAYS_SLOT}

    #Step 5 - Compile Solution (F12).
    # (F12 with the toolbar Build as fallback, N-11 / B2-12. The orphan 'FP__A1' on Relays A1 gives only a warning.)
    Compile And Verify Success                                                               ${PROJECT_NAME}
    Build Output Should Show Module Count                                                    0

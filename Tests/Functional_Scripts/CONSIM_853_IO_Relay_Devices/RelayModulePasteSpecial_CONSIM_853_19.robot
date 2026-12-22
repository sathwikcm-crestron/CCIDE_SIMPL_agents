*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_19
${PROJECT_NAME}                                                                              AGT_853_19
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    Generic digital input (Digital Input Control)    Generic relay-controlled device (One LOW-Voltage Relay)
...                                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))    Motion Detector (Dry Contact (Closes on motion))
# Tree name = '(Generic) <library name>'; module name = default prefix in the dialog.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${MODULE_JOIN}                                                                               Relay_State
${PREFIX}                                                                                    Zone1_FP_
# The app adds '_A<n>' to the prefix (B3-4): Relay 1 -> 'Zone1_FP__A1'.
${RELAY_1_SIGNAL}                                                                            Zone1_FP__A1
# Increment Last Numeric Component of 'Zone1_FP__A1' (B3-8).
${COPY_1_SIGNAL}                                                                             Zone1_FP__A2
${COPY_2_SIGNAL}                                                                             Zone1_FP__A3
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
${PROGRAMMING_ROW}                                                                           Programming


*** Test Cases ***
Interaction Verify Paste Special Makes Incremented Copies Of A Relay Device Module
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

    #Step 3 - In the Device Library, select the Third-Party source.
    Select Device Library Source                                                             ThirdParty
    FOR                                                                                      ${device}    IN    @{RELAY_IO_DEVICES}
        Device Should Be Listed In Library                                                   ${device}    ThirdParty
    END

    #Step 4 - Double-click Fireplace.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAY_X1_MODULE}

    #Step 5 - Replace the prefix with `Zone1_FP_`, and click OK.
    Handle Default Logic Prefix Dialog                                                       ${PREFIX}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${RELAY_1_SIGNAL}

    #Step 6 - Open the Fireplace module under Programming.
    ${module_id}=                                                                            Get Programming Module Id    ${RELAY_X1_MODULE}
    Open Slot Symbol Detail View                                                             ${module_id}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${RELAY_1_SIGNAL}
    Symbol Signals Should Start With                                                         ${RELAY_X1_MODULE}    ${PREFIX}
    Close All Symbol Editors

    #Step 7 - Select the Fireplace module, and press Ctrl+C (Cmd+C on macOS).
    # (Toolbar Copy; the Cmd+C key sent by the test tools has no effect, B3-5.)
    Select Tree Row                                                                          ${module_id}
    Click Toolbar Button                                                                     Copy
    Toolbar Button Should Be Enabled                                                         Paste Special

    #Step 8 - Select the Programming node.
    Select Tree Row                                                                          ${PROGRAMMING_ROW}
    Tree Row Should Be Selected                                                              ${PROGRAMMING_ROW}

    #Step 9 - Press Ctrl+Shift+V to open Paste Special.
    # (Cmd+Shift+V is sent as an OS keystroke; the toolbar Paste Special button is used when it does not reach the app.)
    Open Paste Special Dialog
    Paste Special Dialog Should Show Defaults                                                copies=1    component=First

    #Step 10 - Enter 2 copies, choose Increment Last Numeric Component, and keep Increment Signal Names checked (Paste
    # Special).
    Set Paste Special Options                                                                2    component=Last

    #Step 11 - Click OK in the Paste Special dialog.
    # (Recalculated, plan 853_19: Increment Last raises the last number of 'Zone1_FP__A1', so the copies get 'Zone1_FP__A2'
    # and 'Zone1_FP__A3'; Excel's 'Zone2_FP_' / 'Zone3_FP_' is what Increment First gives, B3-8.)
    Confirm Paste Special
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    3
    Module Numbers Should Be Unique
    ${copy_1_id}=                                                                            Get Programming Module Id    ${RELAY_X1_MODULE}    index=1
    ${copy_2_id}=                                                                            Get Programming Module Id    ${RELAY_X1_MODULE}    index=2
    Open Slot Symbol Detail View                                                             ${copy_1_id}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${COPY_1_SIGNAL}
    Open Slot Symbol Detail View                                                             ${copy_2_id}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${COPY_2_SIGNAL}
    Open Slot Symbol Detail View                                                             ${module_id}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${RELAY_1_SIGNAL}

    #Step 12 - Open the CP4N Relays slot symbol in the detail view.
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${RELAY_1_SIGNAL}
    Programmed Input Join Count Should Be                                                    ${RELAYS_SYMBOL}    1
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    1

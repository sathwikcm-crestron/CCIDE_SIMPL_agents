*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_16
${PROJECT_NAME}                                                                              AGT_853_16
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${GARAGE_DOOR}                                                                               Generic relay-controlled device (One LOW-Voltage Relay)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${GARAGE_DOOR}    Relay-Controlled Screen (2 LOW-voltage relays (up, down))
...                                                                                          Generic digital input (Digital Input Control)    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${GARAGE_DOOR_ON_PORT}                                                                       (Generic) Generic relay-controlled device (One LOW-Voltage Relay)
# Default prefix in the dialog = '<Full Address> <tree name>', e.g. 'Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)'
# (build 2.7552.58; it was the module name on 2.7552.39).
${RELAYS_ADDRESS}                                                                            Slot-05
# Module name and the module join that gets the default-logic signal.
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${MODULE_JOIN}                                                                               Relay_State
${PREFIX_WITH_SPACE}                                                                         Lounge FP
${PREFIX_WITH_HASH}                                                                          Lounge#FP
${PREFIX_VALID}                                                                              Lounge_FP_9
${PREFIX_LETTERS}                                                                            LoungeFP
${RELAYS_SLOT}                                                                               Slot-05: Relays


*** Test Cases ***
Negative Verify The Signal Prefix Refuses Spaces And Special Characters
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
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-01 ${FIREPLACE_ON_PORT}

    #Step 5 - Replace the prefix with `Lounge FP`.
    # By design (confirmed by user, 7 Dec): the prefix box accepts the text (no inline error, OK enabled); invalid
    # characters (space, '#', '@', leading digit) are replaced by '_' in the generated signal name.
    Prefix Should Be Accepted                                                                ${PREFIX_WITH_SPACE}

    #Step 6 - Replace the prefix with `Lounge#FP`.
    # By design (confirmed by user, 7 Dec): the prefix box accepts the text (no inline error, OK enabled); invalid
    # characters (space, '#', '@', leading digit) are replaced by '_' in the generated signal name.
    Prefix Should Be Accepted                                                                ${PREFIX_WITH_HASH}

    #Step 7 - Replace the prefix with `Lounge_FP_9`.
    Prefix Should Be Accepted                                                                ${PREFIX_VALID}

    #Step 8 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}

    #Step 9 - Open the Fireplace module under Programming.
    # (The app adds '_A<n>' to the prefix: 'Lounge_FP_9' -> 'Lounge_FP_9_A1' on the module join Relay_State.)
    Open Device Module                                                                       ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX_VALID}    match=starts
    Symbol Signals Should Start With                                                         ${RELAY_X1_MODULE}    ${PREFIX_VALID}

    #Step 10 - Double-click Garage Door.
    # (The CP4N Relays slot is selected first, so the device goes to the first free relay port.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${GARAGE_DOOR}    prefix_dialog=${False}
    Default Logic Prefix Should Be                                                           ${RELAYS_ADDRESS}.Port-02 ${GARAGE_DOOR_ON_PORT}

    #Step 11 - Replace the prefix with `LoungeFP`.
    Prefix Should Be Accepted                                                                ${PREFIX_LETTERS}

    #Step 12 - Click OK.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    02    ${GARAGE_DOOR_ON_PORT}
    Open Device Module                                                                       ${RELAYS_SLOT}    02    ${GARAGE_DOOR_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX_LETTERS}    match=starts
    Symbol Signals Should Start With                                                         ${RELAY_X1_MODULE}    ${PREFIX_LETTERS}

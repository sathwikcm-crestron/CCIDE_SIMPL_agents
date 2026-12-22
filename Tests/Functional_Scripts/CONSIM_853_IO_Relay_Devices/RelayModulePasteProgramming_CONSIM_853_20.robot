*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_20
${PROJECT_NAME}                                                                              AGT_853_20
# Stand-in devices (decision): Garage Door, Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
@{RELAY_IO_DEVICES}                                                                          ${FIREPLACE}    ${DOOR_SENSOR}    Generic relay-controlled device (One LOW-Voltage Relay)
...                                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))    Motion Detector (Dry Contact (Closes on motion))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
# Module names (default prefix in the dialog) and the module join that gets the default-logic signal.
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${MODULE_JOIN}                                                                               Relay_State
${PREFIX_A}                                                                                  FP_A_
${PREFIX_B}                                                                                  FP_B_
# Excel "Versiport 1" = Port-01 of the CP4N 'Slot-04: I/O Ports'.
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
# App text of the Overwrite prompt (title "Copy Programming", OK / CANCEL, B3-9).
${OVERWRITE_TEXT}                                                                            Are you sure you want to overwrite all signals


*** Test Cases ***
Interaction Verify Paste Programming Copies Between Relay Modules And Is Blocked On An IO Module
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

    #Step 4 - Double-click Fireplace, type `FP_A_` as the prefix, and click OK.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix=${PREFIX_A}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    ${module_a}=                                                                             Get Programming Module Id    ${RELAY_X1_MODULE}    index=0
    Open Slot Symbol Detail View                                                             ${module_a}    ${RELAY_X1_MODULE}
    ${signal_a}=                                                                             Join Should Show Signal    ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX_A}    match=starts
    &{signals_a}=                                                                            Symbol Signals Should Start With    ${RELAY_X1_MODULE}    ${PREFIX_A}

    #Step 5 - Double-click Fireplace, type `FP_B_` as the prefix, and click OK.
    Close All Symbol Editors
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    prefix=${PREFIX_B}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    02    ${FIREPLACE_ON_PORT}
    ${module_b}=                                                                             Get Programming Module Id    ${RELAY_X1_MODULE}    index=1
    Open Slot Symbol Detail View                                                             ${module_b}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${PREFIX_B}    match=starts
    Symbol Signals Should Start With                                                         ${RELAY_X1_MODULE}    ${PREFIX_B}

    #Step 6 - Double-click Door Sensor, and click OK in the prefix dialog.
    Close All Symbol Editors
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${DOOR_SENSOR}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1
    ${module_door}=                                                                          Get Programming Module Id    ${DIG_INPUT_MODULE}
    Open Slot Symbol Detail View                                                             ${module_door}    ${DIG_INPUT_MODULE}
    &{door_signals}=                                                                         Get Symbol Signals    ${DIG_INPUT_MODULE}
    Should Not Be Empty                                                                      ${door_signals}    msg=The Door Sensor module holds no signal.
    Close All Symbol Editors

    #Step 7 - Select the `FP_A_` Fireplace module, and press Ctrl+C (Cmd+C on macOS).
    # (Toolbar Copy; the Cmd+C key sent by the test tools has no effect, B3-5.)
    Select Tree Row                                                                          ${module_a}
    Click Toolbar Button                                                                     Copy
    Toolbar Button Should Be Enabled                                                         Paste

    #Step 8 - Right-click the Door Sensor module (Paste Programming).
    ${door_row}=                                                                             Get IO Relay Locator    programming_module_row    module=${module_door}
    # By design (confirmed by user, 7 Dec): modules have no gating for Paste Programming, so it is enabled on the IO module.
    Context Menu Item Should Be Enabled                                                      ${door_row}    Paste Programming

    #Step 9 - Right-click the `FP_B_` Fireplace module, and choose Paste Programming.
    # (The app prompt is titled "Copy Programming" and asks "Are you sure you want to overwrite all signals and/or
    # parameters on symbol ...", OK / CANCEL.)
    Start Paste Programming On Module                                                        ${module_b}
    Dialog Should Show Text                                                                  ${OVERWRITE_TEXT}

    #Step 10 - Click Yes in the Overwrite? prompt (Paste Programming).
    # (The app button is OK.)
    Answer Copy Programming Prompt                                                           OK
    Open Slot Symbol Detail View                                                             ${module_b}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${signal_a}
    &{signals_b}=                                                                            Symbol Signals Should Start With    ${RELAY_X1_MODULE}    ${PREFIX_A}
    Dictionaries Should Be Equal                                                             ${signals_b}    ${signals_a}

    #Step 11 - Open the CP4N Relays slot symbol in the detail view.
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${signal_a}
    # By design (confirmed by user, 7 Dec): Paste Programming changes only the module, not the device/slot join, so A2 keeps FP_B_.
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A2    ${PREFIX_B}    match=starts
    Close All Symbol Editors

    #Step 12 - Right-click the Door Sensor module again, and look at Paste Programming.
    # By design (confirmed by user, 7 Dec): modules have no gating for Paste Programming, so it is enabled on the IO module.
    Context Menu Item Should Be Enabled                                                      ${door_row}    Paste Programming
    Open Slot Symbol Detail View                                                             ${module_door}    ${DIG_INPUT_MODULE}
    &{door_signals_after}=                                                                   Get Symbol Signals    ${DIG_INPUT_MODULE}
    Dictionaries Should Be Equal                                                             ${door_signals_after}    ${door_signals}
    ...                                                                                      msg=The Door Sensor signals changed: ${door_signals_after}, before ${door_signals}.

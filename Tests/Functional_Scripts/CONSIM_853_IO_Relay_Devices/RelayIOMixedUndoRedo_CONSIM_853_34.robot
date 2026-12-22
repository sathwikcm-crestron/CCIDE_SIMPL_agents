*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_34
${PROJECT_NAME}                                                                              AGT_853_34
# Stand-in devices (decision): Motorized Screen and Door Sensor are not in the SDK of 2.7552.39.
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
${MOTORIZED_SCREEN}                                                                          Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Tree names = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
${MOTORIZED_SCREEN_ON_PORT}                                                                  (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))
# Module names (default prefix in the dialog).
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${RELAY_X2_MODULE}                                                                           Generic Relay Control (x2) (cm)
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${FIREPLACE_PREFIX}                                                                          FP_
${DOOR_PREFIX}                                                                               Door_
${SCREEN_PREFIX}                                                                             Scr_
# Excel "Slot-03 Relay n" = CP4N 'Slot-05: Relays' Port-0n; "Slot-04 Versiport 1" = 'Slot-04: I/O Ports' Port-01.
${RELAYS_SLOT}                                                                               Slot-05: Relays
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports


*** Test Cases ***
Deep Mixed-Action Undo Redo Stacking
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Clean CP4N solution.
    # (Solution open with CP4N; Slot-03 (Relays) and Slot-04 (I/O Ports) available.)
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0
    Programming Module Count Should Be                                                       0
    Undo Should Be Disabled
    Select Device Library Source                                                             ThirdParty

    #Step 2 - Perform Action 1: Add 1-Relay device to Relay 1.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    ${FIREPLACE_PREFIX}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 3 - Perform Action 2: Add Digital IO device to Versiport 1.
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${DOOR_SENSOR}    ${DOOR_PREFIX}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    Programming Module Count Should Be                                                       2
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1

    #Step 4 - Perform Action 3: Delete 1-Relay device from Relay 1.
    Delete Device On Port                                                                    ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    0
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1

    #Step 5 - Perform Action 4: Add 2-Relay device to Relay 2–3.
    # (Dropped on Relay 2; the second port shows 'Port-03: BLOCKED'.)
    ${relay_2}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=02
    Drop IO Relay Device On Target                                                           ${MOTORIZED_SCREEN}    ${relay_2}    ${SCREEN_PREFIX}    button=OK
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}
    Programming Module Count Should Be                                                       2
    Module Count By Name Should Be                                                           ${RELAY_X2_MODULE}    1

    #Step 6 - Press Ctrl+Z / Cmd+Z 4 times sequentially (Undo x4).
    # (Toolbar Undo with the tree focused; the Cmd+Z key sent by the test tools has no effect, N-9. Recalculated, plan
    # 853_34: one add = 2 undo steps, a delete = 1, plus no-op steps - 9 clicks were needed live, so Undo is clicked until
    # it is disabled and the clean end state is checked, B2-8 / B4-16.)
    ${undo_clicks}=                                                                          Undo Until Disabled
    Log                                                                                      Undo clicks to a clean solution: ${undo_clicks}    console=yes
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    02
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    03
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    01
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0
    Programming Module Count Should Be                                                       0

    #Step 7 - Press Ctrl+Y / Cmd+Shift+Z 4 times sequentially (Redo x4).
    # (Toolbar Redo, clicked until it is disabled - 9 clicks live, see step 6.)
    ${redo_clicks}=                                                                          Redo Until Disabled
    Log                                                                                      Redo clicks back to the final state: ${redo_clicks}    console=yes
    # (Diagnostic only: logs the tree state after the redo pass.)
    Log Port Row Ids                                                                         ${RELAYS_SLOT}
    Log Port Row Ids                                                                         ${IO_PORTS_SLOT}
    ${module_ids}=                                                                           Get Programming Module Ids
    Log                                                                                      Programming after redo: ${module_ids}    console=yes
    # Expected to fail: Need to raise a bug 4 (2.7552.58) – the redo pass stops one step short (Redo disabled after 8
    # clicks, 9 undo clicks): the delete of the Fireplace is not redone, so it is back on Relay 1 with its module 'S-1'.
    Run Keyword And Continue On Failure                                                      Port Should Be Empty    ${RELAYS_SLOT}    01
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    Device Should Occupy Ports                                                               ${RELAYS_SLOT}    02    ${MOTORIZED_SCREEN_ON_PORT}
    Run Keyword And Continue On Failure                                                      Module Count By Name Should Be    ${RELAY_X1_MODULE}    0
    # Expected to fail: Need to raise a bug 4 – after undo/redo the Programming tree is out of sync with the hardware - a
    # module can be missing and two modules end up with the same number 'S-2'.
    Run Keyword And Continue On Failure                                                      Programming Module Count Should Be    2
    Run Keyword And Continue On Failure                                                      Module Count By Name Should Be    ${RELAY_X2_MODULE}    1
    Run Keyword And Continue On Failure                                                      Module Count By Name Should Be    ${DIG_INPUT_MODULE}    1
    Run Keyword And Continue On Failure                                                      Module Numbers Should Be Unique

    #Step 8 - Compile Solution (F12).
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12. The orphan 'FP__A1' on Relays A1 gives only a warning, B2-2.)
    # Expected to fail: Need to raise a bug 4 – when the dig_input module is missing after the redo pass (see step 7), the
    # build crashes with "[CompilationProgramProvider.PropagateModuleInfosToEmbeddedModules][KeyNotFoundException]" +
    # "Unhandled exception during program compilation: Index was outside the bounds of the array."
    Run Keyword And Continue On Failure                                                      Compile And Verify Success    ${PROJECT_NAME}
    Run Keyword And Continue On Failure                                                      Build Output Should Show Module Count    2
    # (Diagnostic only: logs the Build Output text.)
    ${build_output}=                                                                         Get Text    ${CCIDE_Locators}[build_output][console_output_id]
    Log                                                                                      Build Output: ${build_output}    console=yes

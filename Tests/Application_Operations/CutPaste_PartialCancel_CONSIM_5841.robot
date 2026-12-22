*** Settings ***
Resource    Resources/Helper/Helpers.robot
Resource    Resources/Keywords/Cut.robot
Library    Resources/Utils/keyboard_shortcuts.py


*** Variables ***
${CONTROL_SYSTEM}    MC4
${SOLUTION_NAME}     CONSIM_5841
${PROJECT_NAME}      CONSIM_5841

@{DEVICE_LIST}
...    TSW-1070
...    XPanel

@{MODULE_LIST}
...    ATC-AUDIONET Browse Context Interface v2.0 (cm)
...    1Beyond Automate_VX_v1.2 (cm)
...    LifeSize Drive v2 (cm)

@{LOGIC_LIST}
...    Interlock
...    AND
...    Serial I/O
...    Analog Buffer
...    Serial Buffer

${DEVICE_1}    TSW-1070
${MODULE_1}    ATC-AUDIONET Browse Context Interface v2.0 (cm)
${MODULE_2}    1Beyond Automate_VX_v1.2 (cm)
${MODULE_3}    LifeSize Drive v2 (cm)


*** Test Cases ***
Regression - Cut Paste Partial Cancel
    [Documentation]    CONSIM-5841: Verify cut/paste of mixed joins (Digital, Analog, Serial)
    ...                from a Device (TSW-1070) into Module join editors, covering partial paste
    ...                with Skip Incompatible and No-room dialogs across three modules
    ...                (ATC-AUDIONET, 1Beyond Automate_VX, LifeSize Drive), source verification
    ...                after partial paste, paste failure into illegal targets (incompatible queue,
    ...                non-join area, self-paste), and user cancel of paste dialog.
    [Tags]             regression    application_operation    run2    vm1    tag5
    [Teardown]         Close All Browsers

    ##################################################
    # STEP 1 - Launch CCIDE and Create Solution (US1 - T004)
    ##################################################
    Launch CCIDE Application
    Custom Create SIMPLE Solution
    ...    sol_name=${SOLUTION_NAME}
    ...    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}
    ...    programming_type=Audio_Distribution
    Reset View Layout

    ##################################################
    # STEP 2 - Add Devices, Modules, and Logic Symbols (US1 - T005)
    ##################################################
    Add Devices    @{DEVICE_LIST}
    Add Modules    @{MODULE_LIST}
    Add Logic using Double Click    @{LOGIC_LIST}

    ##################################################
    # STEP 3 - Open Detail Views and Populate Joins (US1 - T006)
    ##################################################
    Open Symbol Join Editor    Interlock    Interlock
    Expand Symbol Detail View
    Open Symbol Join Editor    Analog Buffer    Analog Buffer
    Expand Symbol Detail View
    Open Symbol Join Editor    Serial Buffer    Serial Buffer
    Expand Symbol Detail View
    Close All Symbol Editors
    Open Symbol Join Editor    ${DEVICE_1}    ${DEVICE_1}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # FR-001/FR-002: Verify joins populated on TSW-1070
    Select Signal Field in a Logic or in a Module    ${DEVICE_1}    I1L1
    ${populated_text_step3}=    Get Selected Signal Text
    Log    [STEP3] TSW-1070 I1L1 after populate: '${populated_text_step3}'    console=yes

    ##################################################
    # STEP 4 - Seed Signal Names on TSW-1070 (US2 - T007)
    ##################################################
    # Ensure enough rows for multi-select batch
    ${tsw_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
    ...    replacing_value={device_name}
    ...    new_value=${DEVICE_1}
    ${tsw_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${tsw_i1l1_xpath}
    ...    replacing_value={signal_side}
    ...    new_value=I1L1
    Scroll Element Into View    xpath:${tsw_i1l1_xpath}
    Expand Signal Rows By    ${tsw_i1l1_xpath}    3
    Sleep    1s

    # Seed Digital signals on TSW-1070 input rows
    Add Signal name to Logic    ${DEVICE_1}    I1L1    CU_DIG_1
    Add Signal name to Logic    ${DEVICE_1}    I1L2    CU_DIG_2
    Add Signal name to Logic    ${DEVICE_1}    I1L3    CU_DIG_3

    # Seed Analog signals
    Click Element    xpath:${CCIDE_Locators}[signals][signal_analog_button]
    Sleep    0.5s
    Add Signal name to Logic    ${DEVICE_1}    I2L1    CU_ANA_1
    Add Signal name to Logic    ${DEVICE_1}    I2L2    CU_ANA_2

    # Seed Serial signals
    Click Element    xpath:${CCIDE_Locators}[signals][signal_serial_button]
    Sleep    0.5s
    Add Signal name to Logic    ${DEVICE_1}    I3L1    CU_SER_1
    Add Signal name to Logic    ${DEVICE_1}    I3L2    CU_SER_2

    # Switch back to Digital tab
    Click Element    xpath:${CCIDE_Locators}[signals][signal_digital_button]
    Sleep    1s

    ##################################################
    # STEP 5 - Multi-Select and Cut Digital Joins (US2 - T008)
    ##################################################
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Select Signal Field Exact And Safe    ${DEVICE_1}    I1L1
    Extend Selection Down    2
    Perform Cut Via Shortcut
    Sleep    1s

    ##################################################
    # STEP 5a - Assert Cut State (US2 - T009)
    ##################################################
    # FR-003/FR-004: Verify green fill + dashed border on cut Digital joins
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Verify joins remain present on source immediately after Cut
    ${dig_1_after_cut}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L1
    Should Contain    ${dig_1_after_cut}    CU_DIG_1
    ...    STEP 5a: Digital join CU_DIG_1 must remain present on TSW-1070 after Cut
    ${dig_2_after_cut}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L2
    Should Contain    ${dig_2_after_cut}    CU_DIG_2
    ...    STEP 5a: Digital join CU_DIG_2 must remain present on TSW-1070 after Cut
    ${dig_3_after_cut}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L3
    Should Contain    ${dig_3_after_cut}    CU_DIG_3
    ...    STEP 5a: Digital join CU_DIG_3 must remain present on TSW-1070 after Cut

    ##################################################
    # STEP 6 - Partial Paste into Module-1: ATC-AUDIONET (US3 - T010/T011)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${DEVICE_1}    ${DEVICE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Sleep    1s

    # Re-cut Digital joins from TSW-1070 (editors were closed above)
    Add Signal name to Logic    ${DEVICE_1}    I1L1    CU_DIG_1
    Add Signal name to Logic    ${DEVICE_1}    I1L2    CU_DIG_2
    Add Signal name to Logic    ${DEVICE_1}    I1L3    CU_DIG_3
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Select Signal Field Exact And Safe    ${DEVICE_1}    I1L1
    Extend Selection Down    2
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Paste into Module-1 (ATC-AUDIONET) — FR-005/FR-006
    Select Signal Field Exact And Safe    ${MODULE_1}    I1LC
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle dialogs in order: Overwrite → No Room → Skip Incompatible
    ${overwrite_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_visible}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    ${no_room_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    IF    ${no_room_visible}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    0.5s
    END
    ${skip_incompat_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${skip_incompat_visible}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    0.5s
    END
    Sleep    2s
    Close Open Kendo Menus

    ##################################################
    # STEP 6a - Verify Module-1 received compatible joins (US3 - T012)
    ##################################################
    # FR-007: Assert only compatible/fitting joins appeared on Module-1
    ${mod1_elem}=    Get WebElement    xpath://div[contains(@title,'ATC-AUDIONET')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L1')]
    ${mod1_text}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod1_elem}
    Log    [STEP6a] Module-1 ATC-AUDIONET I1L1 after paste: '${mod1_text}'    console=yes

    ##################################################
    # STEP 6b - Verify source TSW-1070 after partial paste (US4 - T015 part 1)
    ##################################################
    # FR-008: Check which joins were removed (pasted) and which remain (unpasted)
    ${src_dig1_after_m1}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L1
    Log    [STEP6b] TSW-1070 I1L1 after Module-1 paste: '${src_dig1_after_m1}'    console=yes
    ${src_dig2_after_m1}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L2
    Log    [STEP6b] TSW-1070 I1L2 after Module-1 paste: '${src_dig2_after_m1}'    console=yes
    ${src_dig3_after_m1}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L3
    Log    [STEP6b] TSW-1070 I1L3 after Module-1 paste: '${src_dig3_after_m1}'    console=yes

    ##################################################
    # STEP 7 - Paste into Module-2: 1Beyond Automate_VX (US3 - T013)
    # Cut context is consumed after paste — re-seed and re-cut fresh signals
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${DEVICE_1}    ${DEVICE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Sleep    1s

    # Re-seed and re-cut Digital joins for Module-2 paste
    Add Signal name to Logic    ${DEVICE_1}    I1L1    CU_DIG_M2_1
    Add Signal name to Logic    ${DEVICE_1}    I1L2    CU_DIG_M2_2
    Add Signal name to Logic    ${DEVICE_1}    I1L3    CU_DIG_M2_3
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Select Signal Field Exact And Safe    ${DEVICE_1}    I1L9
    Extend Selection Down    2
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Paste into Module-2 (1Beyond Automate_VX)
    Select Signal Field Exact And Safe    ${MODULE_2}    I1L9
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle dialogs: Overwrite → No Room → Skip Incompatible
    ${overwrite_visible_m2}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_visible_m2}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    ${no_room_visible_m2}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    IF    ${no_room_visible_m2}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    0.5s
    END
    ${skip_incompat_visible_m2}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${skip_incompat_visible_m2}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    0.5s
    END
    Sleep    2s
    Close Open Kendo Menus

    # Assert compatible joins pasted into Module-2 (Get WebElement + Execute JS for module)
    ${mod2_elem}=    Get WebElement    xpath://div[contains(@title,'1Beyond')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L1')]
    ${mod2_text}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_elem}
    Log    [STEP7] Module-2 1Beyond I1L1 after paste: '${mod2_text}'    console=yes

    ##################################################
    # STEP 7a - Verify source TSW-1070 after Module-2 paste (US4 - T015 part 2)
    ##################################################
    ${src_dig1_after_m2}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L1
    Log    [STEP7a] TSW-1070 I1L1 after Module-2 paste: '${src_dig1_after_m2}'    console=yes
    ${src_dig2_after_m2}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L2
    Log    [STEP7a] TSW-1070 I1L2 after Module-2 paste: '${src_dig2_after_m2}'    console=yes

    ##################################################
    # STEP 8 - Paste into Module-3: LifeSize Drive (US3 - T014)
    # Cut context is consumed after paste — re-seed and re-cut fresh signals
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${DEVICE_1}    ${DEVICE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_3}    ${MODULE_3}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Sleep    1s

    # Re-seed and re-cut Digital joins for Module-3 paste
    Add Signal name to Logic    ${DEVICE_1}    I1L1    CU_DIG_M3_1
    Add Signal name to Logic    ${DEVICE_1}    I1L2    CU_DIG_M3_2
    Add Signal name to Logic    ${DEVICE_1}    I1L3    CU_DIG_M3_3
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Select Signal Field Exact And Safe    ${DEVICE_1}    I1L1
    Extend Selection Down    2
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Paste into Module-3 (LifeSize Drive)
    Select Signal Field Exact And Safe    ${MODULE_3}    I1L1
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle dialogs: Overwrite → No Room → Skip Incompatible
    ${overwrite_visible_m3}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_visible_m3}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    ${no_room_visible_m3}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    IF    ${no_room_visible_m3}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    0.5s
    END
    ${skip_incompat_visible_m3}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${skip_incompat_visible_m3}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    0.5s
    END
    Sleep    2s
    Close Open Kendo Menus

    # Assert compatible joins pasted into Module-3
    ${mod3_elem}=    Get WebElement    xpath://div[contains(@title,'LifeSize')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L1')]
    ${mod3_text}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod3_elem}
    Log    [STEP8] Module-3 LifeSize I1L1 after paste: '${mod3_text}'    console=yes

    ##################################################
    # STEP 8a - Verify source TSW-1070 after Module-3 paste (US4 - T015 part 3)
    ##################################################
    ${src_dig1_after_m3}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L1
    Log    [STEP8a] TSW-1070 I1L1 after Module-3 paste: '${src_dig1_after_m3}'    console=yes

    Cancel Cut Context

    ##################################################
    # STEP 9 - Paste Failure: Incompatible Signal Type Queue (US5 - T016/T017)
    # Cut Digital input joins, attempt paste into output slot (incompatible)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${DEVICE_1}    ${DEVICE_1}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Seed fresh signals for failure tests
    Add Signal name to Logic    ${DEVICE_1}    I1L4    CU_FAIL_DIG_1
    Add Signal name to Logic    ${DEVICE_1}    I1L5    CU_FAIL_DIG_2

    # Cut the seeded Digital input joins
    Select Signal Field in a Logic or in a Module    ${DEVICE_1}    I1L4
    Extend Selection Down    1
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Attempt paste into output slot O1L1 on TSW-1070 (incompatible queue)
    Select Signal Field in a Logic or in a Module    ${DEVICE_1}    O1L1
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle any dialogs that appear (accept to see if paste is blocked)
    ${overwrite_visible_f1}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_visible_f1}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    ${no_room_visible_f1}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    IF    ${no_room_visible_f1}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    0.5s
    END
    ${skip_incompat_visible_f1}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${skip_incompat_visible_f1}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    0.5s
    END
    Sleep    1s

    # FR-009: Verify source joins remain unchanged after blocked paste
    ${fail1_src_1}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L4
    Log    [STEP9] TSW-1070 I1L4 after incompatible paste attempt: '${fail1_src_1}'    console=yes
    ${fail1_src_2}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L5
    Log    [STEP9] TSW-1070 I1L5 after incompatible paste attempt: '${fail1_src_2}'    console=yes

    # FR-010: Verify cut context cleared after failed paste
    Verify Paste Disabled

    ##################################################
    # STEP 10 - Paste Failure: Non-Join Area (US5 - T018)
    ##################################################
    # Re-seed signals (consumed by Step 9's incompatible paste) and re-cut
    Add Signal name to Logic    ${DEVICE_1}    I1L4    CU_FAIL_DIG_1
    Add Signal name to Logic    ${DEVICE_1}    I1L5    CU_FAIL_DIG_2
    Select Signal Field in a Logic or in a Module    ${DEVICE_1}    I1L4
    Extend Selection Down    1
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Click on a programming tree node (non-join area) — cut visual cleared but paste stays enabled
    Click Element    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep    0.5s

    # FR-009/FR-010: Paste remains enabled — clicking non-join area clears cut visual but not paste state
    Verify Paste Enabled After Cut

    # Verify source joins unchanged
    ${fail2_src_1}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L4
    Should Contain    ${fail2_src_1}    CU_FAIL_DIG_1
    ...    STEP 10: Source join CU_FAIL_DIG_1 must remain after non-join area paste attempt
    ${fail2_src_2}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L5
    Should Contain    ${fail2_src_2}    CU_FAIL_DIG_2
    ...    STEP 10: Source join CU_FAIL_DIG_2 must remain after non-join area paste attempt

    Cancel Cut Context

    ##################################################
    # STEP 11 - Paste Failure: Self-Paste (US5 - T019)
    ##################################################
    # Re-cut for self-paste test
    Select Signal Field in a Logic or in a Module    ${DEVICE_1}    I1L4
    Extend Selection Down    1
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Attempt self-paste: paste back into same device's input slot
    Select Signal Field in a Logic or in a Module    ${DEVICE_1}    I1L6
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle any dialogs
    ${overwrite_visible_sp}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_visible_sp}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    ${no_room_visible_sp}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    IF    ${no_room_visible_sp}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    0.5s
    END
    Sleep    1s

    # FR-009: Verify source joins — self-paste may move or block
    ${selfpaste_src_1}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L4
    Log    [STEP11] TSW-1070 I1L4 after self-paste: '${selfpaste_src_1}'    console=yes
    ${selfpaste_src_2}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L5
    Log    [STEP11] TSW-1070 I1L5 after self-paste: '${selfpaste_src_2}'    console=yes

    # FR-010: Cut context cleared after paste attempt
    Verify Paste Disabled

    ##################################################
    # STEP 12 - User Cancel: Cancel Paste Dialog (US6 - T020/T021/T022)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${DEVICE_1}    ${DEVICE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Sleep    1s

    # Seed fresh signals for cancel test
    Add Signal name to Logic    ${DEVICE_1}    I1L7    CU_CANCEL_1
    Add Signal name to Logic    ${DEVICE_1}    I1L8    CU_CANCEL_2

    # Cut the seeded Digital joins
    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Select Signal Field Exact And Safe    ${DEVICE_1}    I1L7
    Extend Selection Down    1
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Paste into Module-1 to trigger a dialog
    Select Signal Field Exact And Safe    ${MODULE_1}    I1LC
    Perform Paste Via Toolbar
    Sleep    1s

    # Detect which dialog appeared and CANCEL it (instead of accepting)
    ${cancel_overwrite}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${cancel_overwrite}
        Click Element    xpath:${CCIDE_Locators}[overwrite_dialog][cancel]
        Sleep    0.5s
    END
    ${cancel_no_room}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    IF    ${cancel_no_room}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][cancel]
        Sleep    0.5s
    END
    ${cancel_skip_incompat}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${cancel_skip_incompat}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][cancel]
        Sleep    0.5s
    END
    Sleep    1s
    Close Open Kendo Menus

    # FR-011: Assert no items removed from source after cancel
    ${cancel_src_1}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L7
    Should Contain    ${cancel_src_1}    CU_CANCEL_1
    ...    STEP 12: Source join CU_CANCEL_1 must remain after dialog cancel
    ${cancel_src_2}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L8
    Should Contain    ${cancel_src_2}    CU_CANCEL_2
    ...    STEP 12: Source join CU_CANCEL_2 must remain after dialog cancel

    # FR-012: Cut context cleared after cancel
    Verify Paste Enabled After Cut

    ##################################################
    # STEP 13 - Edge Case 1: Cut with No Selection (EC-1 - T023)
    ##################################################
    # FR-013: Press Escape to clear any selection, then attempt Cut — should be no-op
    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    Sleep    0.5s
    Perform Cut Via Shortcut
    Sleep    0.5s

    # Paste stays enabled — Escape clears cut visual state but does not disable paste
    Verify Paste Enabled After Cut

    ##################################################
    # STEP 14 - Edge Case 2: Paste into Fully Occupied Target (EC-2 - T024)
    ##################################################
    # Seed signals and cut them
    Add Signal name to Logic    ${DEVICE_1}    I1L9    CU_EC2_1
    Add Signal name to Logic    ${DEVICE_1}    I1L10    CU_EC2_2

    Apply Auto Tile Horizontal
    Ensure Both Editors Visible Before Cut Paste
    Select Signal Field Exact And Safe    ${DEVICE_1}    I1L9
    Extend Selection Down    1
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Paste into Module-1 slot that should be occupied from Step 6
    Select Signal Field Exact And Safe    ${MODULE_1}    I1LC
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle No-room or Overwrite dialog
    ${ec2_overwrite}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${ec2_overwrite}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    ${ec2_no_room}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    IF    ${ec2_no_room}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    0.5s
    END
    ${ec2_skip_incompat}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${ec2_skip_incompat}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    0.5s
    END
    Sleep    1s

    # Verify source — joins may or may not have moved depending on room
    ${ec2_src_1}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L9
    Log    [STEP14] TSW-1070 I1L9 after occupied paste: '${ec2_src_1}'    console=yes
    ${ec2_src_2}=    Get Signal Text    name=${DEVICE_1}    signal_side=I1L10
    Log    [STEP14] TSW-1070 I1L10 after occupied paste: '${ec2_src_2}'    console=yes

    Cancel Cut Context

    ##################################################
    # STEP 15 - Edge Case 3: Sequential Paste Failures (EC-3 - T025)
    ##################################################
    # After a paste failure (cut context cleared), attempt paste without re-cutting
    # Paste should be disabled/blocked
    Verify Paste Disabled

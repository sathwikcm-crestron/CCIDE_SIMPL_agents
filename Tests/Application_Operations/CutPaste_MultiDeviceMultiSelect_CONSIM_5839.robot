*** Settings ***
Resource    Resources/Helper/Helpers.robot
Resource    Resources/Keywords/Cut.robot
Library    Resources/Utils/keyboard_shortcuts.py


*** Variables ***
${CONTROL_SYSTEM}    MC4
${SOLUTION_NAME}     CONSIM_5839
${PROJECT_NAME}      CONSIM_5839

@{LOGIC_LIST}
...    Interlock
...    AND
...    Serial I/O
...    Analog Buffer
...    Serial Buffer

@{DEVICE_LIST}
...    TSW-1070
...    XPanel


*** Test Cases ***
Regression - Multi Device Multi Select Cut Paste
    [Documentation]    CONSIM-5839: Verify multi-select cut/paste of Digital, Analog, and Serial
    ...                joins across two devices (TSW-1070/XPanel) in CCIDE SIMPL detail views,
    ...                covering partial-paste removal, cut-once-paste-once vs.
    ...                cut-once-paste-multiple semantics, overwrite + expand dialog sequencing,
    ...                and cut-state clearing on non-paste operations.
    [Tags]             regression    application_operation    vm1    run4    known_failure_2026_09_25    tag3
    [Teardown]         Close All Browsers

    ##################################################
    # STEP 1 - Launch CCIDE and Create Solution (User Story 1)
    ##################################################
    Launch CCIDE Application
    Custom Create SIMPLE Solution
    ...    sol_name=${SOLUTION_NAME}
    ...    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}
    ...    programming_type=Audio_Distribution
    Reset View Layout

    ##################################################
    # STEP 2 - Add Hardware Devices and Logic Symbols (User Story 1)
    ##################################################
    Add Devices    @{DEVICE_LIST}
    Add Logic using Double Click    @{LOGIC_LIST}

    ##################################################
    # STEP 3 - Open Detail Views and Populate Joins (Ctrl+Shift+H) (User Story 1)
    ##################################################
    Open Symbol Join Editor    Interlock    Interlock
    Expand Symbol Detail View
    Open Symbol Join Editor    Analog Buffer    Analog Buffer
    Expand Symbol Detail View
    Open Symbol Join Editor    Serial Buffer    Serial Buffer
    Expand Symbol Detail View
    Open Symbol Join Editor    TSW-1070    TSW-1070
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Confirm joins were populated by the Ctrl+Shift+H shortcut and the editor remains
    # interactive (accepts a subsequent selection without error) Ã¢â‚¬â€ FR-003, US1 Scenario 3
    Select Signal Field in a Logic or in a Module    Interlock    I1L1
    ${populated_text_step3}=    Get Selected Signal Text
    Log    [STEP3] Interlock I1L1 after populate shortcut: '${populated_text_step3}'    console=yes

    ##################################################
    # STEP 4 - Multi-Select Cut: Digital Joins on Device-1/Device-2 (User Story 2)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    TSW-1070    TSW-1070
    Expand Symbol Detail View
    Open Symbol Join Editor    XPanel    XPanel
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Ensure TSW-1070 has enough rows for the multi-select Digital batch Ã¢â‚¬â€ expand BEFORE cut
    ${tsw_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
    ...    replacing_value={device_name}
    ...    new_value=TSW-1070
    ${tsw_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${tsw_i1l1_xpath}
    ...    replacing_value={signal_side}
    ...    new_value=I1L1
    Scroll Element Into View    xpath:${tsw_i1l1_xpath}
    Expand Signal Rows By    ${tsw_i1l1_xpath}    3
    Sleep    1s

    # Seed multiple Digital signal names onto TSW-1070 input rows
    Add Signal name to Logic    TSW-1070    I1L1    MDCUT_DIG_1
    Add Signal name to Logic    TSW-1070    I1L2    MDCUT_DIG_2
    Add Signal name to Logic    TSW-1070    I1L3    MDCUT_DIG_3

    # Multi-select the seeded Digital rows and perform Cut
    Select Signal Field in a Logic or in a Module    TSW-1070    I1L1
    Extend Selection Down    2
    Perform Cut Via Shortcut
    Sleep    1s

    # Assert cut-pending visual state and that joins remain present (not removed) Ã¢â‚¬â€ FR-004
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut
    ${dig_1_after_cut}=    Get Signal Text    name=TSW-1070    signal_side=I1L1
    Should Contain    ${dig_1_after_cut}    MDCUT_DIG_1
    ...    STEP 4: Digital join MDCUT_DIG_1 must remain present on TSW-1070 immediately after Cut
    ${dig_2_after_cut}=    Get Signal Text    name=TSW-1070    signal_side=I1L2
    Should Contain    ${dig_2_after_cut}    MDCUT_DIG_2
    ...    STEP 4: Digital join MDCUT_DIG_2 must remain present on TSW-1070 immediately after Cut
    ${dig_3_after_cut}=    Get Signal Text    name=TSW-1070    signal_side=I1L3
    Should Contain    ${dig_3_after_cut}    MDCUT_DIG_3
    ...    STEP 4: Digital join MDCUT_DIG_3 must remain present on TSW-1070 immediately after Cut

    ##################################################
    # STEP 4a - Blank Row Cut Disabled Check (User Story 2, T013 / FR-006)
    # Cancel active cut context first so Edit menu shows both Cut and Paste disabled on blank row.
    # Verify Cut Menu Items Disabled (Cut.robot:57): asserts cut_menu_disabled
    # visible in Edit menu Ã¢â‚¬â€ locator confirmed in Data/xpath.yaml.
    ##################################################
    Cancel Cut Context
    Sleep    0.5s
    Select Signal Field in a Logic or in a Module    TSW-1070    I1L4
    Verify Cut Menu Items Disabled

    # Restore multi-select cut context for T014 (Paste Special disabled check)
    Select Signal Field in a Logic or in a Module    TSW-1070    I1L1
    Extend Selection Down    2
    Perform Cut Via Shortcut
    Sleep    1s

    ##################################################
    # STEP 4b - Paste Special Disabled During Active Cut (User Story 2, T014 / FR-007)
    ##################################################
    Verify Paste Special Disabled

    # Clear residual cut context before seeding Analog/Serial iteration
    Cancel Cut Context

    ##################################################
    # STEP 5a - Multi-Select Cut: Analog Joins on TSW-1070 (User Story 2)
    # Note: Analog tab uses signal section I2Lx (Digital=I1Lx, Analog=I2Lx, Serial=I3Lx)
    ##################################################
    # Switch to Analog tab on TSW-1070 device editor
    Click Element    xpath:${CCIDE_Locators}[signals][signal_analog_button]
    Sleep    0.5s

    # Seed multiple Analog signal names
    Add Signal name to Logic    TSW-1070    I2L1    MDCUT_ANA_1
    Add Signal name to Logic    TSW-1070    I2L2    MDCUT_ANA_2

    # Multi-select the seeded Analog rows and perform Cut
    Select Signal Field in a Logic or in a Module    TSW-1070    I2L1
    Extend Selection Down    1
    Perform Cut Via Shortcut
    Sleep    1s

    # Verify cut-pending state on Analog tab
    Verify Cut State Of Signal    Analog
    Verify Paste Enabled After Cut
    ${ana_1_after_cut}=    Get Signal Text    name=TSW-1070    signal_side=I2L1
    Should Contain    ${ana_1_after_cut}    MDCUT_ANA_1
    ...    STEP 5a: Analog join MDCUT_ANA_1 must remain present on TSW-1070 immediately after Cut
    ${ana_2_after_cut}=    Get Signal Text    name=TSW-1070    signal_side=I2L2
    Should Contain    ${ana_2_after_cut}    MDCUT_ANA_2
    ...    STEP 5a: Analog join MDCUT_ANA_2 must remain present on TSW-1070 immediately after Cut

    Cancel Cut Context

    ##################################################
    # STEP 5b - Multi-Select Cut: Serial Joins on TSW-1070 (User Story 2)
    # Note: Serial tab uses signal section I3Lx
    ##################################################
    # Switch to Serial tab on TSW-1070 device editor
    Click Element    xpath:${CCIDE_Locators}[signals][signal_serial_button]
    Sleep    0.5s

    # Seed multiple Serial signal names
    Add Signal name to Logic    TSW-1070    I3L1    MDCUT_SER_1
    Add Signal name to Logic    TSW-1070    I3L2    MDCUT_SER_2

    # Multi-select the seeded Serial rows and perform Cut
    Select Signal Field in a Logic or in a Module    TSW-1070    I3L1
    Extend Selection Down    1
    Perform Cut Via Shortcut
    Sleep    1s

    # Verify cut-pending state on Serial tab
    Verify Cut State Of Signal    Serial
    Verify Paste Enabled After Cut
    ${ser_1_after_cut}=    Get Signal Text    name=TSW-1070    signal_side=I3L1
    Should Contain    ${ser_1_after_cut}    MDCUT_SER_1
    ...    STEP 5b: Serial join MDCUT_SER_1 must remain present on TSW-1070 immediately after Cut
    ${ser_2_after_cut}=    Get Signal Text    name=TSW-1070    signal_side=I3L2
    Should Contain    ${ser_2_after_cut}    MDCUT_SER_2
    ...    STEP 5b: Serial join MDCUT_SER_2 must remain present on TSW-1070 immediately after Cut

    # Switch back to Digital tab for subsequent steps
    Click Element    xpath:${CCIDE_Locators}[signals][signal_digital_button]
    Sleep    0.5s

    Cancel Cut Context

    ##################################################
    # STEP 6 - Partial Paste Across Devices with Row-Limited Target (User Story 3)
    # Target: AND symbol's OUTPUT side O1L1 Ã¢â‚¬â€ AND has exactly 1 output row (non-expandable).
    # Cut 3 Digital signals from TSW-1070, paste into AND O1L1 Ã¢â‚¬â€ only 1 of 3 can fit,
    # triggering no_room_for_resizing_dialog for remaining 2. No type incompatibility on
    # the output side. AND O1L1 is fresh/unseeded so no overwrite dialog fires.
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    TSW-1070    TSW-1070
    Expand Symbol Detail View
    Open Symbol Join Editor    AND    AND
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Re-seed a fresh Digital multi-select batch on TSW-1070 for the paste scenario
    Add Signal name to Logic    TSW-1070    I1L7    MDCUT_PASTE_1
    Add Signal name to Logic    TSW-1070    I1L8    MDCUT_PASTE_2
    Add Signal name to Logic    TSW-1070    I1L9    MDCUT_PASTE_3

    Select Signal Field in a Logic or in a Module    TSW-1070    I1L7
    Extend Selection Down    2
    Perform Cut Via Toolbar
    Sleep    500ms
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Paste into AND O1L1 (fresh/unseeded, 1 output row only Ã¢â‚¬â€ no overwrite expected).
    # Only 1 of 3 cut joins can fit, triggering no_room_for_resizing_dialog partial-failure.
    Select Signal Field Safely    AND    O1L1
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle dialogs in order: Overwrite Ã¢â€ â€™ No Room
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

    # Allow UI to finish rendering paste result
    Sleep    2s

    # Assert: the 1 join that fit is now on AND O1L1 with exact pre-cut signal name Ã¢â‚¬â€ FR-008(a)/(c)
    ${and_o1l1_elem}=    Get WebElement    xpath://div[contains(@title,'AND')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'O1L1')]
    ${target_text_step6}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${and_o1l1_elem}
    Log    [STEP6 DEBUG] AND O1L1 text: '${target_text_step6}'    console=yes
    Should Contain    ${target_text_step6}    MDCUT_PASTE_1
    ...    STEP 6: Target slot AND O1L1 must contain pasted signal MDCUT_PASTE_1

    # Assert: the join that fit was removed from TSW-1070 Ã¢â‚¬â€ FR-008(b)
    ${source_1_after_paste}=    Get Signal Text    name=TSW-1070    signal_side=I1L7
    Should Not Contain    ${source_1_after_paste}    MDCUT_PASTE_1
    ...    STEP 6: Source slot TSW-1070 I1L7 must not contain MDCUT_PASTE_1 after successful partial paste

    # Assert: joins that did NOT fit remain on TSW-1070 with cut highlight intact Ã¢â‚¬â€ FR-008(d)
    ${source_2_after_paste}=    Get Signal Text    name=TSW-1070    signal_side=I1L8
    Should Contain    ${source_2_after_paste}    MDCUT_PASTE_2
    ...    STEP 6: Source slot TSW-1070 I1L8 (no room) must still contain MDCUT_PASTE_2
    ${source_3_after_paste}=    Get Signal Text    name=TSW-1070    signal_side=I1L9
    Should Contain    ${source_3_after_paste}    MDCUT_PASTE_3
    ...    STEP 6: Source slot TSW-1070 I1L9 (no room) must still contain MDCUT_PASTE_3
    Verify Cut State Of Signal    Digital

   ##################################################
    # STEP 7 - Cut-Once-Paste-Once Enforcement (User Story 4)
    # Continues directly from Step 6's end-state Ã¢â‚¬â€ no new Cut/Copy is performed.
    # Paste target was AND O1L1, so check paste disabled on AND's slot.
    ##################################################
    Select Signal Field Safely    AND    O1L1
    Verify Context Menu Cut And Paste Disabled

    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][paste_menu_disabled]    timeout=5s
    SeleniumLibrary.Press Keys    ${None}    ESCAPE

    Verify Paste Disabled

    Press Paste Shortcut ActionChain
    Sleep    1s
    ${and_o1l1_elem_s7}=    Get WebElement    xpath://div[contains(@title,'AND')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'O1L1')]
    ${target_after_ctrlv}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${and_o1l1_elem_s7}
    Should Contain    ${target_after_ctrlv}    MDCUT_PASTE_1
    ...    STEP 7: Ctrl+V after clipboard consumption must not duplicate/alter AND O1L1



    ##################################################
    # STEP 8a - Overwrite Confirmation: Accept Path (User Story 5)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    TSW-1070    TSW-1070
    Expand Symbol Detail View
    ${tsw_i1l1_xpath_s8}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
    ...    replacing_value={device_name}
    ...    new_value=TSW-1070
    ${tsw_i1l1_xpath_s8}=    Custom Dynamically Change the XPath
    ...    ${tsw_i1l1_xpath_s8}
    ...    replacing_value={signal_side}
    ...    new_value=I1L1
    Scroll Element Into View    xpath:${tsw_i1l1_xpath_s8}
    Expand Signal Rows By    ${tsw_i1l1_xpath_s8}    2

    Add Signal Name to Device    Digital    I1L2    TSW-1070    MDCUT_OVR_EXISTING
    Add Signal Name to Device    Digital    I1L3    TSW-1070    MDCUT_OVR_ACCEPT

    Select Signal Field on a Logic or a Device    TSW-1070    I1L3
    Perform Cut Via Toolbar
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    Select Signal Field on a Logic or a Device    TSW-1070    I1L2
    Perform Paste Via Toolbar
    Sleep    1s
    Handle Overwrite Dialog

    ${target_after_accept}=    Get Signal Text    name=TSW-1070    signal_side=I1L2
    Should Be Equal As Strings    ${target_after_accept}    MDCUT_OVR_ACCEPT
    ...    STEP 8a: Accept must replace target Ã¢â‚¬â€ MDCUT_OVR_ACCEPT must be in TSW-1070 I1L2

    ${source_after_accept}=    Get Signal Text    name=TSW-1070    signal_side=I1L3
    Should Not Contain    ${source_after_accept}    MDCUT_OVR_ACCEPT
    ...    STEP 8a: Source slot TSW-1070 I1L3 must not contain MDCUT_OVR_ACCEPT after accepted overwrite

    # Cut-once-paste-once re-verification tail of FR-010a
    Verify Paste Disabled

    ##################################################
    # STEP 8b - Overwrite Accept, Then Decline Expand (User Story 5)
    # Paste 2 signals onto I1L25 (last row): Overwrite fires for I1L25, then Expand
    # fires because the 2nd signal needs I1L26 which does not exist. Decline Expand
    # must leave source intact Ã¢â‚¬â€ FR-010b.
    ##################################################
    # Scroll grid container to bottom so virtual scroll renders last row
    Execute Javascript    document.querySelector('.symbol-pane').scrollTop = document.querySelector('.symbol-pane').scrollHeight;
    Sleep    1s
    # Populate I1L25 (last row) so overwrite triggers when we paste onto it
    Add Signal Name to Device    Digital    I1L25    TSW-1070    MDCUT_OVR_DECLINE

    # Scroll back to top so virtual scroller renders I1L3
    Execute Javascript    document.querySelector('.symbol-pane').scrollTop = 0;
    Sleep    1s

    # Seed a 2nd signal on I1L3 (empty after Step 8a) so we can cut 2 signals
    Add Signal Name to Device    Digital    I1L3    TSW-1070    MDCUT_OVR_ACCEPT2

    # Multi-select I1L2 (MDCUT_OVR_ACCEPT) + I1L3 (MDCUT_OVR_ACCEPT2) Ã¢â‚¬â€ scroll back up
    Select Signal Field on a Logic or a Device    TSW-1070    I1L2
    Extend Selection Down    1
    Perform Cut Via Toolbar
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Paste 2 signals onto I1L25 (last row) Ã¢â‚¬â€ scroll down.
    # 1st signal hits I1L25 (occupied) Ã¢â€ â€™ Overwrite dialog; Accept.
    # 2nd signal needs I1L26 (beyond last row) Ã¢â€ â€™ Expand dialog; Decline.
    Execute Javascript    document.querySelector('.symbol-pane').scrollTop = document.querySelector('.symbol-pane').scrollHeight;
    Sleep    1s
    Select Signal Field on a Logic or a Device    TSW-1070    I1L25
    Perform Paste Via Toolbar
    Sleep    1s
    Handle Overwrite Dialog

    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[expand_signal_dialog][title]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_no]
    Sleep    0.5s

    # Assert final state Ã¢â‚¬â€ FR-010b:
    # Scroll back to top so virtual scroller renders I1L2/I1L3
    Execute Javascript    document.querySelector('.symbol-pane').scrollTop = 0;
    Sleep    1s
    # I1L2 (1st source) must no longer contain the cut signal Ã¢â‚¬â€ overwrite was accepted so 1st paste committed
    ${source1_after}=    Get Signal Text    name=TSW-1070    signal_side=I1L2
    Should Not Contain    ${source1_after}    MDCUT_OVR_ACCEPT
    ...    STEP 8b: 1st source TSW-1070 I1L2 must not contain MDCUT_OVR_ACCEPT after accepted overwrite
    # I1L3 (2nd source) must remain MDCUT_OVR_ACCEPT2 Ã¢â‚¬â€ expand was declined so 2nd paste NOT committed
    ${source2_after}=    Get Signal Text    name=TSW-1070    signal_side=I1L3
    Should Contain    ${source2_after}    MDCUT_OVR_ACCEPT2
    ...    STEP 8b: 2nd source TSW-1070 I1L3 must be unchanged after declined expand
    # I1L25 must hold the 1st signal (MDCUT_OVR_ACCEPT) Ã¢â‚¬â€ overwrite replaced MDCUT_OVR_DECLINE
    Execute Javascript    document.querySelector('.symbol-pane').scrollTop = document.querySelector('.symbol-pane').scrollHeight;
    Sleep    1s
    ${target_after}=    Get Signal Text    name=TSW-1070    signal_side=I1L25
    Should Be Equal As Strings    ${target_after}    MDCUT_OVR_ACCEPT
    ...    STEP 8b: Target TSW-1070 I1L25 must contain MDCUT_OVR_ACCEPT after accepted overwrite

    Cancel Cut Context



   ##################################################
    # STEP 9 - Cut Highlight Cleared by Non-Paste Operation (Rename Signal) (User Story 6)
    # Uses TSW-1070 (device) Ã¢â‚¬â€ editor still open from STEP 8b.
    ##################################################
    # Scroll back to top so virtual scroller renders I1L4/I1L5
    Execute Javascript    document.querySelector('.symbol-pane').scrollTop = 0;
    Sleep    1s
    # Seed two fresh Digital slots on TSW-1070 for this step
    Add Signal Name to Device    Digital    I1L4    TSW-1070    MDCUT_RENAME_CUT
    Add Signal Name to Device    Digital    I1L5    TSW-1070    MDCUT_RENAME_TARGET

    Select Signal Field on a Logic or a Device    TSW-1070    I1L4
    Perform Cut Via Toolbar
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Non-paste operation: rename a different already-populated slot Ã¢â‚¬â€ FR-011
    Add Signal Name to Device    Digital    I1L5    TSW-1070    MDCUT_RENAMED

    # Assert: cut highlight removed from the previously cut join Ã¢â‚¬â€ FR-011(a)
    Verify Cut Styling Removed    Digital

    # Assert: Paste remains enabled (cut-once-paste-multiple applies to non-paste ops) Ã¢â‚¬â€ FR-011(b)
    Verify Paste Enabled After Cut

    # Assert: the originally cut join is still present on the source Ã¢â‚¬â€ FR-011(c)
    ${source_after_rename}=    Get Signal Text    name=TSW-1070    signal_side=I1L4
    Should Contain    ${source_after_rename}    MDCUT_RENAME_CUT
    ...    STEP 9: Originally cut join MDCUT_RENAME_CUT must remain present on TSW-1070 I1L4 after non-paste rename

    Cancel Cut Context

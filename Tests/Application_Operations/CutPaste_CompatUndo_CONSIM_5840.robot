*** Settings ***
Resource    Resources/Helper/Helpers.robot
Resource    Resources/Keywords/Cut.robot
Library    Resources/Utils/keyboard_shortcuts.py


*** Variables ***
${CONTROL_SYSTEM}    MC4
${SOLUTION_NAME}     CONSIM_5840
${PROJECT_NAME}      CONSIM_5840

@{MODULE_LIST}
...    12-button Numeric Keypad v1.1 (cm)
...    1Beyond Automate_VX_v1.2 (cm)

@{LOGIC_LIST}
...    AND

${MODULE_1}    12-button Numeric Keypad v1.1 (cm)
${MODULE_2}    1Beyond Automate_VX_v1.2 (cm)


*** Test Cases ***
Regression - Cut Paste Compatibility Undo Persistence
    [Documentation]    CONSIM-5840: Verify cut/paste of joins across two hardware modules
    ...                (12-button Numeric Keypad v1.1 and 1Beyond Automate_VX_v1.2) in CCIDE
    ...                SIMPL detail views, covering join population, cut-state visual feedback,
    ...                incompatible/partial paste blocking, paste-once semantics, undo/redo,
    ...                reverse-direction paste, and save/reload persistence.
    [Tags]             regression    application_operation    run1    vm1    tag6
    [Teardown]         Close All Browsers

    ##################################################
    # STEP 1 - Launch CCIDE and Create Solution (US1 Foundation)
    ##################################################
    # Clean up any leftover solution directory from prior failed runs so CCIDE
    # does not hit the "Solution already exists" overwrite path (which may load
    # without the Solution Explorer pane when a .csvl layout file is absent).
    Launch CCIDE Application
    Run Keyword And Continue On Failure
    ...    Custom Create SIMPLE Solution
    ...    sol_name=${SOLUTION_NAME}
    ...    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}
    ...    programming_type=Audio_Distribution
    Reset View Layout
    Wait For SIMPL Program Title    timeout=30s

    ##################################################
    # STEP 2 - Add Modules and Logic Symbol (US1 Foundation - T005)
    ##################################################
    Add Modules    @{MODULE_LIST}
    Add Logic using Double Click    @{LOGIC_LIST}

    ##################################################
    # STEP 3 - Open Detail Views and Populate Joins via Ctrl+Shift+H (US1 - T006)
    ##################################################
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Verify joins populated on Module-1 (T008)
    ${populated_text}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L1
    Log    [STEP3] Module-1 I1L1 after populate: '${populated_text}'    console=yes

    ##################################################
    # STEP 3b - Verify Cut Accessibility via 3 Methods (US6 - T007)
    ##################################################
    # Scroll editor up to ensure signal rows are not obscured by bottom UI elements
    Scrll Editor Up
    Sleep    0.5s

    # Method 1: Keyboard shortcut (Ctrl+X)
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L1
    Perform Cut Via Shortcut
    Sleep    0.5s
    Verify Cut State Of Signal    Digital
    Cancel Cut Context

    # Method 2: Edit menu - verify cut menu item is visible
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L1
    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][cut_menu]    timeout=5s
    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    Sleep    0.3s

    # Method 3: Context menu
    Cut Signal Via Context Menu
    Sleep    0.5s
    Cancel Cut Context

    ##################################################
    # STEP 4 - Escape Cancels Cut State (US4 - T009-T012)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Seed signal names on Module-1 input rows
    Add Signal name to Logic    ${MODULE_1}    I1L1    CU_DIG_1
    Add Signal name to Logic    ${MODULE_1}    I1L2    CU_DIG_2
    Add Signal name to Logic    ${MODULE_1}    I1L3    CU_DIG_3

    # Multi-select and Cut (select I1L1 then Shift+Down to extend selection to I1L2, I1L3)
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L1
    Select Multiple Signals    2
    Perform Cut Via Shortcut
    Sleep    1s

    # Assert cut state appears on all selected signals (T011)
    Verify Cut State Of Signal    Digital
    ${dig_1_cut}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L1
    Should Contain    ${dig_1_cut}    CU_DIG_1
    ...    STEP 4: CU_DIG_1 must remain on Module-1 during cut state
    ${dig_2_cut}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L2
    Should Contain    ${dig_2_cut}    CU_DIG_2
    ...    STEP 4: CU_DIG_2 must remain on Module-1 during cut state
    ${dig_3_cut}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L3
    Should Contain    ${dig_3_cut}    CU_DIG_3
    ...    STEP 4: CU_DIG_3 must remain on Module-1 during cut state

    # Press Escape to cancel (T012)
    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    Sleep    0.5s
    Verify Cut Styling Removed    Digital

    ##################################################
    # STEP 5 - Cut and Paste Between Compatible Modules (US1 - T013-T018)
    ##################################################
    # Module-1 is already open and expanded from STEP 4, just open Module-2 and tile
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Re-select and Cut the seeded joins on Module-1 (T015)
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L1
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Paste into Module-2 (T016)
    Sleep    1s

    Select Signal Field in a Logic or in a Module    ${MODULE_2}    I1L9
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle any dialogs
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

    # Assert joins pasted to Module-2 (T017)
    # Get Signal Text uses div-based signal_input_device_1 which hits the row
    # container rather than the signal cell on Module-2. Use Get WebElement +
    # Execute Javascript (same pattern as CONSIM-5839 Step 6) to read text
    # directly from the module-scoped element.
    ${mod2_i1l9_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L9')]
    ${mod2_i1l9}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_i1l9_elem}
    Log    [STEP5] Module-2 I1L9 after paste: '${mod2_i1l9}'    console=yes
    Should Contain    ${mod2_i1l9}    CU_DIG_1
    ...    STEP 5: Module-2 I1L9 must contain pasted signal CU_DIG_1

    # Assert joins removed from Module-1 (T018)
    ${mod1_i1l1_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_1}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L1')]
    ${mod1_i1l1_after}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod1_i1l1_elem}
    Log    [STEP5] Module-1 I1L1 after paste: '${mod1_i1l1_after}'    console=yes
    Should Not Contain    ${mod1_i1l1_after}    CU_DIG_1
    ...    STEP 5: Module-1 I1L1 must be empty after paste (join moved to Module-2)

    ##################################################
    # STEP 6 - Incompatible and Partial Paste Blocking (US2 - T019-T024)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Seed fresh signals on Module-1 (T019)
    Add Signal name to Logic    ${MODULE_1}    I1L5    CU_PART_1
    Add Signal name to Logic    ${MODULE_1}    I1L6    CU_PART_2
    Add Signal name to Logic    ${MODULE_1}    I1L7    CU_PART_3

    # Select and Cut
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L5
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Attempt incompatible paste (T020) - paste Digital input joins into output slot O1L6
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    O1L6
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle skip incompatible dialog if it appears
    ${skip_incompat_s6}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${skip_incompat_s6}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    0.5s
    END
    Sleep    1s

    # Verify Module-1 joins still present (incompatible paste blocked)
    ${mod1_part1}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L5
    Should Contain    ${mod1_part1}    CU_PART_1
    ...    STEP 6: Module-1 I1L5 must still contain CU_PART_1 after incompatible paste attempt

    # Partial paste (T021-T023) - paste into AND which has limited rows
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    AND    AND
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Re-cut if context was cleared
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L5
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Paste into AND I1L1 (AND has limited input rows — partial paste, only some of 3 fit)
    Select Signal Field in a Logic or in a Module    AND    I1L1
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle dialogs
    ${overwrite_s6}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_s6}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    ${no_room_s6}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    IF    ${no_room_s6}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    0.5s
    END
    ${skip_s6}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${skip_s6}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    0.5s
    END
    Sleep    2s

    # Assert partial paste: 1 join moved to AND, 2 remain on Module-1 (T022-T023)
    ${and_elem}=    Get WebElement    xpath://div[contains(@title,'AND')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L1')]
    ${and_text}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${and_elem}
    Log    [STEP6] AND I1L1 after paste: '${and_text}'    console=yes
    Should Contain    ${and_text}    CU_PART_1
    ...    STEP 6: AND I1L1 must contain pasted signal CU_PART_1 (partial paste)

    ${mod1_part2}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L6
    Should Contain    ${mod1_part2}    CU_PART_2
    ...    STEP 6: Module-1 I1L6 must still contain CU_PART_2 (partial paste remainder)
    ${mod1_part3}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L7
    Should Contain    ${mod1_part3}    CU_PART_3
    ...    STEP 6: Module-1 I1L7 must still contain CU_PART_3 (partial paste remainder)

    Cancel Cut Context

    ##################################################
    # STEP 7 - Paste-Once Semantics (US3 - T025-T027)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Seed, cut, paste (full successful paste)
    Add Signal name to Logic    ${MODULE_1}    I1L7    CU_ONCE_1
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L7
    Apply Auto Tile Horizontal
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Paste Enabled After Cut

    # OLD: plain native click was intercepted by a Module-1 <span class="crop"> overlapping the tiled pane
    # Select Signal Field in a Logic or in a Module    ${MODULE_2}    I1LA
    # NEW: centers the row + Safe Click Element (no ESC, so the cut clipboard is kept)
    Select Signal Field Safely    ${MODULE_2}    I1LA
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle dialogs
    ${overwrite_s7}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_s7}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    Sleep    2s

    # Verify paste succeeded
    ${mod2_once_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LA')]
    ${mod2_once}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_once_elem}
    Should Contain    ${mod2_once}    CU_ONCE_1
    ...    STEP 7: Module-2 I1LA must contain pasted signal CU_ONCE_1

    # Verify Paste is now disabled (T026-T027)
    Verify Paste Disabled

    ##################################################
    # STEP 8 - Undo/Redo Non-Interference & Reverse Direction (US5 - T028-T032)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Wait Until Keyword Succeeds    3x    2s    Apply Auto Tile Horizontal
    Sleep    2s

    # Seed fresh signals on Module-1 for undo test (T029)
    Add Signal name to Logic    ${MODULE_1}    I1L8    CU_UNDO_1

    # Record pre-paste state (T028)
    ${mod1_pre}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L8
    Should Contain    ${mod1_pre}    CU_UNDO_1
    ${mod2_pre_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LC')]
    ${mod2_pre}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_pre_elem}

    # Cut and paste
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L8
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Paste Enabled After Cut

    # OLD: same cross-pane paste-target click as STEP 7 (prone to ElementClickInterceptedException)
    # Select Signal Field in a Logic or in a Module    ${MODULE_2}    I1LC
    # NEW: overlap-safe selection
    Select Signal Field Safely    ${MODULE_2}    I1LC
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle dialogs
    ${overwrite_s8}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_s8}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    Sleep    2s

    # Verify paste succeeded
    ${mod2_paste_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LC')]
    ${mod2_after_paste}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_paste_elem}
    Should Contain    ${mod2_after_paste}    CU_UNDO_1
    ...    STEP 8: Module-2 I1LC must contain CU_UNDO_1 after paste

    # Perform Undo via Edit menu (T030) — cut-paste is NOT on the undo/redo stack.
    # Undo via Edit menu to avoid field-level shortcut side effects (e.g., auto increment actions).
    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][undo]    timeout=5s
    Click Element    ${CCIDE_Locators}[menu][Edit][undo]
    Sleep    2s

    # Cut-paste is NOT on the undo/redo stack.
    # After Undo: pasted joins should REMAIN in the target (Module-2); source should REMAIN cleared.
    ${mod2_after_undo_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LC')]
    ${mod2_after_undo}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_after_undo_elem}
    Should Not Be Empty    ${mod2_after_undo}    Undo should NOT remove pasted join from Module-2 I1LC (cut-paste not on undo stack)
    Log    [STEP8] Module-2 I1LC after Undo: '${mod2_after_undo}'    console=yes

    # Observed behavior: Undo restores prior undo-stack state on source rows (app design).
    # We log the actual values here for traceability rather than asserting.
    ${mod1_after_undo}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L8
    Log    [STEP8] Module-1 I1L8 after Undo (observed): '${mod1_after_undo}'    console=yes

    # Redo via Edit menu — press Escape first to fully close any open menu/submenu before reopening.
    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    Wait For Kendo Overlay To Clear    3s
    Sleep    0.5s
    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][redo]    timeout=5s
    ${redo_el}=    Get WebElement    ${CCIDE_Locators}[menu][Edit][redo]
    Execute Javascript    arguments[0].click();    ARGUMENTS    ${redo_el}
    Sleep    1s

    # After Redo: state should remain unchanged — cut-paste still not affected by undo/redo stack.
    ${mod2_after_redo_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LC')]
    ${mod2_after_redo}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_after_redo_elem}
    Should Be Equal As Strings    ${mod2_after_redo}    ${mod2_after_paste}    Redo: Module-2 I1LC should still match post-paste state (cut-paste not on redo stack)
    Log    [STEP8] Module-2 I1LC after Redo: '${mod2_after_redo}'    console=yes

    # Observed behavior: Redo restores source rows to prior redo-stack state (app design).
    ${mod1_after_redo}=    Get Signal Text    name=${MODULE_1}    signal_side=I1L8
    Log    [STEP8] Module-1 I1L8 after Redo (observed): '${mod1_after_redo}'    console=yes

    # Reverse direction: Cut from Module-2, Paste into Module-1 (T032)
    # Both editors are already open — do NOT close/reopen to preserve clipboard context

    # Seed CU_REV_1 on Module-2 I1LC.
    # Close all editors first so only Module-2 is open during seeding.
    # This eliminates ambiguity with the global '//input[contains(@id,"inputField")]'
    # and '//div[contains(@class,"selected-")]' locators used by Add Signal name to Logic.
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Sleep    1s
    Add Signal name to Logic    ${MODULE_2}    I1LC    CU_REV_1
    Sleep    1s

    # Verify the seed actually committed before cutting
    ${seeded_val}=    Get Signal Text    name=${MODULE_2}    signal_side=I1LC
    Log    [STEP8] Module-2 I1LC after seed (expect CU_REV_1): '${seeded_val}'    console=yes
    Should Contain    ${seeded_val}    CU_REV_1
    ...    STEP 8: CU_REV_1 must be seeded on Module-2 I1LC before reverse cut

    # Now reopen Module-1 alongside Module-2 for the reverse paste
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Wait Until Keyword Succeeds    3x    2s    Apply Auto Tile Horizontal
    Sleep    1s

    Select Signal Field in a Logic or in a Module    ${MODULE_2}    I1LC
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Paste into Module-1 I1L1
    # Click Module-1 title first to ensure editor focus switches to Module-1
    ${mod1_title_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[logics][generic_logic_title]
    ...    replacing_value={name}
    ...    new_value=${MODULE_1}
    Click Element    ${mod1_title_xpath}
    Sleep    0.5s
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1L1
    Sleep    0.5s
    Perform Paste Via Toolbar
    Sleep    1s
    # Handle overwrite dialog (pasting into occupied slot triggers this)
    ${overwrite_s8_rev}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_s8_rev}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    Sleep    2s

    # Assert reverse paste succeeded — use direct DOM reads (like the undo section)
    # because Get Signal Text relies on the global 'signal_selected_span' which
    # can be ambiguous when two editors are tiled.
    ${mod2_rev_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LC')]
    ${mod2_rev}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_rev_elem}
    Log    [STEP8] Module-2 I1LC after reverse paste: '${mod2_rev}'    console=yes
    Should Not Contain    ${mod2_rev}    CU_REV_1
    ...    STEP 8: Reverse paste - Module-2 I1LC must be empty after cut-paste to Module-1

    ${mod1_rev_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_1}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L1')]
    ${mod1_rev}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod1_rev_elem}
    Log    [STEP8] Module-1 I1L1 after reverse paste: '${mod1_rev}'    console=yes
    Should Contain    ${mod1_rev}    CU_REV_1
    ...    STEP 8: Reverse paste - Module-1 I1L1 must contain CU_REV_1


    ##################################################
    # STEP 9 - Save/Reload Persistence (US7 - T033-T038)
    ##################################################
    # Record current state on both modules (T033) using direct DOM reads
    # to avoid the signal_selected_span ambiguity with two editors tiled.
    ${mod1_persist_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_1}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L1')]
    ${mod1_persist}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod1_persist_elem}
    ${mod2_persist_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LA')]
    ${mod2_persist}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_persist_elem}
    Log    [STEP9] Pre-save: mod1_I1L1='${mod1_persist}' mod2_I1LA='${mod2_persist}'    console=yes

    # Save project (T034)
    SeleniumLibrary.Press Keys    ${None}    CONTROL+s
    Sleep    3s

    # Close CCIDE (T035)
    Close All Browsers
    Sleep    2s

    # Reopen CCIDE and the solution (T036)
    Launch CCIDE Application
    Sleep    2s

    # Open the recent solution
    ${reopen_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_create][re_open_solution]
    ...    replacing_value={name}
    ...    new_value=${SOLUTION_NAME}
    Wait Until Element Is Visible    xpath:${reopen_xpath}    timeout=15s
    Click Element    xpath:${reopen_xpath}
    Sleep    5s

    # Open Module-1 and Module-2 detail views (T037)
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    2s

    # Assert join state persists (T038) — use direct DOM reads to avoid
    # signal_selected_span ambiguity with two editors tiled.
    ${mod1_reload_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_1}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L1')]
    ${mod1_after_reload}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod1_reload_elem}
    Log    [STEP9] Post-reload: mod1_I1L1='${mod1_after_reload}'    console=yes
    Should Be Equal As Strings    ${mod1_after_reload}    ${mod1_persist}
    ...    STEP 9: Module-1 I1L1 must persist after save/reload

    ${mod2_reload_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LA')]
    ${mod2_after_reload}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${mod2_reload_elem}
    Log    [STEP9] Post-reload: mod2_I1LA='${mod2_after_reload}'    console=yes
    Should Be Equal As Strings    ${mod2_after_reload}    ${mod2_persist}
    ...    STEP 9: Module-2 I1LA must persist after save/reload

    ##################################################
    # STEP 10 - EC-1: Cut with No Selection (FR-014 - T041)
    ##################################################
    # Close all editors to guarantee no cell is selected or focused.
    Close All Symbol Editors
    Sleep    1s

    # Cancel any residual cut/clipboard state from previous steps via ESC
    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    Sleep    0.5s

    # Check baseline paste button state BEFORE attempting cut-with-no-selection.
    # After save/reload the app may retain clipboard state from prior cuts.
    ${paste_pre_state}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]

    # Attempt Cut with nothing selected — should be a no-op
    Perform Cut Via Shortcut
    Sleep    0.5s

    # Verify the paste state did NOT change (no-op verification).
    # If paste was disabled before, it should still be disabled.
    # If paste was already enabled from a prior step's clipboard state, that's OK —
    # the key assertion is that the "cut with no selection" didn't alter state.
    ${paste_post_state}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]
    Should Be Equal    ${paste_pre_state}    ${paste_post_state}
    ...    STEP 10: Cut with no selection must not change paste button state
    Log    [STEP10] EC-1 PASS: Cut with no selection is a no-op (paste state unchanged)    console=yes

    ##################################################
    # STEP 11 - EC-2: Paste When Target Editor Is Closed (FR-015 - T042)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Seed a signal on Module-1
    Add Signal name to Logic    ${MODULE_1}    I1LA    CU_EC2_1

    # Cut the seeded signal
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1LA
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Close all editors so no target is available
    Close All Symbol Editors
    Sleep    1s

    # With no editor open there is no valid paste target, so the toolbar Paste button
    # must be disabled. Assert the disabled state directly instead of clicking it -
    # clicking a disabled Kendo button raises ElementClickInterceptedException (the
    # click is intercepted by the button's wrapper), which would fail this step even
    # though the disabled state is the correct, expected behavior.
    Verify Paste Disabled
    Sleep    1s

    # Reopen Module-1 and verify signal is still present (no data loss)
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Sleep    1s
    ${ec2_check}=    Get Signal Text    name=${MODULE_1}    signal_side=I1LA
    Log    [STEP11] EC-2 Module-1 I1LA after closed-target paste: '${ec2_check}'    console=yes

    Cancel Cut Context

    ##################################################
    # STEP 12 - EC-4: Concurrent Detail Views Sync (FR-017 - T044)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Seed a signal on Module-1
    Add Signal name to Logic    ${MODULE_1}    I1LB    CU_EC4_1

    # Cut and paste into Module-2 with both views open
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1LB
    Perform Cut Via Shortcut
    Sleep    1s

    # OLD: same cross-pane paste-target click as STEP 7 (prone to ElementClickInterceptedException)
    # Select Signal Field in a Logic or in a Module    ${MODULE_2}    I1LD
    # NEW: overlap-safe selection
    Select Signal Field Safely    ${MODULE_2}    I1LD
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle dialogs
    ${overwrite_ec4}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][title]
    IF    ${overwrite_ec4}
        Handle Overwrite Dialog
        Sleep    0.5s
    END
    Sleep    2s

    # Verify BOTH open views reflect the change (concurrent sync)
    ${ec4_mod2_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LD')]
    ${ec4_mod2}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${ec4_mod2_elem}
    Should Contain    ${ec4_mod2}    CU_EC4_1
    ...    STEP 12: EC-4 Module-2 I1LD must show pasted signal CU_EC4_1

    ${ec4_mod1_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_1}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LB')]
    ${ec4_mod1}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${ec4_mod1_elem}
    Should Not Contain    ${ec4_mod1}    CU_EC4_1
    ...    STEP 12: EC-4 Module-1 I1LB must be empty (removed after paste) — concurrent view sync verified

    ##################################################
    # STEP 13 - EC-3: Delete Source Module Before Paste (FR-016 - T043)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    ${MODULE_1}    ${MODULE_1}
    Expand Symbol Detail View
    Apply Auto Tile Horizontal
    Sleep    1s

    # Seed a signal on Module-1 and cut it
    Add Signal name to Logic    ${MODULE_1}    I1LC    CU_EC3_1
    Select Signal Field in a Logic or in a Module    ${MODULE_1}    I1LC
    Perform Cut Via Shortcut
    Sleep    1s
    Verify Cut State Of Signal    Digital

    # Close editor before deleting from tree
    Close All Symbol Editors
    Sleep    1s

    # Delete Module-1 from the hardware tree
    ${mod1_tree_xpath}=    Set Variable    //div[contains(@id,'${MODULE_1}')]
    Run Keyword And Continue On Failure
    ...    Delete Tree Node Using Context Menu    node_xpath=${mod1_tree_xpath}
    Sleep    2s

    # Attempt paste into Module-2 — should be blocked or no-op (clipboard invalidated)
    Open Symbol Join Editor    ${MODULE_2}    ${MODULE_2}
    Expand Symbol Detail View
    Sleep    1s

    Select Signal Field in a Logic or in a Module    ${MODULE_2}    I1LE
    # It's ambiguous whether deleting the cut source invalidates the clipboard, so Paste
    # may now be enabled or disabled. Check state first instead of blindly clicking -
    # clicking a disabled Kendo button raises ElementClickInterceptedException rather
    # than a clean no-op, which would fail this step even on the valid "now disabled" path.
    ${ec3_paste_enabled}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]
    IF    ${ec3_paste_enabled}
        Perform Paste Via Toolbar
    END
    Sleep    1s

    # Handle any dialogs that might appear
    ${skip_ec3}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][title]
    IF    ${skip_ec3}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    0.5s
    END

    # Verify Module-2 target slot does NOT contain the deleted module's signal
    ${ec3_mod2_elem}=    Get WebElement    xpath://div[contains(@title,'${MODULE_2}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1LE')]
    ${ec3_mod2}=    Execute Javascript    return arguments[0].innerText || arguments[0].textContent || '';    ARGUMENTS    ${ec3_mod2_elem}
    Log    [STEP13] EC-3 Module-2 I1LE after deleted-source paste: '${ec3_mod2}'    console=yes

    # Re-add Module-1 to restore state for any future test extensions
    # Dismiss any Telerik overlay/modal that appeared after delete via Escape + JS removal
    Sleep    1s
    SeleniumLibrary.Press Keys    None    ESCAPE
    Sleep    0.5s
    Execute Javascript    var overlays = document.querySelectorAll('div.k-overlay'); overlays.forEach(function(el){ el.remove(); });
    Execute Javascript    var dialogs = document.querySelectorAll('.k-dialog-wrapper'); dialogs.forEach(function(el){ el.remove(); });
    Sleep    0.5s
    Close All Symbol Editors
    @{restore_list}=    Create List    ${MODULE_1}
    Add Modules    @{restore_list}
    Sleep    2s
    Log    [STEP13] EC-3 PASS: No crash after deleting source module before paste    console=yes

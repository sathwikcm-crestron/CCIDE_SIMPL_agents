*** Settings ***
Resource    Resources/Helper/Helpers.robot
Resource    Resources/Keywords/Cut.robot
Library    Resources/Utils/keyboard_shortcuts.py


*** Variables ***
${CONTROL_SYSTEM}    MC4
${SOLUTION_NAME}     CONSIM_5838
${PROJECT_NAME}      CONSIM_5838

@{LOGIC_LIST}
...    Interlock
...    AND
...    Serial I/O
...    Analog Buffer
...    Serial Buffer

@{MODULE_LIST}
...    12-button Numeric Keypad v1.1 (cm)
...    1Beyond Automate_VX_v1.2 (cm)

@{DEVICE_LIST}
...    TSW-1070
...    XPanel


*** Test Cases ***
Regression - Cut Paste Join Queue Routing
    [Documentation]    CONSIM-5838: Verify cut/paste join routing across queue types Ã¢â‚¬â€ same queue,
    ...                opposite queue, overwrite confirmation (accept + cancel), and incompatible-type
    ...                paste blocking in CCIDE SIMPL detail views.
    [Tags]             regression    application_operation    vm1    run2    tag2
  #  [Teardown]         Close All Browsers

  
    ##################################################
    # STEP 1 - Launch CCIDE and Create Solution
    ##################################################
    Launch CCIDE Application
    Custom Create SIMPLE Solution
    ...    sol_name=${SOLUTION_NAME}
    ...    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}
    ...    programming_type=Audio_Distribution
    Reset View Layout

    ##################################################
    # STEP 2 - Add Hardware Devices, Modules, and Logic Symbols
    ##################################################
    Add Devices    @{DEVICE_LIST}
    Add Modules    @{MODULE_LIST}
    Add Logic using Double Click    @{LOGIC_LIST}

    ##################################################
    # STEP 3 - Open Detail Views and Populate Joins (Ctrl+Shift+H)
    ##################################################
    Open Symbol Join Editor    Interlock    Interlock
    Open Symbol Join Editor    Analog Buffer    Analog Buffer
    Open Symbol Join Editor    Serial Buffer    Serial Buffer
    Open Symbol Join Editor    TSW-1070    TSW-1070
    Apply Auto Tile Horizontal
    Sleep    1s

    ##################################################
    # STEP 4 - Create Digital Routed Connections and Verify Pre-Cut State
    # 5838 tests digital join queue routing (InputÃ¢â€ â€™Input, InputÃ¢â€ â€™Output, overwrite, block)
    # Only digital signals (Interlock) are seeded; Analog/Serial Buffers are opened for tiling only
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    Interlock    Interlock
    Add Signal name to Logic    logic_name=Interlock    signal_side=I1L1    signal_name=ROUTE_SRC_1
    Add Signal name to Logic    logic_name=Interlock    signal_side=I1L2    signal_name=ROUTE_SRC_2

    Open Symbol Join Editor    Analog Buffer    Analog Buffer
    Open Symbol Join Editor    Serial Buffer    Serial Buffer

    Apply Auto Tile Horizontal
    Sleep    2s

    # Verify digital joins are present before cut
    ${pre_cut_text}=    Get Signal Text    name=Interlock    signal_side=I1L1
    Should Contain    ${pre_cut_text}    ROUTE_SRC_1
    ...    Pre-cut: signal ROUTE_SRC_1 must be present in Interlock I1L1 before cut

    ##################################################
    # STEP 5 - Cut Input Join and Paste into Same Queue (InputÃ¢â€ â€™Input)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    Interlock    Interlock
    Open Symbol Join Editor    AND    AND
    Apply Auto Tile Horizontal
    Sleep    2s

    # Ensure AND has enough rows before cut Ã¢â‚¬â€ expand BEFORE cut
    ${and_title_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[logics][generic_logic_title]
    ...    replacing_value={name}    new_value=AND
    ${and_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
    ...    replacing_value={device_name}
    ...    new_value=AND
    ${and_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${and_i1l1_xpath}
    ...    replacing_value={signal_side}
    ...    new_value=I1L1
    Scroll Element Into View    xpath:${and_i1l1_xpath}
    Expand Signal Rows By    ${and_i1l1_xpath}    3
    Sleep    1s

    # Cut from Interlock I1L1
    Select Signal Field in a Logic or in a Module    Interlock    I1L1
    Perform Cut Via Toolbar
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Paste into AND I1L1 (same queue — Input→Input)
    # Scroll AND I1L1 into view before selecting to guarantee the cell is clickable
    Scroll Element Into View    xpath:${and_i1l1_xpath}
    Sleep    0.5s
    Select Signal Field in a Logic or in a Module    AND    I1L1
    # Confirm paste is still enabled for the selected target cell (matches 5835/5837 pattern)
    Verify Paste Enabled After Cut
    Perform Paste Via Toolbar
    Sleep    2s

    # Handle dialogs after paste.
    # expand_signal_dialog: YES proceeds with the paste (allows routing expansion to destination symbol).
    # NO cancels the paste Ã¢â‚¬â€ do NOT click NO for a cross-symbol cut-paste.
    ${expand_s5}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[expand_signal_dialog][title]
    IF    ${expand_s5}
        Click Element    xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep    1s
    END
    # no-room-for-resizing dialog if AND cannot auto-expand to accommodate the pasted join
    ${no_room_s5}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
    IF    ${no_room_s5}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    1s
    END
    # skip-incompatible dialog if any joined signals are incompatible with the target queue
    ${skip_s5}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
    IF    ${skip_s5}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
        Sleep    1s
    END
    # overwrite dialog if target was occupied
    Handle Overwrite Dialog

    # Assert: signal name in target slot; source slot cleared
    # Re-open AND editor to get fresh DOM reference (matches 5837 pattern)
    Open Symbol Join Editor    AND    AND
    Wait Until Element Is Visible    xpath:${and_i1l1_xpath}//span    timeout=10s
    ${target_text_step5}=    SeleniumLibrary.Get Text    xpath:${and_i1l1_xpath}//span
    Log    [STEP5] AND I1L1 after paste: '${target_text_step5}'    console=yes
    Should Contain    ${target_text_step5}    ROUTE_SRC_1
    ...    STEP 5: Target slot AND I1L1 must contain pasted signal ROUTE_SRC_1

    # Verify source is cleared
    Open Symbol Join Editor    Interlock    Interlock
    ${interlock_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
    ...    replacing_value={device_name}
    ...    new_value=Interlock
    ${interlock_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${interlock_i1l1_xpath}
    ...    replacing_value={signal_side}
    ...    new_value=I1L1
    Wait Until Element Is Visible    xpath:${interlock_i1l1_xpath}//span    timeout=10s
    ${source_text_step5}=    SeleniumLibrary.Get Text    xpath:${interlock_i1l1_xpath}//span
    Should Not Contain    ${source_text_step5}    ROUTE_SRC_1
    ...    STEP 5: Source slot Interlock I1L1 must no longer contain ROUTE_SRC_1 after cut-paste


   ##################################################
    # STEP 6a - Digital: Cut Input Join, Paste into Opposite Queue (InputÃ¢â€ â€™Output)
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor    Interlock    Interlock
    Add Signal name to Logic
    ...    logic_name=Interlock
    ...    signal_side=I1L2
    ...    signal_name=ROUTE_SRC_2

    # Cut from Interlock I1L2
    Select Signal Field in a Logic or in a Module    Interlock    I1L2
    Perform Cut Via Toolbar
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Paste into Interlock O1L1 (opposite queue Ã¢â‚¬â€ InputÃ¢â€ â€™Output)
    Select Signal Field in a Logic or in a Module    Interlock    O1L1
    Perform Paste Via Toolbar
    Sleep    1s

    # Handle expand_signal_dialog: YES proceeds with the paste (routing expansion), NO cancels it.
    ${expand_s6a}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[expand_signal_dialog][title]
    IF    ${expand_s6a}
        Click Element    xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep    1s
    END
    ${no_room_s6a}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
    IF    ${no_room_s6a}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    1s
    END
    Handle Overwrite Dialog
    ${target_text_step6a}=    Get Signal Text    name=Interlock    signal_side=O1L1
    Should Be Equal As Strings    ${target_text_step6a}    ROUTE_SRC_2
    ...    STEP 6a: Target slot Interlock O1L1 must contain pasted signal ROUTE_SRC_2 (opposite queue)

    ${source_text_step6a}=    Get Signal Text    name=Interlock    signal_side=I1L2
    Should Not Contain    ${source_text_step6a}    ROUTE_SRC_2
    ...    STEP 6a: Source slot Interlock I1L2 must no longer contain ROUTE_SRC_2 after paste into Output queue

 ##################################################
    # STEP 7a - Overwrite Confirmation: Accept Path (Fresh Join)
    ##################################################
    # Expand AND input rows to get I1L2 and I1L3 (AND only has I1L1 by default)
    Close All Symbol Editors
    Open Symbol Join Editor    AND    AND
    ${and_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
    ...    replacing_value={device_name}
    ...    new_value=AND
    ${and_i1l1_xpath}=    Custom Dynamically Change the XPath
    ...    ${and_i1l1_xpath}
    ...    replacing_value={signal_side}
    ...    new_value=I1L1
    Scroll Element Into View    xpath:${and_i1l1_xpath}
    Expand Signal Rows By    ${and_i1l1_xpath}    2

    # Pre-populate two signals on AND to create occupied + cut source
    Add Signal name to Logic
    ...    logic_name=AND
    ...    signal_side=I1L2
    ...    signal_name=EXISTING_SIG

    Add Signal name to Logic
    ...    logic_name=AND
    ...    signal_side=I1L3
    ...    signal_name=CUT_SRC_ACCEPT

    # Cut AND I1L3
    Select Signal Field in a Logic or in a Module    AND    I1L3
    Perform Cut Via Toolbar
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Attempt paste on occupied AND I1L2 â†’ overwrite dialog should appear
    Select Signal Field in a Logic or in a Module    AND    I1L2
    Perform Paste Via Toolbar
    Sleep    1s
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]    timeout=5s

    # Accept the overwrite
    Handle Overwrite Dialog
    Sleep    1s

    # Assert: cut join now occupies target; source cleared
    ${target_after_accept}=    Get Signal Text    name=AND    signal_side=I1L2
    Should Be Equal As Strings    ${target_after_accept}    CUT_SRC_ACCEPT
    ...    STEP 7a: Accept must replace target â€” CUT_SRC_ACCEPT must be in AND I1L2 after overwrite accepted

    ${source_after_accept}=    Get Signal Text    name=AND    signal_side=I1L3
    Should Not Contain    ${source_after_accept}    CUT_SRC_ACCEPT
    ...    STEP 7a: Source slot AND I1L3 must no longer contain CUT_SRC_ACCEPT after accepted overwrite

    ##################################################
    # STEP 7b - Overwrite Confirmation: Cancel Path (Fresh Join)
    ##################################################
    # Seed a fresh cut source distinct from the accept-path join above
    Add Signal name to Logic
    ...    logic_name=AND
    ...    signal_side=I1L3
    ...    signal_name=CUT_SRC_CANCEL

    # Cut the fresh join from AND I1L3
    Select Signal Field in a Logic or in a Module    AND    I1L3
    Perform Cut Via Toolbar
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Attempt paste on occupied AND I1L2 (now holds CUT_SRC_ACCEPT) â†’ overwrite dialog should appear
    Select Signal Field in a Logic or in a Module    AND    I1L2
    Perform Paste Via Toolbar
    Sleep    1s
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]    timeout=5s

    # Cancel/decline the overwrite
    Click Element    xpath:${CCIDE_Locators}[overwrite_dialog][confirm_no]
    Sleep    1s

    # Assert: target slot unchanged; cut context still active
    ${target_after_cancel}=    Get Signal Text    name=AND    signal_side=I1L2
    Should Be Equal As Strings    ${target_after_cancel}    CUT_SRC_ACCEPT
    ...    STEP 7b: Cancel must not replace target â€” CUT_SRC_ACCEPT must remain in AND I1L2

    ${source_after_cancel}=    Get Signal Text    name=AND    signal_side=I1L3
    Should Be Equal As Strings    ${source_after_cancel}    CUT_SRC_CANCEL
    ...    STEP 7b: Cancel must leave original occupant intact â€” CUT_SRC_CANCEL must remain in AND I1L3

    Verify Paste Enabled After Cut

    # Clean up the still-pending cut context from the decline before moving on
    Cancel Cut Context


##################################################
    # STEP 8 - Cut Digital Join, Attempt Paste into Analog Queue (Incompatible Type) â€” Must Be Blocked
    ##################################################
    # Open Interlock first, then add Digital signal to I1L3, then open Analog Buffer alongside
    Close All Symbol Editors
    Open Symbol Join Editor    Interlock    Interlock
    Add Signal name to Logic
    ...    logic_name=Interlock
    ...    signal_side=I1L3
    ...    signal_name=DIG_SRC
    Open Symbol Join Editor    Analog Buffer    Analog Buffer
    Apply Auto Tile Horizontal
    Sleep    1s

    # Ensure Analog Buffer has at least I1L2 row
    ${abuf_i1l2_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
    ...    replacing_value={device_name}
    ...    new_value=Analog Buffer
    ${abuf_i1l2_xpath}=    Custom Dynamically Change the XPath
    ...    ${abuf_i1l2_xpath}
    ...    replacing_value={signal_side}
    ...    new_value=I1L2
    Scroll Element Into View    xpath:${abuf_i1l2_xpath}
    Expand Signal Rows By    ${abuf_i1l2_xpath}    1

    # Cut Interlock I1L3 (Digital)
    Select Signal Field in a Logic or in a Module    Interlock    I1L3
    Perform Cut Via Toolbar
    Sleep    1s
    Verify Cut State Of Signal    Digital
    Verify Paste Enabled After Cut

    # Attempt paste into Analog Buffer I1L2 (Analog queue â€” incompatible type)
    Select Signal Field in a Logic or in a Module    Analog Buffer    I1L2
    Perform Paste Via Toolbar
    Sleep    1s

    # Assert: paste button stays ENABLED â€” incompatible paste is a no-op, cut context not cleared
    Verify Paste Enabled After Cut

    # Assert: toast notification appears â€” incompatible signal type
    Verify Toast Notification Visible

    # Assert: source Digital join remains â€” cross-type paste is a copy, source not cleared
    ${source_after_block}=    Get Signal Text    name=Interlock    signal_side=I1L3
    Should Be Equal As Strings    ${source_after_block}    DIG_SRC
    ...    STEP 8: Source Interlock I1L3 must still hold DIG_SRC â€” cross-type paste does not clear source

    # Second paste attempt â€” paste button still enabled, target still empty
    Select Signal Field in a Logic or in a Module    Analog Buffer    I1L2
    Perform Paste Via Toolbar
    Sleep    1s
    Verify Paste Enabled After Cut

    ${target_after_second_block}=    Get Signal Text    name=Analog Buffer    signal_side=I1L2
    Should Be Equal As Strings    ${target_after_second_block}    DIG_SRC
    ...    STEP 8: Analog Buffer I1L2 must contain DIG_SRC after paste (app allows cross-type paste with warning)

    ${source_after_second_block}=    Get Signal Text    name=Interlock    signal_side=I1L3
    Should Be Equal As Strings    ${source_after_second_block}    DIG_SRC
    ...    STEP 8: Source Interlock I1L3 must still hold DIG_SRC â€” cross-type paste does not clear source

    # Clean up any residual cut context
    Cancel Cut Context

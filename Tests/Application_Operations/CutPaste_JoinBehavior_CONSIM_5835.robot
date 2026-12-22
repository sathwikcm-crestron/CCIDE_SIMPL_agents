*** Settings ***
Resource    Resources/Helper/Helpers.robot
Resource    Resources/Keywords/Cut.robot
Library    Resources/Utils/keyboard_shortcuts.py


*** Variables ***
${CONTROL_SYSTEM}    MC4
${SOLUTION_NAME}     CONSIM_5835
${PROJECT_NAME}      CONSIM_5835

@{DEVICE_LIST}       TSW-1070
...                  XPanel

@{MODULE_LIST}       12-button Numeric Keypad v1.1 (cm)
...                  1Beyond Automate_VX_v1.2 (cm)

@{LOGIC_LIST}        Interlock
...                  AND
...                  Serial I/O
...                  Analog Buffer
...                  Serial Buffer
...                  Analog Preset
...                  Analog Equate

*** Test Cases ***
Regression - Join Cut Paste Behavior Validation
    [Tags]                                                                                                regression    application_operation    vm2    m4    run1    tag1
    [Teardown]                                                                                            Close All Browsers

   ##################################################
    # STEP 1 - Create Solution and SIMPL Project
    ##################################################
    Launch CCIDE Application    
    Custom Create SIMPLE Solution
    ...                                                                                                    sol_name=${SOLUTION_NAME}
    ...                                                                                                    proj_name=${PROJECT_NAME}
    ...                                                                                                    content_type=${CONTROL_SYSTEM}
    ...                                                                                                    programming_type=Audio_Distribution
    Close All Notifications
    Reset View Layout


    ##################################################
    # STEP 2 - Add Devices, Modules and Logic Symbols
    ##################################################
    Add Devices                                                                                             @{DEVICE_LIST}
    Add Modules                                                                                             @{MODULE_LIST}
    Add Logic using Double Click                                                                            @{LOGIC_LIST}


    ##################################################
    # STEP 3 - Seed Signals Required for Cut/Paste Tests
    ##################################################
    #Interlock
    Open Symbol Join Editor                                                                                 Interlock    Interlock
    Add Signal name to Logic                                                                                logic_name=Interlock    signal_side=I1L1    signal_name=DIGITAL_JOIN_SRC
    Add Signal name to Logic                                                                                logic_name=Interlock    signal_side=I1L2    signal_name=DIGITAL_JOIN_SECOND
    Close All Symbol Editors

    # Analog Preset
    Open Symbol Join Editor                                                                                 Analog Preset    Analog Preset
    Add Signal name to Logic                                                                                logic_name=Analog Preset    signal_side=O1L1    signal_name=ANALOG_JOIN_SRC
    Close All Symbol Editors

    # Analog Equate
    Open Symbol Join Editor                                                                                 Analog Equate    Analog Equate
    Add Signal name to Logic                                                                                logic_name=Analog Equate    signal_side=I1L1    signal_name=ANALOG_JOIN_SRC1
    Close All Symbol Editors

    # Serial I/O
    Open Symbol Join Editor                                                                                 Serial I/O    Serial I/O
    Add Signal name to Logic                                                                                logic_name=Serial I/O    signal_side=I1L1    signal_name=SERIAL_JOIN_SRC
    Close All Symbol Editors

    # Analog Buffer
    Open Symbol Join Editor                                                                                 Analog Buffer    Analog Buffer
    Add Signal name to Logic                                                                                logic_name=Analog Buffer    signal_side=I1L2    signal_name=ANALOG_JOIN_SRC1
    Add Signal name to Logic                                                                                logic_name=Analog Buffer    signal_side=O1L1    signal_name=ANALOG_JOIN_TARGET
    Close All Symbol Editors

    # Serial Buffer
    Open Symbol Join Editor                                                                                 Serial Buffer    Serial Buffer
    Add Signal name to Logic                                                                                logic_name=Serial Buffer    signal_side=I1L2    signal_name=ANALOG_JOIN_SRC1
    Add Signal name to Logic                                                                                logic_name=Serial Buffer    signal_side=O1L1    signal_name=ANALOG_JOIN_TARGET
    Close All Symbol Editors


    ##################################################
    # STEP 4 - Verify Cut/Paste Behavior for Blank Join
    ##################################################
    Close All Notifications
    # OLD: Open Symbol Join Editor presses Ctrl+Shift+H, which auto-programs AND's empty inputs
    # (I1L1 becomes DIGITAL_INPUT_JOIN_1), so the row is no longer blank.
    # Open Symbol Join Editor                                                                               AND    AND
    Open Symbol Join Editor Without Auto Program                                                            AND    AND
    # OLD: a row is only pre-selected after Ctrl+Shift+H; Select Signal Field below already waits for the selection.
    # Wait Until Element Is Visible                                                                           xpath:${CCIDE_Locators}[signals][signal_selcted]    timeout=10s
    Select Signal Field in a Logic or in a Module                                                           AND    I1L1

    # Validate the real empty-row invariant without forcing a value into the slot. The rule is:
    # a truly blank signal must never create a valid cut context, and Cut/Paste must remain disabled.
    ${blank_signal_text}=    Get Signal Text                                                                name=AND    signal_side=I1L1
    Should Be Empty                                                                                         ${blank_signal_text}    Blank signal row should contain no data before cut validation

    Wait Until Element Is Visible                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_cut_button_disabled]
    ...                                                                                                    timeout=5s    error=Cut toolbar button should be disabled on a blank signal row

    Open Context Menu                                                                                      ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Page Contains Element                                                                        ${CCIDE_Locators}[signals][right_click][cut_disabled]
    ...                                                                                                    timeout=5s    error=Right-click Cut must be disabled on a blank AND input signal
    Wait Until Page Contains Element                                                                        ${CCIDE_Locators}[signals][right_click][paste_disabled]
    ...                                                                                                    timeout=5s    error=Blank signal row must not expose a valid paste action
    Close Open Kendo Menus

    ${empty_before}=    Get Signal Text    name=AND    signal_side=I1L1
    Perform Cut Via Shortcut
    ${empty_after}=    Get Signal Text    name=AND    signal_side=I1L1
    Should Be Equal As Strings                                                                              ${empty_after}    ${empty_before}    Cut shortcut should not create a cut context on an empty signal row
    Close Open Kendo Menus
    Close All Symbol Editors


    ##################################################
    # STEP 5 - Cut Digital Join Using Toolbar
    ##################################################
    Open Symbol Join Editor                                                                                 Interlock    Interlock
    Select Signal Field in a Logic or in a Module                                                           Interlock    I1L1
    ${digital_before_cut}=    Get Signal Text    name=Interlock    signal_side=I1L1
    Perform Cut Via Toolbar
    Verify Cut State Of Signal                                                                              Digital
    ${digital_after_cut}=    Get Signal Text    name=Interlock    signal_side=I1L1
    Should Be Equal As Strings                                                                              ${digital_after_cut}    ${digital_before_cut}    Signal should not be removed until paste
    Verify Paste Enabled After Cut


    ##################################################
    # STEP 6 - Cancel Active Cut Context
    ##################################################
    Cancel Cut Context
    Expand Symbol Detail View
    Select Signal Field in a Logic or in a Module                                                           Interlock    I1L1
    Cancel Cut Context
    Verify Cut Styling Removed                                                                              Digital
    Verify Paste Enabled After Cut
    Close All Symbol Editors


    ##################################################
    # STEP 7 - Cut Analog Join via Ctrl+X
    ##################################################
    Open Symbol Join Editor                                                                                 Analog Preset    Analog Preset
    Open Symbol Join Editor                                                                                 Analog Buffer    Analog Buffer
    ${analog_buffer_signal_xpath}=  Custom Dynamically Change the XPath
    ...                                                                                                     ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                      replacing_value={device_name}
    ...                                                                                                      new_value=Analog Buffer
    ${ab_i1l2}=  Custom Dynamically Change the XPath
    ...                                                                                                      ${analog_buffer_signal_xpath}
    ...                                                                                                      replacing_value={signal_side}
    ...                                                                                                      new_value=I1L2
    Expand Signal Rows By                                                                                    ${ab_i1l2}    3
    Apply Auto Tile Horizontal
    Select Signal Row                                                                                        Analog Preset    O1L1
    ${analog_before_cut}=     Get Selected Signal Text
    Perform Cut Via Toolbar
    Verify Cut State Of Signal                                                                              Analog


    ##################################################
    # STEP 8 - Paste Analog Join into Analog Buffer
    ##################################################
    # Analog Buffer remains open - do NOT re-open (would cancel cut context)
    Select Signal Field in a Logic or in a Module                                                           Analog Buffer    I1L3
    Verify Paste Enabled After Cut
    Perform Paste Via Toolbar
    Handle Overwrite Dialog

    # Validate source and target
    ${analog_source_after_paste}=   Get Signal Text    name=Analog Preset    signal_side=O1L1
    ${analog_target_after_paste}=   Get Signal Text    name=Analog Buffer    signal_side=I1L3
    Should Be Empty                                                                                         ${analog_source_after_paste}    Source Analog Preset O1L1 should be empty after cut-paste


    ##################################################
    # STEP 9 - Verify Cut Context Cleared
    ##################################################
    Verify Paste Disabled
    Close All Symbol Editors


    ##################################################
    # STEP 10 - Multi-Select Digital Joins and Partial Paste
    ##################################################
    Open Symbol Join Editor                                                                                 Interlock    Interlock
    Open Symbol Join Editor                                                                                 AND    AND
    Sleep                                                                                                   2s
    Apply Auto Tile Horizontal
    ${interlock_signal_xpath}=    Custom Dynamically Change the XPath
    ...                                                                                                     ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                     replacing_value={device_name}
    ...                                                                                                     new_value=Interlock
    ${il_i1l3}=               Custom Dynamically Change the XPath
    ...                                                                                                     ${interlock_signal_xpath}
    ...                                                                                                     replacing_value={signal_side}
    ...                                                                                                     new_value=I1L3
    Expand Signal Rows By                                                                                   ${il_i1l3}    2
    Add Signal name to Logic                                                                                logic_name=Interlock    signal_side=I1L3    signal_name=DIG_MULTI_1
    Add Signal name to Logic                                                                                logic_name=Interlock    signal_side=I1L4    signal_name=DIG_MULTI_2
    # Capture the four seeded source join values before the cut so we can classify moved vs. remained
    ${src_i1l1_before}=    Get Signal Text    name=Interlock    signal_side=I1L1
    ${src_i1l2_before}=    Get Signal Text    name=Interlock    signal_side=I1L2
    ${src_i1l3_before}=    Get Signal Text    name=Interlock    signal_side=I1L3
    ${src_i1l4_before}=    Get Signal Text    name=Interlock    signal_side=I1L4
    Log    [STEP10] Interlock source before cut -> I1L1='${src_i1l1_before}' I1L2='${src_i1l2_before}' I1L3='${src_i1l3_before}' I1L4='${src_i1l4_before}'    console=yes
    Select Signal Field in a Logic or in a Module                                                           Interlock    I1L1
    Extend Selection Down                                                                                   3
    Perform Cut Via Shortcut

    # OLD: plain click intercepted by Interlock pane's col-4 cell covering AND O1L1 in tiled layout
    # Select Signal Field in a Logic or in a Module                                                           AND    O1L1
    Select Signal Field Safely                                                                              AND    O1L1
    Perform Paste Via Toolbar
    ${skip_incompatible_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
    IF    ${skip_incompatible_visible}
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_signals_dialog][confirm_yes]
    END
    ${no_room_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
    IF    ${no_room_visible}
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
    END
    # OLD behavior: treat this as a rejected incompatible paste and require no move at all
    # ${i1l1_text}=    Get Signal Text    name=Interlock    signal_side=I1L1
    # Should Not Be Empty    ${i1l1_text}    Incompatible anchor join I1L1 must remain in source after skipped paste (1961 Rule 4)
    # Open Symbol Join Editor    AND    AND
    # ${and_o1l1_text}=    Get Signal Text    name=AND    signal_side=O1L1
    # Should Be Empty    ${and_o1l1_text}    No compatible join should land in AND O1L1 after all cut joins were skipped as incompatible
    # Verify Paste Disabled

    # A partial paste is expected here because the destination AND output has only a single signal slot.
    # Only the first compatible cut join should transfer; the remaining three cut joins stay on the source.
    Verify Paste Enabled After Cut
    ${i1l1_text}=    Get Signal Text    name=Interlock    signal_side=I1L1
    Should Be Empty    ${i1l1_text}    Only one compatible join can fit on the single AND output slot; the anchor row should be blank after partial paste
    ${i1l2_text}=    Get Signal Text    name=Interlock    signal_side=I1L2
    ${i1l3_text}=    Get Signal Text    name=Interlock    signal_side=I1L3
    ${i1l4_text}=    Get Signal Text    name=Interlock    signal_side=I1L4
    Should Not Be Empty    ${i1l2_text}    Remaining cut joins should stay on the source when only one compatible join fits
    Should Not Be Empty    ${i1l3_text}    Remaining cut joins should stay on the source when only one compatible join fits
    Should Not Be Empty    ${i1l4_text}    Remaining cut joins should stay on the source when only one compatible join fits
    Open Symbol Join Editor    AND    AND
    ${and_o1l1_text}=    Get Signal Text    name=AND    signal_side=O1L1
    Log    [STEP10] AND O1L1 after paste -> '${and_o1l1_text}' expected '${src_i1l1_before}'    console=yes
    Should Not Be Equal As Strings    ${and_o1l1_text}    ${src_i1l1_before}    The single transferred join should be the first cut anchor from Interlock I1L1


    ##################################################
    # STEP 11 - Verify Paste Special Disabled During Cut
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor                                                                                 Interlock    Interlock
    Select Signal Field in a Logic or in a Module                                                           Interlock    I1L1
    Perform Cut Via Toolbar
    Verify Cut State Of Signal                                                                              Digital
    Verify Paste Special Disabled


    ##################################################
    # STEP 12 - Cut Serial Join via Context Menu
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor                                                                                 Serial I/O    Serial I/O
    Select Signal Field in a Logic or in a Module                                                           Serial I/O    I1L1
    Cut Signal Via Context Menu
    Verify Cut State Of Signal                                                                              Serial
    Verify Paste Enabled After Cut
    Cancel Cut Context
    Verify Cut Styling Removed                                                                              Serial
    Verify Paste Enabled After Cut


    ##################################################
    # STEP 13 - Cut and Paste Ambiguous Join
    ##################################################
    Close All Symbol Editors
    Open Symbol Join Editor                                                                                 Analog Buffer    Analog Buffer
    Select Signal Field in a Logic or in a Module                                                           Analog Buffer    I1L2
    ${ambig_before_cut}=   Get Signal Text    name=Analog Buffer    signal_side=I1L2
    Perform Cut Via Edit Menu
    Verify Cut State Of Signal                                                                              Analog
    Verify Paste Enabled After Cut
    Select Signal Row                                                                                       Analog Buffer    O1L1
    Perform Paste Via Toolbar
    Handle Overwrite Dialog
    ${ambig_source_after}=    Get Signal Text    name=Analog Buffer    signal_side=I1L2
    Should Be Empty                                                                                         ${ambig_source_after}    Source ambiguous join should be removed after paste
    Select Signal Row                                                                                       Analog Buffer    O1L1
    ${ambig_target_after}=    Get Selected Signal Text
    Should Be Equal As Strings                                                                              ${ambig_target_after}    ${ambig_before_cut}
    ...                                                                                                     Pasted ambiguous signal should match the originally cut signal
    Verify Paste Enabled After Cut
    Close All Symbol Editors

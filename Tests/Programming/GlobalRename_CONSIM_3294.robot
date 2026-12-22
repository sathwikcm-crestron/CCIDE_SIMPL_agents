*** Settings ***
Resource                                                              Resources/Keywords/SignalPins.robot


*** Variables ***
@{DEVICE_NAMES}                                                       TSW-1070
...                                                                   TSW-1060
...                                                                   XPanel
...                                                                   C2N-AMP-6x100 (Cresnet)
...                                                                   HZ2-KPCN

@{LOGIC_LIST}                                                         Interlock
...                                                                   Analog Initialize
...                                                                   Multiple Discrete Serial Send
...                                                                   Intersystem Communications
...                                                                   Analog Buffer

${MODULE_1}                                                           12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
${MODULE_2}                                                           12-button Numeric Keypad v1.1 (cm)
@{MODULE_NAMES}                                                       ${MODULE_1}
...                                                                   ${MODULE_2}
...                                                                   1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                   50 Button Sequencer v2 (cm)
...                                                                   AAS Hardware Interface For Four Zones v1.3 (cm)

${MDSS}                                                               Multiple Discrete Serial Send

${CONTROL_SYSTEM}                                                     MC4
${SOLUTION_NAME}                                                      CONSIM_3294
${PROJECT_NAME}                                                       CONSIM_3294









*** Test Cases ***
Global Rename Signal Validation
    [Documentation]                                                       Rename Signal Globally from the context menu and Alt+R on devices, logics and modules: prompt buttons,
    ...                                                                   Cancel/OK, every signal type including ambiguous joins, routed/unrouted signals renamed at one place and
    ...                                                                   verified at every place, unchanged font colour and other joins, maximized/tiled views, watched and
    ...                                                                   commented (//) signals.

    [Tags]                                                                regression    programming    vm2    run2    tag1

    [Teardown]                                                            Close All Browsers

    #Step 1 - Create a new solution with SIMPL project with control system MC4.
    Launch CCIDE Application
    Custom Create SIMPLE Solution                                         sol_name=${SOLUTION_NAME}
    ...                                                                   proj_name=${PROJECT_NAME}
    ...                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                   programming_type=Audio_Distribution

    #Step 2 - Add 5 different devices with double click or drag and drop.
    Add Devices                                                           @{DEVICE_NAMES}
    Tree Items Should Be Present                                          @{DEVICE_NAMES}

    # Same signal name on both touch panels routes it; KEEP_DEV checks unrelated connections survive a rename.
    Name Pins                                                             DEV_DIG       TSW-1070|O1L2|Digital    TSW-1060|I1L2|Digital
    Name Pins                                                             DEV_ANA       TSW-1070|O2L1|Analog     TSW-1060|I2L1|Analog
    Name Pins                                                             DEV_SER       TSW-1070|O3L1|Serial     TSW-1060|I3L1|Serial
    Name Pins                                                             KEEP_DEV      TSW-1070|O1L3|Digital    TSW-1060|I1L3|Digital
    Name Pins                                                             DEV_UNROUTED  TSW-1070|O1L4|Digital

    #Step 3 - Check rename signal globally with context menu / with Alt + R: the prompt shows OK and Cancel.
    #Step 5 - Check the rename prompt with Cancel: the old name stays everywhere.
    Cancel Global Rename And Verify                                       DEV_DIG    menu        TSW-1070|O1L2|Digital    TSW-1060|I1L2|Digital
    Cancel Global Rename And Verify                                       DEV_DIG    shortcut    TSW-1070|O1L2|Digital    TSW-1060|I1L2|Digital

    #Step 4 - Rename with OK at one place: the new name shows at every place, other joins are unchanged and the project is dirty.
    Save Solution And Verify Clean
    Rename Signal Globally And Verify                                     DEV_DIG_R    menu        TSW-1070|O1L2|Digital    TSW-1060|I1L2|Digital
    Pins Should Have Signal                                               KEEP_DEV     TSW-1070|O1L3|Digital    TSW-1060|I1L3|Digital
    Solution Should Be Dirty

    #Step 6 - Rename routed (above) and unrouted signals.
    Rename Signal Globally And Verify                                     DEV_UNROUTED_R    shortcut    TSW-1070|O1L4|Digital

    #Step 7 - Rename digital (above), analog, serial and ambiguous signals; font colours must not change.
    Rename Signal Globally And Verify                                     DEV_ANA_R    shortcut    TSW-1070|O2L1|Analog     TSW-1060|I2L1|Analog
    Rename Signal Globally And Verify                                     DEV_SER_R    menu        TSW-1060|I3L1|Serial     TSW-1070|O3L1|Serial

    #Step 8 - Add 5 different logics.
    Add Logic using Double Click                                          @{LOGIC_LIST}
    Tree Items Should Be Present                                          @{LOGIC_LIST}

    # Step 7 (ambiguous): an ambiguous Analog Buffer join routed to an analog device join, renamed from the ambiguous join.
    Name Pins                                                             AMB_SIG    Analog Buffer|I1L2|    TSW-1070|O2L2|Analog
    Rename Signal Globally And Verify                                     AMB_SIG_R    menu        Analog Buffer|I1L2|    TSW-1070|O2L2|Analog

    #Step 9 - Check rename signal globally with context menu / with Alt + R on a logic.
    Name Pins                                                             LOG_SIG    Interlock|I1L1|    ${MDSS}|I1L1|
    Cancel Global Rename And Verify                                       LOG_SIG    shortcut    Interlock|I1L1|    ${MDSS}|I1L1|

    #Step 10 - Rename with OK on a logic; the project is dirty.
    Save Solution And Verify Clean
    Rename Signal Globally And Verify                                     LOG_SIG_R    menu        Interlock|I1L1|    ${MDSS}|I1L1|
    Solution Should Be Dirty

    #Step 11 - Add 5 different modules.
    Add Modules                                                           @{MODULE_NAMES}
    Tree Items Should Be Present                                          @{MODULE_NAMES}
    Name Pins                                                             MOD_SIG    ${MODULE_1}|I1L1|    ${MODULE_2}|I1L1|

    #Step 12 - Check rename signal globally with context menu / with Alt + R for modules.
    Cancel Global Rename And Verify                                       MOD_SIG    menu        ${MODULE_1}|I1L1|    ${MODULE_2}|I1L1|

    #Step 13 - Rename with OK for modules.
    Rename Signal Globally And Verify                                     MOD_SIG_R    shortcut    ${MODULE_1}|I1L1|    ${MODULE_2}|I1L1|

    #Step 14 - Route a signal across 2 logics, 2 modules and 1 device, rename it at one place and verify every place.
    Name Pins                                                             ROUTED     Interlock|I1L2|    ${MDSS}|I1L1|    ${MODULE_1}|I1L2|    ${MODULE_2}|I1L2|    TSW-1070|O1L5|Digital
    Rename Signal Globally And Verify                                     ROUTED_R   menu        Interlock|I1L2|    ${MDSS}|I1L1|    ${MODULE_1}|I1L2|    ${MODULE_2}|I1L2|    TSW-1070|O1L5|Digital

    #Step 15 - Rename signal globally when the symbol tile is maximized.
    Name Pins                                                             MAX_SIG    TSW-1070|O1L6|Digital    TSW-1060|I1L6|Digital
    Rename Signal Globally And Verify                                     MAX_SIG_R    shortcut    TSW-1070|O1L6|Digital    TSW-1060|I1L6|Digital    maximize=${True}

    #Step 16 - Rename signal globally when Auto Tile Vertical / Auto Tile Horizontal is applied.
    FOR    ${layout}    ${signal}    ${side_digit}    IN
    ...    auto_tile_vertical      TILE_V    7
    ...    auto_tile_horizontal    TILE_H    8
        Apply View Layout                                                 ${layout}
        Name Pins                                                         ${signal}    TSW-1070|O1L${side_digit}|Digital    TSW-1060|I1L${side_digit}|Digital
        # Both symbols stay open so the tiled layout is in effect; the long pin context menu is obstructed when tiled.
        Rename Signal Globally And Verify                                 ${signal}_R    shortcut    TSW-1070|O1L${side_digit}|Digital    TSW-1060|I1L${side_digit}|Digital    also_open=TSW-1060
    END
    Apply View Layout                                                     restore_default_layout

    #Step 17 - Global rename keeps Set Watch on a watched signal; renaming a watched signal to an existing non-watched
    # signal takes the existing signal's behaviour (not watched).
    Name Pins                                                             WATCH_SIG    TSW-1070|O1L9|Digital    TSW-1060|I1L9|Digital
    Set Watch On Pin                                                      TSW-1070|O1L9|Digital
    Rename Signal Globally And Verify                                     WATCH_SIG_R    shortcut    TSW-1070|O1L9|Digital    TSW-1060|I1L9|Digital
    Pin Watch Should Be                                                   TSW-1070|O1L9|Digital    ${True}

    Name Pins                                                             EXISTING_SIG    TSW-1070|O1LA|Digital    TSW-1060|I1LA|Digital
    Name Pins                                                             WATCH_TWO       TSW-1070|O1LB|Digital
    Set Watch On Pin                                                      TSW-1070|O1LB|Digital
    # The pin takes the existing signal's behaviour, so its watch colour is expected to change; checked by Pin Watch Should Be.
    Rename Signal Globally And Verify                                     EXISTING_SIG    shortcut    TSW-1070|O1LB|Digital    name_exists=${True}    check_colors=${False}
    Pins Should Have Signal                                               EXISTING_SIG    TSW-1070|O1LA|Digital    TSW-1060|I1LA|Digital
    Pin Watch Should Be                                                   TSW-1070|O1LB|Digital    ${False}

    #Step 18 - Global rename of a commented (//) signal replaces the // with the new name.
    # Alt+F2 comments the signal out (shown as //CMT_SIG); it only works on unrouted signals.
    Name Pins                                                             CMT_SIG    TSW-1060|I1LC|Digital
    Toggle Warnings On Pin                                                TSW-1060|I1LC|Digital    disabled
    Pins Should Have Signal                                               //CMT_SIG    TSW-1060|I1LC|Digital
    # The commented-out styling is expected to go with the //, so the font colour is not compared.
    Rename Signal Globally And Verify                                     CMT_SIG_R    shortcut    TSW-1060|I1LC|Digital    check_colors=${False}


*** Keywords ***
Open Global Rename Prompt
    [Documentation]    Selects the pin and opens Rename Signal Globally via the context menu (``menu``) or Alt+R (``shortcut``),
    ...                then checks the prompt offers the name field, OK and Cancel.
    [Arguments]    ${pin}    ${method}    ${maximize}=${False}    ${keep_open}=${False}
    Select Pin    ${pin}    maximize=${maximize}    keep_open=${keep_open}
    IF    '${method}' == 'menu'
        Open Context Menu    xpath:${CCIDE_Locators}[signals][signal_selcted]
        Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][rename_signal_globally]    timeout=10s
        Click Context Menu Item    ${CCIDE_Locators}[signals][right_click][rename_signal_globally]
    ELSE
        SeleniumLibrary.Press Keys    ${None}    ALT+r
    END
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]    timeout=10s
    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][rename_container][input]
    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][rename_container][cancel_button]

Cancel Global Rename And Verify
    [Arguments]    ${signal}    ${method}    @{pins}
    Open Global Rename Prompt    ${pins}[0]    ${method}
    Input Text    ${CCIDE_Locators}[signals][right_click][rename_container][input]    ${signal}_CANCELLED
    Click Element    ${CCIDE_Locators}[signals][right_click][rename_container][cancel_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]    timeout=10s
    Close Device Logic Module
    Pins Should Have Signal    ${signal}    @{pins}

Rename Signal Globally And Verify
    [Documentation]    Renames the signal on the first pin and checks every pin shows ``new_name`` with an unchanged font colour.
    ...                ``also_open`` keeps another symbol open alongside, for tiled layouts.
    [Arguments]    ${new_name}    ${method}    @{pins}    ${maximize}=${False}    ${also_open}=${EMPTY}    ${check_colors}=${True}    ${name_exists}=${False}
    ${colors_before}=    IF    ${check_colors}    Get Pin Text Colors    @{pins}
    ${keep_open}=    Evaluate    $also_open != ''
    IF    ${keep_open}    Open Symbol    ${also_open}
    Open Global Rename Prompt    ${pins}[0]    ${method}    maximize=${maximize}    keep_open=${keep_open}
    Input Text    ${CCIDE_Locators}[signals][right_click][rename_container][input]    ${new_name}
    Click Element    ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[signals][right_click][rename_container][input]    timeout=10s
    # Renaming onto an existing signal name asks whether to connect to the existing signal.
    ${exists}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][rename_container][already_exists_prompt]    timeout=3s
    Should Be Equal    ${exists}    ${name_exists}    msg='Signal name already exists' prompt shown: ${exists}, expected: ${name_exists}.
    IF    ${exists}
        Click Element    ${CCIDE_Locators}[signals][right_click][rename_container][already_exists_yes]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[signals][right_click][rename_container][already_exists_prompt]    timeout=10s
    END
    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Pins Should Have Signal    ${new_name}    @{pins}
    IF    ${check_colors}
        ${colors_after}=    Get Pin Text Colors    @{pins}
        Lists Should Be Equal    ${colors_after}    ${colors_before}    msg=Font colour changed after renaming to '${new_name}'.
    END







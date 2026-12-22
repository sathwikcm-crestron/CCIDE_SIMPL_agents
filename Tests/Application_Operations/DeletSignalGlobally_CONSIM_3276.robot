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

# Pins are "symbol|side|signal tab"; the tab is empty for logic/module pins. Device pin sides are hex (O1LA = 10th).
${MDSS}                                                               Multiple Discrete Serial Send

${CONTROL_SYSTEM}                                                     MC4
${SOLUTION_NAME}                                                      CONSIM_3276
${PROJECT_NAME}                                                       CONSIM_3276


*** Test Cases ***
Delete Signal Globally Validation
    [Documentation]                                                       Delete Signal Globally from the context menu and Ctrl+Alt+D on devices, logics and modules:
    ...                                                                   prompt buttons, Cancel/OK, every signal type, routed/unrouted signals, maximized and tiled
    ...                                                                   views, watched, commented-out and warning-disabled/enabled signals.

    [Tags]                                                                regression    application_operation    vm1    run1    tag3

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

    # Same signal name on both touch panels routes it; KEEP_DEV checks unrelated connections survive a delete.
    Name Pins                                                             DEV_DIG       TSW-1070|O1L2|Digital    TSW-1060|I1L2|Digital
    Name Pins                                                             DEV_ANA       TSW-1070|O2L1|Analog     TSW-1060|I2L1|Analog
    Name Pins                                                             DEV_SER       TSW-1070|O3L1|Serial     TSW-1060|I3L1|Serial
    Name Pins                                                             KEEP_DEV      TSW-1070|O1L3|Digital    TSW-1060|I1L3|Digital
    Name Pins                                                             DEV_UNROUTED  TSW-1070|O1L4|Digital

    #Step 3 - Check Delete signal globally with context menu / with Alt + Ctrl + D: the prompt shows OK and Cancel.
    #Step 5 - Check Delete prompt with Cancel button: the signal stays everywhere.
    Cancel Global Delete And Verify                                       DEV_DIG    menu        TSW-1070|O1L2|Digital    TSW-1060|I1L2|Digital
    Cancel Global Delete And Verify                                       DEV_DIG    shortcut    TSW-1070|O1L2|Digital    TSW-1060|I1L2|Digital

    #Step 4 - Press OK on the Delete signal prompt: the signal is deleted everywhere, other joins are unchanged and the
    # project becomes dirty.
    Save Solution And Verify Clean
    Delete Signal Globally And Verify                                     DEV_DIG    menu        TSW-1070|O1L2|Digital    TSW-1060|I1L2|Digital
    Pins Should Have Signal                                               KEEP_DEV   TSW-1070|O1L3|Digital    TSW-1060|I1L3|Digital
    Solution Should Be Dirty

    #Step 6 - Delete signal globally for digital (above), analog and serial signals (ambiguous is covered with the logics).
    Delete Signal Globally And Verify                                     DEV_ANA    shortcut    TSW-1070|O2L1|Analog     TSW-1060|I2L1|Analog
    Delete Signal Globally And Verify                                     DEV_SER    menu        TSW-1070|O3L1|Serial     TSW-1060|I3L1|Serial

    #Step 7 - Delete signal globally for routed (above) and unrouted signals.
    Delete Signal Globally And Verify                                     DEV_UNROUTED    shortcut    TSW-1070|O1L4|Digital
    Pins Should Have Signal                                               KEEP_DEV   TSW-1070|O1L3|Digital    TSW-1060|I1L3|Digital

    #Step 8 - Add 5 different logics.
    Add Logic using Double Click                                          @{LOGIC_LIST}
    Tree Items Should Be Present                                          @{LOGIC_LIST}
    Name Pins                                                             LOG_SIG    Interlock|I1L1|    ${MDSS}|I1L1|
    Name Pins                                                             LOG_AMB    Analog Buffer|I1L2|

    #Step 9 - Check Delete signal globally with context menu / with Alt + Ctrl + D on a logic.
    Cancel Global Delete And Verify                                       LOG_SIG    shortcut    Interlock|I1L1|    ${MDSS}|I1L1|

    #Step 10 - Check Delete prompt with OK button on a logic.
    Delete Signal Globally And Verify                                     LOG_SIG    menu        Interlock|I1L1|    ${MDSS}|I1L1|

    #Step 6 (ambiguous) - Delete signal globally for an ambiguous signal.
    Delete Signal Globally And Verify                                     LOG_AMB    shortcut    Analog Buffer|I1L2|

    #Step 11 - Add 5 different modules.
    Add Modules                                                           @{MODULE_NAMES}
    Tree Items Should Be Present                                          @{MODULE_NAMES}
    Name Pins                                                             MOD_SIG    ${MODULE_1}|I1L1|    ${MODULE_2}|I1L1|

    #Step 12 - Check Delete signal globally with context menu / with Alt + Ctrl + D for modules.
    Cancel Global Delete And Verify                                       MOD_SIG    menu        ${MODULE_1}|I1L1|    ${MODULE_2}|I1L1|

    #Step 13 - Check Delete prompt with OK button for modules.
    Delete Signal Globally And Verify                                     MOD_SIG    shortcut    ${MODULE_1}|I1L1|    ${MODULE_2}|I1L1|

    #Step 14 - Route a signal across 2 logics, 2 modules and 1 device and delete it globally.
    Name Pins                                                             ROUTED     Interlock|I1L2|    ${MDSS}|I1L1|    ${MODULE_1}|I1L2|    ${MODULE_2}|I1L2|    TSW-1070|O1L5|Digital
    Delete Signal Globally And Verify                                     ROUTED     menu        Interlock|I1L2|    ${MDSS}|I1L1|    ${MODULE_1}|I1L2|    ${MODULE_2}|I1L2|    TSW-1070|O1L5|Digital

    #Step 15 - Delete signal globally when the symbol tile is maximized.
    Name Pins                                                             MAX_SIG    TSW-1070|O1L6|Digital    TSW-1060|I1L6|Digital
    Delete Signal Globally And Verify                                     MAX_SIG    shortcut    TSW-1070|O1L6|Digital    TSW-1060|I1L6|Digital    maximize=${True}

    #Step 16 - Delete signal globally when Auto Tile Vertical / Auto Tile Horizontal is applied.
    FOR    ${layout}    ${signal}    ${side_digit}    IN
    ...    auto_tile_vertical      TILE_V    7
    ...    auto_tile_horizontal    TILE_H    8
        Apply View Layout                                                 ${layout}
        Name Pins                                                         ${signal}    TSW-1070|O1L${side_digit}|Digital    TSW-1060|I1L${side_digit}|Digital
        # Both symbols stay open so the tiled layout is in effect while deleting.
        Open Symbol                                                       TSW-1060
        # The 34-item pin context menu is obstructed in tiled layouts, so this path uses Ctrl+Alt+D (context menu is covered in Steps 3-12).
        Delete Signal Globally And Verify                                 ${signal}    shortcut    TSW-1070|O1L${side_digit}|Digital    TSW-1060|I1L${side_digit}|Digital    keep_open=${True}
    END
    Apply View Layout                                                     restore_default_layout

    #Step 17 - Delete signal globally for a signal that has Set Watch applied.
    Name Pins                                                             WATCH_SIG    TSW-1070|O1L9|Digital    TSW-1060|I1L9|Digital
    Set Watch On Pin                                                      TSW-1070|O1L9|Digital
    Delete Signal Globally And Verify                                     WATCH_SIG    shortcut    TSW-1070|O1L9|Digital    TSW-1060|I1L9|Digital

    #Step 18 - Delete signal globally for commented-out, warning-disabled and warning-enabled signals.
    # Insert Special ('//') replaces the signal with a bare '//', so a commented-out signal is one on a commented-out symbol.
    Name Pins                                                             CMT_SIG    TSW-1070|O1LA|Digital    Interlock|I1L1|
    Check comment out with right click menu on Project tree               Interlock
    Delete Signal Globally And Verify                                     CMT_SIG    shortcut    TSW-1070|O1LA|Digital    Interlock|I1L1|

    # "No Driving Source/No Destination" warnings only apply to an unrouted signal, so these stay on one pin.
    Name Pins                                                             WARN_DIS   TSW-1060|I1LB|Digital
    Toggle Warnings On Pin                                                TSW-1060|I1LB|Digital    disabled
    Delete Signal Globally And Verify                                     WARN_DIS   shortcut    TSW-1060|I1LB|Digital

    Name Pins                                                             WARN_EN    TSW-1060|I1LC|Digital
    Toggle Warnings On Pin                                                TSW-1060|I1LC|Digital    disabled
    Toggle Warnings On Pin                                                TSW-1060|I1LC|Digital    enabled
    Delete Signal Globally And Verify                                     WARN_EN    shortcut    TSW-1060|I1LC|Digital


*** Keywords ***
Open Global Delete Prompt
    [Documentation]    Selects the pin and opens Delete Signal Globally via the context menu (``menu``) or Ctrl+Alt+D (``shortcut``),
    ...                then checks the prompt offers both a confirm and a Cancel button.
    [Arguments]    ${pin}    ${method}    ${maximize}=${False}    ${keep_open}=${False}
    Select Pin    ${pin}    maximize=${maximize}    keep_open=${keep_open}
    IF    '${method}' == 'menu'
        Open Context Menu    xpath:${CCIDE_Locators}[signals][signal_selcted]
        Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_globally]    timeout=10s
        Click Context Menu Item    ${CCIDE_Locators}[signals][right_click][delete_signal_globally]
    ELSE
        # The macOS menu lists Delete Signal Globally as Shift+Cmd+D; Windows uses Ctrl+Alt+D.
        ${os_name}=    Get Operating System Name
        ${chord}=    Set Variable If    '${os_name}' == 'Darwin'    COMMAND+SHIFT+d    CTRL+ALT+d
        SeleniumLibrary.Press Keys    ${None}    ${chord}
    END
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]    timeout=10s
    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_container][cancel_button]

Cancel Global Delete And Verify
    [Arguments]    ${signal}    ${method}    @{pins}
    Open Global Delete Prompt    ${pins}[0]    ${method}
    Click Element    ${CCIDE_Locators}[signals][right_click][delete_signal_container][cancel_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]    timeout=10s
    Close Device Logic Module
    Pins Should Have Signal    ${signal}    @{pins}

Delete Signal Globally And Verify
    [Arguments]    ${signal}    ${method}    @{pins}    ${maximize}=${False}    ${keep_open}=${False}
    Open Global Delete Prompt    ${pins}[0]    ${method}    maximize=${maximize}    keep_open=${keep_open}
    Click Element    ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]    timeout=10s
    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Pins Should Not Have Signal    ${signal}    @{pins}







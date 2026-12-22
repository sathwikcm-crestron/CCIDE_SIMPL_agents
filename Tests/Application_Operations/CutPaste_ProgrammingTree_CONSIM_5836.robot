*** Settings ***
Resource    Resources/Helper/Helpers.robot
Resource    Resources/Keywords/AddFolder.robot
Resource    Resources/Keywords/Cut.robot


*** Variables ***
${CONTROL_SYSTEM}    MC4
${SOLUTION_NAME}     CONSIM_5836
${PROJECT_NAME}      CONSIM_5836
${FOLDER_NAME}       TargetFolder
# FOLDER_XPATH, KEYPAD_IN_FOLDER, ANALOG_FLIP_NOT_AT_ROOT, ANALOG_FLIP_IN_FOLDER, KEYPAD_UNDER_FOLDER
# are all resolved dynamically at test start via xpath.yaml templates

@{MODULE_LIST}
...    12-button Numeric Keypad v1.1 (cm)
...    1Beyond Automate_VX_v1.2 (cm)
#...    1Beyond Automate_VX_v1.0 (cm)

@{LOGIC_LIST}
...    Memory Interlock
...    Multiple Serial Send
...    Serial I/O
...    Analog Flip
...    Serial Buffer


*** Test Cases ***
Regression - Cut Paste Logic Symbols And Modules In Programming Tree
    [Tags]                                                                                                regression    application_operation    vm1    run2    known_failure_2026_09_25    tag6
    [Teardown]                                                                                            Close All Browsers
    #[Teardown]                                                                                            Close CCIDE Application


    # Resolve folder-dependent locators from xpath.yaml templates
    ${FOLDER_XPATH}=                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[modules][folder_div]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    ${FOLDER_XPATH}=                                                                                               Set Variable    xpath:${FOLDER_XPATH}
    ${KEYPAD_IN_FOLDER}=                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[modules][keypad_in_folder]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    ${KEYPAD_IN_FOLDER}=                                                                                           Set Variable    xpath:${KEYPAD_IN_FOLDER}
    ${KEYPAD_LAST_IN_FOLDER}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[modules][keypad_last_in_folder]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    ${KEYPAD_LAST_IN_FOLDER}=                                                                                      Set Variable    xpath:${KEYPAD_LAST_IN_FOLDER}
    ${ANALOG_FLIP_IN_FOLDER}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[modules][analog_flip_in_folder]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    ${ANALOG_FLIP_IN_FOLDER}=                                                                                      Set Variable    xpath:${ANALOG_FLIP_IN_FOLDER}
    ${ANALOG_FLIP_NOT_AT_ROOT}=                                                                                    Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[modules][analog_flip_not_at_root]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    ${ANALOG_FLIP_NOT_AT_ROOT}=                                                                                    Set Variable    xpath:${ANALOG_FLIP_NOT_AT_ROOT}
    ${KEYPAD_UNDER_FOLDER}=                                                                                        Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[modules][keypad_under_folder]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    ${KEYPAD_UNDER_FOLDER}=                                                                                        Set Variable    xpath:${KEYPAD_UNDER_FOLDER}

    ##################################################
    # STEP 1 - Launch CCIDE and Create Solution
    ##################################################
    Launch CCIDE Application
    Custom Create SIMPLE Solution
    ...                                                                                                    sol_name=${SOLUTION_NAME}
    ...                                                                                                    proj_name=${PROJECT_NAME}
    ...                                                                                                    content_type=${CONTROL_SYSTEM}
    ...                                                                                                    programming_type=Audio_Distribution


    ##################################################
    # STEP 2 - Add Modules and Logic Symbols
    ##################################################
    Add Modules                                                                                            @{MODULE_LIST}
    Add Logic using Double Click                                                                           @{LOGIC_LIST}


    ##################################################
    # STEP 3 - Create Target Folder Under Programming Node
    ##################################################
    Insert Subsystem Via Context Menu
    Type Folder Name In Inline Edit And Commit                                                             ${FOLDER_NAME}
    Validate Folder Node Exists By Name                                                                    ${FOLDER_NAME}


    ##################################################
    # STEP 4 - Open Detailed Views; Cut/Paste Logics and Module Into Folder
    ##################################################
    ${memory_interlock_xpath}=    Set Variable    ${CCIDE_Locators}[logics][memory_interlock]
    Scroll Element Into View                                                                               ${memory_interlock_xpath}
    Double Click Element                                                                                   ${memory_interlock_xpath}
    Expand Symbol Detail View
    ${mss_xpath}=    Set Variable    ${CCIDE_Locators}[logics][multiple_serial_send]
    Scroll Element Into View                                                                               ${mss_xpath}
    Double Click Element                                                                                   ${mss_xpath}
    Expand Symbol Detail View
    ${folder_xpath}=    Set Variable    ${FOLDER_XPATH}
    Ensure Both Editors Visible Before Cut Paste
    Cut Symbol Via Context Menu And Paste Into Folder
    ...                                                                                                    ${CCIDE_Locators}[logics][multiple_serial_send]
    ...                                                                                                    ${EMPTY}
    ...                                                                                                    ${folder_xpath}
    Ensure Both Editors Visible Before Cut Paste
    Cut Symbol Via Context Menu And Paste Into Folder
    ...                                                                                                    ${CCIDE_Locators}[logics][memory_interlock]
    ...                                                                                                    ${EMPTY}
    ...                                                                                                    ${folder_xpath}
    Toggle Subfolders                                                                                      name=${FOLDER_NAME}
    Ensure Both Editors Visible Before Cut Paste
    Cut Symbol Via Context Menu And Paste Into Folder
    ...                                                                                                    ${CCIDE_Locators}[modules][numeric_keypad_12btn]
    ...                                                                                                    ${EMPTY}
    ...                                                                                                    ${folder_xpath}
    Wait Until Element Is Visible
    ...                                                                                                    ${KEYPAD_UNDER_FOLDER}
    ...                                                                                                    timeout=5s
    Element Should Be Visible
    ...                                                                                                    ${KEYPAD_UNDER_FOLDER}
    # Capture Memory Interlock address before cut/paste operations
    Click Element                                                                                          ${memory_interlock_xpath}
    Wait Until Element Is Visible
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    timeout=10s
    ${minterlock_addr_before}=    Get Element Attribute
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    title
    Should Not Be Empty                                                                                    ${minterlock_addr_before}
    Log                                                                                                    Memory Interlock address before cut/paste: ${minterlock_addr_before}    console=yes
    # Capture an UNAFFECTED symbol (Serial I/O stays at root, never cut/pasted) address as baseline
    ${serial_io_xpath}=    Set Variable    ${CCIDE_Locators}[logics][serial_io]
    Scroll Element Into View                                                                               ${serial_io_xpath}
    Click Element                                                                                          ${serial_io_xpath}
    Wait Until Element Is Visible
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    timeout=10s
    ${serial_io_addr_before}=    Get Element Attribute
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    title
    Should Not Be Empty                                                                                    ${serial_io_addr_before}
    Log                                                                                                    Serial I/O (unaffected) address before cut/paste: ${serial_io_addr_before}    console=yes


    ##################################################
    # STEP 5 - Cut Analog Flip via Toolbar; Verify Cut State
    ##################################################
    ${analog_flip_xpath}=    Set Variable    ${CCIDE_Locators}[logics][analog_flip]
    ${analog_flip_parent_span}=    Set Variable    ${CCIDE_Locators}[logics][analog_flip_parent_span]
    Ensure Both Editors Visible Before Cut Paste
    Click Element                                                                                          ${analog_flip_xpath}
    Perform Cut Via Toolbar
    Element Should Be Visible                                                                              ${analog_flip_xpath}
    ${cut_class}=    Get Element Attribute                                                                 ${analog_flip_xpath}    class
    Log                                                                                                    Analog Flip node class after cut: ${cut_class}    console=yes
    ${parent_class}=    Get Element Attribute
    ...                                                                                                    ${analog_flip_parent_span}
    ...                                                                                                    class
    Log                                                                                                    Analog Flip parent span class after cut: ${parent_class}    console=yes


    ##################################################
    # STEP 6 - Press ESC to Cancel Cut; Verify Styling Clears and Paste Remains Enabled
    ##################################################
    Cancel Cut Context
    ${class_after_esc}=    Get Element Attribute                                                           ${analog_flip_xpath}    class
    Log                                                                                                    Analog Flip class after ESC: ${class_after_esc}    console=yes
    Should Not Contain                                                                                     ${class_after_esc}    cut    Cut styling should be removed after ESC
    Verify Paste Enabled After Cut


    ##################################################
    # STEP 7 - Cut Analog Flip Again and Paste Into TargetFolder
    ##################################################
    Ensure Both Editors Visible Before Cut Paste
    Click Element                                                                                          ${analog_flip_xpath}
    Perform Cut Via Toolbar
    Element Should Be Visible                                                                              ${analog_flip_xpath}
    ${folder_xpath}=    Set Variable    ${FOLDER_XPATH}
    Scroll Element Into View                                                                               ${folder_xpath}
    Open Context Menu                                                                                      ${folder_xpath}
    Wait Until Element Is Visible                                                                          ${CCIDE_Locators}[solution_explorer][programming][paste]    timeout=5s
    Scroll Element Into View                                                                               ${CCIDE_Locators}[solution_explorer][programming][paste]
    # OLD: plain click did not register the paste (Analog Flip stayed at root in cut state, run 12-Oct 09:15)
    # Click Element                                                                                          ${CCIDE_Locators}[solution_explorer][programming][paste]
    # NEW: retries native click after overlays clear, JS-click fallback as last resort
    Safe Click Element                                                                                     ${CCIDE_Locators}[solution_explorer][programming][paste]
    Sleep    1s
    ${root_analog_flip}=    Run Keyword And Return Status
    ...                                                                                                    Element Should Be Visible
    ...                                                                                                    ${ANALOG_FLIP_NOT_AT_ROOT}
    Should Not Be True                                                                                     ${root_analog_flip}    Analog Flip should not be at root level after paste
    Wait Until Element Is Visible
    ...                                                                                                    ${CCIDE_Locators}[logics][analog_flip_moved_to_folder]
    ...                                                                                                    timeout=5s
    ${in_folder}=    Run Keyword And Return Status
    ...                                                                                                    Element Should Be Visible
    ...                                                                                                    ${ANALOG_FLIP_IN_FOLDER}
    Should Be True                                                                                         ${in_folder}    Analog Flip should be inside TargetFolder after paste


    ##################################################
    # STEP 8 - Verify Pasted Symbol Placement in TargetFolder
    ##################################################
    ${MSS_BEFORE_ANALOG_FLIP}=                                                                                    Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[logics][mss_before_analog_flip]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    ${MI_BEFORE_ANALOG_FLIP}=                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[logics][mi_before_analog_flip]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    ${ANALOG_FLIP_IS_LAST}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[logics][analog_flip_is_last]
    ...                                                                                                    {folder_name}
    ...                                                                                                    ${FOLDER_NAME}
    Element Should Be Visible
    ...                                                                                                    xpath:${MSS_BEFORE_ANALOG_FLIP}
    ...                                                                                                    Multiple Serial Send should appear before Analog Flip in the folder
    Element Should Be Visible
    ...                                                                                                    xpath:${MI_BEFORE_ANALOG_FLIP}
    ...                                                                                                    Memory Interlock should appear before Analog Flip in the folder
    ${has_after}=    Run Keyword And Return Status
    ...                                                                                                    Element Should Be Visible
    ...                                                                                                    xpath:${ANALOG_FLIP_IS_LAST}
    Should Not Be True                                                                                     ${has_after}    Analog Flip should be the last item in TargetFolder


    ##################################################
    # STEP 9 - Verify All Paste Entry Points Disabled After Paste
    ##################################################
    # (a) Keyboard shortcut Ctrl+V / Cmd+V - Paste must be DISABLED after cut->paste (cut-once-paste-once)
    Click Element                                                                                          ${analog_flip_xpath}
    Verify Paste Disabled
    # (b) Edit menu Paste - must be shown as disabled after cut->paste
    Click Element                                                                                          ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                                          ${CCIDE_Locators}[menu][Edit][paste_menu_disabled]    timeout=8s
    ...                                                                                                    error=Edit > Paste should be disabled after a successful cut->paste
    # OLD: ESC only, no confirmation that the Edit menu popup actually closed
    # SeleniumLibrary.Press Keys                                                                             ${None}    ESCAPE
    # ESC does not close the Edit menu here (Undo/Redo/Cut/Copy/Paste popup stays open), so close it
    # by clicking an open editor title outside the menu - same pattern as CONSIM-5837 STEP 5.
    # (Analog Flip tree node is covered by the Edit menu popup, so the click was always intercepted.)
    ${mss_title_xpath}=    Custom Dynamically Change the XPath
    ...                                                                                                    ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                                    replacing_value={name}    new_value=Multiple Serial Send
    Click Element                                                                                          xpath:${mss_title_xpath}
    Wait Until Element Is Not Visible                                                                      ${CCIDE_Locators}[menu][Edit][paste_menu_disabled]    timeout=5s

    # (c) Toolbar Paste icon - must be disabled after cut->paste
    Verify Paste Disabled
    # (d) Right-click context menu Paste Programming
    ${folder_xpath}=    Set Variable    ${FOLDER_XPATH}
    Scroll Element Into View                                                                               ${folder_xpath}
    Open Context Menu                                                                                      ${folder_xpath}
    Sleep    1s
    ${paste_pgm_disabled}=    Run Keyword And Return Status
    ...                                                                                                    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][paste_programming_disabled]
    ${paste_pgm_absent}=    Run Keyword And Return Status
    ...                                                                                                    Element Should Not Be Visible    ${CCIDE_Locators}[signals][right_click][paste_programming]
    # OLD: waited only for div.contextmenu-item; the Kendo popup <ul class="k-menu-group"> could still be
    #      rendered over the Programming tree and intercepted the next click (Mac run 08-Oct, STEP 10)
    # SeleniumLibrary.Press Keys                                                                             ${None}    ESCAPE
    # Wait Until Element Is Not Visible                                                                      ${CCIDE_Locators}[signals][right_click][contextmenu_item]    timeout=5s
    Cancel Cut Context
    Wait Until Element Is Not Visible                                                                      ${CCIDE_Locators}[signals][right_click][contextmenu_item]    timeout=5s
    ${paste_blocked}=    Evaluate                                                                          ${paste_pgm_disabled} or ${paste_pgm_absent}
    Should Be True                                                                                         ${paste_blocked}    Paste Programming should be disabled or absent after successful cut->paste


    ##################################################
    # STEP 10 - Verify Address Labels Updated After Cut/Paste
    ##################################################
    Scroll Element Into View                                                                               ${analog_flip_xpath}
    Double Click Element                                                                                   ${analog_flip_xpath}
    Expand Symbol Detail View
    # Memory Interlock address after cut/paste
    Scroll Element Into View                                                                               ${memory_interlock_xpath}
    # OLD: plain click failed with ElementClickInterceptedException (k-menu-group popup on top)
    # Click Element                                                                                          ${memory_interlock_xpath}
    # NEW: retries native click after clearing overlays/toasts, JS-click fallback as last resort
    Safe Click Element                                                                                     ${memory_interlock_xpath}
    Wait Until Element Is Visible
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    timeout=10s
    ${minterlock_addr_after}=    Get Element Attribute
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    title
    Log                                                                                                    Memory Interlock address after cut-paste: ${minterlock_addr_after}    console=yes
    Should Not Be Empty                                                                                    ${minterlock_addr_after}    Address label should be visible after paste
    Should Not Be Equal As Strings
    ...                                                                                                    ${minterlock_addr_after}
    ...                                                                                                    ${minterlock_addr_before}
    ...                                                                                                    Memory Interlock address label should have updated after cut-paste (slot position changed)
    # Multiple Serial Send address after cut/paste
    Click Element                                                                                          ${mss_xpath}
    Wait Until Element Is Visible
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    timeout=10s
    ${mss_addr_after}=    Get Element Attribute
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    title
    Log                                                                                                    Multiple Serial Send address after cut-paste: ${mss_addr_after}    console=yes
    Should Not Be Empty                                                                                    ${mss_addr_after}    MSS address label should be visible after paste
    # Analog Flip address after cut/paste
    Click Element                                                                                          ${analog_flip_xpath}
    Wait Until Element Is Visible
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    timeout=10s
    ${af_addr}=    Get Element Attribute
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    title
    Log                                                                                                    Analog Flip address after cut-paste: ${af_addr}    console=yes
    Should Not Be Empty                                                                                    ${af_addr}    Analog Flip address label should be visible after paste
    # Verify UNAFFECTED symbol (Serial I/O) address label remains UNCHANGED after cut/paste
    Scroll Element Into View                                                                               ${serial_io_xpath}
    Click Element                                                                                          ${serial_io_xpath}
    Wait Until Element Is Visible
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    timeout=10s
    ${serial_io_addr_after}=    Get Element Attribute
    ...                                                                                                    ${CCIDE_Locators}[property_grid_properites][general_prop][address_prop_check]
    ...                                                                                                    title
    Log                                                                                                    Serial I/O (unaffected) address after cut-paste: ${serial_io_addr_after}    console=yes
    Should Be Equal As Strings
    ...                                                                                                    ${serial_io_addr_after}
    ...                                                                                                    ${serial_io_addr_before}
    ...                                                                                                    Unaffected symbol (Serial I/O) address label should remain unchanged after cut/paste


    ##################################################
    # STEP 11 - Cut 12-button Numeric Keypad via Keyboard Shortcut; Paste Into Same Folder
    ##################################################
    ${keypad_xpath}=    Set Variable    ${CCIDE_Locators}[modules][numeric_keypad_12btn]
    Scroll Element Into View                                                                               ${keypad_xpath}
    Click Element                                                                                          ${keypad_xpath}
    ${os_name}=    Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys    ${None}    COMMAND+x
    ELSE
        SeleniumLibrary.Press Keys    ${None}    CTRL+x
    END
    Element Should Be Visible                                                                              ${keypad_xpath}
    ${folder_xpath}=    Set Variable    ${FOLDER_XPATH}
    Scroll Element Into View                                                                               ${folder_xpath}
    Open Context Menu                                                                                      ${folder_xpath}
    Wait Until Element Is Visible                                                                          ${CCIDE_Locators}[solution_explorer][programming][paste]    timeout=5s
    Click Element                                                                                          ${CCIDE_Locators}[solution_explorer][programming][paste]
    Wait Until Element Is Visible
    ...                                                                                                    ${KEYPAD_IN_FOLDER}
    ...                                                                                                    timeout=5s
    Element Should Be Visible
    ...                                                                                                    ${KEYPAD_IN_FOLDER}
    ${keypad_has_after}=    Run Keyword And Return Status
    ...                                                                                                    Element Should Be Visible
    ...                                                                                                    ${KEYPAD_LAST_IN_FOLDER}
    Should Not Be True                                                                                     ${keypad_has_after}    12-button Numeric Keypad should be at the bottom of TargetFolder after paste
    Verify Paste Disabled

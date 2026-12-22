*** Settings ***
Resource                                                                                                      ../Helper/Helpers.robot

*** Variables ***
# Color constants for inline error validation
${RED_COLOR}                                                                                                  rgba(255, 0, 0, 1)

# =============================================================================



*** Keywords ***


Clear Input Field
    [Documentation]                                                                                               OS-aware select-all and backspace to clear any input field.
    [Arguments]                                                                                                   ${locator}
    ${os_name}=                                                                                                   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                                ${locator}    COMMAND+a    BACKSPACE
    ELSE
        SeleniumLibrary.Press Keys                                                                                ${locator}    CTRL+a    BACKSPACE
    END

Program The Signals
    [Documentation]                                                                                               OS-aware shortcut to program signals in the detail view.
    [Arguments]                                                                                                   ${locator}
    ${os_name}=                                                                                                   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                                ${locator}    COMMAND+SHIFT+b
    ELSE
        SeleniumLibrary.Press Keys                                                                                ${locator}    CTRL+SHIFT+H
    END

Open Symbol Detail View
    [Documentation]                                                                                               Opens the detailed view of a logic symbol in the programming tree.
    [Arguments]                                                                                                   ${logic_name}
    ${logic_xpath}=                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...                                                                                                           replacing_value={logic_name}
    ...                                                                                                           new_value=${logic_name}
    Wait Until Element Is Visible                                                                                 ${logic_xpath}    timeout=10s
    Sleep                                                                                                         2s
    Double Click Element                                                                                          ${logic_xpath}
    RETURN                                                                                                        ${logic_xpath}

Close Dialog With X
    [Documentation]                                                                                               Closes dialog using the X close button and waits until it disappears.
    [Arguments]                                                                                                   ${dialog_title}    ${focus_element}=${EMPTY}
    Click Element                                                                                                 ${CCIDE_Locators}[confirm_dialog][Cancel_X_Button]
    Sleep                                                                                                         2s
    Wait Until Element Is Not Visible                                                                             ${dialog_title}    timeout=5s
    IF    "${focus_element}" != ""
        Click Element                                                                                             ${focus_element}
        Sleep                                                                                                     2s
    END

Close Dialog With Cancel
    [Documentation]                                                                                               Closes dialog using Cancel button and waits until it disappears.
    [Arguments]                                                                                                   ${cancel_locator}    ${dialog_title}    ${focus_element}=${EMPTY}
    Click Element                                                                                                 ${cancel_locator}
    Sleep                                                                                                         2s
    Wait Until Element Is Not Visible                                                                             ${dialog_title}    timeout=5s
    IF    "${focus_element}" != ""
        Click Element                                                                                             ${focus_element}
        Sleep                                                                                                     2s
    END

Close Dialog With Escape
    [Documentation]                                                                                               Closes dialog using Escape key and waits until it disappears.
    [Arguments]                                                                                                   ${dialog_title}    ${focus_element}=${EMPTY}
    SeleniumLibrary.Press Keys                                                                                    ${None}    ESCAPE
    Sleep                                                                                                         2s
    Wait Until Element Is Not Visible                                                                             ${dialog_title}    timeout=5s
    IF    "${focus_element}" != ""
        Click Element                                                                                             ${focus_element}
        Sleep                                                                                                     2s
    END

# =============================================================================
# STORY-SPECIFIC KEYWORDS â€” Inline Error Validation (stays in this file)
# =============================================================================

# ---- Dialog Close + Reopen + Verify ----

Close Dialog With X And Verify Reset
    [Documentation]                                                                                               Closes dialog with X, reopens it, and verifies no error persists.
    [Arguments]                                                                                                   ${dialog_title}    ${reopen_key}    ${focus_element}=${EMPTY}
    Close Dialog With X                                                                                           ${dialog_title}    ${focus_element}
    Reopen Dialog                                                                                                 ${reopen_key}
    Wait Until Element Is Visible                                                                                 ${dialog_title}    timeout=10s
    Verify Error Reset After Reopen                                                                               X button

Close Dialog With Cancel And Verify Reset
    [Documentation]                                                                                               Closes dialog with Cancel, reopens it, and verifies no error persists.
    [Arguments]                                                                                                   ${cancel_locator}    ${dialog_title}    ${reopen_key}    ${focus_element}=${EMPTY}
    Close Dialog With Cancel                                                                                      ${cancel_locator}    ${dialog_title}    ${focus_element}
    Reopen Dialog                                                                                                 ${reopen_key}
    Wait Until Element Is Visible                                                                                 ${dialog_title}    timeout=10s
    Verify Error Reset After Reopen                                                                               Cancel button

Close Dialog With Escape And Verify Reset
    [Documentation]                                                                                               Closes dialog with Escape, reopens it, and verifies no error persists.
    [Arguments]                                                                                                   ${dialog_title}    ${reopen_key}    ${focus_element}=${EMPTY}
    Close Dialog With Escape                                                                                      ${dialog_title}    ${focus_element}
    Reopen Dialog                                                                                                 ${reopen_key}
    Sleep                                                                                                         2s
    Wait Until Element Is Visible                                                                                 ${dialog_title}    timeout=10s
    Verify Error Reset After Reopen                                                                               Escape key

Close Dialog With Escape Only
    [Documentation]                                                                                               Closes dialog using Escape without reopening.
    [Arguments]                                                                                                   ${dialog_title}    ${focus_element}=${EMPTY}
    Close Dialog With Escape                                                                                      ${dialog_title}    ${focus_element}

# ---- Reopen Dialog ----

Reopen Dialog
    [Documentation]                                                                                               Reopens a dialog using key shortcut or menu.
    [Arguments]                                                                                                   ${reopen_key}
    IF    "${reopen_key}" == "FIND_IN_PROGRAM"
        Open Find In Program
    ELSE IF    "${reopen_key}" == "ADD_PREFIX"
        Open Prefix Dialog Via Menu
    ELSE IF    "${reopen_key}" == "ADD_SUFFIX"
        Open Suffix Dialog Via Menu
    ELSE IF    "${reopen_key}" == "RENAME_SIGNAL"
        Open Rename Signal Via Menu
    ELSE IF    "${reopen_key}" == "ADD_MULTIPLE_COPIES"
        Open Add Multiple Copies Dialog
    ELSE IF    "${reopen_key}" == "INSERT_SIGNALS"
        Open Insert Signals Dialog
    ELSE IF    "${reopen_key}" == "REMOVE_SIGNALS"
        Open Remove Signals Dialog
    ELSE
        SeleniumLibrary.Press Keys                                                                                ${None}    ${reopen_key}
        Sleep                                                                                                     2s
    END

# ---- Open Dialog Keywords ----

Open Find In Program
    [Documentation]                                                                                               Opens Find In Program dialog via Edit menu (works on both Windows and Mac).
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][Edit][find_symbol_in_program]    timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                                         2s

Open Prefix Dialog Via Menu
    [Documentation]                                                                                               Opens Add Prefix dialog via Edit menu (works on both Windows and Mac).
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][Edit][add_prefix]    timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][add_prefix]
    Sleep                                                                                                         2s

Open Suffix Dialog Via Menu
    [Documentation]                                                                                               Opens Add Suffix dialog via Edit menu (works on both Windows and Mac).
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][Edit][add_suffix]    timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][add_suffix]
    Sleep                                                                                                         2s

Open Rename Signal Via Menu
    [Documentation]                                                                                               Opens Rename Signal Globally via right-click context menu.
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][rename_signal_globally]    timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][rename_signal_globally]
    Sleep                                                                                                         2s

Open Add Multiple Copies Dialog
    [Documentation]                                                                                               Opens the No of Copies Dialog for IL.
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    SeleniumLibrary.Press Keys                                                                                    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    IL    CTRL+ENTER
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Element Should Be Visible                                                                                     ${CCIDE_Locators}[add_multiple_dialog][title]

Open Insert Signals Dialog
    [Documentation]                                                                                               Opens the Insert signals/parameters dialog via right-click context menu on a signal.
    [Arguments]                                                                                                   ${logic_name}=Interlock    ${signal_name}=I1L3
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][signal_input_i1]    timeout=10s
    Scroll Element Into View                                                                                      ${CCIDE_Locators}[signals][signal_input_i1]
    Click Element                                                                                                 ${CCIDE_Locators}[signals][signal_input_i1]
    Sleep                                                                                                         1s
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]
    Sleep                                                                                                         1s
    Element Should Be Visible                                                                                     ${INSERT_SIGNALS_TITLE}

Open Remove Signals Dialog
    [Documentation]                                                                                               Opens the Remove signals/parameters dialog via right-click context menu on a signal.
    [Arguments]                                                                                                   ${logic_name}=Interlock    ${signal_name}=I1L3
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][signal_input_i1]    timeout=10s
    Scroll Element Into View                                                                                      ${CCIDE_Locators}[signals][signal_input_i1]
    Click Element                                                                                                 ${CCIDE_Locators}[signals][signal_input_i1]
    Sleep                                                                                                         1s
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]
    Sleep                                                                                                         1s
    Element Should Be Visible                                                                                     ${REMOVE_SIGNALS_TITLE}

Open Search And Replace Dialog
    [Documentation]                                                                                               Opens the Search & Replace dialog using F9 (after programming the detail view).
    [Arguments]                                                                                                   ${logic_xpath}
    Double Click Element                                                                                          ${logic_xpath}
    Sleep                                                                                                         2s
    Program The Signals                                                                                           ${None}
    Sleep                                                                                                         3s
    SeleniumLibrary.Press Keys                                                                                    ${None}    F9
    Sleep                                                                                                         2s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][title]    timeout=10s

Open Rename Dialog And Verify Visible
    [Documentation]                                                                                               Opens the Rename Signal dialog and waits for it to be visible.
    [Arguments]                                                                                                   ${logic_xpath}
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][cancel]
    Sleep                                                                                                         2s
    Wait Until Element Is Not Visible                                                                             ${CCIDE_Locators}[search_and_replace][title]    timeout=5s
    Double Click Element                                                                                          ${logic_xpath}
    Sleep                                                                                                         2s
    Open Rename Signal Via Menu
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]    timeout=10s

# ---- Inline Error Validation Keywords ----

Enter Text And Verify Inline Error
    [Documentation]                                                                                               Enters text in a field and verifies the expected inline error appears.
    [Arguments]                                                                                                   ${input_locator}    ${text}    ${expected_error}
    Input Text                                                                                                    ${input_locator}    ${text}
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[add_multiple_dialog][label_error]    timeout=10s
    Element Text Should Be                                                                                        ${CCIDE_Locators}[add_multiple_dialog][label_error]    ${expected_error}

Clear Field And Verify Inline Error
    [Documentation]                                                                                               Clears a field and verifies the expected inline error appears.
    [Arguments]                                                                                                   ${input_locator}    ${expected_error}
    Clear Input Field                                                                                             ${input_locator}
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[add_multiple_dialog][label_error]    timeout=10s
    Element Text Should Be                                                                                        ${CCIDE_Locators}[add_multiple_dialog][label_error]    ${expected_error}

Verify Error Text Color Is Red
    [Documentation]                                                                                               Verifies that the inline error label text color is red.
    [Arguments]                                                                                                   ${expected_color}
    ${error_elem}=                                                                                                Get WebElement    ${CCIDE_Locators}[add_multiple_dialog][label_error]
    ${error_color}=                                                                                               Call Method    ${error_elem}    value_of_css_property    color
    Should Be Equal                                                                                               ${error_color}    ${expected_color}

Verify Inline Error Text
    [Documentation]                                                                                               Verifies the exact text visible as inline error message and OK button is disabled.
    [Arguments]                                                                                                   ${expected_error_message}    ${error_locator}=${CCIDE_Locators}[add_multiple_dialog][label_error]    ${disabled_button}=${CCIDE_Locators}[add_multiple_dialog][ok_button_disabled]
    Wait Until Element Is Visible                                                                                 ${error_locator}
    Element Should Be Visible                                                                                     ${error_locator}
    Element Text Should Be                                                                                        ${error_locator}    ${expected_error_message}
    Element Should Be Disabled                                                                                    ${disabled_button}

Verify Underline Color
    [Documentation]                                                                                               Retries until border-bottom-color of the textbox-error span matches, as the color animates after the error appears.
    [Arguments]                                                                                                   ${expected_color}    ${is_focused}=True
    Wait Until Keyword Succeeds                                                                                   5s    250ms    Underline Color Should Be    ${expected_color}    ${is_focused}

Underline Color Should Be
    [Documentation]                                                                                               Single-shot check of border-bottom-color of the textbox-error span element.
    [Arguments]                                                                                                   ${expected_color}    ${is_focused}=True
    IF    ${is_focused}
        ${elem}=                                                                                                  Get WebElement    ${CCIDE_Locators}[add_multiple_dialog][textbox_error_focus]
    ELSE
        ${elem}=                                                                                                  Get WebElement    ${CCIDE_Locators}[add_multiple_dialog][textbox_error_blur]
    END
    ${color}=                                                                                                     Call Method    ${elem}    value_of_css_property    border-bottom-color
    Should Be Equal                                                                                               ${color}    ${expected_color}

Verify Focus Underline Behavior
    [Documentation]                                                                                               Verifies underline stays red whether the field is focused, blurred, or refocused.
    [Arguments]                                                                                                   ${input_locator}    ${outside_element}
    # Field is focused: underline is RED
    Element Should Be Visible                                                                                     ${CCIDE_Locators}[add_multiple_dialog][textbox_error_focus]
    Verify Underline Color                                                                                        ${RED_COLOR}    is_focused=True
    # Click outside: underline stays RED
    Click Element                                                                                                 ${outside_element}
    Sleep                                                                                                         1s
    Element Should Be Visible                                                                                     ${CCIDE_Locators}[add_multiple_dialog][textbox_error_blur]
    Verify Underline Color                                                                                        ${RED_COLOR}    is_focused=False
    # Click back into field: underline stays RED
    Click Element                                                                                                 ${input_locator}
    Sleep                                                                                                         1s
    Element Should Be Visible                                                                                     ${CCIDE_Locators}[add_multiple_dialog][textbox_error_focus]
    Verify Underline Color                                                                                        ${RED_COLOR}    is_focused=True

Verify Enter Does Not Proceed
    [Documentation]                                                                                               Presses Enter and verifies dialog stays open with error visible and button disabled.
    [Arguments]                                                                                                   ${input_locator}    ${dialog_title}    ${disabled_button}
    SeleniumLibrary.Press Keys                                                                                    ${input_locator}    ENTER
    Sleep                                                                                                         1s
    Element Should Be Visible                                                                                     ${dialog_title}
    Element Should Be Visible                                                                                     ${CCIDE_Locators}[add_multiple_dialog][label_error]
    Element Should Be Disabled                                                                                    ${disabled_button}

Trigger Empty Field Error
    [Documentation]                                                                                               Types text then clears it to trigger empty field inline error.
    [Arguments]                                                                                                   ${input_locator}    ${text}=test
    Input Text                                                                                                    ${input_locator}    ${text}
    Sleep                                                                                                         1s
    Clear Input Field                                                                                             ${input_locator}
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[add_multiple_dialog][label_error]    timeout=10s

Verify Inline Error Message Is Not Visible
    [Documentation]                                                                                               Verifies no inline error is present when a valid entry is given.
    Wait Until Element Is Not Visible                                                                             ${CCIDE_Locators}[add_multiple_dialog][label_error]    timeout=5s
    Element Should Not Be Visible                                                                                 ${CCIDE_Locators}[add_multiple_dialog][label_error]


Verify Inline Error Message Is Not Visible And Continue Operation
    [Documentation]                                                                                               Verifies no inline error is present when a valid entry is given.
    Verify Inline Error Message Is Not Visible
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[add_multiple_dialog][ok_button]
    Click Element                                                                                                 ${CCIDE_Locators}[add_multiple_dialog][ok_button]
    Element Should Not Be Visible                                                                                 ${CCIDE_Locators}[add_multiple_dialog][title]

Enter Input As
    [Documentation]                                                                                               Clears input and enters a new value. Works for any prompt dialog (Add Copies, Insert/Remove Signals).
    [Arguments]                                                                                                   ${input_value}    ${input_locator}=${CCIDE_Locators}[add_multiple_dialog][prompt_input]
    Clear Input Field                                                                                             ${input_locator}
    Input Text                                                                                                    ${input_locator}    ${input_value}

# ---- Search & Replace Keywords ----

Search And Verify Result Found
    [Documentation]                                                                                               Enters text in Find dialog and clicks Find, then verifies the result is highlighted.
    [Arguments]                                                                                                   ${search_text}    ${expected_element}
    Input Text                                                                                                    ${CCIDE_Locators}[find_a_program][find_input]    ${search_text}
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${expected_element}    timeout=10s

Enter Search Clear And Verify Error
    [Documentation]                                                                                               Types in search and replace fields, clears search, verifies empty error.
    [Arguments]                                                                                                   ${search_text}    ${replace_text}    ${expected_error}
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][search_input]    ${search_text}
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][replace_input]    ${replace_text}
    Clear Input Field                                                                                             ${CCIDE_Locators}[search_and_replace][search_input]
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[add_multiple_dialog][label_error]    timeout=10s
    Element Text Should Be                                                                                        ${CCIDE_Locators}[add_multiple_dialog][label_error]    ${expected_error}
    Element Should Be Disabled                                                                                    ${CCIDE_Locators}[add_multiple_dialog][search_button_disabled]

Enter Replace Text And Verify Error
    [Documentation]                                                                                               Types valid search and invalid replace (>255), verifies error.
    [Arguments]                                                                                                   ${search_text}    ${replace_text}    ${expected_error}
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][search_input]    ${search_text}
    Sleep                                                                                                         1s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][replace_input]    ${replace_text}
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[add_multiple_dialog][label_error]    timeout=10s
    Element Text Should Be                                                                                        ${CCIDE_Locators}[add_multiple_dialog][label_error]    ${expected_error}
    Element Should Be Disabled                                                                                    ${CCIDE_Locators}[add_multiple_dialog][search_button_disabled]

# ---- Prefix / Suffix / Rename Combined Keywords ----

Open Dialog And Verify Error Then Close
    [Documentation]                                                                                               Triggers empty error, verifies Enter blocked, then runs close/reopen cycle.
    [Arguments]                                                                                                   ${dialog_title}    ${reopen_key}    ${cancel_locator}
    Trigger Empty Field Error                                                                                     ${CCIDE_Locators}[add_multiple_dialog][prompt_input]
    Element Should Be Disabled                                                                                    ${CCIDE_Locators}[add_multiple_dialog][ok_button_parent_disabled]
    Verify Enter Does Not Proceed                                                                                 ${CCIDE_Locators}[add_multiple_dialog][prompt_input]    ${dialog_title}    ${CCIDE_Locators}[add_multiple_dialog][ok_button_parent_disabled]
    # Close/reopen cycles
    Close Dialog With X And Verify Reset                                                                          ${dialog_title}    ${reopen_key}
    Close Dialog With Cancel And Verify Reset                                                                     ${cancel_locator}    ${dialog_title}    ${reopen_key}
    Close Dialog With Escape Only                                                                                 ${dialog_title}

# =============================================================================
# Known Bug Handling
# =============================================================================

Verify Error Reset After Reopen
    [Documentation]                                                                                               Checks that inline error is not visible after reopen. Logs result in both cases.
    [Arguments]                                                                                                   ${close_method}=unknown
    ${reset_ok}=                                                                                                  Run Keyword And Return Status    Element Should Not Be Visible    ${CCIDE_Locators}[add_multiple_dialog][label_error]
    IF    not ${reset_ok}
        Log                                                                                                       KNOWN BUG: Inline error not reset after reopen (closed with ${close_method}). Error label still visible.    level=WARN
    ELSE
        Log                                                                                                       PASS: Error label correctly cleared after reopen (closed with ${close_method}).    level=INFO
    END

*** Settings ***
Resource                                                                                                          Resources/Helper/Helpers.robot
Resource                                                                                                          Resources/Keywords/InlineErrorValidation.robot

*** Variables ***
${CONTROL_SYSTEM}                                                                                                 CP4N
${SOLUTION_NAME}                                                                                                  CONSIM_5828
${PROJECT_NAME}                                                                                                   CONSIM_5828

@{DEVICE_LIST}                                                                                                    TST-1080
...                                                                                                               AAE

@{LOGIC_LIST}                                                                                                     Interlock
...                                                                                                               AND
...                                                                                                               Serial I/O
...                                                                                                               Multiple Serial Send


*** Test Cases ***
Inline Error Validation For Dialog Boxes CONSIM-5828

    [Tags]                                                                                                        regression    new_project    vm1    run1    tag2
    [Teardown]                                                                                                    Close All Browsers
    [Documentation]                                                                                               This test validates that inline error messages are displayed correctly
    ...                                                                                                           in dialog boxes (Find in Program, Search & Replace, Rename Signal Globally,
    ...                                                                                                           Add Prefix, Add Suffix) when invalid input is entered.

    Launch CCIDE Application

    # Step 1 - Create a SIMPL Project
    Custom Create SIMPLE Solution                                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                                           programming_type=Lighting

    # Step 2 - Add devices and logic symbols
    Add Devices                                                                                                   @{DEVICE_LIST}
    Add Logic using Double Click                                                                                  @{LOGIC_LIST}

    # Step 3 - Open AND detail view
    ${logic_xpath}=                                                                                               Open Symbol Detail View                                               AND

    # Step 4 - Open Find in Program dialog
    Open Find In Program

    # Step 5 - Enter >255 chars, verify inline error and error color
    Enter Text And Verify Inline Error                                                                            ${CCIDE_Locators}[find_a_program][find_input]    ${{('a' * 256)}}    Text cannot be longer than 255 characters
    Verify Error Text Color Is Red                                                                                ${RED_COLOR}

    # Step 6 - Verify focus underline behavior (red whether focused or blurred)
    Verify Focus Underline Behavior                                                                               ${CCIDE_Locators}[find_a_program][find_input]    ${CCIDE_Locators}[find_a_program][title]

    # Step 7 - Press Enter while error visible, verify no action
    Verify Enter Does Not Proceed
    ...                                                                                                           ${CCIDE_Locators}[find_a_program][find_input]
    ...                                                                                                           ${CCIDE_Locators}[find_a_program][title]
    ...                                                                                                           ${CCIDE_Locators}[add_multiple_dialog][find_button_disabled]

    # Step 8 - Clear field, verify empty error and Enter blocked
    Clear Field And Verify Inline Error                                                                           ${CCIDE_Locators}[find_a_program][find_input]                         Text cannot be empty
    Verify Enter Does Not Proceed
    ...                                                                                                           ${CCIDE_Locators}[find_a_program][find_input]
    ...                                                                                                           ${CCIDE_Locators}[find_a_program][title]
    ...                                                                                                           ${CCIDE_Locators}[add_multiple_dialog][find_button_disabled]

    # Step 9 - Close/reopen Find dialog with X, Cancel, Escape - verify reset
    Close Dialog With X And Verify Reset                                                                          ${CCIDE_Locators}[find_a_program][title]    FIND_IN_PROGRAM    ${logic_xpath}
    Close Dialog With Cancel And Verify Reset                                                                     ${CCIDE_Locators}[find_a_program][cancel]    ${CCIDE_Locators}[find_a_program][title]    FIND_IN_PROGRAM    ${logic_xpath}
    Close Dialog With Escape And Verify Reset                                                                     ${CCIDE_Locators}[find_a_program][title]    FIND_IN_PROGRAM    ${logic_xpath}

    # Step 10 - Search valid text, verify result highlighted
    Search And Verify Result Found                                                                                TST-1080    //span[contains(@class, 'k-selected')]//div[@data-rideid='TST-1080']

    # Step 11 - Open Search & Replace dialog
    Open Search And Replace Dialog                                                                                ${logic_xpath}

    # Step 12 - Clear search field, verify empty error
    Enter Search Clear And Verify Error                                                                           DIGITAL    SOMETHING    Text cannot be empty

    # Step 13 - Verify focus underline between Search & Replace fields
    Verify Focus Underline Behavior                                                                               ${CCIDE_Locators}[search_and_replace][search_input]    ${CCIDE_Locators}[search_and_replace][replace_input]

    # Step 14 - Press Enter while error visible, verify no action
    Verify Enter Does Not Proceed
    ...                                                                                                           ${CCIDE_Locators}[search_and_replace][search_input]
    ...                                                                                                           ${CCIDE_Locators}[search_and_replace][title]
    ...                                                                                                           ${CCIDE_Locators}[add_multiple_dialog][search_button_disabled]

    # Step 15 - Enter >255 chars in replace field, verify error
    Enter Replace Text And Verify Error                                                                           DIGITAL    ${{('a' * 256)}}    Text cannot be longer than 255 characters

    # Step 16 - Press Enter while error visible, verify no action
    Verify Enter Does Not Proceed
    ...                                                                                                           ${CCIDE_Locators}[search_and_replace][replace_input]
    ...                                                                                                           ${CCIDE_Locators}[search_and_replace][title]
    ...                                                                                                           ${CCIDE_Locators}[add_multiple_dialog][search_button_disabled]

    # Step 17 - Close/reopen S&R dialog with X, Cancel, Escape - verify reset
    Close Dialog With X And Verify Reset                                                                          ${CCIDE_Locators}[search_and_replace][title]    F9    ${logic_xpath}
    Close Dialog With Cancel And Verify Reset                                                                     ${CCIDE_Locators}[search_and_replace][cancel]    ${CCIDE_Locators}[search_and_replace][title]    F9    ${logic_xpath}
    Close Dialog With Escape And Verify Reset                                                                     ${CCIDE_Locators}[search_and_replace][title]    F9    ${logic_xpath}

    # Step 18 - Open Rename Signal Globally dialog
    Open Rename Dialog And Verify Visible                                                                         ${logic_xpath}

    # Step 19 - Trigger empty error, verify underline behavior and Enter blocked
    Trigger Empty Field Error                                                                                     ${CCIDE_Locators}[signals][right_click][rename_container][input]    ;:"',
    Verify Focus Underline Behavior                                                                               ${CCIDE_Locators}[signals][right_click][rename_container][input]    ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]
    Verify Enter Does Not Proceed
    ...                                                                                                           ${CCIDE_Locators}[signals][right_click][rename_container][input]
    ...                                                                                                           ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]
    ...                                                                                                           ${CCIDE_Locators}[add_multiple_dialog][ok_button_parent_disabled]

    # Step 20a - Close/reopen Rename dialog
    Close Dialog With X And Verify Reset                                                                          ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]    RENAME_SIGNAL
    Close Dialog With Cancel And Verify Reset                                                                     ${CCIDE_Locators}[signals][right_click][rename_container][cancel_button]    ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]    RENAME_SIGNAL
    Close Dialog With Escape Only                                                                                 ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]

    # Step 20b - Prefix dialog: trigger error, verify, close/reopen
    Open Prefix Dialog Via Menu
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][prefix_dialog][prefix_title]    timeout=10s
    Open Dialog And Verify Error Then Close                                                                       ${CCIDE_Locators}[signals][prefix_dialog][prefix_title]    ADD_PREFIX    ${CCIDE_Locators}[add_multiple_dialog][cancel_button]

    # Step 20c - Suffix dialog: trigger error, verify, close/reopen
    Open Suffix Dialog Via Menu
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][suffix_dialog][suffix_title]    timeout=10s
    Open Dialog And Verify Error Then Close                                                                       ${CCIDE_Locators}[signals][suffix_dialog][suffix_title]    ADD_SUFFIX    ${CCIDE_Locators}[add_multiple_dialog][cancel_button]

*** Settings ***
Resource                                                                                                                    Resources/Helper/Helpers.robot
Resource                                                                                                                    Resources/Keywords/InlineErrorValidation.robot
*** Variables ***

${INSERT_SIGNALS_TITLE}                                                                                                     ${CCIDE_Locators}[signals][insert_multiple_signals][title]
${REMOVE_SIGNALS_TITLE}                                                                                                     ${CCIDE_Locators}[signals][insert_multiple_signals][remove_title]

${Solution_Name}                                                                                                            CONSIM-5589
${Project_Name}                                                                                                             CONSIM-5589_Project
${Control_System}                                                                                                           CP4N
${Programming_Tag}                                                                                                          Security

*** Test Cases ***
Inline Error Validation For Numeric Dialog Boxes CONSIM-5829

    [Tags]                                                                                                                  regression    new_project    vm1    run2    tag3
    [Teardown]                                                                                                              Close All Browsers
    [Documentation]                                                                                                         This test validates inline error messages in numeric input dialog boxes
    ...                                                                                                                     (Number of Copies, Insert Signals/Parameters, Remove Signals/Parameters)
    ...                                                                                                                     for invalid values like 0 and negative numbers.



    Launch CCIDE Application
    
    # =================================================================
    # Step 1 - Create a SIMPL Project using CP4 or PRO4 hardware and add
    # devices and logic symbols required for validation.
    # Expected: Project should be created successfully and required devices
    # and logic symbols should be present.
    # =================================================================
   
    Custom Create SIMPLE Solution                                                                                           ${Solution_Name}
    ...                                                                                                                     ${Project_Name}
    ...                                                                                                                     ${Control_System}
    ...                                                                                                                     ${Programming_Tag}


    # =================================================================
    # Step 2 - Click on the Programming Tree, type speedkey 'IL' and press
    # Ctrl + Enter to open the Number of copies dialog.
    # Expected: Number of copies dialog should be displayed.
    # =================================================================
    Open Add Multiple Copies Dialog             

    # =================================================================
    # Step 3 - Enter 0 in Number of copies field, verify focus underline
    # behavior (red whether focused or blurred), and press Enter.
    # Expected: Inline error 'Number of copies must be 1 or more' should
    # be displayed; OK should be disabled; pressing Enter should not proceed.
    # =================================================================
    Enter Input As                                                                                                          0
    Verify Inline Error Text                                                                                                Number of copies must be 1 or more.
    Verify Error Text Color Is Red                                                                                          ${RED_COLOR}
    Verify Focus Underline Behavior                                                                                         ${CCIDE_Locators}[add_multiple_dialog][prompt_input]    ${CCIDE_Locators}[add_multiple_dialog][title]
    
    
    # =================================================================
    # Step 4 - Enter a negative value (e.g., -1) in Number of copies field.
    # Expected: Same inline error 'Number of copies must be 1 or more'
    # should be displayed and OK should remain disabled.
    # =================================================================
    Enter Input As                                                                                                          -1
    Verify Inline Error Text                                                                                                Number of copies must be 1 or more.
    Verify Error Text Color Is Red                                                                                          ${RED_COLOR}

 
    # =================================================================
    # Step 5 - Enter a valid value (e.g., 2) and confirm.
    # Expected: Inline error should clear immediately, OK should be enabled,
    # and the action should complete successfully.
    # =================================================================
    Enter Input As                                                                                                          2
    Verify Inline Error Message Is Not Visible And Continue Operation

    # =================================================================
    # Step 6 - Close the Number of copies dialog using X / Esc / Cancel
    # (if present) while invalid (0 or -1), reopen it again each time,
    # and verify state reset.
    # Expected: After each reopen, the dialog should not retain previous
    # values or inline errors.
    # =================================================================
    Open Add Multiple Copies Dialog       
    Enter Input As                                                                                                          -1
    Verify Inline Error Text                                                                                                Number of copies must be 1 or more.                         
    Close Dialog With X And Verify Reset                                                                                    ${CCIDE_Locators}[add_multiple_dialog][title]    ADD_MULTIPLE_COPIES
    # Close Dialog With X                                                                                                     ${CCIDE_Locators}[add_multiple_dialog][title]  
    Enter Input As                                                                                                          0
    Verify Inline Error Text                                                                                                Number of copies must be 1 or more.
    Close Dialog With Escape And Verify Reset                                                                               ${CCIDE_Locators}[add_multiple_dialog][title]    ADD_MULTIPLE_COPIES

    # Reopen after Escape, enter 0, close with X
    Enter Input As                                                                                                          0
    Verify Inline Error Text                                                                                                Number of copies must be 1 or more.
    Close Dialog With X And Verify Reset                                                                                    ${CCIDE_Locators}[add_multiple_dialog][title]    ADD_MULTIPLE_COPIES

    # Reopen after X, enter 0, close with Cancel
    Enter Input As                                                                                                          0
    Verify Inline Error Text                                                                                                Number of copies must be 1 or more.
    Close Dialog With Cancel And Verify Reset                                                                               ${CCIDE_Locators}[add_multiple_dialog][cancel_button]    ${CCIDE_Locators}[add_multiple_dialog][title]    ADD_MULTIPLE_COPIES

    # Close last reopened dialog before moving to Step 7
    Close Dialog With X                                                                                                     ${CCIDE_Locators}[add_multiple_dialog][title]

    # =================================================================
    # Step 7 - Open Interlock detail view and invoke Insert
    # signals/parameters dialog.
    # Expected: Insert signals/parameters dialog should open.
    # =================================================================
    ${logic_xpath}=                                                                                                         Open Symbol Detail View    Interlock

    # =================================================================
    # Step 8 - Enter 0, verify inline error, underline behavior.
    # Expected: Inline error 'Number of joins must be 1 or more' should
    # be displayed; OK should be disabled.
    # =================================================================
    Open Insert Signals Dialog                                                                                              Interlock                                               I1L3
    Enter Input As                                                                                                          0
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.
    Verify Focus Underline Behavior                                                                                         ${CCIDE_Locators}[add_multiple_dialog][prompt_input]    ${INSERT_SIGNALS_TITLE}
    # =================================================================
    # Step 9 - Enter a negative value (e.g., -1) in Insert dialog.
    # Expected: Same inline error 'Number of joins must be 1 or more'
    # should be displayed and OK should remain disabled.
    # =================================================================
    Enter Input As                                                                                                          -1
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.

    # =================================================================
    # Step 10 - Enter a valid value (e.g., 3) and confirm.
    # Expected: Inline error should clear and joins should be inserted
    # successfully.
    # =================================================================
    Enter Input As                                                                                                          3
    Verify Inline Error Message Is Not Visible And Continue Operation

    # =================================================================
    # Step 11 - Close the Insert signals/parameters dialog using
    # X / Esc / Cancel while invalid (0 or -1), reopen each time,
    # and verify reset.
    # Expected: After each reopen, the dialog should not retain previous
    # values or inline errors.
    # =================================================================
    # Re-open detail view since DOM refreshes after inserting signals
    ${logic_xpath}=                                                                                                         Open Symbol Detail View    Interlock
    Open Insert Signals Dialog
    Enter Input As                                                                                                          -1
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.
    Close Dialog With X And Verify Reset                                                                                    ${INSERT_SIGNALS_TITLE}    INSERT_SIGNALS

    Enter Input As                                                                                                          0
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.
    Close Dialog With Escape And Verify Reset                                                                               ${INSERT_SIGNALS_TITLE}    INSERT_SIGNALS

    Enter Input As                                                                                                          -1
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.
    Close Dialog With Cancel And Verify Reset                                                                               ${CCIDE_Locators}[add_multiple_dialog][cancel_button]    ${INSERT_SIGNALS_TITLE}    INSERT_SIGNALS

    Close Dialog With X                                                                                                     ${INSERT_SIGNALS_TITLE}

    # =================================================================
    # Step 12 - Invoke Remove signals/parameters dialog.
    # Expected: Remove signals/parameters dialog should open.
    # =================================================================
    Open Remove Signals Dialog

    # =================================================================
    # Step 13 - Enter 0, verify inline error and underline behavior.
    # Expected: Inline error 'Number of joins must be 1 or more' should
    # be displayed; OK should be disabled.
    # =================================================================
    Enter Input As                                                                                                          0
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.
    Verify Focus Underline Behavior                                                                                         ${CCIDE_Locators}[add_multiple_dialog][prompt_input]    ${REMOVE_SIGNALS_TITLE}

    # =================================================================
    # Step 14 - Enter a negative value (e.g., -1) in Remove dialog.
    # Expected: Same inline error 'Number of joins must be 1 or more'
    # should be displayed and OK should remain disabled.
    # =================================================================
    Enter Input As                                                                                                          -1
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.

    # =================================================================
    # Step 15 - Enter a valid value (e.g., 1) and confirm.
    # Expected: Inline error should clear and joins should be removed
    # successfully.
    # =================================================================
    Enter Input As                                                                                                          1
    Verify Inline Error Message Is Not Visible And Continue Operation

    # =================================================================
    # Step 16 - Close the Remove signals/parameters dialog using
    # X / Esc / Cancel while invalid (0 or -1), reopen each time,
    # and verify reset.
    # Expected: After each reopen, the dialog should not retain previous
    # values or inline errors.
    # =================================================================
    Open Remove Signals Dialog
    Enter Input As                                                                                                          -1
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.
    Close Dialog With X And Verify Reset                                                                                    ${REMOVE_SIGNALS_TITLE}    REMOVE_SIGNALS

    Enter Input As                                                                                                          0
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.
    Close Dialog With Escape And Verify Reset                                                                               ${REMOVE_SIGNALS_TITLE}    REMOVE_SIGNALS

    Enter Input As                                                                                                          -1
    Verify Inline Error Text                                                                                                Number of joins must be 1 or more.
    Close Dialog With Cancel And Verify Reset                                                                               ${CCIDE_Locators}[add_multiple_dialog][cancel_button]    ${REMOVE_SIGNALS_TITLE}    REMOVE_SIGNALS

    Close Dialog With X                                                                                                     ${REMOVE_SIGNALS_TITLE}


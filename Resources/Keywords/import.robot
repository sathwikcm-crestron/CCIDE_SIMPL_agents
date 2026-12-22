*** Settings ***
Library                                                                                      Resources/Utils/import_cleanup.py


*** Keywords ***
Remove Imported Solution Folders
    [Documentation]    Deletes earlier imports of ``archive_names`` so Construct names the next import exactly after the archive.
    [Arguments]    @{archive_names}
    ${removed}=    Remove Imported Solution Folders From Disk    @{archive_names}
    RETURN    ${removed}

Prepare Import Test
    [Documentation]    Stops any leftover Construct so its folders are not locked, then removes earlier imports of ``archive_names``.
    [Arguments]    @{archive_names}
    Stop CCIDE Host Process    save_before_close=False
    Remove Imported Solution Folders    @{archive_names}

Clean Up After Import Test
    [Documentation]    Closes Construct, then removes this test's imports when it passed; a failed run keeps them for debugging.
    [Arguments]    @{archive_names}
    Close All Browsers
    Run Keyword If Test Passed    Remove Imported Solution Folders    @{archive_names}


Import Legacy SIMPL Solution Zip File
    [Arguments]                                                                              ${file_path}    ${wait_for_project}=${True}
    
    Run Keyword And Ignore Error    Switch To Latest Browser Window
    ${eula_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible
    ...    xpath:${CCIDE_Locators}[solution_create][end_user_license]
    IF    ${eula_visible}
        Scroll and Accept EULA
    END
    
    Open Existing Solution With Native Explorer                                              ${file_path}    wait_for_project=${wait_for_project}


Wait For Import SMW Progress To Complete
    [Documentation]                                                                         Waits for the Import SMW dialog to render, then polls until it closes automatically.
    ${import_progress_shown}=                                                                Run Keyword And Return Status
    ...                                                                                      Wait Until Element Is Visible    ${CCIDE_Locators}[import_smw_progress_dialog][title]    timeout=5s
    IF    ${import_progress_shown}
        FOR    ${idx}    IN RANGE    120
            ${import_progress_gone}=                                                          Run Keyword And Return Status
            ...                                                                               Element Should Not Be Visible    ${CCIDE_Locators}[import_smw_progress_dialog][title]
            IF    ${import_progress_gone}
                BREAK
            END
            ${import_progress_percent}=                                                       Run Keyword And Return Status
            ...                                                                               Element Should Be Visible    ${CCIDE_Locators}[import_smw_progress_dialog][progress_percent_100]
            Log                                                                                Import SMW progress at 100%: ${import_progress_percent}    console=yes
            Sleep                                                                             10s
        END
        Element Should Not Be Visible                                                        ${CCIDE_Locators}[import_smw_progress_dialog][title]
    END



Open Existing Solution With Native Explorer 

    [Arguments]                                                                              ${file_path}    ${wait_for_project}=${True}
    
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_create][open_existing_solution]
    ...                                                                                      timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_create][open_existing_solution]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[open_existing_solution_dialog][title] 
    ...                                                                                      timeout=10s
    
    SeleniumLibrary.Input Text                                                               ${CCIDE_Locators}[open_existing_solution_dialog][solution_name_path]        ${file_path}
    Sleep                                                                                    0.2s
    
    Click Element                                                                            ${CCIDE_Locators}[open_existing_solution_dialog][open_btn]
    Sleep                                                                                    3s
    
    IF    ${wait_for_project}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
        ...                                                                                  timeout=20s
    END

Open Existing Solution Using ToolBar Menu

    [Arguments]                                                                              ${file_path}    ${wait_for_project}=${True}
    
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[tool_bar][tool_bar_open_button]
    ...                                                                                      timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_open_button]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[open_existing_solution_dialog][title_1]
    ...                                                                                      timeout=10s
    ...                                                                                      timeout=10s
    
    SeleniumLibrary.Input Text                                                               ${CCIDE_Locators}[open_existing_solution_dialog][solution_name_path]        ${file_path}
    Sleep                                                                                    0.2s
    
    Click Element                                                                            ${CCIDE_Locators}[open_existing_solution_dialog][open_btn]
    Sleep                                                                                    5s
    
    IF    ${wait_for_project}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
        ...                                                                                  timeout=20s
    END

Import Legacy SIMPL Solution Zip File Expecting Import Error

    [Documentation]                                                                         Drives the Open Existing Solution / Legacy SIMPL archive picker for an archive
    ...                                                                                      that CCIDE is expected to reject (password-protected, OOTBF control system, below
    ...                                                                                      minimum database version, etc.), then waits for the resulting "Error" dialog
    ...                                                                                      instead of a successfully opened solution.
    [Arguments]                                                                              ${file_path}

    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_create][open_existing_solution]
    ...                                                                                      timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_create][open_existing_solution]
    Sleep                                                                                    3s

    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[open_existing_solution_dialog][title]
    ...                                                                                      timeout=10s

    SeleniumLibrary.Input Text                                                               ${CCIDE_Locators}[open_existing_solution_dialog][solution_name_path]        ${file_path}
    Sleep                                                                                    0.2s

    Click Element                                                                            ${CCIDE_Locators}[open_existing_solution_dialog][open_btn]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[import_error_dialog][title]    timeout=15s


Verify Import Error Message Contains

    [Arguments]                                                                              ${expected_text}
    ${actual_message}=                                                                       SeleniumLibrary.Get Text    ${CCIDE_Locators}[import_error_dialog][message]
    Should Contain                                                                            ${actual_message}    ${expected_text}


Dismiss Import Error Dialog

    Click Element                                                                            ${CCIDE_Locators}[import_error_dialog][ok_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[import_error_dialog][title]    timeout=10s


Verify Construct Is At Start Page

    [Documentation]                                                                         Confirms Construct is back on the clean Start Page (no solution open) after a rejected import.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_create][open_existing_solution]    timeout=10s

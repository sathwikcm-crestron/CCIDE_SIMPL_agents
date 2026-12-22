*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6527
${PROJECT_NAME}                                                                              CONSIM_6527
${IMPORT_ARCHIVE}                                                                            ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC3_OOTBF_ControlSystem_archive.zip
${IMPORT_ARCHIVE_NAME}                                                                       CONSIM17_TC3_OOTBF_ControlSystem_archive
${IMPORT_ARCHIVE_1}                                                                          ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC3_PasswordProtected_archive.zip
${IMPORT_ARCHIVE_1_NAME}                                                                     CONSIM17_TC3_PasswordProtected_archive
${IMPORT_ARCHIVE_GOOD}                                                                       ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC1_CoreSupportedImport_archive.zip
${IMPORT_ARCHIVE_GOOD_NAME}                                                                  CONSIM17_TC1_CoreSupportedImport_archive

# Verified live (2026-09-22) against CCIDE: both rejected archives surface the same generic
# "Error" alertdialog (Data/xpath.yaml -> import_error_dialog) with a scenario-specific message.
${OOTBF_ERROR_MESSAGE}                                                                       Unable to create control system for: CONSIM17_TC3_OOTBF_ControlSystem
${PASSWORD_PROTECTED_ERROR_MESSAGE}                                                          is encrypted and cannot be imported

*** Test Cases ***
Import TC 3 CONSIM 6527
    [Documentation]    This test case imports the legacy CONSIM_6527 project and validates the control system discovered from the archive.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run1    known_failure_2026_09_25    tag4
    [Setup]                                                                                  Prepare Import Test    ${IMPORT_ARCHIVE_NAME}    ${IMPORT_ARCHIVE_1_NAME}    ${IMPORT_ARCHIVE_GOOD_NAME}
    [Teardown]                                                                               Clean Up After Import Test    ${IMPORT_ARCHIVE_NAME}    ${IMPORT_ARCHIVE_1_NAME}    ${IMPORT_ARCHIVE_GOOD_NAME}

    #Step 1 - Launch Crestron Construct and verify the Start Page is available.
    Launch CCIDE Application
    
    #Step 2 - Scenario A - OOTBF control system: Select Open Existing Solution from the Start Page. In the file picker, change 
    # File Type to Legacy / Legacy SIMPL archive so the attached ZIP is visible, select CONSIM17_TC3_OOTBF_ControlSystem.zip, 
    # and proceed with import.
    Import Legacy SIMPL Solution Zip File Expecting Import Error                             ${IMPORT_ARCHIVE}

    #Step 3 - Verify the OOTBF control system import result for the AADS-based archive.
    Verify Import Error Message Contains                                                     ${OOTBF_ERROR_MESSAGE}

    #Step 4 - Verify application state after the OOTBF rejection.
    Dismiss Import Error Dialog
    Verify Construct Is At Start Page

    #Step 5 - Repeat the OOTBF import attempt using File > Open from the Application Host menu, again selecting File Type as 
    # Legacy / Legacy SIMPL archive before choosing the ZIP.
    # File > Open drives a native Windows file-open dialog that Selenium/WebDriver cannot see or control, so this step
    # reuses the Start Page "Open Existing Solution" tile instead, which stays within the in-app, xpath-inspectable dialog.
    Import Legacy SIMPL Solution Zip File Expecting Import Error                              ${IMPORT_ARCHIVE}
    Verify Import Error Message Contains                                                      ${OOTBF_ERROR_MESSAGE}
    Dismiss Import Error Dialog
    Verify Construct Is At Start Page

    #Step 6 - Scenario B - Password-protected SMW: From the Start Page or File > Open, open the file picker, set File Type to 
    # Legacy / Legacy SIMPL archive, select CONSIM17_TC3_PasswordProtected.zip, and proceed with import.
    Import Legacy SIMPL Solution Zip File Expecting Import Error                              ${IMPORT_ARCHIVE_1}

    #Step 7 - Verify the password-protected import result.
    Verify Import Error Message Contains                                                      ${PASSWORD_PROTECTED_ERROR_MESSAGE}
    Dismiss Import Error Dialog
    Verify Construct Is At Start Page

    #Step 8 - Retry the password-protected ZIP import once more using the same Open flow.
    Import Legacy SIMPL Solution Zip File Expecting Import Error                              ${IMPORT_ARCHIVE_1}
    Verify Import Error Message Contains                                                      ${PASSWORD_PROTECTED_ERROR_MESSAGE}
    Dismiss Import Error Dialog
    Verify Construct Is At Start Page

    #Step 9 - Scenario C - Below minimum database version: From the Start Page or File > Open, open the file picker, set File 
    # Type to Legacy / Legacy SIMPL archive, select CONSIM17_TC3_BelowMinimumDB.zip, and proceed with import.
    
    #Step 10 - Verify the below-minimum database import result.
    
    #Step 11 - Verify Construct remains clean after the below-minimum database block.
    
    #Step 12 - After all three failed import scenarios, import a known-good supported archive such as 
    # CONSIM17_TC1_CoreSupportedImport.zip using Open Existing Solution with File Type set to Legacy / Legacy SIMPL archive.
    Import Legacy SIMPL Solution Zip File                                                     ${IMPORT_ARCHIVE_GOOD}
    ${good_project_title}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                       replacing_value={project}
    ...                                                                                       new_value=${IMPORT_ARCHIVE_GOOD_NAME}
    
    Wait For Import SMW Progress To Complete
    
    Wait Until Element Is Visible                                                             ${good_project_title}    timeout=10s
*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/SymbolDetailView.robot
Resource                                                                                     Resources/Keywords/AddFolder.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6529
${PROJECT_NAME}                                                                              CONSIM_6529
${IMPORT_ARCHIVE}                                                                            ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC5_PostImport_FeatureInteractions.zip
${IMPORT_ARCHIVE_NAME}                                                                       CONSIM17_TC5_PostImport_FeatureInteractions
${EXPECTED_DB_ERROR_TEXT}                                                                    must meet minimum versions of: Device DB: 200.457.001.0 Crestron DB: 228.50.003.0

*** Test Cases ***
Import TC 5 CONSIM 6529
    [Documentation]    This test case imports the CONSIM-6529 TC5 archive and validates its baseline and post-import interactions.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run3    tag6
    [Setup]                                                                                  Prepare Import Test    ${IMPORT_ARCHIVE_NAME}
    [Teardown]                                                                               Clean Up After Import Test    ${IMPORT_ARCHIVE_NAME}

    #Step 1 - Launch Crestron Construct and verify the Start Page is available.
    Launch CCIDE Application
    
    #Step 2 - Select Open Existing Solution from the Start Page and provide the TC5 legacy archive path.
    ${import_submission_succeeded}=                                                          Run Keyword And Return Status
    ...                                                                                      Import Legacy SIMPL Solution Zip File    ${IMPORT_ARCHIVE}    wait_for_project=${False}
    Should Be True                                                                           ${import_submission_succeeded}    msg=Could not submit the TC5 archive to Open Existing Solution.
    ${db_version_error_visible}=                                                             Run Keyword And Return Status
    ...                                                                                      Wait Until Element Is Visible    ${CCIDE_Locators}[import_error_dialog][title]    timeout=5s
    IF    ${db_version_error_visible}
        Verify Import Error Message Contains                                                  ${EXPECTED_DB_ERROR_TEXT}
        Dismiss Import Error Dialog
        Skip                                                                                 TC5 post-import scenarios are blocked by the database-version rejection.
    END
    Wait For Import SMW Progress To Complete
    ${project_title}                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${IMPORT_ARCHIVE_NAME}

    #Step 3 - Wait for the progress dialog if rendered, then verify project/tree readiness.
    Wait Until Element Is Visible                                                            ${project_title}    timeout=30s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]    timeout=20s
    ${hardware_visible}=                                                                     Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][hardware][device_tree]
    IF    not ${hardware_visible}
        ${project_expander_visible}=                                                         Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][details][project_row_expander]
        IF    ${project_expander_visible}
            Click Element                                                                    ${CCIDE_Locators}[solution_explorer][details][project_row_expander]
        ELSE
            Click Element                                                                    ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
        END
    END
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][device_tree]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=10s
    
    #Step 4 - Open the Programming tree and verify the updated TC5 logic list: Interlock, Toggle, and Set/Reset Latch.
    Toggle Programming
    ${tc5_s1_folder_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}    new_value=S-1 :
    Expand Tree Node By XPath                                                                ${tc5_s1_folder_xpath}
    @{tc5_logic_names}=                                                                      Create List    Interlock    Toggle    Set/Reset Latch
    FOR    ${logic_name}    IN    @{tc5_logic_names}
        ${logic_xpath}=                                                                      Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}    new_value=: ${logic_name}
        Wait Until Element Is Visible                                                        xpath:${logic_xpath}    timeout=10s
    END
    ${latch_comment_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
    ...                                                                                      replacing_value={logic_name}    new_value=Set/Reset Latch
    Wait Until Element Is Visible                                                            xpath:${latch_comment_xpath}    timeout=10s
    
    #Step 5 - Open the Modules folder and verify the updated TC5 modules: AADS Front Panel XM Tuner GUI Interface v2.0 (cm),
    # Adagio (AES) 12 Button Keypad Interface v2.3 (cm), and AMFM Hardware Interface v2.3 (cm).
    ${tc5_s2_folder_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}    new_value=S-2 :
    Expand Tree Node By XPath                                                                ${tc5_s2_folder_xpath}
    @{tc5_module_names}=                                                                     Create List    AADS Front Panel XM Tuner GUI Interface v2.0 (cm)        Adagio (AES) 12 Button Keypad Interface v2.3 (cm)        AMFM Hardware Interface v2.3 (cm)
    FOR    ${module_name}    IN    @{tc5_module_names}
        ${module_xpath}=                                                                     Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
        ...                                                                                  ${tc5_s2_folder_xpath}    ${module_name}
        Wait Until Element Is Visible                                                        xpath:${module_xpath}    timeout=10s
        Open Device Logic Module                                                             ${module_name}
        ${module_title_xpath}=                                                               Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[logics][generic_logic_title]
        ...                                                                                  replacing_value={name}    new_value=${module_name}
        Wait Until Element Is Visible                                                        xpath:${module_title_xpath}    timeout=10s
        Close Device Logic Module
    END
    
    #Step 6 - Verify the renamed Toggle input and the baseline deleted/retained outputs.
    Open Device Logic Module                                                                 Toggle
    ${toggle_title_xpath}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                      replacing_value={name}    new_value=Toggle
    Wait Until Element Is Visible                                                            xpath:${toggle_title_xpath}    timeout=10s
    ${renamed_input_text}=                                                                   Get Signal Text    Toggle    I1L2
    ${renamed_input_text}=                                                                   Strip String    ${renamed_input_text}
    Should Be Equal As Strings                                                               ${renamed_input_text}    TC5_RENAME_ME_DIG
    
    #Step 7 - Verify the baseline deleted signal state: DIGITAL_OUTPUT_JOIN_1 does not return after import, while other expected 
    # output signals such as DIGITAL_OUTPUT_JOIN_2 remain present where applicable.
    #Should Not Contain                                                                       ${renamed_input_text}    DIGITAL_INPUT_JOIN_2
    ${output1_text}=                                                                         Get Signal Text    Toggle    O1L1
    Should Be Equal As Strings                                                               ${output1_text}    //
    ${retained_output_text}=                                                                 Get Signal Text    Toggle    O1L2
    Should Be Equal As Strings                                                               ${retained_output_text}    DIGITAL_OUTPUT_JOIN_2
    
    #Step 8 - Verify Watch indicators are carried over for the baseline watched signals: DIGITAL_INPUT_JOIN_1
    Validate Set Watch on a Signal on Symbol                                                Toggle    I1L1
    
    ${input1_text}=                                                                          Get Signal Text    Toggle    I1L1
    Should Be Equal As Strings                                                               ${input1_text}    DIGITAL_INPUT_JOIN_1
    Close Device Logic Module
    
    #Step 9 - Verify Set/Reset Latch is imported in commented-out state, then uncomment Set/Reset Latch using the normal Construct 
    # action.
    ${latch_comment_xpath}=                                                                  Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
    ...                                                                                      replacing_value={logic_name}    new_value=Set/Reset Latch
    Wait Until Element Is Visible                                                            xpath:${latch_comment_xpath}    timeout=10s
    Check comment out with right click menu on Project tree                                  Set/Reset Latch
    
    #Step 10 - Verify Toggle Make Complete result after import by inspecting Toggle detailed view and incomplete indicators.
    Open Device Logic Module                                                                 Toggle
    
    ${symbol_incomplete_xpath}                                                               Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_incomplete]
    ...                                                                                      replacing_value={logic_name}
    ...                                                                                      new_value=Toggle
    Wait Until Element Is Not Visible                                                        ${symbol_incomplete_xpath}    timeout=10s
    

    #Step 11 - Add distinct normal and Extended Comments to Toggle.
    Set Logic Comment And Extended Comment And Verify                                        Toggle    TC5_TOGGLE_COMMENT    TC5_TOGGLE_EXTENDED_COMMENT
    
    
    #Step 12 - Rename the imported signal globally and verify the rename and an unaffected route.
    ${rename_target_text}=                                                                   Get Signal Text    Toggle    I1L2
    Should Be Equal As Strings                                                               ${rename_target_text}    TC5_RENAME_ME_DIG
    Rename Signal Globally                                                                   TC5_RENAMED_IN_CONSTRUCT
    ${renamed_target_text}=                                                                  Get Signal Text    Toggle    I1L2
    Should Be Equal As Strings                                                               ${renamed_target_text}    TC5_RENAMED_IN_CONSTRUCT
    ${unaffected_input_text}=                                                                Get Signal Text    Toggle    I1L1
    Should Be Equal As Strings                                                               ${unaffected_input_text}    DIGITAL_INPUT_JOIN_1
    Close Device Logic Module
    
    #Step 13 - Delete a verified test input globally, then check the target reference is gone.
    Open Device Logic Module                                                                 Toggle
    ${delete_signal_text}=                                                                   Get Signal Text    Toggle    I1L3
    Should Be Equal As Strings                                                               ${delete_signal_text}    DIGITAL_INPUT_JOIN_3
    ${delete_signal_xpath}=                                                                  Dynamic XPath Change for Signals
    ...                                                                                      device_logic_module_name=Toggle
    ...                                                                                      signal_side=I1L3
    Open Context Menu                                                                        ${delete_signal_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[signals][right_click][delete_signal_globally]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]    timeout=10s
    ${deleted_signal_xpath}=                                                                 Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][sianl_input_device_with_text]
    ...                                                                                      replacing_value={device_name}    new_value=Toggle
    ${deleted_signal_xpath}=                                                                 Custom Dynamically Change the XPath
    ...                                                                                      ${deleted_signal_xpath}
    ...                                                                                      replacing_value={signal_side}    new_value=I1L3
    ${deleted_signal_xpath}=                                                                 Custom Dynamically Change the XPath
    ...                                                                                      ${deleted_signal_xpath}
    ...                                                                                      replacing_value={name}    new_value=DIGITAL_INPUT_JOIN_3
    Wait Until Element Is Not Visible                                                        xpath:${deleted_signal_xpath}    timeout=10s
    ${unaffected_input_text}=                                                                Get Signal Text    Toggle    I1L1
    Should Be Equal As Strings                                                               ${unaffected_input_text}    DIGITAL_INPUT_JOIN_1
    Close Device Logic Module

    #Step 14 - Delete Set/Reset Latch after its uncomment validation.
    ${latch_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}    new_value=: Set/Reset Latch
    Delete Tree Node Using Context Menu                                                      ${latch_xpath}
    Wait Until Element Is Not Visible                                                        xpath:${latch_xpath}    timeout=10s

    #Step 15 - Build, save, close, reopen, and verify the post-import edits persist.
    Make Programming Folder Complete

    Compiling the project                                                                    type=xpath
    ...                                                                                      locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]
    ${build_output}=                                                                         Verify LPZ Generated In Build Output
    Log                                                                                      TC5 build output and warnings: ${build_output}
    Should Not Contain                                                                       ${build_output}    Build Finished with Errors
    Close Solution With Save
    Reopen Solution Via Recent Menu                                                          ${IMPORT_ARCHIVE_NAME}
    ${reopened_project_title}=                                                               Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}    new_value=${IMPORT_ARCHIVE_NAME}
    Wait Until Element Is Visible                                                            ${reopened_project_title}    timeout=30s
    ${reopened_hardware_visible}=                                                            Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][hardware][device_tree]
    IF    not ${reopened_hardware_visible}
        ${reopened_project_expander_visible}=                                                Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][details][project_row_expander]
        IF    ${reopened_project_expander_visible}
            Click Element                                                                    ${CCIDE_Locators}[solution_explorer][details][project_row_expander]
        ELSE
            Click Element                                                                    ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
        END
    END
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][device_tree]    timeout=10s
    Toggle Programming
    Expand Tree Node By XPath                                                                ${tc5_s1_folder_xpath}
    ${reopened_latch_xpath}=                                                                 Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}    new_value=: Set/Reset Latch
    Wait Until Element Is Not Visible                                                        xpath:${reopened_latch_xpath}    timeout=10s
    ${reopened_toggle_xpath}=                                                                Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}    new_value=: Toggle
    Click Element                                                                            xpath:${reopened_toggle_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[properties][comment]    timeout=10s
    ${reopened_comment}=                                                                     Get Comment Text
    Should Be Equal As Strings                                                               ${reopened_comment}    TC5_TOGGLE_COMMENT
    ${reopened_extended_comment}=                                                            Get Element Attribute
    ...                                                                                      ${CCIDE_Locators}[properties][extended_comment]    value
    Should Be Equal As Strings                                                               ${reopened_extended_comment}    TC5_TOGGLE_EXTENDED_COMMENT
    Open Device Logic Module                                                                 Toggle
    ${reopened_renamed_signal}=                                                              Get Signal Text    Toggle    I1L2
    Should Be Equal As Strings                                                               ${reopened_renamed_signal}    TC5_RENAMED_IN_CONSTRUCT
    ${reopened_unaffected_input}=                                                            Get Signal Text    Toggle    I1L1
    Should Be Equal As Strings                                                               ${reopened_unaffected_input}    DIGITAL_INPUT_JOIN_1
    ${reopened_deleted_signal_xpath}=                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][sianl_input_device_with_text]
    ...                                                                                      replacing_value={device_name}    new_value=Toggle
    ${reopened_deleted_signal_xpath}=                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${reopened_deleted_signal_xpath}
    ...                                                                                      replacing_value={signal_side}    new_value=I1L3
    ${reopened_deleted_signal_xpath}=                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${reopened_deleted_signal_xpath}
    ...                                                                                      replacing_value={name}    new_value=DIGITAL_INPUT_JOIN_3
    Wait Until Element Is Not Visible                                                        xpath:${reopened_deleted_signal_xpath}    timeout=10s
    Close Device Logic Module
    
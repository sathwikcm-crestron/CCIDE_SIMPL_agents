*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/AddFolder.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6530
${PROJECT_NAME}                                                                              CONSIM_6530
${CUSTOMER_PROJECT_1}                                                                        ${EXECDIR}/Data/Legacy_simpl_solution_zip/busteniR1.zip
${CUSTOMER_PROJECT_1_NAME}                                                                   busteniR1
${CUSTOMER_PROJECT_2}                                                                        ${EXECDIR}/Data/Legacy_simpl_solution_zip/AV3.zip
${CUSTOMER_PROJECT_2_NAME}                                                                   AV3
${CUSTOMER_PROJECT_3}                                                                        ${EXECDIR}/Data/Legacy_simpl_solution_zip/ExtenderJoins.zip
${CUSTOMER_PROJECT_3_NAME}                                                                   ExtenderJoins
${CUSTOMER_PROJECT_4}                                                                        ${EXECDIR}/Data/Legacy_simpl_solution_zip/Naranjos14-CP3_v1.zip
${CUSTOMER_PROJECT_4_NAME}                                                                   Naranjos14-CP3_v1
${CUSTOMER_PROJECT_5}                                                                        ${EXECDIR}/Data/Legacy_simpl_solution_zip/HARRIS_V3.zip
${CUSTOMER_PROJECT_5_NAME}                                                                   HARRIS_V3
@{CUSTOMER_PROJECT_NAMES}                                                                    ${CUSTOMER_PROJECT_1_NAME}    ${CUSTOMER_PROJECT_2_NAME}    ${CUSTOMER_PROJECT_3_NAME}
...                                                                                          ${CUSTOMER_PROJECT_4_NAME}    ${CUSTOMER_PROJECT_5_NAME}


*** Test Cases ***
Import TC 6 CONSIM 6530
    [Documentation]    Imports five legacy SIMPL Windows customer archives and records import, tree, Unsupported, comment and build evidence for each.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run2    tag1
    [Setup]                                                                                  Prepare Import Test    @{CUSTOMER_PROJECT_NAMES}
    [Teardown]                                                                               Clean Up After Import Test    @{CUSTOMER_PROJECT_NAMES}

    #Step 1 - Launch Crestron Construct and verify the Start Page is available.
    Launch CCIDE Application
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_create][open_existing_solution]    timeout=20s
    @{evidence}=                                                                             Create List
    @{failures}=                                                                             Create List
    @{results}=                                                                              Create List
    ${richest_project}=                                                                      Set Variable    ${EMPTY}
    ${richest_solution}=                                                                     Set Variable    ${EMPTY}
    ${richest_count}=                                                                        Set Variable    ${-1}

    #Step 2 - For Customer Project 1, select Open Existing Solution. In the file picker, change File Type to Legacy / Legacy SIMPL 
    # archive, select the first attached customer ZIP, and import it.
    #Step 3 - Verify Customer Project 1 imported Hardware and Programming trees against available baseline notes/screenshots.
    #Step 4 - For Customer Project 2, repeat the same Legacy SIMPL archive import flow using the second attached customer ZIP.
    #Step 5 - Verify Customer Project 2 Hardware/Programming, representative routes, and Unsupported folder behavior.
    #Step 6 - For Customer Project 3, repeat the same Legacy SIMPL archive import flow using the third attached customer ZIP.
    #Step 7 - Verify Customer Project 3 Hardware/Programming, representative routes, and any extenders, GUI Extenders, or DM hierarchy 
    # if present.
    #Step 8 - For Customer Project 4, repeat the same Legacy SIMPL archive import flow using the fourth attached customer ZIP.
    #Step 9 - Verify Customer Project 4 Hardware/Programming, representative routes, and Unsupported folder behavior.
    #Step 10 - For Customer Project 5, repeat the same Legacy SIMPL archive import flow using the fifth attached customer ZIP.
    #Step 11 - Verify Customer Project 5 Hardware/Programming, representative routes, and any extenders, GUI Extenders, DM hierarchy, 
    # SIMPL+ modules, or unsupported content if present.
    #Step 12 - For all five imported customer projects, verify comments/extended comments on at least one representative item 
    # if present in the baseline.
    #Step 13 - Build/compile each imported customer project and record the result.
    @{customer_projects}=                                                                    Create List
    ...                                                                                      ${CUSTOMER_PROJECT_1}|${CUSTOMER_PROJECT_1_NAME}
    ...                                                                                      ${CUSTOMER_PROJECT_2}|${CUSTOMER_PROJECT_2_NAME}
    ...                                                                                      ${CUSTOMER_PROJECT_3}|${CUSTOMER_PROJECT_3_NAME}
    ...                                                                                      ${CUSTOMER_PROJECT_4}|${CUSTOMER_PROJECT_4_NAME}
    ...                                                                                      ${CUSTOMER_PROJECT_5}|${CUSTOMER_PROJECT_5_NAME}
    FOR    ${entry}    IN    @{customer_projects}
        ${zip_path}    ${archive_name}=                                                      Split String    ${entry}    |    max_split=1
        ${result}=                                                                           Import And Verify Customer Project    ${zip_path}    ${archive_name}
        Append To List                                                                       ${results}    ${result}
        Append To List                                                                       ${evidence}    ${result}[summary]
        IF    not ${result}[ok]
            Append To List                                                                   ${failures}    ${archive_name}: ${result}[problem]
        ELSE IF    ${result}[programming_count] > ${richest_count}
            ${richest_project}=                                                              Set Variable    ${result}[project]
            ${richest_solution}=                                                             Set Variable    ${result}[solution]
            ${richest_count}=                                                                Set Variable    ${result}[programming_count]
        END
    END

    #Step 14 - Save, close, and reopen at least one successfully imported customer project that had the richest coverage, then 
    # recheck Hardware, Programming, and Unsupported folder state.
    IF    $richest_project != ''
        # Each rerun imports as '<archive>-N'; the Quick Links list is newest-first, so take the first matching entry.
        ${recent_xpath}=                                                                     Set Variable    (//div[starts-with(@id,'mru-file-${richest_solution}')])[1]
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[top_level][solution_quick_link_title]    timeout=20s
        Wait Until Element Is Visible                                                        xpath:${recent_xpath}    timeout=10s
        Click Element                                                                        xpath:${recent_xpath}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]    timeout=60s
        ${reopened}=                                                                         Collect Customer Project Tree State    ${richest_project}
        Should Be Equal As Integers                                                          ${reopened}[programming_count]    ${richest_count}
        ...                                                                                  msg=${richest_project} Programming items changed after save/close/reopen.
        Append To List                                                                       ${evidence}    ${richest_project} reopened: ${reopened}[summary]
        Close Solution
    ELSE
        Append To List                                                                       ${failures}    No customer project imported successfully, so save/close/reopen could not run.
    END

    #Step 15 - Record execution evidence for all five projects: ZIP filename, import result, toast/dialog text if any, key 
    # hardware/programming checks, representative route checks, Unsupported folder result, and build result.
    ${evidence_text}=                                                                        Catenate    SEPARATOR=\n    @{evidence}
    Log                                                                                      CONSIM-6530 evidence:\n${evidence_text}    console=yes
    ${imported_count}=                                                                       Evaluate    sum(1 for r in $results if r['ok'])
    ${expected_count}=                                                                       Get Length    ${customer_projects}
    IF    ${imported_count} != ${expected_count}
        Append To List                                                                       ${failures}    Only ${imported_count} of ${expected_count} customer projects imported successfully.
    END
    FOR    ${result}    IN    @{results}
        IF    ${result}[ok] and ${result}[unsupported] and 'unsupported' not in $result['toast'].lower()
            Append To List                                                                   ${failures}    ${result}[project]: has an Unsupported folder but no Unsupported notification was shown (toast: ${result}[toast]).
        END
    END
    Should Be Empty                                                                          ${failures}    msg=Customer project import problems: ${failures}


*** Keywords ***
Import And Verify Customer Project
    [Arguments]                                                                              ${zip_path}    ${archive_name}
    Return To Start Page
    Import Legacy SIMPL Solution Zip File                                                    ${zip_path}    wait_for_project=${False}
    Wait For Import SMW Progress To Complete

    # Unsupported control systems surface an Error alert instead of opening a project.
    ${error_shown}=                                                                          Run Keyword And Return Status
    ...                                                                                      Wait Until Element Is Visible    ${CCIDE_Locators}[import_error_dialog][title]    timeout=5s
    IF    ${error_shown}
        ${error_text}=                                                                       SeleniumLibrary.Get Text    ${CCIDE_Locators}[import_error_dialog][message]
        Click Element                                                                        ${CCIDE_Locators}[import_error_dialog][ok_button]
        &{rejected}=                                                                         Create Dictionary    ok=${False}    project=${archive_name}    solution=${EMPTY}    programming_count=${0}
        ...                                                                                  unsupported=${False}    toast=${error_text}
        ...                                                                                  problem=import rejected: ${error_text}
        ...                                                                                  summary=${archive_name}.zip | import REJECTED | dialog: ${error_text}
        RETURN                                                                               ${rejected}
    END

    # The project is named after the .smw file, which can use spaces where the ZIP uses underscores (HARRIS V3 vs HARRIS_V3).
    ${project_title_xpath}=                                                                  Set Variable
    ...                                                                                      (//div[contains(@class,'summary')]//div[starts-with(translate(@title,' ','_'),'${archive_name}')])[1]
    Wait Until Element Is Visible                                                            xpath:${project_title_xpath}    timeout=60s
    ${project_name}=                                                                         Get Element Attribute    xpath:${project_title_xpath}    title
    ${label_ok}    ${solution_name}=                                                         Run Keyword And Ignore Error
    ...                                                                                      SeleniumLibrary.Get Text    ${CCIDE_Locators}[solution_explorer][solution_exlorer_project_area_name]
    IF    '${label_ok}' != 'PASS' or $solution_name.strip() == ''
        ${solution_name}=                                                                    Set Variable    ${archive_name}
    END
    ${solution_name}=                                                                        Strip String    ${solution_name}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]    timeout=20s
    ${toast_text}=                                                                           Get Visible Toast Text
    Run Keyword And Ignore Error                                                             General Multiple Error Toast Message

    ${state}=                                                                                Collect Customer Project Tree State    ${project_name}
    ${comment_note}=                                                                         Get Representative Comment    ${project_name}
    ${build_result}=                                                                         Build Customer Project    ${project_name}    ${solution_name}
    Close Solution With Save

    ${problem}=                                                                              Set Variable    ${EMPTY}
    IF    ${state}[slot_count] == 0
        ${problem}=                                                                          Set Variable    Hardware tree has no slots.
    ELSE IF    ${state}[programming_count] == 0
        ${problem}=                                                                          Set Variable    Programming tree is empty.
    ELSE IF    '.lpz generated' not in $build_result
        ${problem}=                                                                          Set Variable    Build did not generate an .lpz file (${build_result}).
    END
    ${summary}=                                                                              Catenate    SEPARATOR=${SPACE}|${SPACE}
    ...                                                                                      ${archive_name}.zip    import OK as '${project_name}'    toast: ${toast_text}
    ...                                                                                      ${state}[summary]    comment: ${comment_note}    build: ${build_result}
    ${ok}=                                                                                   Evaluate    $problem == ''
    &{result}=                                                                               Create Dictionary    ok=${ok}    project=${project_name}    solution=${solution_name}
    ...                                                                                      unsupported=${state}[unsupported_present]    toast=${toast_text}
    ...                                                                                      programming_count=${state}[programming_count]    problem=${problem}    summary=${summary}
    RETURN                                                                                   ${result}

Return To Start Page
    ${start_page}=                                                                           Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible    ${CCIDE_Locators}[solution_create][open_existing_solution]
    IF    not ${start_page}
        Close Solution
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_create][open_existing_solution]    timeout=20s
    END

Expand Customer Project Row
    [Arguments]                                                                              ${project_name}
    ${collapsed_xpath}=                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_row_expander_collapsed_by_name]
    ...                                                                                      replacing_value={project_name}    new_value=${project_name}
    ${collapsed}=                                                                            Run Keyword And Return Status    Element Should Be Visible    xpath:${collapsed_xpath}
    IF    ${collapsed}
        Click Element                                                                        xpath:${collapsed_xpath}
    END
    ${details_xpath}=                                                                        Set Variable    //div[@data-rideid='Details ${project_name} SIMPL Program']
    Wait Until Element Is Visible                                                            xpath:(${details_xpath}//div[starts-with(@id,'Hardware:')])[1]    timeout=20s
    RETURN                                                                                   ${details_xpath}

Collect Customer Project Tree State
    [Arguments]                                                                              ${project_name}
    ${details_xpath}=                                                                        Expand Customer Project Row    ${project_name}

    ${hardware_xpath}=                                                                       Set Variable    (${details_xpath}//div[starts-with(@id,'Hardware:')])[1]
    ${hardware_id}=                                                                          Get Element Attribute    xpath:${hardware_xpath}    id
    Expand Tree Node By XPath                                                                ${hardware_xpath}
    ${slot_count}=                                                                           Get Element Count    xpath:${hardware_xpath}/ancestor::li[1]//div[starts-with(@id,'Slot-')]

    ${programming_xpath}=                                                                    Set Variable    (${details_xpath}//div[@data-rideid='Programming'])[1]
    Expand Tree Node By XPath                                                                ${programming_xpath}
    # Top-level entries only: nested folders stay collapsed (unrendered) and their state can differ after reopen.
    ${programming_level}=                                                                    Get Element Attribute    xpath:${programming_xpath}/ancestor::li[1]    aria-level
    ${child_level}=                                                                          Evaluate    int(${programming_level}) + 1
    ${programming_count}=                                                                    Get Element Count
    ...                                                                                      xpath:${programming_xpath}/ancestor::li[1]//li[@aria-level='${child_level}']

    ${unsupported_xpath}=                                                                    Set Variable    (${details_xpath}//div[@id='Unsupported'])[1]
    ${unsupported_present}=                                                                  Run Keyword And Return Status    Element Should Be Visible    xpath:${unsupported_xpath}
    ${unsupported_count}=                                                                    Set Variable    ${0}
    IF    ${unsupported_present}
        Expand Tree Node By XPath                                                            ${unsupported_xpath}
        ${unsupported_count}=                                                                Get Element Count
        ...                                                                                  xpath:${unsupported_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item')]
    END

    ${extender_count}=                                                                       Get Element Count    xpath:${details_xpath}//div[@id='GUI Extenders' or starts-with(@id,'Extenders:')]
    ${dm_count}=                                                                             Get Element Count    xpath:${details_xpath}//div[contains(@id,'DM-') or contains(@id,'DMC-') or contains(@id,'DMB-')]
    ${summary}=                                                                              Set Variable
    ...                                                                                      ${hardware_id} slots=${slot_count}, programming items=${programming_count}, Unsupported=${unsupported_present} (${unsupported_count} items), extender folders=${extender_count}, DM nodes=${dm_count}
    &{state}=                                                                                Create Dictionary    slot_count=${slot_count}    programming_count=${programming_count}
    ...                                                                                      unsupported_present=${unsupported_present}    summary=${summary}
    RETURN                                                                                   ${state}

Get Representative Comment
    [Arguments]                                                                              ${project_name}
    # Commented tree items expose the comment in a titled span; report the first one when the archive has any.
    ${commented_xpath}=                                                                      Set Variable
    ...                                                                                      (//div[@data-rideid='Details ${project_name} SIMPL Program']//div[contains(@class,'project-workspace-item')][.//span[@title and normalize-space(@title)!='' and not(contains(@title,'Incomplete')) and not(contains(@title,'commented out'))]])[1]
    ${has_comment}=                                                                          Run Keyword And Return Status    Element Should Be Visible    xpath:${commented_xpath}
    IF    not ${has_comment}
        RETURN                                                                               none present
    END
    ${item_id}=                                                                              Get Element Attribute    xpath:${commented_xpath}    id
    Click Element                                                                            xpath:${commented_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[properties][comment]    timeout=10s
    ${comment}=                                                                              Get Element Attribute    ${CCIDE_Locators}[properties][comment]    value
    ${extended}=                                                                             Get Element Attribute    ${CCIDE_Locators}[properties][extended_comment]    value
    IF    $comment == ''
        RETURN                                                                               '${item_id}' has a tree title but an empty Comment property
    END
    RETURN                                                                                   '${item_id}' comment='${comment}' extended='${extended}'

Build Customer Project
    [Arguments]                                                                              ${project_name}    ${solution_name}
    ${build_started}=                                                                        Evaluate    time.time()    modules=time
    Compiling the project                                                                    type=xpath
    ...                                                                                      locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[build_output][console_output_id]    timeout=60s
    # Warnings are printed mid-build too, so completion is the console's final line; the timeout is only a hang guard.
    ${output}=                                                                               Wait Until Keyword Succeeds    30 min    5s
    ...                                                                                      Build Console Should Show Completion    ${project_name}
    ${lower}=                                                                                Convert To Lower Case    ${output}
    IF    '.lpz' in $lower
        ${lpz_status}    ${lpz_path}=                                                        Run Keyword And Ignore Error
        ...                                                                                  Wait Until Keyword Succeeds    30s    1s
        ...                                                                                  Find LPZ Written Since    ${build_started}    ${solution_name}
        IF    '${lpz_status}' == 'PASS'
            ${outcome}=                                                                      Set Variable    finished, .lpz generated at ${lpz_path}
        ELSE
            ${outcome}=                                                                      Set Variable    finished, .lpz reported but not found on disk
        END
    ELSE IF    'finished with errors' in $lower or 'fatal' in $lower
        ${outcome}=                                                                          Set Variable    finished with errors
    ELSE IF    'warning' in $lower
        ${outcome}=                                                                          Set Variable    finished with warnings
    ELSE
        ${outcome}=                                                                          Set Variable    finished, no .lpz
    END
    ${last_line}=                                                                            Evaluate    [l for l in $output.splitlines() if l.strip()][-1][:200]
    RETURN                                                                                   ${outcome} (last line: ${last_line})


Build Console Should Show Completion
    [Arguments]                                                                              ${project_name}
    ${output}=                                                                               SeleniumLibrary.Get Text    ${CCIDE_Locators}[build_output][console_output_id]
    ${lower}=                                                                                Convert To Lower Case    ${output}
    ${complete}=                                                                             Evaluate
    ...                                                                                      'build project finished' in $lower or 'build finished with errors' in $lower
    Should Be True                                                                           ${complete}    msg=${project_name}: build still running.
    RETURN                                                                                   ${output}

Get Visible Toast Text
    ${count}=                                                                                Get Element Count    xpath://div[contains(@class,'k-notification-content')]
    IF    ${count} == 0
        RETURN                                                                               none
    END
    @{toasts}=                                                                               Get WebElements    xpath://div[contains(@class,'k-notification-content')]
    @{texts}=                                                                                Create List
    FOR    ${toast}    IN    @{toasts}
        ${text}=                                                                             SeleniumLibrary.Get Text    ${toast}
        Append To List                                                                       ${texts}    ${text}
    END
    ${joined}=                                                                               Catenate    SEPARATOR=;${SPACE}    @{texts}
    RETURN                                                                                   ${joined}
    
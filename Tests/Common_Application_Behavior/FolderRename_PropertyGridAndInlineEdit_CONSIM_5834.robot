*** Settings ***
Resource                                                            Resources/Helper/Helpers.robot
Resource                                                            Resources/Keywords/AddFolder.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                                                         MC4
${SOLUTION_NAME}                                                                                                          CONSIM_5834
${PROJECT_NAME}                                                                                                           CONSIM_5834
${INITIAL_FOLDER_NAME}                                                                                                    Sub1
${PG_RENAME_1}                                                                                                            SUB2
${CTRLR_RENAME_1}                                                                                                         SUB3
${PG_RENAME_2}                                                                                                            SUB4
${CTRLR_SPECIAL_NAME}                                                                                                     Sub-Special
${PG_SPECIAL_NAME}                                                                                                        Prop.Special
${DEFAULT_FOLDER_NAME}                                                                                                    New Subsystem
${STEP11_RENAME}                                                                                                          PinnedRename
${COPIED_BASE}                                                                                                            CopiedBase


*** Test Cases ***

Regression - Subfolder Rename: Property Grid Comment And Inline Edit Rename Flows
    [Tags]                                                                                                                regression    common_application_behavior    vm2    run4    known_failure_2026_09_25    tag6
    [Teardown]                                                                                                            Close All Browsers

    # STEP 1: Launch CCIDE and create solution
    Launch CCIDE Application
    Custom Create SIMPLE Solution                                                                                         sol_name=${SOLUTION_NAME}
    ...                                                                                                                   proj_name=${PROJECT_NAME}
    ...                                                                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                                                                   programming_type=Audio_Distribution

    # STEP 2: Insert Subsystem via Alt+S, name it 'Sub1', press Enter; verify folder created
    Insert Subsystem Via Context Menu
    Type Folder Name In Inline Edit And Commit                                                                            ${INITIAL_FOLDER_NAME}
    Validate Folder Node Exists By Name                                                                                   ${INITIAL_FOLDER_NAME}

    # STEP 3: Click folder 'Sub1'; verify Property Grid is displayed and Comment field is editable
    Verify Property Grid Comment Is Editable                                                                              ${INITIAL_FOLDER_NAME}

    # STEP 4: Enter 'SUB2' in Property Grid Comment field, press Enter; verify name updates and focus returns to folder
    Rename Via Property Grid And Validate                                                                                 ${PG_RENAME_1}

    # STEP 5: Select folder 'SUB2', press Ctrl+R; enter 'SUB3', press Enter; verify rename and focus stays
    Select Folder And Rename Via Ctrl R                                                                                   ${PG_RENAME_1}    ${CTRLR_RENAME_1}

    # STEP 6: Rename folder 'SUB3' via Property Grid Comment to 'SUB4'; verify name updates and focus returns
    Select Folder And Rename Via Property Grid                                                                            ${CTRLR_RENAME_1}    ${PG_RENAME_2}

    # STEP 7: Select folder 'SUB4', press Ctrl+R; enter special characters name; verify rename and focus stays
    Select Folder And Rename Via Ctrl R                                                                                   ${PG_RENAME_2}    ${CTRLR_SPECIAL_NAME}

    # STEP 8: Rename via Property Grid Comment with special characters; verify name updates and focus returns
    Select Folder And Rename Via Property Grid                                                                            ${CTRLR_SPECIAL_NAME}    ${PG_SPECIAL_NAME}

    # STEP 9: Select folder, press Ctrl+R; enter a single space; verify focus stays on folder node
    # Note: space name accepted as-is per spec; we verify focus stays regardless of name outcome
    Rename Folder Via Ctrl R And Verify Focus Stays                                                                       ${PG_SPECIAL_NAME}    ${SPACE}

    # STEP 10: Rename via Property Grid Comment to blank/empty; folder reverts to 'New Subsystem'
    Rename Via Property Grid And Validate                                                                                 ${EMPTY}

    # STEP 11: Collapse/Pin Project Tree so folder is not visible; rename same folder via Property Grid; verify tree does not auto-expand
    Hide Solution Explorer And Rename Via Property Grid                                                                   ${STEP11_RENAME}

    # STEP 12: Copy the folder and paste it on Programming node
    Copy And Paste Folder To Programming                                                                                  ${STEP11_RENAME}    ${COPIED_BASE}

    # STEP 13: Create nested folders under the copied folder up to 5 levels deep
    Build Nested Folder Hierarchy    ${COPIED_BASE}    L1    L2    L3    L4    L5

    # STEP 14: Drag and drop one hierarchy item (L1) out to Programming node
    Drag Folder To Programming Node                                                                                         folder_name=L1    host_name=${COPIED_BASE}
    # Verify L1 exists and is no longer under CopiedBase
    Validate Folder Moved Out Of Host                                                                                      folder_name=L1    host_name=${COPIED_BASE}

    # STEP 15: Copy comment from one folder (CopiedBase) and paste it into another folder (L1)
    ${copied_comment}=                                                                                                      Copy Comment From Folder And Apply To Target    ${COPIED_BASE}    L1

    # STEP 16: Add Extended Comment to a folder and verify the value is accepted in the Property Grid
    Set Extended Comment And Verify                                                                                         ${COPIED_BASE}    This is an extended comment for the folder

    # STEP 17: Run Search and Replace on folder name text
    Search And Replace For Folder Using Context Menu
    ...                                                                                                                     ${COPIED_BASE}
    ...                                                                                                                     ${COPIED_BASE}
    ...                                                                                                                     AfterReplace
    Validate Folder Node Exists By Name                                                                                     AfterReplace

    # STEP 18: Delete the folder that holds the nested hierarchy and verify complete hierarchy is removed.
    # NOTE on tree state here: Step 15 copied CopiedBase's comment onto L1, which renames L1's display
    # name to "CopiedBase" (folder name == comment), so there are momentarily two "CopiedBase" nodes.
    # Step 17's Search & Replace renames one of them to "AfterReplace"; the remaining "CopiedBase" node
    # is the one still holding the L2-L5 hierarchy. Deleting it removes child L2 too (verified by run),
    # and "AfterReplace" is the folder that survives for steps 19-21.
    Delete Folder And Verify Hierarchy Removed                                                                              ${COPIED_BASE}    L2

    # STEP 19: Save the solution, close it, and reopen the same solution
    Close Solution With Save
    Reopen Solution Via Recent Menu                                                                                         ${SOLUTION_NAME}
    # Expand Programming tree if collapsed after reopen
    ${toggle_visible}=                                                                                                      Run Keyword And Return Status
    ...    Wait Until Element Is Visible                                                                                    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=10s
    IF    ${toggle_visible}
        toggle Programming
    END
    # Step 18 deleted CopiedBase (the hierarchy holder). The surviving renamed folder is AfterReplace
    # (former L1, renamed in steps 15 and 17), so verify that folder persists across save/close/reopen.
    Validate Folder Node Exists By Name                                                                                     AfterReplace

    # STEP 20: Attempt to rename restricted nodes (Hardware, Programming) using Ctrl+R Ã¢â‚¬â€ should be blocked
    Verify Rename Is Blocked On Node                                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    # Hardware node inline XPath Ã¢â‚¬â€ no dedicated locator in xpath.yaml, using data-rideid directly
    Verify Rename Is Blocked On Node                                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]

    # STEP 21: Attempt to rename multiple folders at once (multi-select) Ã¢â‚¬â€ should be blocked
    Verify Multi Select Rename Is Blocked                                                                                   AfterReplace

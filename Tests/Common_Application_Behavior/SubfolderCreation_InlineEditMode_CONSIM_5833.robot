*** Settings ***
Resource                                                            Resources/Helper/Helpers.robot
Resource                                                            Resources/Keywords/AddFolder.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                                                         MC4
${SOLUTION_NAME}                                                                                                          CONSIM_5833
${PROJECT_NAME}                                                                                                           CONSIM_5833
${MAX_LENGTH_NAME}                                                                                                        This_is_a_maximum_length_subfolder_name_with_255_characters_limit_test_case_for_CCIDE_SIMPL_automation_framework_designed_to_validate_the_inline_edit_mode_functionality_when_creating_subfolders_with_various_input_methods_including_speedkeys_and_keyboard
${SPEEDKEY_SUB}                                                                                                           SUB
${SPEEDKEY_SUB_WITH_NAME}                                                                                                 SUB:AutoNamedSubfolder
${CUSTOM_FOLDER_NAME}                                                                                                     Sub1
${DEFAULT_FOLDER_NAME}                                                                                                    New Subsystem

@{SPEEDKEY_LOGIC_SYMBOLS}                                                                                                 when    or    not    xsig    counter    timer


*** Test Cases ***

Regression - Subfolder Creation: Inline Edit Mode, Enter Commit, Speedkey Flows, And Cancel Behavior
    [Tags]                                                                                                                  regression    common_application_behavior    vm1    run3    tag4
    [Teardown]                                                                                                              Close All Browsers

    # STEP 1: Launch CCIDE and create solution
    Launch CCIDE Application
    Custom Create SIMPLE Solution                                                                                         sol_name=${SOLUTION_NAME}
    ...                                                                                                                   proj_name=${PROJECT_NAME}
    ...                                                                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                                                                   programming_type=Audio_Distribution


    # STEP 2-3: Open context menu on Programming node and click Insert Subsystem
    Insert Subsystem Via Context Menu

    # STEP 4: Validate inline edit mode is active Ã¢â‚¬â€ retry until CCIDE injects the input box
     
    Validate Inline Edit Is Active And Focused

    # STEP 5: Type custom name and press Enter
    Type Folder Name In Inline Edit And Commit    ${CUSTOM_FOLDER_NAME}

    # STEP 6: Validate folder was created with entered name
    Validate Folder Node Exists By Name    ${CUSTOM_FOLDER_NAME}
  
    # STEP 7: Press Enter without typing any name (default naming)
    # Insert another subsystem - inline edit closed after Step 6 committed "Sub1"
    Create subfolder without entering custom name


    # STEP 8: Insert subfolder using speedkey 'SUB' (without providing a name)
    # Uses existing keyword: clicks Programming node, sends speedkey text + ENTER
    Add the Logic using the speedKey    ${SPEEDKEY_SUB}

    # Verify inline edit mode activated - cursor placed in rename textbox
    Validate Inline Edit Is Active And Focused

    # STEP 9: Type maximum length name and press Enter
    Create Subfolder With Max Length Name


    # STEP 10: Add subfolder via speedkey with provided name 'SUB:AutoNamedSubfolder'
    # CCIDE uppercases speedkey-created folder names
    Create subfolder using speedkey with custom name   ${SPEEDKEY_SUB_WITH_NAME}     AUTONAMEDSUBFOLDER

    # STEP 11: Create subfolder via Alt+S, type name, then click different node before Enter
     Create Subfolder And Commit Via Focus Loss         folder_name=InterruptedFolder       click_away_node=${CUSTOM_FOLDER_NAME}

    # STEP 12: Select 'New Subsystem' folder, press Ctrl+R, type name, press Esc to cancel
    # Expected: name reverts to 'New Subsystem'; focus stays on folder node
     Rename Folder Via Ctrl R And Cancel With Escape   
...    folder_locator=${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
...    temp_name=NewRenamedFolder


    # STEP 13: With focus on Sub1 folder, add logic symbols using speedkeys
    # Expected: all symbols land under the folder, not directly under Programming root
    Add Logic Symbols To Folder Via Speedkeys And Validate Children
    ...    ${CUSTOM_FOLDER_NAME}
    ...    @{SPEEDKEY_LOGIC_SYMBOLS}



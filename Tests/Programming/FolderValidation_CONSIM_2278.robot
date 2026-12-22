*** Settings ***

Resource                                                                                                  Resources/Keywords/FolderValidaton.robot

*** Test Cases ***
Folder validation in programming tree
    [Documentation]                                                                                           This test case describes the key combinations and speed keys 
    ...                                                                                                       used to add subfolders in the programming node.
    
    [Tags]                                                                                                    regression    programming    vm1    programming    run4    tag6

    [Teardown]                                                                                                Close All Browsers

    #Step                                                                                                     1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                             sol_name=CONSIM_2278
    ...                                                                                                       proj_name=CONSIM_2278
    ...                                                                                                       content_type=AV3
    ...                                                                                                       programming_type=Audio_Distribution
    
    #Step 2- Use Alt+S key combination from keyboard after programming node selection
    Helpers.Use Alt+S key combination from keyboard after programming node selection

    #Step 3- Use speed key after programming node selection using speed key sub
    Use speed key after programming node selection using speed key sub

    #Step 4-                                                                                                  Use speed key after logic symbol selection using speed key sub
    Use speed key after logic symbol selection using speed key sub

    #Step 5- Use Alt+S key combination from keyboard after folder selection
    Use Alt+S key combination from keyboard after folder selection

    #Step 6- Use Alt+S key combination from keyboard to add multiple subfolders after folder selection
    #Step 7- Use speed key after logic symbol selection in multiple levels using speed key sub
    Use Alt+S key combination from keyboard to add multiple subfolders after folder selection
    
    # Use speed key after logic symbol selection in multiple levels using speed key sub

    # Sleep                                                                                                   30s

    #Check EULA File Exists in the system
    Check EULA File Exists

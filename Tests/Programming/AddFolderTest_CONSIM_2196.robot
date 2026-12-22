*** Settings ***
Resource                                                                                                    Resources/Keywords/AddFolder.robot





*** Variables ***

@{DEVICE_NAMES}                                                                                             TSW-1070
...                                                                                                         XPanel
...                                                                                                         C2N-AMP-6x100 (Cresnet)

${CONTROL_SYSTEM}                                                                                           AV3
${SOLUTION_NAME}                                                                                            CONSIM_3984
${PROJECT_NAME}                                                                                             CONSIM_3984


*** Test Cases ***

Add Folder Validations
    [Documentation]                                                                                         Perform following validations for Add Folder using Alt + S
    [Tags]                                                                                                  regression    programming    vm2    run4    tag6
    [Teardown]                                                                                              Close All Browsers

    #Step 1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                           sol_name=${SOLUTION_NAME}
    ...                                                                                                     proj_name=${PROJECT_NAME}
    ...                                                                                                     content_type=${CONTROL_SYSTEM}
    ...                                                                                                     programming_type=Audio_Distribution

    # Step 2 - Click to expand the Programming Tree
    toggle Programming

    # Step 3 - Select any existing subfolder in the Programming Tree
    Select any existing subfolder in the Programming Tree

    # Step 4 - Add multiple folder parallel to each other using Alt + S
    Add multiple folder parallel to each other using Alt + S

    # Step 5 - Add folder within folder (nesting folders) till level 10
    Add folder within folder (nesting folders) till level 10                                                    ${level}

    # Step 6 - Type in Speedkey text box to provide desired symbol inside different levels of folder
    Type in Speedkey text box to provide desired symbol inside different levels of folder

    # Step 7 - Press Enter to add desired symbol into current subfolder in Programming Tree
    Press Enter to add desired symbol into current subfolder in Programming Tree

    # Step 8 - Create a new solution with SIMPL project
    Close Solution

    Custom Create SIMPLE Solution                                                                           sol_name=newaddfold
    ...                                                                                                     proj_name=newaddfold
    ...                                                                                                     content_type=AV3
    ...                                                                                                     programming_type=Audio_Distribution

    # Create a new solution with SIMPL project

    # Step 9 - Add TSW-1070, Xpanel, Cresnet device
    Add Devices    @{DEVICE_NAMES}

    # Step 10 - Check signal edit for blank signal with single click of mouse
    

    # Click Element                                                                                         xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming] 
    Check signal edit for blank signal with single click of mouse Device

    # Step 11 - Check signal edit for signal having existing name with single click of mouse
    Check signal edit for signal having existing name with single click of mouse Device

    # Step 12 - Check signal edit with single click on digital join
    Check signal edit with single click on digital join Device

    # Step 13 - Check signal edit with single click on analog join
    Check signal edit with single click on analog join Device

    # Step 14 - Check signal edit with single click on serial join
    Check signal edit with single click on serial join Device

    # Step 15 - Check signal edit with single click on ambigious join
    Check signal edit with single click on ambigious join

    # Step 16 - check signal edit on first signal
    check signal edit on first signal
    
    # Step 17 - check signal edit on last signal
    check signal edit on last signal

    # Step 18 - check signal edit after expanding device symbol
    check signal edit after expanding device symbol

    # Step 19 - check keyboard navigation till last element of device
    check keyboard navigation till last element of device

    #Check EULA File Exists in the system
    Check EULA File Exists                

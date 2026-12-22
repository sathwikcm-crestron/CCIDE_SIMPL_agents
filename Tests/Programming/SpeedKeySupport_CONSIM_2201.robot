*** Settings ***
Resource                                                                                                    Resources/Keywords/SpeedKeySuppport.robot

*** Test Cases ***

Speedkey support
    [Documentation]                                                                                             Compilation is carried out without saving project from hamburger menu.
    ...                                                                                                         Compilation is carried out from hamburger menu by clicking on rebuild project.
    ...                                                                                                         Compilation is carried out from hamburger menu after clean up by clicking on build project.
    ...                                                                                                         Compilation is carried out from hamburger menu after clean up by clicking on re-build project.
        
    [Tags]                                                                                                      regression    programming    vm1    run4    tag3
    [Teardown]                                                                                                  Close All Browsers
    
    #Step 1 - Create a new solution and Simpl project 
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                               sol_name=SpeedkeySupport
    ...                                                                                                         proj_name=SpeedkeySupport
    ...                                                                                                         content_type=AV3
    ...                                                                                                         programming_type=Audio_Distribution

    #Step 2 - Add a logic symbol
   Wait Until Element Is Visible                                                                               xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                                         timeout=5s
    
    Click Element                                                                                               xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    Add the Logic using the speedKey                                                                            MI

    #Step 3 - Check user can add comment to logic symbol using a speedkey.
    Check user can add comment to logic symbol using a speedkey                                                 comment=;:

    # Check user can add comment to logic symbol using a speedkey                                                 comment=\t\n\r\\

    Check user can add comment to logic symbol using a speedkey                                                 comment=AB123@
    #Step 4 - Check user can add comment to folder using a speedkey.
    Check user can add comment to folder using a speedkey                                                       comment=COMMENT2



    #Step 5 - Check Adding a comment via a speedkey will work when adding a single instance
    Check Adding a comment via a speedkey will work when adding a single instance                               comment=COMMENT3

    #Step 6 - Check Adding a comment via a speedkey will work when adding multiple instances of a symbol
    Check Adding a comment via a speedkey will work when adding multiple instances of a symbol                  comment=COMMENT4                                                                                      input=3

    #Check EULA File Exists in the system
    Check EULA File Exists


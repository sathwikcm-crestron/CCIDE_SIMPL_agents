*** Settings ***
Resource                                                                                                              Resources/Keywords/CompilationLogic.robot


*** Variables ***


${CONTROL_SYSTEM}                                                                                                     AV3
${SOLUTION_NAME}                                                                                                      CONSIM_2285
${PROJECT_NAME}                                                                                                       CONSIM_2285

*** Test Cases ***

Compilation validation with hamburger menu
    [Documentation]                                                                                                   Compilation is carried out without saving project from hamburger menu.
    ...                                                                                                               Compilation is carried out from hamburger menu by clicking on rebuild project.
    ...                                                                                                               Compilation is carried out from hamburger menu after clean up by clicking on build project.
    ...                                                                                                               Compilation is carried out from hamburger menu after clean up by clicking on re-build project.
        
    [Tags]                                                                                                            regression    compile    vm1    run2    tag6
    [Teardown]                                                                                                        Close All Browsers

     #Step 1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                                     sol_name=${SOLUTION_NAME}
    ...                                                                                                               proj_name=${PROJECT_NAME}
    ...                                                                                                               content_type=${CONTROL_SYSTEM}
    ...                                                                                                               programming_type=Audio_Distribution
    
    #Step 2- Without saving project click on build project from Program menu
    Without saving project click on build project from Program menu

    #Step 3- Compile the project by clicking on rebuild project option from hamburger menu
    Compile the project by clicking on rebuild project option from hamburger menu

    #Step 4- clean the project and start compilation by clicking on build project option from hamburger menu
    clean the project and start compilation by clicking on build project option from hamburger menu

    #Step 5- clean the project and start compilation by clicking on rebuild project option from hamburger menu
    clean the project and start compilation by clicking on rebuild project option from hamburger menu

    #Check EULA File Exists in the system
    Check EULA File Exists

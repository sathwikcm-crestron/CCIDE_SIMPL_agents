*** Settings ***
Resource                                                                                                 Resources/Helper/Helpers.robot

*** Variables ***
${CONTROL_SYSTEM}                                                                                        AV3
${SOLUTION_NAME}                                                                                         CONSIM_2204
${PROJECT_NAME}                                                                                          CONSIM_2204

*** Test Cases ***

Dragging generic devices

    [Documentation]                                                                                      Compilation is carried out without saving project from hamburger menu.
    ...                                                                                                  Compilation is carried out from hamburger menu by clicking on rebuild project.
    ...                                                                                                  Compilation is carried out from hamburger menu after clean up by clicking on build project.
    ...                                                                                                  Compilation is carried out from hamburger menu after clean up by clicking on re-build project.
        
    [Tags]                                                                                               regression    panes    vm1    panes    run4    tag3
    [Teardown]                                                                                           Close All Browsers
    
    #Step 1 - Create a new solution and Simpl project 
    Launch CCIDE Application
 
    Custom Create SIMPLE Solution                                                                        sol_name=${SOLUTION_NAME}
    ...                                                                                                  proj_name=${PROJECT_NAME}
    ...                                                                                                  content_type=${CONTROL_SYSTEM}
    ...                                                                                                  programming_type=Audio_Distribution

    #Step 2 - Check adding devices with dragging device from Devices pane.
    Check adding devices with dragging device fron Devices pane
    #Step 3 - Check adding devices with dragging device from Devices pan when all slots are full.
    Check adding devices with dragging device fron Devices pan when all slots are full

    #Step 4 - repeat same step multiple times
    Check adding devices with dragging device fron Devices pane

    Check adding devices with dragging device fron Devices pane

    #Step 5 - do multiple restart of construct

    #Check EULA File Exists in the system
    Check EULA File Exists

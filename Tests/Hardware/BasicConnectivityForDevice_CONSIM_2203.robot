*** Settings ***
Resource                                                                                             Resources/Helper/Helpers.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                                     AV3
${SOLUTION_NAME}                                                                                      CONSIM_2203
${PROJECT_NAME}                                                                                       CONSIM_2203

*** Test Cases ***

Basic connectivity validations for devices
    [Documentation]                                                                                      Compilation is carried out without saving project from hamburger menu.
    ...                                                                                                  Compilation is carried out from hamburger menu by clicking on rebuild project.
    ...                                                                                                  Compilation is carried out from hamburger menu after clean up by clicking on build project.
    ...                                                                                                  Compilation is carried out from hamburger menu after clean up by clicking on re-build project.
        
    [Tags]                                                                                               regression    hardware    vm1    hardware    run4    tag6
    [Teardown]                                                                                           Close All Browsers
    
    #Step 1 - Create a new solution and Simpl project 
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                        sol_name=${SOLUTION_NAME}
    ...                                                                                                  proj_name=${PROJECT_NAME}
    ...                                                                                                  content_type=${CONTROL_SYSTEM}
    ...                                                                                                  programming_type=Audio_Distribution
    
    #Step 2 - Check adding devices with double click
    Check adding devices with double click
    
    Search Device                                                                                        TSW-1060
    ${SOURCE_ELEMENT_ID}=    Set Variable                                                                //*[contains(text(), 'TSW-1060')]
    ${TARGET_ELEMENT_ID}=    Set Variable                                                                //*[@id='Slot-05: C2I-AV3ENET-1']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                                10s
    Capture Page Screenshot
    Sleep                                                                                                1s               
    
    #Step 3 - Check adding devices with double click when all slots are full.
    Check adding devices with double click when all slots are full

    #Step 4 - Check adding devices with dragging device fron Devices pane.
    Check adding devices with dragging device fron Devices pane Basic

    #Step 5 - Check adding devices with dragging device fron Devices pan when all slots are full.
    Check adding devices with dragging device fron Devices pan when all slots are full Basic

    #Check EULA File Exists in the system
    Check EULA File Exists

*** Settings ***
Resource                                                                                                   Resources/Keywords/CompilationLogic.robot
Resource                                                                                                   Resources/Keywords/HamburgerManu.robot




*** Variables ***


${CONTROL_SYSTEM}                                                                                                         AV3
${SOLUTION_NAME}                                                                                                          CONSIM_2206
${PROJECT_NAME}                                                                                                           CONSIM_2206



*** Test Cases ***

Runtime valiation of logic symbols

    [Documentation]

     [Tags]                                                                                                               regression    compile    vm1    run1    tag4

    [Teardown]                                                                                                            Close All Browsers
    #Step 1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                                         sol_name=${SOLUTION_NAME}
    ...                                                                                                                   proj_name=${PROJECT_NAME}
    ...                                                                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                                                                   programming_type=Audio_Distribution
    
    #Step 2 - Add Logic Symbols , interlock, analog init, xsig, multiple serial send and toggle with device xpanel
    Add the Logic using the speedKey                                                                           @{LOGIC_LIST_HAMBERGER_MENU}

    Add Device                                                                                                 TSW-1070    0
    
    Check All Logics Are Present                                                                                          @{logic_name_list}

    # Step 3 -                                                                                                            Add signal names in all logic and device
    Sleep                                                                                                                 10s
    Add signal names in all logic and device

    # Step 4 - Check 5 logic symbol program compilation with build context menu
    Check 5 logic symbol program compilation with build context menu                                                    project_name=runtime
    
    #Check EULA File Exists in the system
    Check EULA File Exists

*** Settings ***
Resource                                                                                           Resources/Keywords/SpeedKey.robot


*** Variables ***
@{SPPED_KEY_LIST}                                                                                  IL 
...                                                                                                OR
...                                                                                                MI
...                                                                                                TOGGLE 

${CONTROL_SYSTEM}                                                                                  AV3
${SOLUTION_NAME}                                                                                   CONSIM_2280
${PROJECT_NAME}                                                                                    CONSIM_2280


*** Test Cases ***
Speed Key Validation
    [Documentation]

    [Tags]                                                                                         regression    panes    vm1    run4    tag6

    [Teardown]                                                                                     Close All Browsers
      #Step                                                                                          1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution

    #Step 2 - Enter speed key value after programming node selection
    Enter speed key value after programming node selection
    
    #Step 3 - Enter speed key value after logic selection
    Enter speed key value after logic selection
    
    #Step 4 - Enter speed key value after subfolder selection
    Enter speed key value after subfolder selection
    
    #Step 5 - Enter invalid speed key value after folder selection
    Enter invalid speed key value after folder selection
    
    #Step 6 - Enter speed key value followed by ctrl+enter key combination to enter a numerical value
    Enter speed key value followed by ctrl+enter key combination to enter a numerical value        ${PROJECT_NAME}
    
    #Enhancement step to add logics using speed key
    FOR                                                                                            ${key_name}        IN        @{SPPED_KEY_LIST}
        Add the Logic using the speedKey using projectwise                                         ${key_name}        ${PROJECT_NAME}
    END

    #Check EULA File Exists in the system
    Check EULA File Exists

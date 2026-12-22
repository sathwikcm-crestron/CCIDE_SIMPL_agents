*** Settings ***
Resource                                                           Resources/Keywords/SymbolExpansion.robot


*** Test Cases ***
Symbol Expansion Validation1
    [Documentation]

    [Tags]                                                             regression    programming    vm2    run4    tag5

    [Teardown]                                                         Close All Browsers

    #Step                                                              1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                      sol_name=CONSIM_2288
    ...                                                                proj_name=CONSIM_2288
    ...                                                                content_type=AV3
    ...                                                                programming_type=Audio_Distribution
    #Step 2 -                                                          Add Logic Symbols
    Add Logic Symbols
    
    #Step 3 - Expand Outputs With Params Category
    Expand Outputs With Params Category
    
    #Step 4 - Expand Inputs With OutPuts Category 
    Expand Inputs With OutPuts Category
    
    #Step 5 - Expand Inputs With Params Category
    Expand Inputs With Params Category
    
    #Step 6 - Expand Outputs with First List Of Inputs Category
    Expand Outputs with First List Of Inputs Category
    
    #Step 7 - Expand Outputs with Two Parameters Category
    Expand Outputs with Two Parameters Category
    
    #Check EULA File Exists in the system
    Check EULA File Exists

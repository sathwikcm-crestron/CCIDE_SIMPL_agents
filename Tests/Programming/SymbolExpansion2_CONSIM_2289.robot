*** Settings ***
Resource                                                                 Resources/Keywords/SymbolExpansion.robot


*** Test Cases ***
Symbol Expansion Validation2
    [Documentation]

    [Tags]                                                                   regression    programming    vm2    run2    tag6

    [Teardown]                                                               Close All Browsers
    #Step                                                                    1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                            sol_name=expsol2
    ...                                                                      proj_name=expproj2
    ...                                                                      content_type=AV3
    ...                                                                      programming_type=Audio_Distribution
    #Step 2-                                                                 Add Logic Symbols2
    Add Logic Symbols2
    
    #Step 3- Expand All With Any Category
    Expand All With Any Category

    #Step 4- Expand P with I XOR O Categor
    Expand P with I XOR O Category

    #Step 5- Expand Parameters with Total Inputs and Outputs Category
    # Expand Parameters with Total Inputs and Outputs Category
     
    #Check EULA File Exists in the system
    Check EULA File Exists

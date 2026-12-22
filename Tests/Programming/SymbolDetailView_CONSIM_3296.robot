*** Settings ***
Resource                                                                Resources/Keywords/SymbolDetailView.robot
# Resource                                                              Resources/Keywords/FolderValidaton.robot

*** Test Cases ***
Symbol detail view of a logic symbol Validation
    [Documentation]                                                         This test case describes the key combinations and speed keys 
    ...                                                                     used to add subfolders in the programming node.
    
    [Tags]                                                                  regression    programming    vm2    run1    tag4

    [Teardown]                                                              Close All Browsers

    #Step                                                                   1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                           sol_name=symboldetail
    ...                                                                     proj_name=symboldetail
    ...                                                                     content_type=MC4
    ...                                                                     programming_type=Audio_Distribution

    Add Logics and Check when Logic is Double Clicked on Programming

    # Check Symbols in Canvas after pin and unpin

    # Check 7 symbols are managing order when tile vertical is applied
    
    #Check EULA File Exists in the system
    Check EULA File Exists

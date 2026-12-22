*** Settings ***
Resource                                                                                                   Resources/Keywords/IncompleteSignal.robot




*** Variables ***



*** Test Cases ***

Incomplete Symbol Validation

    [Documentation]

    [Tags]                                                                                                     regression    programming    vm2    run1    tag3

    [Teardown]                                                                                                 Close All Browsers

    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                              sol_name=incompsol
    ...                                                                                                        proj_name=incompsol
    ...                                                                                                        content_type=AV3
    ...                                                                                                        programming_type=Audio_Distribution

    # Sleep                                                                                                    120s

    Drag and drop a logic symbol to a programming node under solution explorer

    Drag and drop a logic symbol to a programming node under solution explorer and DOuble Click Element        name=Memory Interlock 

    Drag and drop a logic symbol to a subfolder under programming node in solution explorer                    text=Toggle                  name=Toggle

    Drag and drop a logic symbol to a subfolder and Create All Required Signal Names                           Toggle

    Remove signal names already created on logic symbol                                                        logic_name=Toggle             signal_side=I1L3

    #Check EULA File Exists in the system
    Check EULA File Exists

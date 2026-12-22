*** Settings ***
Resource                                                                            Resources/Keywords/MultipleSelection.robot


*** Test Cases ***

Multiple selections of joins/signals validations
    [Documentation]

    [Tags]                                                                              regression    programming    vm1    run3    tag5

    [Teardown]                                                                          Close All Browsers

    #Step                                                                               1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                       sol_name=mulsol
    ...                                                                                 proj_name=mulroj
    ...                                                                                 content_type=AV3
    ...                                                                                 programming_type=Audio_Distribution
    #Step 2- Add a device Symbol

    # Click Element                                                                     mru-file-mulsol
    Add a device Symbol


    #Step - Do Expansion with Alt + at last signal on TSW-1070
    Do Expansion with Alt + at last signal on TSW-1070
    #Step 3- Go to any signal in symbol , press control and press down or up arrow
    Go to any signal in symbol, press control and press down or up arrow

    #Step 4- Go to any signal in symbol , press shift and press down or up arrow
    Go to any signal in symbol, press shift and press down or up arrow

    #Step 5- Go to any signal in symbol , press ctrl A
    Go to any signal in symbol , press ctrl A

    #Check EULA File Exists in the system
    Check EULA File Exists

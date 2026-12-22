*** Settings ***
Resource                                                                                                   Resources/Keywords/HamburgerManu.robot





*** Variables ***
@{LOGIC_LIST_HAMBERGER}                                                    IL    INIT    MSEND    xsig    toggle    abuf

${hamburger_project_name}                                                                                  CONSIM_2198

${CONTROL_SYSTEM}                                                                                          AV3
${SOLUTION_NAME}                                                                                           CONSIM_2198
${PROJECT_NAME}                                                                                            CONSIM_2198

*** Test Cases ***

Hamberger Menu
    [Documentation]                                                                                            Compilation is carried out without saving project from hamburger menu.
    ...                                                                                                        Compilation is carried out from hamburger menu by clicking on rebuild project.
    ...                                                                                                        Compilation is carried out from hamburger menu after clean up by clicking on build project.
    ...                                                                                                        Compilation is carried out from hamburger menu after clean up by clicking on re-build project.
        
    [Tags]                                                                                                     regression    application_operation    vm2    run2    tag3
    [Teardown]                                                                                                 Close All Browsers
    
    #Step 1 - Create a new solution and Simpl project 
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                                      programming_type=Audio_Distribution
    


    # Step 2 - Go to hamburger menu and click on show on disc
    Go to Project menu and click on show on disc

    #Step 3 - click on build in hamburger menu
    Click On Build in Hamburger Menu

    #Step 4 - click on rebuild in hamburger menu
    Click On Rebuild in Hamburger

    #Step 5 - click on remove project
    Click On Remove Project

    #Step 6 - Create a new solution with SIMPL project, UI project
    Click Element                                                                                              xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible
    ...                                                                                                        locator=xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]
    ...                                                                                                        timeout=2s
    Click Element
    ...                                                                                                        xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]

    Create A SIMPL Solution From Tool Bar                                                                      sol_name=CONSIM_2198_2
    ...                                                                                                        proj_name=CONSIM_2198_2
    ...                                                                                                        content_type=AV3
    ...                                                                                                        programming_type=Audio_Distribution

    

   Wait Until Element Is Visible                                                                              xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]
    ...                                                                                                        timeout=4s

    Click Element                                                                                              xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]

    Sleep                                                                                                      4s

    Click Element                                                                                              xpath:${CCIDE_Locators}[solution_explorer][hamburger][add_new_project]

    Input Text                                                                                                 xpath:${CCIDE_Locators}[solution_create][project_name]
    ...                                                                                                        text=newUi

    Sleep                                                                                                      10s

    Click Element                                                                                              xpath:${CCIDE_Locators}[solution_create][create]

    Wait Until Element Is Visible
    ...                                                                                                        xpath:${CCIDE_Locators}[solution_explorer][details][UI_Project_title]
    ...                                                                                                        timeout=10s
    

    #Step 7 - Add logic interlock, analog init, multiple serial send and xig and device TSW-1070
    Add the Logic using the speedKey                                                                           @{LOGIC_LIST_HAMBERGER}
    
    Add Device                                                                                                 TSW-1070    0
    
    Check All Logics Are Present                                                                               @{LOGIC_NAME_HAMBERGER_MENU}

    #Step 8 - Edit existing digtal , analog and serial signals build , check output of modified signals

    # ${status}=                                                                                                 Run Keyword And Return Status
    # ...                                                                                                        Element Should Be Visible
    # ...                                                                                                        //div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]//parent::div//parent::li[@aria-expanded='true']
    # IF                                                                                                         ${status}==True
    #     Click Element                                                                                              xpath://div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]
    # END
    Select Device

    # ${status}=                                                                                                 Run Keyword And Return Status
    # ...                                                                                                        Element Should Be Visible
    # ...                                                                                                        //div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]//parent::div//parent::li[@aria-expanded='true']
    # IF                                                                                                         ${status}==False
    #     Click Element                                                                                              xpath://div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]
    # END

    Add Signal Name to Device                                                                                  signal_type=Digital
    ...                                                                                                        signal_side=Signal:1:Input
    ...                                                                                                        device_name=TSW-1070
    ...                                                                                                        signal_name=ON

    SeleniumLibrary.Press Keys                                                                                                 ${None}         ENTER

    Sleep                                                                                                      4s

    Signal Edit Color                                                                                          original_color=rgba(219, 26, 26, 0.98)


    #Step 9 - create few more signals in existing program and compile it.
    Add Signal Name to Device                                                                                  signal_type=Digital
    ...                                                                                                        signal_side=Signal:2:Input
    ...                                                                                                        device_name=TSW-1070
    ...                                                                                                        signal_name=OFF

    SeleniumLibrary.Press Keys                                                                                                 ${None}                                                                                                                         ENTER
    Sleep                                                                                                      4s

    Signal Edit Color                                                                                          original_color=rgba(219, 26, 26, 0.98)



    Compiling the project
    ...                                                                                                        type=xpath
    ...                                                                                                        locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    # Check Console Output Finished                                                                            compilation_project_name=${hamburger_project_name}
    #Step 10 - Check at runtime with device.
    #Step 11 - check at runtime with simpl debugger

    #Check EULA File Exists in the system
    Check EULA File Exists

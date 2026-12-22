*** Settings ***
Resource                                                            Resources/Keywords/ToolbarMenu.robot





*** Variables ***


@{MODULE_NAMES}                                                       12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                   12-button Numeric Keypad v1.1 (cm)
...                                                                   1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                   50 Button Sequencer v2 (cm)
...                                                                   AAS Hardware Interface For Four Zones v1.3 (cm)

${CONTROL_SYSTEM}                                                                                                         AV3
${SOLUTION_NAME}                                                                                                          CONSIM_2199
${PROJECT_NAME}                                                                                                           CONSIM_2199

*** Test Cases ***

Toolbar Menu
    [Documentation]                                                                                                     Compilation is carried out without saving project from hamburger menu.
    ...                                                                                                                 Compilation is carried out from hamburger menu by clicking on rebuild project.
    ...                                                                                                                 Compilation is carried out from hamburger menu after clean up by clicking on build project.
    ...                                                                                                                 Compilation is carried out from hamburger menu after clean up by clicking on re-build project.
        
     [Tags]                                                                                                              regression    application_toolbar    vm2    run4    tag5
    [Teardown]                                                                                                          Close All Browsers
    
    #Step 1 - Create a new solution and Simpl project 
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                                         sol_name=${SOLUTION_NAME}
    ...                                                                                                                   proj_name=${PROJECT_NAME}
    ...                                                                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                                                                   programming_type=Audio_Distribution
    
    #Step 2 - add some logic and device, do basic programming click on save in toolbar menu.
    Add Some Logic and Device

    Perform Some Programmig

    Click On Save in ToolBar Menu

    # #Step 3 - Add another simpl program in construct , do basic programming and click save all in Toolbar menu
    Add Another Simpl Program In Construct

    Reset View Layout
    
    Add Some Logic and Device

    Perform Some Programmig

    Click On Save in ToolBar Menu



    # #Step 4 - Add another simpl program using open in toolbar
    Add Another Simpl Program Using Open in Toolbar
    # #Step 5 - Click on clean in toolbar
    Click On Clean in Toolbar
    # #Step 6 - Click on close in toolbar
    Click Element                                                                                                       xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible
    ...                                                                                                                 locator=xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    ...                                                                                                                 timeout=4s
     Click Element
    ...                                                                                                                 xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]

    # #Step 7 - Create a new solution with SIMPL project

    Sleep                                                                                                               10s
    Custom Create SIMPLE Solution                                                                                       sol_name=toolbarmenu3
    ...                                                                                                                 proj_name=toolbarmenu3
    ...                                                                                                                 content_type=AV3
    ...                                                                                                                 programming_type=Audio_Distribution

    # #Step 8 - Add few modules in simpl program by dragging
    Add Modules                                  @{MODULE_NAMES}
    
    # #Step 9 - Check signal edit after docking and undocking symbol detail view
    

    # #Step 10 - Check signal edit when multiple pane are open in symbol detail view
    Check signal edit when multiple pane are open in symbol detail view

    

    #Step 11 - Check signal edit when symbol is opened with maximized view
    Check Signal Edit When Symbol Is Opened With Maximized view
    

    # #Step 12 - Check signal edit after doing context switching from ui project
    Close Solution




    #Step 13 - Check signal edit after multiple restart of construct

    #Step 14 - Check signal edit when multiple monitors are open

    #Step 15 - Check signal edit in different screen layout

    #Check EULA File Exists in the system
    Check EULA File Exists

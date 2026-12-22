*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot
Library                                                                                           Resources/Utils/file_utils.py
Library                                                                                           OperatingSystem


*** Variables ***

@{LOGIC_LIST}                                                                                     Analog Initialize 
...                                                                                               Interlock
...                                                                                               Serial I/O
...                                                                                               Toggle

@{DEVICE_NAMES}                                                                                   TSW-1070
...                                                                                               HZ2-KPCN
...                                                                                               CLX-1DIM8

@{MODULE_NAMES}                                                                                   AccuWater R116 (cm)
...                                                                                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)            

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  hambergerrem
${PROJECT_NAME}                                                                                   hambergerrem

*** Test Cases ***
Hamburger Menu Removal

    [Tags]                                                                                        regression    programming    vm2    run1    tag2


    [Teardown]                                                                                    Close All Browsers

    #Remove any leftover solution folder from a previous run so project creation
    #does not silently fail due to a duplicate-name validation error.
    #${solution_path}=                                                                              Catenate    SEPARATOR=\    %{USERPROFILE}    Documents    Solutions    ${SOLUTION_NAME}
    #Run Keyword And Ignore Error                                                                   Remove Directory    ${solution_path}    recursive=True

    Launch CCIDE Application

    #Step 1 - Verify hamburger menu after simpl program creation
    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    ${result}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]                                                                                                        
    IF                                                                                            ${result}==True
        Log                                                                                       Hamberger is Visible
    END
    ${count}=        Get Element Count                                                            xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]
    Should Be Equal As Integers                                                                   ${count}    1   
    
    #Step 2 - Select simpl program name in solution explorer by left click
    ${harware_btn}                                                                                Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
        ...                                                                                       replacing_value={control_system-name}
        ...                                                                                       new_value=${CONTROL_SYSTEM}
    
    Wait Until Element Is Visible                                                                 xpath:${harware_btn}        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        timeout=10s
    
    #Step 3 - Verify hamburger menu after UI program creation
    Custom Add UI Project                                                                         sol_name=hambergerui
    ${result}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]                                                                                                        
    IF                                                                                            ${result}==True
        Log                                                                                       Hamberger is Visible
    END
    ${count}=        Get Element Count                                                            xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]
    Should Be Equal As Integers                                                                   ${count}    1   
    
    #Step 4 - Select UI project name in solution explorer by left click
    Click Element                                                                                 xpath://div[@title='hambergerui']
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[component_property][ui_project_contract]        timeout=10s
    
    #Step 5 - Verify hamburger menu after zrc program creation
    Custom Add ZRC Project                                                                        sol_name=hamberger_zrc
    ${result}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]                                                                                                        
    IF                                                                                            ${result}==True
        Log                                                                                       Hamberger is Visible
    END
    ${count}=        Get Element Count                                                            xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]
    Should Be Equal As Integers                                                                   ${count}    1   

    #Step 6 - Select ZRC project name in solution explorer by left click
    Click Element                                                                                 xpath://div[@title='hamberger_zrc']
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[component_property][zrc_project_contract]        timeout=10s
    
    #Step 7 - Press right click on the ZRC project name
    #Step 8 - When user presses right click on four corners/top/bottom borders of ZRC project name
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][ZRC_Project_title]       timeout=10s
    Open Context Menu                                                                             locator=xpath:${CCIDE_Locators}[solution_explorer][details][ZRC_Project_title]

    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_widget]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_asset]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][resolution_setting]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][project_properties]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][show_on_disk]        timeout=10s
    
    #Step 9 - Hover over each item after right click on ZRC project name
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]  
    Menu Highlighted Background Color                                                             element=se-add-page
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_widget]  
    Menu Highlighted Background Color                                                             element=se-add-widget
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_asset]  
    Menu Highlighted Background Color                                                             element=se-add-asset
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][resolution_setting]  
    Menu Highlighted Background Color                                                             element=se-show-resolution-dialog
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][project_properties]  
    Menu Highlighted Background Color                                                             element=se-project-properties-dialog
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]  
    Menu Highlighted Background Color                                                             element=se-remove-project
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Menu Highlighted Background Color                                                             element=se-build-project
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]
    Menu Highlighted Background Color                                                             element=se-rebuild-project
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]
    Menu Highlighted Background Color                                                             element=se-clean-project
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][show_on_disk]
    Menu Highlighted Background Color                                                             element=se-show-on-disk
    
    #Step 10 - Click on add project menu item.
    Click Element                                                                                 xpath://div[@title='hambergerui']
    Sleep                                                                                         3s
    Custom Add Page to Project                                                                    page_name=ham_page        project=${CCIDE_Locators}[solution_explorer][details][UI_Project_title]
    
    #Step 11 - Click on add widget menu item.
    Sleep                                                                                         3s
    Custom Add Widget to Project                                                                  widget_name=ham_widget        project=hambergerui
    
    #Step 12 - Right click on project name arrow image
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[component_property][ui_project_contract] 
    IF                                                                                            ${status}==True
        Open Context Menu                                                                         locator=xpath:${CCIDE_Locators}[component_property][ui_project_contract]
    
    END
    
    Element Should Not Be Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]
    
    #Step 13 - Right click on simpl project name
    #Step 14 - When user presses right click on four corners/top/bottom borders of simpl project name
    Scroll Element Into View                                                                      xpath:${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Click Element                                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Open Context Menu                                                                             locator=xpath:${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title] 
    
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]        timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][show_on_disk]        timeout=10s
    
    #Step 15 - Hover over each item after right click on simpl project name
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]  
    Menu Highlighted Background Color                                                             element=se-remove-project
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Menu Highlighted Background Color                                                             element=se-build-project
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]
    Menu Highlighted Background Color                                                             element=se-rebuild-project
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]
    Menu Highlighted Background Color                                                             element=se-clean-project
    Mouse Over                                                                                    xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][show_on_disk]
    Menu Highlighted Background Color                                                             element=se-show-on-disk
    
    #Step 16 - Click on show on disk menu item
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][show_on_disk]        timeout=10s
    Click Element                                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][show_on_disk]

    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
            ${file_path}    Catenate                                                              /Users/%{USER}/Documents/Crestron/Solutions/${SOLUTION_NAME}/${PROJECT_NAME}/${PROJECT_NAME}.cspp
    ELSE
            ${file_path}=        Catenate                                                         SEPARATOR=\         %{USERPROFILE}        \\Documents\\Solutions\\${SOLUTION_NAME}\\${PROJECT_NAME}\\${PROJECT_NAME}.cspp

    END

    ${exists}                                           File Exists                                     file_path=${file_path}
    IF                                                  ${exists}==False
        Log Screenshot and Fail                             ${file_path} does not exist in the system
    END
    
    Log                                                 ${exists}                                                                                                                                console=yes
    Sleep                                               2s
    
    #Step 17 - Click on remove project menu item
    Click Element                                                                                 xpath://div[@title='hamberger_zrc']
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][ZRC_Project_title]       timeout=10s
    Open Context Menu                                                                             locator=xpath:${CCIDE_Locators}[solution_explorer][details][ZRC_Project_title]
    
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]        timeout=10s
    Click Element                                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]
    
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][title]        timeout=10s
    Click Element                                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][remove_button]
    
    #Step 18 - Click on build/rebuild project menu items each time  
    compile the project without any Warnings

    #Check EULA File Exists in the system
    Check EULA File Exists

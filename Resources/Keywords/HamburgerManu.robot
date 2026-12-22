*** Settings ***
Resource                                            Resources/Helper/Helpers.robot

Library                                             Resources/Utils/file_utils.py



*** Variables ***
${Project_menu_sol_name}                            CONSIM_2198
${project_menu_project_name}                        CONSIM_2198
# ${file_path}=                                     C:/Users/darshan.manjunatha/Documents/${project_menu_project_name}/${project_menu_project_name}/${project_menu_project_name}.cspp

@{LOGIC_LIST_HAMBERGER_MENU}                        IL    INIT    MSEND    xsig    toggle    abuf

@{LOGIC_NAME_HAMBERGER_MENU}                        Interlock
...                                                 Analog Initialize
...                                                 Multiple Serial Send
...                                                 Intersystem Communications




*** Keywords ***

Go to Project menu and click on show on disc
    Open Context Menu                                   locator=xpath:${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Wait Until Element Is Visible
    ...                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][hamburger_menu_unorderd_list]
    ...                                                 timeout=3s
     Click Element
    ...                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][show_on_disk]

    Sleep                                               4s

    # ${absolute_path}=                                 Normalize Path                                                                                                                           ${file_path}

    # Log                                               ${file_path}                                                                                                                             console=yes

    # log                                               ${absolute_path}                                                                                                                         console=yes

    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
            ${file_path}    Catenate                             /Users/%{USER}/Documents/Crestron/Solutions/${project_menu_project_name}/${project_menu_project_name}/${project_menu_project_name}.cspp
    ELSE
            ${file_path}=                                       Catenate             SEPARATOR=\                   %{USERPROFILE}        \\Documents\\Solutions\\${project_menu_project_name}\\${project_menu_project_name}\\${project_menu_project_name}.cspp

    END

    ${exists}                                           File Exists                                     file_path=${file_path}

  
    IF                                                  ${exists}==False
        Log Screenshot and Fail                             ${file_path} does not exist in the system
    END
    
    Log                                                 ${exists}                                                                                                                                console=yes
    Sleep                                               2s

    
Click On Build in Hamburger Menu
    [Documentation]

    Compiling the project
    ...                                                 type=xpath
    ...                                                 locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Check Console Output Finished                       compilation_project_name=${project_menu_project_name}



Click On Rebuild in Hamburger
    [Documentation]

    Compiling the project
    ...                                                 type=xpath
    ...                                                 locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]
    Check Console Output Finished                       compilation_project_name=${project_menu_project_name}

Click On Remove Project
    [Documentation]
    
    Compiling the project
    ...                                                 type=xpath
    ...                                                 locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]
    Wait Until Element Is Visible
    ...                                                 xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][alert_dialog]
    ...                                                 timeout=4s
    
     Wait Until Element Is Visible
    ...                                                 xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][title]
    ...                                                 timeout=4s

    Sleep                                               4s

     Wait Until Element Is Visible
    ...                                                 xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][remove_button]
    ...                                                 timeout=4s

     Wait Until Element Is Visible
    ...                                                 xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][remove_button]

    Click Element                                       xpath:${CCIDE_Locators}[solution_explorer][details][remove_project][remove_button]

    Sleep                                               5s

    Element Should Not Be Visible                       locator=${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]


    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
       ${file_path}=                           Catenate    /Users/%{USER}/Documents/Crestron/Solutions/${project_menu_project_name}/${project_menu_project_name}/${project_menu_project_name}.cspp
    ELSE
        ${file_path}=                          Catenate                     SEPARATOR=\                   %{USERPROFILE}        \\Documents\\Solutions\\${project_menu_project_name}\\${project_menu_project_name}\\${project_menu_project_name}.cspp

    END


    ${exists}                                           File Exists                                                                                                                              file_path=${file_path}
    IF                                                  ${exists}==False
        Log Screenshot and Fail                             ${file_path} does not exist in the system
    END
    
    Log                                                 ${exists}                                                                                                                                console=yes
    Sleep                                               2s















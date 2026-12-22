*** Settings ***
Resource                                                                                                     ../Keywords/ApplicationLaunchSelenium.robot


*** Variables ***



*** Keywords ***

Open Solution From MRU
    [Documentation]    Reopens a named solution from the Most Recently Used list.
    [Arguments]    ${solution_name}
    ${mru_xpath}=    Custom Dynamically Change the XPath
    ...              ${CCIDE_Locators}[top_level][open_recent_solution_name]
    ...              replacing_value={solution_name}    new_value=${solution_name}
    Wait Until Element Is Visible    xpath:${mru_xpath}    timeout=10s
    Click Element    xpath:${mru_xpath}

Remove Any Stale UI Project Folder
    [Documentation]    Deletes any leftover 'Documents/Solutions/<solution>/<project_name>' folder(s)
    ...                from a previous test run, so re-creating a project with the same fixed test
    ...                name doesn't hit the "Project already exists" dialog.
    [Arguments]                                                                                               ${project_name}
    ${solutions_root}=                                                                                        Evaluate    os.path.join(os.path.expanduser('~'), 'Documents', 'Solutions')    modules=os
    ${stale_dirs}=                                                                                             Evaluate    glob.glob(os.path.join(r'''${solutions_root}''', '*', r'''${project_name}'''))    modules=glob, os
    FOR                                                                                                        ${stale_dir}    IN    @{stale_dirs}
        Run Keyword And Ignore Error                                                                          OperatingSystem.Remove Directory    ${stale_dir}    recursive=True
    END


Check Solution Exist And Click Ok To Continue
    #${solution_exist}=                                                                                        Run Keyword And Return Status
   # ...                                                                                                       Element Should Be Visible       
    #...                                                                                                       ${CCIDE_Locators}[solution_already_exists_pop_up][solution_already_exists]
   # IF                                                                                                        ${solution_exist}==True
   #     Click Element                                                                                         ${CCIDE_Locators}[solution_already_exists_pop_up][solution_already_exists_ok]
    #END
    ${exists_dialog_visible}=                                                                                 Run Keyword And Return Status
    ...                                                                                                       Wait Until Element Is Visible
    ...                                                                                                       xpath://div[text()='Solution already exists' or text()='Project already exists']
    ...                                                                                                       timeout=2s
    IF                                                                                                        ${exists_dialog_visible}
        Wait Until Element Is Visible                                                                         ${CCIDE_Locators}[solution_already_exists_pop_up][solution_already_exists_ok]    timeout=3s
        Click Element                                                                                         ${CCIDE_Locators}[solution_already_exists_pop_up][solution_already_exists_ok]
    END

Handle CH5 SDK Dialog If Present
    [Documentation]    Handles first-run CH5 SDK warning dialog by clicking OK when it appears.
    FOR    ${idx}    IN RANGE    3
        ${ch5_dialog_visible}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible
        ...    xpath:${CCIDE_Locators}[ch5_sdk_dialog][title]
        ...    timeout=2s
        IF    ${ch5_dialog_visible}
            ${click_ok}=    Run Keyword And Return Status
            ...    Click Element
            ...    xpath:${CCIDE_Locators}[ch5_sdk_dialog][confirm_yes]
            IF    ${click_ok}
                Run Keyword And Ignore Error
                ...    Wait Until Element Is Not Visible
                ...    xpath:${CCIDE_Locators}[ch5_sdk_dialog][title]
                ...    timeout=6s
                RETURN
            END
        END
    END
    Log    CH5 SDK dialog not present (or already dismissed); continuing solution creation.    console=True
    
Custom Create SIMPLE Solution
    [Documentation]    Creates a SIMPL solution; an optional solution_directory overrides the legacy platform default.
    [Arguments]                                                                                               ${sol_name}    ${proj_name}    ${content_type}    ${programming_type}    ${solution_directory}=${EMPTY}
    Set Global Variable    ${SOLUTION}                                                                        ${sol_name}
    
    ${eula_visible}=    Run Keyword And Return Status
        ...    Element Should Be Visible
        ...    xpath:${CCIDE_Locators}[solution_create][end_user_license]
    IF    ${eula_visible}
        Run Keyword And Ignore Error    Scroll and Accept EULA
    END
    Sleep    1s
    
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_create][create_new_solution]        timeout=30s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_create][create_new_solution]
    Sleep                                                                                                     3s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_create][simpl_program]        timeout=30s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_create][simpl_program]
    Sleep                                                                                                     3s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_create][solution_name]        timeout=30s
    Wait Until Element Is Enabled                                                                             xpath:${CCIDE_Locators}[solution_create][solution_name]
    Input Text                                                                                                xpath:${CCIDE_Locators}[solution_create][solution_name]        text=${sol_name}

    SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[solution_create][solution_name]        ENTER

    Sleep                                                                                                     2s
 
    SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[solution_create][project_name]    CTRL+a    BACKSPACE

    Input Text                                                                                                locator=${CCIDE_Locators}[solution_create][project_name]    text=${proj_name}

    ${solution_directory_length}=                                                                             Get Length    ${solution_directory}
    IF    ${solution_directory_length} == 0
        ${os_name}=                                                                                           Get Operating System Name
        IF    '${os_name}'=='Darwin'
            ${user_name}=                                                                                     Get Environment Variable    USER
            ${directory_path}=                                                                                Catenate        /Users/${user_name}/Documents/Crestron/Solutions
        ELSE
            ${directory_path}=                                                                                Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions
        END
    ELSE
        ${directory_path}=                                                                                    Set Variable    ${solution_directory}
    END

    Clear Element Text                                                                                        locator=${CCIDE_Locators}[solution_create][solution_directory]
    Input Text                                                                                                locator=${CCIDE_Locators}[solution_create][solution_directory]         text=${directory_path}

    Give Control System Value                                                                                 content_type=${content_type}
    Give Program name                                                                                         programming_type=${programming_type}
    Click Element                                                                                             ${CCIDE_Locators}[solution_create][create]
    Run Keyword And Ignore Error                                                                              Handle CH5 SDK Dialog If Present
    Sleep                                                                                                     3s
    Check Solution Exist And Click Ok To Continue
    Sleep                                                                                                     15s
    
    Sleep                                                                                                     1s
    Sleep                                                                                                     2s
    Click Element                                                                                             xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                                                       xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                                                       timeout=5s
    Click Element                                                                                             ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                     5s
    Wait For SIMPL Program Title                                                                              timeout=30s
    Check Build Information
    Sleep                                                                                                     2s
    Wait For SIMPL Program Title                                                                              timeout=10s


Custom Add SIMPL Project
    [Documentation]
    [Arguments]                                                                                               ${proj_name}    ${content_type}    ${programming_type}
    #Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[solution_create][solution_hamburger_button]      timeout=10s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]

    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hamburger][add_new_project]    timeout=30s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hamburger][add_new_project]
    
    Sleep                                                                                                     3s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_create][simpl_program]        timeout=30s
    Click Element                                                                                             xpath:${CCIDE_Locators}[solution_create][simpl_program]
    Sleep                                                                                                     3s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_create][project_name]        timeout=30s
    Wait Until Element Is Enabled                                                                             xpath:${CCIDE_Locators}[solution_create][project_name]
    
    Sleep                                                                                                     2s
    #Press Keys                                                                                                xpath:${CCIDE_Locators}[solution_create][project_name]    CTRL+a    BACKSPACE
    Input Text                                                                                                locator=${CCIDE_Locators}[solution_create][project_name]    text=${proj_name}

    # ${os_name}=                                                                                               Get Operating System Name
    # IF    '${os_name}'=='Darwin'
    #         ${directory_path}=                                                                                Catenate        /Users/%{USER}/Documents/Crestron/Solutions 
    # ELSE
    #         ${directory_path}=                                                                                Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents
    # END

    # Clear Element Text                                                                                        locator=${CCIDE_Locators}[solution_create][solution_directory]
    # Input Text                                                                                                locator=${CCIDE_Locators}[solution_create][solution_directory]         text=${directory_path}

    Give Control System Value                                                                                 content_type=${content_type}
    Give Program name                                                                                         programming_type=${programming_type}
    Click Element                                                                                             ${CCIDE_Locators}[solution_create][create]
    Sleep                                                                                                     3s
    
    Check Solution Exist And Click Ok To Continue
    Sleep                                                                                                     15s
    
    Click Element                                                                                             xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                                                       xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                                                       timeout=5s
    Click Element                                                                                             ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                     5s
    Wait For SIMPL Program Title                                                                              timeout=10s

    #Check Build Information
    Sleep                                                                                                     5s
    Wait For SIMPL Program Title                                                                              timeout=10s


Custom Add UI Project
    [Documentation]
    [Arguments]                                                                                               ${sol_name}
    # NEW: the project name used by callers (e.g. 'ui_proj_1') is a fixed literal, not unique per
    # test run. If a previous run already added it to the (also reused) solution and left it on
    # disk, clicking Create here always re-triggers the "Project already exists" dialog on every
    # attempt (confirmed via screenshot: Create New Project dialog stuck open after 3 retries,
    # each retry re-showing "Project already exists", with Location pointing at a leftover
    # 'Documents/Solutions/<solution>/ui_proj_1' folder from an earlier run), so the dialog never
    # closes and the subsequent "UI Project" wait times out. Skip creation entirely if the project
    # is already present in Solution Explorer.
    ${project_already_added}=                                                                                  Run Keyword And Return Status
    ...                                                                                                        Element Should Be Visible    xpath://div[@title='${sol_name}']
    IF                                                                                                          ${project_already_added}
        RETURN
    END

    # NEW: even if the project isn't visible in the currently-open solution's Solution Explorer
    # tree, a leftover project folder with the same fixed name may still exist on disk under
    # Documents/Solutions/<any solution>/${sol_name} from a previous test run, which is what
    # actually triggers "Project already exists". Remove any such stale folder(s) first so the
    # Create dialog can succeed.
    Remove Any Stale UI Project Folder                                                                        ${sol_name}

    #Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[solution_create][solution_hamburger_button]      timeout=10s
    Wait For Kendo Overlay To Clear                                                                           8s
    Safe Click Element                                                                                        xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]

    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_explorer][hamburger][add_new_project]    timeout=30s
    Safe Click Element                                                                                        xpath:${CCIDE_Locators}[solution_explorer][hamburger][add_new_project]
    
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_create][project_name]          timeout=30s
    Wait Until Element Is Enabled                                                                             xpath:${CCIDE_Locators}[solution_create][project_name]
    Input Text                                                                                                xpath:${CCIDE_Locators}[solution_create][project_name]       text=${sol_name}

    SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[solution_create][project_name]      ENTER

    Sleep                                                                                                     5s
    Wait For Kendo Overlay To Clear                                                                           8s
    Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[solution_create][create]
    Wait Until Element Is Enabled                                                                             xpath:${CCIDE_Locators}[solution_create][create]
    FOR    ${attempt}    IN RANGE    3
        Safe Click Element                                                                                    xpath:${CCIDE_Locators}[solution_create][create]
        Sleep                                                                                                 5s
        Check Solution Exist And Click Ok To Continue
        Sleep                                                                                                 5s
        ${dialog_closed}=    Run Keyword And Return Status
        ...                  Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[solution_create][create]    timeout=3s
        IF    ${dialog_closed}
            BREAK
        END
    END
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[solution_explorer][details][UI_Project_title]    timeout=30s


Custom Add ZRC Project
    [Documentation]
    [Arguments]                                                                                                   ${sol_name}
    #Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[solution_create][solution_hamburger_button]      timeout=10s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]

    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_explorer][hamburger][add_new_project]    timeout=30s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_explorer][hamburger][add_new_project]
    
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_create][zrc_project]    timeout=30s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_create][zrc_project]
    
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_create][project_name]          timeout=30s
    Wait Until Element Is Enabled                                                                                 xpath:${CCIDE_Locators}[solution_create][project_name]
    Input Text                                                                                                    xpath:${CCIDE_Locators}[solution_create][project_name]       text=${sol_name}

    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[solution_create][project_name]      ENTER

    Sleep                                                                                                         2s
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_create][create]
    Wait Until Element Is Enabled                                                                                 xpath:${CCIDE_Locators}[solution_create][create]
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_create][create]
 
    Sleep                                                                                                         2s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][details][ZRC_Project_title]    timeout=10s


Custom Add Page to Project
    [Documentation]
    [Arguments]                                                                                                   ${page_name}        ${project}
 
    Wait Until Element Is Visible                                                                                 ${project}       timeout=10s
    Open Context Menu                                                                                             ${project}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][hamburger_menu_unorderd_list]
    ...                                                                                                           timeout=3s
    Sleep                                                                                                         1s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]
    
    # ${status}=                                                                                                    Run Keyword And Return Status
    # ...                                                                                                           Click Element
    # ...                                                                                                           ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]
    # IF    ${status}==False
    #     Click Element                                                                                             ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    #     Sleep                                                                                                     3s
    #     Open Context Menu                                                                                         ${CCIDE_Locators}[solution_explorer][details][UI_Project_title]
    #     Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][hamburger_menu_unorderd_list]
    #     ...                                                                                                       timeout=3s
    #     Sleep                                                                                                     3s
    #     Wait Until Element Is Enabled                                                                             ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]
    #     Sleep                                                                                                     3s
    #     Click Element                                                                                             ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_page]
    # END
    Sleep                                                                                                         5s

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_create][page_name]           timeout=30s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_create][page_name]
    Input Text                                                                                                    ${CCIDE_Locators}[solution_create][page_name]         text=${page_name}
    
    Sleep                                                                                                         5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_create][create_page]
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_create][create_page]
    Sleep                                                                                                         5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_create][create_page]

    Sleep                                                                                                         5s
    
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[component_property][ui_project_contract]
    IF    ${status}==True
        Double Click Element                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project_title]
        Sleep                                                                                                     5s    
        ${status}=                                                                                                Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       ${CCIDE_Locators}[component_property][ui_project_contract]
        IF    ${status}==True
            Click Element                                                                                         ${CCIDE_Locators}[component_property][ui_project_contract]
        Sleep                                                                                                     5s    
        END            
    END             
    
    #Double Click Element                                                                                          xpath://span[text()='${page_name}']
    
    Sleep                                                                                                         3s

    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[tool_bar][reset_button]       timeout=30s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[tool_bar][reset_button]

Dismiss External Storage Change Prompt If Present
    ${prompt_visible}=                                                                                           Run Keyword And Return Status
    ...                                                                                                          Element Should Be Visible    xpath:${CCIDE_Locators}[solution_create][external_storage_changed_title]
    IF    ${prompt_visible}
        Click Element                                                                                             xpath:${CCIDE_Locators}[solution_create][external_storage_changed_ignore]
        Wait Until Element Is Not Visible                                                                          xpath:${CCIDE_Locators}[solution_create][external_storage_changed_title]    timeout=5s
    END

Custom Add Widget to Project
    [Documentation]
    [Arguments]                                                                                                   ${widget_name}        ${project}
    ${project_name}                                                                                              Custom Dynamically Change the XPath
    ...                                                                                                          ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                                          replacing_value={project}
    ...                                                                                                          new_value=${project}
    
    Wait Until Element Is Visible                                                                                 ${project_name}       timeout=10s
    Open Context Menu                                                                                             ${project_name}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][hamburger_menu_unorderd_list]
    ...                                                                                                           timeout=3s
    Sleep                                                                                                         2s
    Wait Until Element Is Enabled                                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_widget]
    Sleep                                                                                                         2s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][add_widget]

    Sleep                                                                                                         2s

    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_create][widget_name]           timeout=30s
    Wait Until Element Is Enabled                                                                                 xpath:${CCIDE_Locators}[solution_create][widget_name]
    Input Text                                                                                                    xpath:${CCIDE_Locators}[solution_create][widget_name]         text=${widget_name}
    
    Sleep                                                                                                         2s
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_create][create_page]    timeout=5s
    Wait Until Element Is Enabled                                                                                 xpath:${CCIDE_Locators}[solution_create][create_page]
    Sleep                                                                                                         2s
    Dismiss External Storage Change Prompt If Present
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_create][create_page]
    Sleep                                                                                                         2s
    
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${CCIDE_Locators}[component_property][ui_project_contract]
    IF    ${status}==True
        Double Click Element                                                                                      ${project_name}
        Sleep                                                                                                     2s    
        ${status}=                                                                                                Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath:${CCIDE_Locators}[component_property][ui_project_contract]
        IF    ${status}==True
            Click Element                                                                                         xpath:${CCIDE_Locators}[component_property][ui_project_contract]
        Sleep                                                                                                     2s    
        END            
    END        
    
    #Double Click Element                                                                                          xpath://span[text()='${widget_name}']
    
    Sleep                                                                                                         2s

    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[tool_bar][reset_button]       timeout=30s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[tool_bar][reset_button]


Custom Open Page
    [Documentation]
    [Arguments]                                                                                                   ${page_name}

    Double Click Element                                                                                          xpath://span[text()='${page_name}']
    
    Sleep                                                                                                         2s

    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[tool_bar][reset_button]     timeout=30s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[tool_bar][reset_button]

Custom Open Page on Canvas
    [Documentation]
    [Arguments]                                                                                                   ${page_name}

    Double Click Element                                                                                          xpath://span[text()='${page_name}']
    
    Sleep                                                                                                         2s
    Log                                                                                                           Page-${page_name} is Open 


Check Build Information

    [Documentation]                                                                                               This checks the Applications Build Information and logs it

    Wait Until Element Is Visible                                                                                 locator=${CCIDE_Locators}[menu][help][help_link]    timeout=10s

    # The menu bar re-renders shortly after startup, which can make the About item stale.
    Wait Until Keyword Succeeds                                                                                   3x    1s    Open About Dialog From Help Menu

    Wait Until Element Is Visible                                                                                 locator=${CCIDE_Locators}[about_container][about_layout]

    Capture Page Screenshot

    Wait Until Element Is Visible                                                                                 locator=${CCIDE_Locators}[about_container][close]       timeout=10s

    Click Element                                                                                                 locator=${CCIDE_Locators}[about_container][close]

Open About Dialog From Help Menu
    ${about_visible}=                                                                                             Run Keyword And Return Status    Element Should Be Visible    ${CCIDE_Locators}[menu][help][about]
    IF    not ${about_visible}
        Click Element                                                                                             locator=${CCIDE_Locators}[menu][help][help_link]
        Wait Until Element Is Visible                                                                             locator=${CCIDE_Locators}[menu][help][about]         timeout=10s
    END
    Click Element                                                                                                 locator=${CCIDE_Locators}[menu][help][about]


Give Program name
    [Arguments]                                                                                                   ${programming_type}
    ${xpath}=                                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_create][program_id_name]
    ...                                                                                                           replacing_value={program_id_name}
    ...                                                                                                           new_value=${programming_type}
    ${programming_type_ui}=                                                                                      Evaluate    '${programming_type}'.replace('_', ' ')
    ${fallback_xpath}=                                                                                            Set Variable    //span[contains(normalize-space(.),'${programming_type_ui}')]
    Click Element
    ...                                                                                                           ${CCIDE_Locators}[solution_create][program_id_tag_button]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_create][program_id_list]    10s
    Sleep                                                                                                         2s
    ${strict_visible}=                                                                                            Run Keyword And Return Status
    ...                                                                                                           Wait Until Element Is Visible
    ...                                                                                                           ${xpath}
    ...                                                                                                           3s
    IF                                                                                                            ${strict_visible}
        Scroll Element Into View                                                                                  ${xpath}
        Click Element                                                                                             ${xpath}
    ELSE
        Wait Until Element Is Visible                                                                             ${fallback_xpath}    10s
        Scroll Element Into View                                                                                  ${fallback_xpath}
        Click Element                                                                                             ${fallback_xpath}
    END
    ${input_value}=                                                                                               get element attribute
    ...                                                                                                           xpath:${CCIDE_Locators}[solution_create][program_id_tag_button]
    ...                                                                                                           value
    Log                                                                                                           ${input_value}

    Sleep                                                                                                         2s



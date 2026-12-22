*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot


*** Variables ***
&{CONTROL_1}                                                                                 component=keypad             left=20    top=20      name=Keypad
&{CONTROL_2}                                                                                 component=toggle           left=300   top=50      name=Toggle
&{CONTROL_3}                                                                                 component=button_list       left=30   top=600      name=Button List

@{CONTROL_LIST}                                                                              &{CONTROL_1}
...                                                                                          &{CONTROL_2}
...                                                                                          &{CONTROL_3}

&{CONTROL_4}                                                                                 component=dpad             left=20    top=20         name=Dpad
&{CONTROL_5}                                                                                 component=button             left=430   top=50         name=Button
&{CONTROL_6}                                                                                 component=widget_list         left=330   top=150         name=Widget List

@{CONTROL_LIST_1}                                                                            &{CONTROL_4}
...                                                                                          &{CONTROL_5}
...                                                                                          &{CONTROL_6}

@{CONTROL_LIST_2}                                                                            &{CONTROL_5}

&{CONTROL_7}                                                                                 component=widget        left=50   top=550         name=${WIDGET_NAME_1}

@{CONTROL_LIST_3}                                                                            &{CONTROL_7}

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4609
${PROJECT_NAME}                                                                              CONSIM_4609

${UI_PROJ_1}                                                                                 ui_proj_1
${UI_PROJ_2}                                                                                 ui_proj_2
${UI_PAGE}                                                                                   page1
${UI_PAGE_1}                                                                                 page2
${WIDGET_NAME}                                                                               widget1    
${WIDGET_NAME_1}                                                                             widget2    

** Test Cases ***
UI Project Linking To User Interface Hardware Part2
    [Tags]                                                                                   regression    gui_extenders    vm2    run2    tag2
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create SIMPL program With CP4 control system
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s

    #Step 2 - Create a UI project(UI1) in the same solution with multiple components contract enabled. Save the UI Project and verify a .chd file is generated and 
    # a toast notification is displayed for the same.
    Create UI Project And Add Page                                                           ${UI_PROJ_1}        ${UI_PAGE}
    Drag and Drop Components                                                                 @{CONTROL_LIST}
    Sleep                                                                                    5s
    Click On Save in ToolBar Menu

    #Step 3 - Add Device TSW-1070 to the SIMPL Project and click on TSW-1070 in programming tree, In properties grid > UI Project > Set None -> The UI project which 
    # was created. Verify the GUI Extenders have been added to under TSW-1070.
    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    3s
    Add Device                                                                               TSW-1070        1
    Sleep                                                                                    3s
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Select From List By Label                                                                id=UIProjectSolutionProjectId        ${UI_PROJ_1}
    Sleep                                                                                    3s
    Capture Page Screenshot
    Sleep                                                                                    3s
    Close Device Logic Module

    #Step 4 - Give valid signal names and finish necessary programming for all the GUI Extenders.
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]
    ...                                                                                      timeout=5s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    IF                                                                                       ${status}==True
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    END
    Sleep                                                                                    2s
    ${page_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
    ...                                                                                      replacing_value={page_name}
    ...                                                                                      new_value=${UI_PAGE}
    Wait Until Element Is Visible                                                            ${page_xpath}          timeout=5s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    IF                                                                                       ${status}==True
        Double Click Element                                                                 ${page_xpath}
    END
    ${component_xpath}                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Keypad
    Wait Until Element Is Visible                                                            ${component_xpath}          timeout=5s
    Open Context Menu                                                                        ${component_xpath}
    Sleep                                                                                    3s 
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    3s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    3s
    Select Signal On A Logic                                                                 Keypad        I1L7
    Sleep                                                                                    3s 
    Add Signal name to Logic                                                                 Keypad        O1L8        XYZ
    Sleep                                                                                    3s
    Close Device Logic Module
    Sleep                                                                                    3s
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Add Signal name to Logic                                                                 TSW-1070        I1L1        XYZ
    Sleep                                                                                    3s
    ${color}                                                                                 Get Color Of the Text    Digital
    Should Be Equal As Strings                                                               ${color}     rgba(0, 0, 0, 1) 
    Sleep                                                                                    3s
    Close Device Logic Module

    #Step 5 - Manually delete the UI Project from the solution. Verify GUI Extenders are commented out and a toast notification is displayed for "UI1 is no longer 
    # available to IP IDs: 03. The extenders have been left in place."
    ${project_name}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${UI_PROJ_1} 
    
    Click Element                                                                            xpath://span[@title='${UI_PAGE}']
    Scroll Project Explorer Container
    Wait Until Element Is Visible                                                            ${project_name}       timeout=10s
    Open Context Menu                                                                        ${project_name}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][hamburger_menu_unorderd_list]
    ...                                                                                      timeout=3s
    Sleep                                                                                    3s
    Wait Until Element Is Enabled                                                            ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]
    Sleep                                                                                    3s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][remove_project]
    Sleep                                                                                    3s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][remove_project][title]
    IF                                                                                       ${status}==True
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][details][remove_project][remove_button]
    END
    ${notify_path}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=${UI_PROJ_1} 
    Wait Until Element Is Visible                                                            ${notify_path}          timeout=5s
    

    #Step 6 - Click on the TSW-1070 once and verify in Properties grid, UI Project, Solution Project is set to "None".
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    
    ${selected_value}=                                                                       Get Selected List Value         id=UIProjectSolutionProjectId
    Should Be Equal                                                                          ${selected_value}    None
    Sleep                                                                                    2s
    
    Close Device Logic Module

    #Step 7 - Create another UI Project(UI2) in the same solution with multiple components contract enabled. Save the UI Project and verify a .chd file is generated 
    # and a toast notification is displayed for the same.
    Create UI Project And Add Page                                                           ${UI_PROJ_2}        ${UI_PAGE_1}
    Drag and Drop Components                                                                 @{CONTROL_LIST_1}
    Sleep                                                                                    2s
    Custom Add Widget to Project                                                             ${WIDGET_NAME}        ${UI_PROJ_2}
    Drag and Drop Components                                                                 @{CONTROL_LIST_2}
    Sleep                                                                                    2s
    
    ${project_name}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${UI_PROJ_2} 
    
    Scroll Project Explorer Container
    Wait Until Element Is Visible                                                            ${project_name}    timeout=5s
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    IF   ${stat}==True
        Click Element                                                                        ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    END
    Sleep                                                                                    3s
    
    Double Click Element                                                                     //span[text()='${UI_PAGE_1}']
    Sleep                                                                                    3s
    ${component}                                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[component_property][select_component]
    ...                                                                                      replacing_value={component}
    ...                                                                                      new_value=Widget List
    Select Frame                                                                             ${CCIDE_Locators}[component_property][iframe_canvas]
    Wait Until Element Is Visible                                                            ${component}   timeout=5s
    Click Element                                                                            ${component}
    Sleep                                                                                    1s
    Unselect Frame
    Sleep                                                                                    1s
    Select From List By Label                                                                ${CCIDE_Locators}[component_property][widget_select]        ${WIDGET_NAME}
    Sleep                                                                                    1s
    
    Custom Add Widget to Project                                                             ${WIDGET_NAME_1}        ${UI_PROJ_2}
    Sleep                                                                                    1s
    Select From List By Label                                                                ${CCIDE_Locators}[component_property][widget_global_contract]        true
    Sleep                                                                                    1s
    Drag and Drop Components                                                                 @{CONTROL_LIST_2}
    Sleep                                                                                    2s
    
    Scroll Project Explorer Container
    Wait Until Element Is Visible                                                            ${project_name}    timeout=5s
    
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    IF   ${stat}==True
        Click Element                                                                        ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    END
    Sleep                                                                                    2s
    
    Double Click Element                                                                     //span[text()='${UI_PAGE_1}']
    Sleep                                                                                    2s
    Drag and Drop Components                                                                 @{CONTROL_LIST_3}
    Sleep                                                                                    2s
    Click On Save in ToolBar Menu
    
    #Step 8 - In SIMPL Project Click on TSW-1070 once, in Properties grid > UI Project > Set None -> UI2 Project which was just created. Verify new GUI extenders 
    # are added under the device.
    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    3s
    #Add Device                                                                               TSW-1070        1
    #Sleep                                                                                    3s
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Select From List By Label                                                                id=UIProjectSolutionProjectId        ${UI_PROJ_2}
    Sleep                                                                                    3s
    Capture Page Screenshot
    Sleep                                                                                    3s
    Close Device Logic Module

    #Step 9 - Give valid signal names and finish necessary programming for all the GUI Extenders.
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]
    ...                                                                                      timeout=5s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    IF                                                                                       ${status}==True
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    END
    Sleep                                                                                    2s
    ${page_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
    ...                                                                                      replacing_value={page_name}
    ...                                                                                      new_value=${UI_PAGE_1}
    Wait Until Element Is Visible                                                            ${page_xpath}          timeout=5s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    IF                                                                                       ${status}==True
        Double Click Element                                                                 ${page_xpath}
    END
    ${component_xpath}                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Dpad
    Wait Until Element Is Visible                                                            ${component_xpath}          timeout=5s
    Open Context Menu                                                                        ${component_xpath}
    Sleep                                                                                    3s 
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    3s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    3s
    Select Signal On A Logic                                                                 Dpad        I1L7
    Sleep                                                                                    3s 
    Add Signal name to Logic                                                                 Dpad        O1L8        PPP
    Sleep                                                                                    3s
    Close Device Logic Module
    Sleep                                                                                    3s
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Add Signal name to Logic                                                                 TSW-1070        I1L2        PPP
    Sleep                                                                                    3s
    ${color}                                                                                 Get Color Of the Text    Digital
    Should Be Equal As Strings                                                               ${color}     rgba(0, 0, 0, 1) 
    Sleep                                                                                    3s
    Close Device Logic Module


    #Step 10 - Build the SIMPL project and verify the .lpz file is generated without any toast notification or error.
    compile the project                                                                      ${SOLUTION_NAME}
    


    
    

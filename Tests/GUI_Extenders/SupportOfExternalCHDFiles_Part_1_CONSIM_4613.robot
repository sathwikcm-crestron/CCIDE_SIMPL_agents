*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot

*** Variables ***

&{CONTROL_1}                                                                                 component=dpad         left=20    top=20      name=Dpad
&{CONTROL_2}                                                                                 component=toggle       left=300   top=50      name=Toggle

@{CONTROL_LIST}                                                                              &{CONTROL_1}
...                                                                                          &{CONTROL_2}

&{DEV_CON_1}                                                                                 device=TSW-1070         component=Dpad        signal_name=ABB        signal_side=I1L1
&{DEV_CON_2}                                                                                 device=TSW-1070         component=Keypad      signal_name=BBC        signal_side=I1L2

@{DEV_CONTROL}                                                                               &{DEV_CON_1}
...                                                                                          &{DEV_CON_2}

@{DEVICE_LIST}                                                                               TSW-760
...                                                                                          TSW-1070

@{EXT_CHD_LIST}                                                                              ${EXECDIR}/Data/EXT_CHD/EXT1.chd
...                                                                                          ${EXECDIR}/Data/EXT_CHD/CE1.chd
...                                                                                          ${EXECDIR}/Data/EXT_CHD/CE2.chd

${UI_PROJ_1}                                                                                 ui_proj_4613
${UI_PAGE_1}                                                                                 page1

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4613
${PROJECT_NAME}                                                                              CONSIM_4613

*** Keywords ***
Drag and Drop Components
    [Arguments]                                                                              @{LIST}
    FOR    ${control}    IN    @{LIST}
        ${component}=        Set Variable                                                    ${control['component']}

        ${left}=             Set Variable                                                    ${control['left']}

        ${top}=              Set Variable                                                    ${control['top']}
    
        ${name}=             Set Variable                                                    ${control['name']}
        
        DragNDrop Component Onto Canvas                                                      component=${component}      left=${left}      top=${top}
        Sleep                                                                                5s

        ${elem}=                                                                             Get WebElement        ${CCIDE_Locators}[component_property][settings_input_values]
        ${ctl_name}=                                                                         SeleniumLibrary.Get Value        ${elem}
        Log                                                                                  ${ctl_name}
        Should Be Equal As Strings                                                           ${ctl_name}    ${name}   

        IF    '${name}' == 'Dpad' or '${name}' == 'Keypad'
            Enable Contracts                                                                 ${CCIDE_Locators}[component_property][dpad_keypad_digital_start_join]
        ELSE IF    '${name}' == 'Button'
            Enable Contracts                                                                 ${CCIDE_Locators}[component_property][btn_press_contract_join]    
        ELSE
            Enable Contracts                                                                 ${CCIDE_Locators}[component_property][toggle_press_contract_join]  
        END     

    END
    
Enable Contracts
    [Arguments]                                                                              ${path}
    Wait Until Element Is Visible                                                            ${path}    timeout=10s
    Sleep                                                                                    3s
    Click Element                                                                            ${path}


Create UI Project And Add Page
    [Arguments]                                                                              ${project_name}        ${page_name}
    Custom Add UI Project                                                                    sol_name=${project_name}
    Sleep                                                                                    5s
    ${project_node}=    Custom Dynamically Change the XPath
    ...                  ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                  replacing_value={project}    new_value=${project_name}
    Click Element                                                                            xpath:${project_node}
    Sleep                                                                                    3s
    ${project_name}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${project_name}
    Custom Add Page to Project                                                               page_name=${page_name}        project=${project_name}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][UI_Project_title]    timeout=10s
    Log                                                                                      Ui Property Pane is Visible
    Element Should Be Visible                                                                dom:${CCIDE_ShadowRoot}[property_pane]


** Test Cases ***
Support Of External CHD Files Part_2
    [Tags]                                                                                   regression    gui_extenders    vm1    run2    tag6
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create SIMPL program With CP4 control system
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s


    #Step 2 - Create a UI project in the same solution with multiple components contract enabled. Save the UI Project and verify a .chd file 
    # is generated and a toast notification is displayed for the same.
    Create UI Project And Add Page                                                           ${UI_PROJ_1}        ${UI_PAGE_1}
    Drag and Drop Components                                                                 @{CONTROL_LIST}
    Sleep                                                                                    5s
    Click On Save in ToolBar Menu
    
    #Step 3 - Add multiple devices TSW-1070, TSW-760, Crestron One using drag and drop or double click
    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    3s
    Add Devices                                                                              @{DEVICE_LIST}

    #Step 4 - Click on TSW-1070 or TSW-760, In Properties grid > From UI project section of device, select Solution project as none and external 
    # project as path for external CHD file.
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            id=UIProjectExternalProjectId
    Sleep                                                                                    3s
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Input Text    id=UIProjectExternalProjectId    text=${EXT_CHD_LIST}[0]
    ELSE
        Input Text                                                                           id=UIProjectExternalProjectId    text=${EXT_CHD_LIST}[0]
    END
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Sleep                                                                                    3s
    Capture Page Screenshot
    Sleep                                                                                    3s
    Close Device Logic Module
    
    
    #Step 5 - Verify GUI Extenders have been added under the TSW-1070 and other devices or not.
    #Step 6 - Give valid signal name and finish necessary programming.
    FOR       ${dev}    IN     @{DEV_CONTROL}
        ${device}=                Set Variable                                               ${dev['device']}
        ${component}=             Set Variable                                               ${dev['component']}
        ${signal_mame}=           Set Variable                                               ${dev['signal_name']}
        ${signal_side}=           Set Variable                                               ${dev['signal_side']}
        
        ${device_name_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device}
    
        Click Element                                                                        ${device_name_xpath}
        Sleep                                                                                3s
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]
        ...                                                                                  timeout=5s
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
        IF                                                                                   ${status}==True
            Click Element                                                                    ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
        END
        Sleep                                                                                2s
        ${page_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
        ...                                                                                  replacing_value={page_name}
        ...                                                                                  new_value=p1
        Wait Until Element Is Visible                                                        ${page_xpath}          timeout=5s
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
        IF                                                                                   ${status}==True
            Double Click Element                                                             ${page_xpath}
        END
        ${component_xpath}                                                                   Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${component}
        Wait Until Element Is Visible                                                        ${component_xpath}          timeout=5s
        Open Context Menu                                                                    xpath:${component_xpath}
        Sleep                                                                                3s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        Select Signal On A Logic                                                             ${component}        I1L7
        Sleep                                                                                3s 
        Add Signal name to Logic                                                             ${component}        O1L8        ${signal_mame}
        Sleep                                                                                3s
        Close Device Logic Module
        Sleep                                                                                3s
        Double Click Element                                                                 ${device_name_xpath}
        Sleep                                                                                3s
        Add Signal name to Logic                                                             ${device}         ${signal_side}        ${signal_mame}
        Sleep                                                                                3s
        ${color}                                                                             Get Color Of the Text    Digital
        Should Be Equal As Strings                                                           ${color}     rgba(0, 0, 0, 1) 
        Sleep                                                                                3s
        Close Device Logic Module
    END

    #Step 7 - Compile the entire solution and verify both .ch5z and .lpz is generated.
    compile the project                                                                      ${SOLUTION_NAME}

    #Step 8 - Create a contract file from Contract editor with multiple joins (digital, analog and serial). (Load CE1.chd file).
    #Step 9 - Click on TSW-1070 or TSW-760, In Properties grid > From UI project section of device, select Solution project as None, and give path 
    # for External project for the chd file created by contract editor. Verify GUI extenders are added. (Component_0, with 1 digital and 1 analog 
    # and 1 serial join)
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            id=UIProjectExternalProjectId
    Sleep                                                                                    3s
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           id=UIProjectExternalProjectId        COMMAND+a        BACKSPACE
        Sleep                                                                                2s
        SeleniumLibrary.Input Text    id=UIProjectExternalProjectId    text=${EXT_CHD_LIST}[1]
    ELSE
        SeleniumLibrary.Press Keys                                                           id=UIProjectExternalProjectId        CONTROL+a        BACKSPACE
        Sleep                                                                                2s
        Input Text                                                                           id=UIProjectExternalProjectId    text=${EXT_CHD_LIST}[1]
    END
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Sleep                                                                                    3s
    Capture Page Screenshot
    Sleep                                                                                    3s
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[confirm_dialog][title]
    IF   ${stat}==True
        Capture Page Screenshot
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[confirm_dialog][confirm_yes]    timeout=10s
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[confirm_dialog][confirm_yes]
    END
    Sleep                                                                                    3s
    Close Device Logic Module
    

    #Step 10 - Make some changes in the contract editor (add 2 joins for each(digital,analog,serial) and increase the number of instances to 3) and 
    # verify the updates are reflected on saving and building the chd file in contract editor. (In TSW-1070 > Properties grid > Solution Project : 
    # None, Give path for external project as path for CE2.chd). Verify GUI extenders are changed.
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            id=UIProjectExternalProjectId
    Sleep                                                                                    3s
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           id=UIProjectExternalProjectId        COMMAND+a        BACKSPACE
        Sleep                                                                                2s
        SeleniumLibrary.Input Text    id=UIProjectExternalProjectId    text=${EXT_CHD_LIST}[2]
    ELSE
        SeleniumLibrary.Press Keys                                                           id=UIProjectExternalProjectId        CONTROL+a        BACKSPACE
        Sleep                                                                                2s
        Input Text                                                                           id=UIProjectExternalProjectId    text=${EXT_CHD_LIST}[2]
    END
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Sleep                                                                                    3s
    Capture Page Screenshot
    Sleep                                                                                    3s
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[confirm_dialog][title]
    IF   ${stat}==True
        Capture Page Screenshot
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[confirm_dialog][confirm_yes]    timeout=10s
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[confirm_dialog][confirm_yes]
    END
    Sleep                                                                                    3s  
    Close Device Logic Module
    
    #Step 11 - Build the SIMPL project and verify the .lpz file is generated without any toast notification or error.
    compile the project                                                                      ${SOLUTION_NAME}

    #Step 12 - Click on TSW-1070 or TSW-760.., In properties grid > From UI Project section of device, Select solution project as the UI Project 
    # which was created in the solution. Verify the commented out GUI extenders are now uncommented out.
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Select From List By Label                                                                id=UIProjectSolutionProjectId        ${UI_PROJ_1} 
    Sleep                                                                                    0.2s
    Capture Page Screenshot
    Sleep                                                                                    3s
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[confirm_dialog][title]
    IF   ${stat}==True
        Capture Page Screenshot
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[confirm_dialog][confirm_yes]    timeout=10s
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[confirm_dialog][confirm_yes]
    END
    Sleep                                                                                    3s
    

    #Step 13 - Compile the entire solution and verify both .ch5z and .lpz is generated.
    compile the project                                                                      ${SOLUTION_NAME}
    

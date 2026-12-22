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

${EXT_CHD_1}                                                                                 ${EXECDIR}/Data/EXT_CHD/EXT1.chd
${EXT_CHD_2}                                                                                 ${EXECDIR}/Data/EXT_CHD/EXT2.chd

${UI_PROJ_1}                                                                                 ui_proj_4611
${UI_PAGE_1}                                                                                 page_1


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4611
${PROJECT_NAME}                                                                              CONSIM_4611

*** Keywords ***
Drag and Drop Components
    [Arguments]                                                                              @{LIST}
    UIValidations.Ensure Component Palette Is Visible
    FOR    ${control}    IN    @{LIST}
        ${component}=        Set Variable                                                    ${control['component']}

        ${left}=             Set Variable                                                    ${control['left']}

        ${top}=              Set Variable                                                    ${control['top']}
    
        ${name}=             Set Variable                                                    ${control['name']}
        
        DragNDrop Component Onto Canvas                                                      component=${component}      left=${left}      top=${top}
        Sleep                                                                                5s

        ${ctl_name}=                                                                         UIValidations.Get Selected Canvas Component Name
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
Support Of External CHD Files Part_1
    [Tags]                                                                                   regression    gui_extenders    vm2    run4    tag5
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create SIMPL program With CP4 control system
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s


    #Step 2 - Create UI Project in different solution , and add multiple components with contract enabled (button, dpad, keypad, Text Input). 
    # And Save it. Verify .chd file is generated and a toast notification is displayed saying the same. (EXT1.chd)
    #Step 3 - Add multiple devices TSW-1070 using drag and drop or double click
    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    3s
    Add Device                                                                               TSW-1070        0

    #Step 4 - Click on TSW-1070, In Properties grid > From UI project section of device, select Solution project as none and external project 
    # as path for external CHD file. (EXT1.chd path should be given).
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            id=UIProjectExternalProjectId
    Sleep                                                                                    0.2s
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Input Text    id=UIProjectExternalProjectId    text=${EXT_CHD_1}
    ELSE
        Input Text                                                                           id=UIProjectExternalProjectId    text=${EXT_CHD_1}
    END
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}    ENTER
    Sleep                                                                                    3s
    Capture Page Screenshot
    Sleep                                                                                    3s
    Close Device Logic Module
    
    #Step 5 - Verify GUI Extenders have been added under the TSW-1070 or not. (One for p1, one for dpad and one for keypad).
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

    #Step 7 - Manually delete chd file from output folder.
    
    #Step 8 - Close the solution and reopen the solution verify a toast notification is displayed for "No .chd file found" and the path in 
    # properties grid in UI Project section is shown in red color.
    Close Solution With Save
    Sleep                                                                                    3s
    Open Solution From MRU    ${SOLUTION_NAME}    
    Sleep                                                                                    5s
    
    ${hardware_xpath}                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    
    ${HW_togg_xpath}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${HW_togg_xpath}                                                                                                           
    IF                                                                                       ${status}==True
        Double Click Element                                                                 ${hardware_xpath}
    END
    Sleep                                                                                    3s
        
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_device_togl_right]                                                                                                           
    IF                                                                                       ${status}==True
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_device_togl_right]
    END
    Sleep                                                                                    3s
    
    #Step 9 - Compile SIMPL project
    compile the project                                                                      ${SOLUTION_NAME}


    #Step 10 - Create another UI Project in different solution with different components with contract enabled, save the project verify chd file 
    # is generated or not. (EXT2.chd, Components : p2)
    #Step 11 - Click on TSW-1070 In Properties grid > From UI project section of device, select Solution project as none and external project as 
    # path newly created UI Project chd file.(Give the path for EXT2.chd file) Verify the existing GUI extenders are commented out.
    #Step 12 - Verify the user is able to delete the GUI Extenders both commented out GUI extenders and the ones that are newly added.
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
        SeleniumLibrary.Input Text    id=UIProjectExternalProjectId    text=${EXT_CHD_2}
    ELSE
        SeleniumLibrary.Press Keys                                                           id=UIProjectExternalProjectId        CONTROL+a        BACKSPACE
        Sleep                                                                                2s
        Input Text                                                                           id=UIProjectExternalProjectId    text=${EXT_CHD_2}
    END
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               id=UIProjectExternalProjectId    ENTER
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
    
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    IF                                                                                       ${status}==True
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
        Sleep                                                                                3s
    END
    
    ${EXT2_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=p2
    Wait Until Element Is Visible                                                            ${EXT2_xpath}     timeout=10s

    ${page_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
    ...                                                                                      replacing_value={page_name}
    ...                                                                                      new_value=p1
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    IF                                                                                       ${status}==True
        Double Click Element                                                                 ${page_xpath}
    END
    
    # FOR            ${dev}            IN             @{DEV_CONTROL}  
    # ${component}=             Set Variable                                                   ${dev['component']}
    
    #     ${symbol_is_commented_out_xpath}                                                     Custom Dynamically Change the XPath
    #     ...                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
    #     ...                                                                                  replacing_value={logic_name}
    #     ...                                                                                  new_value=${component}
    #     Wait Until Element Is Visible                                                        ${symbol_is_commented_out_xpath}    timeout=10s
    #     Sleep                                                                                3s
    #     Click Element                                                                        dom:${CCIDE_ShadowRoot}[close]
    # END        
    
    #Step 13 -Click on TSW-1070 In Properties grid > From UI project section of device, select Solution project as none and external project as 
    # path previously created UI project chd file.(Give the path for EXT1.chd file) Verify the existing GUI extenders are commented out and the 
    # original which were commented out are now uncommented out.
    FOR         ${dev_list}        IN             @{DEV_CONTROL}    
        ${device}=        Set Variable                                                       ${dev_list['device']}
        ${component}=             Set Variable                                               ${dev_list['component']}
        
        ${device_name_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device}
    
        Double Click Element                                                                 ${device_name_xpath}
        Sleep                                                                                3s
        Click Element                                                                        ${device_name_xpath}
        Sleep                                                                                3s
        Click Element                                                                        id=UIProjectExternalProjectId
        Sleep                                                                                3s
        ${os_name}=                                                                          Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                       id=UIProjectExternalProjectId        COMMAND+a        BACKSPACE
            Sleep                                                                            2s
            SeleniumLibrary.Input Text    id=UIProjectExternalProjectId    text=${EXT_CHD_1}
        ELSE
            SeleniumLibrary.Press Keys                                                       id=UIProjectExternalProjectId        CONTROL+a        BACKSPACE
            Sleep                                                                            2s
            Input Text                                                                       id=UIProjectExternalProjectId    text=${EXT_CHD_1}
        END
        Sleep                                                                                0.2s
        SeleniumLibrary.Press Keys                                                           ${None}    ENTER
        Sleep                                                                                3s
        Capture Page Screenshot
        Sleep                                                                                3s
        ${stat}=                                                                             Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  ${CCIDE_Locators}[confirm_dialog][title]
        IF   ${stat}==True
            Capture Page Screenshot
            Wait Until Element Is Visible                                                    ${CCIDE_Locators}[confirm_dialog][confirm_yes]    timeout=10s
            Sleep                                                                            3s
            Click Element                                                                    ${CCIDE_Locators}[confirm_dialog][confirm_yes]
        END
        Sleep                                                                                3s
        
        ${symbol_is_commented_out_xpath}                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
        ...                                                                                  replacing_value={logic_name}
        ...                                                                                  new_value=${component}
        Wait Until Element Is Not Visible                                                    ${symbol_is_commented_out_xpath}    timeout=10s
        Sleep                                                                                1s
        Close Device Logic Module
    END


    #Step 14 - Create a UI project in the same solution with multiple components contract enabled. Save the UI Project and verify a .chd file is 
    # generated and a toast notification is displayed for the same.
    Create UI Project And Add Page                                                           ${UI_PROJ_1}        ${UI_PAGE_1}
    Drag and Drop Components                                                                 @{CONTROL_LIST}
    Sleep                                                                                    2s
    Click On Save in ToolBar Menu
    Sleep                                                                                    2s
    

    #Step 15 - Click on TSW-1070 In Properties grid > From UI project section of device, select Solution project as the newly created UI Project 
    # within the solution. Verify the GUI extenders are commented out and a toast notification is displayed for User interface extenders have been 
    # disabled for device.
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Open Context Menu                                                                        ${device_name_xpath}
    Sleep                                                                                    1s 
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    1s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    
    #Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    1s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            id=UIProjectSolutionProjectId    10s
    Select From List By Label                                                                id=UIProjectSolutionProjectId        ${UI_PROJ_1} 
    Sleep                                                                                    1s
    Capture Page Screenshot
    Sleep                                                                                    1s
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[confirm_dialog][title]
    IF   ${stat}==True
        Capture Page Screenshot
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[confirm_dialog][confirm_yes]    timeout=10s
        Sleep                                                                                1s
        Click Element                                                                        ${CCIDE_Locators}[confirm_dialog][confirm_yes]
    END
    Sleep                                                                                    1s
    
    #Step 16 - Compile the entire solution and verify both .ch5z and .lpz is generated..
    compile the project                                                                      ${SOLUTION_NAME}
    

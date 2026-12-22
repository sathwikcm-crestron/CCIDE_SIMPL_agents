*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot


*** Variables ***
&{CONTROL_1}                                                                                 component=keypad         left=20        top=20        name=Keypad
&{CONTROL_2}                                                                                 component=button         left=430       top=50        name=Button

@{CONTROL_LIST}                                                                              &{CONTROL_1}
...                                                                                          &{CONTROL_2}

&{CONTROL_3}                                                                                 component=dpad         left=20     top=20        name=Dpad
&{CONTROL_4}                                                                                 component=button       left=300    top=50        name=Button

@{CONTROL_LIST_1}                                                                            &{CONTROL_3}
...                                                                                          &{CONTROL_4}

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4610
${PROJECT_NAME}                                                                              CONSIM_4610
${UI_PROJ_1}                                                                                 ui_proj_1
${UI_PROJ_2}                                                                                 ui_proj_2
${UI_PROJ_3}                                                                                 ui_proj_3
${UI_PAGE_1}                                                                                 page1
${UI_PAGE_2}                                                                                 page2
${UI_PAGE_3}                                                                                 page3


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
    Scroll Element Into View                                                                 ${path}   
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            ${path}    timeout=10s
    Sleep                                                                                    1s
    Click Element                                                                            ${path}


Create UI Project And Add Page
    [Arguments]                                                                              ${project_name}        ${page_name}
    Custom Add UI Project                                                                    sol_name=${project_name}
    Sleep                                                                                    3s
    ${project_node}=    Custom Dynamically Change the XPath
    ...                  ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                  replacing_value={project}    new_value=${project_name}
    Click Element                                                                            xpath:${project_node}
    Sleep                                                                                    2s
    ${project_name}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${project_name}
    Custom Add Page to Project                                                               page_name=${page_name}        project=${project_name}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][UI_Project_title]    timeout=10s
    Log                                                                                      Ui Property Pane is Visible
    Element Should Be Visible                                                                dom:${CCIDE_ShadowRoot}[property_pane]
    

** Test Cases ***
UI Project Linking To User Interface Hardware Part_3
    [Tags]                                                                                   regression    gui_extenders    vm2    run1    tag3
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create SIMPL program With CP4 control system
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s

    #Step 2 - Create multiple UI Project(UI1,UI2,UI3) with multiple contract enabled components in the same solution and save the solution and verify a 
    # toast notification is displayed saying ".chd file is generated" for each project..
    Create UI Project And Add Page                                                           ${UI_PROJ_1}        ${UI_PAGE_1}
    Drag and Drop Components                                                                 @{CONTROL_LIST}
    Sleep                                                                                    5s
    Click On Save in ToolBar Menu
    
    Create UI Project And Add Page                                                           ${UI_PROJ_2}        ${UI_PAGE_2}
    Drag and Drop Components                                                                 @{CONTROL_LIST_1}
    Sleep                                                                                    5s
    Click On Save in ToolBar Menu
    
    Create UI Project And Add Page                                                           ${UI_PROJ_3}        ${UI_PAGE_3}
    Drag and Drop Components                                                                 @{CONTROL_LIST}
    Sleep                                                                                    5s
    Click On Save in ToolBar Menu
    
    #Step 3 - Add TSW-1070 device to SIMPL project and verify if the device is added to the SIMPL project. Click on the device in programming tree. In 
    # properties grid > UI Project > Solution Project > Select UI1 Project and verify GUI Extenders are added under the device TSW-1070..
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


    #Step 5 - Build the SIMPL project and verify the .lpz file is generated without any toast notification or error.
    compile the project                                                                      ${SOLUTION_NAME} 

    #Step 6 -Click on TSW-1070 device in programming tree, In properties grid > UI Project > Solution Project > Select UI2 Project and verify GUI Extenders 
    # are commented out and new GUI extenders are added under the TSW-1070 device.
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
        
    # ${page_xpath}                                                                            Custom Dynamically Change the XPath
    # ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
    # ...                                                                                      replacing_value={page_name}
    # ...                                                                                      new_value=${UI_PAGE_1}

    # ${status}=                                                                               Run Keyword And Return Status
    # ...                                                                                      Element Should Be Visible
    # ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    # IF                                                                                       ${status}==True
    #     Click Element                                                                        ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    #     Sleep                                                                                3s
    # END
    # ${status}=                                                                                Run Keyword And Return Status
    # ...                                                                                      Element Should Be Visible
    # ...                                                                                      ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    # IF                                                                                       ${status}==True
    #     Double Click Element                                                                 ${page_xpath}
    # END
    # ${symbol_is_commented_out_xpath}                                                         Custom Dynamically Change the XPath
    # ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
    # ...                                                                                      replacing_value={logic_name}
    # ...                                                                                      new_value=Keypad
    # Wait Until Element Is Visible                                                            ${symbol_is_commented_out_xpath}    timeout=10s
    # Sleep                                                                                    3s
        
    #Step 7 - Click on TSW-1070 device in programming tree, In properties grid > UI Project > Solution Project > Select UI3 Project and verify old GUI Extenders 
    # are commented out and new GUI extenders are added under the TSW-1070 device..
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Select From List By Label                                                                id=UIProjectSolutionProjectId        ${UI_PROJ_3} 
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
    
    # ${page_xpath}                                                                            Custom Dynamically Change the XPath
    # ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
    # ...                                                                                      replacing_value={page_name}
    # ...                                                                                      new_value=${UI_PAGE_2}
    # ${status}=                                                                               Run Keyword And Return Status
    # ...                                                                                      Element Should Be Visible
    # ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    # IF                                                                                       ${status}==True
    #     Click Element                                                                        ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    #     Sleep                                                                                3s
    # END
    # ${status}=                                                                                Run Keyword And Return Status
    # ...                                                                                      Element Should Be Visible
    # ...                                                                                      ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    # IF                                                                                       ${status}==True
    #     Double Click Element                                                                 ${page_xpath}
    # END
    # ${symbol_is_commented_out_xpath}                                                         Custom Dynamically Change the XPath
    # ...                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
    # ...                                                                                      replacing_value={logic_name}
    # ...                                                                                      new_value=Dpad
    # Wait Until Element Is Visible                                                            ${symbol_is_commented_out_xpath}    timeout=10s
    # Sleep                                                                                    3s
    
    #Step 8 - Click on TSW-1070 device in programming tree, In properties grid > UI Project > Solution Project > Select UI1 Project and verify the commented out 
    # UI1 project GUI extenders are uncommented out.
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
    

    #Step 9 - Compile the entire solution and verify both .ch5z and .lpz is generated.
    compile the project                                                                      ${SOLUTION_NAME}

    


    
    

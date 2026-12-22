*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot

*** Variables ***

&{CONTROL_1}                                                                                 component=toggle             left=20    top=20      name=Toggle
&{CONTROL_2}                                                                                 component=dpad               left=300   top=50      name=Dpad
&{CONTROL_3}                                                                                 component=button_list        left=30   top=300      name=Button List

@{CONTROL_LIST}                                                                              &{CONTROL_1}
...                                                                                          &{CONTROL_2}
...                                                                                          &{CONTROL_3}

&{CONTROL_4}                                                                                 component=keypad             left=20    top=20         name=Keypad
&{CONTROL_5}                                                                                 component=button             left=430   top=50         name=Button
&{CONTROL_6}                                                                                 component=widget_list         left=600   top=150         name=Widget List

@{CONTROL_LIST_1}                                                                            &{CONTROL_4}
...                                                                                          &{CONTROL_5}
...                                                                                          &{CONTROL_6}

@{CONTROL_LIST_2}                                                                            &{CONTROL_5}

&{CONTROL_7}                                                                                 component=widget        left=50   top=550         name=${WIDGET_NAME_1}

@{CONTROL_LIST_3}                                                                            &{CONTROL_7}

&{DEV_CON_1}                                                                                 device=TSW-1060         component=Dpad        signal_name=ABB
&{DEV_CON_2}                                                                                 device=TSW-1070         component=Keypad      signal_name=BBC

@{DEV_CONTROL}                                                                               &{DEV_CON_1}
...                                                                                          &{DEV_CON_2}


@{DEVICE_LIST}                                                                               TSW-1060
...                                                                                          TSW-1070

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4608
${PROJECT_NAME}                                                                              CONSIM_4608

${UI_PROJ_1}                                                                                 ui_proj_1
${UI_PROJ_2}                                                                                 ui_proj_2
${UI_PAGE_1}                                                                                 page1
${UI_PAGE_2}                                                                                 page2
${WIDGET_NAME}                                                                               widget1    
${WIDGET_NAME_1}                                                                             widget2    
${TOAST_MSG_1}                                                                               A new contract file has been created
${TOAST_MSG_2}                                                                               has been updated


** Test Cases ***
UI Project Linking To User Interface Hardware
    [Tags]                                                                                   regression    gui_extenders    vm1    run4    tag1
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create SIMPL program With CP4 control system
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    2s


    #Step 2 - Create multiple UI Project with multiple contract enabled components in the same solution and save the solution and verify a toast notification is 
    # displayed saying ".chd file is generated" for each project.
    Create UI Project And Add Page                                                           ${UI_PROJ_1}        ${UI_PAGE_1}
    Drag and Drop Components                                                                 @{CONTROL_LIST}
    Sleep                                                                                    2s
    Click On Save in ToolBar Menu
    Sleep                                                                                    0.2s
    ${notify_path}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=${TOAST_MSG_1}
    Wait Until Element Is Visible                                                            ${notify_path}          timeout=5s
    
    Create UI Project And Add Page                                                           ${UI_PROJ_2}        ${UI_PAGE_2}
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
    
    ${prg_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_create][ui_page]
    ...                                                                                      replacing_value={project_name}    new_value=${UI_PROJ_2}
    
    ${page2_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${prg_xpath}
    ...                                                                                      replacing_value={page_name}       new_value=${UI_PAGE_2}
    
    
    Double Click Element                                                                     ${page2_xpath}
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
    
    Double Click Element                                                                     ${page2_xpath}
    Sleep                                                                                    2s
    Drag and Drop Components                                                                 @{CONTROL_LIST_3}
    Sleep                                                                                    2s
    


    Click On Save in ToolBar Menu
    Sleep                                                                                    0.2s
    ${notify_path}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=${TOAST_MSG_1}
    Wait Until Element Is Visible                                                            ${notify_path}          timeout=5s
    
    # Create UI Project And Add Page                                                           ui_proj_3        page3
    # Drag and Drop Components                                                                 @{CONTROL_LIST}
    # Sleep                                                                                    5s
    # Click On Save in ToolBar Menu
    
    #Step 3 - In SIMPL Project, Add devices TSW-1070, TST-1080, crestron one by drag and drop or double click.
    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    3s
    Add Devices                                                                              @{DEVICE_LIST}

    #Step 4 - For each added device, click on the device in programming library.
    #Step 5 - From property grid of device in UI Project section, Select differrent project for different devices. (for example: TSW-1070: UI1, TST-1080: UI2, 
    # Crestron one: UI3). Verify GUI extenders are added under each device.
    FOR    ${index}    ${device}    IN ENUMERATE    @{DEVICE_LIST}    start=1
        ${device_name_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device}
    
        Double Click Element                                                                 ${device_name_xpath}
        Sleep                                                                                3s
        Click Element                                                                        ${device_name_xpath}
        Sleep                                                                                3s
        ${combined_string}=    Set Variable                                                  ui_proj_${index}
        Select From List By Label                                                            id=UIProjectSolutionProjectId        ${combined_string}
        Sleep                                                                                3s
        Capture Page Screenshot
        Sleep                                                                                3s
        Close Device Logic Module
    END

    #Step 6 - Give valid signal names and finish necessary programming for all the GUI Extenders.
    FOR    ${index}    ${dev}    IN ENUMERATE    @{DEV_CONTROL}    start=1 
        ${device}=        Set Variable                                                       ${dev['device']}
        ${component}=             Set Variable                                               ${dev['component']}
        ${signal_mame}=             Set Variable                                             ${dev['signal_name']}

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
        ${combined_string}=    Set Variable                                                  page${index}
        ${page_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
        ...                                                                                  replacing_value={page_name}
        ...                                                                                  new_value=${combined_string}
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
        Sleep                                                                                1s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                1s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                1s
        Verify Device Logic Module Is Open Using Context Menu                                ${component}       ${component}
        Select Signal On A Logic                                                             ${component}        I1L7
        Sleep                                                                                1s 
        Add Signal name to Logic                                                             ${component}        O1L8        ${signal_mame}
        Sleep                                                                                1s
        Close Device Logic Module
        Sleep                                                                                1s
        Double Click Element                                                                 ${device_name_xpath}
        Verify Device Logic Module Is Open using Double Click                                ${device}        ${device}
        Sleep                                                                                1s
        Add Signal name to Logic                                                             ${device}        I1L1        ${signal_mame}
        Sleep                                                                                1s
        ${color}                                                                             Get Color Of the Text    Digital
        Should Be Equal As Strings                                                           ${color}     rgba(0, 0, 0, 1) 
        Sleep                                                                                1s
        Close Device Logic Module
        Sleep                                                                                1s
    END


    #Step 7 - Compile the SIMPL Project and verify .lpz file is generated.
    compile the project                                                                      ${SOLUTION_NAME}
    
    #Step 8 - Manually delete chd file from all UI project output folder
    

    #Step 9 - Build the SIMPL project and verify the .lpz file is generated without any toast notification or error.
    compile the project                                                                      ${SOLUTION_NAME}
    

    #Step 10 - Close the solution and reopen the solution a toast notification should be shown for .chd file cannot be found.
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
    
    #Step 11 - Click on the TSW-1070, TST-1080 and crestron one devices, In properties grid change the Solution Project to None and verify the GUI extenders are 
    # commented out or not.
    FOR        ${index}    ${dev}    IN ENUMERATE    @{DEV_CONTROL}    start=1    
        ${device}=        Set Variable                                                       ${dev['device']}
        ${component}=             Set Variable                                               ${dev['component']}
        
        ${device_name_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device}
    
        Double Click Element                                                                 ${device_name_xpath}
        Sleep                                                                                3s
        Click Element                                                                        ${device_name_xpath}
        Sleep                                                                                3s
        Select From List By Label                                                            id=UIProjectSolutionProjectId        None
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
        
        ${combined_string}=    Set Variable                                                  page${index}
        ${page_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
        ...                                                                                  replacing_value={page_name}
        ...                                                                                  new_value=${combined_string}
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
        IF                                                                                   ${status}==True
            Click Element                                                                    ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
            Sleep                                                                            3s
        END
        Sleep                                                                                2s
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
        IF                                                                                   ${status}==True
            Double Click Element                                                             ${page_xpath}
        END
        
        ${symbol_is_commented_out_xpath}                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
        ...                                                                                  replacing_value={logic_name}
        ...                                                                                  new_value=${component}
        Wait Until Element Is Visible                                                        ${symbol_is_commented_out_xpath}    timeout=10s
        Sleep                                                                                3s
        Close Device Logic Module
    END


    #Step 12 - Change the Solution project to the respective UI Projects for all the devices and verify the commented out GUI extenders are uncommented again.
    FOR    ${index}    ${dev_list}    IN ENUMERATE    @{DEV_CONTROL}    start=1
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
        ${combined_string}=    Set Variable                                                  ui_proj_${index}
        Select From List By Label                                                            id=UIProjectSolutionProjectId        ${combined_string}
        Sleep                                                                                3s
        Capture Page Screenshot
        Sleep                                                                                3s
        ${symbol_is_commented_out_xpath}                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
        ...                                                                                  replacing_value={logic_name}
        ...                                                                                  new_value=${component}
        Wait Until Element Is Not Visible                                                    ${symbol_is_commented_out_xpath}    timeout=10s
        Sleep                                                                                3s
        Close Device Logic Module
    END


    #Step 13 - Verify the user is able to delete the GUI Extenders both commented out GUI extenders and the ones that are newly added.
    

    #Step 14 - Make some changes in the UI Projects ex: Add another component with contract, delete a component with contract. Verify a toast notification is shown 
    # for GUI extenders have been updated and also .chd file is updated.
    ${project_name}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${UI_PROJ_1} 
    
    Wait Until Element Is Visible                                                            ${project_name}    timeout=5s
    Click Element                                                                            ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    Sleep                                                                                    3s
    Scroll Project Explorer Container
    ${page_template}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_create][ui_page]
    ...                                                                                      replacing_value={project_name}    new_value=${UI_PROJ_1}
    ${page1_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${page_template}
    ...                                                                                      replacing_value={page_name}    new_value=${UI_PAGE_1}
    Wait Until Keyword Succeeds                                                              3x    1s    Open UI Page And Wait For Canvas    ${page1_xpath}
    ${component}                                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[component_property][select_component]
    ...                                                                                      replacing_value={component}
    ...                                                                                      new_value=Dpad
    Select Frame                                                                             ${CCIDE_Locators}[component_property][iframe_canvas]
    Wait Until Element Is Visible                                                            ${component}   timeout=5s
    Click Element                                                                            ${component}
    Sleep                                                                                    3s
    SeleniumLibrary.Press Keys                                                               ${component}        DELETE
    #Click Element                                                                            ${CCIDE_Locators}[component_property][delete_component]
    Sleep                                                                                    3s
    Unselect Frame
    Click On Save in ToolBar Menu
    Sleep                                                                                    0.2s
    ${notify_path}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=${TOAST_MSG_2}
    Wait Until Element Is Visible                                                            ${notify_path}          timeout=5s
    

    #Step 15 - Compile the entire solution and verify both .ch5z and .lpz is generated.
    compile the project                                                                      ${SOLUTION_NAME}

*** Keywords ***
Open UI Page And Wait For Canvas
    [Arguments]    ${page_xpath}
    Unselect Frame
    Wait Until Element Is Visible    ${page_xpath}    timeout=10s
    Scroll Element Into View    ${page_xpath}
    Safe Double Click Element    ${page_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[component_property][iframe_canvas]    timeout=10s
    

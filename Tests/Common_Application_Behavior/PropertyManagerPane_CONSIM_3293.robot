*** Settings ***

Resource                                                                                     Resources/Helper/Helpers.robot



*** Variables ***
@{logicLists}                                                                                Analog Buffer    Memory Interlock    Analog Initialize
@{deviceLists}                                                                               TSW-1070    TSW-1070    TSW-1070        

@{MODULE_NAMES}                                                                              12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)
...                                                                                          1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                                          50 Button Sequencer v2 (cm)
...                                                                                          AAS Hardware Interface For Four Zones v1.3 (cm)

&{CONTROL_1}                                                                                 component=button         left=5    top=5          name=Button
&{CONTROL_2}                                                                                 component=slider         left=15    top=50        name=Slider
&{CONTROL_3}                                                                                 component=toggle         left=25    top=100       name=Toggle
&{CONTROL_4}                                                                                 component=text_input     left=35   top=5          name=Textinput
&{CONTROL_5}                                                                                 component=signal_gauge   left=45   top=50         name=Signal Gauge
&{CONTROL_6}                                                                                 component=widget_list    left=55   top=100        name=Widget List

@{CONTROL_LIST}                                                                              &{CONTROL_1}
...                                                                                          &{CONTROL_2}
...                                                                                          &{CONTROL_3}
...                                                                                          &{CONTROL_4}
...                                                                                          &{CONTROL_5}
...                                                                                          &{CONTROL_6}

${CONTROL_SYSTEM}                                                                            MC4
${SOLUTION_NAME}                                                                             CONSIM_3293
${PROJECT_NAME}                                                                              CONSIM_3293

*** Test Cases ***

Property Manager Pane Validation

    [Tags]                                                                                   regression    common_application_behavior    vm2    run3    tag1


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system MC4

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    
    Sleep                                                                                    10s

    #Step 2 - Check in UI Editor component panes
    Custom Add UI Project                                                                    sol_name=propmgrui

    Sleep                                                                                    5s

    Custom Add Page to Project                                                               page_name=propgui        project=${CCIDE_Locators}[solution_explorer][details][UI_Project_title]
    
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][UI_Project_title]    timeout=10s
    Log                                                                                      Ui Property Pane is Visible

    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    # # Step 3 - Check in simpl program panes with scrolling of property tab

    ${project_xpath}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}    new_value=${PROJECT_NAME}
    Click Element                                                                            xpath:${project_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    # #Step 4 - Check in Simpl program solution explorer with scrolling of property tab
    Sleep                                                                                    5s
    
    ${harware_btn}                                                                           Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
        ...                                                                                  replacing_value={control_system-name}
        ...                                                                                  new_value=MC4

    Click Element                                                                            ${harware_btn}
    Sleep                                                                                    5s
    ${harware_expand}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_button]
        ...                                                                                  replacing_value={control_system-name}
        ...                                                                                  new_value=MC4
    
    Expand Hardware Section
    Sleep                                                                                    5s
    #Element Should Be Visible                                                                ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
    

    # #Step 5 - Check when simpl detail view is maximized
    Click Element                                                                            dom:${CCIDE_ShadowRoot}[maximize_editor]

    Wait Until Element Is Visible                                                            dom:${CCIDE_ShadowRoot}[minimize_editor]        timeout=10s

    Click Element                                                                            dom:${CCIDE_ShadowRoot}[minimize_editor]

    Wait Until Element Is Visible                                                            dom:${CCIDE_ShadowRoot}[maximize_editor]        timeout=10s

    # #Step 6 - Check when property manager is open change from ui project to simpl program
    ${project_tab_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...                                                                                      replacing_value={project}    new_value=propgui
    Click Element                                                                            xpath:${project_tab_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    ${project_tab_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...                                                                                      replacing_value={project}    new_value=${PROJECT_NAME}
    Click Element                                                                            xpath:${project_tab_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    #Step 7 - Check with 3 logics, 3 modules and 3 devices

    #FOR    ${logicName}    IN    @{logicLists}
    Add Logic using Double Click                                                             @{logicLists}

    #END

    Add Modules                    @{MODULE_NAMES}
        
    Add Devices                    @{deviceLists} 

    #Step 8 - Check with Buttons, Slider, Textbox, Widgetlist,signal gauge,toggle
    ${project_tab_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...                                                                                      replacing_value={project}    new_value=propgui
    Click Element                                                                            xpath:${project_tab_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    FOR    ${control}    IN    @{CONTROL_LIST}
        ${component}=        Set Variable                                                    ${control['component']}

        ${left}=             Set Variable                                                    ${control['left']}

        ${top}=              Set Variable                                                    ${control['top']}
    
        ${name}=             Set Variable                                                    ${control['name']}
        
        DragNDrop Component Onto Canvas                                                      component=${component}  left=${left}  top=${top}
        Sleep                                                                                5s

        ${elem}=                                                                             Get WebElement        ${CCIDE_Locators}[component_property][settings_input_values]
        ${ctl_name}=                                                                         SeleniumLibrary.Get Value        ${elem}
        Log                                                                                  ${ctl_name}
        Should Be Equal As Strings                                                           ${ctl_name}    ${name}    
   
    
    END

    #Step 9 - Switch between them multiple times and check property manager

    ${project_tab_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...                                                                                      replacing_value={project}    new_value=${PROJECT_NAME}
    Click Element                                                                            xpath:${project_tab_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    ${project_tab_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...                                                                                      replacing_value={project}    new_value=propgui
    Click Element                                                                            xpath:${project_tab_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    ${project_tab_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...                                                                                      replacing_value={project}    new_value=${PROJECT_NAME}
    Click Element                                                                            xpath:${project_tab_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    ${project_tab_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...                                                                                      replacing_value={project}    new_value=propgui
    Click Element                                                                            xpath:${project_tab_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    ${project_tab_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...                                                                                      replacing_value={project}    new_value=${PROJECT_NAME}
    Click Element                                                                            xpath:${project_tab_xpath}
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    #Step 10 - Check when Simpl program panes are docked
    #Step 11 - Check when Simpl program panes are undocked
    Check Able to Pin and Unpin The Device Manager Panes

    #Step 12 - Check when simpl program panes are having default layout

    Sleep                                                                                    5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                    4s
    
    Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[property_pane]

    ${harware_btn}                                                                           Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
        ...                                                                                  replacing_value={control_system-name}
        ...                                                                                  new_value=MC4
        
    Click Element                                                                            ${harware_btn}
    Sleep                                                                                    5s
    ${harware_expand}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_button]
        ...                                                                                  replacing_value={control_system-name}
        ...                                                                                  new_value=MC4
    
    Expand Hardware Section
    Sleep                                                                                    5s
    #Element Should Be Visible                                                                ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]

    #Step 13 - check when user changes Simpl program layaout
    
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Sleep                                                                                    5s
    Wait Until Element Is Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][view][programming]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][programming]
    Sleep                                                                                    5s
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][all]

    #Check EULA File Exists in the system
    Check EULA File Exists

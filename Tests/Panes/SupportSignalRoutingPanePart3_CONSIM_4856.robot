*** Settings ***
Resource                                                                                          Resources/Helper/Helpers.robot
Resource                                                                                          Resources/Keywords/SignalRoutingPane.robot



*** Variables ***

@{LOGICS_LIST}                                                                                    Analog Buffer
...                                                                                               Analog Flip
...                                                                                               AND
...                                                                                               Toggle
...                                                                                               Delay
...                                                                                               When
...                                                                                               Stepper with Progress & Reset

@{MODULE_NAMES}                                                                                   Analog to Digital Pulses (2 digits) v1.1 (cm)
...                                                                                               System Conduit v1.0 (cm)
...                                                                                               MODEM (cm)
...                                                                                               Analog to Serial v1.0 (cm)
...                                                                                               Address Book Manager v1.0.0 (cm)
...                                                                                               Animator v1.1 (cm)            

@{DEVICE_LIST}                                                                                    TSW-1070
...                                                                                               XPanel

@{STEP4_DEVICE_LIST}                                                                              TSW-1070

&{CONTROL_1}                                                                                     component=keypad         left=20        top=20        name=Keypad
&{CONTROL_2}                                                                                     component=button         left=350       top=50        name=Button
&{CONTROL_3}                                                                                     component=widget_list         left=450       top=200       name=Widget List

@{CONTROL_LIST}                                                                                  &{CONTROL_1}
...                                                                                              &{CONTROL_2}

@{CONTROL_LIST_1}                                                                                &{CONTROL_3}

&{WIDGET_BUTTON}                                                                                 component=button         left=20        top=20        name=Button
@{WIDGET_CONTROL_LIST}                                                                           &{WIDGET_BUTTON}
${WIDGET_NAME}                                                                                   widget1
${WIDGET_ITEM}                                                                                   Items[0]
${CHD_RENAMED_SIGNAL}                                                                            CHD_RENAMED_SIGNAL
${CHD_SIGNAL_COMMENT}                                                                            CHD_SIGNAL_COMMENT

${UI_PROJ_1}                                                                                     ui_proj_1
${UI_PAGE_1}                                                                                     page1
${TOAST_MSG_1}                                                                                   A new contract file has been created
${TOAST_MSG_2}                                                                                   has been updated

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_4856
${PROJECT_NAME}                                                                                   CONSIM_4856

*** Test Cases ***
Support Signal Routing Pane Part3

    [Tags]                                                                                        regression    panes    vm1    run4    known_failure_2026_09_25    tag3
    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Launch SIMPL Windows and create a new solution with a SIMPL Project, filling in all required project details.

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution

    #Step 2 - Navigate to the device section. . Click on Slot which has Ethernet Devices. In the device selection dialog under 
    # programming, locate and select TSW-1070.Double-click the selected device to add it to the list of hardware [ add 5 devices minimum]
    Add Devices                                                                                   @{DEVICE_LIST}
    
    #Step3 - Navigate to Programming, add logic and module'. Double-click the selected logic and module to add it to the list of logics 
    # and modules. Expand the Logic, and double click on added logic and module to open [add minimum 5 of each]. 
    # Modules with/without parameters: Analog to Digital Pulses (2 digits) v1.1, System Conduit v1.0 (cm), MODEM (cm), 
    # Analog to Serial v1.0 (cm), Address Book Manager v1.0.0 (cm), Animator v1.1 (cm). Logics with/without parameters: Analog Buffer, 
    # Analog Flip, AND, Toggle, Delay, When, Stepper with Progress and Reset
    Add Logic using Double Click                                                                  @{LOGICS_LIST}
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #Step 4 - Program all four types of signals i.e. digital, analog, serial and ambiguous signal using Ctrl+Shift+H. Also check that 
    # programming is retained after different actions are performed like opening and closing of symbol, solution.
    Program Signal Names For Symbols                                                              @{STEP4_DEVICE_LIST}
    Click On Save in ToolBar Menu
    Sleep                                                                                         0.2s
    ${detail_status}=                                                                             Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${detail_status}==True
        Close Device Logic Module
    END
    Sleep                                                                                         0.5s
    Verify Signal Names Added In All Tabs For Symbol                                              symbol_name=TSW-1070
    
    Close Solution With Save
    Sleep                                                                                         3s
    Open Solution From MRU    ${SOLUTION_NAME}    
    Sleep                                                                                         5s
    
    ${hardware_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                           replacing_value={control_system-name}
    ...                                                                                           new_value=${CONTROL_SYSTEM}
    
    ${HW_togg_xpath}=                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    ...                                                                                           replacing_value={control_system-name}
    ...                                                                                           new_value=${CONTROL_SYSTEM}
    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${HW_togg_xpath}                                                                                                           
    IF                                                                                            ${status}==True
        Double Click Element                                                                      ${hardware_xpath}
    END
    Sleep                                                                                         1s
        
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_device_togl_right]                                                                                                           
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_device_togl_right]
    END
    Sleep                                                                                         1s
    Verify Signal Names Added In All Tabs For Symbol                                              symbol_name=TSW-1070
        

    ${dev_name_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=TSW-1070

    Wait Until Element Is Visible                                                                 ${dev_name_xpath}    timeout=10s
    Scroll Element Into View                                                                      ${dev_name_xpath}
    Sleep                                                                                         1s
    Double Click Element                                                                          ${dev_name_xpath}
    Sleep                                                                                         1s
    ${din_text1}=                                                                                 Get Signal Text    name=TSW-1070    signal_side=I1L1
    Sleep                                                                                         0.5s                
    ${din_text2}=                                                                                 Get Signal Text    name=TSW-1070    signal_side=I1L2
    Sleep                                                                                         0.5s                
    ${dout_text1}=                                                                                Get Signal Text    name=TSW-1070    signal_side=O1L1
    Sleep                                                                                         0.5s                
    ${dout_text2}=                                                                                Get Signal Text    name=TSW-1070    signal_side=O1L2
    Sleep                                                                                         0.5s                
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][signal_analog_button]  
    ${ain_text1}=                                                                                 Get Signal Text    name=TSW-1070    signal_side=I2L1
    Sleep                                                                                         0.5s                
    ${aout_text1}=                                                                                Get Signal Text    name=TSW-1070    signal_side=O2L1
    Sleep                                                                                         0.5s                
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][signal_serial_button]
    Sleep                                                                                         0.5s
    ${detail_status}=                                                                             Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${detail_status}==True
        Close Device Logic Module
    END
    Sleep                                                                                         0.5s

    Route The Signal                                                                              Analog Buffer    I1L1    ${din_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text1}    2
    
    Route The Signal                                                                              Analog Buffer    I1L2    ${ain_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${ain_text1}    2
    
    Route The Signal                                                                              Analog Buffer    O1L1    ${aout_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Source    ${aout_text1}    2
    
    Route The Signal                                                                              Toggle    I1L1    ${din_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text1}    3
    
    Route The Signal                                                                              Toggle    I1L2    ${din_text2}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text2}    2
    
    Route The Signal                                                                              Toggle    O1L1    ${dout_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Source    ${dout_text1}    2
    
    Route The Signal                                                                              Analog Flip    I1L1    ${ain_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${ain_text1}    3
    
    Route The Signal                                                                              Analog Flip    O1L1    ${ain_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Source    ${ain_text1}    1
    
    Route The Signal                                                                              Animator    O1L1    ${ain_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Source    ${ain_text1}    2
    
    Route The Signal                                                                              Animator    I1L1    ${din_text1}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text1}    4
    
    Route The Signal                                                                              Animator    I1L2    ${din_text2}
    Verify Signal detail and row count on Signal Routing Pane                                     Dest    ${din_text2}    3
    
    #Step 5 - Create a UI Project in the same solution with multiple components with multiple contracts enabled.
    Create UI Project And Add Page                                                                ${UI_PROJ_1}        ${UI_PAGE_1}
    Drag and Drop Components                                                                      @{CONTROL_LIST}
    Sleep                                                                                         5s
    Click On Save in ToolBar Menu

    #Step 6 - In SIMPL project, click on TSW-1070 device in programming tree and in Properties grid > UI Project >
    # In Solution Project : Select the UI Project that was just created. Verify GUI Extenders are added under the device TSW-1070.
    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    3s
    Add Device                                                                               TSW-1070        1
    Sleep                                                                                    3s
    ${device_name_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    1s
    ${din_text1}=                                                                            Get Signal Text    name=TSW-1070    signal_side=I1L1
    ${din_text2}=                                                                            Get Signal Text    name=TSW-1070    signal_side=I1L2
    ${dout_text1}=                                                                           Get Signal Text    name=TSW-1070    signal_side=O1L1
    ${dout_text2}=                                                                           Get Signal Text    name=TSW-1070    signal_side=O1L2
    Sleep                                                                                    1s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    3s
    Select From List By Label                                                                id=UIProjectSolutionProjectId        ${UI_PROJ_1}
    Sleep                                                                                    3s
    ${gui_extenders_visible}=                                                                Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]
    Should Be True                                                                           ${gui_extenders_visible}
    Close Device Logic Module

    #Step 7 - Open detailed view of any of the GUI Extender and click on the digital input signal and route all the signals.
    # Check the signals routing in Signal Routing Pane when sync is enabled.
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]    timeout=10s
    ${gui_toggle_visible}=                                                                   Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    IF                                                                                       ${gui_toggle_visible}==True
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    END

    ${page_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
    ...                                                                                      replacing_value={page_name}
    ...                                                                                      new_value=${UI_PAGE_1}
    Wait Until Element Is Visible                                                            ${page_xpath}    timeout=10s
    ${page_toggle_visible}=                                                                  Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    IF                                                                                       ${page_toggle_visible}==True
        Double Click Element                                                                 ${page_xpath}
    END
    
    ${component_xpath}=                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Keypad
    Wait Until Element Is Visible                                                            ${component_xpath}          timeout=10s
    Open Context Menu                                                                        ${component_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 Keypad        O1L7
    Add Signal name to Logic                                                                 Keypad        O1L8        ${dout_text1}
    Verify Signal detail and row count on Signal Routing Pane                                Source    ${dout_text1}    3
    Sleep                                                                                    0.5s
    
    Add Signal name to Logic                                                                 Keypad        O1L9        ${dout_text2}
    Verify Signal detail and row count on Signal Routing Pane                                Source    ${dout_text2}    2
    Sleep                                                                                    0.5s
    
    Add Signal name to Logic                                                                 Keypad        O1LA        ${din_text1}
    Verify Signal detail and row count on Signal Routing Pane                                Source    ${din_text1}    1
    Sleep                                                                                    0.5s
    
    Sleep                                                                                    0.5s
    Safe Close Detail Pane
    Sleep                                                                                    0.5s
    
    #Step 8 - Rename the signals and check the names in the pane.
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    1s
    Search And Replace Within Symbol Using Context Menu                                      TSW-1070    O1L2    ${dout_text2}    REPLACED_DIGITAL_OUTPUT_JOIN_2
    ${dev_sig_after_sr}=                                                                     Get Signal Text    name=TSW-1070    signal_side=O1L2
    Should Be Equal As Strings                                                               ${dev_sig_after_sr}    REPLACED_DIGITAL_OUTPUT_JOIN_2
    
    Open Signal Routing Pane With Shortcut
    ${sig_detail_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signal_routing][signal_detail]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${dev_sig_after_sr}
    Wait Until Keyword Succeeds                                                              10s    500ms    Element Should Be Visible    ${sig_detail_xpath}
    Verify Signal detail and row count on Signal Routing Pane                                Source    ${dev_sig_after_sr}    2
    Safe Close Detail Pane

    #Step 9 - Remove the .chd and check the sync in pane.
    # Delete the .chd from the SIMPL project's guiex folder on disk; the GUI must keep working afterwards.
    ${solutions_root}=                                                                       Get User Solutions Directory
    ${chd_file}=                                                                             Join Path    ${solutions_root}    ${SOLUTION_NAME}    ${PROJECT_NAME}    guiex    ${UI_PROJ_1}.chd
    ${chd_backup}=                                                                           Join Path    ${TEMPDIR}    ${SOLUTION_NAME}_${UI_PROJ_1}.chd
    File Should Exist                                                                        ${chd_file}
    Copy File                                                                                ${chd_file}    ${chd_backup}
    Remove File                                                                              ${chd_file}
    File Should Not Exist                                                                    ${chd_file}
    Sleep                                                                                    3s
    Open Symbol Signal In Signal Routing Pane                                                TSW-1070    O1L1
    Signal Routing Rows Should Contain                                                       /TSW-1070/
    ${rows_after_chd_delete}=                                                                Get Signal Routing Rows Text
    Log                                                                                      Pane rows after deleting ${chd_file}: ${rows_after_chd_delete}
    Element Should Be Visible                                                                ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]
    Page Should Not Contain Element                                                          xpath://div[contains(@class,'k-notification-error')]
    Safe Close Detail Pane

    #Step 10 - Re-add th .chd file, try renaming it with comments and check the same in Pane.
    Copy File                                                                                ${chd_backup}    ${chd_file}
    File Should Exist                                                                        ${chd_file}
    Remove File                                                                              ${chd_backup}
    Open GUI Extender Detail                                                                 Keypad
    Select Signal On A Logic                                                                 Keypad        O1L7
    Add Signal name to Logic                                                                 Keypad        O1L8        ${CHD_RENAMED_SIGNAL}
    Add Comment To Signal On Open Symbol                                                     Keypad        O1L8        ${CHD_SIGNAL_COMMENT}
    Select Signal On A Logic                                                                 Keypad        O1L7
    Select Signal On A Logic                                                                 Keypad        O1L8
    Open Signal Routing Pane With Shortcut
    Wait Until Keyword Succeeds                                                              10s    1s    Signal Routing Detail Should Contain    : ${CHD_RENAMED_SIGNAL}
    Signal Routing Rows Should Contain                                                       /Keypad/
    Signal Routing Rows Should Contain                                                       ${CHD_SIGNAL_COMMENT}
    Safe Close Detail Pane

    #Step 11 - Try to change the widget/elements name [ex-button, keypad etc] and same gets sync in signal routing pane.
    ${project_name}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${UI_PROJ_1} 
    
    Scroll Project Explorer Container
    Wait Until Element Is Visible                                                            ${project_name}    timeout=5s
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    IF   ${stat}==True
        Click Element                                                                        ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    END
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            //span[text()='${UI_PAGE_1}']    timeout=5s
    Double Click Element                                                                     //span[text()='${UI_PAGE_1}']
    Sleep                                                                                    3s
    ${component}                                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[component_property][select_component]
    ...                                                                                      replacing_value={component}
    ...                                                                                      new_value=Keypad
    Select Frame                                                                             ${CCIDE_Locators}[component_property][iframe_canvas]
    Wait Until Element Is Visible                                                            ${component}   timeout=5s
    Click Element                                                                            ${component}
    Sleep                                                                                    1s
    Unselect Frame
    Sleep                                                                                    1s
    Clear Element Text                                                                       ${CCIDE_Locators}[component_property][componentname_input]
    Input Text                                                                               ${CCIDE_Locators}[component_property][componentname_input]        Keypad_New
    SeleniumLibrary.Press Keys                                                               ${None}        ENTER
    Sleep                                                                                    1s
    Click On Save in ToolBar Menu
    Sleep                                                                                    0.2s
    ${notify_path}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=${TOAST_MSG_2}
    Wait Until Element Is Visible                                                            ${notify_path}          timeout=5s
    
    # Give the rename time to propagate from the UI Editor component to the underlying
    # SIMPL logic/device entry (Solution Explorer + Signal Routing pane) before navigating away.
    Sleep                                                                                    3s
    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    1s
    ${comp_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=KeypadKeypad_New
    
    # NOTE: previously this referenced the stale ${component_xpath} variable (set earlier in this
    # test for the pre-rename "Keypad" node) instead of the freshly computed ${comp_xpath} above.
    # It happened to still resolve to the same element because "Keypad" is a substring of
    # "KeypadKeypad_New", but using the correct variable is still the right fix.
    Wait Until Element Is Visible                                                            ${comp_xpath}          timeout=10s
    Open Context Menu                                                                        ${comp_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 Keypad        O1L7
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 Keypad        O1L8
    Sleep                                                                                    1s
    Verify Signal Routing Table Column Data                                                  KeypadKeypad_New    2
    
    #Step 12 - Add a Widget List Item GUI Extender to a touch panel. Route signals to it. Open Signal Routing Pane Ã¢â€ â€™ verify Widget List 
    # Item signals appear. Use Go To button to navigate to the Widget List Item symbol.
    ${project_name}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${UI_PROJ_1} 
    
    Scroll Project Explorer Container
    Wait Until Element Is Visible                                                            ${project_name}    timeout=5s
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    IF   ${stat}==True
        Click Element                                                                        ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    END
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            //span[text()='${UI_PAGE_1}']    timeout=5s
    # A Widget List only produces a Widget List Item extender once a widget is assigned to it.
    Custom Add Widget to Project                                                             ${WIDGET_NAME}        ${UI_PROJ_1}
    Drag and Drop Components                                                                 @{WIDGET_CONTROL_LIST}
    Sleep                                                                                    2s
    Scroll Project Explorer Container
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    IF   ${stat}==True
        Click Element                                                                        ${project_name}//parent::div/preceding-sibling::span[contains(@class,'right')]
    END
    Sleep                                                                                    2s
    ${ui_page_xpath}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_create][ui_page]
    ...                                                                                      replacing_value={project_name}    new_value=${UI_PROJ_1}
    ${ui_page_xpath}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${ui_page_xpath}
    ...                                                                                      replacing_value={page_name}       new_value=${UI_PAGE_1}
    Double Click Element                                                                     ${ui_page_xpath}
    Sleep                                                                                    3s
    Drag and Drop Components                                                                 @{CONTROL_LIST_1}
    Sleep                                                                                    2s
    ${widget_list_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[component_property][select_component]
    ...                                                                                      replacing_value={component}
    ...                                                                                      new_value=Widget List
    Select Frame                                                                             ${CCIDE_Locators}[component_property][iframe_canvas]
    Wait Until Element Is Visible                                                            ${widget_list_xpath}   timeout=5s
    Click Element                                                                            ${widget_list_xpath}
    Unselect Frame
    Sleep                                                                                    1s
    Select From List By Label                                                                ${CCIDE_Locators}[component_property][widget_select]        ${WIDGET_NAME}
    Sleep                                                                                    1s
    Click On Save in ToolBar Menu
    Sleep                                                                                    2s
    # Global Contract makes the widget's signals available on the touch panel's GUI extenders.
    Double Click Element                                                                     xpath://span[text()='${WIDGET_NAME}']
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[component_property][widget_global_contract]    timeout=10s
    Select From List By Label                                                                ${CCIDE_Locators}[component_property][widget_global_contract]        true
    Sleep                                                                                    1s
    Click On Save in ToolBar Menu
    Sleep                                                                                    3s

    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    2s
    Expand GUI Extender Tree
    ${widget_item_xpath}=                                                                    Set Variable    //div[contains(@class,'project-workspace-item') and contains(@id,': ${WIDGET_ITEM}')]
    Wait Until Element Is Visible                                                            ${widget_item_xpath}    timeout=10s
    ${widget_listed}=                                                                        Run Keyword And Return Status    Element Should Be Visible
    ...                                                                                      xpath://div[contains(@class,'project-workspace-item') and contains(@id,': ${WIDGET_NAME}')]
    IF    not ${widget_listed}
        Relink TSW UI Project
        Expand GUI Extender Tree
    END
    Safe Close Detail Pane
    ${routed_extender}=                                                                      Name First Editable Signal Of Widget Extender    ${din_text2}
    Open Signal Routing Pane With Shortcut
    Wait Until Keyword Succeeds                                                              10s    1s    Signal Routing Detail Should Contain    : ${din_text2}
    Signal Routing Rows Should Contain                                                       /${routed_extender}/
    ${widget_in}=                                                                            Set Variable    ${din_text2}
    # Go To from the TSW-1070 view must navigate to the (closed) widget extender symbol.
    Run Keyword And Ignore Error                                                             Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Open Symbol Signal In Signal Routing Pane                                                TSW-1070    I1L2
    Wait Until Keyword Succeeds                                                              10s    1s    Signal Routing Detail Should Contain    : ${widget_in}
    Ensure Signal Routing Checkbox Unchecked                                                 ${CCIDE_Locators}[signal_routing][do_not_go_to_symbol_checkbox]
    ${widget_item_row}=                                                                      Set Variable
    ...                                                                                      xpath:${CCIDE_Locators}[signal_routing][pane_container]//tr[@role='row' and .//td[@data-col-index='2']//span[contains(normalize-space(.),'${routed_extender}')]]
    Wait Until Element Is Visible                                                            ${widget_item_row}    timeout=10s
    Click Element                                                                            ${widget_item_row}
    Wait Until Element Is Enabled                                                            ${CCIDE_Locators}[signal_routing][goto_button]    timeout=10s
    Execute Javascript                                                                       document.querySelectorAll('.k-notification .k-notification-close-action, .k-notification .k-i-x, .k-notification .k-svg-i-x').forEach(function(x){ x.click(); });
    Wait Until Keyword Succeeds                                                              20s    2s    Click Element    ${CCIDE_Locators}[signal_routing][goto_button]
    Wait Until Element Is Visible                                                            xpath://div[contains(@title,'${routed_extender}')]//ancestor::div[contains(@id,'DefaultSymbol')]    timeout=10s

    #Step 13 - Open Signal Routing Pane with GUI Extender signals visible. Type a GUI Extender signal name in the Search box. Try 
    # asterisk wildcard search (*Volume). Copy-paste a GUI Extender signal name into search.
    Open Signal Routing Pane With Shortcut
    # The dropdown is virtualised, so use the whole name as the prefix to keep the match in the rendered rows.
    ${widget_prefix}=                                                                        Set Variable    ${widget_in}
    Type In Signal Routing Search                                                            ${widget_prefix}
    @{prefix_results}=                                                                       Signal Routing Search Results Should All Contain    ${widget_prefix}    prefix_only=${True}
    ${prefix_names}=                                                                         Catenate    SEPARATOR=,    @{prefix_results}
    Should Contain                                                                           ${prefix_names}    ${widget_in}::
    Clear Signal Routing Search
    ${widget_suffix}=                                                                        Get Substring    ${widget_in}    3
    Type In Signal Routing Search                                                            *${widget_suffix}
    @{wildcard_results}=                                                                     Signal Routing Search Results Should All Contain    ${widget_suffix}
    ${wildcard_names}=                                                                       Catenate    SEPARATOR=,    @{wildcard_results}
    Should Contain                                                                           ${wildcard_names}    ${widget_in}::
    Clear Signal Routing Search
    # Copy the shared signal name from TSW-1070's inline editor and paste it into Search.
    Open Symbol Signal In Signal Routing Pane                                                TSW-1070    I1L2
    Double Click Element                                                                     xpath://div[contains(@title,'TSW-1070')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'I1L2')]
    Sleep                                                                                    1s
    SeleniumLibrary.Press Keys                                                               ${None}    CTRL+a
    SeleniumLibrary.Press Keys                                                               ${None}    CTRL+c
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    Sleep                                                                                    0.5s
    Clear Element Text                                                                       ${SR_SEARCH_BOX}
    Click Element                                                                            ${SR_SEARCH_BOX}
    SeleniumLibrary.Press Keys                                                               ${SR_SEARCH_BOX}    CTRL+v
    Wait Until Element Is Visible                                                            ${SR_SEARCH_GRID}    timeout=10s
    ${pasted_name}=                                                                          Get Value    ${SR_SEARCH_BOX}
    Should Be Equal                                                                          ${pasted_name}    ${widget_in}
    Signal Routing Search Results Should All Contain                                         ${widget_in}
    Clear Signal Routing Search
    Safe Close Detail Pane


*** Keywords ***
Relink TSW UI Project
    [Documentation]    Re-selects the UI project on TSW-1070 so newly global widgets show up as GUI extenders.
    ${tsw_xpath}=                                                                            Set Variable    xpath:(//div[contains(@class,'project-workspace-item') and contains(@id,': TSW-1070')])[1]
    Scroll Element Into View                                                                 ${tsw_xpath}
    Click Element                                                                            ${tsw_xpath}
    Sleep                                                                                    2s
    Select From List By Label                                                                id=UIProjectSolutionProjectId    None
    Sleep                                                                                    2s
    Run Keyword And Ignore Error                                                             Click Element    ${CCIDE_Locators}[confirm_dialog][confirm_yes]
    Sleep                                                                                    1s
    Select From List By Label                                                                id=UIProjectSolutionProjectId    ${UI_PROJ_1}
    Sleep                                                                                    3s
    Run Keyword And Ignore Error                                                             Click Element    ${CCIDE_Locators}[confirm_dialog][confirm_yes]
    Sleep                                                                                    2s

Name First Editable Signal Of Widget Extender
    [Documentation]    Names the first pin of the Widget List Item, falling back to the widget extender itself.
    ...                Returns the extender name that now carries ``signal_name``.
    [Arguments]                                                                              ${signal_name}
    FOR    ${extender}    IN    ${WIDGET_ITEM}    ${WIDGET_NAME}
        ${named}=                                                                            Run Keyword And Return Status
        ...                                                                                  Name First Signal Of Extender    ${extender}    ${signal_name}
        IF    ${named}    RETURN    ${extender}
        Safe Close Detail Pane
    END
    Fail                                                                                     Neither ${WIDGET_ITEM} nor ${WIDGET_NAME} exposes an editable signal under GUI Extenders.

Name First Signal Of Extender
    [Arguments]                                                                              ${extender}    ${signal_name}
    ${extender_xpath}=                                                                       Set Variable    //div[contains(@class,'project-workspace-item') and contains(@id,': ${extender}')]
    Wait Until Element Is Visible                                                            ${extender_xpath}    timeout=5s
    Safe Close Detail Pane
    Double Click Element                                                                     ${extender_xpath}
    Sleep                                                                                    2s
    # Widget signals sit inside a collapsed [~BeginGroup~] pin; expand it with the + icon first.
    ${plus_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_expand_for_logic]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${extender}
    ${plus_count}=                                                                           Get Element Count    xpath:${plus_xpath}
    FOR    ${plus_index}    IN RANGE    ${plus_count}
        Run Keyword And Ignore Error                                                         Click Element    xpath:(${plus_xpath})[1]
        Sleep                                                                                1s
    END
    ${signal_side}=                                                                          Execute Javascript
    ...                                                                                      var t = Array.from(document.querySelectorAll("div[title*='${extender}']")).map(function(e){ return e.closest("div[id*='DefaultSymbol']"); }).find(function(s){ return s; });
    ...                                                                                      var pins = t ? Array.from(t.querySelectorAll("div[id*='join_div']")).filter(function(p){ return (p.getAttribute('data-rideid') || '').indexOf('BeginGroup') < 0; }) : [];
    ...                                                                                      var ins = pins.filter(function(p){ return /_I\d/.test(p.id); });
    ...                                                                                      var pin = ins[0] || pins[0]; return pin ? pin.id.split('_').pop() : '';
    Log                                                                                      ${extender} editable pin: '${signal_side}'
    Should Not Be Empty                                                                      ${signal_side}
    Add Signal name to Logic                                                                 ${extender}    ${signal_side}    ${signal_name}
    # Re-select via another pin so the pane syncs to the renamed signal.
    Click Element                                                                            xpath:(//div[contains(@title,'${extender}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'join_div') and not(contains(@id,'${signal_side}')) and not(contains(@data-rideid,'BeginGroup'))])[1]
    Sleep                                                                                    1s
    Select Signal On A Logic                                                                 ${extender}    ${signal_side}

Open GUI Extender Detail
    [Arguments]                                                                              ${extender_name}
    Safe Close Detail Pane
    Click Element                                                                            xpath://span[@title='${SOLUTION_NAME}']
    Sleep                                                                                    1s
    Expand GUI Extender Tree
    ${extender_xpath}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${extender_name}
    Wait Until Element Is Visible                                                            ${extender_xpath}    timeout=10s
    Open Context Menu                                                                        ${extender_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                    1s

Expand GUI Extender Tree
    [Documentation]    Expands GUI Extenders and every page/list folder below it.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]    timeout=10s
    FOR    ${attempt}    IN RANGE    4
        ${expanded}=                                                                         Execute Javascript
        ...                                                                                  var gui = document.getElementById('GUI Extenders'); var li = gui ? gui.closest('li') : null; if (!li) return 0;
        ...                                                                                  var t = [li].concat(Array.from(li.querySelectorAll('li'))).filter(function(x){ return x.getAttribute('aria-expanded') === 'false'; }).map(function(x){ return x.querySelector(':scope > span .k-i-chevron-right'); }).filter(function(x){ return x; });
        ...                                                                                  t.forEach(function(x){ x.click(); }); return t.length;
        IF    ${expanded} == 0    BREAK
        Sleep                                                                                1.5s
    END

Ensure Signal Routing Checkbox Unchecked
    [Arguments]                                                                              ${locator}
    ${checked}=                                                                              Get Element Attribute    ${locator}    checked
    IF                                                                                       '${checked}'!='None'
        Click Element                                                                        ${locator}
    END

Add Comment To Signal On Open Symbol
    [Arguments]                                                                              ${symbol_name}    ${signal_side}    ${comment_text}
    Select Signal On A Logic                                                                 ${symbol_name}    ${signal_side}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][signal_selcted]        timeout=10s
    Open Context Menu                                                                        ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]    timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[properties][comment]    timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[properties][comment]    text=${comment_text}
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[properties][comment]    ENTER
    Sleep                                                                                    1s

Verify Signal Names Added In All Tabs For Symbol
    [Arguments]                                                                                   ${symbol_name}

    ${symbol_xpath}=                                                                              Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${symbol_name}

    Scroll Element Into View                                                                      ${symbol_xpath}
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    timeout=10s
    Double Click Element                                                                          ${symbol_xpath}
    Sleep                                                                                         1s

    FOR                                                                                            ${signal_type}    IN    Digital    Analog    Serial
        ${tab_xpath}=                                                                             Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                       replacing_value={type}
        ...                                                                                       new_value=${signal_type}
        Wait Until Element Is Visible                                                             xpath:${tab_xpath}    timeout=10s
        Click Element                                                                             xpath:${tab_xpath}
        Sleep                                                                                     0.5s

        ${named_signal_count}=                                                                    Get Element Count
        ...                                                                                       xpath://div[contains(@title,'${symbol_name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]//span[normalize-space(.)!='']
        Should Be True                                                                            ${named_signal_count}>0
    END

    ${detail_status}=                                                                             Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${detail_status}==True
        Close Device Logic Module
    END

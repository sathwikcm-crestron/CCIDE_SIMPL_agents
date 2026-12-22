*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/SymbolDetailView.robot
Resource                                                                                     Resources/Keywords/SetWatchOnAllSignals.robot
Resource                                                                                     Resources/Keywords/SolutionSaveAs.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6532
${PROJECT_NAME}                                                                              CONSIM_6532
${TC8_EXTERNAL_RETAINED_NAME}                                                                 CONSIM_6532-1
${TC8_EXTERNAL_UNLINKED_NAME}                                                                 CONSIM_6532-2
${IMPORT_ARCHIVE}                                                                            ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC4_Extenders_EISC_DM.zip
${IMPORT_ARCHIVE_NAME}                                                                       CONSIM17_TC4_Extenders_EISC_DM
${TC8_EXTERNAL_CHD}                                                                          ${EXECDIR}/Data/EXT_CHD/EXT1.chd
${TC8_WATCH_SIGNAL}                                                                          TC8_WATCH_1070
${TC8_ROUTE_SHARED_1070}                                                                     TC8_ROUTE_SHARED_1070
${TC8_ROUTE_SHARED_1080}                                                                     TC8_ROUTE_SHARED_1080
${TC8_REPLACE_ME}                                                                            TC8_REPLACE_ME
${TC8_REPLACED_SIGNAL}                                                                       TC8_REPLACED
${TC8_INTERLOCK_COMMENT}                                                                     TC8_INTERLOCK_COMMENT
${TC8_INTERLOCK_EXTENDED_COMMENT}                                                             TC8_INTERLOCK_EXTENDED_COMMENT

&{TC8_DPAD}                                                                                  component=dpad         left=20    top=20     name=Dpad
&{TC8_TOGGLE}                                                                                component=toggle       left=300   top=50     name=Toggle
&{TC8_BUTTON_LIST}                                                                           component=button_list  left=30    top=300    name=Button List
&{TC8_KEYPAD}                                                                                component=keypad       left=430   top=250    name=Keypad
&{TC8_BUTTON}                                                                                component=button       left=550   top=50     name=Button
&{TC8_WIDGET_LIST}                                                                           component=widget_list  left=600   top=300    name=Widget List
@{TC8_COMPONENTS}                                                                            &{TC8_DPAD}    &{TC8_TOGGLE}    &{TC8_BUTTON_LIST}    &{TC8_KEYPAD}    &{TC8_BUTTON}    &{TC8_WIDGET_LIST}

*** Test Cases ***
SaveAsWithUILinks_CONSIM_6532
    [Documentation]    Creates a linked UI Project fixture for CONSIM-6532 Save As validation.
    [Tags]                                                                                   regression    simpl_win_import    vm2    run1    tag2
    [Teardown]                                                                               Close All Browsers

    #Step 1 - Create a new SIMPL Project in Construct.
    Launch CCIDE Application

    ${run_stamp}=                                                                            Get Current Date    result_format=%Y%m%d%H%M%S
    ${tc8_solution}=                                                                         Catenate    SEPARATOR=_    TC8    ${run_stamp}
    ${ui_project_a}=                                                                         Catenate    SEPARATOR=_    UI_Project_A    ${run_stamp}
    ${ui_project_b}=                                                                         Catenate    SEPARATOR=_    UI_Project_B    ${run_stamp}
    ${ui_project_c}=                                                                         Catenate    SEPARATOR=_    UI_Project_C    ${run_stamp}
    ${page_a}=                                                                               Catenate    SEPARATOR=_    Page_A    ${run_stamp}
    ${page_b}=                                                                               Catenate    SEPARATOR=_    Page_B    ${run_stamp}
    ${page_c}=                                                                               Catenate    SEPARATOR=_    Page_C    ${run_stamp}
    ${solutions_root}=                                                                       Get User Solutions Directory
    ${original_solution_file}=                                                               Join Path    ${solutions_root}    ${tc8_solution}    ${tc8_solution}.csln
    Custom Create SIMPLE Solution                                                            sol_name=${tc8_solution}
    ...                                                                                      proj_name=${tc8_solution}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    ...                                                                                      solution_directory=${solutions_root}

    #Step 2 - Create three UI Projects in the same solution (UI_Project_A, UI_Project_B, UI_Project_C). In each UI Project, create 
    # at least one Page, add at least one Widget, add multiple Simple and Complex components, include Global widgets and Non-Global 
    # widgets, enable Contract for all components, and save each UI project.
    Create TC8 UI Project Fixture                                                            ${ui_project_a}    ${page_a}    A_Local_${run_stamp}    A_Global_${run_stamp}
    Create TC8 UI Project Fixture                                                            ${ui_project_b}    ${page_b}    B_Local_${run_stamp}    B_Global_${run_stamp}
    Create TC8 UI Project Fixture                                                            ${ui_project_c}    ${page_c}    C_Local_${run_stamp}    C_Global_${run_stamp}

    #Step 3 - Add panels/clients TSW-1070, DGE-1000, TST-1080, XPanel 3.0 and add logic symbols Interlock, Analog Buffer, Serial I/O, 
    # Console, Analog Compare, and modules ATC-AUDIONET Browse Context Interface v2.0 (cm), Sirius Hardware Interface v2.1 (cm)
    Select Project In Solution Explorer                                                      ${tc8_solution}
    Expand Saved Project Ethernet Slot                                                       ${tc8_solution}    ${CONTROL_SYSTEM}
    @{tc8_devices}=                                                                          Create List    TSW-1070    TSW-770    DGE-1000    TST-1080    XPanel 3.0 Crestron HTML5
    Add Devices                                                                              @{tc8_devices}
    @{tc8_logic}=                                                                            Create List    Interlock    Analog Buffer    Serial I/O    Console    Analog Compare
    Add Logic using Double Click                                                             @{tc8_logic}
    @{tc8_modules}=                                                                          Create List    ATC-AUDIONET Browse Context Interface v2.0 (cm)    Sirius Hardware Interface v2.1 (cm)
    Add Modules                                                                              @{tc8_modules}

    #Step 4 - Set UI Project links: TSW-1070 → UI_Project_A, TSW-770 → UI_Project_B, TST-1080 → UI_Project_C. Set XPanel 3.0 to use an 
    # external CHD path and keep UI Project=None for XPanel 3.0.
    Set Device UI Project And External CHD                                                   TSW-1070    ${ui_project_a}
    Set Device UI Project And External CHD                                                   TSW-770    ${ui_project_b}
    Set Device UI Project And External CHD                                                   TST-1080    ${ui_project_c}
    Set Device UI Project And External CHD                                                   XPanel 3.0    None    ${TC8_EXTERNAL_CHD}
    
    #Step 5 - Create GUI Extender routing for at least two panels with logic interlock or Analog buffer and perform a small 
    # feature interaction set: Set Watch/Clear Watch, Comment/Extended Comment, and one Search/Replace or Make Complete 
    # action.
    Configure TC8 GUI Extender Route                                                       TSW-1070    ${page_a}    O1L8    Interlock       I1L3    ${TC8_ROUTE_SHARED_1070}    Digital
    Configure TC8 GUI Extender Route                                                       TST-1080    ${page_c}    O1L9    Analog Buffer   I1L1    ${TC8_ROUTE_SHARED_1080}    Digital
    Exercise TC8 GUI Extender Interactions                                                  ${TC8_WATCH_SIGNAL}
    ...                                                                                     ${TC8_REPLACE_ME}    ${TC8_REPLACED_SIGNAL}
    ...                                                                                     ${TC8_ROUTE_SHARED_1070}    ${TC8_ROUTE_SHARED_1080}
    
    #Step 6 - Open Save As from the SIMPL project hamburger menu. Keep Add to existing solution checked and leave Unlink UI project(s) 
    # unchecked; save with the default suggested name.
    ${copy_keep_links}=                                                                      Save As Project Copy    add_to_existing_solution=${True}    unlink_ui_projects=${False}
    
    
    #Step 7 - Open the in-solution saved-as copy and verify retained-link behavior.
    Select Project In Solution Explorer                                                      ${copy_keep_links}
    Prepare TC8 Project Device Checks                                                        ${copy_keep_links}    @{tc8_devices}
    Verify TC8 Linked Copy State                                                             ${ui_project_a}    ${ui_project_b}    ${ui_project_c}
    
    #Step 8 - Reopen the original project and verify it is unchanged after the in-solution retain-link Save As.
    Reopen Solution And Select Project                                                       ${original_solution_file}    ${tc8_solution}
    Prepare TC8 Project Device Checks                                                        ${tc8_solution}    @{tc8_devices}
    Verify TC8 Linked Copy State                                                             ${ui_project_a}    ${ui_project_b}    ${ui_project_c}
    
    #Step 9 - From the original project, open Save As again. Keep Add to existing solution checked, check Unlink UI project(s), and 
    # save with a unique/default suggested name.
    ${copy_unlink_in_solution}=                                                              Save As Project Copy    add_to_existing_solution=${True}    unlink_ui_projects=${True}
    
    #Step 10 - Open the in-solution Unlink copy and verify unlink behavior.
    Select Project In Solution Explorer                                                      ${copy_unlink_in_solution}
    Prepare TC8 Project Device Checks                                                        ${copy_unlink_in_solution}    @{tc8_devices}
    Verify TC8 Unlinked Copy State
    
    #Step 11 - From the original project, open Save As again. Uncheck Add to existing solution, leave Unlink UI project(s) unchecked, 
    # choose a valid external folder, and save.
    Reopen Solution And Select Project                                                       ${original_solution_file}    ${tc8_solution}
    Prepare TC8 Project Device Checks                                                        ${tc8_solution}    @{tc8_devices}
    ${external_keep_folder}=                                                                 Join Path    ${solutions_root}    ${tc8_solution}_External_Retained
    ${copy_keep_external}=                                                                   Save As Project Copy    add_to_existing_solution=${False}
    ...                                                                                      unlink_ui_projects=${False}
    ...                                                                                      custom_project_name=${TC8_EXTERNAL_RETAINED_NAME}
    ...                                                                                      external_folder=${external_keep_folder}
    Dismiss Native Save As Picker
    
    #Step 12 - Open the external retained-link copy and verify CHD conversion behavior.
    Click On Save in ToolBar Menu
    ${external_keep_project_file}=                                                           Join Path    ${external_keep_folder}    ${copy_keep_external}    ${copy_keep_external}.cspp
    Wait Until Keyword Succeeds                                                              10s    500ms    File Should Exist    ${external_keep_project_file}
    import.Open Existing Solution Using ToolBar Menu                                         ${external_keep_project_file}
    Prepare TC8 Project Device Checks                                                        ${copy_keep_external}    @{tc8_devices}
    Verify TC8 External Linked Copy State
    
    #Step 13 - From the original project, open Save As again. Uncheck Add to existing solution, check Unlink UI project(s), choose a 
    # valid external folder, and save.
    Reopen Solution And Select Project                                                       ${original_solution_file}    ${tc8_solution}
    Prepare TC8 Project Device Checks                                                        ${tc8_solution}    @{tc8_devices}
    ${external_unlink_folder}=                                                               Join Path    ${solutions_root}    ${tc8_solution}_External_Unlinked
    ${copy_unlink_external}=                                                                 Save As Project Copy    add_to_existing_solution=${False}
    ...                                                                                      unlink_ui_projects=${True}
    ...                                                                                      custom_project_name=${TC8_EXTERNAL_UNLINKED_NAME}
    ...                                                                                      external_folder=${external_unlink_folder}
    Dismiss Native Save As Picker
    
    #Step 14 - Open the external Unlink copy and verify full unlink behavior.
    Click On Save in ToolBar Menu
    ${external_unlink_project_file}=                                                         Join Path    ${external_unlink_folder}    ${copy_unlink_external}    ${copy_unlink_external}.cspp
    Wait Until Keyword Succeeds                                                              10s    500ms    File Should Exist    ${external_unlink_project_file}
    import.Open Existing Solution Using ToolBar Menu                                         ${external_unlink_project_file}
    Prepare TC8 Project Device Checks                                                        ${copy_unlink_external}    @{tc8_devices}
    Verify TC8 Unlinked Copy State
    
    #Step 15 - In the original project, manually comment out the GUI Extender folder under one linked device (for example, TSW-1070).
    Reopen Solution And Select Project                                                       ${original_solution_file}    ${tc8_solution}
    Prepare TC8 Project Device Checks                                                        ${tc8_solution}    @{tc8_devices}
    Comment Out TC8 GUI Extender Folder                                                      TSW-1070
    
    #Step 16 - Open Save As from the original project, keep Add to existing solution checked, check Unlink UI project(s), and save 
    # with a unique/default suggested name.
    ${copy_commented_extender_unlink}=                                                       Save As Project Copy    add_to_existing_solution=${True}    unlink_ui_projects=${True}
    
    #Step 17 - Open the saved-as copy from the commented-out GUI Extender scenario and verify cleanup.
    Select Project In Solution Explorer                                                      ${copy_commented_extender_unlink}
    Prepare TC8 Project Device Checks                                                        ${copy_commented_extender_unlink}    @{tc8_devices}
    Verify TC8 Unlinked Copy State
    Verify TC8 GUI Extender Folder Is Absent                                                 TSW-1070
    Reopen Solution And Select Project                                                       ${original_solution_file}    ${tc8_solution}
    Prepare TC8 Project Device Checks                                                        ${tc8_solution}    @{tc8_devices}
    Verify TC8 Linked Copy State                                                             ${ui_project_a}    ${ui_project_b}    ${ui_project_c}
    

*** Keywords ***
Prepare TC8 Project Device Checks
    [Arguments]                                                                              ${project_name}    @{device_names}
    # With several projects expanded, the target's device rows sit far below the viewport and clicks don't select them.
    @{expanded_rows}=                                                                        Get WebElements
    ...                                                                                      xpath://span[starts-with(@data-rideid,'Expander ') and contains(@class,'k-i-caret-alt-down') and @data-rideid!='Expander ${project_name} SIMPL Program']
    FOR    ${expander}    IN    @{expanded_rows}
        Click Element                                                                        ${expander}
        Sleep                                                                                300ms
    END
    ${ethernet_slot_xpath}=                                                                  Expand Saved Project Ethernet Slot    ${project_name}    ${CONTROL_SYSTEM}
    Set Test Variable                                                                        ${TC8_PROJECT_ROOT_XPATH}    //div[@data-rideid='Details ${project_name} SIMPL Program']
    Set Test Variable                                                                        ${TC8_ETHERNET_SLOT_XPATH}    ${ethernet_slot_xpath}
    FOR    ${device_name}    IN    @{device_names}
        ${device_xpath}=                                                                     Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
        ...                                                                                  ${ethernet_slot_xpath}    ${device_name}
        Wait Until Element Is Visible                                                        xpath:${device_xpath}    timeout=10s
    END

Create TC8 UI Project Fixture
    [Arguments]                                                                              ${project_name}    ${page_name}    ${non_global_widget}    ${global_widget}
    Create UI Project And Add Page                                                           ${project_name}    ${page_name}
    Drag and Drop Components                                                                 @{TC8_COMPONENTS}
    Custom Add Widget to Project                                                             ${non_global_widget}    ${project_name}
    Sleep                                                                                    1s
    Select Widget Property By Label                                                          ${CCIDE_Locators}[component_property][widget_global_contract]    false
    ${non_global_label}=                                                                     Get Selected List Label    ${CCIDE_Locators}[component_property][widget_global_contract]
    Should Be Equal As Strings                                                               ${non_global_label}    false
    ${page_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_create][ui_page]
    ...                                                                                      replacing_value={project_name}    new_value=${project_name}
    ${page_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${page_xpath}
    ...                                                                                      replacing_value={page_name}    new_value=${page_name}
    Wait Until Element Is Visible                                                            xpath:${page_xpath}    timeout=10s
    Double Click Element                                                                     xpath:${page_xpath}
    ${widget_list_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[component_property][select_component]
    ...                                                                                      replacing_value={component}    new_value=Widget List
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[component_property][iframe_canvas]    timeout=30s
    Select Frame                                                                             ${CCIDE_Locators}[component_property][iframe_canvas]
    Wait Until Element Is Visible                                                            xpath:${widget_list_xpath}    timeout=10s
    Click Element                                                                            xpath:${widget_list_xpath}
    Unselect Frame
    Select Widget Property By Label                                                          ${CCIDE_Locators}[component_property][widget_select]    ${non_global_widget}
    Custom Add Widget to Project                                                             ${global_widget}    ${project_name}
    Sleep                                                                                    1s
    Select Widget Property By Label                                                          ${CCIDE_Locators}[component_property][widget_global_contract]    true
    ${global_label}=                                                                          Get Selected List Label    ${CCIDE_Locators}[component_property][widget_global_contract]
    Should Be Equal As Strings                                                               ${global_label}    true
    Click On Save in ToolBar Menu

Select Widget Property By Label
    [Arguments]                                                                              ${locator}    ${label}
    Wait Until Keyword Succeeds                                                             10s    500ms    Select From List By Label    ${locator}    ${label}

Configure TC8 GUI Extender Route
    [Arguments]                                                                              ${device_name}    ${page_name}    ${output_pin}    ${input_logic}    ${input_pin}    ${signal_name}    ${input_signal_type}
    ${device_xpath}=                                                                         Dynamic XPath Change for Device Logic and Module    element_name=${device_name}
    Wait Until Element Is Visible                                                            xpath:${device_xpath}    timeout=10s
    Click Element                                                                            xpath:${device_xpath}
    ${gui_folder_xpath}=                                                                     Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${device_xpath}    GUI Extenders
    Wait Until Element Is Visible                                                            xpath:${gui_folder_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${gui_folder_xpath}
    ${page_xpath}=                                                                           Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_node]
    ...                                                                                      ${gui_folder_xpath}    ${page_name}
    Wait Until Element Is Visible                                                            xpath:${page_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${page_xpath}
    ${dpad_xpath}=                                                                           Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_node]
    ...                                                                                      ${page_xpath}    Dpad
    Wait Until Element Is Visible                                                            xpath:${dpad_xpath}    timeout=10s
    Open Context Menu                                                                        ${dpad_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Expand TC8 Dpad Signal Groups                                                            ${output_pin}
    Add Signal name to Logic                                                                 Dpad    ${output_pin}    ${signal_name}
    Close Device Logic Module
    Open Device Logic Module                                                                 ${input_logic}
    Add Signal name to Logic                                                                 ${input_logic}    ${input_pin}    ${signal_name}
    ${input_color}=                                                                          Get Color Of the Text    ${input_signal_type}
    Should Be Equal As Strings                                                               ${input_color}    rgba(0, 0, 0, 1)
    Close Device Logic Module

Exercise TC8 GUI Extender Interactions
    [Arguments]                                                                              ${watch_signal}    ${old_signal}    ${new_signal}    ${route_1070}    ${route_1080}
    Open Device Logic Module                                                                 TSW-1070
    Add Signal name to Logic                                                                 TSW-1070    I1L1    ${watch_signal}
    ${tsw_signal_xpath}=                                                                     Dynamic XPath Change for Signals
    ...                                                                                      device_logic_module_name=TSW-1070    signal_side=I1L1
    Wait Until Element Is Visible                                                            xpath:${tsw_signal_xpath}    timeout=10s
    Click Element                                                                            xpath:${tsw_signal_xpath}
    Open Context Menu                                                                        xpath:${tsw_signal_xpath}
    Set watch on Symbol
    Validate Set Watch on a Signal on Symbol                                                 TSW-1070    I1L1
    ${watch_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][watch_set_signal]
    ...                                                                                      replacing_value={device_name}    new_value=TSW-1070
    ${watch_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${watch_xpath}
    ...                                                                                      replacing_value={signal_side}    new_value=I1L1
    Open Context Menu                                                                        xpath:${tsw_signal_xpath}
    Clear Watch on a Signals on Symbol
    Wait Until Element Is Not Visible                                                        xpath:${watch_xpath}    timeout=10s
    Close Device Logic Module
    Set Logic Comment And Extended Comment And Verify                                       Interlock    ${TC8_INTERLOCK_COMMENT}    ${TC8_INTERLOCK_EXTENDED_COMMENT}
    Open Device Logic Module                                                                 Interlock
    Add Signal name to Logic                                                                 Interlock    I1L1    ${old_signal}
    Search And Replace Within Symbol Using Context Menu                                     Interlock    I1L1    ${old_signal}    ${new_signal}
    ${replaced_signal}=                                                                      Get Signal Text    Interlock    I1L1
    Should Be Equal As Strings                                                               ${replaced_signal}    ${new_signal}
    ${route_1070_signal}=                                                                    Get Signal Text    Interlock    I1L3
    Should Be Equal As Strings                                                               ${route_1070_signal}    ${route_1070}
    Close Device Logic Module
    Open Device Logic Module                                                                 Analog Buffer
    ${route_1080_signal}=                                                                    Get Signal Text    Analog Buffer    I1L1
    Should Be Equal As Strings                                                               ${route_1080_signal}    ${route_1080}
    Close Device Logic Module

Expand TC8 Dpad Signal Groups
    [Arguments]                                                                              ${output_pin}
    ${pin_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}    new_value=Dpad
    ${pin_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${pin_xpath}
    ...                                                                                      replacing_value={signal_side}    new_value=${output_pin}
    ${pin_visible}=                                                                          Run Keyword And Return Status
    ...                                                                                      Wait Until Element Is Visible    xpath:${pin_xpath}    timeout=1s
    ${expand_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_expand_for_logic]
    ...                                                                                      replacing_value={name}    new_value=Dpad
    ${expand_count}=                                                                         Get Element Count    xpath:${expand_xpath}
    ${attempt}=                                                                              Set Variable    0
    WHILE    not ${pin_visible} and ${attempt} < ${expand_count}
        ${last_expand}=                                                                      Set Variable    xpath:(${expand_xpath})[last()]
        Wait Until Element Is Visible                                                        ${last_expand}    timeout=5s
        Scroll Element Into View                                                             ${last_expand}
        Click Element                                                                        ${last_expand}
        Sleep                                                                                 300ms
        ${pin_visible}=                                                                      Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    xpath:${pin_xpath}
        ${attempt}=                                                                           Evaluate    ${attempt} + 1
    END
    Wait Until Element Is Visible                                                            xpath:${pin_xpath}    timeout=5s

Verify TC8 Device Link State
    [Arguments]                                                                              ${device_name}    ${expected_ui_project}    ${expect_external_file}=${False}
    ${device_xpath}=                                                                         Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
    ...                                                                                      ${TC8_ETHERNET_SLOT_XPATH}    ${device_name}
    Wait Until Element Is Visible                                                            xpath:${device_xpath}    timeout=10s
    # After Save As the tree re-renders/scrolls, so a single click can miss; retry until the UI Project property shows.
    FOR    ${attempt}    IN RANGE    1    4
        Scroll Element Into View                                                             xpath:${device_xpath}
        Wait For Kendo Overlay To Clear                                                      6s
        Click Element                                                                        xpath:${device_xpath}
        ${props_shown}=                                                                      Run Keyword And Return Status
        ...                                                                                  Wait Until Element Is Visible    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    timeout=5s
        IF    ${props_shown}    BREAK
        Log                                                                                  Attempt ${attempt}: properties not shown for ${device_name}, retrying.    console=yes
    END
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    timeout=5s
    ${actual_ui_project}=                                                                    Get Selected List Label    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]
    Should Be Equal As Strings                                                               ${actual_ui_project}    ${expected_ui_project}
    ${external_chd}=                                                                         SeleniumLibrary.Get Value    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]
    IF    ${expect_external_file}
        Should Not Be Empty                                                                  ${external_chd}
        File Should Exist                                                                    ${external_chd}
    ELSE
        Should Be Empty                                                                      ${external_chd}
    END
    Close Device Logic Module

Verify TC8 Linked Copy State
    [Arguments]                                                                              ${ui_project_a}    ${ui_project_b}    ${ui_project_c}
    Verify TC8 Device Link State                                                             TSW-1070    ${ui_project_a}
    Verify TC8 Device Link State                                                             TSW-770    ${ui_project_b}
    Verify TC8 Device Link State                                                             DGE-1000    None
    Verify TC8 Device Link State                                                             TST-1080    ${ui_project_c}
    Verify TC8 Device Link State                                                             XPanel 3.0    None    ${True}
    Verify TC8 Programming Retained

Verify TC8 External Linked Copy State
    # Outside the solution the UI projects are unavailable, so links become External CHD files.
    Verify TC8 Device Link State                                                             TSW-1070    None    ${True}
    Verify TC8 Device Link State                                                             TSW-770    None    ${True}
    Verify TC8 Device Link State                                                             DGE-1000    None
    Verify TC8 Device Link State                                                             TST-1080    None    ${True}
    Verify TC8 Device Link State                                                             XPanel 3.0    None    ${True}
    Verify TC8 Programming Retained

Verify TC8 Programming Retained
    Open TC8 Project Symbol                                                                  TSW-1070
    ${watch_signal}=                                                                         Get Signal Text    TSW-1070    I1L1
    Should Be Equal As Strings                                                               ${watch_signal}    ${TC8_WATCH_SIGNAL}
    Close Device Logic Module
    Open TC8 Project Symbol                                                                  Interlock
    ${route_1070}=                                                                           Get Signal Text    Interlock    I1L3
    Should Be Equal As Strings                                                               ${route_1070}    ${TC8_ROUTE_SHARED_1070}
    ${route_1070_color}=                                                                     Get Color Of the Text    Digital
    Should Be Equal As Strings                                                               ${route_1070_color}    rgba(0, 0, 0, 1)    msg=Interlock I1L3 should still be routed (black).
    ${edited_signal}=                                                                        Get Signal Text    Interlock    I1L1
    Should Be Equal As Strings                                                               ${edited_signal}    ${TC8_REPLACED_SIGNAL}
    Close Device Logic Module
    Open TC8 Project Symbol                                                                  Analog Buffer
    ${route_1080}=                                                                           Get Signal Text    Analog Buffer    I1L1
    Should Be Equal As Strings                                                               ${route_1080}    ${TC8_ROUTE_SHARED_1080}
    ${route_1080_color}=                                                                     Get Color Of the Text    Digital
    Should Be Equal As Strings                                                               ${route_1080_color}    rgba(0, 0, 0, 1)    msg=Analog Buffer I1L1 should still be routed (black).
    Close Device Logic Module
    Verify TC8 Interlock Comments

Get TC8 Project Symbol XPath
    [Arguments]                                                                              ${name}
    # Every Save As copy has the same device/logic names, so lookups must stay inside the project under test.
    ${node_xpath}=                                                                           Set Variable
    ...                                                                                      (${TC8_PROJECT_ROOT_XPATH}//div[contains(@class,'project-workspace-item') and substring-after(@id, ': ')='${name}'])[1]
    ${node_present}=                                                                         Run Keyword And Return Status    Element Should Be Visible    xpath:${node_xpath}
    IF    not ${node_present}
        ${programming_xpath}=                                                                Set Variable    (${TC8_PROJECT_ROOT_XPATH}//div[@data-rideid='Programming'])[1]
        Expand Tree Node By XPath                                                            ${programming_xpath}
    END
    Wait Until Element Is Visible                                                            xpath:${node_xpath}    timeout=10s
    RETURN                                                                                   ${node_xpath}

Open TC8 Project Symbol
    [Arguments]                                                                              ${name}
    ${node_xpath}=                                                                           Get TC8 Project Symbol XPath    ${name}
    Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Scroll Element Into View                                                                 xpath:${node_xpath}
    Click Element                                                                            xpath:${node_xpath}
    Open Context Menu                                                                        xpath:${node_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    ${pin_div}=                                                                              Dynamic XPath Change for Signals    ${name}    I1L1
    Wait Until Element Is Visible                                                            xpath:${pin_div}    timeout=10s

Verify TC8 Interlock Comments
    ${interlock_xpath}=                                                                      Get TC8 Project Symbol XPath    Interlock
    Wait Until Element Is Visible                                                            xpath:${interlock_xpath}    timeout=10s
    Click Element                                                                            xpath:${interlock_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[properties][comment]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[properties][extended_comment]    timeout=10s
    ${actual_comment}=                                                                       Get Element Attribute    ${CCIDE_Locators}[properties][comment]    value
    ${actual_extended_comment}=                                                              Get Element Attribute    ${CCIDE_Locators}[properties][extended_comment]    value
    Should Be Equal As Strings                                                               ${actual_comment}    ${TC8_INTERLOCK_COMMENT}
    Should Be Equal As Strings                                                               ${actual_extended_comment}    ${TC8_INTERLOCK_EXTENDED_COMMENT}

Comment Out TC8 GUI Extender Folder
    [Arguments]                                                                              ${device_name}
    ${device_xpath}=                                                                         Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
    ...                                                                                      ${TC8_ETHERNET_SLOT_XPATH}    ${device_name}
    Expand Tree Node By XPath                                                                ${device_xpath}
    ${gui_extenders_xpath}=                                                                  Set Variable    (${device_xpath}/ancestor::li[1]//div[@id='GUI Extenders'])[1]
    Wait Until Element Is Visible                                                            xpath:${gui_extenders_xpath}    timeout=10s
    Open Context Menu for xpath                                                              ${gui_extenders_xpath}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_folder]    timeout=10s
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][comment_out_folder]
    Wait Until Element Is Visible                                                            xpath:${gui_extenders_xpath}    timeout=10s

Verify TC8 GUI Extender Folder Is Absent
    [Arguments]                                                                              ${device_name}
    ${device_xpath}=                                                                         Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
    ...                                                                                      ${TC8_ETHERNET_SLOT_XPATH}    ${device_name}
    ${gui_extenders_xpath}=                                                                  Set Variable    (${device_xpath}/ancestor::li[1]//div[@id='GUI Extenders'])[1]
    Wait Until Keyword Succeeds                                                             10s    500ms    Page Should Not Contain Element    xpath:${gui_extenders_xpath}

Verify TC8 Unlinked Copy State
    Verify TC8 Device Link State                                                             TSW-1070    None
    Verify TC8 Device Link State                                                             TSW-770    None
    Verify TC8 Device Link State                                                             DGE-1000    None
    Verify TC8 Device Link State                                                             TST-1080    None
    Verify TC8 Device Link State                                                             XPanel 3.0    None
    # Unlink removes the GUI Extender (Dpad) sources, so the routed logic inputs lose their driver and turn red.
    Verify TC8 Signal Is Unrouted                                                            Interlock    I1L3    ${TC8_ROUTE_SHARED_1070}
    Verify TC8 Signal Is Unrouted                                                            Analog Buffer    I1L1    ${TC8_ROUTE_SHARED_1080}
    Verify TC8 GUI Extender Folder Is Absent                                                  TSW-1070
    Verify TC8 GUI Extender Folder Is Absent                                                  TST-1080

Verify TC8 Signal Is Unrouted
    [Arguments]                                                                              ${symbol_name}    ${signal_side}    ${expected_signal}
    Open TC8 Project Symbol                                                                  ${symbol_name}
    ${signal_text}=                                                                          Get Signal Text    ${symbol_name}    ${signal_side}
    Should Be Equal As Strings                                                               ${signal_text}    ${expected_signal}
    ${color}=                                                                                Get Color Of the Text    Digital
    Should Not Be Equal As Strings                                                           ${color}    rgba(0, 0, 0, 1)    msg=${symbol_name} ${signal_side} is still black (routed) after Unlink.
    Should Match Regexp                                                                      ${color}    ^rgba?\\(2\\d\\d, \\d{1,2}, \\d{1,2}    msg=${symbol_name} ${signal_side} expected red (unrouted), got ${color}.
    Close Device Logic Module


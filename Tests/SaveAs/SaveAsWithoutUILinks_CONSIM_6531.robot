*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/SolutionSaveAs.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6531
${PROJECT_NAME}                                                                              CONSIM_6531
${PROJECT_NAME_1}                                                                            CONSIM_6531-1
${PROJECT_NAME_2}                                                                            CONSIM_6531-2


*** Test Cases ***
SaveAsWithoutUILinks_CONSIM_6531
    [Documentation]    Creates an isolated CONSIM-6531 source fixture for no-link Save As validation.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run1    tag1
    [Teardown]                                                                               Close All Browsers

    #Step 1 - Create a new SIMPL Project in Construct.
    Launch CCIDE Application
    
    ${run_stamp}=                                                                            Get Current Date    result_format=%Y%m%d%H%M%S
    ${run_solution_name}=                                                                    Catenate    SEPARATOR=_    TC7    ${run_stamp}
    ${run_project_name}=                                                                     Set Variable    ${run_solution_name}
    ${solutions_root}=                                                                       Get User Solutions Directory
    ${original_solution_file}=                                                               Join Path    ${solutions_root}    ${run_solution_name}    ${run_solution_name}.csln
    Custom Create SIMPLE Solution                                                            sol_name=${run_project_name}
    ...                                                                                      proj_name=${run_project_name}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    ...                                                                                      solution_directory=${solutions_root}

    Sleep                                                                                    2s

    #Step 2 - Add touch panels/clients (DGE-1000, TST-1080, Crestron One, XPanel 3.0) and add logic symbols Interlock, 
    # Analog Buffer, Serial I/O, Console, Analog Compare, and modules ATC-AUDIONET Browse Context Interface v2.0 (cm), 
    # Sirius Hardware Interface v2.1 (cm), UFO-WPR-3ER AudioNet UI v1.0.0 (cm).
    @{tc7_devices}=                                                                          Create List    DGE-1000    TST-1080    Crestron One    XPanel 3.0 Crestron HTML5
    Add Devices                                                                              @{tc7_devices}
    @{tc7_logic}=                                                                            Create List    Interlock    Analog Buffer    Serial I/O    Console    Analog Compare
    Add Logic using Double Click                                                             @{tc7_logic}
    @{tc7_modules}=                                                                          Create List
    ...                                                                                      ATC-AUDIONET Browse Context Interface v2.0 (cm)
    ...                                                                                      Sirius Hardware Interface v2.1 (cm)
    ...                                                                                      UFO-WPR-3ER AudioNet UI v1.0.0 (cm)
    Add Modules                                                                              @{tc7_modules}
    Verify TC7 Devices Have No UI Project Links                                              @{tc7_devices}
    ${xpanel_xpath}=                                                                         Dynamic XPath Change for Device Logic and Module    element_name=XPanel 3.0
    Click Element                                                                            xpath:${xpanel_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]    timeout=10s
    ${xpanel_external_chd}=                                                                  SeleniumLibrary.Get Value    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]
    Should Be Empty                                                                          ${xpanel_external_chd}
    Close Device Logic Module
    
    #Step 3 - Open Save As from the SIMPL project hamburger menu. Keep Add to existing solution checked and keep Unlink UI project(s) 
    # unchecked; save with the default suggested name.
    ${copy_keep_links}=                                                                      Save As Project Copy    add_to_existing_solution=${True}    unlink_ui_projects=${False}

    #Step 4 - Open the in-solution saved-as project from Solution Explorer and verify no-link behavior.
    Select Project In Solution Explorer                                                      ${copy_keep_links}
    Scroll Project Explorer Container Input Based                                            100
    ${ethernet_slot_xpath}=                                                                  Expand TC7 Project Ethernet Slot    ${copy_keep_links}
    Verify TC7 Devices Present In Ethernet Slot                                              ${ethernet_slot_xpath}    @{tc7_devices}
    Verify TC7 Devices Have No UI Project Links                                              @{tc7_devices}
    Verify TC7 XPanel Has No External CHD
    
    #Step 5 - From the original project, open Save As again. Keep Add to existing solution checked, check Unlink UI project(s), and 
    # save with the default suggested name.
    Select Project In Solution Explorer                                                      ${run_project_name}
    ${copy_unlink_in_solution}=                                                              Save As Project Copy    add_to_existing_solution=${True}    unlink_ui_projects=${True}
    
    #Step 6 - Open the in-solution Unlink-selected copy and verify no-link behavior.
    Select Project In Solution Explorer                                                      ${copy_unlink_in_solution}
    Verify TC7 Devices Have No UI Project Links                                              @{tc7_devices}
    Verify TC7 XPanel Has No External CHD
    
    #Step 7 - From the original project, open Save As again. Uncheck Add to existing solution, leave Unlink UI project(s) unchecked, 
    # choose a valid external folder, and save.
    Select Project In Solution Explorer                                                      ${run_project_name}
    ${external_keep_folder}=                                                                 Join Path    ${solutions_root}    ${run_solution_name}_External_Keep
    ${copy_keep_external}=                                                                   Save As Project Copy    add_to_existing_solution=${False}
    ...                                                                                      unlink_ui_projects=${False}
    ...                                                                                      custom_project_name=${PROJECT_NAME_1}          
    ...                                                                                      external_folder=${external_keep_folder}
    
    Sleep                                                                                    2s
    Dismiss Native Save As Picker
    
    #Step 8 - Open the external saved-as project and verify no-link behavior.
    Click On Save in ToolBar Menu 
    ${external_keep_project_file}=                                                           Join Path    ${external_keep_folder}   ${PROJECT_NAME_1}    ${copy_keep_external}.cspp
    Wait Until Keyword Succeeds                                                              10s    500ms    File Should Exist    ${external_keep_project_file}
    import.Open Existing Solution Using ToolBar Menu                                         ${external_keep_project_file}
    ${external_keep_slot_xpath}=                                                             Expand TC7 Project Ethernet Slot    ${copy_keep_external}
    Verify TC7 Devices Present In Ethernet Slot                                              ${external_keep_slot_xpath}    @{tc7_devices}
    Verify TC7 Devices Have No UI Project Links                                              @{tc7_devices}
    Verify TC7 XPanel Has No External CHD
    
    #Step 9 - From the original project, open Save As again. Uncheck Add to existing solution, check Unlink UI project(s), choose 
    # a valid external folder, and save.
    Click On Save in ToolBar Menu 
    Reopen Solution And Select Project                                                       ${original_solution_file}    ${run_project_name}
    ${external_unlink_folder}=                                                               Join Path    ${solutions_root}    ${run_solution_name}_External_Unlink
    ${copy_unlink_external}=                                                                 Save As Project Copy    add_to_existing_solution=${False}
    ...                                                                                      unlink_ui_projects=${True}
    ...                                                                                      custom_project_name=${PROJECT_NAME_2}          
    ...                                                                                      external_folder=${external_unlink_folder}
    
    Sleep                                                                                    2s
    Dismiss Native Save As Picker
    
    #Step 10 - Open the external Unlink-selected saved-as project and verify no-link behavior.
    ${external_unlink_project_file}=                                                         Join Path    ${external_unlink_folder}    ${PROJECT_NAME_2}    ${copy_unlink_external}.cspp
    import.Open Existing Solution Using ToolBar Menu                                         ${external_unlink_project_file}
    ${external_unlink_slot_xpath}=                                                           Expand TC7 Project Ethernet Slot    ${copy_unlink_external}
    Verify TC7 Devices Present In Ethernet Slot                                              ${external_unlink_slot_xpath}    @{tc7_devices}
    Verify TC7 Devices Have No UI Project Links                                              @{tc7_devices}
    Verify TC7 XPanel Has No External CHD
    
    #Step 11 - Open Save As again, replace the default New Project Name with a custom name, uncheck Add to existing solution to open 
    # the folder picker, then cancel the folder picker using Esc or Cancel.
    Reopen Solution And Select Project                                                       ${original_solution_file}    ${run_project_name}
    ${cancelled_copy_name}=                                                                  Catenate    SEPARATOR=_    ${run_project_name}    CANCELLED
    Save As Project Copy                                                                     add_to_existing_solution=${False}
    ...                                                                                      unlink_ui_projects=${False}
    ...                                                                                      custom_project_name=${cancelled_copy_name}
    ...                                                                                      cancel_destination_picker=${True}
    ...                                                                                      expected_cancel_project_name=${run_project_name}
    ${cancelled_project_xpath}=                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][summary_details_project_name]
    ...                                                                                      replacing_value={project_name}    new_value=${cancelled_copy_name}
    Wait Until Element Is Not Visible                                                        xpath:${cancelled_project_xpath}    timeout=3s
    
    #Step 12 - Reopen the original project and verify it was not changed by any no-link Save As flow.
    Reopen Solution And Select Project                                                       ${original_solution_file}    ${run_project_name}
    ${original_ethernet_slot_xpath}=                                                         Expand TC7 Project Ethernet Slot    ${run_project_name}
    Verify TC7 Devices Present In Ethernet Slot                                              ${original_ethernet_slot_xpath}    @{tc7_devices}
    Verify TC7 Devices Have No UI Project Links                                              @{tc7_devices}
    Verify TC7 XPanel Has No External CHD

*** Keywords ***
Verify TC7 Device Has No UI Project Link
    [Arguments]                                                                              ${device_name}
    ${device_xpath}=                                                                         Dynamic XPath Change for Device Logic and Module    element_name=${device_name}
    Wait Until Element Is Visible                                                            xpath:${device_xpath}    timeout=10s
    Click Element                                                                            xpath:${device_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    timeout=10s
    ${selected_ui_project}=                                                                  Get Selected List Value    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]
    Should Be Equal As Strings                                                               ${selected_ui_project}    None
    Close Device Logic Module

Verify TC7 Devices Have No UI Project Links
    [Arguments]                                                                              @{device_names}
    FOR    ${device_name}    IN    @{device_names}
        Verify TC7 Device Has No UI Project Link                                             ${device_name}
    END

Verify TC7 XPanel Has No External CHD
    ${xpanel_xpath}=                                                                         Dynamic XPath Change for Device Logic and Module    element_name=XPanel 3.0
    Wait Until Element Is Visible                                                            xpath:${xpanel_xpath}    timeout=10s
    Click Element                                                                            xpath:${xpanel_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]    timeout=10s
    ${external_chd}=                                                                         SeleniumLibrary.Get Value    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]
    Should Be Empty                                                                          ${external_chd}
    Close Device Logic Module

Expand TC7 Project Ethernet Slot
    [Arguments]                                                                              ${project_name}
    ${ethernet_slot_xpath}=                                                                  Expand Saved Project Ethernet Slot    ${project_name}    ${CONTROL_SYSTEM}
    RETURN                                                                                   ${ethernet_slot_xpath}

Verify TC7 Devices Present In Ethernet Slot
    [Arguments]                                                                              ${ethernet_slot_xpath}    @{device_names}
    FOR    ${device_name}    IN    @{device_names}
        ${device_xpath}=                                                                     Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_child_by_name_under_node]
        ...                                                                                  ${ethernet_slot_xpath}    ${device_name}
        Wait Until Element Is Visible                                                        xpath:${device_xpath}    timeout=10s
    END

    
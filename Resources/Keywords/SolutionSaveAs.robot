*** Settings ***
Library    ../Utils/native_dialog.py
Resource    ../Helper/Helpers.robot
Resource    ToolbarMenu.robot
Resource    import.robot


*** Keywords ***
Save As Project Copy
    [Arguments]    ${add_to_existing_solution}=${True}    ${unlink_ui_projects}=${False}    ${custom_project_name}=${EMPTY}    ${external_folder}=${EMPTY}    ${cancel_destination_picker}=${False}    ${expected_cancel_project_name}=${EMPTY}
    Click on save as hamberger menu
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[save_as_dialog][title]    timeout=10s
    ${suggested_name}=    SeleniumLibrary.Get Value    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]
    ${project_name}=    Set Variable    ${suggested_name}
    IF    $custom_project_name != ''
        Clear Element Text    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]
        Input Text    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]    ${custom_project_name}
        SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]    TAB
        ${project_name}=    Set Variable    ${custom_project_name}
    END
    Set Save As Checkbox State    ${CCIDE_Locators}[save_as_dialog][unlink_ui_projects_checkbox]    ${unlink_ui_projects}
    Set Save As Checkbox State    ${CCIDE_Locators}[save_as_dialog][add-to_existing_solution_checkbox]    ${add_to_existing_solution}
    IF    not $add_to_existing_solution
        IF    $cancel_destination_picker
            Dismiss Native Save As Picker
            ${save_as_still_open}=    Run Keyword And Return Status
            ...    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[save_as_dialog][title]    timeout=2s
            IF    not ${save_as_still_open}
                Click on save as hamberger menu
                Wait Until Element Is Visible    xpath:${CCIDE_Locators}[save_as_dialog][title]    timeout=10s
                ${expected_cancel_project_name}=    Set Variable    ${suggested_name}
            ELSE IF    $expected_cancel_project_name == ''
                ${expected_cancel_project_name}=    Set Variable    ${suggested_name}
            END
            ${reset_name}=    SeleniumLibrary.Get Value    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]
            Should Be Equal As Strings    ${reset_name}    ${expected_cancel_project_name}
            Click Element    xpath:${CCIDE_Locators}[save_as_dialog][cancel_btn]
            Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[save_as_dialog][title]    timeout=10s
            RETURN    ${project_name}
        END
        Should Not Be Empty    ${external_folder}    An external destination folder is required when Add to existing solution is unchecked.
        Create Directory    ${external_folder}
        Wait Until Element Is Visible    xpath:${CCIDE_Locators}[save_as_dialog][project_directory]    timeout=10s
        Clear Element Text    xpath:${CCIDE_Locators}[save_as_dialog][project_directory]
        Input Text    xpath:${CCIDE_Locators}[save_as_dialog][project_directory]    ${external_folder}
        SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[save_as_dialog][project_directory]    TAB
        ${selected_folder}=    SeleniumLibrary.Get Value    xpath:${CCIDE_Locators}[save_as_dialog][project_directory]
        Should Be Equal As Strings    ${selected_folder}    ${external_folder}
        Wait Until Element Is Visible    xpath:${CCIDE_Locators}[save_as_dialog][title]    timeout=10s
    END
    IF    $custom_project_name != ''
        Clear Element Text    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]
        Input Text    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]    ${custom_project_name}
        SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]    TAB
        ${project_name}=    Set Variable    ${custom_project_name}
    END
    ${actual_project_name}=    SeleniumLibrary.Get Value    xpath:${CCIDE_Locators}[save_as_dialog][new_project_name]
    Should Be Equal As Strings    ${actual_project_name}    ${project_name}
    Wait Until Element Is Enabled    xpath:${CCIDE_Locators}[save_as_dialog][save_btn]    timeout=10s
    Click Element    xpath:${CCIDE_Locators}[save_as_dialog][save_btn]
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[save_as_dialog][title]    timeout=20s
    RETURN    ${project_name}

Set Save As Checkbox State
    [Arguments]    ${locator}    ${should_be_selected}
    ${is_selected}=    Run Keyword And Return Status    Checkbox Should Be Selected    xpath:${locator}
    IF    $should_be_selected and not $is_selected
        Select Checkbox    xpath:${locator}
    ELSE IF    not $should_be_selected and $is_selected
        Unselect Checkbox    xpath:${locator}
    END

Dismiss Native Save As Picker
    ${os_name}=    Get Operating System Name
    IF    $os_name == 'Darwin'
        ${escape_result}=    Run Process    osascript
        ...    -e    tell application "Crestron Construct" to activate
        ...    -e    tell application "System Events" to key code 53
        ...    stdout=PIPE    stderr=PIPE
        Should Be Equal As Integers    ${escape_result.rc}    0    msg=Native macOS Escape failed: ${escape_result.stderr}
    ELSE IF    $os_name == 'Windows'
        # Posts IDCANCEL to the picker window; unlike key presses this works on a locked/minimized VM session.
        Cancel Native Dialog    process_name=Crestron Construct.exe    timeout=10
    ELSE
        Fail    Native destination picker cancellation is unsupported on ${os_name}.
    END

Select Project In Solution Explorer
    [Arguments]    ${project_name}
    ${project_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][summary_details_project_name]
    ...    replacing_value={project_name}    new_value=${project_name}
    Wait Until Element Is Visible    xpath:${project_xpath}    timeout=10s
    Click Element    xpath:${project_xpath}

Expand Saved Project Ethernet Slot
    [Arguments]    ${project_name}    ${control_system}
    ${project_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][summary_details_project_name]
    ...    replacing_value={project_name}    new_value=${project_name}
    Wait Until Element Is Visible    xpath:${project_xpath}    timeout=10s
    ${project_expanded_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][project_row_expander_expanded_by_name]
    ...    replacing_value={project_name}    new_value=${project_name}
    ${project_expanded}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${project_expanded_xpath}
    IF    not ${project_expanded}
        ${project_collapsed_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[solution_explorer][details][project_row_expander_collapsed_by_name]
        ...    replacing_value={project_name}    new_value=${project_name}
        Wait Until Element Is Visible    xpath:${project_collapsed_xpath}    timeout=10s
        Click Element    xpath:${project_collapsed_xpath}
        Wait Until Element Is Visible    xpath:${project_expanded_xpath}    timeout=10s
    END
    ${hardware_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][project_hardware_by_name]
    ...    replacing_value={project_name}    new_value=${project_name}
    ${hardware_xpath}=    Custom Dynamically Change the XPath
    ...    ${hardware_xpath}
    ...    replacing_value={control_system}    new_value=${control_system}
    Wait Until Element Is Visible    xpath:${hardware_xpath}    timeout=10s
    Expand Tree Node By XPath    ${hardware_xpath}
    ${ethernet_slot_xpath}=    Dynamic XPath Change for Child Under Parent
    ...    ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...    ${hardware_xpath}    Slot-02: Ethernet Devices
    Wait Until Element Is Visible    xpath:${ethernet_slot_xpath}    timeout=10s
    Expand Tree Node By XPath    ${ethernet_slot_xpath}
    RETURN    ${ethernet_slot_xpath}

Reopen Solution And Select Project
    [Arguments]    ${solution_file}    ${project_name}
    ${project_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][summary_details_project_name]
    ...    replacing_value={project_name}    new_value=${project_name}
    ${project_already_open}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath:${project_xpath}    timeout=2s
    IF    ${project_already_open}
        Click Element    xpath:${project_xpath}
        RETURN
    END
    ${file_menu_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][file][file_link]    timeout=2s
    IF    ${file_menu_visible}
        Click Element    xpath:${CCIDE_Locators}[menu][file][file_link]
        Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]    timeout=5s
        Click Element    xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
        Wait Until Element Is Visible    ${CCIDE_Locators}[solution_create][open_existing_solution]    timeout=20s
    END
    import.Open Existing Solution With Native Explorer    ${solution_file}
    Select Project In Solution Explorer    ${project_name}
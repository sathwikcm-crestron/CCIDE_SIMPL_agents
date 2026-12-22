*** Settings ***
Resource                                                                                      Resources/Keywords/CompilationLogic.robot

*** Keywords ***
Ensure Component Palette Is Visible
    ${block_manager_visible}=                                                                 Block Manager Palette Is Visible
    IF    not ${block_manager_visible}
        Click Element                                                                          xpath:${CCIDE_Locators}[menu][view][view_link]
        Wait Until Element Is Visible                                                          xpath:${CCIDE_Locators}[menu][view][block_manager]    timeout=5s
        Click Element                                                                          xpath:${CCIDE_Locators}[menu][view][block_manager]
    END
    Wait Until Keyword Succeeds                                                                10s    250ms    Component Palette Should Be Visible

Block Manager Palette Is Visible
    ${is_visible}=                                                                             Execute Javascript
    ...                                                                                         var dock = document.querySelector('igc-dockmanager'); var pane = dock && dock.shadowRoot && dock.shadowRoot.querySelector('[aria-label="Block Manager"]'); if (!pane) return false; var rect = pane.getBoundingClientRect(); return rect.width > 0 && rect.height > 0;
    RETURN    ${is_visible}

Component Palette Should Be Visible
    ${is_visible}=                                                                             Block Manager Palette Is Visible
    Should Be True                                                                              ${is_visible}

Drag and Drop Components
    [Arguments]                                                                              @{LIST}
    Ensure Component Palette Is Visible
    FOR    ${control}    IN    @{LIST}
        ${component}=        Set Variable                                                    ${control['component']}

        ${left}=             Set Variable                                                    ${control['left']}

        ${top}=              Set Variable                                                    ${control['top']}
    
        ${name}=             Set Variable                                                    ${control['name']}
        
        IF    'widget' not in '${name}'.lower()
            DragNDrop Component Onto Canvas                                                  component=${component}      left=${left}      top=${top}
            Sleep                                                                            1s
        ELSE
            DragNDrop Component Onto Canvas                                                  component=${component}    widget_name=${name}      left=${left}      top=${top}
            Sleep                                                                            1s
        END
        
        Wait Until Element Is Visible                                                          ${CCIDE_locators}[canvas][canvas_iframe]    timeout=15s
        Select Frame                                                                          ${CCIDE_locators}[canvas][canvas_iframe]
        ${component_selected}=                                                               Catenate        SEPARATOR=    ${CCIDE_locators}[canvas][canvas_${component}]        [contains(@class, 'gjs-selected')]
        ${comp_visible}=                                                                     Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    ${component_selected}
        IF    not ${comp_visible}
            Click Element                                                                    ${CCIDE_locators}[canvas][canvas_${component}]
            Sleep                                                                            1s
        END
        Unselect Frame
  
        ${ctl_name}=                                                                         Get Selected Canvas Component Name
        Log                                                                                  ${ctl_name}
        Should Be Equal As Strings                                                           ${ctl_name}    ${name}   

        IF    '${name}' == 'Dpad' or '${name}' == 'Keypad'
            Enable Contracts                                                                 ${CCIDE_Locators}[component_property][dpad_keypad_digital_start_join]
        ELSE IF    '${name}' == 'Button'
            Enable Contracts                                                                 ${CCIDE_Locators}[component_property][btn_press_contract_join]    
        ELSE IF    '${name}' == 'Button List'
            Enable Contracts                                                                 ${CCIDE_Locators}[component_property][button_list_contract_join]  
        ELSE IF    '${name}' == 'Toggle'
            Enable Contracts                                                                 ${CCIDE_Locators}[component_property][toggle_press_contract_join]  
        END     

    END
    
Enable Contracts
    [Arguments]                                                                              ${path}
    Wait Until Element Is Visible                                                            ${path}    timeout=10s
    Sleep                                                                                    3s
    Click Element                                                                            ${path}

Get Selected Canvas Component Name
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[component_property][settings_input_values]    timeout=15s
    ${component_name}=                                                                       SeleniumLibrary.Get Value    ${CCIDE_Locators}[component_property][settings_input_values]
    RETURN    ${component_name}


Set Device UI Project And External CHD
    [Arguments]                                                                              ${device_name}    ${solution_project}    ${external_chd_path}=${EMPTY}
    [Documentation]                                                                          Selects and verifies a device's UI Project assignment and optional external CHD path.
    ${device_xpath}=                                                                         Dynamic XPath Change for Device Logic and Module    element_name=${device_name}
    Wait For Project Explorer Element With Scroll Fallback                                   xpath:${device_xpath}    timeout=10s
    Scroll Element Into View                                                                 xpath:${device_xpath}
    #Execute Javascript                                                                        var el=document.querySelector('div[id*="${device_name}"]'); if(el) el.scrollIntoView({block:'center'});
    Double Click Element                                                                     xpath:${device_xpath}
    Sleep                                                                                    1s
    Verify Device Logic Module Is Open using Double Click                                    ${device_name}        ${device_name}
    Safe Click Element                                                                       xpath:${device_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    timeout=10s
    Select From List By Label                                                                ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    ${solution_project}
    ${selected_project}=                                                                     Get Selected List Label    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]
    Should Be Equal As Strings                                                               ${selected_project}    ${solution_project}
    ${external_locator}=                                                                     Set Variable    ${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]
    Wait Until Element Is Visible                                                            ${external_locator}    timeout=10s
    IF    '${external_chd_path}' == ''
        ${current_external_path}=                                                            SeleniumLibrary.Get Value    ${external_locator}
        Should Be Empty                                                                      ${current_external_path}
    ELSE
        Click Element                                                                        ${external_locator}
        Input Text                                                                           ${external_locator}    ${external_chd_path}
        SeleniumLibrary.Press Keys                                                           ${external_locator}    ENTER
        ${current_external_path}=                                                            SeleniumLibrary.Get Value    ${external_locator}
        Should Be Equal As Strings                                                           ${current_external_path}    ${external_chd_path}
    END
    Close Device Logic Module


Create UI Project And Add Page
    [Arguments]                                                                              ${project_name}        ${page_name}
    Custom Add UI Project                                                                    sol_name=${project_name}
    Sleep                                                                                    5s
    Click Element                                                                            xpath://div[@title='${project_name}']
    Sleep                                                                                    3s
    ${project_name}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${project_name}
    Custom Add Page to Project                                                               page_name=${page_name}        project=${project_name}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][UI_Project_title]    timeout=10s
    Log                                                                                      Ui Property Pane is Visible
    Element Should Be Visible                                                                dom:${CCIDE_ShadowRoot}[property_pane]

DragNDrop Component Onto Canvas
  [Documentation]                                                                            This drags and drops a component onto canvas
  [Arguments]                                                                                ${component}        ${widget_name}=${None}    ${left}=0    ${top}=0
  IF                                                                                         "${widget_name}" != "${None}"
    ${locator}=                                                                              Replace String    ${CCIDE_locators}[component][${component}_component]        WIDGETNAME        ${widget_name}
  ELSE
    ${locator}=                                                                              Set Variable      ${CCIDE_locators}[component][${component}_component]
  END
  Wait Until Page Contains Element                                                           ${locator}
  # NEW: the component palette image can be present in the DOM (satisfying "Wait Until Page
  # Contains Element") before it actually has a rendered size/location (confirmed via
  # screenshot 2804 + ElementNotInteractableException "[object HTMLImageElement] has no size
  # and location" from "Scroll Element Into View"). "Wait Until Element Is Visible" polls
  # is_displayed()/size repeatedly instead of checking once, so wait for real visibility
  # before attempting to scroll to/interact with it. Bumped timeout to 30s (confirmed via a
  # later screenshot that the whole page designer, palette included, can still be blank white
  # 10s after the page tab opens - it is a slow-rendering iframe, not a broken locator).
  Wait Until Element Is Visible                                                              ${locator}    timeout=30s
  Scroll Element Into View                                                                   ${locator}
  Element Should Be Visible                                                                  ${locator}
  Log Screenshot
  # Use javascript to copy variables.
  ${js}                                                                                      Get File        ${EXECDIR}/Resources/Utils/dragndropui.js
    ${drag_ok}=                                                                              Execute Javascript
    ...                                                                                      ${js}; return DragNDrop("${locator}", "${CCIDE_locators}[canvas][canvas_wrapper]", ${left}, ${top});
    Should Be True                                                                           ${drag_ok}
    ...                                                                                      Product issue: Canvas drag and drop failed for component='${component}'. Source='${locator}', target='${CCIDE_locators}[canvas][canvas_wrapper]'.
    Wait Until Element Is Visible                                                              ${CCIDE_locators}[canvas][canvas_iframe]    timeout=15s
    Select Frame                                                                               ${CCIDE_locators}[canvas][canvas_iframe]
    ${canvas_component}=                                                                       Set Variable    ${CCIDE_locators}[canvas][canvas_${component}]
    Wait Until Element Is Visible                                                              ${canvas_component}    timeout=10s
        ${component_xpath}=                                                                         Replace String    ${canvas_component}    xpath=    ${EMPTY}
        ${component_selected}=                                                                     Set Variable    xpath:${component_xpath}/ancestor-or-self::*[contains(concat(' ', normalize-space(@class), ' '), ' gjs-selected ')][1]
        ${comp_selected}=                                                                          Run Keyword And Return Status
        ...                                                                                         Wait Until Keyword Succeeds    5s    250ms    Element Should Be Visible    ${component_selected}
    IF    not ${comp_selected}
        Click Element                                                                            ${canvas_component}
                Wait Until Keyword Succeeds                                                            5s    250ms    Element Should Be Visible    ${component_selected}
        END
  Unselect Frame
  Log Screenshot


Get Operating System Name
    ${result}=    Evaluate     __import__('platform').system()
    [Return]        ${result}


Drag and Drop Signal from Device/Logic/Module to Device/Logic/Module
    [Documentation]    Names the source signal DragNDrop, tiles both symbols horizontally, drags it onto the target and verifies it landed.
    [Arguments]    ${src_name}    ${tgt_name}    ${src_signal_side}    ${tgt_signal_side}
    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    # The tree re-renders after module edits, so the first lookup can go stale.
    Wait Until Keyword Succeeds    5x    1s    Open Device Logic Module    ${src_name}
    Verify Device Logic Module Is Open using Double Click    ${src_name}    ${src_name}
    Add Signal name to Logic    ${src_name}    ${src_signal_side}    DragNDrop
    ${source_text}=    Get Signal Text    ${src_name}    ${src_signal_side}
    Should Be Equal As Strings    ${source_text}    DragNDrop    msg=${src_name} ${src_signal_side} was not renamed to DragNDrop.

    Wait Until Keyword Succeeds    5x    1s    Open Device Logic Module    ${tgt_name}
    Click Element    xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][view][menu_horizontal]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[menu][view][menu_horizontal]
    Sleep    2s

    # The editor drags the current selection, so the source pin must be selected first.
    Select Signal On A Logic    ${src_name}    ${src_signal_side}
    ${source_xpath}    ${found}=    Get Exact Visible Pin    ${src_name}    ${src_signal_side}
    Should Be True    ${found}    msg=${src_name} ${src_signal_side} is not visible.
    ${target_xpath}    ${found}=    Get Exact Visible Pin    ${tgt_name}    ${tgt_signal_side}
    Should Be True    ${found}    msg=${tgt_name} ${tgt_signal_side} is not visible.
    # Signal pins need real DragEvents; dragndropcolor.js fired plain Events the editor ignored.
    ${js}=    Get File    ${EXECDIR}/Resources/Utils/dragndrop_signal.js
    Execute Javascript    ${js}; return DragNDrop(arguments[0], arguments[1]);
    ...    ARGUMENTS    (${source_xpath}//span)[1]    (${target_xpath}//span)[1]
    # A target pin that already has a signal asks before it is replaced.
    ${overwrite}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${CCIDE_Locators}[overwrite_dialog][confirm_title]    timeout=3s
    IF    ${overwrite}
        Click Element    ${CCIDE_Locators}[overwrite_dialog][confirm_yes]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[overwrite_dialog][confirm_title]    timeout=10s
    END
    Wait Until Keyword Succeeds    10s    1s    Signal Text Should Be    ${tgt_name}    ${tgt_signal_side}    DragNDrop
    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

Signal Text Should Be
    [Arguments]    ${name}    ${signal_side}    ${expected}
    ${actual}=    Get Signal Text    ${name}    ${signal_side}
    Should Be Equal As Strings    ${actual}    ${expected}    msg=${name} ${signal_side} shows '${actual}', expected '${expected}'; the drop did not land.

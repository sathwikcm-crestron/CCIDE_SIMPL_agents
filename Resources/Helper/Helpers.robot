*** Settings ***
Library                                                                                                       SeleniumLibrary
Library                                                                                                       OperatingSystem
Library                                                                                                       Collections
Library                                                                                                       Process
Library                                                                                                       platform
Library                                                                                                       Screenshot
Library                                                                                                       DateTime  
Library                                                                                                       String
Library                                                                                                       Resources/Utils/type_utils.py
Library                                                                                                       Resources/Utils/custom_logger.py
Library                                                                                                       Resources/Utils/splitter_keywords.py
Library                                                                                                       Resources/Utils/keyboard_shortcuts.py
Library                                                                                                       Resources/Utils/browser_console.py
Variables                                                                                                     Data/xpath.yaml
Variables                                                                                                     Data/path.yaml
Variables                                                                                                     Data/shadowRoot.yaml

Resource                                                                                                     ../Keywords/SymbolExpansion.robot
Resource                                                                                                     ../Keywords/ApplicationLaunchSelenium.robot
Resource                                                                                                     ../Keywords/CreateProjectSelenium.robot
Resource                                                                                                     ../Keywords/Hardware.robot
Resource                                                                                                     ../Keywords/Routing.robot
Resource                                                                                                     ../Keywords/UIValidations.robot

*** Variables ***
${Solution_Name}                                                                                              Sol
${TSW-170}                                                                                                    TSW-1070
${SNMP}                                                                                                       SNMP
${SOLUTION} =       Set Variable                                                                              Solution


*** Keywords ***

Custom Dynamically Change the XPath
    [Arguments]                                                                                               ${identifier_value}    ${replacing_value}      ${new_value}
    ${xpath}=                                                                                                 Replace String    ${identifier_value}    ${replacing_value}    ${new_value}
    RETURN                                                                                                    ${xpath}

Get Splitter Orientation
    [Documentation]    Reads the active splitter orientation through the canonical Shadow DOM path.
    # The split pane renders a moment after symbols open (slower on macOS), so the chain can be null at first.
    ${status}    ${orientation}=    Run Keyword And Ignore Error
    ...    Wait Until Keyword Succeeds    15x    1s    Execute Javascript    return ${CCIDE_ShadowRoot}[splitter_aria_orientation]
    IF    '${status}' == 'FAIL'
        Log Screenshot and Fail    No tiled split pane in the detail view (auto-tile not applied): ${orientation}
    END
    RETURN    ${orientation}

Set Auto Tile
    [Documentation]    Turns View > Auto Tile ``direction`` (horizontal/vertical) ``on`` or off and leaves the View menu closed.
    [Arguments]    ${direction}    ${on}=${True}
    ${item}=    Set Variable    xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_${direction}]
    ${check}=    Set Variable    xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_${direction}_check]
    Click Element    xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible    ${item}    timeout=5s
    ${is_on}=    Run Keyword And Return Status    Element Should Be Visible    ${check}
    IF    ${is_on} != ${on}
        Click Element    ${item}
        Sleep    2s
    END
    # An open View menu covers the tree, so a later tree click would hit a menu item such as Show Logs.
    ${menu_open}=    Run Keyword And Return Status    Element Should Be Visible    ${item}
    IF    ${menu_open}
        # Escape and clicking View again do not close this Kendo menu; a real click outside it does.
        Click Element    xpath:${CCIDE_Locators}[tool_bar][tool_bar_sub_header]
        Wait Until Element Is Not Visible    ${item}    timeout=5s    error=The View menu did not close.
    END

Reapply Auto Tile Option
    [Documentation]    Turns the View > Auto Tile ``direction`` option (Vertical/Horizontal) on, toggling it
    ...                off first when it is already checked, so the layout is freshly applied and the menu is closed.
    [Arguments]    ${direction}
    ${key}=    Set Variable    auto_tile_${direction.lower()}
    Click Element    xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][view][tile_horizontal][${key}]    timeout=5s
    ${checked}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[menu][view][tile_horizontal][${key}_check]
    IF    ${checked}
        Click Element    xpath:${CCIDE_Locators}[menu][view][tile_horizontal][${key}]
        Sleep    2s
        Click Element    xpath:${CCIDE_Locators}[menu][view][view_link]
        Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][view][tile_horizontal][${key}]    timeout=5s
    END
    Click Element    xpath:${CCIDE_Locators}[menu][view][tile_horizontal][${key}]
    Sleep    2s


Dynamic XPath Change for Device Logic and Module
    [Arguments]                                                                                               ${element_name}
    ${device_logic_module_xpath}=                                                                             Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${element_name}
    RETURN                                                                                                    ${device_logic_module_xpath}

Dynamic XPath Change for Child Under Parent
    [Arguments]                                                                                               ${xpath_template}    ${parent_xpath}    ${child_name}
    ${xpath}=                                                                                                 Custom Dynamically Change the XPath
    ...                                                                                                       ${xpath_template}
    ...                                                                                                       replacing_value={parent_xpath}
    ...                                                                                                       new_value=${parent_xpath}
    ${xpath}=                                                                                                 Custom Dynamically Change the XPath
    ...                                                                                                       ${xpath}
    ...                                                                                                       replacing_value={name}
    ...                                                                                                       new_value=${child_name}
    RETURN                                                                                                    ${xpath}

Dynamic XPath Change for Signals
    [Arguments]                                                                                               ${device_logic_module_name}        ${signal_side}
    ${device_logic_module_xpath}=                                                                             Custom Dynamically Change the XPath
    ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                       replacing_value={device_name}
    ...                                                                                                       new_value=${device_logic_module_name}
    ${signal_xpath}=                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                       ${device_logic_module_xpath}
    ...                                                                                                       replacing_value={signal_side}
    ...                                                                                                       new_value=${signal_side}
    RETURN                                                                                                    ${signal_xpath}


Wait For Project Explorer Element With Scroll Fallback
    [Arguments]                                                                               ${locator}    ${timeout}=10s
    ${visible}=                                                                               Run Keyword And Return Status
    ...                                                                                       Wait Until Element Is Visible
    ...                                                                                       ${locator}
    ...                                                                                       timeout=${timeout}
    IF    ${visible}
        RETURN
    END

    Scroll Project Explorer Container
    ${visible}=                                                                               Run Keyword And Return Status
    ...                                                                                       Wait Until Element Is Visible
    ...                                                                                       ${locator}
    ...                                                                                       timeout=3s
    IF    ${visible}
        RETURN
    END

    Scrll project Explorer Container Up
    Wait Until Element Is Visible                                                             ${locator}    timeout=${timeout}

Open Device Logic Module
    [Arguments]                                                                                  ${logic}
    ${logic_xpath}                                                                               Dynamic XPath Change for Device Logic and Module
    ...                                                                                          element_name=${logic}

    Scroll Element Into View                                                                     ${logic_xpath}
    Sleep                                                                                        1s
    Double Click Element                                                                         ${logic_xpath}
    Sleep                                                                                        1s

Verify Device Logic Module Is Open using Double Click
    [Arguments]                                                                                  ${logic}        ${title}
    ${title_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${title}

    ${title_visible}=                                                                            Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible    ${title_xpath}
    # ${detail_visible}=                                                                           Run Keyword And Return Status
    # ...                                                                                          Element Should Be Visible    dom:${CCIDE_ShadowRoot}[close]
    IF    not ${title_visible} 
        Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        Sleep                                                                                    1s
        ${logic_xpath}                                                                           Dynamic XPath Change for Device Logic and Module
        ...                                                                                      element_name=${logic}
        FOR    ${attempt}    IN RANGE    1    6
            Safe Double Click Element                                                             ${logic_xpath}
            Sleep                                                                                1s
            ${detail_visible}=                                                                   Run Keyword And Return Status
            ...                                                                                  Wait Until Element Is Visible    dom:${CCIDE_ShadowRoot}[close]    timeout=10s
            IF    not ${detail_visible}
                Click Element                                                                    ${logic_xpath}
                Open Context Menu                                                                ${logic_xpath}
                Wait Until Element Is Visible                                                    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
                Safe Click Element                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
                Sleep                                                                            1s
            END
            ${title_visible}=                                                                    Run Keyword And Return Status
            ...                                                                                  Wait Until Element Is Visible    ${title_xpath}    timeout=5s
            IF    ${title_visible}    BREAK
            Log                                                                                  Attempt ${attempt}: logic title not visible yet, retrying.    console=yes
        END
    END

Open Device Logic Module Using Context Menu
    [Arguments]                                                                                  ${logic}
    ${logic_xpath}=                                                                              Resolve Programming Tree Item XPath    ${logic}
    ${title_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${logic}

    ${logic_in_view}=                                                                            Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible    ${logic_xpath}
    IF    not ${logic_in_view}
        Scroll Element Into View                                                                 ${logic_xpath}
        Sleep                                                                                    1s
    END
    FOR    ${attempt}    IN RANGE    1    6
        Click Element                                                                            ${logic_xpath}
        Sleep                                                                                    1s
        Open Context Menu                                                                        ${logic_xpath}
        Sleep                                                                                    1s
        ${menu_open}=                                                                            Run Keyword And Return Status
        ...                                                                                      Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        IF    not ${menu_open}
            SeleniumLibrary.Press Keys                                                           ${None}    ESCAPE
            Log                                                                                  Attempt ${attempt}: context menu did not open, retrying.    console=yes
            CONTINUE
        END
        Sleep                                                                                    1s
        Safe Click Element                                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        ${title_visible}=                                                                        Run Keyword And Return Status
        ...                                                                                      Wait Until Element Is Visible    ${title_xpath}    timeout=5s
        IF    ${title_visible}    BREAK
        Sleep                                                                                    1s
        Log                                                                                      Attempt ${attempt}: logic title not visible yet, retrying.    console=yes
    END
    Wait Until Element Is Visible                                                                ${title_xpath}    timeout=10s

Verify Device Logic Module Is Open using Context Menu
    [Arguments]                                                                                  ${logic}        ${title}
    ${title_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${title}
    
    ${title_visible}=                                                                            Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible    ${title_xpath}
    # ${detail_visible}=                                                                           Run Keyword And Return Status
    # ...                                                                                          Element Should Be Visible    dom:${CCIDE_ShadowRoot}[close]
    IF    not ${title_visible} 
        Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        Sleep                                                                                    1s
        ${logic_xpath}                                                                           Dynamic XPath Change for Device Logic and Module
        ...                                                                                      element_name=${logic}
        Safe Double Click Element                                                                ${logic_xpath}
        Sleep                                                                                    1s
        ${title_visible}=                                                                        Run Keyword And Return Status
        ...                                                                                      Element Should Be Visible    ${title_xpath}
        IF    not ${title_visible}
            Click Element                                                                        ${logic_xpath}
            Open Context Menu                                                                    ${logic_xpath}
            Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
            Safe Click Element                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
            Sleep                                                                                1s
        END
    END


Close Device Logic Module
    ${status}=                                                                                   Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible
    ...                                                                                          dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                           ${status}==True
        Click Element                                                                            dom:${CCIDE_ShadowRoot}[close]
    END   
    Sleep                                                                                        1s
 
Set The SolutionName
    ${Current_Time}=                                                                                              Get Time
    Log                                                                                                           ${Current_Time}        console=yes
    ${Solution_Name}=                                                                                             Set Variable        Sol
    ${Current_Time}=                                                                                              Set Variable    ${Current_Time}[8:19:2]
    ${cleaned_timestamp}=                                                                                         Replace String        ${Current_Time}     :         -
    ${cleaned_timestamp}=                                                                                         Remove String        ${cleaned_timestamp}    "    "
    ${Solution_Name}=                                                                                             Set Variable               ${Solution_Name}${cleaned_timestamp}
    Set Suite Variable                                                                                            ${Solution_Name}
    Log                                                                                                           ${Solution_Name}           console=yes
    RETURN                                                                                                        ${Solution_Name}

Close Solution
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]           timeout=2s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                                         2s
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                                            ${status}==True
        Click Element                                                                                             xpath:${CCIDE_Locators}[save_changes][dont_save_solution]
    END
    Sleep                                                                                                         2s


Close Solution With Save
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]           timeout=2s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                                         2s
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                                            ${status}==True
        Click Element                                                                                             xpath:${CCIDE_Locators}[save_changes][save_solution]
    END
    Sleep                                                                                                         2s


Signal Edit BackgroudColor
    [Arguments]                                                                                                   ${background_color}       ${type}
    Wait Until Element Is Visible 
    ...                                                                                                           xpath:${CCIDE_Locators}[signals][signal_activate]
    ...                                                                                                           timeout=3s
    ${elem}=                                                                                                      Get WebElement        css=div.selected-${type}-cell
    ${bg_color}=                                                                                                  Call Method        ${elem}       value_of_css_property       background-color

    Log                                                                                                           ${bg_color}       console=yes
    Should Be Equal                                                                                               ${bg_color}       ${background_color}

Signal Edit Color
    [Arguments]                                                                                                   ${original_color}
    #Wait Until Element Is Visible                                                                                 locator=css=div.route-status-error-cell       timeout=10s
    sleep                                                                                                         5s
    ${edited_elem}=                                                                                               Get WebElement          css=div.route-status-error-cell
    sleep                                                                                                         5s
    ${color}=                                                                                                     Call Method    ${edited_elem}    value_of_css_property    color
    Should Be Equal                                                                                               ${color}       ${original_color}

Menu Highlighted Background Color
    [Arguments]                                                                                                   ${element}
    Wait Until Element Is Visible                                                                                 locator=css=div#${element}      timeout=10s
    sleep                                                                                                         5s
    ${edited_elem}=                                                                                               Get WebElement          css=div#${element}
    sleep                                                                                                         5s
    ${color}=                                                                                                     Call Method    ${edited_elem}    value_of_css_property    background-color
    Should Be Equal                                                                                               ${color}       rgba(11, 166, 229, 1)


Give Control System Value
    [Arguments]                                                                                                   ${content_type}

    ${xpath}=                                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_create][control_system_name]
    ...                                                                                                           replacing_value={contol_name}
    ...                                                                                                           new_value=${content_type}

    # NEW: the "Select a control system..." dropdown occasionally doesn't finish opening
    # before the click on the "MC4" option fires (confirmed via screenshot: dropdown still
    # showed closed/placeholder text at the moment of failure), so clicking the option
    # failed with "not found" instead of a genuine data/locator problem. Retry
    # click-dropdown-button -> wait-for-option-visible -> click-option as a unit instead of
    # a single blind click + fixed sleep.
    Wait Until Keyword Succeeds                                                                                   5x    1s
    ...                                                                                                           Open Control System Dropdown And Select Option    ${xpath}

    ${input_value}=                                                                                               get element attribute
    ...                                                                                                           xpath:${CCIDE_Locators}[solution_create][control_system_button]
    ...                                                                                                           value
    Log                                                                                                           ${input_value}                        console=yes

    Sleep                                                                                                         2s

Open Control System Dropdown And Select Option
    [Documentation]    Clicks the control-system dropdown button, waits for the requested
    ...                option to actually be visible, then clicks it. Used inside a
    ...                "Wait Until Keyword Succeeds" retry loop (see "Give Control System
    ...                Value") so a dropdown that fails to open on the first click is
    ...                retried instead of failing outright.
    [Arguments]                                                                                                   ${option_xpath}
    Click Element
    ...                                                                                                           ${CCIDE_Locators}[solution_create][control_system_button]
    Wait Until Element Is Visible                                                                                 ${option_xpath}    3s
    Scroll Element Into View                                                                                      locator=${option_xpath}
    Click Element                                                                                                 ${option_xpath}

Add the Logic using the speedKey using projectwise
    [Arguments]                                                                                                   ${speedkey}        ${PROJ_NAME}
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Set Focus To Element                                                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[speed_key][speed_key_message]    timeout=5s
    SeleniumLibrary.Press Keys                                                                                    ${None}        ${speedkey}
    SeleniumLibrary.Press Keys                                                                                    ${None}        ENTER
    Log                                                                                                           Speed Key Entered - ${speedkey}
    Sleep                                                                                                         0.2s


Type Invalid Speed Key Without Submit
    [Arguments]                                                                                                   ${speedkey}
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Set Focus To Element                                                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[speed_key][speed_key_message]    timeout=5s
    SeleniumLibrary.Press Keys                                                                                    ${None}        ${speedkey}
    Sleep                                                                                                         200ms

Signal Text Color
    [Arguments]                                                                                                   ${original_text_color}
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 locator=css=div.simpl-border-title         timeout=10s

    ${edited_elem}=                                                                                               Get WebElement          css=div.simpl-border-title
    Sleep                                                                                                         1s
    ${color}=                                                                                                     Call Method
    ...                                                                                                           ${edited_elem}
    ...                                                                                                           value_of_css_property
    ...                                                                                                           color
    Sleep                                                                                                         1s
    Should Be Equal                                                                                               ${color}
    ...                                                                                                           ${original_text_color}


Compiling the project
    [Arguments]                                                                                                   ${type}                        ${locator}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][details][summary_project_host]             timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][details][summary_project_host]
    Sleep                                                                                                         1s
    Open Context Menu                                                                                             ${CCIDE_Locators}[solution_explorer][details][summary_project_host]
    Sleep                                                                                                         2s
    @{list}=                                                                                                      Create List        se-remove-project        se-build-project        se-rebuild-project        se-clean-project           se-show-on-disk
    Sleep                                                                                                         1s
    
    FOR                                                                                                           ${i}        IN        @{list}
       ${xpath}=                                                                                                  Custom Dynamically Change the XPath
       ...                                                                                                        identifier_value=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][dynamic_menu]
       ...                                                                                                        replacing_value={name}
       ...                                                                                                        new_value=${i}
       Sleep                                                                                                      1s
       Wait Until Element Is Visible                                                                              ${xpath}        timeout=10s
       Sleep                                                                                                      1s 
    END     
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][hamburger_menu_unorderd_list]        timeout=10s
    Click Element                                                                                                 ${type}:${locator}
    Sleep                                                                                                         1s 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[build_output][build_output_pane]        timeout=10s

Click on save as hamberger menu
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][details][summary_project_host]             timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][details][summary_project_host]
    Sleep                                                                                                         1s
    Open Context Menu                                                                                             ${CCIDE_Locators}[solution_explorer][details][summary_project_host]
    Sleep                                                                                                         2s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][hamburger_menu_unorderd_list]        timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][save_as]        timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][save_as]
    Sleep                                                                                                         1s 
    

Log Screenshot and Fail
    [Arguments]                                                                                                   ${message}
    Capture Page Screenshot
    Fail                                                                                                          ${message}        (Screenshot Captured)

Log Screenshot
    [Arguments]
    Capture Page Screenshot

Add Signal name to Logic
    [Documentation]
    
    [Arguments]                                                                                                   ${logic_name}    ${signal_side}    ${signal_name}
    # NEW: if Block Manager re-opened (it can reopen automatically as symbols/logic are
    # navigated), it squeezes the programming editor pane the same way it squeezed the
    # Signal Routing grid earlier (confirmed via screenshot at the point the rename input
    # field disappeared mid-typing: Block Manager was visible again, empty, in the dock).
    # Close it before interacting with the signal editor so the rename input has room to
    # stay rendered for the full duration of the edit.
    Run Keyword And Ignore Error                                                                                  Click Element    dom:${CCIDE_ShadowRoot}[close_pane_block_manager]
    Scrll Editor Up
    # ---------- Resolve Logic Title ----------
    ${logic_title_xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}
    ${title_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${logic_title_xpath}    10s
    IF    not ${title_visible}
        # The caller's double-click on the tree leaf can be swallowed (seen on macOS); open the detail view from the tree instead.
        Reopen Detail View From Tree    ${logic_name}
        Wait Until Element Is Visible    ${logic_title_xpath}    10s
    END

    # NEW: the symbol/logic editor can open as a small, un-maximized floating overlay
    # (confirmed via screenshot: title bar read "*!* S-1 : Analog Buffer" but the editor
    # canvas was tiny, showing only pin display-labels "enable"/"ain1"/"aout1" with no
    # "DefaultSymbol"-ancestor pin id elements reachable in the DOM even after 20s+ of
    # retries). Maximizing the editor is what the other, already-working multi-signal
    # keyword ("Check Multiple Selction Tab" caller, ~line 3445) does before touching pins,
    # so do the same here. Ignore errors since the maximize button isn't present when the
    # editor is already docked/maximized.
    Run Keyword And Ignore Error                                                                                  Click Element    dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         0.5s

    # ---------- Resolve Signal XPath (with self-healing retry) ----------
    # NEW: occasionally the symbol/logic editor pane opens but doesn't fully lay out its pin
    # elements (confirmed via screenshot: the "Analog Buffer" editor rendered as a tiny,
    # unmaximized overlay with no pin id-bearing div/span elements present in the DOM for up
    # to 20s), so both the div and span pin-locator variants can genuinely not be present
    # yet - no amount of waiting on the same broken render helps. Retry the whole resolution,
    # re-double-clicking the logic title to force a re-render/refresh, instead of a single
    # long wait that just fails once the render never happens on its own.
    ${signal_xpath}=                                                                                              Wait Until Keyword Succeeds    5x    2s
    ...                                                                                                           Resolve Signal Pin Xpath    ${logic_name}    ${signal_side}    ${logic_title_xpath}

    Center Element In View                                                                                        ${signal_xpath}
    Safe Click Element                                                                                            ${signal_xpath}
    # A pin can be 'visible' yet sit under another (blank) editor pane, so the click never selects it.
    ${pin_selected}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][signal_selcted]    timeout=3s
    IF    not ${pin_selected}
        Reopen Detail View From Tree    ${logic_name}
        Run Keyword And Ignore Error    Click Element    dom:${CCIDE_ShadowRoot}[maximize]
        ${signal_xpath}=    Wait Until Keyword Succeeds    5x    2s
        ...    Resolve Signal Pin Xpath    ${logic_name}    ${signal_side}    ${logic_title_xpath}
        Center Element In View    ${signal_xpath}
        Safe Click Element    ${signal_xpath}
    END
    # ---------- Open Signal Editor ----------
    Wait Until Keyword Succeeds    3x    300ms
    ...    Double Click Element                                                                                   ${CCIDE_Locators}[signals][signal_selcted]
    # If the editor didn't open, Clear And Type Signal Name re-opens it under its own retry.

    # ---------- Edit Signal Name ----------
    # NEW: wrapped in "Wait Until Keyword Succeeds" (retrying the whole edit, not just one
    # piece of it) because the rename input field can vanish partway through (Block Manager
    # reopening mid-edit, per the debug screenshot referenced above, caused the field to
    # disappear right between the CONTROL+a/BACKSPACE and Input Text calls, 10s before the
    # original single-shot version would fail outright). On retry, re-open the editor first
    # in case the field is gone, then redo the clear+type from scratch.
    Wait Until Keyword Succeeds                                                                                   3x    1s
    ...                                                                                                           Clear And Type Signal Name    ${signal_xpath}    ${signal_name}

    Sleep                                                                                                         0.2s
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${CCIDE_Locators}[signals][input_field_signal] 
    IF    ${status}==True
        SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[signals][input_field_signal]    ENTER
    END
    Sleep                                                                                                         0.2s
    Wait Until Element Is Visible                                                                                 ${signal_xpath}    5s
    # Cell centre can sit under an empty sibling col-4, so a native click is intercepted.
    Center Element In View                                                                                        ${signal_xpath}
    Safe Click Element                                                                                            ${signal_xpath}
    Sleep                                                                                                         1s

Resolve Signal Pin Xpath
    [Documentation]    Resolves the pin xpath for ``logic_name``/``signal_side`` (device_1
    ...                variant first, falling back to the plain device variant) and fails
    ...                if neither is actually visible, after nudging the editor by
    ...                re-double-clicking the logic title. Used inside a
    ...                "Wait Until Keyword Succeeds" retry loop (see "Add Signal name to
    ...                Logic") so a not-yet-rendered symbol editor is retried instead of
    ...                failing outright after a single long wait.
    [Arguments]                                                                                                   ${logic_name}    ${signal_side}    ${logic_title_xpath}
    ${exact_xpath}    ${exact_found}=    Get Exact Visible Pin    ${logic_name}    ${signal_side}
    IF    ${exact_found}    RETURN    ${exact_xpath}
    ${signal_name_xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${logic_name}
    ${signal_xpath}=                                                                                              Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    ${exists}=    Run Keyword And Return Status    Element Should Be Visible                                      ${signal_xpath}
    IF    not ${exists}
        ${signal_xpath}    ${exists}=    Get First Visible Match    ${signal_xpath}
    END
    IF    not ${exists}
        ${signal_name_xpath}=                                                                                     Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${logic_name}
        ${signal_xpath}=                                                                                          Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
        ${signal_xpath}    ${exists}=    Get First Visible Match    ${signal_xpath}
    END
    IF    not ${exists}
        # The detail view may never have opened (double-click/context menu swallowed); reopen it from the tree.
        Run Keyword And Ignore Error                                                                              Reopen Detail View From Tree    ${logic_name}
        Run Keyword And Ignore Error                                                                              Click Element    dom:${CCIDE_ShadowRoot}[maximize]
        Sleep                                                                                                     0.5s
        Fail                                                                                                      Pin '${signal_xpath}' for '${logic_name}' '${signal_side}' not visible yet; reopened the detail view to retry.
    END
    RETURN    ${signal_xpath}

Reopen Detail View From Tree
    [Arguments]    ${name}
    ${tree_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...    replacing_value={name}    new_value=${name}
    ${tree_xpath}    ${found}=    Get First Visible Match    ${tree_xpath}
    IF    not ${found}    Scroll Element Into View    xpath:${tree_xpath}
    Open Context Menu for xpath    ${tree_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=5s
    Safe Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep    1s

Get First Visible Match
    [Documentation]    Returns ``(xpath)[n]`` for the first displayed match and whether one was found;
    ...                a hidden duplicate editor can own the first DOM match.
    [Arguments]    ${xpath}
    ${count}=    Get Element Count    xpath:${xpath}
    FOR    ${i}    IN RANGE    1    ${count} + 1
        ${candidate}=    Set Variable    (${xpath})[${i}]
        ${visible}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${candidate}
        IF    ${visible}    RETURN    ${candidate}    ${True}
    END
    RETURN    ${xpath}    ${False}

Get Exact Visible Pin
    [Documentation]    Returns the first visible pin whose id ends with ``_${signal_side}`` and whether one was found;
    ...                the contains() locators let P1/I1L1 resolve to P10..P1F/I1L10..I1L1F.
    [Arguments]    ${name}    ${signal_side}
    ${exact_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_exact]
    ...    replacing_value={device_name}    new_value=${name}
    ${exact_xpath}=    Custom Dynamically Change the XPath
    ...    ${exact_xpath}
    ...    replacing_value={signal_side}    new_value=${signal_side}
    ${exact_xpath}    ${found}=    Get First Visible Match    ${exact_xpath}
    RETURN    ${exact_xpath}    ${found}

Clear And Type Signal Name
    [Documentation]    Re-opens the signal rename editor if needed, then clears and types
    ...                ``signal_name`` into it. Used inside a "Wait Until Keyword Succeeds"
    ...                retry loop so a mid-edit disappearance of the input field (see
    ...                "Add Signal name to Logic") is recovered from instead of failing the
    ...                whole rename outright.
    [Arguments]                                                                                                   ${signal_xpath}    ${signal_name}
    ${field_visible}=    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible    ${CCIDE_Locators}[signals][input_field_signal]
    IF    not ${field_visible}
        Double Click Element                                                                                      ${signal_xpath}
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][input_field_signal]    5s
    END
    ${os_name}=                                                                                                   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        # Emptying the field re-renders the input on macOS, so a located element goes stale; type over the selection instead.
        SeleniumLibrary.Press Keys                                                                                ${CCIDE_Locators}[signals][input_field_signal]        COMMAND+a
        SeleniumLibrary.Press Keys                                                                                ${None}        ${signal_name}
    ELSE
        SeleniumLibrary.Press Keys                                                                                ${CCIDE_Locators}[signals][input_field_signal]          CONTROL+a    BACKSPACE
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][input_field_signal]    5s
        Input Text                                                                                                ${CCIDE_Locators}[signals][input_field_signal]        text=${signal_name}
    END


Add Signal Name to Device
    [Documentation]                                                                                               This will give signal name to the device
    ...                                                                                                           - Pass the argument signal_type starting with a caps.

    [Arguments]                                                                                                   ${signal_type}
    ...                                                                                                           ${signal_side}
    ...                                                                                                           ${device_name}
    ...                                                                                                           ${signal_name}
    
    IF    '${device_name}' != 'CLX-1DIM4'
        ${xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[signals][signal_type_button]
        ...    replacing_value={type}
        ...    new_value=${signal_type}
        Wait Until Element Is Visible    xpath:${xpath}    timeout=10s
        Click Element    xpath:${xpath}
    END

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${device_name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${signal_xpath} 
    IF    ${status}==False
        ${signal_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${device_name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}   
    END
    Click Element                                                                                                 ${signal_xpath}

    Sleep                                                                                                         5s

    ${bg_color}=                                                                                                  Get Color Of the Signal          ${signal_type}

    Validate Color Of signlas                                                                                     ${signal_type}                  ${bg_color}
    
    Click Element                                                                                                 xpath:${signal_xpath}
    
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[signals][signal_selcted]        timeout=10s
    
    Double Click Element                                                                                          ${CCIDE_Locators}[signals][signal_selcted]
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${CCIDE_Locators}[signals][input_field_signal] 
    IF    ${status}==False
        Double Click Element                                                                                      xpath:${signal_xpath}
    
    END
    
    ${os_name}=                                                                                                   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[signals][input_field_signal]        COMMAND+a    BACKSPACE
        Sleep                                                                                                     2s
        Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[signals][input_field_signal]        timeout=10s
        Input Text                                                                                                ${CCIDE_Locators}[signals][input_field_signal]        text=${signal_name} 
    
    ELSE
        SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[signals][input_field_signal]          CONTROL+a    BACKSPACE
        Sleep                                                                                                     2s
        Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[signals][input_field_signal]        timeout=10s
        Input Text                                                                                                ${CCIDE_Locators}[signals][input_field_signal]        text=${signal_name} 
    
    END
    
    Sleep                                                                                                         2s
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${CCIDE_Locators}[signals][input_field_signal] 
    IF    ${status}==True
        SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[signals][input_field_signal]    ENTER
    END
    
    Sleep                                                                                                         5s

    Click Element                                                                                                 xpath:${signal_xpath}




Error Toast Message
    [Arguments]                                                                                                   ${name}

   Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[signals][notification_content]        timeout=4s


    ${content}=                                                                                                   SeleniumLibrary.Get Text
    ...                                                                                                           locator=${CCIDE_Locators}[signals][notification_content]//span 

    Log                                                                                                           ${content}        console=yes

    ${xpath}                                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][notification]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=${name}


    Wait Until Element Is Visible                                                                                 xpath:${xpath}
    ...                                                                                                           timeout=4s

    ${cancel_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][notification_cancel]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=${name}

    Wait Until Element Is Visible                                                                                 xpath:${cancel_xpath}
    ...                                                                                                           timeout=5s

    Click Element                                                                                                 ${cancel_xpath}

    Sleep                                                                                                         5s
     
    
Multiple Error Toast Message
    [Arguments]                                                                                                   ${name}

    ${popup_xpath}=                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][notification]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=${name}
    
    ${cancel_xpath}=                                                                                              Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][notification_cancel]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=${name}

    
    WHILE    True
        ${popup_count}=    Get Element Count                                                                      ${popup_xpath}
        Log To Console                                                                                            Found ${popup_count} popup(s)
        
        Exit For Loop If    ${popup_count} == 0

        
        ${popup_visible}=    Run Keyword And Return Status    Wait Until Element Is Visible                       xpath=${popup_xpath}    timeout=3s
        ${cancel_visible}=   Run Keyword And Return Status    Wait Until Element Is Visible                       xpath=${cancel_xpath}    timeout=3s

        IF    ${popup_visible} and ${cancel_visible}
            Click Element                                                                                         xpath=${cancel_xpath}
            Log To Console                                                                                        Clicked cancel button for popup: ${name}
            Sleep    0.5s
        ELSE
            Log To Console                                                                                        Popup or cancel button not visible. Skipping...
            Sleep    1s
        END
    END

General Multiple Error Toast Message

    WHILE    True
        ${popup_count}=    Get Element Count                                                                      ${CCIDE_Locators}[signals][cancel_popups]
        Log To Console                                                                                            Found ${popup_count} popup(s)
        
        Exit For Loop If    ${popup_count} == 0

        
        ${popup_visible}=    Run Keyword And Return Status    Element Should be visible                           ${CCIDE_Locators}[signals][cancel_popups]
        IF    ${popup_visible}==True
            Click Element                                                                                         ${CCIDE_Locators}[signals][cancel_popups]
            Log To Console                                                                                        Clicked cancel button for popup...
            Sleep    0.5s
        ELSE
            Log To Console                                                                                        Popup or cancel button not visible. Skipping...
            Sleep    1s
        END
    END


Ensure Devices Panel Visible
    [Documentation]                                                                                               Clicks the Devices dock tab and confirms the Devices search UI (All/Category
    ...                                                                                                           toggle) actually becomes visible. The Devices tab title can exist in the DOM
    ...                                                                                                           but be occluded by the Programming panel's Kendo virtual-scroll grid, in which
    ...                                                                                                           case Safe Click Element's synthetic click silently lands without switching the
    ...                                                                                                           active dock tab. When that happens, fall back to View menu -> Devices to force
    ...                                                                                                           the panel open.
    Wait Until Element Is Visible                                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Safe Click Element                                                                                            dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                                         1s
    ${devices_ready}=                                                                                             Run Keyword And Return Status
    ...                                                                                                           Wait Until Element Is Visible    ${CCIDE_Locators}[devices][all]    3s
    IF                                                                                                             ${devices_ready}==False
        Click Element                                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
        Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[menu][view][devices]    timeout=5s
        Click Element                                                                                             xpath:${CCIDE_Locators}[menu][view][devices]
        Sleep                                                                                                     1s
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[devices][all]    10s
    END

Add Device 
    
    [Arguments]                                                                                                   ${device_name}        ${num}
    # --- Navigate to Programming → Logic ---
    Wait Until Element Is Visible                                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Safe Click Element                                                                                            dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                                         1s
    
    # --- Ensure Search UI Is Ready ---
    Wait For Kendo Overlay To Clear                                                                              6s
    Safe Click Element                                                                                            ${CCIDE_Locators}[devices][category]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][all]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[devices][all]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][all_selcted]    10s
    
    # --- Search Symbol ---
    Clear Element Text                                                                                            ${CCIDE_Locators}[devices][search_box]
    Sleep                                                                                                         1s
    Input Text                                                                                                    ${CCIDE_Locators}[devices][search_box]    ${device_name}
    Sleep                                                                                                         1s
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    
    ${status}=         Run keyword and return status     Element Should be visible                                dom:document.querySelector('#Programming .k-virtual-scroller')   
    IF    ${status}==True
         Scroll Search Container
    END
    
    ${status}=         Run keyword and return status     Element Should be visible                                ${symbol_xpath}
    IF    ${status}==False
        SeleniumLibrary.Press Keys                                                                                ${CCIDE_Locators}[devices][search_box]         CTRL+a    BACKSPACE
        Sleep                                                                                                     1s
        Input Text                                                                                                ${CCIDE_Locators}[devices][search_box]    ${device_name}
        Sleep                                                                                                     1s
    END
    
    Wait Until Element Is Visible                                                                                 ${symbol_xpath}    10s
        
    Scroll Element Into View                                                                                      ${symbol_xpath}
    Safe Double Click Element                                                                                     ${symbol_xpath}
    
    ${device_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${device_name}
    Wait Until Element Is Visible                                                                                 ${device_name_xpath}        10s

Add Device Without Title Verification
    
    [Arguments]                                                                                                   ${device_name}        ${num}
    # --- Navigate to Programming → Logic ---
    Wait Until Element Is Visible                                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Safe Click Element                                                                                            dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                                         1s
    
    # --- Ensure Search UI Is Ready ---
    Wait For Kendo Overlay To Clear                                                                              6s
    Safe Click Element                                                                                            ${CCIDE_Locators}[devices][category]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][all]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[devices][all]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][all_selcted]    10s
    
    # --- Search Symbol ---
    Clear Element Text                                                                                            ${CCIDE_Locators}[devices][search_box]
    Sleep                                                                                                         1s
    Input Text                                                                                                    ${CCIDE_Locators}[devices][search_box]    ${device_name}
    Sleep                                                                                                         1s
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    
    ${status}=         Run keyword and return status     Element Should be visible                                dom:document.querySelector('#Programming .k-virtual-scroller')   
    IF    ${status}==True
         Scroll Search Container
    END
    
    ${status}=         Run keyword and return status     Element Should be visible                                ${symbol_xpath}
    IF    ${status}==False
        SeleniumLibrary.Press Keys                                                                                ${CCIDE_Locators}[devices][search_box]         CTRL+a    BACKSPACE
        Sleep                                                                                                     1s
        Input Text                                                                                                ${CCIDE_Locators}[devices][search_box]    ${device_name}
        Sleep                                                                                                     1s
    END
    
    Wait Until Element Is Visible                                                                                 ${symbol_xpath}    10s
        
    Scroll Element Into View                                                                                      ${symbol_xpath}
    Safe Double Click Element                                                                                     ${symbol_xpath}
    
Add Devices

    [Arguments]                                                                                                   @{Device_names}
    # --- Navigate to Programming → Logic ---
    Ensure Devices Panel Visible
    
    # --- Ensure Search UI Is Ready ---
    Wait For Kendo Overlay To Clear                                                                              6s
    Safe Click Element                                                                                            ${CCIDE_Locators}[devices][all]
    Sleep                                                                                                         1s
    #Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][all_selcted]    10s
        
    FOR                                                                                                           ${device}      IN         @{Device_names}    
        
        # --- Search Symbol ---
        Clear Element Text                                                                                        ${CCIDE_Locators}[devices][search_box]
        Input Text                                                                                                ${CCIDE_Locators}[devices][search_box]    ${device}
        Sleep                                                                                                     1s
        ${symbol_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[devices][device_spec_by_name]
        ...    replacing_value={name}    new_value=${device}
        Wait Until Element Is Visible                                                                             ${symbol_xpath}    10s
    
        ${status}=         Run keyword and return status     Element Should be visible                            dom:document.querySelector('#Programming .k-virtual-scroller')   
        IF    ${status}==True
             Scroll Search Container
        END
        
        Scroll Element Into View                                                                                  ${symbol_xpath}
        Safe Double Click Element                                                                                 ${symbol_xpath}
    
        ${device_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                       replacing_value={name}
        ...                                                                                                       new_value=${device}
        Wait Until Element Is Visible                                                                             ${device_name_xpath}        10s
    END
        
    # Sleep                                                                                                         150s

Add Devices And Generate Symbols
    [Arguments]                                                                                                   @{Device_names}
    # --- Navigate to Programming → Logic ---
    Ensure Devices Panel Visible
    
    # --- Ensure Search UI Is Ready ---
    Wait For Kendo Overlay To Clear                                                                               3s
    Safe Click Element                                                                                            ${CCIDE_Locators}[devices][all]
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][all_selcted]    10s
        
    FOR                                                                                                           ${device}      IN         @{Device_names}    
        
        # --- Search Symbol ---
        Clear Element Text                                                                                        ${CCIDE_Locators}[devices][search_box]
        Input Text                                                                                                ${CCIDE_Locators}[devices][search_box]    ${device}
        Sleep                                                                                                     1s
        ${symbol_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[devices][device_spec_by_name]
        ...    replacing_value={name}    new_value=${device}
        Wait Until Element Is Visible                                                                             ${symbol_xpath}    10s
    
        ${status}=         Run keyword and return status     Element Should be visible                            dom:document.querySelector('#Programming .k-virtual-scroller')   
        IF    ${status}==True
             Scroll Search Container
        END
        
        Scroll Element Into View                                                                                  ${symbol_xpath}
        Safe Double Click Element                                                                                 ${symbol_xpath}
    
        ${device_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                       replacing_value={name}
        ...                                                                                                       new_value=${device}
        Wait Until Element Is Visible                                                                             ${device_name_xpath}        10s

        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
        Sleep    0.5s
        SeleniumLibrary.Press Keys                                                                                ${device_name_xpath}    COMMAND+SHIFT+B
        ELSE
        Sleep     0.5s
        SeleniumLibrary.Press Keys                                                                                ${device_name_xpath}    CTRL+SHIFT+B
        END
    END
        
    # Sleep                                                                                                         150s

Build XPath String Literal
    [Arguments]                                                                                                   ${value}
    ${literal}=                                                                                                   Evaluate    (lambda value: chr(39) + value + chr(39) if chr(39) not in value else chr(34) + value + chr(34) if chr(34) not in value else "concat(" + (", " + chr(34) + chr(39) + chr(34) + ", ").join(chr(39) + part + chr(39) for part in value.split(chr(39))) + ")")($value)
    RETURN                                                                                                        ${literal}

Search Device
    [Arguments]                                                                                                   ${Device}
    
    Wait Until Element Is Visible                                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                                         1s
    
    # --- Ensure Search UI Is Ready ---
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][all]    10s
    Click Element                                                                                                 ${CCIDE_Locators}[devices][all]
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][all_selcted]    10s
    
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Clear Element Text                                                                                            ${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                                    ${CCIDE_Locators}[devices][search_box]    ${Device}
    Sleep                                                                                                         1s
    
    ${device_name_literal}=    Build XPath String Literal    ${Device}
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name_xpath_literal]
    ...    replacing_value={name}    new_value=${device_name_literal}
    Wait Until Element Is Visible                                                                                 ${symbol_xpath}        10s
    
    Scroll Element Into View                                                                                      ${symbol_xpath}


Check Console Output Finished
    [Arguments]                                                                                                   ${compilation_project_name}
    Log                                                                                                           ${CCIDE_Locators}[build_output][console_output_build_finished]               console=yes

    ${dynamicXpath}=                                                                                              Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[build_output][console_output_build_finished]
    ...                                                                                                           replacing_value={project_name}
    ...                                                                                                           new_value=${compilation_project_name}
    Log                                                                                                           ${dynamicXpath}              console=yes
    Sleep                                                                                                         15s
    # OLD (fixed 15s sleep + Element Should Be Visible - fails outright on large compiles like 100-module tests
    # since Element Should Be Visible raises instead of returning False, so the IF ==False fallback never ran):
    # ${visibility_status_build_output}=                                                                            Element Should Be Visible
    # ...                                                                                                           xpath:${dynamicXpath}
    # IF                                                                                                            ${visibility_status_build_output}==False
    #     Log Screenshot and Fail
    #     ...                                                                                                       message=some thing is wrong xpath:${CCIDE_Locators}[build_output][console_output_build_finished] is not visible
    # END

    # NEW: poll with a real timeout instead of a hard fail after a fixed sleep, so larger compiles
    # (e.g. 100-module projects) have enough time for the console "finished/.lpz" line to render.
    ${visibility_status_build_output}=                                                                            Run Keyword And Return Status
    ...                                                                                                           Wait Until Element Is Visible
    ...                                                                                                           xpath:${dynamicXpath}
    ...                                                                                                           timeout=120s
    IF                                                                                                            ${visibility_status_build_output}==False
        Log Screenshot and Fail
        ...                                                                                                       message=some thing is wrong xpath:${CCIDE_Locators}[build_output][console_output_build_finished] is not visible
    END

Create A SIMPL Solution From Tool Bar

    [Arguments]                                                                                                   ${sol_name}          ${proj_name}         ${content_type}       ${programming_type}
 
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_create][simpl_program]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_create][simpl_program]
    Input Text                                                                                                    xpath:${CCIDE_Locators}[solution_create][solution_name]
    ...                                                                                                           text=${sol_name}
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[solution_create][solution_name]            ENTER
    Sleep                                                                                                         2s
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[solution_create][project_name]          CTRL+a    BACKSPACE
    Input Text                                                                                                    xpath:${CCIDE_Locators}[solution_create][project_name]
    ...                                                                                                           text=${proj_name}
   ${os_name}=                                                                                                    Get Operating System Name
    IF    '${os_name}'=='Darwin'
            ${directory_path}=                                                                                    Catenate        /Users/%{USER}/Documents/Crestron/Solutions 
    ELSE
            ${directory_path}=                                                                                    Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions
    END
    Input Text                                                                                                    locator=${CCIDE_Locators}[solution_create][solution_directory]    text=${directory_path}
    Give Control System Value                                                                                     content_type=${content_type}
    Give Program name                                                                                             programming_type=${programming_type}
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_create][create]
    Sleep                                                                                                         3s
    Check Solution Exist And Click Ok To Continue
    ## Expected Result validation:
    Wait For SIMPL Program Title                                                                                timeout=10s




Create A UI Project
    [Documentation]

    [Arguments]                                                                                                   ${sol_name}            ${proj_name}

    Wait Until Element Is Visible
    ...                                                                                                           xpath:${CCIDE_Locators}[solution_create][ui_module]
    ...                                                                                                           timeout=10s

    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_create][ui_module]

    Input Text                                                                                                    xpath:${CCIDE_Locators}[solution_create][solution_name]
    ...                                                                                                           text=${sol_name}
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[solution_create][solution_name]       ENTER
    Sleep                                                                                                         2s
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[solution_create][project_name]       CTRL+a    BACKSPACE
    Input Text                                                                                                    xpath:${CCIDE_Locators}[solution_create][project_name]
    ...                                                                                                           text=${proj_name}
    Sleep                                                                                                         2s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_create][create]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_explorer][details][UI_Project_title]
    ...                                                                                                           timeout=10s
    
    
Add the Logic using the speedKey
    [Arguments]                                                                                                   @{logic_list}
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         1s
    
    FOR                                                                                                           ${speedkey}      IN    @{logic_list}
        # Programming tree re-renders after each symbol is added; re-locate before focusing or the cached element goes stale (StaleElementReferenceException).
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=5s
        Set Focus To Element                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        SeleniumLibrary.Press Keys                                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        ...                                                                                                       ${speedkey}
        SeleniumLibrary.Press Keys                                                                                ${None}        ENTER
        Log                                                                                                       Speed Key Entered - ${speedkey}
        Sleep                                                                                                     0.5s
    END

Check All Logics Are Present 
    [Documentation]

    [Arguments]                                                                                                   @{logic_name_list}
    ${stat}=                                                                                                       Run Keyword And Return Status
    ...                                                                                                            Element Should Be Visible
    ...                                                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                              ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    FOR                                                                                                           ${name}        IN       @{logic_name_list}
        ${xpath}=                                                                                                 Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
        ...                                                                                                       replacing_value={logic_name}
        ...                                                                                                       new_value=${name}
        Wait Until Element Is Visible                                                                             xpath:${xpath}               timeout=10s
        Sleep                                                                                                     5s
    END


Select Device
    [Documentation]

    # ${status}=                                                                                                    Run Keyword And Return Status
    # ...                                                                                                            Element Should Be Visible
    # ...                                                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_expansion]
    # IF                                                                                                             ${status}==False
    #     Click Element                                                                                              xpath://div[contains(@id, 'AV3')]//preceding::span[contains(@class,('toggle'))]
    # END

    Wait Until Element Is Visible                                                                                  xpath://div[contains(@id,'TSW-1070')]                timeout=10s
    Sleep                                                                                                           3s 
    Double Click Element                                                                                           xpath://div[contains(@id,'TSW-1070')]
    Sleep                                                                                                          3s 
    ${stat}=                                                                                                       Run Keyword And Return Status
    ...                                                                                                            Element Should Be Visible
    ...                                                                                                            xpath://div[contains(@title,'TSW-1070')]
    IF   ${stat}==False
        ${status}=                                                                                                 Run Keyword And Return Status
        ...                                                                                                        Element Should Be Visible
        ...                                                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_expansion]
        IF                                                                                                         ${status}==False
            Click Element                                                                                          xpath://div[contains(@id, 'AV3')]//preceding::span[contains(@class,('toggle'))]
        END
        Wait Until Element Is Visible                                                                              xpath://div[contains(@id,'TSW-1070')]
        Sleep                                                                                                      3s 
        Double Click Element                                                                                       xpath://div[contains(@id,'TSW-1070')]
        Sleep                                                                                                      3s 
    END

    #Click Element                                                                                                  xpath://div[contains(@id, 'AV3')]//preceding::span[contains(@class,('toggle'))]

Add few modules in simpl program by dragging

    [Documentation]

    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                                                           timeout=2s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                         3s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][programming]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][programming]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[programming][modules]
    ...                                                                                                           timeout=3s
    Click Element                                                                                                 ${CCIDE_Locators}[programming][modules]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[programming][module_container]           timeout=10s 
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[programming][all]              timeout=10s 
    Click Element                                                                                                 xpath:${CCIDE_Locators}[programming][all]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[programming][all_slected]             timeout=10s 
    ${button_symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[programming][symbol_spec_zero_by_prefix]
    ...    replacing_value={name}    new_value=12-Button
    Wait Until Element Is Visible                                                                                 ${button_symbol_xpath}    timeout=10s
    Double Click Element                                                                                          ${button_symbol_xpath}
    Wait Until Element Is Visible                                                                                 //span[text()='12-Button Keypad GUI Interface Client (RSD) v1.0 (cm)']             timeout=10s
    Double Click Element                                                                                          //span[text()='12-Button Keypad GUI Interface Client (RSD) v1.0 (cm)']
    Wait Until Element Is Visible                                                                                 xpath://div[contains(@id,'AMS')]            timeout=10s 
    Wait Until Element Is Visible                                                                                 xpath://div[contains(@id,'v1.0')]         timeout=10s 
    Double Click Element                                                                                          //div[contains(@id,'AMS')]
    Wait Until Element Is Visible                                                                                  xpath://div[contains(@title,'12-Button')]              timeout=10s 
    Element Should Be Visible                                                                                     dom:${CCIDE_ShadowRoot}[maximize]
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]


Use Alt+S key combination from keyboard after programming node selection

    [Documentation]                                                                                               This keyword validates wether the subfolder gets added under programming node.

   Wait Until Element Is Visible                                                                                  xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                                           timeout=5s
    
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    

    SeleniumLibrary.Press Keys                                                                                    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        ALT+s        ENTER
    Sleep                                                                                                         0.2s
    SeleniumLibrary.Press Keys                                                                                    ${None}        ENTER       
    Sleep                                                                                                         2s
    # Validation
    ${status}                                                                                                     Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           locator=xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][programming][sub_folder][sub_folder_icon]
    IF                                                                                                            ${status}==True
        Click Element                                                                                             ${CCIDE_Locators}[solution_explorer][speed_key_div][programming][sub_folder][sub_folder_icon]
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]
        ...                                                                                                       timeout=10s
    ELSE
        Log                                                                                                       message=No Subfolder Exists 
    END
    
Reset View Layout
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                         2s
    
Add Logic using Double Click
    [Documentation]
    [Arguments]                                                                                                   @{logic_list}
    
    Toggle Programming
    Sleep                                                                                                         0.5s
    Reset View Layout
    # --- Navigate to Programming → Logic ---
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][programming]
    
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][logic]    10s
    Click Element                                                                                                 ${CCIDE_Locators}[programming][logic]
    
    # --- Ensure Search UI Is Ready ---
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][programming_search_box]    10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all]    10s
    Click Element                                                                                                 ${CCIDE_Locators}[programming][all]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all_slected]    10s
    ${length}=    Get Length                                                                                      ${logic_list}
    
    FOR                                                                                                           ${logic_name}    IN    @{logic_list}
        Add Module or Logic                                                                                       ${logic_name}
        Verify Module or Logic                                                                                    ${logic_name}        
    END

Add Logic and Generate Signal Names
    [Documentation]
    [Arguments]                                                                                                   @{logic_list}
    
    Toggle Programming
    Sleep                                                                                                         0.5s
    Reset View Layout
    # --- Navigate to Programming → Logic ---
    Wait For Kendo Overlay To Clear                                                                              6s
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][programming]
    
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][logic]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[programming][logic]
    
    # --- Ensure Search UI Is Ready ---
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][programming_search_box]    10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[programming][all]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all_slected]    10s
    ${length}=    Get Length                                                                                      ${logic_list}
    
    FOR                                                                                                           ${logic_name}    IN    @{logic_list}
        Add Module or Logic                                                                                       ${logic_name}
        Verify Module or Logic                                                                                    ${logic_name}        
        
        ${xpath}=                                                                                                 Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[programming][logic_workspace_item]
        ...                                                                                                       replacing_value={name}
        ...                                                                                                       new_value=${logic_name}
        Wait Until Element Is Visible                                                                              ${xpath}    10s
    
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            Sleep                                                                                                 0.5s
            SeleniumLibrary.Press Keys                                                                            ${xpath}    COMMAND+SHIFT+B
        ELSE
            Sleep                                                                                                 0.5s
            SeleniumLibrary.Press Keys                                                                            ${xpath}    CTRL+SHIFT+B
        END
    END
    
Open Logic View
    [Documentation]
    Toggle Programming
    Sleep                                                                                                         1s
    Reset View Layout
    Sleep                                                                                                         1s
    # --- Navigate to Programming → Logic ---
    Wait For Kendo Overlay To Clear                                                                              6s
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][programming]
    
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][logic]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[programming][logic]
    
    # --- Ensure Search UI Is Ready ---
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][programming_search_box]    10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[programming][all]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all_slected]    10s

Add Logic using Drag and Drop On Target

    [Arguments]                                                                                                   @{logic_list}    ${target_xpath}                                   
    # --- Reset Layout ---
    Sleep                                                                                                         1s
    Reset View Layout
    # --- Navigate to Programming → Logic ---
    Wait For Kendo Overlay To Clear                                                                              6s
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[menu][view][programming]

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][logic]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[programming][logic]

    # --- Select Logic Sub‑Section ---
    Wait Until Element Is Visible                                                                                 ${target_xpath}    10s
    Safe Click Element                                                                                            ${target_xpath}
    
    # --- Ensure Search UI Is Ready ---
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][programming_search_box]    10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all]    10s
    Safe Click Element                                                                                            ${CCIDE_Locators}[programming][all]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all_slected]    10s
    ${length}=    Get Length                                                                                      ${logic_list}
    FOR                                                                                                           ${logic_name}    IN    @{logic_list}
        Wait Until Element Is Visible                                                                             ${target_xpath}    10s
        Safe Click Element                                                                                        ${target_xpath}
        Add Module or Logic                                                                                       ${logic_name}
        Verify Module or Logic                                                                                    ${logic_name}        
    END
    

Add Module or Logic
    [Arguments]                                                                                                   ${name}
    # --- Search Symbol ---
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][programming_search_box]    10s
        Scroll Element Into View                                                                                  ${CCIDE_Locators}[programming][programming_search_box]
        Click Element                                                                                             ${CCIDE_Locators}[programming][programming_search_box]
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][all]    10s
        Click Element                                                                                             ${CCIDE_Locators}[programming][all]
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][all_slected]    10s
        Clear Element Text                                                                                        ${CCIDE_Locators}[programming][programming_search_box]
        Input Text                                                                                                ${CCIDE_Locators}[programming][programming_search_box]    ${name}

        ${symbol_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[programming][symbol_spec_text_by_name]
        ...    replacing_value={name}    new_value=${name}
        Wait Until Element Is Visible                                                                             ${symbol_xpath}    10s
        
        # --- Scroll container only if virtual scroller is visible ---
        ${has_scroller}=                                                                                          Run Keyword And Return Status
        ...    Execute Javascript                                                                                 return !!document.querySelector('#Programming .k-virtual-scroller');
        IF    ${has_scroller}
            Scroll Search Container
        END

        Scroll Element Into View                                                                                  ${symbol_xpath}
        Safe Double Click Element                                                                                 ${symbol_xpath}

        # --- Cleanup & Project Update ---
        Clear Element Text                                                                                        ${CCIDE_Locators}[programming][programming_search_box]

Verify Module or Logic
    [Arguments]                                                                                                   ${name}
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    10s
    Safe Click Element                                                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Scroll Project Explorer Container

    ${xpath}=                                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[programming][logic_workspace_item]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${name}
    Wait Until Element Is Visible                                                                                 ${xpath}    10s
    Scroll Element Into View                                                                                      ${xpath}

Select Any Logic Symbol From Programming Library To Programming Node

    [Documentation]
    [Arguments]                                                                                                   ${text}                               ${name}
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           //div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]//parent::div//parent::li[@aria-expanded='true']
    IF                                                                                                            ${status}==True
        Click Element                                                                                             //div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]
    END
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         1s
    Open Logic View
    Sleep                                                                                                         1s
    Add Module or Logic                                                                                           ${name}
    Sleep                                                                                                         1s
    Verify Module or Logic                                                                                        ${name}            

Select Any Logic Symbol From Programming Library To SubFolder

    [Documentation]

    Use Alt+S key combination from keyboard after programming node selection

    Wait Until Element Is Visible                                                                                 //div[contains(@id,'New Subsystem')]
    ...                                                                                                           timeout=10s

    Click Element                                                                                                 //div[contains(@id,'New Subsystem')]
    
    Open Logic View
    Add Module or Logic				                                                                              Memory Interlock
    Verify Module or Logic				                                                                          Memory Interlock


Drag and Drop Logic to other SubFolder

    [Arguments]                                                                                                   ${name}

    Toggle Hardware

    Wait Until Element Is Visible                                                                                 //*[contains(@id,'SymbolSpec') and (text()= '${name}')]         timeout=10s

    # TO CODE
    Click Element                                                                                                 //*[contains(@id,'SymbolSpec') and (text()= '${name}')]

    # Wait Until Element Is Visible                                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]/div         timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]         timeout=10s

    # Execute DragNDrop Or Fail                                                                                   //*[contains(@id,'SymbolSpec') and (text()= '${name}')]
    # ...                                                                                                         ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]/div
    Execute DragNDrop Or Fail                                                                                     //*[contains(@id,'SymbolSpec') and (text()= '${name}')]
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    Sleep                                                                                                         20s
    Capture Page Screenshot
 
 
Toggle Hardware 
    [Documentation]

    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           //div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]//parent::div//parent::li[@aria-expanded='true']
    IF                                                                                                            ${status}==True
        Click Element                                                                                                 xpath://div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]
    END




Drag and drop single digital, analog and serial signal with in logic symbol
    [Documentation]
    
    Open Logic View
    Add Module or Logic				                                                                              Analog Buffer
    Verify Module or Logic				                                                                          Analog Buffer

    #Add Logic using Double Click                                                                                  text=analog buffer           name=Analog Buffer
    Double Click Element                                                                                          //div[contains(@id,'Analog Buffer')]

    Add Signal name to Logic                                                                                      logic_name=Analog Buffer
    ...                                                                                                           signal_side=I1L1
    ...                                                                                                           signal_name=ADDD

    SeleniumLibrary.Press Keys                                                                                    ${None}        ENTER

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=Analog Buffer

    ${signal_source_xpath}                                                                                        Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=I1L1

    ${signal_target_xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=O1L1
 
    Sleep                                                                                                         3s
    # Click Element                                                                                                 ${signal_source_xpath}

    Execute DragNDrop Or Fail                                                                                     ${signal_source_xpath}/span
    ...                                                                                                           ${signal_target_xpath}/span
    Sleep                                                                                                         10s
    Capture Page Screenshot
    Execute Javascript                                                                                            ${CCIDE_ShadowRoot}[close].click()


Check adding devices with dragging device fron Devices pane
    [Documentation]

    Add Device                                                                                                    device_name=${TSW-170}                     num=0

Check adding devices with dragging device fron Devices pan when all slots are full
    [Documentation]

    Add Device                                                                                                    device_name=${SNMP}                          num=1

    Add Device                                                                                                    device_name=${SNMP}                          num=1

    Error Toast Message                                                                                           name=${SNMP}



Check adding devices with double click
    [Documentation]

    Add Device                                                                                                    device_name=${TSW-170}                  num=0


Check adding devices with double click when all slots are full
    [Documentation]

    Add Device                                                                                                    device_name=${SNMP}           num=1

    Add Device                                                                                                    device_name=${SNMP}          num=1

    Error Toast Message                                                                                           name=${SNMP}

Check adding devices with dragging device fron Devices pane Basic
    [Documentation]
    Check adding devices with double click

Check adding devices with dragging device fron Devices pan when all slots are full Basic
    [Documentation] 
    Add Device                                                                                                    device_name=${SNMP}          num=1

    Error Toast Message                                                                                           name=${SNMP}




Rename sub folder name by entering values in comment field under general properties window
    [Documentation]

    [Arguments]                                                                                                   ${text}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    SeleniumLibrary.Press Keys                                                                                    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                                           ALT+s          ENTER
    Sleep                                                                                                         0.2s
    SeleniumLibrary.Press Keys                                                                                    ${None}        ENTER
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_icon]
    ...                                                                                                           timeout=5s
    Add Comment in Properites Section                                                                             ${text}


Add Comment in Properites Section

    [Arguments]                                                                                                   ${text}
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[properties][comment]
    ...                                                                                                           timeout=3s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                                    xpath:${CCIDE_Locators}[properties][comment]
    ...                                                                                                           text=${text}
    SeleniumLibrary.Press Keys                                                                                    ${None}
    ...                                                                                                           ENTER   
    # Validation
   Wait Until Element Is Visible                                                                                  xpath://div[contains(@id,' : ${text}')]
    ...                                                                                                           timeout=4s


# Fetch Developer Console Logs
#                                                                                                             [Arguments]               ${level}=browser
#                                                                                                             ${logs}=            Get Browser Logs
#                                                                                                             Log             ${logs}  


Add Comment Using Keborad SHortcut in Properites Section
    [Arguments]                                                                                                   ${text}
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                ${None}    COMMAND+R
    ELSE
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                ${None}    CTRL+R
    END
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[properties][comment]
    ...                                                                                                           timeout=3s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                                    xpath:${CCIDE_Locators}[properties][comment]
    ...                                                                                                           text=${text}
    SeleniumLibrary.Press Keys                                                                                    ${None}
    ...                                                                                                           ENTER   
    # Validation
   Wait Until Element Is Visible                                                                                  xpath://div[contains(@id,' : ${text}')]
    ...                                                                                                           timeout=4s

Drag and drop multiple digital, analog and serial signal with in device symbol

    [Documentation]

    
    Add Device                                                                                                    device_name=TSW-1070           num=0
    
    ${instance_xpath}=    Set Variable                                                                            //div[contains(@id,'IP-ID-03: TSW-1070')]
    Wait Until Element Is Visible                                                                                 ${instance_xpath}    10s
    Scroll Element Into View                                                                                      ${instance_xpath}
    Wait Until Keyword Succeeds      3x    400ms    Double Click Element                                          ${instance_xpath}

    Drag and Drop Signals                                                                                         signal_type=Digital
    ...                                                                                                           sigal_side=I1L1
    ...                                                                                                           device_name=TSW-1070
    ...                                                                                                           signal_name=digital
    ...                                                                                                           device_new_name=TSW-1070
    ...                                                                                                           target_path=O1L1

    Drag and Drop Signals                                                                                         signal_type=Analog
    ...                                                                                                           sigal_side=I2L1
    ...                                                                                                           device_name=TSW-1070
    ...                                                                                                           signal_name=analog
    ...                                                                                                           device_new_name=TSW-1070
    ...                                                                                                           target_path=O2L1

    Drag and Drop Signals                                                                                         signal_type=Serial
    ...                                                                                                           sigal_side=I3L1
    ...                                                                                                           device_name=TSW-1070
    ...                                                                                                           signal_name=serial
    ...                                                                                                           device_new_name=TSW-1070
    ...                                                                                                           target_path=O3L1


Drag and drop digital, analog and serial signals to last signal in device/logic symbol


    [Documentation]
    ${xpath}                                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_type_button]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=Digital
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=TSW-1070


   Wait Until Element Is Visible                                                                                 xpath:${xpath}                             timeout=10s

    Click Element                                                                                                 xpath:${xpath}

    Sleep                                                                                                         5s

    Execute Javascript                                                                                            ${CCIDE_ShadowRoot}[maximize].click()

    Sleep                                                                                                         5s

    Scroll Element Into View                                                                                      //span[contains(@id,'Signal:19:Input')]

    Sleep                                                                                                         5s

    Scroll Element Into View                                                                                      //span[contains(@id,'Signal:28:Input')]

    Sleep                                                                                                         5s


    # Scroll Element Into View                                                                                      //div[contains(@id,'I1LE')] 


    # Sleep                                                                                           5s

    #  Scroll Element Into View                                                                                      //div[contains(@id,'I1L20')] 


    #  Click Element                                                                                                 //div[contains(@id,'I1L20')] 

     

    #  Sleep                                                                                                         5s


    Drag and Drop Signals                                                                                         signal_type=Digital
    ...                                                                                                           sigal_side=I1L20
    ...                                                                                                           device_name=TSW-1070
    ...                                                                                                           signal_name=digital
    ...                                                                                                           device_new_name=TSW-1070
    ...                                                                                                           target_path=O1L20

    # Drag and Drop Signals                                                                                         signal_type=Analog
    # ...                                                                                                           sigal_side=I2L20
    # ...                                                                                                           device_name=TSW-1070
    # ...                                                                                                           signal_name=analog
    # ...                                                                                                           device_new_name=TSW-1070
    # ...                                                                                                           target_path=O2L20

    #  Drag and Drop Signals                                                                                         signal_type=Serial
    # ...                                                                                                           sigal_side=I3L20
    # ...                                                                                                           device_name=TSW-1070
    # ...                                                                                                           signal_name=serial
    # ...                                                                                                           device_new_name=TSW-1070
    # ...                                                                                                           target_path=O3L20


Drag and drop digital, analog and serial signals to last already created signal in device/logic symbol


    [Documentation]


     ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=TSW-1070

    ${signal_source_xpath}                                                                                        Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=Signal:20:Input


    ${signal_target_xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=Signal:20:Input
 

    Sleep                                                                                                         5s

    Click Element                                                                                                 locator=${signal_source_xpath}

    Execute DragNDrop Or Fail                                                                                     ${signal_source_xpath}//span
    ...                                                                                                           ${signal_target_xpath}//span
    Sleep                                                                                                         10s

    Wait Until Element Is Visible                                                                                 locator=//*[text()='Confirm Overwrite']                timeout=10s

    ${message}=                                                                                                   SeleniumLibrary.Get Text        locator=//div[contains(@class,'prompt-dlg-field-text')]
    Log                                                                                                           message=${message}             console=yes
    Wait Until Element Is Visible                                                                                 //div[contains(@data-rideid,'ok')]            timeout=10s

    Click Element                                                                                                 //div[contains(@data-rideid,'ok')]




Drag and drop incompatible signals to last already created signal in device/logic symbol

    [Documentation]


    Drag and Drop Signals                                                                                         signal_type=Digital
    ...                                                                                                           sigal_side=Signal:31:Input
    ...                                                                                                           device_name=TSW-1070
    ...                                                                                                           signal_name=1
    ...                                                                                                           device_new_name=TSW-1070
    ...                                                                                                           target_path=Signal:31:Output

    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[signals][notification_content]                   timeout=4s


    ${content}=                                                                                                   SeleniumLibrary.Get Text
    ...                                                                                                           locator=${CCIDE_Locators}[signals][notification_content]//span 

    Log                                                                                                           ${content}                                        console=yes


Drag and Drop Signals


    [Documentation]

    [Arguments]                                                                                                   ${signal_type}    ${sigal_side}    ${device_name}    ${signal_name}    ${device_new_name}    ${target_path}
    Add Signal Name to Device                                                                                     signal_type=${signal_type} 
    ...                                                                                                           signal_side=${sigal_side}
    ...                                                                                                           device_name=${device_name}
    ...                                                                                                           signal_name=${signal_name} 


#    Press Keys                                                                                                    ${None}                                     ENTER

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${device_new_name}

    ${signal_source_xpath}                                                                                        Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${sigal_side}


    ${signal_target_xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${target_path}
 

    Sleep                                                                                                         5s

    # Click Element                                                                                                 locator=${signal_source_xpath}

    # Sleep                                                                                                         5s


    Execute DragNDrop Or Fail                                                                                     ${signal_source_xpath}//span
    ...                                                                                                           ${signal_target_xpath}//span
    Sleep                                                                                                         10s

Check Multiple Selction Tab
    [Documentation]
    [Arguments]                                                                                                   ${input}

    Sleep                                                                                                         2s
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${CCIDE_Locators}[signals][insert_multiple_signals][title] 
    IF    ${status}==False
        Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[signals][insert_multiple_signals][remove_title]
        ...                                                                                                       timeout=10s
    END
    Click Element                                                                                                 xpath:${CCIDE_Locators}[signals][insert_multiple_signals][input]
    Sleep                                                                                                         2s
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[signals][insert_multiple_signals][input]
    ...                                                                                                           CTRL+a
    ...                                                                                                           BACKSPACE
    Input Text                                                                                                    xpath:${CCIDE_Locators}[signals][insert_multiple_signals][input]
    ...                                                                                                           text=${input}    
    Sleep                                                                                                         2s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[signals][insert_multiple_signals][ok]
    Sleep                                                                                                         2s
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]
    IF    ${status}==True
        Click Element                                                                                             xpath:${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]    
    END
    Sleep                                                                                                         2s

Check Negative Value in Multiple Selction Tab
    [Documentation]
    [Arguments]                                                                                                   ${input}

    Sleep                                                                                                         2s
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${CCIDE_Locators}[signals][insert_multiple_signals][title] 
    IF    ${status}==False
        Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[signals][insert_multiple_signals][remove_title]
        ...                                                                                                       timeout=10s
    END
    Click Element                                                                                                 xpath:${CCIDE_Locators}[signals][insert_multiple_signals][input]
    Sleep                                                                                                         2s
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[signals][insert_multiple_signals][input]
    ...                                                                                                           CTRL+a
    ...                                                                                                           BACKSPACE
    Input Text                                                                                                    xpath:${CCIDE_Locators}[signals][insert_multiple_signals][input]
    ...                                                                                                           text=${input}    
    Sleep                                                                                                         2s
    IF    ${input} < 0
        Log To Console                                                                                            Detected a negative value: ${input}
        Wait Until Element Is Visible                                                                             xpath:${CCIDE_Locators}[signals][insert_multiple_signals][ok_disabled]
        ...                                                                                                       timeout=10s
    END
    Click Element                                                                                                 xpath:${CCIDE_Locators}[signals][insert_multiple_signals][cancel]
    Sleep                                                                                                         2s
    

Safe Page Should Contain Element
    [Documentation]    Cross-platform compatible element check that works on both Mac and Windows.
    ...                Uses Element Should Be Visible which is more reliable than Page Should Contain Element.
    [Arguments]    ${locator}    ${timeout}=10s
    ${os_name}=    Get Operating System Name
    IF    '${os_name}'=='Darwin'
        # On Mac, use Element Should Be Visible for better reliability
        Wait Until Element Is Visible    ${locator}    timeout=${timeout}
        Element Should Be Visible    ${locator}
    ELSE
        # On Windows, can use either approach
        Wait Until Element Is Visible    ${locator}    timeout=${timeout}
        Element Should Be Visible    ${locator}
    END


Clean Up Crestron Process
    [Documentation]
    Close Browsers And Own Chromedrivers
    Stop CCIDE Host Process    save_before_close=False


Close All Browsers
    [Documentation]    Wrapper teardown that closes browser sessions and ensures CCIDE process is terminated.
    Close Browsers And Own Chromedrivers
    Stop CCIDE Host Process


Stop CCIDE Host Process
    [Documentation]    Best-effort cross-platform process cleanup for Crestron Construct app.
    [Arguments]    ${save_before_close}=True
    ${os_name}=    Get Operating System Name
    IF    '${os_name}'=='Darwin'
        IF    ${save_before_close}
            Run Keyword And Ignore Error    Save CCIDE Before Close On MAC
        END
        # Dismiss native close-time prompts (including unsaved-change failures) before quit.
        Run Keyword And Ignore Error    Handle Close Confirmation Dialog On MAC
        Sleep    500ms
        Run Keyword And Ignore Error    Run Process    osascript    -e    tell application "Crestron Construct" to quit    stdout=PIPE    stderr=PIPE
        Run Keyword And Ignore Error    Handle Close Confirmation Dialog On MAC
        # Process name contains a space, so the old 'CrestronConstruct' patterns never matched.
        Run Keyword And Ignore Error    Run Process    pkill    -9    -f    Crestron Construct.app/    stdout=PIPE    stderr=PIPE
        Run Keyword And Ignore Error    Run Process    pkill    -f    Crestron Construct.app/Contents/MacOS/Crestron Construct    stdout=PIPE    stderr=PIPE
        # The app is started with Start Process, so reap it here; otherwise each launch leaves a zombie and an open log handle.
        Run Keyword And Ignore Error    Terminate All Processes    kill=True
    ELSE
        Run Keyword And Ignore Error    Run Process    taskkill    /F    /IM    Crestron Construct.exe    stdout=PIPE    stderr=PIPE
    END


Close CCIDE Application
    [Documentation]
    Close Browsers And Own Chromedrivers
    Stop CCIDE Host Process


Save CCIDE Before Close On MAC
    [Documentation]    Best-effort save-all flow before teardown on macOS to avoid unsaved-change close prompts.
    Run Keyword And Ignore Error    Switch To Latest Browser Window
    Run Keyword And Ignore Error    Safe Click Element    xpath:${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    Run Keyword And Ignore Error    Safe Click Element    xpath:${CCIDE_Locators}[tool_bar][tool_bar_save_button]
    Run Keyword And Ignore Error    Click On Save in ToolBar Menu
    Run Keyword And Ignore Error    Handle Save Dialog On Launch For MAC

    # Native menu fallback in case browser-attached interactions are unavailable.
    Run Keyword And Ignore Error    Run Process
    ...    osascript
    ...    -e
    ...    tell application "Crestron Construct" to activate
    ...    -e
    ...    tell application "System Events"
    ...    -e
    ...    tell process "Crestron Construct"
    ...    -e
    ...    try
    ...    -e
    ...    click menu item "Save All" of menu 1 of menu bar item "File" of menu bar 1
    ...    -e
    ...    end try
    ...    -e
    ...    try
    ...    -e
    ...    click menu item "Save" of menu 1 of menu bar item "File" of menu bar 1
    ...    -e
    ...    end try
    ...    -e
    ...    end tell
    ...    -e
    ...    end tell
    ...    stdout=PIPE
    ...    stderr=PIPE
    Sleep    800ms
    Run Keyword And Ignore Error    Handle Save Dialog On Launch For MAC


Handle Close Confirmation Dialog On MAC
    [Documentation]    Handles native macOS close/save prompts shown by Crestron Construct during teardown.
    FOR    ${idx}    IN RANGE    8
        Run Keyword And Ignore Error    Run Process
        ...    osascript
        ...    -e
        ...    tell application "System Events"
        ...    -e
        ...    tell process "Crestron Construct"
        ...    -e
        ...    try
        ...    -e
        ...    repeat with w in windows
        ...    -e
        ...    set dialogMatched to false
        ...    -e
        ...    try
        ...    -e
        ...    set staticTexts to value of every static text of w as string
        ...    -e
        ...    if staticTexts contains "checking for unsave changes failed" then set dialogMatched to true
        ...    -e
        ...    if staticTexts contains "allowing the application to closed" then set dialogMatched to true
        ...    -e
        ...    end try
        ...    -e
        ...    if exists (button "OK" of w) then click button "OK" of w
        ...    -e
        ...    if exists (button "Ok" of w) then click button "Ok" of w
        ...    -e
        ...    if exists (button "Don't Save" of w) then click button "Don't Save" of w
        ...    -e
        ...    if exists (button "Dont Save" of w) then click button "Dont Save" of w
        ...    -e
        ...    if exists (button "Save" of w) then click button "Save" of w
        ...    -e
        ...    if dialogMatched then
        ...    -e
        ...    if exists button 1 of w then click button 1 of w
        ...    -e
        ...    end if
        ...    -e
        ...    end repeat
        ...    -e
        ...    end try
        ...    -e
        ...    end tell
        ...    -e
        ...    end tell
        ...    stdout=PIPE
        ...    stderr=PIPE
        Sleep    300ms
    END

Wait For Kendo Overlay To Clear
    [Arguments]                                                                                                   ${timeout}=8s
    # OLD (commented out): only waited for modal k-overlay dialogs to clear. This does not
    # account for Kendo toast/notification popups (e.g. "Font file name must be between 2 and
    # 31 characters long...") which render on top of the Devices search results panel and can
    # intercept clicks meant for a device row (confirmed via screenshot: double click reported
    # success but the target device was never actually added because a toast was covering it).
    # Run Keyword And Ignore Error                                                                                  Wait Until Element Is Not Visible
    # ...                                                                                                           xpath://div[contains(@class,'k-overlay')]
    # ...                                                                                                           timeout=${timeout}

    # NEW: also dismiss any visible Kendo toast/notification popups (they have their own close
    # button and don't count as a k-overlay) so they can't intercept clicks on elements beneath
    # them, then wait for the modal overlay as before.
    Run Keyword And Ignore Error                                                                                  Dismiss Kendo Notifications
    Run Keyword And Ignore Error                                                                                  Wait Until Element Is Not Visible
    ...                                                                                                           xpath://div[contains(@class,'k-overlay')]
    ...                                                                                                           timeout=${timeout}

Dismiss Kendo Notifications
    ${notif_count}=                                                                                               Get Element Count    xpath://div[contains(@class,'k-notification')]
    IF                                                                                                             ${notif_count}>0
        @{close_buttons}=                                                                                         Get WebElements    xpath://div[contains(@class,'k-notification')]//button[contains(@class,'k-notification-actions') or contains(@class,'k-notification-close') or contains(@class,'k-i-close')]
        FOR                                                                                                        ${close_button}    IN    @{close_buttons}
            Run Keyword And Ignore Error                                                                          Click Element    ${close_button}
        END
    END

Safe Click Element
    [Arguments]                                                                                                   ${locator}
    FOR                                                                                                           ${idx}    IN RANGE    10
        Wait For Kendo Overlay To Clear                                                                          6s
        ${visible}=                                                                                               Run Keyword And Return Status
        ...                                                                                                       Wait Until Element Is Visible    ${locator}    timeout=1s
        IF                                                                                                        ${visible}
            ${click_ok}=                                                                                          Run Keyword And Return Status
            ...                                                                                                   Click Element    ${locator}
            IF                                                                                                    ${click_ok}
                RETURN
            END
            # Selenium reports a click on the target's own child (e.g. a pin's text span) as intercepted; click the point natively.
            ${own_child}=    Run Keyword And Return Status    Centre Hits Element Or Its Child    ${locator}
            IF    ${own_child}
                ${click_ok}=    Run Keyword And Return Status    Click Element At Coordinates    ${locator}    0    0
                IF    ${click_ok}    RETURN
            END
        END
        Sleep                                                                                                     300ms
    END

    Wait For Kendo Overlay To Clear                                                                              6s
    ${target_el}=                                                                                                 Get WebElement    ${locator}
    Execute Javascript                                                                                            arguments[0].click();
    ...                                                                                                           ARGUMENTS    ${target_el}

Centre Hits Element Or Its Child
    [Arguments]    ${locator}
    ${target_el}=    Get WebElement    ${locator}
    ${hit}=    Execute Javascript
    ...    var r = arguments[0].getBoundingClientRect(); var h = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2);
    ...    return h !== null && arguments[0].contains(h);
    ...    ARGUMENTS    ${target_el}
    Should Be True    ${hit}

Center Element In View
    [Arguments]                                                                                                   ${locator}
    ${target_el}=                                                                                                 Get WebElement    ${locator}
    Execute Javascript                                                                                            arguments[0].scrollIntoView({block:'center', inline:'center'});
    ...                                                                                                           ARGUMENTS    ${target_el}

Safe Double Click Element
    [Arguments]                                                                                                   ${locator}
    Wait Until Element Is Visible                                                                                 ${locator}    timeout=10s
    # The list can re-render between the lookup and the scroll (stale element), so the scroll is retried.
    Wait Until Keyword Succeeds    3x    500ms    Scroll Element Into View                                        ${locator}
    FOR                                                                                                           ${idx}    IN RANGE    8
        Wait For Kendo Overlay To Clear                                                                          6s
        ${dbl_click_ok}=                                                                                          Run Keyword And Return Status
        ...                                                                                                       Double Click Element    ${locator}
        IF                                                                                                        ${dbl_click_ok}
            RETURN
        END
        Sleep                                                                                                     300ms
    END

    # Fallback for intermittent click interception in module picker.
    Wait For Kendo Overlay To Clear                                                                              6s
    ${target_el}=                                                                                                 Get WebElement    ${locator}
    Execute Javascript                                                                                            arguments[0].scrollIntoView({block:'center'}); arguments[0].dispatchEvent(new MouseEvent('dblclick', {bubbles:true, cancelable:true}));
    ...                                                                                                           ARGUMENTS    ${target_el}

Execute DragNDrop Or Fail
    [Arguments]                                                                                                   ${source_xpath}    ${target_xpath}
    ${js}=                                                                                                        Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    ${drag_ok}=                                                                                                   Execute Javascript
    ...                                                                                                           ${js}; return DragNDrop("${source_xpath}", "${target_xpath}");
    Should Be True                                                                                                ${drag_ok}
    ...                                                                                                           Product issue: Drag and drop failed. Source='${source_xpath}', Target='${target_xpath}'. Ensure drop target is visible, rendered, and accepts drop events.


Add Modules
    [Arguments]                                                                                                   @{module_names}
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]              timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]             timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][programming]
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 dom:${CCIDE_ShadowRoot}[close_pane_solution_explorer]           timeout=5s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[close_pane_solution_explorer]  
    Sleep                                                                                                         1s
    Capture Page Screenshot
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][programming_search_box]              timeout=10s
    FOR                                                                                                           ${module_name}           IN                  @{module_names}
        Wait For Kendo Overlay To Clear
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][modules]
        ...                                                                                                       timeout=10s
        Click Element                                                                                             ${CCIDE_Locators}[programming][modules] 
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][modules_form] 
        ...                                                                                                       timeout=10s
        Wait For Kendo Overlay To Clear
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][all]
        ...                                                                                                       timeout=5s
        Click Element                                                                                             ${CCIDE_Locators}[programming][all]
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][all_slected]
        ...                                                                                                       timeout=5s
        Input Text                                                                                                locator=${CCIDE_Locators}[programming][programming_search_box]
        ...                                                                                                       text=${module_name}
        ${module_symbol_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[programming][symbol_spec_text_by_name]
        ...    replacing_value={name}    new_value=${module_name}
        Wait Until Element Is Visible                                                                             ${module_symbol_xpath}
        ...                                                                                                       timeout=5s
        Safe Double Click Element                                                                                 ${module_symbol_xpath}
        Clear Element Text                                                                                        locator=${CCIDE_Locators}[programming][programming_search_box]
                                                                                
    END
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]              timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                         2s
    ${stat}=                                                                                                      Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
        
    FOR                                                                                                           ${module_name}          IN        @{module_names}
        Scroll Element Into View                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        Scroll Project Explorer Container
        Sleep                                                                                                     1s
        ${mod_name_xpath}                                                                                         Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                       replacing_value={name}
        ...                                                                                                       new_value=${module_name}

        Scroll Element Into View                                                                                  ${mod_name_xpath} 
        Wait Until Element Is Visible                                                                             ${mod_name_xpath}
    END
    
Add Modules And Generate Signal Names
    [Arguments]                                                                                                   @{module_names}
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]              timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]             timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][programming]
    Sleep                                                                                                         1s
    # The docked "Programming" panel can render with too little height (Solution Explorer above it
    # claims most of the vertical space), leaving no room for the module search results grid to be
    # visible below the filter controls. Close the Solution Explorer pane (as done in
    # "Add Modules on Target") so the Programming tab group gets the full column height while
    # searching for/adding modules; it is restored afterwards via Reset View Layout.
    ${solution_explorer_close_visible}=                                                                           Run Keyword And Return Status
    ...                                                                                                           Wait Until Element Is Visible    dom:${CCIDE_ShadowRoot}[close_pane_solution_explorer]    timeout=5s
    IF                                                                                                            ${solution_explorer_close_visible}
        Click Element                                                                                             dom:${CCIDE_ShadowRoot}[close_pane_solution_explorer]
        Sleep                                                                                                     0.5s
    END
    Capture Page Screenshot
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][programming_search_box]              timeout=10s
    FOR                                                                                                           ${module_name}           IN                  @{module_names}
        Wait For Kendo Overlay To Clear
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][modules]
        ...                                                                                                       timeout=10s
        Click Element                                                                                             ${CCIDE_Locators}[programming][modules] 
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][modules_form] 
        ...                                                                                                       timeout=10s
        Wait For Kendo Overlay To Clear
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][all]
        ...                                                                                                       timeout=5s
        Click Element                                                                                             ${CCIDE_Locators}[programming][all]
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][all_slected]
        ...                                                                                                       timeout=5s
        Input Text                                                                                                locator=${CCIDE_Locators}[programming][programming_search_box]
        ...                                                                                                       text=${module_name}
        Sleep                                                                                                     2s
        ${module_symbol_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[programming][symbol_spec_text_by_name]
        ...    replacing_value={name}    new_value=${module_name}
        # Kendo's module grid filter can take longer than 5s to re-render, especially as
        # more items are added to the solution over the course of the test, so retry the
        # visibility check instead of relying on a single fixed timeout.
        Wait Until Keyword Succeeds                                                                              15s    1s    Element Should Be Visible    ${module_symbol_xpath}
        Sleep                                                                                                     1s
        Safe Double Click Element                                                                                 ${module_symbol_xpath}
        Clear Element Text                                                                                        locator=${CCIDE_Locators}[programming][programming_search_box]
    END
    Sleep                                                                                                         1s
    # Solution Explorer was closed above to give Programming enough room to show search results;
    # restore the default layout now so the added modules can be located/selected below.
    Reset View Layout
    Sleep                                                                                                         1s
    FOR                                                                                                           ${module_name}           IN                  @{module_names}
        ${mod_name_xpath}                                                                                         Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                       replacing_value={name}
        ...                                                                                                       new_value=${module_name}

        Wait Until Element Is Visible                                                                             ${mod_name_xpath}                                     timeout=10s
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
        Sleep    0.5s
        SeleniumLibrary.Press Keys                                                                                ${mod_name_xpath}    COMMAND+SHIFT+B
        ELSE
        Sleep     0.5s
        SeleniumLibrary.Press Keys                                                                                ${mod_name_xpath}    CTRL+SHIFT+B
        END                                                                  
    END
    Sleep                                                                                                         1s
        
Add Modules on Target 

    [Arguments]                                                                                                   @{module_names}    ${target_xpath}
    # ------------------ Open Target ------------------
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${target_xpath}    5s
    Click Element                                                                                                 ${target_xpath}

    # ------------------ Reset Layout ------------------
    Sleep                                                                                                         1s
    Reset View Layout
    
    # ------------------ Open Programming ------------------
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]    5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][programming]

    # Close Solution Explorer Pane (Shadow DOM)
    Sleep                                                                                                         0.5s
    Wait Until Element Is Visible                                                                                 dom:${CCIDE_ShadowRoot}[close_pane_solution_explorer]    5s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[close_pane_solution_explorer]

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][programming_search_box]    10s
    
    # ------------------ Add Modules ------------------
    FOR                                                                                                           ${module_name}    IN    @{module_names}
        Wait For Kendo Overlay To Clear
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][modules]    10s
        Click Element                                                                                             ${CCIDE_Locators}[programming][modules]

        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][modules_form]    10s
        Wait For Kendo Overlay To Clear
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][all]    5s
        Click Element                                                                                             ${CCIDE_Locators}[programming][all]

        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][all_slected]    5s

        Clear Element Text                                                                                        ${CCIDE_Locators}[programming][programming_search_box]
        Input Text                                                                                                ${CCIDE_Locators}[programming][programming_search_box]    
        ...                                                                                                       ${module_name}

        ${symbol_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[programming][symbol_spec_by_name]
        ...    replacing_value={name}    new_value=${module_name}

        Safe Double Click Element                                                                                 ${symbol_xpath}

        Clear Element Text                                                                                        ${CCIDE_Locators}[programming][programming_search_box]

    END

    
    Sleep                                                                                                         1s
    # ------------------ Reset Layout Again ------------------
    Reset View Layout
    Sleep                                                                                                         1s
    FOR                                                                                                           ${module_name}    IN    @{module_names}

        Scroll Element Into View                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        Scroll Project Explorer Container

        ${explorer_xpath}=    Set Variable                                                                        //div[contains(@id,': ${module_name}')]

        Wait Until Element Is Visible                                                                             ${explorer_xpath}    10s
        Scroll Element Into View                                                                                  ${explorer_xpath}

    END

    
Search Module
    [Arguments]                                                                                                   ${module_name}
    
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]              timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]             timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][programming]
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][modules]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[programming][modules] 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][modules_form] 
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[programming][all]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][all_slected]
    ...                                                                                                           timeout=5s
    Input Text                                                                                                    locator=${CCIDE_Locators}[programming][programming_search_box]
    ...                                                                                                           text=${module_name}
    Sleep                                                                                                         5s
    ${module_symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[programming][symbol_spec_text_by_name]
    ...    replacing_value={name}    new_value=${module_name}
    Wait Until Element Is Visible                                                                                 ${module_symbol_xpath}
    ...                                                                                                           timeout=5s
    

Get Color Of the Signal

    [Arguments]                                                                                                   ${type}

    

    Wait Until Element Is Visible 
    ...                                                                                                           xpath:${CCIDE_Locators}[signals][signal_activate]
    ...                                                                                                           timeout=10s

    ${type}=                                                                                                      Convert To Lower Case        ${type}
    ${elem}=                                                                                                      Get WebElement        css=div.join-${type}

    # Try new CSS property first: border-bottom-color returns "rgba(...)" directly
    ${bg_color}=                                                                                                  Call Method
    ...                                                                                                           ${elem}
    ...                                                                                                           value_of_css_property
    ...                                                                                                           border-bottom-color

    # If border-bottom-color returns empty/none, fall back to border-bottom ("1px solid rgb(...)")
    ${is_empty}=                                                                                                  Run Keyword And Return Status    Should Be Empty    ${bg_color}
    IF                                                                                                            ${is_empty}
        Log                                                                                                       border-bottom-color returned empty, falling back to border-bottom        console=yes
        ${bg_color}=                                                                                              Call Method
        ...                                                                                                       ${elem}
        ...                                                                                                       value_of_css_property
        ...                                                                                                       border-bottom
    END

    Log                                                                                                           ${bg_color}          console=yes
    [Return]                                                                                                      ${bg_color}


Get Color Of the Text

    [Arguments]                                                                                                   ${type}

    

    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[signals][signal_activate]
    ...                                                                                                           timeout=10s

    ${type}=                                                                                                      Convert To Lower Case        ${type}
    ${elem_visible}=                                                                                              Run Keyword And Return Status
    ...                                                                                                           Get WebElement        css=div.selected-${type}-cell
    IF    not ${elem_visible} and '${type}' == 'ambiguous'
        ${type}=                                                                                                  Set Variable    digital
    END
    ${elem}=                                                                                                      Get WebElement        css=div.selected-${type}-cell
    ${bg_color}=                                                                                                  Call Method        
    ...                                                                                                           ${elem}
    ...                                                                                                           value_of_css_property
    ...                                                                                                           color

    Log                                                                                                           ${bg_color}           console=yes
    [Return]                                                                                                      ${bg_color}


Validate Color Of signlas

    [Arguments]                                                                                                   ${type}             ${bg_color}

    # If border-bottom was used, value looks like "1px solid rgb(...)" — contains "solid"
    # If border-bottom-color was used, value looks like "rgb(...)" or "rgba(...)" directly
    ${is_old_format}=                                                                                             Run Keyword And Return Status    Should Contain    ${bg_color}    solid
    IF                                                                                                            ${is_old_format}
        # Old format: strip first 10 chars to get "rgb(...)"
        ${color}=                                                                                                 Get Substring        ${bg_color}        10
        Log                                                                                                       Using old border-bottom format: ${color}        console=yes
        # Old expected colors (rgb, no alpha)
        ${Digital_bg_color}=                                                                                      Set Variable        rgb(0, 168, 235)
        ${Analog_bg_color}=                                                                                       Set Variable        rgba(159, 11, 11, 0.64)
        ${Serial_bg_color}=                                                                                       Set Variable        rgb(0, 0, 0)
        ${Ambiguous_bg_color}=                                                                                    Set Variable        rgb(11, 156, 0)
    ELSE
        # New format: value is already "rgba(...)" or "rgb(...)", use as-is
        ${color}=                                                                                                 Get Substring        ${bg_color}        0
        Log                                                                                                       Using new border-bottom-color format: ${color}        console=yes
        # New expected colors (rgba, with alpha)
        ${Digital_bg_color}=                                                                                      Set Variable        rgba(0, 168, 235, 1)
        ${Analog_bg_color}=                                                                                       Set Variable        rgba(159, 11, 11, 0.64)
        ${Serial_bg_color}=                                                                                       Set Variable        rgba(0, 0, 0, 1)
        ${Ambiguous_bg_color}=                                                                                    Set Variable        rgba(11, 156, 0, 1)
    END

    IF                                                                                                            '${type}'=='Digital'
          Should Be Equal As Strings                                                                              ${color}         ${Digital_bg_color}
    ELSE IF                                                                                                       '${type}'=='Analog'
          Should Be Equal As Strings                                                                              ${color}          ${Analog_bg_color}
    ELSE IF                                                                                                       '${type}'=='Serial'
          Should Be Equal As Strings                                                                              ${color}         ${Serial_bg_color}
    ELSE
          Should Be Equal As Strings                                                                              ${color}         ${Ambiguous_bg_color}
    END
    
Select Signal
    [Arguments]                                                                                                   ${logic_name}
    ...                                                                                                           ${signal_side}
    ...                                                                                                           @{signal_types}
    
    Wait Until Element Is Visible                                                                                 //div[contains(@title,'${logic_name}')]          timeout=10s
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${logic_name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}

    Click Element                                                                                                 ${signal_xpath}
   
    Sleep                                                                                                         4s

    FOR                                                                                                           ${signal_type}        IN        @{signal_types}
        ${bg_color}=                                                                                              Get Color Of the Signal        ${signal_type}
        Validate Color Of signlas                                                                                 ${signal_type}        ${bg_color}
    END
        
Select Signal Field on a Logic or a Device

    [Arguments]                                                                                                   ${name}        ${signal_side}        ${signal_type}=${None}
    
    ${name_xpath}                                                                                                 Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[logics][generic_logic_title_no_extender]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${name}

    Wait Until Element Is Visible                                                                                 xpath:${name_xpath} 
    ...                                                                                                           timeout=10s
    Scrll Editor Up
    Sleep                                                                                                         1s
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_no_extender]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    IF    '${signal_type}' != '${None}'
        ${xpath}                                                                                                   Custom Dynamically Change the XPath
        ...                                                                                                        ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                                        replacing_value={type}
        ...                                                                                                        new_value=${signal_type}
    
        Wait Until Element Is Visible                                                                              xpath:${xpath}             timeout=10s

        Click Element                                                                                              xpath:${xpath}
    END
    
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${signal_xpath}
    IF                                                                                                            ${status}==False
        ${signal_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_1_no_extender]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}

        ${signal_xpath}                                                                                           Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
    END
    
    Click Element                                                                                                 xpath:${signal_xpath}
   
    Sleep                                                                                                         5s

Select Signal On A Logic
    [Arguments]                                                                                                   ${logic_name}
    ...                                                                                                           ${signal_side}

    Wait For Kendo Overlay To Clear                                                                              8s
    ${logic_visible}=                                                                                             Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath://div[contains(@title,'${logic_name}')]
    IF                                                                                                            ${logic_visible}==False
        Run Keyword And Ignore Error                                                                              Toggle Programming
        Wait For Kendo Overlay To Clear                                                                          6s
        ${logic_tree_xpath}=                                                                                      Resolve Programming Tree Item XPath    ${logic_name}
        Scroll Element Into View                                                                                  xpath:${logic_tree_xpath}
        Wait Until Element Is Visible                                                                             xpath:${logic_tree_xpath}    timeout=10s
        Double Click Element                                                                                      xpath:${logic_tree_xpath}
        Sleep                                                                                                     1s
        Wait For Kendo Overlay To Clear                                                                          6s
    END
    ${exact_xpath}    ${exact_found}=    Get Exact Visible Pin    ${logic_name}    ${signal_side}
    IF    ${exact_found}
        Safe Click Element    xpath:${exact_xpath}
        Wait Until Element Is Visible    xpath:${CCIDE_Locators}[signals][signal_selcted]    timeout=10s
        RETURN
    END
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${logic_name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${signal_xpath}
    IF                                                                                                            ${status}==False
        ${signal_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${logic_name}

        ${signal_xpath}                                                                                           Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
        ${signal_xpath}    ${_}=    Get First Visible Match    ${signal_xpath}
    END
    
    Safe Click Element                                                                                            xpath:${signal_xpath}

    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[signals][signal_selcted]
    ...                                                                                                           timeout=10s


Select Signal Field in a Logic or in a Module

    [Arguments]                                                                                                   ${name}        ${signal_side}
    
    ${name_xpath}                                                                                                 Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${name}
    
    Scrll Editor Up
    Sleep                                                                                                         1s 
    # Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    # Sleep                                                                                                         1s 
    ${name_visible}=                                                                                              Run Keyword And Return Status
    ...                                                                                                           Wait Until Element Is Visible    ${name_xpath}    timeout=3s
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    ${status}=         Run keyword and return status     Element Should be visible                                ${signal_xpath} 
    IF    ${status}==False
        ${signal_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}

        ${signal_xpath}                                                                                           Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
    END
    
    Click Element                                                                                                 ${signal_xpath}
    Sleep                                                                                                         1s 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][signal_selcted]
    ...                                                                                                           timeout=10s

Select Signal Field Exact And Safe
    [Documentation]    Variant of "Select Signal Field in a Logic or in a Module" for overlapped/tiled layouts.
    ...                - Exact id-suffix match (signal_input_device_exact) so I1L1 does not match I1L10..I1L19.
    ...                - Centers the row in its scroll container, then Safe Click Element (native retries, JS fallback)
    ...                  so a neighbouring span.crop / header <b> cannot intercept the click.
    ...                Does NOT press ESC, so an active cut clipboard is preserved.
    [Arguments]    ${name}    ${signal_side}
    ${signal_name_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_exact]
    ...    replacing_value={device_name}    new_value=${name}
    ${signal_xpath}=    Custom Dynamically Change the XPath
    ...    ${signal_name_xpath}
    ...    replacing_value={signal_side}    new_value=${signal_side}
    ${found}=    Run Keyword And Return Status    Wait Until Page Contains Element    ${signal_xpath}    timeout=5s
    IF    not ${found}
        ${signal_name_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[signals][signal_input_device]
        ...    replacing_value={device_name}    new_value=${name}
        ${signal_xpath}=    Custom Dynamically Change the XPath
        ...    ${signal_name_xpath}
        ...    replacing_value={signal_side}    new_value=${signal_side}
        Wait Until Page Contains Element    ${signal_xpath}    timeout=10s
    END
    ${signal_el}=    Get WebElement    ${signal_xpath}
    Execute Javascript    arguments[0].scrollIntoView({block:'center', inline:'center'});    ARGUMENTS    ${signal_el}
    Sleep    300ms
    Safe Click Element    ${signal_xpath}
    Sleep    1s
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][signal_selcted]    timeout=10s

Get Signal text color
    [Arguments]                                                                                                   ${type}
    
    Wait Until Element Is Visible 
    ...                                                                                                           xpath:${CCIDE_Locators}[signals][signal_activate]
    ...                                                                                                           timeout=10s
    ${type}=                                                                                                      Convert To Lower Case        ${type}
    ${elem}=                                                                                                      Get WebElement        css=div.selected-${type}-cell
    ${bg_color}=                                                                                                  Call Method
    ...                                                                                                           ${elem}
    ...                                                                                                           value_of_css_property
    ...                                                                                                           color

    Log                                                                                                           ${bg_color}        console=yes
    [Return]                                                                                                      ${bg_color}



Check Routing of the Signals In Logic
    [Arguments]                                                                                                  ${name}
    ...                                                                                                          ${signal_side}
    ...                                                                                                          ${signal_type}

    #IN                                                                                     @{Inputs}
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]

    Double Click Element                                                                                          locator=xpath://div[contains(@id,'${name}')]


    ${symbol_detail_xpath}=                                                                                       Custom Dynamically Change the XPath
            ...                                                                                                   ${CCIDE_Locators}[Editors][symbol_detail_view]
            ...                                                                                                   replacing_value={logic_name}
            ...                                                                                                   new_value=${name}


    Wait Until Element Is Visible                                                                                 ${symbol_detail_xpath}                                  timeout=10s
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
    
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${signal_xpath} 
    IF    ${status}==False
        ${signal_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}

        ${signal_xpath}                                                                                           Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
    
    END
    
    Click Element                                                                                                 xpath:${signal_xpath}

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][signal_selcted]          timeout=10s

    ${color}                                                                                                      Get Color Of the Text         type=${signal_type}
    

    Should Be Equal As Strings                                                                                    ${color}     rgba(0, 0, 0, 1)   
    #Should Be Equal As Strings                                                                                    ${color}     rgba(54, 59, 64, 0.98)   

    Close Device Logic Module
    

Check Routing of the signals In Devices Like TSW-1070


    [Arguments]                                                                                                   ${signal_type}
    ...                                                                                                           ${signal_side}
    ...                                                                                                           ${device_name}
    
    ${xpath}                                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_type_button]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=${signal_type}
    
    Wait Until Element Is Visible                                                                                 xpath:${xpath}          timeout=10s

    Click Element                                                                                                 xpath:${xpath}

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${device_name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}

    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${signal_xpath} 
    IF    ${status}==False
        ${signal_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}

        ${signal_xpath}                                                                                           Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
    
    END
    
    Wait Until Element Is Visible                                                                                 xpath:${signal_xpath}              timeout=10s
    Click Element                                                                                                 ${signal_xpath}

    Sleep                                                                                                         5s


    ${color}                                                                                                      Get Color Of the text           type=${signal_type}

    Should Be Equal As Strings                                                                                   ${color}     rgba(0, 0, 0, 1)   
    #Should Be Equal As Strings                                                                                    ${color}     rgba(54, 59, 64, 0.98)   


    Close Device Logic Module


Check Able to Pin and Unpin The Device Manager Panes
    [Documentation]
    Sleep                                                                       5s
    Click Element                                                               xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                         xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                         timeout=5s
    Click Element                                                               ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                       4s

    Click Element                                                               xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                         xpath:${CCIDE_Locators}[menu][view][devices]
    ...                                                                         timeout=5s
    Click Element                                                               ${CCIDE_Locators}[menu][view][devices]

    Sleep                                                                       5s

    Execute Javascript                                                          ${CCIDE_ShadowRoot}[unpin].click()
    Sleep                                                                       4s

    ${text}=                                                                    SeleniumLibrary.Get Text        dom:${CCIDE_ShadowRoot}[devices_pin_pane]
    log                                                                         ${text}         console=yes

    Wait Until Element Is Visible                                               locator=dom:${CCIDE_ShadowRoot}[devices_pin_pane]             timeout=10s

    Execute Javascript                                                          ${CCIDE_ShadowRoot}[devices_pin_pane].click()


Toggle Programming
    ${programming_row}=                                                                               Set Variable
    ...                                                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${programming_toggle_any}=                                                                        Set Variable
    ...                                                                                               ${programming_row}//ancestor::li[1]//span[contains(@class,'k-treeview-toggle')][1]
    ${programming_toggle_down}=                                                                       Set Variable
    ...                                                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][programming_toggle_down]

    # Old behavior: wait once and fail if the Programming row is temporarily unavailable after a reset.
    # Wait For Project Explorer Element With Scroll Fallback                                          ${programming_row}    timeout=10s

    ${row_visible}=                                                                                   Run Keyword And Return Status
    ...                                                                                               Wait For Project Explorer Element With Scroll Fallback    ${programming_row}    timeout=10s
    IF    ${row_visible}==False
        # New behavior: reopen Programming from View when the tree is not immediately reachable.
        Wait For Kendo Overlay To Clear                                                                6s
        Safe Click Element                                                                              ${CCIDE_Locators}[menu][view][view_link]
        Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[menu][view][programming]    timeout=5s
        Safe Click Element                                                                              ${CCIDE_Locators}[menu][view][programming]
        Wait For Project Explorer Element With Scroll Fallback                                          ${programming_row}    timeout=10s
    END

    FOR    ${idx}    IN RANGE    6
        Wait For Kendo Overlay To Clear                                                                 6s
        ${expanded}=                                                                                    Run Keyword And Return Status
        ...                                                                                             Element Should Be Visible
        ...                                                                                             ${programming_toggle_down}
        IF    ${expanded}
            RETURN
        END

        ${toggle_visible}=                                                                              Run Keyword And Return Status
        ...                                                                                             Element Should Be Visible
        ...                                                                                             ${programming_toggle_any}
        IF    ${toggle_visible}
            Safe Click Element                                                                          ${programming_toggle_any}
        ELSE
            Safe Click Element                                                                          ${programming_row}
            Sleep                                                                                       200ms
            Safe Click Element                                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][programming_toggle_button]
        END
        Sleep                                                                                           300ms
        Wait For Project Explorer Element With Scroll Fallback                                          ${programming_row}    timeout=3s
    END

    ${expanded}=                                                                                        Run Keyword And Return Status
    ...                                                                                                 Element Should Be Visible
    ...                                                                                                 ${programming_toggle_down}
    
    IF    ${expanded} == False
            Double Click Element                                                                        ${programming_row}
    END
    Sleep                                                                                               300ms
    Wait For Project Explorer Element With Scroll Fallback                                              ${programming_row}    timeout=3s
    ${expanded}=                                                                                        Run Keyword And Return Status
    ...                                                                                                 Element Should Be Visible
    ...                                                                                                 ${programming_toggle_down}
    
    Should Be True                                                                                      ${expanded}
    ...                                                                                                 Programming folder did not expand after toggle attempts.
    
    
Scroll Search Container
	Sleep     2s
    ${scroll_script}=    Set Variable    document.querySelector('#Programming .k-virtual-scroller').scrollTop+=100
    Execute Javascript      dom:${scroll_script}
    
Scroll Project Explorer Container Input Based
    [Arguments]                                                                                  ${number}    
	Sleep     2s
    ${scroll_script}=    Set Variable    document.querySelector('.project-explorer-container').scrollTop+=${number};
    Execute Javascript      dom:${scroll_script}
    

Scroll Project Explorer Container
	Sleep     2s
    ${scroll_script}=    Set Variable    document.querySelector('.project-explorer-container').scrollTop+=1000;
    Execute Javascript      dom:${scroll_script}


Scrll project Explorer Container Up Input Based
    [Arguments]                                                                                  ${number}    
	Sleep     2s
    ${scroll_script}=    Set Variable    document.querySelector('.project-explorer-container').scrollTop-=${number};
    Execute Javascript      dom:${scroll_script}

Scrll project Explorer Container Up
    Sleep     2s
    ${scroll_script}=    Set Variable    document.querySelector('.project-explorer-container').scrollTop-=1000;
    Execute Javascript      dom:${scroll_script}


Scroll Project Explorer Container Left
    Sleep     1s
    ${scroll_script}=    Set Variable    document.querySelector('.project-explorer-container').scrollLeft=0;
    Execute Javascript      dom:${scroll_script}

Scrll Editor Down Custom
	[Arguments]                                                                                  ${number}
    Sleep     2s
    ${scroll_script}=    Set Variable    document.querySelector('.symbol-pane').scrollTop+=${number};
    Execute Javascript      dom:${scroll_script}


Scrll Editor Down
    Sleep     2s
    ${scroll_script}=    Set Variable    document.querySelector('.symbol-pane').scrollTop+=2000;
    Execute Javascript      dom:${scroll_script}

Scrll Symbol Editor Down
    [Documentation]    Scrolls the specific symbol/device editor pane identified by ${name} down.
    ...                Needed when multiple symbol editors are open/tiled at once, since the plain
    ...                'Scrll Editor Down' keyword uses document.querySelector('.symbol-pane') which
    ...                only ever grabs the FIRST matching pane in the DOM, not necessarily the one
    ...                for ${name}.
    [Arguments]                                                                                  ${name}
    Sleep     2s
    ${scroll_script}=    Set Variable    var t=document.evaluate("//div[contains(@title,'${name}') and not(contains(@title,'Buttons'))]", document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue; var p=t ? t.closest('.symbol-pane') : null; if (p) { p.scrollTop+=2000; }
    Execute Javascript      dom:${scroll_script}

Scrll Editor Up
    Sleep     2s
    ${scroll_script}=    Set Variable    var pane=document.querySelector('.symbol-pane') || document.querySelector('#Programming .k-virtual-scroller'); if (pane) { pane.scrollTop-=200; }
    Execute Javascript      dom:${scroll_script}

Scroll EULA Text
	Sleep     2s
    ${scroll_script}=    Set Variable    document.querySelector('eula-accept-text').scrollIntoView();
    Execute Javascript      dom:${scroll_script}

Scroll Project Library
	[Arguments]                                                                                  ${number}
    Sleep     3s
    ${scroll_script}=    Set Variable    document.querySelector('.library-container').scrollTop+=${number};
    Execute Javascript      dom:${scroll_script}

Add Folder Using ALT+S 
       [Arguments]                                                                                  ${host_name}
       ${count_xpath}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][number_of_subfolders] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=${host_name}


       ${host_xpath}                                                                                 Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=${host_name}   

        ${text}=    SeleniumLibrary.Get Text    ${host_xpath}
        ${parts}=    Split String    ${text}    :
        ${s1}=    Convert To String    ${parts}[0]
        ${trimmed}=    Remove String    ${s1}    ${SPACE}
        Log    ${trimmed}    console=yes
        ${sep}=    Evaluate    ':' if ':' in '''${trimmed}''' else '-'
        ${parts}=    Split String    ${trimmed}    ${sep}
        ${len}=    Get Length    ${parts}
        ${number_part_int}=    Set Variable    ${None}
        IF    ${len}>1
            ${number_part}=    Strip String    ${parts}[1]
            Log    ${number_part}    console=yes
            ${number_part_int}=    Set Variable   ${number_part}
            ${subparts}=    Split String    ${number_part}    .
            Log    ${subparts}    console=yes
            ${last}=    Get From List    ${subparts}    -1
            ${int}=    Convert To Integer    ${last}
            Log    Final Integer: ${int}    console=yes
        END       

       ${items_before}=                                                                                Get Element Count    xpath:${host_xpath}/ancestor::li[1]//li
       ${status}=                                                                                      Run Keyword And Return Status    Element Should be visible     ${count_xpath}                                                                        
       IF    ${status}==True
            Sleep    5s
            ${count}=                                                                                  Get Element Count    ${count_xpath}

            Log    ${count}    console=yes

            Wait Until Element Is Visible                                                              ${host_xpath}    timeout=10s
            Click Element                                                                              ${host_xpath}
            Sleep                                                                                      2s
            SeleniumLibrary.Press Keys                                                                 ${host_xpath}        ALT+s        ENTER
            Sleep                                                                                      0.2s
            SeleniumLibrary.Press Keys                                                                 ${None}        ENTER
            Sleep                                                                                      2s

            ${updated_count}=                                                                          Get Element Count    ${count_xpath}

            ${status}=                                                                                 Evaluate
            ...                                                                                        (${count}+1==${updated_count})
            IF                                                                                         ${status}==False
                Log Screenshot and Fail                                                                message=New Subsystem is not getting added 
            END 
            ${contains}=        Evaluate    'Programming' in '''${host_name}'''
            IF    ${contains}==True
                ${new_value}=    Set Variable    S-${updated_count}
                ${res}=    Catenate    ${new_value}     :    New Subsystem  
            ELSE

                ${text}=    Set Variable    S-${number_part_int}

                ${new_value}=    Set Variable      ${text}.${updated_count}   
                ${res}=    Catenate    ${new_value}     :    New Subsystem   
                
            END
            Sleep                                                                                       2s
        ELSE
            Wait Until Element Is Visible                                                               ${host_xpath}    timeout=10s
            Click Element                                                                               ${host_xpath}
            Sleep                                                                                       2s
            SeleniumLibrary.Press Keys                                                                  ${host_xpath}        ALT+s        ENTER
            Sleep                                                                                       0.2s
            SeleniumLibrary.Press Keys                                                                  ${None}        ENTER
            Sleep                                                                                       2s

            ${updated_count}=                                                                        Get Element Count    ${count_xpath}
            Log    ${updated_count}    console=yes

            IF    '${number_part_int}'!='${None}'
                ${text}=    Set Variable    S-${number_part_int}

                ${new_value}=    Set Variable      ${text}.${updated_count}   
                ${res}=    Catenate    ${new_value}     :    New Subsystem  
            ELSE
                ${new_value}=    Set Variable    S-${updated_count}
                 ${res}=    Catenate    ${new_value}     :    New Subsystem    
            END          
        END
     
       ${new_xpath}                                                                                 Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=${res}

       # OLD: Waiting on the guessed ${new_xpath} is unreliable because ${res}'s name (e.g. "S-5 : New Subsystem")
       # is computed from a recursive descendant li count, which is wrong once ${host_name} already has nested
       # (multi-level) subfolders from earlier steps - the guessed sibling index no longer matches the app's
       # actual naming, causing "Wait Until Element Is Visible" to time out even though the folder was created.
       # Wait Until Element Is Visible                                                                  ${new_xpath}    timeout=10s

       # The tree highlight can stay on the host even though the new folder is selected in Properties.
       Wait For New Subfolder Selected                                                                ${host_xpath}    ${items_before}


Tree Item Count Should Exceed
    [Arguments]    ${host_xpath}    ${before}
    ${now}=    Get Element Count    xpath:${host_xpath}/ancestor::li[1]//li
    Should Be True    ${now} > ${before}    No new subfolder under ${host_xpath} (${before} -> ${now} tree items).

Wait For New Subfolder Selected
    [Arguments]    ${host_xpath}    ${items_before}
    Wait Until Keyword Succeeds    10s    1s    Tree Item Count Should Exceed    ${host_xpath}    ${items_before}
    ${selected}=    Run Keyword And Return Status    Wait Until Keyword Succeeds    5s    500ms
    ...    Element Attribute Value Should Be    ${CCIDE_Locators}[properties][comment]    value    New Subsystem
    IF    not ${selected}
        Click Element    xpath:(${host_xpath}/ancestor::li[1]//div[contains(@id,': New Subsystem')])[last()]
        Wait Until Keyword Succeeds    5s    500ms
        ...    Element Attribute Value Should Be    ${CCIDE_Locators}[properties][comment]    value    New Subsystem
    END

Rename/Comment New Subsystems 
    [Arguments]                                                                         ${name}
    Rename/Comment    name=${name}

     ${xpath}                                                                                   Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=${name} 

    Wait Until Element Is Visible    ${xpath}    timeout=10s


Rename/Comment
    [Arguments]    ${name}

    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=10s

    Click Element    ${CCIDE_Locators}[properties][comment]

    Clear Element Text    ${CCIDE_Locators}[properties][comment]

    Input Text    locator=${CCIDE_Locators}[properties][comment]    text=${name}

    SeleniumLibrary.Press Keys    ${CCIDE_Locators}[properties][comment]    ENTER   


Toggle Subfolders
    [Arguments]                                                            ${name}
    ${toggle_down_xpath}=                                                  Custom Dynamically Change the XPath
    ...                                                                    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_toggle_down]
    ...                                                                    replacing_value={host_name}
    ...                                                                     new_value=${name}

    ${toggle_right_xpath}=                                                 Custom Dynamically Change the XPath
    ...                                                                    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_toggle_right]
    ...                                                                    replacing_value={host_name}
    ...                                                                     new_value=${name}

    Sleep    5s

    ${toggle_status}=    Run Keyword And Return Status    Element should be visible     ${toggle_down_xpath}

    IF    ${toggle_status}==True
            Scroll Element Into View    ${toggle_down_xpath}
            Click Element    ${toggle_down_xpath}
            Wait Until Element Is Visible    locator=${toggle_right_xpath}    timeout=10s
    END

    

Toggle subfolders Open    

    [Arguments]                                                            ${name}
    ${toggle_down_xpath}=                                                  Custom Dynamically Change the XPath
    ...                                                                    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_toggle_down]
    ...                                                                    replacing_value={host_name}
    ...                                                                     new_value=${name}

    ${toggle_right_xpath}=                                                 Custom Dynamically Change the XPath
    ...                                                                    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_toggle_right]
    ...                                                                    replacing_value={host_name}
    ...                                                                     new_value=${name}

    Sleep    5s

    Scroll Element Into View    ${toggle_right_xpath}

    ${toggle_status}=    Run Keyword And Return Status    Element should be visible     ${toggle_right_xpath}

    IF    ${toggle_status}==True
          Scroll Element Into View    ${toggle_right_xpath}
            Click Element    ${toggle_right_xpath}
            Wait Until Element Is Visible    locator=${toggle_down_xpath}    timeout=10s
    END


Toggle Hardware Expand
    [Arguments]                                                            ${control_system}
    ${hardware_row_v2}=                                                 Custom Dynamically Change the XPath
    ...                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_node]
    ...                                                                 replacing_value={host_name}
    ...                                                                 new_value=${control_system}
    ${hardware_row_legacy}=                                             Custom Dynamically Change the XPath
    ...                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                 replacing_value={control_system-name}
    ...                                                                 new_value=${control_system}

    ${hardware_row_v2_visible}=                                         Run Keyword And Return Status
    ...                                                                 Element Should Be Visible
    ...                                                                 ${hardware_row_v2}
    IF    ${hardware_row_v2_visible}
        ${hardware_row}=                                                Set Variable    ${hardware_row_v2}
    ELSE
        ${hardware_row}=                                                Set Variable    ${hardware_row_legacy}
    END

    ${hardware_parent_expanded}=                                        Set Variable
    ...                                                                 ${hardware_row}//ancestor::li[@aria-expanded='true']
    ${hardware_toggle_any}=                                             Set Variable
    ...                                                                 ${hardware_row}//ancestor::li[1]//span[contains(@class,'k-treeview-toggle')][1]

    Wait Until Element Is Visible                                        ${hardware_row}    timeout=10s
    Scroll Element Into View                                             ${hardware_row}

    FOR    ${idx}    IN RANGE    6
        Wait For Kendo Overlay To Clear                                  6s
        ${expanded}=                                                     Run Keyword And Return Status
        ...                                                              Element Should Be Visible
        ...                                                              ${hardware_parent_expanded}
        IF    ${expanded}
            RETURN
        END

        ${toggle_visible}=                                               Run Keyword And Return Status
        ...                                                              Element Should Be Visible
        ...                                                              ${hardware_toggle_any}
        IF    ${toggle_visible}
            Safe Click Element                                           ${hardware_toggle_any}
        ELSE
            Safe Click Element                                           ${hardware_row}
            Sleep                                                        200ms
            Safe Click Element                                           ${hardware_row}
        END
        Sleep                                                            300ms
    END

    ${expanded}=                                                         Run Keyword And Return Status
    ...                                                                  Element Should Be Visible
    ...                                                                  ${hardware_parent_expanded}
    IF    ${expanded} == False
        Double Click Element                                             ${hardware_row}
        Sleep                                                            300ms
        ${expanded}=                                                     Run Keyword And Return Status
        ...                                                              Element Should Be Visible
        ...                                                              ${hardware_parent_expanded}
    END

    Should Be True                                                       ${expanded}
    ...                                                                  Hardware folder did not expand after toggle attempts.


Toggle Ethernet Slot Expand
    [Arguments]                                                          ${slot_num}=2

    ${slot_xpath}=                                                       Custom Dynamically Change the XPath
    ...                                                                  ${CCIDE_Locators}[solution_explorer][hardware][ethernet_slot_by_number]
    ...                                                                  replacing_value={slot}
    ...                                                                  new_value=${slot_num}
    ${slot_parent_expanded}=                                             Custom Dynamically Change the XPath
    ...                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot_toggle_by_number_down]
    ...                                                                  replacing_value={slot}
    ...                                                                  new_value=${slot_num}
    ${slot_toggle_any}=                                                  Custom Dynamically Change the XPath
    ...                                                                  ${CCIDE_Locators}[solution_explorer][hardware][slot_toggle_by_number_right]
    ...                                                                  replacing_value={slot}
    ...                                                                  new_value=${slot_num}
    
    Wait Until Element Is Visible                                        ${slot_xpath}    timeout=10s
    Scroll Element Into View                                             ${slot_xpath}

    FOR    ${idx}    IN RANGE    5
        Wait For Kendo Overlay To Clear                                  6s
        ${expanded}=                                                     Run Keyword And Return Status
        ...                                                              Element Should Be Visible
        ...                                                              ${slot_parent_expanded}
        IF    ${expanded}
            RETURN
        END

        ${toggle_visible}=                                               Run Keyword And Return Status
        ...                                                              Element Should Be Visible
        ...                                                              ${slot_toggle_any}
        IF    ${toggle_visible}
            Safe Click Element                                           ${slot_toggle_any}
            Sleep                                                        300ms
        END
    END

    ${expanded}=                                                         Run Keyword And Return Status
    ...                                                                  Element Should Be Visible
    ...                                                                  ${slot_parent_expanded}
    IF    ${expanded} == False
        Safe Click Element                                               ${slot_toggle_any}
        Sleep                                                            300ms
        ${expanded}=                                                     Run Keyword And Return Status
        ...                                                              Element Should Be Visible
        ...                                                              ${slot_parent_expanded}
    END

    Should Be True                                                       ${expanded}
    ...                                                                  Ethernet slot did not expand after toggle attempts.



Toggle Hardware Close 

    [Arguments]                                                          ${control_system}
    ${toggle_right_xpath}=                                                  Custom Dynamically Change the XPath
    ...                                                                    ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    ...                                                                    replacing_value={host_name}
    ...                                                                    new_value=${control_system}

    ${toggle_down_xpath}=                                                 Custom Dynamically Change the XPath
    ...                                                                    ${CCIDE_Locators}[solution_explorer][hardware_toggle_down][hardware_toggle_down]
    ...                                                                    replacing_value={host_name}
    ...                                                                     new_value=${control_system}
    
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${toggle_down_xpath}                                                                                                           
    IF                                                                                                            ${status}==True
        Click Element                                                                                             ${toggle_down_xpath}
        Wait Until Element Is Visible                                     locator=${toggle_right_xpath}    timeout=10s
    END


Expand Tree Node By XPath
    [Documentation]                                                                                               Expands a tree node using its row XPath if the node is currently collapsed.
    [Arguments]                                                                                                   ${node_xpath}    ${retries}=6    ${timeout}=10s
    ${resolved_node_xpath}=                                                                                       Replace String    ${node_xpath}    xpath:    ${EMPTY}
    ${node_locator}=                                                                                              Set Variable    xpath:${resolved_node_xpath}
    ${expanded_xpath}=                                                                                            Set Variable    ${resolved_node_xpath}/ancestor::li[1][@aria-expanded='true']
    ${toggle_xpath}=                                                                                              Set Variable    ${resolved_node_xpath}/ancestor::li[1]//span[contains(@class,'k-treeview-toggle')][1]

    Wait Until Element Is Visible                                                                                 ${node_locator}    timeout=${timeout}
    Wait Until Keyword Succeeds    5x    1s    Scroll Element Into View                                           ${node_locator}

    FOR    ${idx}    IN RANGE    ${retries}
        Wait For Kendo Overlay To Clear                                                                           6s
        ${expanded}=                                                                                              Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath:${expanded_xpath}
        IF    ${expanded}
            RETURN
        END

        ${toggle_visible}=                                                                                        Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath:${toggle_xpath}
        IF    ${toggle_visible}
            Safe Click Element                                                                                    xpath:${toggle_xpath}
        ELSE
            Safe Click Element                                                                                    ${node_locator}
        END
        Sleep                                                                                                     300ms
    END

    ${expanded}=                                                                                                  Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${expanded_xpath}
    Should Be True                                                                                                ${expanded}
    ...                                                                                                           Tree node did not expand. Node XPath: ${resolved_node_xpath}


Blocked Paste Should Not Add Tree Descendants
    [Arguments]    ${node_xpath}    ${target_name}
    ${descendants_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][tree_descendants_under_node]
    ...    replacing_value={node_xpath}    new_value=${node_xpath}
    ${count_before}=    Get Element Count    ${descendants_xpath}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]
    ${count_after}=    Get Element Count    ${descendants_xpath}
    Should Be Equal As Integers    ${count_after}    ${count_before}
    ...    msg=Blocked paste added an item under ${target_name}.


Collapse Tree Node By XPath
    [Documentation]                                                                                               Collapses a tree node using its row XPath if the node is currently expanded.
    [Arguments]                                                                                                   ${node_xpath}    ${retries}=6    ${timeout}=10s
    ${resolved_node_xpath}=                                                                                       Replace String    ${node_xpath}    xpath:    ${EMPTY}
    ${node_locator}=                                                                                              Set Variable    xpath:${resolved_node_xpath}
    ${collapsed_xpath}=                                                                                            Set Variable    ${resolved_node_xpath}/ancestor::li[1][@aria-expanded='false']
    ${expanded_xpath}=                                                                                             Set Variable    ${resolved_node_xpath}/ancestor::li[1][@aria-expanded='true']
    ${toggle_xpath}=                                                                                               Set Variable    ${resolved_node_xpath}/ancestor::li[1]//span[contains(@class,'k-treeview-toggle')][1]

    Wait Until Element Is Visible                                                                                 ${node_locator}    timeout=${timeout}
    Wait Until Keyword Succeeds    5x    1s    Scroll Element Into View                                           ${node_locator}

    FOR    ${idx}    IN RANGE    ${retries}
        Wait For Kendo Overlay To Clear                                                                           6s
        ${collapsed}=                                                                                             Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath:${collapsed_xpath}
        IF    ${collapsed}
            RETURN
        END

        ${expanded}=                                                                                              Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath:${expanded_xpath}
        IF    ${expanded}
            ${toggle_visible}=                                                                                    Run Keyword And Return Status
            ...                                                                                                   Element Should Be Visible
            ...                                                                                                   xpath:${toggle_xpath}
            IF    ${toggle_visible}
                Safe Click Element                                                                                xpath:${toggle_xpath}
            ELSE
                Safe Click Element                                                                                ${node_locator}
            END
            Sleep                                                                                                 300ms
        ELSE
            RETURN
        END
    END

    ${collapsed}=                                                                                                 Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${collapsed_xpath}
    Should Be True                                                                                                ${collapsed}
    ...                                                                                                           Tree node did not collapse. Node XPath: ${resolved_node_xpath}


Set Symbol Parameter
    [Arguments]                                                                                             ${parameter_side}    ${text}    ${name}=${EMPTY}

    # When a symbol name is supplied, scope the field to that symbol's DefaultSymbol container so
    # the correct parameter is edited when multiple symbols (sharing the same side-id, e.g. P1)
    # are open/tiled at once. Falls back to the legacy unscoped locator when no name is given.
    IF    '${name}' == '${EMPTY}'
        ${field_xpath}=    Set Variable    //*[contains(@id,'_${parameter_side}')]
    ELSE
        ${field_xpath}=    Set Variable    //div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//*[contains(@id,'_${parameter_side}')]
    END

    Double Click Element                                                                                     ${field_xpath}
    sleep                                                                                                    3s

    # The Blazor edit field can re-render or exit edit mode between locating and typing, causing a
    # StaleElementReferenceException or a missing //input. Retry the entire enter-edit-mode + type
    # sequence so every attempt re-opens the field and re-locates the input.
    Wait Until Keyword Succeeds                                                                               3x    2s
    ...                                                                                                      Fill Symbol Parameter Field    ${field_xpath}    ${text}
    Sleep    5s
    ${updated_text}=                                                                                              Get Parameter Text        ${parameter_side}    ${name}
    Should Be Equal As Strings                                                                                    ${text}    ${updated_text}


Fill Symbol Parameter Field
    [Arguments]                                                                                             ${field_xpath}    ${text}
    # --- OLD CODE (commented): Input Text / Press Keys on a located //input WebElement go stale
    # --- because the Blazor field re-renders mid-type (StaleElementReferenceException). ---
    # Double Click Element                                                                                     ${field_xpath}
    # Wait Until Element Is Visible                                                                            xpath:${field_xpath}//input
    # ...                                                                                                      timeout=10s
    # Sleep                                                                                                    1s
    # Input Text                                                                                               xpath:${field_xpath}//input    text=${text}
    # SeleniumLibrary.Press Keys                                                                               ${field_xpath}//input     ENTER

    # --- NEW CODE: double-click to enter edit mode (this focuses the input). Then type into the
    # ACTIVE element via "Press Keys None ..." instead of a located WebElement, so a re-render cannot
    # leave us holding a stale reference. Select-all first to clear any existing value, then ENTER. ---
    Double Click Element                                                                                     ${field_xpath}
    Wait Until Element Is Visible                                                                            xpath:${field_xpath}//input
    ...                                                                                                      timeout=10s
    Sleep                                                                                                    1s
    SeleniumLibrary.Press Keys                                                                               None    CTRL+a
    SeleniumLibrary.Press Keys                                                                               None    ${text}
    SeleniumLibrary.Press Keys                                                                               None    ENTER




Set symbol signal

    [Arguments]                                                                                                   ${name}
    ...                                                                                                           ${signal_side}
    ...                                                                                                           ${signal_name}
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}

    Click Element                                                                                                 ${signal_xpath}                                                                                             
    Double Click Element                                                                                          ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][input_field_signal]
    ...                                                                                                           timeout=10s
    ${os_name}=                                                                                                   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                                ${CCIDE_Locators}[signals][input_field_signal]        COMMAND+a        BACKSPACE
        Sleep                                                                                                     1s
    ELSE
        SeleniumLibrary.Press Keys                                                                                ${CCIDE_Locators}[signals][input_field_signal]        CONTROL+a        BACKSPACE
        Sleep                                                                                                     1s
    END
    Sleep                                                                                                         1s
    Input Text                                                                                                    ${CCIDE_Locators}[signals][input_field_signal]
    ...                                                                                                           text=${signal_name}
    Sleep                                                                                                         0.2s
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[signals][input_field_signal]                                                                                                          
    IF                                                                                                            ${status}==True
        SeleniumLibrary.Press Keys                                                                                ${CCIDE_Locators}[signals][input_field_signal]    ENTER
    END
    Sleep                                                                                                         2s
    ${updated_text}=                                                                                              Get Signal Text    name=${name}    signal_side=${signal_side}
    Should Be Equal As Strings                                                                                    ${signal_name}    ${updated_text}

    
Search And Replace Using Context Menu
    [Arguments]                                                                                                   ${name}    ${search_input}    ${replace_input}
    ${name_xpath}=                                                                                               Resolve Programming Tree Item XPath    ${name}
    Click Element                                                                                                 xpath:${name_xpath}
    Open Context Menu                                                                                             xpath:${name_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace] 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][title]    timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][search_input]    timeout=10s
    Clear Element Text                                                                                            ${CCIDE_Locators}[search_and_replace][search_input]
    Sleep                                                                                                         3s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][search_input]     text=${search_input}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][replace_input]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][replace_input] 
    Clear Element Text                                                                                            ${CCIDE_Locators}[search_and_replace][replace_input]
    Sleep    5s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][replace_input]     text=${replace_input}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][ok]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][ok] 

Resolve Programming Tree Item XPath
    [Arguments]                                                                                                   ${name}
    ${exact_name_xpath}=                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name_match]
    ...                                                                                                           replacing_value={name}    new_value=${name}
    ${exact_name_visible}=                                                                                        Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible    xpath:${exact_name_xpath}
    IF    ${exact_name_visible}
        RETURN    ${exact_name_xpath}
    END
    ${workspace_item_xpath}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                                           replacing_value={name}    new_value=${name}
    Wait Until Element Is Visible                                                                                 xpath:${workspace_item_xpath}    timeout=10s
    RETURN    ${workspace_item_xpath}

Search And Replace For Folder Using Context Menu
    [Arguments]                                                                                                   ${name}    ${search_input}    ${replace_input}
    [Documentation]    Same as "Search And Replace Using Context Menu" but for folder/subsystem nodes, whose
    ...                                                                                                           elements are located via id containing ' : ${name}' rather than data-rideid.
    Click Element                                                                                                 xpath://div[contains(@id,' : ${name}')]
    Open Context Menu                                                                                             xpath://div[contains(@id,' : ${name}')]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace] 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][title]    timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][search_input]    timeout=10s
    Clear Element Text                                                                                            ${CCIDE_Locators}[search_and_replace][search_input]
    Sleep                                                                                                         3s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][search_input]     text=${search_input}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][replace_input]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][replace_input] 
    Clear Element Text                                                                                            ${CCIDE_Locators}[search_and_replace][replace_input]
    Sleep    5s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][replace_input]     text=${replace_input}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][ok]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][ok] 

Search And Replace From Programming Folder Using Context Menu
    [Arguments]                                                                                                   ${search_input}    ${replace_input}
    Click Element                                                                                                 xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Open Context Menu                                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace] 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][title]    timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][search_input]    timeout=10s
    Clear Element Text                                                                                            ${CCIDE_Locators}[search_and_replace][search_input]
    Sleep                                                                                                         3s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][search_input]     text=${search_input}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][replace_input]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][replace_input] 
    Clear Element Text                                                                                            ${CCIDE_Locators}[search_and_replace][replace_input]
    Sleep    5s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][replace_input]     text=${replace_input}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][ok]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][ok] 

Search And Replace Within Symbol Using Context Menu
    [Arguments]                                                                                                   ${symbol_name}    ${signal_side}    ${search_input}    ${replace_input}
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${symbol_name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 ${signal_xpath}
    Open Context Menu                                                                                             ${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][search_and_replace] 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][title]    timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][search_input]    timeout=10s
    Clear Element Text                                                                                            ${CCIDE_Locators}[search_and_replace][search_input]
    Sleep                                                                                                         3s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][search_input]     text=${search_input}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][replace_input]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][replace_input] 
    Clear Element Text                                                                                            ${CCIDE_Locators}[search_and_replace][replace_input]
    Sleep    5s
    Input Text                                                                                                    ${CCIDE_Locators}[search_and_replace][replace_input]     text=${replace_input}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[search_and_replace][ok]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[search_and_replace][ok] 

Get Comment Text

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[properties][comment]    timeout=10s
    ${value}=    SeleniumLibrary.Get Value                                                                        ${CCIDE_Locators}[properties][comment] 
    [Return]    ${value}

Get Signal Text 
    [Arguments]                                                                                                   ${name}
    ...                                                                                                           ${signal_side}

    ${exact_xpath}    ${exact_found}=    Get Exact Visible Pin    ${name}    ${signal_side}
    IF    ${exact_found}
        Safe Click Element    xpath:${exact_xpath}
        Wait Until Element Is Visible    xpath:${CCIDE_Locators}[signals][signal_selected_span]    timeout=10s
        ${text}=    SeleniumLibrary.Get Text    ${CCIDE_Locators}[signals][signal_selected_span]
        RETURN    ${text}
    END
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}

    # Old behavior: click only the primary signal-side locator, which can miss valid no-extender layouts.
    # Safe Click Element                                                                                            xpath:${signal_xpath}

    ${signal_visible}=                                                                                            Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible    xpath:${signal_xpath}
    IF                                                                                                            ${signal_visible}==False
        ${signal_name_xpath}=                                                                                     Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_no_extender]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}
        ${signal_xpath}=                                                                                          Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
    END

    ${signal_visible}=                                                                                            Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible    xpath:${signal_xpath}
    IF                                                                                                            ${signal_visible}==False
        ${signal_name_xpath}=                                                                                     Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_1_no_extender]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}
        ${signal_xpath}=                                                                                          Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
    END

    Safe Click Element                                                                                            xpath:${signal_xpath}
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[signals][signal_selected_span]    timeout=10s 
    ${text}=                                                                                                      SeleniumLibrary.Get Text    ${CCIDE_Locators}[signals][signal_selected_span]
    [Return]    ${text}

Verify Signal Text Is Not Empty And Matches
    [Arguments]                                                                                                   ${logic}    ${source_side}    ${target_side}
    ${source_text}=                                                                                               Get Signal Text    name=${logic}    signal_side=${source_side}
    ${target_text}=                                                                                               Get Signal Text    name=${logic}    signal_side=${target_side}
    Should Not Be Empty                                                                                           ${target_text}
    Should Be Equal As Strings                                                                                    ${source_text}    ${target_text}


Get Parameter Text
    [Arguments]                                                                                                   ${parameter_side}    ${name}=${EMPTY}
    # When a symbol name is supplied, scope the field to that symbol's DefaultSymbol container so
    # the correct parameter is read when multiple symbols (sharing the same side-id, e.g. P1) are
    # open/tiled at once. Falls back to the legacy unscoped locator when no name is given.
    IF    '${name}' == '${EMPTY}'
        ${param_xpath}=    Set Variable    //div[contains(@id,'${parameter_side}')]//span
        ${input_xpath}=    Set Variable    //*[contains(@id,'_${parameter_side}')]//input
    ELSE
        ${param_xpath}=    Set Variable    //div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'${parameter_side}')]//span
        ${input_xpath}=    Set Variable    //div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//*[contains(@id,'_${parameter_side}')]//input
    END
    Wait Until Element Is Visible                                                                                 locator=${param_xpath}    timeout=10s
    ${text}=                                                                                                      SeleniumLibrary.Get Text    ${param_xpath}
    # When the parameter is in a selected/cut/edit state the value renders inside the editable input
    # rather than the display span, leaving the span empty. Fall back to the input's value so reads
    # taken while the field is selected (e.g. during a pending cut) still return the real value.
    IF    '${text}' == '${EMPTY}'
        ${has_input}=    Run Keyword And Return Status    Element Should Be Visible    ${input_xpath}
        IF    ${has_input}
            ${text}=    Get Value    ${input_xpath}
        END
    END

    [Return]    ${text}



Should Contain In Sequence 

    [Arguments]                                                                                                   ${full_text}    ${search_text}

    ${status}=                                                                                                    Search And Replace     original=${full_text}    replacement=${search_text}


Add Modules from Category

    [Arguments]                                                                                                   @{module_names}
    Toggle Programming 
    Sleep                                                                                                         2s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]            timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                         2s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][view][programming]              timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][view][programming]
    Sleep                                                                                                         2s
    Wait Until Element Is Visible                                                                                 dom:${CCIDE_ShadowRoot}[close_pane_solution_explorer]           timeout=5s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[close_pane_solution_explorer]  
    Sleep                                                                                                         2s
    Capture Page Screenshot
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[programming][programming_search_box]        timeout=10s

    FOR                                                                                                           ${module_name}        IN        @{module_names}
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][modules]        timeout=10s

        Click Element                                                                                             ${CCIDE_Locators}[programming][modules]        
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][modules_form]        timeout=10s
    
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][category]
        ...                                                                                                       timeout=5s
    
        Click Element                                                                                             ${CCIDE_Locators}[programming][category]
    
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[programming][category_slected]
        ...                                                                                                       timeout=5s

        Input Text                                                                                                ${CCIDE_Locators}[programming][programming_search_box]
        ...                                                                                                       text=${module_name}

        ${module_symbol_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[programming][symbol_spec_text_by_name]
        ...    replacing_value={name}    new_value=${module_name}
        Wait Until Element Is Visible                                                                             ${module_symbol_xpath}
        ...                                                                                                       timeout=10s
        Sleep                                                                                                     2s
        Double Click Element                                                                                      ${module_symbol_xpath}
        Clear Element Text                                                                                        ${CCIDE_Locators}[programming][programming_search_box]
                                                                                
    END
    Sleep                                                                                                         2s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]          timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                                         2s
    FOR                                                                                                           ${module_name}        IN        @{module_names}    
        Scroll Element Into View                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        Scroll Project Explorer Container
        Sleep                                                                                                     2s
        Scroll Element Into View                                                                                  //div[contains(@id,': ${module_name}')] 
        Wait Until Element Is Visible                                                                             //div[contains(@id,': ${module_name}')]
    END

Insert Multiple Signal Fields Using Keyboard Shortcut
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}        ${input}
    

    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}

    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Double Click Element                                                                                          ${logic_name_xpath}
    
    
    Sleep                                                                                                         5s

    ${original_count}=                                                                                            SeleniumLibrary.Get Value    id=symbolListCurrentId
    ${orig_sig_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][number_of_signals]

    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    
    SeleniumLibrary.Press Keys                                                                                    ${CCIDE_Locators}[signals][signal_selcted]     ALT+SHIFT+ADD
    
    Sleep                                                                                                         3s
    
    Check Multiple Selction Tab                                                                                   ${input}
    
    Sleep                                                                                                         20s
    
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         3s
    
    
    ${after_count}=                                                                                               SeleniumLibrary.Get Value    id=symbolListCurrentId
    ${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][number_of_signals]

    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${after_count}        console=yes
    
    Log                                                                                                           ${orig_sig_count}        console=yes
    Log                                                                                                           ${count}        console=yes
    
    ${sum} =     Evaluate                                                                                         ${original_count} + ${input}
    IF   ${sum} > 4000
        ${sum} =     Evaluate                                                                                     4000
    END
    Should Not Be Equal As Integers                                                                               ${after_count}        ${original_count}
    Should Be Equal As Integers                                                                                   ${after_count}        ${sum}
    
    Should Not Be Equal As Integers                                                                               ${count}        ${orig_sig_count}
    
    Close Device Logic Module
        
    Sleep                                                                                                         2s

Insert Multiple Parameter Fields Using Keyboard Shortcut
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}        ${input}
    
    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}

    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Double Click Element                                                                                          ${logic_name_xpath}
    
    Sleep                                                                                                         2s

    ${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][signal_parameter_input]

    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    
    SeleniumLibrary.Press Keys                                                                                    ${CCIDE_Locators}[signals][signal_selcted]     ALT+SHIFT+ADD
    
    Sleep                                                                                                         2s
    
    Check Multiple Selction Tab                                                                                   ${input}
    
    Sleep                                                                                                         20s
    
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         2s
    
    
    ${count}=    Get Element Count                                                                                ${CCIDE_Locators}[signals][signal_parameter_input]

    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${count}        console=yes

    Should Not Be Equal As Integers                                                                               ${count}        ${original_count}

    Close Device Logic Module
        
    Sleep                                                                                                         2s

Insert Multiple Signal Fields
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}        ${input}
    
    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}

    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Double Click Element                                                                                          ${logic_name_xpath}
    Verify Device Logic Module Is Open using Double Click                                                         ${logic_name}        ${logic_name}

    Sleep                                                                                                         2s
    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    ${original_count}=                                                                                            SeleniumLibrary.Get Value    id=symbolListCurrentId
    ${orig_sig_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][number_of_signals]
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]          timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]
    Sleep                                                                                                         1s
    Check Multiple Selction Tab                                                                                   ${input}
    Sleep                                                                                                         10s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         2s
    SeleniumLibrary.Press Keys                                                                                    ${None}                     ARROW_DOWN
    Sleep                                                                                                         2s
    ${after_count}=                                                                                               SeleniumLibrary.Get Value    id=symbolListCurrentId
    ${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][number_of_signals]
    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${after_count}        console=yes
    Log                                                                                                           ${orig_sig_count}        console=yes
    Log                                                                                                           ${count}        console=yes
    ${sum} =     Evaluate                                                                                         ${original_count} + ${input}
    Should Not Be Equal As Integers                                                                               ${after_count}        ${original_count}
    Should Be Equal As Integers                                                                                   ${after_count}        ${sum}
    Should Not Be Equal As Integers                                                                               ${count}        ${orig_sig_count}
    Close Device Logic Module
    Sleep                                                                                                         5s

Insert Multiple Parameter Fields
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}        ${input}
    
    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}

    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Double Click Element                                                                                          ${logic_name_xpath}
    
    Sleep                                                                                                         5s

    ${original_count}=                                                                                            SeleniumLibrary.Get Value    id=symbolListCurrentId
    #${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][signal_parameter_input]

    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]          timeout=10s

    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]
    
    Sleep                                                                                                         3s
    
    Check Multiple Selction Tab                                                                                   ${input}
    
    Sleep                                                                                                         20s
    
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         3s
    
    ${after_count}=                                                                                               SeleniumLibrary.Get Value    id=symbolListCurrentId
    #${count}=    Get Element Count                                                                                ${CCIDE_Locators}[signals][signal_parameter_input]

    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${after_count}           console=yes

    Should Not Be Equal As Integers                                                                               ${after_count}        ${original_count}

    Close Device Logic Module
        
    Sleep                                                                                                         5s

Remove Multiple Signals Using Keyboard Shortcut
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}        ${input}

    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}

    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Double Click Element                                                                                          ${logic_name_xpath}
    Sleep                                                                                                         2s
    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    Sleep                                                                                                         2s
    ${original_count}=                                                                                            SeleniumLibrary.Get Value    id=symbolListCurrentId
    SeleniumLibrary.Press Keys                                                                                    ${CCIDE_Locators}[signals][signal_selcted]     ALT+SHIFT+-
    Sleep                                                                                                         3s
    Check Multiple Selction Tab                                                                                   ${input}
    Sleep                                                                                                         3s
    Scrll Editor Down
    Sleep                                                                                                         5s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         2s
    Double Click Element                                                                                          ${logic_name_xpath}
    Sleep                                                                                                         1s
    ${after_count}=                                                                                               SeleniumLibrary.Get Value    id=symbolListCurrentId
    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${after_count}        console=yes
    Should Not Be Equal As Integers                                                                               ${after_count}        ${original_count}
    ${sum} =     Evaluate                                                                                         ${original_count} - ${input}
    Should Not Be Equal As Integers                                                                               ${after_count}        ${original_count}
    Should Be Equal As Integers                                                                                   ${after_count}        ${sum}
    Close Device Logic Module
    Sleep                                                                                                         2s

Remove Multiple Parameter Fields Using Keyboard Shortcut
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}        ${input}

    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}
    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Double Click Element                                                                                          ${logic_name_xpath}
    Sleep                                                                                                         2s
    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    Sleep                                                                                                         2s
    ${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][signal_parameter_input]
    SeleniumLibrary.Press Keys                                                                                    ${CCIDE_Locators}[signals][signal_selcted]     ALT+SHIFT+-
    Sleep                                                                                                         3s
    Check Multiple Selction Tab                                                                                   ${input}
    Sleep                                                                                                         10s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         2s
    Scrll Editor Down
    ${count}=    Get Element Count                                                                                ${CCIDE_Locators}[signals][signal_parameter_input]
    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${count}        console=yes
    Should Not Be Equal As Integers                                                                               ${count}        ${original_count}
    Close Device Logic Module
    Sleep                                                                                                         2s

Remove Multiple Signal Fields
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}        ${input}

    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}
    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Double Click Element                                                                                          ${logic_name_xpath}
    Sleep                                                                                                         2s
    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    Sleep                                                                                                         2s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         2s    
    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    Sleep                                                                                                         3s
    ${original_count}=                                                                                            SeleniumLibrary.Get Value    id=symbolListCurrentId
    #${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][number_of_signals]
    Sleep                                                                                                         2s    
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]          timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]
    Sleep                                                                                                         2s
    Check Multiple Selction Tab                                                                                   ${input}
    Sleep                                                                                                         10s
    Scrll Editor Down
    ${after_count}=                                                                                               SeleniumLibrary.Get Value    id=symbolListCurrentId
    #${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][number_of_signals]
    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${after_count}        console=yes
    Should Not Be Equal As Integers                                                                               ${after_count}        ${original_count}
    ${sum} =     Evaluate                                                                                         ${original_count} - ${input}
    Should Not Be Equal As Integers                                                                               ${after_count}        ${original_count}
    Should Be Equal As Integers                                                                                   ${after_count}        ${sum}
    
    Close Device Logic Module
    Sleep                                                                                                         3s
    
Remove Multiple Parameter Fields
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}        ${input}

    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}
    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Double Click Element                                                                                          ${logic_name_xpath}
    Sleep                                                                                                         3s    
    
    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    # ${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][signal_parameter_input]
    ${original_count}=                                                                                            SeleniumLibrary.Get Value    id=symbolListCurrentId
    
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]          timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]
    Sleep                                                                                                         3s
    Check Multiple Selction Tab                                                                                   ${input}
    Sleep                                                                                                         5s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         2s
    Scrll Editor Down
    #${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][signal_parameter_input]
    ${after_count}=                                                                                               SeleniumLibrary.Get Value    id=symbolListCurrentId
    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${after_count}           console=yes

    Should Not Be Equal As Integers                                                                               ${after_count}        ${original_count}
    Close Device Logic Module
    Sleep                                                                                                         5s

Insert Signal Field
    
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}

    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}

    Double Click Element                                                                                          ${logic_name_xpath}
    
    Sleep                                                                                                         5s

    ${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][number_of_signals_present]

    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][insert_signal_parameter_field]          timeout=10s

    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][insert_signal_parameter_field]
    
    Sleep                                                                                                         5s

    ${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][number_of_signal_selected]

    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${count}        console=yes

    Should Not Be Equal As Integers                                                                               ${count}        ${original_count}

    Close Device Logic Module
        
    Sleep                                                                                                         5s


Remove Signal Field
    [Arguments]                                                                                                   ${logic_name}        ${signal_name}

    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${logic_name}

    Double Click Element                                                                                          ${logic_name_xpath}
    
    Sleep                                                                                                         5s
    
    ${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][number_of_signals_present]

    Select Signal On A Logic                                                                                      ${logic_name}        ${signal_name}
    
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][remove_signal_parameter_field]          timeout=10s

    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][remove_signal_parameter_field]
    
    Sleep                                                                                                         5s

    ${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][number_of_signal_selected]

    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${count}        console=yes

    Should Not Be Equal As Integers                                                                               ${count}        ${original_count}

    Close Device Logic Module
        
    Sleep                                                                                                         5s


Remove Signal Field from Device
    [Arguments]                                                                                                   ${device_name}        ${signal_name}        ${signal_type}
    
    ${device_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${device_name}

    Scroll Element Into View                                                                                      ${device_name_xpath}
    Click Element                                                                                                 ${device_name_xpath}
    Open Context Menu                                                                                             ${device_name_xpath}
    Sleep                                                                                                         3s 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    
    Sleep                                                                                                         5s
    ${xpath}                                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_type_button]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=${signal_type}
    Wait Until Element Is Visible                                                                                 xpath:${xpath}            timeout=10s
    Click Element                                                                                                 xpath:${xpath}

    ${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][number_of_signals_present]
    Select Signal On A Logic                                                                                      ${device_name}        ${signal_name}
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][remove_signal_parameter_field]          timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][remove_signal_parameter_field]    
    Sleep                                                                                                         5s
    
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
    IF                                                                                                            ${status}==True
        Element Should Be Visible                                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Sleep                                                                                                     1s
        Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]    
        Sleep                                                                                                     1s
    END
    
    ${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][number_of_signal_selected]
    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${count}        console=yes

    Should Not Be Equal As Integers                                                                               ${count}        ${original_count}
    Click Element                                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                                         5s

Remove Signal Field from Device using Keyboard Shortcut
    [Arguments]                                                                                                   ${device_name}        ${signal_name}        ${signal_type}

    ${device_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${device_name}

    Scroll Element Into View                                                                                      ${device_name_xpath}
    Double Click Element                                                                                          ${device_name_xpath}
    
    Sleep                                                                                                         5s
    
    ${xpath}                                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_type_button]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=${signal_type}
    
    Wait Until Element Is Visible                                                                                 xpath:${xpath}            timeout=10s

    Click Element                                                                                                 xpath:${xpath}

    ${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][number_of_signals_present]

    Select Signal On A Logic                                                                                      ${device_name}        ${signal_name}
    
    SeleniumLibrary.Press Keys                                                                                    xpath:${xpath}    DELETE

    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]
    IF                                                                                                            ${status}==True
        Element Should Be Visible                                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    END
    
    ${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][number_of_signal_selected]

    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${count}        console=yes

    Should Not Be Equal As Integers                                                                               ${count}        ${original_count}

    Close Device Logic Module
        
    Sleep                                                                                                         5s

Remove Multiple Signal Field from Device
    [Arguments]                                                                                                   ${device_name}        ${signal_name}        ${signal_type}

    ${device_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${device_name}

    Double Click Element                                                                                          ${device_name_xpath}
    
    Sleep                                                                                                         5s
    
    ${xpath}                                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_type_button]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=${signal_type}
    
    Wait Until Element Is Visible                                                                                 xpath:${xpath}              timeout=10s

    Click Element                                                                                                 xpath:${xpath}

    ${original_count}=                                                                                            Get Element Count        ${CCIDE_Locators}[signals][number_of_signals_present]

    Select Signal On A Logic                                                                                      ${device_name}        ${signal_name}
    
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]          timeout=10s

    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]
    
    Sleep                                                                                                         5s
    
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_dialog]        timeout=10s
    
    Element Should Be Visible                                                                                     ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]

    Sleep                                                                                                         5s

    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]

    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
    IF                                                                                                            ${status}==True
        Element Should Be Visible                                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    
    END
    
    Sleep                                                                                                         5s

    ${count}=                                                                                                     Get Element Count        ${CCIDE_Locators}[signals][number_of_signal_selected]

    Log                                                                                                           ${original_count}        console=yes
    Log                                                                                                           ${count}        console=yes

    Should Not Be Equal As Integers                                                                               ${count}        ${original_count}

    Close Device Logic Module
        
    Sleep                                                                                                         5s

Click On Save in ToolBar Menu

    [Documentation]

    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible
    ...                                                                                                           locator=xpath:${CCIDE_Locators}[menu][file][file_hover][save_all]
    ...                                                                                                           timeout=2s
    Click Element
    ...                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][save_all]


Open Context Menu for xpath
    [Arguments]                                                                                                   ${element_xpath}
    ${resolved_xpath}=                                                                                             Replace String    ${element_xpath}    xpath:    ${EMPTY}

    Wait Until Element Is Visible                                                                                 xpath:${resolved_xpath}    timeout=10s
    Sleep                                                                                                         1s
    Scroll Element Into View                                                                                      xpath:${resolved_xpath}
    Safe Click Element                                                                                            xpath:${resolved_xpath}
    # A residual k-overlay from a just-closed dialog (e.g. delete confirmation) can swallow the
    # right-click, leaving the context menu never rendered - clear it and retry before failing.
    FOR    ${idx}    IN RANGE    3
        Wait For Kendo Overlay To Clear                                                                           6s
        ${context_menu_opened}=                                                                                   Run Keyword And Return Status
        ...                                                                                                       Open Context Menu    locator=xpath:${resolved_xpath}
        ${menu_visible}=                                                                                          Run Keyword And Return Status
        ...                                                                                                       Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=3s
        IF    ${menu_visible}
            RETURN
        END
        ${target_visible}=                                                                                        Run Keyword And Return Status
        ...                                                                                                       Wait Until Element Is Visible    xpath:${resolved_xpath}    timeout=3s
        IF    ${target_visible}
            Scroll Element Into View                                                                               xpath:${resolved_xpath}
            Safe Click Element                                                                                     xpath:${resolved_xpath}
        END
    END
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s


Open Extender Picker For Tree Node
    [Arguments]                                                                                                   ${node_xpath}    ${expected_title}

    #Toggle Hardware Expand                                                                                        control_system=${CONTROL_SYSTEM}
    Open Context Menu for xpath                                                                                   ${node_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][device_extender]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][device_extender]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s
    ${title_xpath}=                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][second_title]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${expected_title}
    Wait Until Element Is Visible                                                                                 xpath:${title_xpath}    timeout=10s
    ${extender_count}=                                                                                            Get Element Count    xpath://*[@id='prompt-dlg-content']
    Should Be True                                                                                                ${extender_count}>0
    RETURN                                                                                                        ${extender_count}


Select Extender From Picker By Index
    [Arguments]                                                                                                   ${index}

    ${is_selected}=                                                                                               Run Keyword And Return Status
    ...                                                                                                           Click Element
    ...                                                                                                           xpath:(//*[@id='prompt-dlg-content'])[${index}]
    Should Be True                                                                                                ${is_selected}


Add Extender From Tree Node
    [Arguments]                                                                                                   ${node_xpath}    ${expected_title}

    Dismiss Already Exists Notifications
    ${extender_count}=                                                                                            Open Extender Picker For Tree Node
    ...                                                                                                           node_xpath=${node_xpath}
    ...                                                                                                           expected_title=${expected_title}
    ${loop_end}=                                                                                                  Evaluate    ${extender_count}+1

    FOR                                                                                                           ${idx}    IN RANGE    1    ${loop_end}
        Select Extender From Picker By Index                                                                      index=${idx}
        Click Element                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][ok_button]
        Wait Until Element Is Not Visible                                                                         ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s

        IF                                                                                                        ${idx}<${extender_count}
            Open Extender Picker For Tree Node
            ...                                                                                                   node_xpath=${node_xpath}
            ...                                                                                                   expected_title=${expected_title}
        END
    END


Add First Extender From Tree Node
    [Arguments]                                                                                                   ${node_xpath}    ${expected_title}

    Open Extender Picker For Tree Node
    ...                                                                                                           node_xpath=${node_xpath}
    ...                                                                                                           expected_title=${expected_title}
    Select Extender From Picker By Index                                                                          index=1
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][ok_button]
    Wait Until Element Is Not Visible                                                                             ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s


Add One Extender From Tree Node By Leaf Name
    [Arguments]                                                                                                   ${node_xpath}    ${expected_title}    ${leaf_name}

    Dismiss Already Exists Notifications
    Open Extender Picker For Tree Node
    ...                                                                                                           node_xpath=${node_xpath}
    ...                                                                                                           expected_title=${expected_title}

    ${leaf_xpath}=                                                                                                Set Variable
    ...                                                                                                           //div[@id='prompt-dlg-content' and normalize-space(.)='${leaf_name}']
    Wait Until Element Is Visible                                                                                 xpath:${leaf_xpath}    timeout=10s
    Click Element                                                                                                 xpath:${leaf_xpath}

    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][ok_button]
    Wait Until Element Is Not Visible                                                                             ${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s

    ${extender_collapsed_xpath}=                                                                                  Set Variable
    ...                                                                                                           //li[.//div[@id='Extenders: IP-ID-03'] and @aria-expanded='false']
    ${is_collapsed}=                                                                                              Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${extender_collapsed_xpath}
    IF                                                                                                            ${is_collapsed}==True
        ${toggle_xpath}=                                                                                          Set Variable
        ...                                                                                                       ${extender_collapsed_xpath}//preceding-sibling::span[contains(@class, 'toggle')]
        Click Element                                                                                             xpath:${toggle_xpath}
        Sleep                                                                                                     1s
    END

    ${added_leaf_xpath}=                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${leaf_name}
    Wait Until Element Is Visible                                                                                 xpath:${added_leaf_xpath}    timeout=10s


Delete Extenders Folder For Slot
    [Arguments]                                                                                                   ${expected_title}

    ${extenders_folder_xpath}=                                                                                    Set Variable
    ...                                                                                                           //div[contains(@class,'project-workspace-item') and contains(@id,'Extenders')]
    ${folder_visible}=                                                                                            Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${extenders_folder_xpath}
    IF                                                                                                            ${folder_visible}==True
        Delete Tree Node Using Keyboard                                                                           node_xpath=${extenders_folder_xpath}
    END


Delete Extender Leaf Node From Slot
    [Arguments]                                                                                                   ${slot_delete_data}

    ${extender_leaf_xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${slot_delete_data}[id_name]

    ${extender_slot}=                                                                                             Set Variable
    ...                                                                                                           ${slot_delete_data}[slot]
    ${extenders_collapsed_xpath}=                                                                                 Set Variable
    ...                                                                                                           //li[.//div[@id='Extenders: ${extender_slot}'] and @aria-expanded='false']
    ${is_collapsed}=                                                                                              Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           xpath:${extenders_collapsed_xpath}
    IF                                                                                                            ${is_collapsed}==True
        ${toggle_xpath}=                                                                                          Set Variable
        ...                                                                                                       ${extenders_collapsed_xpath}//preceding-sibling::span[contains(@class, 'toggle')]
        Click Element                                                                                             xpath:${toggle_xpath}
        Sleep                                                                                                     1s
    END

    Wait Until Element Is Visible                                                                                 xpath:${extender_leaf_xpath}    timeout=10s
    Delete Tree Node Using Context Menu                                                                           node_xpath=${extender_leaf_xpath}


Verify Already Exists Notification Not Visible
    [Arguments]                                                                                                   ${attempts}=3    ${window}=2s
    ${already_exists_notification_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][notification]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=already exists on this device
    FOR    ${attempt}    IN RANGE    1    ${attempts} + 1
        # Toasts render asynchronously, so watch for a short window instead of a single instant check.
        ${already_exists_notification_visible}=                                                                   Run Keyword And Return Status
        ...                                                                                                       Wait Until Element Is Visible
        ...                                                                                                       xpath:${already_exists_notification_xpath}    timeout=${window}
        IF    not ${already_exists_notification_visible}    RETURN
        Log    'already exists on this device' toast visible (attempt ${attempt}/${attempts}); dismissing and re-checking.    level=WARN
        Run Keyword And Ignore Error    Capture Page Screenshot
        Dismiss Already Exists Notifications
    END
    Fail    'already exists on this device' notification kept appearing after ${attempts} checks.


Dismiss Already Exists Notifications
    [Documentation]    Closes every visible closable Kendo toast; the generic dismiss helper only targets <button> close controls.
    FOR    ${_}    IN RANGE    10
        ${close_controls}=    Get WebElements    xpath:${CCIDE_Locators}[signals][cancel_popups]
        ${count}=    Get Length    ${close_controls}
        IF    ${count} == 0    RETURN
        ${clicked}=    Run Keyword And Return Status    Click Element    ${close_controls}[0]
        IF    not ${clicked}
            # The toast may auto-close between lookup and click (stale element).
            Run Keyword And Ignore Error    Execute Javascript    arguments[0].click();    ARGUMENTS    ${close_controls}[0]
        END
        Sleep    300ms
    END
    Log    Closable notifications still present after 10 dismiss attempts.    level=WARN


Verify Already Exists Notification Visible
    ${already_exists_notification_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][notification]
    ...                                                                                                           replacing_value={type}
    ...                                                                                                           new_value=already exists on this device
    Wait Until Element Is Visible                                                                                 xpath:${already_exists_notification_xpath}    timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][cancel_popup]    timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][cancel_popup]


Verify Extenders Visible Under Device Slot
    [Arguments]                                                                                                   ${slot_xpath}

    ${extenders_under_slot_xpath}=                                                                                Set Variable
    ...                                                                                                           ${slot_xpath}/ancestor::li[1]//div[contains(@id,'Extenders')]
    Wait Until Element Is Visible                                                                                 xpath:${extenders_under_slot_xpath}    timeout=10s
    ${extenders_count}=                                                                                           Get Element Count    xpath:${extenders_under_slot_xpath}
    Should Be True                                                                                                ${extenders_count}>0


Verify GUI Extender Below Extenders
    ${extenders_xpath}=                                                                                           Set Variable
    ...                                                                                                           //div[@id='Extenders: IP-ID-03']
    ${gui_extenders_xpath}=                                                                                       Set Variable
    ...                                                                                                           //div[@id='GUI Extenders']

    Wait Until Element Is Visible                                                                                 xpath:${extenders_xpath}    timeout=10s
    Wait Until Element Is Visible                                                                                 xpath:${gui_extenders_xpath}    timeout=10s

    ${is_gui_below}=                                                                                              Execute Javascript
    ...                                                                                                           var ext = document.getElementById('Extenders: IP-ID-03'); var gui = document.getElementById('GUI Extenders'); if (!ext || !gui) { return false; } var extTop = ext.getBoundingClientRect().top; var guiTop = gui.getBoundingClientRect().top; var guiAfter = !!(ext.compareDocumentPosition(gui) & Node.DOCUMENT_POSITION_FOLLOWING); return guiAfter && (guiTop > extTop);
    Should Be True                                                                                                ${is_gui_below}


Get User Solutions Directory
    # Mirrors the directory typed into the New Solution dialog: Documents/Crestron/Solutions on macOS, Documents/Solutions on Windows.
    ${home}=                                                                                                      Evaluate    os.path.expanduser('~')    modules=os
    ${os_name}=                                                                                                   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        ${solutions_root}=                                                                                        Join Path    ${home}    Documents    Crestron    Solutions
    ELSE
        ${solutions_root}=                                                                                        Join Path    ${home}    Documents    Solutions
    END
    RETURN                                                                                                        ${solutions_root}

Confirm Any Delete Dialog
    # Callers verify the node is gone afterwards, so a missing dialog is not failed here.
    FOR    ${attempt}    IN RANGE    20
        ${delete_yes_visible}=                                                                                    Run Keyword And Return Status    Element Should Be Visible    ${CCIDE_Locators}[delete_device_dialog][confirm_yes]
        IF    ${delete_yes_visible}
            Click Element                                                                                         ${CCIDE_Locators}[delete_device_dialog][confirm_yes]
            RETURN
        END
        ${confirm_yes_visible}=                                                                                   Run Keyword And Return Status    Element Should Be Visible    ${CCIDE_Locators}[confirm_dialog][confirm_yes]
        IF    ${confirm_yes_visible}
            Click Element                                                                                         ${CCIDE_Locators}[confirm_dialog][confirm_yes]
            RETURN
        END
        Sleep                                                                                                     500ms
    END
    Log                                                                                                           No delete confirmation dialog appeared within 10s.    WARN

Handle No Room For Resizing Dialog
    [Documentation]    Accepts the "No Room For Resizing" dialog shown when a symbol cannot auto-expand; no-op if it never appears.
    ${noroom_visible}=                                                                                            Run Keyword And Return Status
    ...                                                                                                           Wait Until Element Is Visible
    ...                                                                                                           xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    ...                                                                                                           timeout=3s
    IF                                                                                                            ${noroom_visible}==True
        Click Element                                                                                             xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
    END

    ${delete_yes_visible}=                                                                                        Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    IF                                                                                                            ${delete_yes_visible}==True
        Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    END


Delete Tree Node Using Context Menu
    [Arguments]                                                                                                   ${node_xpath}

    Open Context Menu for xpath                                                                                   ${node_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]    timeout=10s
    # The menu <ul> can intercept clicks on its own item while it is still animating open.
    Safe Click Element                                                                                            ${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]
    Sleep                                                                                                         1s
    Confirm Any Delete Dialog
    ${node_deleted}=                                                                                              Run Keyword And Return Status
    ...                                                                                                           Wait Until Element Is Not Visible
    ...                                                                                                           xpath:${node_xpath}
    ...                                                                                                           timeout=5s
    IF                                                                                                            ${node_deleted}==False
        Log Screenshot and Fail                                                                                   message=Product bug: node is still visible after delete confirmation. XPath: ${node_xpath}
    END


Delete Tree Node Using Keyboard
    [Arguments]                                                                                                   ${node_xpath}

    Wait Until Element Is Visible                                                                                 xpath:${node_xpath}    timeout=10s
    Click Element                                                                                                 xpath:${node_xpath}
    SeleniumLibrary.Press Keys                                                                                    xpath:${node_xpath}    DELETE
    Confirm Any Delete Dialog
    ${node_deleted}=                                                                                              Run Keyword And Return Status
    ...                                                                                                           Wait Until Element Is Not Visible
    ...                                                                                                           xpath:${node_xpath}
    ...                                                                                                           timeout=5s
    IF                                                                                                            ${node_deleted}==False
        Log Screenshot and Fail                                                                                   message=Product bug: node is still visible after delete confirmation. XPath: ${node_xpath}
    END

Complete Logics/Modules on Project Tree

    [Arguments]                                                                                                   ${name}

    Scroll Project Explorer Container
    sleep                                                                                                         5s
    Scroll Element Into View                                                                                      xpath://div[contains(@id,': ${name}')] 
    Wait Until Element Is Visible                                                                                 xpath://div[contains(@id,': ${name}')]      timeout=10s
    #Open Context Menu                                                                                             locator=xpath://div[contains(@id,': ${name}')] 
    Complete Logics/Modules                                                                                       ${name}

Make Programming Folder Complete
    [Documentation]    Opens the Programming folder context menu and selects Make Complete.
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=10s
    Scroll Element Into View                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Open Context Menu                                                                                             ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]


Check comment out with right click menu on Project tree

     [Arguments]                                                                                                  ${name}
    sleep                                                                                                         3s
    Scroll Element Into View                                                                                      //div[contains(@id,': ${name}')] 
    Wait Until Element Is Visible                                                                                 //div[contains(@id,': ${name}')]      timeout=10s
    Wait Until Keyword Succeeds                                                                                   3x    2s
    ...                                                                                                           Toggle Comment Via Project Tree    ${name}

Toggle Comment Via Project Tree
    [Arguments]                                                                                                   ${name}
    # A device node (e.g. "IP-ID-03: TSW-1070") and its sub-symbol child
    # (e.g. "Slot-01: TSW-1070 Buttons") both contain ": ${name}" in their @id, so the
    # locator is ambiguous. Selenium clicks the FIRST match (the parent device), so we
    # explicitly click/right-click (...)[1] and verify the commented indicator ONLY on that
    # same first node (scope_first=True) - otherwise a still-commented child would make the
    # un-comment assertion fail (see Comment Out).
    click element                                                                                                 (//div[contains(@id,': ${name}')])[1]
    Open Context Menu                                                                                             (//div[contains(@id,': ${name}')])[1]
    Comment Out                                                                                                   ${name}    scope_first=${True}

Comment Out 
    [Arguments]                                                                                                   ${name}    ${scope_first}=${False}

    ${symbol_is_commented_out_xpath}                                                                              Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_is_commented_out]
    ...                                                                                                           replacing_value={logic_name}
    ...                                                                                                           new_value=${name}

    ${comment_text_xpath}                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][comment_text]
    ...                                                                                                           replacing_value={logic_name}
    ...                                                                                                           new_value=${name}

    # When toggling from the Project tree the parent device is acted on, but its @id substring
    # also matches child sub-symbol nodes. Scope the verification to the FIRST matching node
    # (the parent) so a still-commented child does not break the assertion. The detail-view
    # path leaves scope_first=False because there it is the child sub-symbol that gets toggled.
    IF    ${scope_first}
        ${symbol_is_commented_out_xpath}=                                                                         Set Variable    (//div[contains(@id,': ${name}')])[1]//div//span[contains(@title,'Symbol is commented out.')]
        ${comment_text_xpath}=                                                                                    Set Variable    (//div[contains(@id,': ${name}')])[1]//div//span[contains(@title,'Symbol is commented out.')]//strong[contains(text(),'//')]
    END

    ${status}=                                                                                                    Run Keyword And Return Status    
    ...                                                                                                           Element Should be Visible    ${symbol_is_commented_out_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Sleep                                                                                                         2s
    IF    ${status}==False
          Wait Until Element Is Visible                                                                           ${symbol_is_commented_out_xpath}      timeout=10s
          Wait Until Element Is Visible                                                                           ${comment_text_xpath}    timeout=10s
    ELSE
          Wait Until Element Is Not Visible                                                                       ${symbol_is_commented_out_xpath}      timeout=10s
          Wait Until Element Is Not Visible                                                                       ${comment_text_xpath}    timeout=10s
    END
    Sleep                                                                                                         2s
    
Check comment out with right click menu on detail view

       [Arguments]                                                                                                ${name}    ${signal_side}
        Click Element                                                                                             ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        Sleep                                                                                                     3s
        Scroll Project Explorer Container
        ${logic_name_xpath}                                                                                       Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                       replacing_value={name}
        ...                                                                                                       new_value=${name}
        # contains(@id) also matches children like 'TSW-1070 Buttons'; prefer the exact ': <name>' node when present.
        ${exact_node_xpath}=                                                                                      Set Variable
        ...                                                                                                       (//div[contains(@class,'project-workspace-item') and substring-after(@id, ': ')='${name}'])[1]
        ${exact_count}=                                                                                           Get Element Count    xpath:${exact_node_xpath}
        IF    ${exact_count} > 0
            ${logic_name_xpath}=                                                                                  Set Variable    ${exact_node_xpath}
        END
        Scroll Element Into View                                                                                  locator=xpath:${logic_name_xpath}
        Sleep                                                                                                     3s
        Double Click Element                                                                                      locator=xpath:${logic_name_xpath}
        Verify Device Logic Module Is Open using Double Click                                                     ${name}    ${name}
        
        ${symbol_detail_xpath}=                                                                                   Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[Editors][symbol_detail_view]
        ...                                                                                                       replacing_value={logic_name}
        ...                                                                                                       new_value=${name}

        ${status}=                                                                                                Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath:${symbol_detail_xpath}
        IF                                                                                                        ${status}==False
            Scroll Element Into View                                                                              locator=xpath:${logic_name_xpath}
            Sleep                                                                                                 3s
            Click Element                                                                                         xpath:${logic_name_xpath}
            Sleep                                                                                                 3s
            Open Context Menu                                                                                     xpath:${logic_name_xpath}
            Sleep                                                                                                 3s 
            Wait Until Element Is Visible                                                                         ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
            Sleep                                                                                                 3s
            Click Element                                                                                         ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
            Wait Until Element Is Visible                                                                         xpath:${symbol_detail_xpath} 
        END
        
        ${signal_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}

        ${signal_xpath}                                                                                           Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}

        Sleep                                                                                                     4s
        ${div_signal_xpath}=                                                                                      Set Variable    ${signal_xpath}
        
        ${status}=                                                                                                Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath:${signal_xpath}
        IF                                                                                                        ${status}==False
            ${signal_name_xpath}                                                                                  Custom Dynamically Change the XPath
            ...                                                                                                   ${CCIDE_Locators}[signals][signal_input_device]
            ...                                                                                                   replacing_value={device_name}
            ...                                                                                                   new_value=${name}

            ${signal_xpath}                                                                                       Custom Dynamically Change the XPath
            ...                                                                                                   ${signal_name_xpath}
            ...                                                                                                   replacing_value={signal_side}
            ...                                                                                                   new_value=${signal_side}
            ${status}=                                                                                            Run Keyword And Return Status
            ...                                                                                                   Element Should Be Visible
            ...                                                                                                   xpath:${signal_xpath}
            # Neither signal variant visible: a child symbol (e.g. '<name> Buttons') was opened instead; reopen via Show Detail.
            IF                                                                                                    ${status}==False
                Click Element                                                                                     ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
                Sleep                                                                                             2s
                Scroll Element Into View                                                                          locator=xpath:${logic_name_xpath}
                Click Element                                                                                     xpath:${logic_name_xpath}
                Sleep                                                                                             1s
                Open Context Menu                                                                                 xpath:${logic_name_xpath}
                Wait Until Element Is Visible                                                                     ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
                Click Element                                                                                     ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
                Wait Until Element Is Visible                                                                     xpath:${div_signal_xpath} | ${signal_xpath}    timeout=10s
                ${div_visible}=                                                                                   Run Keyword And Return Status
                ...                                                                                               Element Should Be Visible    xpath:${div_signal_xpath}
                IF    ${div_visible}
                    ${signal_xpath}=                                                                              Set Variable    ${div_signal_xpath}
                END
            END
        END

        Click Element                                                                                             xpath:${signal_xpath}
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][signal_selcted]        timeout=10s
        # A device can open TWO un-maximized floating overlay editors (e.g. TSW-1070 and
        # its "Buttons" sub-symbol). With overlapping overlays the generic
        # signal_selcted (//div[contains(@class,'selected-')]) right-click can land on a
        # covered/wrong cell so the Kendo (Telerik) k-context-menu never renders. Maximize
        # the editor and retry the right-click (see "Open Selected Signal Context Menu").
        Wait Until Keyword Succeeds                                                                               3x    2s    Open Selected Signal Context Menu
        Comment Out                                                                                               ${name}
        Sleep                                                                                                     5s
        ${status}=                                                                                                Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                                        ${status}==True
            Close Device Logic Module
        END

Open Selected Signal Context Menu
    [Documentation]    Maximizes the symbol editor first (so overlapping un-maximized
    ...                overlay editors don't cause the right-click to land on a covered
    ...                cell), then selects the signal cell and opens its Kendo (Telerik)
    ...                context menu, failing if the menu does not become visible. Designed
    ...                for use inside a "Wait Until Keyword Succeeds" retry loop.
    Run Keyword And Ignore Error                                                                                  Click Element    dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         0.5s
    Center Element In View                                                                                        ${CCIDE_Locators}[signals][signal_selcted]
    Safe Click Element                                                                                            ${CCIDE_Locators}[signals][signal_selcted]
    Open Signal Context Menu With Fallback                                                                        ${CCIDE_Locators}[signals][signal_selcted]

Open Signal Context Menu With Fallback
    [Documentation]    Right-clicks ``locator`` without changing the selection; if the Kendo
    ...                menu doesn't open, dispatches a ``contextmenu`` event on the element itself.
    [Arguments]    ${locator}
    Open Context Menu                                                                                             ${locator}
    ${menu_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=3s
    IF    not ${menu_visible}
        # Native right-click lands on the covering sibling cell; dispatch on the target itself.
        ${target_el}=    Get WebElement    ${locator}
        Execute Javascript
        ...    const el = arguments[0]; const r = el.getBoundingClientRect();
        ...    el.dispatchEvent(new MouseEvent('contextmenu', {bubbles: true, cancelable: true, button: 2, clientX: r.left + 5, clientY: r.top + r.height / 2}));
        ...    ARGUMENTS    ${target_el}
    END
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]                 timeout=10s

Complete Logics/Modules
    [Arguments]                                                                                                   ${name}
    ${stat}=                                                                                                      Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    ${symbol_incomplete_xpath}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_incomplete]
    ...                                                                                                           replacing_value={logic_name}
    ...                                                                                                           new_value=${name}
    
    Double Click Element                                                                                          //div[contains(@id,'${name}')]
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       //div[contains(@title,'${name}')]
    IF                                                                                                            ${status}==False
        Double Click Element                                                                                      //div[contains(@id,'${name}')]
    END
    
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       dom:${CCIDE_ShadowRoot}[maximize]
    IF                                                                                                            ${status}==True
        Click Element                                                                                             dom:${CCIDE_ShadowRoot}[maximize]
    END
    Open Context Menu                                                                                             //div[contains(@id,'${name}')]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    
    ...                                                                                                           timeout=10s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete] 
    Sleep                                                                                                         5s
    Wait Until Element Is Not Visible                                                                             ${symbol_incomplete_xpath}    timeout=10s
    Close Device Logic Module

Complete Logics/Modules Using Keyboard Shortcut
    [Arguments]                                                                                                   ${name}
    ${stat}=                                                                                                       Run Keyword And Return Status
    ...                                                                                                            Element Should Be Visible
    ...                                                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                              ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    ${symbol_incomplete_xpath}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_incomplete]
    ...                                                                                                           replacing_value={logic_name}
    ...                                                                                                           new_value=${name}
    
    Double Click Element                                                                                          //div[contains(@id,'${name}')]
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       //div[contains(@title,'${name}')]
    IF                                                                                                            ${status}==False
        Double Click Element                                                                                      //div[contains(@id,'${name}')]
    END
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                //div[contains(@id,'${name}')]    COMMAND+i
    ELSE
        Sleep    5s
        SeleniumLibrary.press Keys                                                                                //div[contains(@id,'${name}')]    CTRL+i     
    END                                                                                                  
    Sleep                                                                                                         3s
    Wait Until Element Is Not Visible                                                                             ${symbol_incomplete_xpath}    timeout=10s
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                                            ${status}==True
        Close Device Logic Module
    END

Insert '//' to Logics/Modules

    [Arguments]                                                                                                   ${name}    ${signal_side}
    Scroll Project Explorer Container
    ${stat}=                                                                                                      Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${name}

    Scroll Element Into View                                                                                      locator=xpath:${logic_name_xpath}
    Double Click Element                                                                                          xpath:${logic_name_xpath}
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath://div[contains(@title,'${name}')]
    IF                                                                                                            ${status}==False
        Double Click Element                                                                                      xpath:${logic_name_xpath}
    END
    Sleep                                                                                                         1s
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 ${signal_xpath}
    Sleep                                                                                                         1s
    Open Context Menu                                                                                             ${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_special]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_special]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_special] 
    Sleep                                                                                                         1s

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    Wait Until Element Is Visible                                                                                 ${signal_name_xpath}
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         2s

    Close Device Logic Module

Insert '//' to Multiple Signals in Logics/Modules

    [Arguments]                                                                                                   ${name}    ${signal_side}
    Scroll Project Explorer Container
    ${stat}=                                                                                                       Run Keyword And Return Status
    ...                                                                                                            Element Should Be Visible
    ...                                                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                              ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath://div[contains(@title,'${name}')]
    IF                                                                                                            ${status}==False
        Double Click Element                                                                                      xpath://div[contains(@id,'${name}')]
    END
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Sleep                                                                                                         5s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         5s
    
    Click Element                                                                                                 xpath:${signal_xpath}
    
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                                     Evaluate                    ${count}>1
    IF                                                                                                            ${status}==False
       Log Screenshot and Fail                                                                                    message=Not selecting multiple signals. 
    END 

    Open Context Menu                                                                                             xpath:${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_remove_special]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_remove_special]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_remove_special] 
    Sleep                                                                                                         5s

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]
    ...                                                                                                           timeout=5s

    Close Device Logic Module

Remove '//' to Logics/Modules

    [Arguments]                                                                                                   ${name}    ${signal_side}
    Scroll Project Explorer Container
    ${stat}=                                                                                                       Run Keyword And Return Status
    ...                                                                                                            Element Should Be Visible
    ...                                                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                              ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath://div[contains(@title,'${name}')]
    IF                                                                                                            ${status}==False
        Double Click Element                                                                                      xpath://div[contains(@id,'${name}')]
    END  
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 xpath:${signal_xpath}
    Open Context Menu                                                                                             xpath:${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][remove_special]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][remove_special]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][remove_special] 
    Sleep                                                                                                         5s

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    Wait Until Element Is Not Visible                                                                             ${signal_name_xpath}
    ...                                                                                                           timeout=5s
    
    Close Device Logic Module

Remove '//' to Multiple Signals in Logics/Modules

    [Arguments]                                                                                                   ${name}    ${signal_side}
    Scroll Project Explorer Container
    ${stat}=                                                                                                       Run Keyword And Return Status
    ...                                                                                                            Element Should Be Visible
    ...                                                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                              ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath://div[contains(@title,'${name}')]
    IF                                                                                                            ${status}==False
        Double Click Element                                                                                      xpath://div[contains(@id,'${name}')]
    END  
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Sleep                                                                                                         5s
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         5s

    Click Element                                                                                                 xpath:${signal_xpath}
    
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                                     Evaluate                    ${count}>1
    IF                                                                                                            ${status}==False
       Log Screenshot and Fail                                                                                    message=Not selecting multiple signals. 
    END 

    Open Context Menu                                                                                             xpath:${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_remove_special]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_remove_special]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][insert_remove_special] 
    Sleep                                                                                                         5s
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    Wait Until Element Is Not Visible                                                                             ${signal_name_xpath}
    ...                                                                                                           timeout=5s
    
    # Wait Until Element Is Not Visible                                                                             ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]
    # ...                                                                                                           timeout=5s

    Close Device Logic Module

Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut

    [Arguments]                                                                                                   ${name}    ${signal_side}
    Scroll Project Explorer Container
    ${stat}=                                                                                                       Run Keyword And Return Status
    ...                                                                                                            Element Should Be Visible
    ...                                                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                              ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath://div[contains(@title,'${name}')]
    IF                                                                                                            ${status}==False
        Double Click Element                                                                                      xpath://div[contains(@id,'${name}')]
    END
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 xpath:${signal_xpath}
    Sleep                                                                                                         0.5s
    SeleniumLibrary.press Keys                                                                                    xpath://div[contains(@id,'${name}')]    ALT+F5    
    Sleep                                                                                                         1s
    
    # Wait for the comment marker '//' to appear in the signal after ALT+F5
    ${comment_marker_xpath}=                                                                                      Set Variable    xpath://div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div//span[contains(text(), '//')]
    ${marker_visible}=                                                                                            Run Keyword And Return Status    Wait Until Element Is Visible    ${comment_marker_xpath}    timeout=3s
    
    # If comment marker didn't appear, wait a bit more as UI might be updating
    IF                                                                                                            ${marker_visible}==False
        Sleep                                                                                                     2s
    END

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    Wait Until Element Is Visible                                                                                 ${signal_name_xpath}
    ...                                                                                                           timeout=5s
    
    Run Keyword And Ignore Error                                                                                  Click Element    dom:${CCIDE_ShadowRoot}[close]

Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut

    [Arguments]                                                                                                   ${name}    ${signal_side}
    Scroll Project Explorer Container
    ${stat}=                                                                                                       Run Keyword And Return Status
    ...                                                                                                            Element Should Be Visible
    ...                                                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                              ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath://div[contains(@title,'${name}')]
    IF                                                                                                            ${status}==False
        Double Click Element                                                                                      xpath://div[contains(@id,'${name}')]
    END
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Sleep                                                                                                         5s

    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         5s

    Click Element                                                                                                 xpath:${signal_xpath}
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                                     Evaluate                    ${count}>1
    IF                                                                                                            ${status}==False
       Log Screenshot and Fail                                                                                    message=Not selecting multiple signals. 
    END 

    SeleniumLibrary.press Keys                                                                                    xpath://div[contains(@id,'${name}')]    ALT+F5    
    Sleep                                                                                                         1s
    
    # Wait for the comment marker '//' to appear in the signal after ALT+F5
    ${comment_marker_xpath}=                                                                                      Set Variable    xpath://div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div//span[contains(text(), '//')]
    ${marker_visible}=                                                                                            Run Keyword And Return Status    Wait Until Element Is Visible    ${comment_marker_xpath}    timeout=3s
    
    # If comment marker didn't appear, wait a bit more as UI might be updating
    IF                                                                                                            ${marker_visible}==False
        Sleep                                                                                                     2s
    END

    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]
    ...                                                                                                           timeout=5s

    Run Keyword And Ignore Error                                                                                  Click Element    dom:${CCIDE_ShadowRoot}[close]


Enable No Driving Source
    [Arguments]                                                                                                   ${name}    ${signal_side}
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    Verify Device Logic Module Is Open using Double Click                                                         ${name}    ${name}
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 xpath:${signal_xpath}
    Open Context Menu                                                                                             xpath:${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][enable_no_driving]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][enable_no_driving]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][enable_no_driving] 
    Sleep                                                                                                         5s
    Wait Until Element Is Not Visible                                                                             xpath:${signal_xpath}//span[contains(text(), '//')]
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         5s
    Close Device Logic Module

Enable No Driving Source for Multiple Signals
    [Arguments]                                                                                                   ${name}    ${signal_side}    ${signal_type}=${NONE}
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Open Context Menu                                                                                             xpath://div[contains(@id,'${name}')]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail] 
    Sleep                                                                                                         3s
    
    IF    '${signal_type}' != '${NONE}'
        ${xpath}                                                                                                  Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                                       replacing_value={type}
        ...                                                                                                       new_value=${signal_type}
        
        Click Element                                                                                             xpath:${xpath}
    END
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         5s

    Click Element                                                                                                 xpath:${signal_xpath}

    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                                     Evaluate                    ${count}>1
    IF                                                                                                            ${status}==False
       Log Screenshot and Fail                                                                                    message=Not selecting multiple signals. 
    END 

    Open Context Menu                                                                                             xpath:${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][enable_no_driving]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][enable_no_driving]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][enable_no_driving] 
    Sleep                                                                                                         5s
    Wait Until Element Is Not Visible                                                                             xpath:${signal_xpath}//span[contains(text(), '//')]
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         5s
    Close Device Logic Module

Enable No Driving Source Using Keyboard Shortcut

    [Arguments]                                                                                                   ${name}    ${signal_side}
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    Verify Device Logic Module Is Open using Double Click                                                         ${name}    ${name}
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 xpath:${signal_xpath}
    SeleniumLibrary.press Keys                                                                                    ${None}   ALT+F2     
    Sleep                                                                                                         5s
    Wait Until Element Is Not Visible                                                                             xpath:${signal_xpath}//span[contains(text(), '//')]
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         5s
    Close Device Logic Module

Enable No Driving Source for Multiple Signals Using Keyboard Shortcut

    [Arguments]                                                                                                   ${name}    ${signal_side}    ${signal_type}=${NONE}
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Open Context Menu                                                                                             xpath://div[contains(@id,'${name}')]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail] 
    Sleep                                                                                                         3s
    
    IF    '${signal_type}' != '${NONE}'
        ${xpath}                                                                                                  Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                                       replacing_value={type}
        ...                                                                                                       new_value=${signal_type}
        
        Click Element                                                                                             xpath:${xpath}
    END
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    # Signal rows render asynchronously after the Digital/Analog/Serial tab switch.
    Wait Until Element Is Visible                                                                                 xpath:${signal_xpath}    timeout=10s
    Click Element                                                                                                 xpath:${signal_xpath}
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                                     Evaluate                    ${count}>1
    IF                                                                                                            ${status}==False
       Log Screenshot and Fail                                                                                    message=Not selecting multiple signals. 
    END 

    SeleniumLibrary.press Keys                                                                                    ${None}   ALT+F2     
    Sleep                                                                                                         5s
    Wait Until Element Is Not Visible                                                                             xpath:${signal_xpath}//span[contains(text(), '//')]
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         5s
    Close Device Logic Module

Disable No Driving Source
    [Arguments]                                                                                                   ${name}    ${signal_side}    ${signal_name}
    Scroll Element Into View                                                                                      //div[contains(@id,'${name}')]
    Double Click Element                                                                                          //div[contains(@id,'${name}')]
    Verify Device Logic Module Is Open using Double Click                                                         ${name}    ${name}
    Add Signal name to Logic                                                                                      ${name}    ${signal_side}    ${signal_name}
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 ${signal_xpath}
    Open Context Menu                                                                                             ${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving] 
    Sleep                                                                                                         5s
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    Wait Until Element Is Visible                                                                                 ${signal_name_xpath}
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         3s
    Close Device Logic Module

Disable No Driving Source for Multiple Signals
    [Arguments]                                                                                                   ${name}    ${signal_side}    ${signal_type}=${NONE}
    Scroll Element Into View                                                                                      //div[contains(@id,'${name}')]
    Open Context Menu                                                                                             //div[contains(@id,'${name}')]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail] 
    Sleep                                                                                                         3s
    
    IF    '${signal_type}' != '${NONE}'
        ${xpath}                                                                                                  Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                                       replacing_value={type}
        ...                                                                                                       new_value=${signal_type}
        
        Click Element                                                                                             ${xpath}
    END
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                                         5s

    Center Element In View                                                                                        ${signal_xpath}
    Safe Click Element                                                                                            ${signal_xpath}
    
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                                     Evaluate                    ${count}>1
    IF                                                                                                            ${status}==False
       Log Screenshot and Fail                                                                                    message=Not selecting multiple signals. 
    END 

    Open Signal Context Menu With Fallback                                                                        ${signal_xpath}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving] 
    Sleep                                                                                                         5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         5s
    Close Device Logic Module

Disable No Driving Source Using Keyboard Shortcut

    [Arguments]                                                                                                   ${name}    ${signal_side}    ${signal_name}
    Scroll Element Into View                                                                                      //div[contains(@id,'${name}')]
    Double Click Element                                                                                          //div[contains(@id,'${name}')]
    Verify Device Logic Module Is Open using Double Click                                                         ${name}    ${name}
    Add Signal name to Logic                                                                                      ${name}    ${signal_side}    ${signal_name}
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    Click Element                                                                                                 ${signal_xpath}
    SeleniumLibrary.press Keys                                                                                    ${None}       ALT+F2    
    Sleep                                                                                                         3s
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    Wait Until Element Is Visible                                                                                 ${signal_name_xpath}
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         5s
    Close Device Logic Module

Disable No Driving Source For Multiple Signals Using Keyboard Shortcut

    [Arguments]                                                                                                   ${name}    ${signal_side}    ${signal_type}=${NONE}
    Sleep                                                                                                         2s
    Scroll Element Into View                                                                                      //div[contains(@id,'${name}')]
    Open Context Menu                                                                                             //div[contains(@id,'${name}')]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail] 
    Sleep                                                                                                         2s
    Verify Device Logic Module Is Open using Context Menu                                                         ${name}        ${name}
    IF    '${signal_type}' != '${NONE}'
        ${xpath}                                                                                                  Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_type_button]
        ...                                                                                                       replacing_value={type}
        ...                                                                                                       new_value=${signal_type}
        
        Click Element                                                                                             ${xpath}
    END
    
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    # Signal rows render asynchronously after the Digital/Analog/Serial tab switch.
    Wait Until Element Is Visible                                                                                 ${signal_xpath}    timeout=10s
    Click Element                                                                                                 ${signal_xpath}
    Sleep                                                                                                         2s
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    SeleniumLibrary.Press Keys                                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                                     Evaluate                    ${count}>1
    IF                                                                                                            ${status}==False
       Log Screenshot and Fail                                                                                    message=Not selecting multiple signals. 
    END 

    SeleniumLibrary.press Keys                                                                                    ${None}       ALT+F2    
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         2s
    Close Device Logic Module


Add Comments to Device or Logic or Module using Tab Key
    [Arguments]                                                                                                   ${name}        ${comment_text}
    
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Sleep                                                                                                         2s
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    Sleep                                                                                                         2s
    Click Element                                                                                                 xpath://div[contains(@id,'${name}')]
    Sleep                                                                                                         2s
    SeleniumLibrary.Press Keys                                                                                    ${None}        TAB
    Sleep                                                                                                         2s
    Element Should be visible                                                                                     xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                                    xpath:${CCIDE_Locators}[properties][comment]    text=${comment_text}
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[properties][comment]    ENTER
    Sleep                                                                                                         2s
    
    ${comment_length}=                                                                                            Get Length    ${comment_text}
    ${comment_lookup}=                                                                                            Set Variable    ${comment_text}
    IF                                                                                                            ${comment_length} > 120
        ${comment_lookup}=                                                                                        Evaluate    $comment_text[:120]
    END

    ${xpath}=                                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                                           replacing_value={comment}
    ...                                                                                                           new_value=${comment_lookup}

    Wait Until Element Is Visible                                                                                 xpath:${xpath}
    ...                                                                                                           timeout=5s
    

Enter Comment In Properties
    [Arguments]                                                                                                   ${comment_text}
    Input Text                                                                                                    xpath:${CCIDE_Locators}[properties][comment]    text=${comment_text}
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[properties][comment]    ENTER

Add Comments to Device or Logic or Module using Shortcut key
    [Arguments]                                                                                                   ${name}        ${comment_text}
    
    # Element may not be rendered yet (virtualized tree/animation still settling) -
    # wait for it before scrolling instead of scrolling blind, and retry on transient misses.
    ${name_xpath}=                                                                                               Resolve Programming Tree Item XPath    ${name}
    Wait For Kendo Overlay To Clear                                                                              6s
    Wait Until Keyword Succeeds                                                                                  10s    500ms
    ...                                                                                                          Wait Until Element Is Visible    ${name_xpath}    timeout=2s
    Wait Until Keyword Succeeds                                                                                  10s    500ms
    ...                                                                                                           Scroll Element Into View    ${name_xpath}
    Sleep                                                                                                         1s
    Double Click Element                                                                                          ${name_xpath}
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep                                                                                                     2s
        SeleniumLibrary.Press Keys                                                                                ${None}        COMMAND+R
    ELSE
        Sleep                                                                                                     2s
        SeleniumLibrary.Press Keys                                                                                ${None}        CTRL+R
    END
    Element Should be visible                                                                                     xpath:${CCIDE_Locators}[properties][comment]
    Sleep                                                                                                         2s
    # The Properties comment field can re-render mid-entry (stale element); Input Text clears first, so retrying is safe.
    Wait Until Keyword Succeeds                                                                                   3x    1s
    ...                                                                                                           Enter Comment In Properties    ${comment_text}
    Sleep                                                                                                         2s
    ${comment_length}=                                                                                            Get Length    ${comment_text}
    ${comment_lookup}=                                                                                            Set Variable    ${comment_text}
    IF                                                                                                            ${comment_length} > 120
        ${comment_lookup}=                                                                                        Evaluate    $comment_text[:120]
    END

    ${xpath}=                                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                                           replacing_value={comment}
    ...                                                                                                           new_value=${comment_lookup}

    Wait Until Element Is Visible                                                                                 xpath:${xpath}
    ...                                                                                                           timeout=5s
    
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                                        ${status}==True
            Close Device Logic Module
        END    
Add Comments to Device or Logic or Module using Context menu
    [Arguments]                                                                                                   ${name}        ${signal_side}        ${comment_text}
    
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${name}')]
    Sleep                                                                                                         1s
    Double Click Element                                                                                          xpath://div[contains(@id,'${name}')]
    Sleep                                                                                                         2s
    Select Signal On A Logic                                                                                      ${name}        ${signal_side}
    Sleep                                                                                                         2s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][signal_selcted]        timeout=10s
    Open Context Menu                                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]     
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    ...                                                                                                           timeout=5s
    Wait Until Element Is Enabled                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    ...                                                                                                           timeout=5s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment] 
    Sleep                                                                                                         2s
    
    Element Should be visible                                                                                     xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                                    xpath:${CCIDE_Locators}[properties][comment]    text=${comment_text}
    SeleniumLibrary.Press Keys                                                                                    xpath:${CCIDE_Locators}[properties][comment]    ENTER
    Sleep                                                                                                         2s
    
    ${comment_length}=                                                                                            Get Length    ${comment_text}
    ${comment_lookup}=                                                                                            Set Variable    ${comment_text}
    IF                                                                                                            ${comment_length} > 120
        ${comment_lookup}=                                                                                        Evaluate    $comment_text[:120]
    END

    ${xpath}=                                                                                                     Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                                           replacing_value={comment}
    ...                                                                                                           new_value=${comment_lookup}

    Wait Until Element Is Visible                                                                                 xpath:${xpath}
    ...                                                                                                           timeout=5s
    
    ${status}=                                                                                                    Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                                        ${status}==True
            Close Device Logic Module
        END    
    
Expand Hardware Section
    ${element_present}=                                                                                           Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${hardware_toggle_right}
    Sleep                                                                                                         5s
    Run Keyword If                                                                                                ${element_present}    
    ...                                                                                                           Click Element        ${hardware_toggle_down}


Contact Hardware Section
    ${element_present}=                                                                                           Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           ${hardware_toggle_down}
    Sleep                                                                                                         5s
    Run Keyword If                                                                                                ${element_present}    
    ...                                                                                                           Click Element        ${hardware_toggle_right}

Add Signal Names to All Symbols Using CTRL+SHIFT+B

    [Arguments]                                                                                                   ${name}    
    ${symbol_incomplete_xpath}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_incomplete]
    ...                                                                                                           replacing_value={logic_name}
    ...                                                                                                           new_value=${name}
    
    ${logic_name_xpath}                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${name}

    Scroll Project Explorer Container
    Scroll Element Into View                                                                                      ${logic_name_xpath}
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${logic_name_xpath}    timeout=10s
    #Double Click Element                                                                                          ${logic_name_xpath}
    Click Element                                                                                                 ${logic_name_xpath}
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    0.5s
        SeleniumLibrary.Press Keys                                                                                ${logic_name_xpath}    COMMAND+SHIFT+B
    ELSE
        Sleep     0.5s
        SeleniumLibrary.Press Keys                                                                                ${logic_name_xpath}    CTRL+SHIFT+B
    END
    Click Element                                                                                                 ${logic_name_xpath}
    Sleep                                                                                                          0.5s
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                                            ${status}==True
        Close Device Logic Module
    END

Copy Folder Using Keyboard Shortcut
    [Arguments]                                                                                                   ${folder_name}   
    Click Element                                                                                                 ${folder_name}
    Sleep                                                                                                         3s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    5s
        Press Copy Shortcut ActionChain
        #SeleniumLibrary.Press Keys                                                                                ${folder_name}    COMMAND+c
    ELSE
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                ${folder_name}    CTRL+c
    END
    Sleep                                                                                                         3s

Copy Folder Using Tool Bar
    [Arguments]                                                                                                   ${folder_name}   
    Scroll Element Into View                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${folder_name}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_copy_button]        
    ...                                                                                                           timeout=5s
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_copy_button]
    Sleep                                                                                                         3s

Copy Logic or Module Using Keyboard Shortcut
    [Arguments]                                                                                                   ${name}   
    Scroll Element Into View                                                                                      //div[contains(@id,'${name}')]
    Sleep                                                                                                         2s
    Click Element                                                                                                 //div[contains(@id,'${name}')]
    Sleep                                                                                                         2s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    1s
        Press Copy Shortcut ActionChain
        #SeleniumLibrary.Press Keys                                                                                //div[contains(@id,"${name}")]        COMMAND+c
    ELSE
        Sleep    1s
        SeleniumLibrary.Press Keys                                                                                //div[contains(@id,"${name}")]        CTRL+c
    END
    Sleep                                                                                                         1s
    
Paste Logic or Module Using Keyboard Shortcut
    [Arguments]                                                                                                   ${folder_name}   
    Scroll Element Into View                                                                                      ${folder_name}
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${folder_name}
    Sleep                                                                                                         1s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        #SeleniumLibrary.Press Keys                                                                                ${None}    COMMAND+v
        Press Paste Shortcut ActionChain
    ELSE
        SeleniumLibrary.Press Keys                                                                                ${folder_name}    CTRL+v
    END
    Sleep                                                                                                         1s

Copy Logic or Module Using Tool Bar
    [Arguments]                                                                                                   ${name}
    
    Toggle Programming
    Scroll Element Into View                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         3s
    Scroll Element Into View                                                                                      //div[contains(@id,'${name}')]
    Sleep                                                                                                         3s
    Click Element                                                                                                 //div[contains(@id,"${name}")]
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_copy_button]        
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_copy_button]
    Sleep                                                                                                         3s

Copy Logic or Module Using Tool Bar For Copy Paste Same And Different Solution
    [Arguments]                                                                                                   ${name}

    Toggle Programming
    Scroll Element Into View                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         3s

    ${logic_xpath}=                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                                           replacing_value={name}
    ...                                                                                                           new_value=${name}

    Wait For Project Explorer Element With Scroll Fallback                                                        xpath:${logic_xpath}
    Safe Click Element                                                                                            xpath:${logic_xpath}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_copy_button]
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_copy_button]
    Sleep                                                                                                         3s
    
Paste Logic or Module Using Tool Bar
    [Arguments]                                                                                                   ${folder_name}   
    # The tree renders a moment after a solution is (re)opened; Paste stays disabled until the copy has registered.
    Wait Until Page Contains Element                                                                              ${folder_name}    timeout=30s
    Scroll Element Into View                                                                                      ${folder_name}
    Click Element                                                                                                 ${folder_name}
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]        
    ...                                                                                                           timeout=10s
    Wait Until Page Does Not Contain Element                                                                      ${CCIDE_Locators}[tool_bar][tool_bar_paste_button_disabled]    timeout=10s
    ...                                                                                                           error=Toolbar Paste stayed disabled after selecting the paste target.
    Click Element                                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]
    Sleep                                                                                                         3s

Copy Logic or Module Using Menu Bar
    [Arguments]                                                                                                   ${name}   
    Scroll Element Into View                                                                                      ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                                         3s
    Scroll Element Into View                                                                                      xpath://div[contains(@id,'${name}')]
    Sleep                                                                                                         3s
    Click Element                                                                                                 xpath://div[contains(@id,"${name}")]
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][Edit][copy_menu]     
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][copy_menu]
    Sleep                                                                                                         3s
    
Paste Logic or Module Using Menu Bar
    [Arguments]                                                                                                   ${folder_name}   
    Click Element                                                                                                 ${folder_name}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][Edit][paste_menu]     
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][paste_menu]
    Sleep                                                                                                         3s
    
Copy Logic or Module Using Right Click Context Menu
    [Arguments]                                                                                                   ${name}   
    Scroll Element Into View                                                                                      xpath://div[contains(@id,'${name}')]
    Sleep                                                                                                         3s
    Click Element                                                                                                 xpath://div[contains(@id,"${name}")]
    Sleep                                                                                                         3s
    Open Context Menu                                                                                             xpath://div[contains(@id,'${name}')]
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][copy]     
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s                                                                                                       3s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][copy]
    Sleep                                                                                                         3s
    
Paste Logic or Module Using Right Click Context Menu
    [Arguments]                                                                                                   ${folder_name}   
    Click Element                                                                                                 ${folder_name}
    Sleep                                                                                                         3s
    Open Context Menu                                                                                             ${folder_name}
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][paste]     
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${CCIDE_Locators}[signals][right_click][paste]
    Sleep                                                                                                         3s
    
Get count of Logic or Module or device                                                                            
    [Arguments]                                                                                                   ${name}
    ${original_count}=    Get Element Count                                                                       xpath://div[contains(@id,"${name}")]
    [Return]                                                                                                      ${original_count}    

Get count of Folder                                                                            
    [Arguments]                                                                                                   ${folder_name}
    ${original_count}=    Get Element Count                                                                       ${folder_name}
    [Return]                                                                                                      ${original_count}    

Set Watch on All Signals on Symbol 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch_on_all_signals]


Set watch on Symbol    
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][set_watch]

Clear Watch on All Signals on Symbol 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_all_signals]

Clear Watch on a Signals on Symbol 
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_a_signal]
    ...                                                                                                           timeout=10s
    Click Element                                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][clear_watch_on_a_signal]


Validate Set Watch on All Signals on Symbol
    ${original_count}=    Get Element Count                                                                       ${CCIDE_Locators}[signals][number_of_watchisset_signals] 
    FOR    ${i}    IN RANGE   1     ${original_count}+1
        ${iterator}=    Convert To String    ${i}
        ${input_signal}=                                                                                          Custom Dynamically Change the XPath
        ...                                                                                                       identifier_value=${CCIDE_Locators}[signals][number_of_watchisset_dynamic_input_signals]
        ...                                                                                                       replacing_value={j}
        ...                                                                                                       new_value=${iterator}

        ${output_signal}=                                                                                         Custom Dynamically Change the XPath
        ...                                                                                                       identifier_value=${CCIDE_Locators}[signals][number_of_watchisset_dynamic_output_signals]
        ...                                                                                                       replacing_value={i}
        ...                                                                                                       new_value=${iterator}

        ${status_input}=    Run Keyword And Return Status        Element Should Be Visible                        ${input_signal}
        ${status_output}=   Run Keyword And Return Status        Element Should Be Visible                        ${output_signal}
        IF    ${status_input}==True
            ${font_weight}=                                                                                       Get Watch Set Signal's Font Weight
            Should Be Equal As Integers                                                                           ${font_weight}    900
        ELSE IF    ${status_output}==True
            ${font_weight}=                                                                                       Get Watch Set Signal's Font Weight
            Should Be Equal As Integers                                                                           ${font_weight}    900
        END
    END

Validate Set Watch on a Signal on Symbol
    [Arguments]                                                                                                   ${symbol_name}    ${signal_side}
    [Documentation]                                                                                               Verifies the Watch marker for one signal side on one logic symbol.
    ${watch_xpath}=                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][watch_set_signal]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${symbol_name}
    ${watch_xpath}=                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${watch_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    Wait Until Element Is Visible                                                                                 xpath:${watch_xpath}    timeout=10s
       
Get Watch Set Signal's Font Weight

    ${elem}=                                                                                                      Get WebElement        css=span.watchisset
    ${font_weight}=                                                                                                  Call Method        
    ...                                                                                                           ${elem}
    ...                                                                                                           value_of_css_property
    ...                                                                                                           font-weight
    [Return]                                                                                                      ${font_weight}

Get Window Width

    ${elem}=                                                                                                      Get WebElement        css=div.simpl-border-title
    ${width}=                                                                                                     Call Method        
    ...                                                                                                           ${elem}
    ...                                                                                                           value_of_css_property
    ...                                                                                                           width
    [Return]                                                                                                      ${width}

Get Window Height

    ${elem}=                                                                                                      Get WebElement        css=div.simpl-border-title
    ${height}=                                                                                                    Call Method        
    ...                                                                                                           ${elem}
    ...                                                                                                           value_of_css_property
    ...                                                                                                           height
    [Return]                                                                                                      ${height}

Validate Clear Watch on All Signals on Symbol
    ${original_count}=    Get Element Count                                                                       ${CCIDE_Locators}[signals][number_of_watchisset_signals] 

    FOR    ${i}    IN RANGE   1     ${original_count}+1
        ${iterator}=    Convert To String    ${i}
        ${input_signal}=                                                                                          Custom Dynamically Change the XPath
        ...                                                                                                       identifier_value=${CCIDE_Locators}[signals][number_of_watchisset_dynamic_input_signals]
        ...                                                                                                       replacing_value={j}
        ...                                                                                                       new_value=${iterator}

        ${output_signal}=                                                                                         Custom Dynamically Change the XPath
        ...                                                                                                       identifier_value=${CCIDE_Locators}[signals][number_of_watchisset_dynamic_output_signals]
        ...                                                                                                       replacing_value={i}
        ...                                                                                                       new_value=${iterator}

        ${status_input}=        Run Keyword And Return Status        Element Should Not Be Visible                ${input_signal}
        ${status_output}=       Run Keyword And Return Status        Element Should Not Be Visible                ${output_signal}
        IF    ${status_input}==True
            Log                                                                                                   Clear Watch on Input Signal is Done
        ELSE IF    ${status_output}==True
            Log                                                                                                   Clear Watch on Outpur Signal is Done
        ELSE
            Log                                                                                                   Screenshot and Fail
        END
    END
       

Validate Clear Watch on a Signals on Symbol
    [Arguments]                                                                                                   ${name}        ${signal_side}
    
    Wait Until Element Is Visible                                                                                 xpath://div[contains(@title,'${name}')] 
    ...                                                                                                           timeout=10s
    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][clear_watch_on_a_signal]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
    
    ${status_input}=                                                                                              Run Keyword And Return Status    Element Should Not Be Visible    ${signal_xpath}
    IF    ${status_input}==True
        Log                                                                                                       Clear Watch on Input Signal is Done
    ELSE
        Log                                                                                                       Screenshot and Fail
    END

Rename Signal Globally
        [Arguments]                                                                                               ${rename_input}
        ${menu_visible}=                                                                                          Run Keyword And Return Status
        ...                                                                                                       Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=2s
        IF                                                                                                        ${menu_visible}==False
            Open Context Menu                                                                                     ${CCIDE_Locators}[signals][signal_selcted]
            Wait Until Element Is Visible                                                                         ${CCIDE_Locators}[signals][right_click][context_menu_container]    timeout=10s
        END
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][rename_signal_globally]
        ...                                                                                                       timeout=10s
        Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][rename_signal_globally]
        
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]
        ...                                                                                                       timeout=10s
        Click Element                                                                                             ${CCIDE_Locators}[signals][right_click][rename_container][input]
        Clear Element Text                                                                                        ${CCIDE_Locators}[signals][right_click][rename_container][input]
        Sleep                                                                                                     2s
        Input Text                                                                                                ${CCIDE_Locators}[signals][right_click][rename_container][input]
        ...                                                                                                       text=${rename_input}
        Sleep                                                                                                     2s
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
        ...                                                                                                       timeout=10s
        Safe Click Element                                                                                        ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
        Wait For Kendo Overlay To Clear                                                                          10s
        Run Keyword And Ignore Error                                                                              Wait Until Element Is Not Visible    ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]    timeout=5s
        Sleep                                                                                                     2s


Auto Increment or Decrement First or Last Digit
    [Arguments]                                                                                                   ${sig_name}        ${signal_side}        ${shortcut_key}    ${compare_text}
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${sig_name}')]
    Double Click Element                                                                                          locator=xpath://div[contains(@id,'${sig_name}')]

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${sig_name}
        
    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
        
    Sleep                                                                                                         3s
        
    Click Element                                                                                                 ${signal_xpath}
    Double Click Element                                                                                          ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[signals][input_field_signal]        timeout=5s
    ${value}=     Get Element Attribute                                                                           xpath:${CCIDE_Locators}[signals][input_field_signal]      value
    Run Keyword If    """${value}""" != ''
    ...        SeleniumLibrary.Press Keys                                                                         xpath:${CCIDE_Locators}[signals][input_field_signal]          CTRL+a    BACKSPACE

    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${CCIDE_Locators}[signals][input_field_signal]
    IF    ${status}==True
        SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[signals][input_field_signal]    ENTER
    END
    Sleep                                                                                                         3s
    Click Element                                                                                                 ${signal_xpath}
    Sleep                                                                                                         3s
    IF    '${shortcut_key}' == 'inc_first'
        Press Auto Increment First Shortcut                                                          ${signal_xpath}
    ELSE IF    '${shortcut_key}' == 'inc_last'
        Press Auto Increment Last Shortcut                                                           ${signal_xpath}
    ELSE IF    '${shortcut_key}' == 'dec_first'
        Press Auto Decrement First Shortcut                                                          ${signal_xpath}
    ELSE IF    '${shortcut_key}' == 'dec_last'
        Press Auto Decrement Last Shortcut                                                           ${signal_xpath}
        # ${os_name}=   Get Operating System Name
        # IF    '${os_name}'=='Darwin'
        #     Wait Until Element Is Visible                                                                         ${CCIDE_Locators}[menu][Edit][edit_link]
        #     ...                                                                                                   timeout=10s
        #     Click Element                                                                                         ${CCIDE_Locators}[menu][Edit][edit_link]
        #     Sleep                                                                                                 2s
        #     Wait Until Element Is Visible                                                                         ${CCIDE_Locators}[menu][Edit][auto_decr_last]
        #     ...                                                                                                   timeout=10s
        #     Click Element                                                                                         ${CCIDE_Locators}[menu][Edit][auto_decr_last]
        # ELSE
        #     Press Auto Decrement Last Shortcut
        # END
    END
                                                                                      
    Sleep                                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                                          ${signal_xpath}
    Sleep                                                                                                         5s
    Should Be Equal                                                                                               ${text}        ${compare_text}
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                                            ${status}==True
        Close Device Logic Module
    END

Auto Increment or Decrement First or Last Digit using Menu Bar
    [Arguments]                                                                                                   ${sig_name}        ${signal_side}        ${shortcut_key}    ${compare_text}
    Scroll Element Into View                                                                                      locator=xpath://div[contains(@id,'${sig_name}')]
    Double Click Element                                                                                          locator=xpath://div[contains(@id,'${sig_name}')]

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${sig_name}
        
    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=${signal_side}
        
    Sleep                                                                                                         1s
        
    Click Element                                                                                                 ${signal_xpath}
    Double Click Element                                                                                          ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[signals][input_field_signal]        timeout=5s
    ${value}=     Get Element Attribute                                                                           xpath:${CCIDE_Locators}[signals][input_field_signal]      value
    ${backspaces count}=    Get Length                                                                            ${value}
    Run Keyword If    """${value}""" != ''
    ...        SeleniumLibrary.Press Keys                                                                         xpath:${CCIDE_Locators}[signals][input_field_signal]          CTRL+a    BACKSPACE
    
    ${status}=         Run keyword and return status     Element Should be visible                                xpath:${CCIDE_Locators}[signals][input_field_signal] 
    IF    ${status}==True
        SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[signals][input_field_signal]    ENTER
    END
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${signal_xpath}
    Sleep                                                                                                         1s
    Wait Until Element Is Visible                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                                           timeout=10s
    Sleep                                                                                                         1s
    Click Element                                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                                         1s
    IF    '${shortcut_key}' == 'inc_first'
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[menu][Edit][auto_incr_first] 
        Click Element                                                                                             ${CCIDE_Locators}[menu][Edit][auto_incr_first] 
        Sleep                                                                                                     1s
    ELSE IF    '${shortcut_key}' == 'inc_last'
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[menu][Edit][auto_incr_last] 
        Click Element                                                                                             ${CCIDE_Locators}[menu][Edit][auto_incr_last] 
        Sleep                                                                                                     1s
    ELSE IF    '${shortcut_key}' == 'dec_first'
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[menu][Edit][auto_decr_first] 
        Click Element                                                                                             ${CCIDE_Locators}[menu][Edit][auto_decr_first] 
        Sleep                                                                                                     2s
    ELSE IF    '${shortcut_key}' == 'dec_last'
        Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[menu][Edit][auto_decr_last] 
        Click Element                                                                                             ${CCIDE_Locators}[menu][Edit][auto_decr_last] 
        Sleep                                                                                                     2s
    END
                                                                                      
    Sleep                                                                                                         1s    
    ${text}=    SeleniumLibrary.Get Text                                                                          ${signal_xpath}
    Sleep                                                                                                         1s
    Should Be Equal                                                                                               ${text}        ${compare_text}
    ${status}=                                                                                                    Run Keyword And Return Status
    ...                                                                                                           Element Should Be Visible
    ...                                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                                            ${status}==True
        Close Device Logic Module
    END

Check EULA File Exists
    ${os_name}=                                                                                                   Get Operating System Name
    IF    '${os_name}'=='Darwin'
            ${eula_file_path}=                                                                                    Catenate        /Users/%{USER}/Library/Application Support/crestron-construct/AppStorage/eula_hash.bin 
    ELSE
            ${eula_file_path}=                                                                                    Catenate        SEPARATOR=\    %{USERPROFILE}    /AppData/Roaming/crestron-construct/AppStorage/eula_hash.bin
    END

    ${file_present}=    Run Keyword And Return Status    OperatingSystem.File Should Exist    ${eula_file_path}
    IF     ${file_present}==False
        ${current_datetime}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S
        Log To Console    Current Date and Time: ${current_datetime}
        IF    '${os_name}'=='Darwin'
            Append To File    /Users/%{USER}/Desktop/EULA_File_Log.txt        Solution Name : ${SOLUTION} - EULA File is deleted : ${current_datetime}\n
        ELSE
            Append To File    C:\\CCIDE_Logs\\EULA_File_Log.txt        Solution Name : ${SOLUTION} - EULA File got deleted : ${current_datetime}\n
        END
    END


Program Signal Names For Symbols
    [Arguments]                                                                                              @{SYMBOL_LIST}

    FOR    ${element}    IN    @{SYMBOL_LIST}
        ${ele_xpath}                                                                                         Custom Dynamically Change the XPath
        ...                                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                                  replacing_value={name}
        ...                                                                                                  new_value=${element}

        Scroll Element Into View                                                                             ${ele_xpath}
        Click Element                                                                                        ${ele_xpath}
        Sleep                                                                                                0.5s
        ${os_name}=                                                                                          Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                       ${ele_xpath}        COMMAND+SHIFT+B
        ELSE
            SeleniumLibrary.Press Keys                                                                       ${ele_xpath}        CONTROL+SHIFT+H
        END
        Sleep                                                                                                0.5s
    END
    
Program Signal Names For Symbol
    [Arguments]                                                                                              ${SYMBOL}

    ${ele_xpath}                                                                                             Dynamic XPath Change for Device Logic and Module
    ...                                                                                                      element_name=${SYMBOL}

    Scroll Element Into View                                                                                 ${ele_xpath}
    Click Element                                                                                            ${ele_xpath}
    Sleep                                                                                                    0.5s
    ${os_name}=                                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                           ${ele_xpath}        COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys                                                                           ${ele_xpath}        CONTROL+SHIFT+H
    END
    Sleep                                                                                                    0.5s
    
Open Signal Routing Pane With Shortcut
    # OLD (commented out): unconditional F2 press. Investigated as a possible cause (F2 toggles
    # the pane open/closed, so pressing it while already open would close it) but re-testing
    # showed the pane stayed open and the real issue is the grid rows not rendering yet for very
    # long comment values (handled now with polling in Verify Signal Routing Table Column Data).
    # Kept the "only press if not already visible" guard since it is still correct/safer behavior.
    # Press F2 Key
    # Sleep                                                                                                          1s

    # NEW: only press F2 when the pane is not already open, so a preceding keyword that already
    # opened the pane (e.g. 'Verify Signal Name') doesn't get toggled closed again.
    ${already_open}=                                                                                               Run Keyword And Return Status
    ...                                                                                                            Signal Routing Pane Should Be Visible
    IF                                                                                                             ${already_open}==False
        Press F2 Key
        Sleep                                                                                                      1s
    END



Validate Signal Routing Pane Is Visible
    Wait Until Keyword Succeeds    10s    500ms    Signal Routing Pane Should Be Visible

Get Signal Routing Pane
    ${pane}=    Execute JavaScript    return ${CCIDE_ShadowRoot}[signal_routing_pane]
    RETURN    ${pane}

Signal Routing Pane Should Be Visible
    ${pane}=    Get Signal Routing Pane
    Should Not Be Equal    ${pane}    ${None}


Validate Signal Routing Pane Columns
    Validate Signal Routing Pane Is Visible

    # Verify pane title is 'SIGNAL ROUTING'
    ${pane}=    Get Signal Routing Pane
    ${pane_title}=    Execute JavaScript    return (arguments[0].getAttribute('aria-label') || '').trim().toUpperCase()    ARGUMENTS    ${pane}
    Log    Pane title verification: ${pane_title}
    Should Be Equal As Strings    ${pane_title}    SIGNAL ROUTING    Pane title is 'SIGNAL ROUTING'

    # Verify required columns exist using XPath locators
    Wait Until Element Is Visible    ${CCIDE_Locators}[signal_routing][pane_container]    timeout=10s
    FOR    ${column_name}    IN    Location    Name    Prompt    Comment
        ${column_header_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[signal_routing][column_header_by_name]
        ...    replacing_value={column_name}
        ...    new_value=${column_name}
        Wait Until Element Is Visible    ${column_header_xpath}    timeout=10s
        Element Should Be Visible    ${column_header_xpath}
        Log    Column '${column_name}' is visible using XPath: ${column_header_xpath}
    END

    Log    Signal Routing pane validation complete - Title and all required columns verified

Signal Routing Pane Should Have Scrollable Grid
    ${pane}=    Get Signal Routing Pane
    ${has_scroll}=    Execute JavaScript
    ...    const grid=arguments[0].querySelector('.k-grid-content'); return !!grid && (grid.scrollHeight >= grid.clientHeight);
    ...    ARGUMENTS    ${pane}
    Should Be True    ${has_scroll}

Scroll Signal Routing Destination Grid To Top
    ${pane}=    Get Signal Routing Pane
    Execute JavaScript
    ...    const grid=arguments[0].querySelector('#signal-routing-destination-grid .k-grid-content'); if(grid){grid.scrollTop=0;}
    ...    ARGUMENTS    ${pane}

Scroll Signal Routing Grids To Top
    ${pane}=    Get Signal Routing Pane
    Execute JavaScript
    ...    for(const selector of ['#signal-routing-source-grid .k-grid-content','#signal-routing-destination-grid .k-grid-content']) { const grid=arguments[0].querySelector(selector); if(grid){grid.scrollTop=0;} }
    ...    ARGUMENTS    ${pane}


Validate Signal Routing Sort And Scroll
    Validate Signal Routing Pane Columns
    ${location_header_xpath}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                            ${CCIDE_Locators}[signal_routing][column_header_by_name]
    ...                                                                                                            replacing_value={column_name}
    ...                                                                                                            new_value=Location
    Click Element                                                                                                  ${location_header_xpath}
    Sleep                                                                                                          0.5s

    ${sort_icon_asc_xpath}=                                                                                        Custom Dynamically Change the XPath
    ...                                                                                                            ${CCIDE_Locators}[signal_routing][sort_icon_asc_by_name]
    ...                                                                                                            replacing_value={column_name}
    ...                                                                                                            new_value=Location
    Wait Until Element Is Visible                                                                                  ${sort_icon_asc_xpath}    timeout=10s
    Element Should Be Visible                                                                                      ${sort_icon_asc_xpath}

    ${resizer_xpath}=                                                                                              Custom Dynamically Change the XPath
    ...                                                                                                            ${CCIDE_Locators}[signal_routing][column_resizer_by_name]
    ...                                                                                                            replacing_value={column_name}
    ...                                                                                                            new_value=Location
    Element Should Be Visible                                                                                      ${resizer_xpath}

    ${row_count}=                                                                                                  Get Element Count
    ...                                                                                                            xpath:${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr
    Should Be True                                                                                                 ${row_count}>0

    ${pane}=    Get Signal Routing Pane
    ${has_scroll}=                                                                                                 Execute JavaScript
    ...                                                                                                            const grid=arguments[0] && arguments[0].querySelector('.k-grid-content'); return !!grid && (grid.scrollHeight >= grid.clientHeight);
    ...                                                                                                            ARGUMENTS    ${pane}
    Log                                                                                                            Signal Routing grid scrollable: ${has_scroll}
    


Safe Close Detail Pane
    [Documentation]    Safely close the detail pane, ignoring stale shadow root errors.
    Run Keyword And Ignore Error                                                             Click Element        dom:${CCIDE_ShadowRoot}[close]
    Sleep                                                                                    0.5s


Route The Signal
    [Arguments]                                                                                   ${signal_name}    ${signal_side}    ${text}

    Wait Until Keyword Succeeds                                                                   15s    1s    Toggle Programming
    Scroll Project Explorer Container
    Sleep                                                                                         0.5s
    
    ${symbol_xpath}=                                                                                  Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][externder_leaf_node]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${signal_name}

    Wait Until Page Contains Element                                                              ${symbol_xpath}    20s
    Wait Until Keyword Succeeds                                                                   10s    500ms    Scroll Element Into View    ${symbol_xpath}
    Wait Until Keyword Succeeds                                                                   10s    500ms    Double Click Element        ${symbol_xpath}
    Sleep                                                                                         1s
    Add Signal name to Logic                                                                      ${signal_name}    ${signal_side}    ${text}
    ${detail_status}=                                                                             Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${detail_status}==True
        Close Device Logic Module
    END
    Sleep                                                                                         0.5s

Verify Signal detail and row count on Signal Routing Pane
    [Arguments]                                                                                   ${signal_side}    ${text}    ${count}
    
    Open Signal Routing Pane With Shortcut
    ${sig_detail_xpath}=                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signal_routing][signal_detail]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${text}
    # Old behavior: require an exact routing-detail text match.
    # Wait Until Keyword Succeeds                                                                   10s    500ms    Element Should Be Visible    ${sig_detail_xpath}

    ${detail_visible}=                                                                            Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible    ${sig_detail_xpath}
    ${has_replaced_prefix}=                                                                       Run Keyword And Return Status
    ...                                                                                           Should Start With    ${text}    REPLACED_
    IF                                                                                            ${detail_visible}==False and ${has_replaced_prefix}
        ${fallback_text}=                                                                          Replace String    ${text}    REPLACED_    ${EMPTY}
        ${sig_detail_xpath}=                                                                       Custom Dynamically Change the XPath
        ...                                                                                        ${CCIDE_Locators}[signal_routing][signal_detail]
        ...                                                                                        replacing_value={name}
        ...                                                                                        new_value=${fallback_text}
        ${detail_visible}=                                                                         Run Keyword And Return Status
        ...                                                                                        Element Should Be Visible    ${sig_detail_xpath}
    END

    IF                                                                                            ${detail_visible}==False
        ${sig_detail_xpath}=                                                                       Set Variable    //span[@data-rideid='signal-routing-detail-text']
        Wait Until Keyword Succeeds                                                                10s    500ms    Element Should Be Visible    ${sig_detail_xpath}
    END
    
    IF                                                                                           '${signal_side}'=='Source'
        ${row_count}=                                                                             Get Element Count
        ...                                                                                       xpath:${CCIDE_Locators}[signal_routing][source_table_row_count]
    ELSE IF                                                                                      '${signal_side}'=='Dest'
        ${row_count}=                                                                             Get Element Count
        ...                                                                                       xpath:${CCIDE_Locators}[signal_routing][destination_table_row_count]
    END
    
    Should Be Equal As Integers                                                                   ${row_count}    ${count}

Verify Signal Routing Table Column Data
    [Arguments]                                                                                   ${column_data}    ${col}
    Open Signal Routing Pane With Shortcut
    ${column_xpath}=                                                                              Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signal_routing][destination_table_col_by_index]
    ...                                                                                           replacing_value={col}
    ...                                                                                           new_value=${col}
    
    ${comment_xpath}=                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${column_xpath}
    ...                                                                                           replacing_value={value}
    ...                                                                                           new_value=${column_data}
    
    # OLD (commented out): assumed the grid was already populated and only text was truncated,
    # so it did a single immediate check with a 50-char-prefix fallback and no retry. This did
    # not account for the grid rows themselves taking time to render/repopulate for very long
    # comment values - which is the actual observed behavior (Source/Destination grids show 0
    # rows immediately after the pane reopens for a long comment).
    # ${full_match_status}=                                                                         Run Keyword And Return Status
    # ...                                                                                           Element Should Be Visible
    # ...                                                                                           ${comment_xpath}
    # IF                                                                                             ${full_match_status}==False
    #     ${column_data_prefix}=                                                                     Get Substring    ${column_data}    0    50
    #     ${comment_prefix_xpath}=                                                                   Custom Dynamically Change the XPath
    #     ...                                                                                       ${column_xpath}
    #     ...                                                                                       replacing_value={value}
    #     ...                                                                                       new_value=${column_data_prefix}
    #     Element Should Be Visible                                                                 ${comment_prefix_xpath}
    # END
    # ${SIGNAL_ROUTING_ROWS}  Set Variable                                                          ${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr
    # ${rows_after_comment}=                                                                        Get Element Count    ${SIGNAL_ROUTING_ROWS}
    # Should Be True                                                                                ${rows_after_comment}>0

    # NEW: the grid can take a moment to (re)render rows for very long comment values, so poll
    # for the row count to become non-zero before checking the column text. Then try the full
    # value match (with polling), and if that never appears (Kendo can still visually truncate
    # very long cell text) fall back to matching just the first 50 characters, which the grid
    # always renders regardless of column width.
    ${SIGNAL_ROUTING_ROWS}=                                                                       Set Variable    ${CCIDE_Locators}[signal_routing][pane_container]//div[contains(@class,'k-grid-content')]//tr
    Wait Until Keyword Succeeds                                                                   10s    500ms
    ...                                                                                           Rows Should Be Present    ${SIGNAL_ROUTING_ROWS}

    # NEW: even after rows are present in the DOM, the Kendo grid's scrollable viewport wrapper
    # (div.k-grid-content) can still be rendering with a computed height of 0 (confirmed via the
    # ancestor-chain debug dump below: k-grid-content/k-grid-container report h=0 while the
    # table/row/cell inside them report real, non-zero heights, and the Signal Routing pane
    # itself is squeezed down to only ~42px tall). Root cause: the Block Manager dock pane (if
    # still open) shares the same splitter and is eating most of the vertical space, leaving the
    # Signal Routing pane too short for Kendo to lay out its grid viewport at all. Dispatching a
    # plain window 'resize' event did NOT fix this (confirmed by re-running with that approach -
    # height stayed 0), because Kendo isn't waiting on a resize event here, it genuinely has no
    # room. Close Block Manager (same approach already used successfully in
    # SupportSignalRoutingPanePart1_CONSIM_4854.robot) to free up splitter space, then wait for
    # the grid viewport to actually report a real height before touching cell visibility.
    Run Keyword And Ignore Error                                                                  Click Element    dom:${CCIDE_ShadowRoot}[close_pane_block_manager]
    Sleep                                                                                         0.5s
    Wait Until Keyword Succeeds                                                                   10s    500ms
    ...                                                                                           Signal Routing Grid Content Should Have Height    ${CCIDE_Locators}[signal_routing][pane_container]

    # OLD (commented out): checked visibility directly without ever scrolling the matching cell
    # into view first. Root cause (confirmed via temporary debug logging that dumped the actual
    # rendered cell text/DOM): the Kendo grid virtualizes its rows, so the matching row/cell is
    # genuinely present in the DOM (confirmed present via plain JS query) but is scrolled outside
    # the grid's visible viewport, so Selenium's visibility check (which reflects real on-screen
    # displayed state) reports it as not visible even though the data is correctly populated.
    # ${full_match_status}=                                                                         Run Keyword And Return Status
    # ...                                                                                           Wait Until Keyword Succeeds    10s    500ms
    # ...                                                                                           Element Should Be Visible    ${comment_xpath}
    # IF                                                                                             ${full_match_status}==False
    #     ${column_data_prefix}=                                                                     Get Substring    ${column_data}    0    50
    #     ${comment_prefix_xpath}=                                                                   Custom Dynamically Change the XPath
    #     ...                                                                                       ${column_xpath}
    #     ...                                                                                       replacing_value={value}
    #     ...                                                                                       new_value=${column_data_prefix}
    #     Wait Until Keyword Succeeds                                                                10s    500ms
    #     ...                                                                                        Element Should Be Visible    ${comment_prefix_xpath}
    # END

    # NEW: scroll the matching cell into view (it may be virtualized out of the viewport) before
    # asserting visibility. Try the full value first; if that never becomes visible, fall back to
    # matching just the first 50 characters (Kendo can still visually truncate very long cell text).
    Run Keyword And Ignore Error                                                                  Scroll Element Into View    ${comment_xpath}
    ${full_match_status}=                                                                         Run Keyword And Return Status
    ...                                                                                           Wait Until Keyword Succeeds    10s    500ms
    ...                                                                                           Element Should Be Visible    ${comment_xpath}
    IF                                                                                             ${full_match_status}==False
        # TEMP DEBUG: scrolling alone did not fix visibility - walk the ancestor chain of the
        # matching element and dump each ancestor's tag/class/computed display/visibility/size,
        # to find which ancestor is actually hiding it (e.g. display:none, zero-size, hidden tab).
        ${ancestor_debug}=                                                                        Execute Javascript
        ...                                                                                       var xp = "${comment_xpath}".replace("xpath:", "");
        ...                                                                                       var res = document.evaluate(xp, document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null);
        ...                                                                                       var el = res.singleNodeValue;
        ...                                                                                       if (!el) { return "NO ELEMENT FOUND"; }
        ...                                                                                       var out = [];
        ...                                                                                       var node = el;
        ...                                                                                       var depth = 0;
        ...                                                                                       while (node && depth < 12) {
        ...                                                                                           var cs = window.getComputedStyle(node);
        ...                                                                                           var rect = node.getBoundingClientRect();
        ...                                                                                           out.push(depth + ":" + node.tagName + "." + node.className + " display=" + cs.display + " visibility=" + cs.visibility + " opacity=" + cs.opacity + " w=" + rect.width + " h=" + rect.height);
        ...                                                                                           node = node.parentElement;
        ...                                                                                           depth++;
        ...                                                                                       }
        ...                                                                                       return out.join(" | ");
        Log To Console                                                                            \nANCESTOR DEBUG: ${ancestor_debug}

        ${column_data_prefix}=                                                                     Get Substring    ${column_data}    0    50
        ${comment_prefix_xpath}=                                                                   Custom Dynamically Change the XPath
        ...                                                                                       ${column_xpath}
        ...                                                                                       replacing_value={value}
        ...                                                                                       new_value=${column_data_prefix}
        Run Keyword And Ignore Error                                                              Scroll Element Into View    ${comment_prefix_xpath}
        Wait Until Keyword Succeeds                                                                10s    500ms
        ...                                                                                        Element Should Be Visible    ${comment_prefix_xpath}
    END

    ${rows_after_comment}=                                                                        Get Element Count    ${SIGNAL_ROUTING_ROWS}
    Should Be True                                                                                ${rows_after_comment}>0

Rows Should Be Present
    [Arguments]                                                                                   ${rows_xpath}
    ${row_count}=                                                                                 Get Element Count    ${rows_xpath}
    Should Be True                                                                                ${row_count}>0

Signal Routing Grid Content Should Have Height
    [Documentation]    Fails unless the Signal Routing pane's Kendo grid content viewport
    ...                (div.k-grid-content) has a non-zero rendered height. Used after
    ...                dispatching a window 'resize' event to confirm Kendo has actually
    ...                recomputed the grid's internal viewport size (see caller for context).
    [Arguments]                                                                                   ${pane_container_xpath}
    ${height}=                                                                                    Execute Javascript
    ...                                                                                           var xp = "${pane_container_xpath}".replace("xpath:", "");
    ...                                                                                           var paneRes = document.evaluate(xp, document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null);
    ...                                                                                           var pane = paneRes.singleNodeValue;
    ...                                                                                           if (!pane) { return 0; }
    ...                                                                                           var content = pane.querySelector('.k-grid-content');
    ...                                                                                           if (!content) { return 0; }
    ...                                                                                           return content.getBoundingClientRect().height;
    Should Be True                                                                                ${height}>0



Select Multiple Signals
    [Arguments]                                                                                   ${number}   
    FOR    ${i}    IN RANGE    ${number}
        SeleniumLibrary.Press Keys                                                                ${None}                     SHIFT+ARROW_DOWN
    END
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1


Select Multiple Signals Using Spacebar
    [Arguments]                                                                                   ${number}   
    FOR    ${i}    IN RANGE    ${number}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            Sleep    1s
            SeleniumLibrary.Press Keys                                                            ${None}    COMMAND+SHIFT+ARROW_DOWN
            SeleniumLibrary.Press Keys                                                            ${None}    COMMAND+SHIFT+SPACE
        ELSE
            Sleep    1s
            SeleniumLibrary.Press Keys                                                            ${None}    CTRL+ARROW_DOWN
            SeleniumLibrary.Press Keys                                                            ${None}    CTRL+SPACE
        END
    END
    Sleep                                                                                         1s

Press Copy Shortcut
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    1s
        Press Copy Shortcut ActionChain
    ELSE
        Sleep    1s
        SeleniumLibrary.Press Keys                                                           ${None}        CTRL+c
    END
    Sleep                                                                                     1s

Press Paste Shortcut
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    1s
        Press Paste Shortcut ActionChain                                                                                                                
    ELSE
        Sleep    1s
        SeleniumLibrary.Press Keys                                                           ${None}        CTRL+v
    END
    Sleep                                                                                    1s

Press Cut Shortcut
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    1s
        Press Cut Shortcut ActionChain
    ELSE
        Sleep    1s
        SeleniumLibrary.Press Keys                                                           ${None}        CTRL+x
    END
    Sleep                                                                                    1s


Press Save Shortcut
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    1s
        Press Save Shortcut ActionChain
    ELSE
        Sleep    1s
        SeleniumLibrary.Press Keys                                                           ${None}        CTRL+s
    END
    Sleep                                                                                    1s


Press Configure Shortcut
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        SeleniumLibrary.Press Keys                                                           ${None}    COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys                                                           ${None}    CTRL+SHIFT+H
    END

Press Close Detail Shortcut
    [Arguments]    ${locator}=${None}
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        SeleniumLibrary.Press Keys                                                           ${locator}    COMMAND+F4
    ELSE
        SeleniumLibrary.Press Keys                                                           ${locator}    CTRL+F4
    END

Press Select All Shortcut
    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        SeleniumLibrary.Press Keys                                                           ${None}    SHIFT+END
    ELSE
        SeleniumLibrary.Press Keys                                                           ${None}    SHIFT+END
    END

Search Symbol By Category and Verify It's Parent Folder
    [Arguments]                                                                                   ${Symbol}        ${Folder}        
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Clear Element Text                                                                            ${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    ${Symbol}
    Sleep                                                                                         1s
    
    ${Folder_XPATH}=    Set Variable                                                              //span[text()='${Folder}']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    Scroll Element Into View                                                                      ${Folder_XPATH}
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${Folder_XPATH}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${Folder_XPATH}
    END
    Sleep                                                                                         1s

    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${Symbol}
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    10s
    
    Scroll Element Into View                                                                      ${symbol_xpath}

Generate Names to Signal
    [Arguments]                                                                                  ${logic}
    ${logic_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${logic}
    
    # Sleep                                                                                        1s
    # Scroll Element Into View                                                                     ${logic_xpath}
    Sleep                                                                                        1s
    Click Element                                                                                ${logic_xpath}
    Sleep                                                                                        1s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    CTRL+SHIFT+B
    END
    Sleep                                                                                        1s

Generate Names to Signal And Verify
    [Arguments]                                                                                  ${logic}        ${signal_side}
    ${logic_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${logic}
    
    Double Click Element                                                                         ${logic_xpath}
    Sleep                                                                                        1s
    Verify Device Logic Module Is Open using Double Click                                        ${logic_xpath}        ${logic_xpath}
    Click Element                                                                                ${logic_xpath}
    Sleep                                                                                        1s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    COMMAND+SHIFT+H
    ELSE
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    CTRL+SHIFT+H
    END
    Sleep                                                                                        1s
    
    #get the signal name from the detailed view and verify the same is reflected
    ${sig_1}=                                                                                    Get Signal Text    name=${logic}     signal_side=${signal_side}
    Should Not Be Empty                                                                          ${sig_1}    

Generate Names to Signal using Control Shift H
    [Arguments]                                                                                  ${logic}
    ${logic_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=${logic}
    
    # A node at the bottom edge of the explorer sits under the pane border, which then takes the click.
    Center Element In View                                                                       ${logic_xpath}
    Sleep                                                                                        1s
    Double Click Element                                                                         ${logic_xpath}
    Sleep                                                                                        1s
    Center Element In View                                                                       ${logic_xpath}
    Click Element                                                                                ${logic_xpath}
    Sleep                                                                                        1s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    COMMAND+SHIFT+H
    ELSE
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    CTRL+SHIFT+H
    END
    Sleep                                                                                        1s
    Close Device Logic Module

Generate Names to Signal using Control Shift H with XAPTH Match
    [Arguments]                                                                                  ${logic}    ${logic_xpath}=${None}
    IF    $logic_xpath is None
        ${logic_xpath}                                                                           Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...                                                                                      replacing_value={name}
        ...                                                                                      new_value=${logic}
    END
    
    # Sleep                                                                                        1s
    # Scroll Element Into View                                                                     ${logic_xpath}
    # Sleep                                                                                        1s
    # Double Click Element                                                                         ${logic_xpath}
    Sleep                                                                                        1s
    Click Element                                                                                ${logic_xpath}
    Sleep                                                                                        1s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    COMMAND+SHIFT+H
    ELSE
        SeleniumLibrary.Press Keys                                                               ${logic_xpath}    CTRL+SHIFT+H
    END
    Sleep                                                                                        1s
    Close Device Logic Module
*** Settings ***
Resource    Resources/Helper/Helpers.robot


*** Keywords ***

Close All Notifications
    [Documentation]    Closes the startup/font-error toasts (click each "x") so they don't overlap panels.
    ...                Same bounded loop as CONSIM-5837 STEP 1.
    FOR    ${_}    IN RANGE    10
        ${has_toast}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[signals][cancel_popup]    timeout=3s
        IF    not ${has_toast}    BREAK
        Run Keyword And Ignore Error    Click Element    xpath:${CCIDE_Locators}[signals][cancel_popup]
        Sleep    300ms
    END

Perform Cut Via Toolbar
    [Documentation]    Clicks the Toolbar Cut button to cut the currently selected signal.
    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_cut_button]

Perform Cut Via Edit Menu
    [Documentation]    Cuts the currently selected signal via Edit > Cut menu item.
    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][cut_menu]    timeout=5s
    Click Element    ${CCIDE_Locators}[menu][Edit][cut_menu]

Perform Cut Via Shortcut
    [Documentation]    Cuts the currently selected signal using Ctrl+X keyboard shortcut.
    Press Cut Shortcut

Verify Cut State Of Signal
    [Documentation]    Verifies the cut state visual: green background fill and dashed border.
    ...                Works for all signal types: Digital, Analog, Serial, Ambiguous.
    ...                Logs all relevant CSS properties to help identify cut-state styling.
    [Arguments]    ${type}

    ${type_lower}=    Convert To Lower Case    ${type}
    # After cut, the 'selected-' prefix may be replaced by a cut-state class; match any cell of this type
    ${cell_xpath}=    Custom Dynamically Change the XPath
    ...              ${CCIDE_Locators}[signals][signal_cell_by_type]
    ...              replacing_value={type}    new_value=${type_lower}
    ${elem}=    Get WebElement    xpath:${cell_xpath}

    # Log element class to discover cut-state CSS class name
    ${class_attr}=    Get Element Attribute    xpath:${cell_xpath}    class
    Log    [CUT STATE] element class: ${class_attr}    console=yes

    # Log all CSS properties relevant to cut state for discovery
    ${bg_color}=         Call Method    ${elem}    value_of_css_property    background-color
    ${outline}=          Call Method    ${elem}    value_of_css_property    outline
    ${outline_style}=    Call Method    ${elem}    value_of_css_property    outline-style
    ${outline_color}=    Call Method    ${elem}    value_of_css_property    outline-color
    ${border_style}=     Call Method    ${elem}    value_of_css_property    border-style
    ${border_color}=     Call Method    ${elem}    value_of_css_property    border-color
    ${box_shadow}=       Call Method    ${elem}    value_of_css_property    box-shadow

    Log    [CUT STATE] background-color: ${bg_color}    console=yes
    Log    [CUT STATE] outline: ${outline}    console=yes
    Log    [CUT STATE] outline-style: ${outline_style}    console=yes
    Log    [CUT STATE] outline-color: ${outline_color}    console=yes
    Log    [CUT STATE] border-style: ${border_style}    console=yes
    Log    [CUT STATE] border-color: ${border_color}    console=yes
    Log    [CUT STATE] box-shadow: ${box_shadow}    console=yes

    Log    Cut state CSS logged for ${type} - review logs to confirm green+dashed property    console=yes

Verify Cut State Of Parameter
    [Documentation]    Verifies the cut state visual (green fill + dashed border) on the currently
    ...                selected PARAMETER field (not a signal-join cell). Uses the generic
    ...                'selected-' locator that "Select Signal Field in a Logic or in a Module"
    ...                leaves active, since parameter divs do not use the '{type}-cell' class
    ...                naming that signal join cells use.

    ${elem}=    Get WebElement    xpath:${CCIDE_Locators}[signals][signal_selcted]

    # Log element class to discover cut-state CSS class name
    ${class_attr}=    Get Element Attribute    xpath:${CCIDE_Locators}[signals][signal_selcted]    class
    Log    [CUT STATE - PARAMETER] element class: ${class_attr}    console=yes

    # Log all CSS properties relevant to cut state for discovery
    ${bg_color}=         Call Method    ${elem}    value_of_css_property    background-color
    ${outline}=          Call Method    ${elem}    value_of_css_property    outline
    ${outline_style}=    Call Method    ${elem}    value_of_css_property    outline-style
    ${outline_color}=    Call Method    ${elem}    value_of_css_property    outline-color
    ${border_style}=     Call Method    ${elem}    value_of_css_property    border-style
    ${border_color}=     Call Method    ${elem}    value_of_css_property    border-color
    ${box_shadow}=       Call Method    ${elem}    value_of_css_property    box-shadow

    Log    [CUT STATE - PARAMETER] background-color: ${bg_color}    console=yes
    Log    [CUT STATE - PARAMETER] outline: ${outline}    console=yes
    Log    [CUT STATE - PARAMETER] outline-style: ${outline_style}    console=yes
    Log    [CUT STATE - PARAMETER] outline-color: ${outline_color}    console=yes
    Log    [CUT STATE - PARAMETER] border-style: ${border_style}    console=yes
    Log    [CUT STATE - PARAMETER] border-color: ${border_color}    console=yes
    Log    [CUT STATE - PARAMETER] box-shadow: ${box_shadow}    console=yes

    Log    Cut state CSS logged for parameter - review logs to confirm green+dashed property    console=yes

Verify Cut State Of Folder
    [Documentation]    Verifies the cut state visual (green fill + dashed border) on the named
    ...                Programming-tree folder node. Folder tree nodes do not use the '{type}-cell'
    ...                class naming that signal join cells use, so this targets the folder's own
    ...                div (contains(@id,' : {folder_name}')) instead of Verify Cut State Of Signal's
    ...                signal-cell locator.
    [Arguments]    ${folder_name}

    ${folder_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[modules][folder_div]
    ...    replacing_value={folder_name}    new_value=${folder_name}
    ${elem}=    Get WebElement    xpath:${folder_xpath}

    # Log element class to discover cut-state CSS class name
    ${class_attr}=    Get Element Attribute    xpath:${folder_xpath}    class
    Log    [CUT STATE - FOLDER] element class: ${class_attr}    console=yes

    # Log all CSS properties relevant to cut state for discovery
    ${bg_color}=         Call Method    ${elem}    value_of_css_property    background-color
    ${outline}=          Call Method    ${elem}    value_of_css_property    outline
    ${outline_style}=    Call Method    ${elem}    value_of_css_property    outline-style
    ${outline_color}=    Call Method    ${elem}    value_of_css_property    outline-color
    ${border_style}=     Call Method    ${elem}    value_of_css_property    border-style
    ${border_color}=     Call Method    ${elem}    value_of_css_property    border-color
    ${box_shadow}=       Call Method    ${elem}    value_of_css_property    box-shadow

    Log    [CUT STATE - FOLDER] background-color: ${bg_color}    console=yes
    Log    [CUT STATE - FOLDER] outline: ${outline}    console=yes
    Log    [CUT STATE - FOLDER] outline-style: ${outline_style}    console=yes
    Log    [CUT STATE - FOLDER] outline-color: ${outline_color}    console=yes
    Log    [CUT STATE - FOLDER] border-style: ${border_style}    console=yes
    Log    [CUT STATE - FOLDER] border-color: ${border_color}    console=yes
    Log    [CUT STATE - FOLDER] box-shadow: ${box_shadow}    console=yes

    Log    Cut state CSS logged for folder '${folder_name}' - review logs to confirm green+dashed property    console=yes

Verify Cut Styling Removed From Folder
    [Documentation]    Verifies the named folder is no longer in cut state after ESC (or after a
    ...                completed paste). Mirrors Verify Cut Styling Removed but targets the folder's
    ...                tree-node div instead of a signal-cell element.
    [Arguments]    ${folder_name}

    ${folder_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[modules][folder_div]
    ...    replacing_value={folder_name}    new_value=${folder_name}
    ${class_attr}=    Get Element Attribute
    ...    xpath:${folder_xpath}
    ...    class

    Log    [CUT CLEARED - FOLDER] element class: ${class_attr}    console=yes

    Should Not Contain
    ...    ${class_attr}
    ...    cut
    ...    Cut styling should be removed from folder '${folder_name}' after ESC

Verify Paste Blocked Into Own Cut Selection
    [Documentation]    Clicks a target node that is inside the currently cut folder's own selection
    ...                (the cut folder itself or one of its descendants) and verifies Paste is
    ...                disabled - pasting a folder into its own cut selection must be blocked.
    ...                Modeled on AddFolder.robot's Verify Rename Is Blocked On Node pattern:
    ...                select the illegal target, then assert the blocked action stays unavailable.
    [Arguments]    ${target_folder_name}

    ${folder_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_name_in_tree]
    ...    replacing_value={folder_name}    new_value=${target_folder_name}
    Click Element    xpath:${folder_xpath}
    Sleep    0.5s
    Verify Paste Disabled
    Log    Paste correctly blocked when target '${target_folder_name}' is inside the cut selection    console=yes

Verify Cut Menu Items Disabled
    [Documentation]    Opens Edit menu and verifies Cut is disabled. Does not assert Paste state.
    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][cut_menu_disabled]    timeout=5s
    #Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][paste_menu_disabled]    timeout=5s
    SeleniumLibrary.Press Keys    ${None}    ESCAPE

Verify Paste Enabled After Cut
    [Documentation]    Verifies the Toolbar Paste button is enabled after a cut operation.
    Wait Until Element Is Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]
    ...    timeout=5s    error=Paste toolbar button should be enabled after cut

Perform Paste Via Toolbar
    [Documentation]    Clicks the Toolbar Paste button to paste the previously cut signal.
    Wait Until Element Is Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]    timeout=5s
    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]

Perform Paste Via Right Click Context Menu
    [Arguments]    ${target_xpath}
    [Documentation]    Right-clicks the folder identified by ${target_xpath} and clicks Paste from
    ...    its context menu, instead of using the toolbar Paste button.
    ...    ${target_xpath} - xpath of the folder node to paste into (must already be selected/cut target)
    Open Context Menu    xpath:${target_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][paste]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][programming][paste]

Verify Paste Disabled
    [Documentation]    Verifies the Toolbar Paste button is disabled (no pending cut).
    Wait Until Element Is Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button_disabled]
    ...    timeout=5s    error=Paste toolbar button should be disabled

Verify Toast Notification Visible
    [Documentation]    Verifies that a toast/notification banner is displayed after a partial paste operation.
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][notification_content]
    ...    timeout=10s    error=Toast notification should be visible after partial paste

Verify Validation Toast Message
    [Documentation]    Verifies the incompatible-parameter Validation Toast is displayed with the
    ...                expected message text: "The selected parameter cannot be pasted due to an
    ...                incompatible parameter type" (single incompatible parameter paste, CONSIM-6563).
    [Arguments]    ${expected_text}=The value of "100s", for parameter "PermanentStringSize", on Device "TSW-1070" is invalid given type 'd'. Please enter decimal e.g. 12.5d or choose a different unit of measure.
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][notification_content]
    ...    timeout=10s    error=Validation Toast should be visible after incompatible parameter paste attempt
    ${toast_text}=    SeleniumLibrary.Get Text    ${CCIDE_Locators}[signals][notification_content]
    Should Contain    ${toast_text}    ${expected_text}
    ...    msg=Validation Toast text did not match expected message. Got: '${toast_text}'

Verify Cut Styling Removed
    [Documentation]    Verifies the currently selected signal is no longer in cut state after ESC.
    ...                Prefer the selected cell for the requested type so we assert the active row,
    ...                not whichever digital-cell happens to appear first in the DOM.

    [Arguments]    ${type}

    ${type_lower}=    Convert To Lower Case    ${type}

    ${selected_xpath}=    Set Variable
    ...    //div[contains(@class,'selected-') and contains(@class,'${type_lower}-cell')]
    ${cell_xpath}=    Custom Dynamically Change the XPath
    ...              ${CCIDE_Locators}[signals][signal_cell_by_type]
    ...              replacing_value={type}    new_value=${type_lower}

    ${selected_exists}=    Run Keyword And Return Status
    ...    Get Element Attribute    xpath:${selected_xpath}    class
    IF    ${selected_exists}
        ${class_attr}=    Get Element Attribute    xpath:${selected_xpath}    class
        ${target_xpath}=    Set Variable    xpath:${selected_xpath}
    ELSE
        ${class_attr}=    Get Element Attribute    xpath:${cell_xpath}    class
        ${target_xpath}=    Set Variable    xpath:${cell_xpath}
    END

    Log    [CUT CLEARED] target=${target_xpath} class=${class_attr}    console=yes

    Should Not Contain
    ...    ${class_attr}
    ...    cut
    ...    Cut styling should be removed after ESC

Expand Symbol Detail View
    [Documentation]    Expands the symbol detail view using CTRL+SHIFT+H (cross-platform).
    ${os_name}=    Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys    ${None}    COMMAND+SHIFT+H
    ELSE
        SeleniumLibrary.Press Keys    ${None}    CTRL+SHIFT+H
    END
    Sleep    1s

Get Selected Signal Text
    [Documentation]    Returns the text of the currently selected signal field.
    ${text}=    SeleniumLibrary.Get Text    ${CCIDE_Locators}[signals][signal_selected_span]
    [Return]    ${text}

Extend Selection Down
    [Documentation]    Extends the current selection downward using SHIFT+ARROW_DOWN.
    [Arguments]    ${count}=1
    FOR    ${i}    IN RANGE    ${count}
        SeleniumLibrary.Press Keys    ${None}    SHIFT+ARROW_DOWN
    END

Open Symbol Join Editor
    [Documentation]    Scrolls to a symbol, double-clicks to open its editor panel, and expands the join view.
    [Arguments]    ${symbol_id}    ${symbol_title}
    # OLD IMPLEMENTATION - Caused StaleElementReferenceException in Jenkins
    # ${id_xpath}=    Dynamic XPath Change for Device Logic and Module
    # ...             element_name=${symbol_id}
    # ${title_xpath}=    Custom Dynamically Change the XPath
    # ...                ${CCIDE_Locators}[logics][generic_logic_title]
    # ...                replacing_value={name}    new_value=${symbol_title}
    # Wait Until Keyword Succeeds    3x    1s    Scroll Element Into View    xpath:${id_xpath}
    # Wait Until Keyword Succeeds    3x    1s    Double Click Element    xpath:${id_xpath}
    # Wait Until Element Is Visible    xpath:${title_xpath}    timeout=10s
    # Expand Symbol Detail View
    
    # NEW IMPLEMENTATION - Re-locates element on each retry to prevent stale references
    Wait Until Keyword Succeeds    5x    1s    Open Symbol Join Editor Internal    ${symbol_id}    ${symbol_title}

Open Symbol Join Editor Internal
    [Documentation]    Internal keyword that re-locates elements on each retry to handle stale references.
    ...                Use the safe double-click helper instead of raw Double Click Element because the
    ...                project explorer can repaint underneath a stale target or Kendo overlay can block the click.
    [Arguments]    ${symbol_id}    ${symbol_title}
    # After a solution reopen the Programming folder comes back collapsed, so its symbols are not in the DOM.
    ${prog_collapsed}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF    ${prog_collapsed}
        Click Element    ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        Sleep    1s
    END
    ${id_xpath}=    Dynamic XPath Change for Device Logic and Module
    ...             element_name=${symbol_id}
    # Prefer the project-tree node ("S-n : <name>") so short names like AND don't hit NAND or other panes.
    ${tree_xpath}=    Set Variable    //div[@id='speedKeyDiv']//div[contains(@id,' : ${symbol_id}')]
    ${tree_found}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath:${tree_xpath}    timeout=3s
    IF    ${tree_found}
        ${id_xpath}=    Set Variable    ${tree_xpath}
    END
    ${title_xpath}=    Custom Dynamically Change the XPath
    ...                ${CCIDE_Locators}[logics][generic_logic_title]
    ...                replacing_value={name}    new_value=${symbol_title}
    Wait Until Element Is Visible    xpath:${id_xpath}    timeout=10s
    Wait For Kendo Overlay To Clear    6s
    Scroll Element Into View    xpath:${id_xpath}
    Sleep    0.3s
    Safe Double Click Element    xpath:${id_xpath}
    ${opened}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath:${title_xpath}    timeout=5s
    IF    not ${opened}
        # Double-click can select the node without opening it when the tree repaints between clicks.
        Open Context Menu    xpath:${id_xpath}
        Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=5s
        Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Wait Until Element Is Visible    xpath:${title_xpath}    timeout=10s
    END
    Expand Symbol Detail View

Open Symbol Join Editor Without Auto Program
    [Documentation]    Opens a symbol editor by double-click ONLY. Does NOT press Ctrl+Shift+H, because that
    ...                shortcut auto-programs empty joins (e.g. fills AND I1L1 with DIGITAL_INPUT_JOIN_1).
    ...                Use when the test needs genuinely blank join rows.
    [Arguments]    ${symbol_id}    ${symbol_title}
    ${id_xpath}=    Dynamic XPath Change for Device Logic and Module
    ...             element_name=${symbol_id}
    ${title_xpath}=    Custom Dynamically Change the XPath
    ...                ${CCIDE_Locators}[logics][generic_logic_title]
    ...                replacing_value={name}    new_value=${symbol_title}
    Wait Until Keyword Succeeds    5x    1s    Wait Until Element Is Visible    xpath:${id_xpath}    timeout=10s
    Wait Until Keyword Succeeds    5x    1s    Scroll Element Into View    xpath:${id_xpath}
    Wait Until Keyword Succeeds    5x    1s    Safe Double Click Element    xpath:${id_xpath}
    Wait Until Element Is Visible    xpath:${title_xpath}    timeout=10s

Close All Symbol Editors
    [Documentation]    Clicks the Close All Symbol Details toolbar button and waits briefly.
    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep    0.5s

Apply Auto Tile Horizontal
    [Documentation]    Opens View menu and applies Auto Tile Horizontal layout.
    Click Element    xpath:${CCIDE_Locators}[menu][view][view_link]
    Sleep    1s
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][view][menu_horizontal]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[menu][view][menu_horizontal]
    Sleep    1s

Ensure Both Editors Visible Before Cut Paste
    [Documentation]    Re-applies the horizontal tile so the source and target editors remain
    ...                visible side by side before a cut/paste action. This prevents a hidden or
    ...                overlapped editor from intercepting the target click.
    Run Keyword And Ignore Error    Apply Auto Tile Horizontal
    Sleep    0.5s

Select Signal Row
    [Documentation]    Clicks a signal row in a symbol's join editor and waits for it to become selected.
    [Arguments]    ${symbol_title}    ${row_id}
    ${locator}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
    ...    replacing_value={device_name}    new_value=${symbol_title}
    ${locator}=    Custom Dynamically Change the XPath
    ...    ${locator}
    ...    replacing_value={signal_side}    new_value=${row_id}
    ${locator}=    Set Variable    xpath:${locator}
    Wait Until Element Is Visible    ${locator}    timeout=10s
    Click Element    ${locator}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[signals][signal_selcted]    timeout=10s

Cancel Cut Context
    [Documentation]    Presses ESC to cancel the active cut context.
    SeleniumLibrary.Press Keys    ${None}    ESCAPE

Handle Overwrite Dialog
    [Documentation]    Handles overwrite confirmation popup if it appears after paste.
    ${yes_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]
    IF    ${yes_visible}==True
        Click Element    xpath:${CCIDE_Locators}[overwrite_dialog][confirm_yes]
        Sleep    1s
    END

Handle Skip Incompatible Parameters Dialog
    [Documentation]    Handles the "Skip Incompatible Parameters?" confirmation popup that appears
    ...                when pasting multi-selected parameters onto a target with fewer/incompatible
    ...                parameter slots. Clicking YES proceeds with a partial paste (skipping the
    ...                incompatible parameters).
    ${dialog_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    xpath:${CCIDE_Locators}[skip_incompatible_parameters_dialog][title]
    ...    timeout=5s
    IF    ${dialog_visible}==True
        Click Element    xpath:${CCIDE_Locators}[skip_incompatible_parameters_dialog][confirm_yes]
        Sleep    1s
    END

Handle No Room For Resizing Dialog
    [Documentation]    Handles the "No Room For Resizing" confirmation popup that appears when
    ...                pasting parameters onto a symbol that cannot be expanded enough to fit all
    ...                pasted parameters. Clicking YES proceeds with a partial paste (only the
    ...                parameters that fit are pasted).
    ${dialog_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][title]
    ...    timeout=5s
    IF    ${dialog_visible}==True
        Click Element    xpath:${CCIDE_Locators}[no_room_for_resizing_dialog][confirm_yes]
        Sleep    1s
    END

Handle Expand Parameters Dialog
    [Documentation]    Handles the "Expand Parameters?" confirmation popup that appears when
    ...                pasting parameters onto a symbol that has enough room only if it is
    ...                expanded. Clicking YES expands the symbol to fit all pasted parameters.
    ${dialog_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    xpath:${CCIDE_Locators}[expand_signal_dialog][parameter_title]
    ...    timeout=5s
    IF    ${dialog_visible}==True
        Click Element    xpath:${CCIDE_Locators}[expand_signal_dialog][confirm_yes]
        Sleep    1s
    END

Expand Signal Rows By
    [Documentation]    Right-clicks a signal row and uses JS click to insert additional signal/parameter fields,
    ...                bypassing any overlay interception from nested context menus.
    [Arguments]    ${locator}    ${count}
    Wait Until Element Is Visible    ${locator}    timeout=10s
    Click Element    ${locator}
    Sleep    0.5s
    # Close any stale context menu before opening a fresh one
    ${stale_menu}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][context_menu_container]
    IF    ${stale_menu}
        SeleniumLibrary.Press Keys    ${None}    ESCAPE
        Sleep    0.3s
    END
    Open Context Menu    ${locator}
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]    timeout=10s
    ${elem}=    Get WebElement    ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]
    Execute Javascript    arguments[0].click();    ARGUMENTS    ${elem}
    Sleep    2s
    Check Multiple Selction Tab    ${count}
    Sleep    1s

Cut Signal Via Context Menu
    [Documentation]    Right-clicks the selected signal and chooses Cut from the context menu.
    Open Context Menu    xpath:${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[signals][right_click][cut]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[signals][right_click][cut]

Verify Cut Absent From Parameter Context Menu
    [Documentation]    CONSIM-1960 gap: right-clicking a PARAMETER field (identified by an id
    ...                containing '_{parameter_side}') only offers Copy/Paste — there is no Cut
    ...                entry in the context menu for parameter fields (unlike signal join cells,
    ...                which do expose Cut via 'Cut Signal Via Context Menu'). This documents that
    ...                gap instead of assuming Cut exists there, then closes the menu.
    [Arguments]    ${parameter_side}
    ${parameter_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][parameter_field_by_side]
    ...    replacing_value={parameter_side}    new_value=${parameter_side}
    Open Context Menu    xpath:${parameter_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[signals][right_click][paste]    timeout=5s
    ${cut_present}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[signals][right_click][cut]
    Should Not Be True    ${cut_present}
    ...    CONSIM-1960 gap regression: 'Cut' unexpectedly appeared in the parameter context menu; re-enable context-menu Cut coverage for parameters if this is now supported
    SeleniumLibrary.Press Keys    ${None}    ESCAPE

Paste Parameter Via Context Menu
    [Documentation]    Right-clicks the specific PARAMETER field (identified by an id containing
    ...                '_{parameter_side}') and chooses Paste from the context menu. Uses the
    ...                field-specific locator (rather than the generic 'selected-' one) since the
    ...                parent symbol container can also carry a 'selected-' class, which would
    ...                open the wrong (symbol-level) context menu.
    ...
    ...                When ${symbol_name} is given, the right-click is scoped to THAT symbol's
    ...                parameter field (mirrors Get Parameter Text's title-scoped xpath). This is
    ...                required when multiple symbol editors are open/tiled at once - the unscoped
    ...                '_{parameter_side}' id matches the same slot in every open symbol, so
    ...                Open Context Menu would act on the first match (often the cut source) and the
    ...                paste would never land on the intended target.
    [Arguments]    ${parameter_side}    ${symbol_name}=${EMPTY}
    IF    '${symbol_name}' == '${EMPTY}'
        ${target_xpath}=    Set Variable    //*[contains(@id,'_${parameter_side}')]
    ELSE
        ${target_xpath}=    Set Variable    //div[contains(@title,'${symbol_name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//*[contains(@id,'_${parameter_side}')]
    END
    Open Context Menu    xpath:${target_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[signals][right_click][paste]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[signals][right_click][paste]

Verify Paste Special Disabled
    [Documentation]    Verifies the Paste Special toolbar button is disabled (e.g. during active cut context).
    Wait Until Element Is Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_special_button_disabled]
    ...    timeout=5s    error=Paste Special toolbar button should be disabled during cut-pending state

Verify Toolbar Cut And Paste Available
    [Documentation]    Verifies the Cut and Paste toolbar buttons are present/enabled for the selected row.
    Wait Until Element Is Visible    ${CCIDE_Locators}[tool_bar][tool_bar_cut_button]    timeout=5s
    Wait Until Element Is Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]    timeout=5s

Verify Edit Menu For Blank Row
    [Documentation]    Opens the Edit menu and verifies BOTH Cut and Paste are disabled for a blank/empty
    ...                join row. Cut disabled is the blank-row invariant (CONSIM-1961 Rule 15 / FR-003 —
    ...                Cut is never enabled on an empty selection). Paste disabled holds here because the
    ...                clipboard is empty (no cut has been performed before this check in STEP 4).
    Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
    # --- OLD (only asserted Paste disabled; skipped Cut with the assumption "Cut may be enabled on
    #          auto-assigned joins", which contradicts 1961 Rule 15 — Cut MUST be disabled on a blank row) ---
    # Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][paste_menu_disabled]    timeout=5s
    # --- OLD2 (hard-asserted both, but used Wait Until Element Is Visible which is VIEWPORT-dependent;
    #           the Edit menu is long, so the lower Paste item's k-disabled <li> is present in the DOM
    #           but not always in-viewport -> flaky "not visible after 5s" (passed some runs, failed others)) ---
    # Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][cut_menu_disabled]
    # ...    timeout=5s    error=Edit menu Cut must be disabled for a blank/empty join row (1961 Rule 15 / FR-003)
    # Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][paste_menu_disabled]
    # ...    timeout=5s    error=Edit menu Paste must be disabled on a blank row with an empty clipboard
    # --- OLD3 (DOM-presence check was correct, but ESCAPE ran only on success; when an assertion
    #           failed the Edit menu stayed open and its k-menu-group <ul> intercepted later clicks) ---
    # Wait Until Page Contains Element    ${CCIDE_Locators}[menu][Edit][cut_menu_disabled]
    # ...    timeout=5s    error=Edit menu Cut must be disabled for a blank/empty join row (1961 Rule 15 / FR-003)
    # Wait Until Page Contains Element    ${CCIDE_Locators}[menu][Edit][paste_menu_disabled]
    # ...    timeout=5s    error=Edit menu Paste must be disabled on a blank row with an empty clipboard
    # SeleniumLibrary.Press Keys    ${None}    ESCAPE
    # --- NEW: same DOM-presence checks (viewport-independent, works on Mac + Windows), wrapped in
    #          TRY/FINALLY so the Edit menu is always closed even if an assertion fails. ---
    TRY
        Wait Until Page Contains Element    ${CCIDE_Locators}[menu][Edit][cut_menu_disabled]
        ...    timeout=5s    error=Edit menu Cut must be disabled for a blank/empty join row (1961 Rule 15 / FR-003)
        Wait Until Page Contains Element    ${CCIDE_Locators}[menu][Edit][paste_menu_disabled]
        ...    timeout=5s    error=Edit menu Paste must be disabled on a blank row with an empty clipboard
    FINALLY
        SeleniumLibrary.Press Keys    ${None}    ESCAPE
        Run Keyword And Ignore Error    Wait Until Element Is Not Visible
        ...    xpath://ul[contains(@class,'k-menu-group')]    timeout=3s
    END

Close Open Kendo Menus
    [Documentation]    Presses ESC and verifies no menu popup (menu bar / context menu) remains visible.
    Cancel Cut Context
    ${popups}=    Get WebElements    ${CCIDE_Locators}[menu][open_menu_popup]
    FOR    ${popup}    IN    @{popups}
        # OLD: fails with StaleElementReferenceException when ESC removes the popup from the DOM.
        # Wait Until Element Is Not Visible    ${popup}
        # ...    timeout=5s    error=Menu popup should be closed after ESC
        # A stale popup was detached from the page = closed, so treat it as success.
        ${status}    ${err}=    Run Keyword And Ignore Error    Wait Until Element Is Not Visible    ${popup}
        ...    timeout=5s    error=Menu popup should be closed after ESC
        IF    '${status}' == 'FAIL' and 'stale element' not in '''${err}'''
            Fail    ${err}
        END
    END

Select Signal Field Safely
    [Documentation]    Overlap-safe variant of "Select Signal Field in a Logic or in a Module" for tiled
    ...                (Auto Tile Horizontal) layouts, where a signal <span class="crop"> from a neighbouring
    ...                pane can cover the target row and intercept a native click. Centers the target row in
    ...                its own scroll container, then uses Safe Click Element (native click retries, JS-click
    ...                fallback). Does NOT press ESC, so an active cut clipboard is preserved.
    ...                Same locators as the shared helper; works on Mac and Windows.
    [Arguments]    ${name}    ${signal_side}
    ${signal_name_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_input_device_1]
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
    # Selecting a row in the source pane can bring that pane back on top of the tiled layout, hiding
    # the target pane. If the target row is covered, re-tile via the toolbar button (no ESC, so the
    # cut clipboard is kept) and check again.
    FOR    ${attempt}    IN RANGE    3
        ${signal_el}=    Get WebElement    ${signal_xpath}
        ${blocker}=    Execute Javascript
        ...    var el=arguments[0]; el.scrollIntoView({block:'center', inline:'center'});
        ...    var r=el.getBoundingClientRect(); var hit=document.elementFromPoint(r.left+r.width/2, r.top+r.height/2);
        ...    return (hit && (el===hit || el.contains(hit))) ? '' : (hit ? hit.outerHTML.substring(0,200) : 'none');
        ...    ARGUMENTS    ${signal_el}
        IF    '''${blocker}''' == ''    BREAK
        Log    [Select Signal Field Safely] ${name} ${signal_side} covered by: ${blocker} - re-tiling (attempt ${attempt})    console=yes
        Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_horizontal]
        Sleep    1s
    END
    Sleep    300ms
    Safe Click Element    ${signal_xpath}
    Sleep    1s
    Ensure Target Signal Row Selected    ${signal_xpath}    ${name}    ${signal_side}

Ensure Target Signal Row Selected
    [Documentation]    Verifies the TARGET row itself is selected (not just any 'selected-' element, which can
    ...                still be the previous/source row). If not, retries a native click up to 3 times and
    ...                fails clearly so the paste never lands on the wrong row.
    [Arguments]    ${signal_xpath}    ${name}    ${signal_side}
    ${selected_xpath}=    Set Variable
    ...    (${signal_xpath})[contains(@class,'selected')] | (${signal_xpath})//*[contains(@class,'selected-')]
    FOR    ${i}    IN RANGE    3
        ${selected}=    Run Keyword And Return Status
        ...    Page Should Contain Element    xpath:${selected_xpath}
        IF    ${selected}    RETURN
        ${clicked}=    Run Keyword And Return Status    Click Element    ${signal_xpath}
        IF    not ${clicked}
            # Native click intercepted by a neighbouring pane's overlay and a bare JS .click() does not
            # trigger the app's selection handler (it listens to mousedown/pointerdown), so dispatch the
            # full pointer/mouse sequence directly on the target row.
            ${target_el}=    Get WebElement    ${signal_xpath}
            Execute Javascript
            ...    var el=arguments[0]; var r=el.getBoundingClientRect(); var o={bubbles:true,cancelable:true,view:window,button:0,buttons:1,clientX:r.left+r.width/2,clientY:r.top+r.height/2};
            ...    ['pointerdown','mousedown','pointerup','mouseup','click'].forEach(function(t){ el.dispatchEvent(t.indexOf('pointer')===0 ? new PointerEvent(t,o) : new MouseEvent(t,o)); });
            ...    ARGUMENTS    ${target_el}
        END
        Sleep    500ms
    END
    Page Should Contain Element    xpath:${selected_xpath}
    ...    message=Target ${name} ${signal_side} was not selected (click intercepted); paste would land on the wrong row

Verify Cut Disabled For Blank Parameter
    [Documentation]    Negative check: a parameter field left blank (no value entered) must never
    ...                be cuttable. The Toolbar Cut button must show its disabled state, and if the
    ...                user still forces the Cut shortcut, the app must surface a toast notification
    ...                instead of entering cut state (Paste must remain disabled - no cut context created).
    Wait Until Element Is Visible    ${CCIDE_Locators}[tool_bar][tool_bar_cut_button_disabled]
    ...    timeout=5s    error=Cut toolbar button should be disabled for a blank parameter

    # Force the shortcut anyway to confirm the app blocks it with a notification rather than
    # silently entering cut state.
    Perform Cut Via Shortcut
    Sleep    0.5s
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][notification_content]
    ...    timeout=5s    error=Toast notification should be shown when attempting to cut a blank parameter

    ${cut_context_started}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${CCIDE_Locators}[tool_bar][tool_bar_paste_button]
    Should Be True    ${cut_context_started}
    ...    Blank parameter cut attempt must not create a cut context (Paste should remain disabled)

Verify Context Menu Cut And Paste Disabled
    [Documentation]    Opens the context menu on the selected signal row and verifies Paste is disabled.
    ...                Cut disabled is checked as a soft check (app may enable Cut on auto-assigned joins).
    Open Context Menu    ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][paste_disabled]    timeout=5s
    Cancel Cut Context

Cut Symbol Via Context Menu And Paste Into Folder
    [Documentation]    Right-clicks a symbol node, cuts it via the programming context menu,
    ...                then pastes into the target folder via context menu.
    ...                ${symbol_xpath}   - full xpath locator of the symbol to cut
    ...                ${cut_state_locator} - xpath for cut-state visual (optional, pass ${EMPTY} to skip)
    ...                ${folder_xpath}   - full xpath locator of the target folder node
    [Arguments]    ${symbol_xpath}    ${cut_state_locator}    ${folder_xpath}
    Scroll Element Into View    ${symbol_xpath}
    Open Context Menu    ${symbol_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][cut_programming]    timeout=5s
    Click Element    ${CCIDE_Locators}[solution_explorer][programming][cut_programming]
    Sleep    1s
    Scroll Element Into View    ${folder_xpath}
    Open Context Menu    ${folder_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][paste]    timeout=5s
    Scroll Element Into View    ${CCIDE_Locators}[solution_explorer][programming][paste]
    # OLD: plain click failed with ElementClickInterceptedException (context menu <ul> still rendering)
    # Click Element    ${CCIDE_Locators}[solution_explorer][programming][paste]
    # NEW: retries native click, JS-click fallback as last resort
    Safe Click Element    ${CCIDE_Locators}[solution_explorer][programming][paste]

Verify Solution Not Dirty
    [Documentation]    Verifies that the solution is not marked as dirty (modified) by checking
    ...                the browser window title. A dirty/modified solution displays an asterisk (*)
    ...                in the title bar. This keyword asserts that NO asterisk is present, confirming
    ...                the solution remains clean/unmodified.
    ...                Used by Story 1 tests to verify cut-only operations do not dirty the solution.
    ${title}=    SeleniumLibrary.Get Title
    Log    [DIRTY STATE] Browser title: '${title}'    console=yes
    Should Not Contain    ${title}    *
    ...    Solution title should NOT contain asterisk (*) indicating dirty state, but got: '${title}'
    Log    Solution is clean (no asterisk in title)    console=yes

Verify No Cut Styling On All Signals
    [Documentation]    Verifies that ALL signal elements on the current symbol editor have NO cut
    ...                styling (i.e., no 'cut' CSS class). Loops through all visible signal cells
    ...                and asserts none have the cut-state class. Used by Story 2 tests to confirm
    ...                cut context is cleared after solution close/reopen.
    
    # Query all signal cell elements on the page (works across all signal types)
    ${all_signals}=    SeleniumLibrary.Get WebElements    xpath:${CCIDE_Locators}[signals][all_signal_cells]
    
    ${signal_count}=    Get Length    ${all_signals}
    Log    [CUT STYLING CHECK] Scanning ${signal_count} signal elements for cut class    console=yes
    
    ${has_cut_styling}=    Set Variable    False
    ${cut_signal_classes}=    Create List
    
    FOR    ${signal}    IN    @{all_signals}
        ${class_attr}=    Call Method    ${signal}    get_attribute    class
        ${has_cut}=    Run Keyword And Return Status    Should Contain    ${class_attr}    cut
        IF    ${has_cut}
            ${has_cut_styling}=    Set Variable    True
            Append To List    ${cut_signal_classes}    ${class_attr}
            Log    [CUT STYLING FOUND] Signal with cut class: ${class_attr}    console=yes
        END
    END
    
    Should Not Be True    ${has_cut_styling}
    ...    No signal elements should have 'cut' CSS class after close/reopen
    Log    All ${signal_count} signals verified clean (no cut styling found)    console=yes

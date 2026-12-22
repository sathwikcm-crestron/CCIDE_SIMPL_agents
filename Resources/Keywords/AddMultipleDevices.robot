*** Settings ***
Documentation     Keywords for adding multiple devices at once (Shift + Double Click) from the Device Library pane
...               and from the Project Tree "Add Device" dialog.
Resource          Resources/Helper/Helpers.robot
Resource          Resources/Keywords/AddDevice.robot
Resource          Resources/Keywords/CompilationLogic.robot
Resource          Resources/Keywords/Routing.robot
Resource          Resources/Keywords/SPlusCompile.robot
Library           Resources/Utils/modifier_click.py


*** Variables ***
${AMD_PARTIAL_ADD_TOAST}          Unable to add all instances of
${AMD_MAX_ERROR}                  Number of devices cannot be more than 100
${AMD_MIN_ERROR}                  Number of devices must be 1 or more.


*** Keywords ***
# ----------------------------------------------------------------------------------------------------------------------
# Device Library
# ----------------------------------------------------------------------------------------------------------------------
Get Library Device XPath
    [Documentation]    Filters the Device Library (Crestron or ThirdParty) for ``device`` and returns its item locator.
    [Arguments]    ${device}    ${library}=Crestron
    # Ensure Devices Panel Visible waits for the All toggle, which only exists in Crestron mode.
    ${switched}=    Execute Javascript
    ...    var r = document.querySelector("#Devices input[value='Crestron']");
    ...    if (r && !r.classList.contains('k-checked')) { r.click(); return true; } return false;
    IF    ${switched}    Sleep    1s
    Ensure Devices Panel Visible
    Wait For Kendo Overlay To Clear    6s
    IF    '${library}' == 'ThirdParty'
        Safe Click Element    ${CCIDE_Locators}[devices][third_library]
    ELSE
        Safe Click Element    ${CCIDE_Locators}[devices][crestron]
    END
    # The All/Category grouping toggle only exists for the Crestron library.
    ${has_all}=    Run Keyword And Return Status    Wait Until Element Is Visible    ${CCIDE_Locators}[devices][all]    timeout=2s
    IF    ${has_all}    Safe Click Element    ${CCIDE_Locators}[devices][all]
    Clear Element Text    ${CCIDE_Locators}[devices][search_box]
    Input Text    ${CCIDE_Locators}[devices][search_box]    ${device}
    # Third-Party drivers sit under Type > Manufacturer > Control Method folders that stay collapsed after filtering.
    IF    '${library}' == 'ThirdParty'    Expand Device Library Tree
    ${literal}=    Build XPath String Literal    ${device}
    ${item_xpath}=    Custom Dynamically Change the XPath    ${CCIDE_Locators}[devices][device_spec_by_name_xpath_literal]
    ...    replacing_value={name}    new_value=${literal}
    Wait Until Page Contains Element    ${item_xpath}    timeout=10s
    ${item}=    Get WebElement    ${item_xpath}
    Execute Javascript    arguments[0].scrollIntoView({block:'center'});    ARGUMENTS    ${item}
    Wait Until Element Is Visible    ${item_xpath}    timeout=5s
    RETURN    ${item_xpath}

Expand Device Library Tree
    Sleep    1s
    FOR    ${_}    IN RANGE    6
        ${clicked}=    Execute Javascript
        ...    var n = 0;
        ...    document.querySelectorAll('#Devices li[aria-expanded="false"]').forEach(function(li){
        ...    var t = li.querySelector('.k-treeview-toggle'); if (t && t.querySelector('span, svg')) { t.click(); n++; } });
        ...    return n;
        IF    ${clicked} == 0    BREAK
        Sleep    1s
    END

Open Add Multiple Devices Dialog From Library
    [Arguments]    ${device}    ${library}=Crestron
    ${item_xpath}=    Get Library Device XPath    ${device}    ${library}
    Double Click Element With Keys Held    ${item_xpath}    SHIFT
    Add Multiple Devices Dialog Should Be Open
    RETURN    ${item_xpath}

Add Multiple Devices From Library
    [Documentation]    Shift + Double Clicks ``device`` in the Device Library, confirms ``quantity`` and returns the tree ids
    ...                of the devices that were added. ``expected`` is the number the program has room for.
    [Arguments]    ${device}    ${quantity}    ${tree_name}=${device}    ${expected}=${quantity}    ${library}=Crestron
    ...    ${expand}=${False}
    IF    ${expand}    Expand Hardware Tree
    @{before}=    Get Hardware Device Ids    ${tree_name}
    Open Add Multiple Devices Dialog From Library    ${device}    ${library}
    Enter Device Quantity    ${quantity}
    Confirm Add Multiple Devices
    @{added}=    Wait For Devices Added    ${tree_name}    ${before}    ${expected}    ${expand}
    RETURN    @{added}

Add Single Device From Library
    [Documentation]    Plain double-click (no modifier) and returns the id of the one device that was added.
    [Arguments]    ${device}    ${tree_name}=${device}    ${library}=Crestron
    Expand Hardware Tree
    @{before}=    Get Hardware Device Ids    ${tree_name}
    ${item_xpath}=    Get Library Device XPath    ${device}    ${library}
    Double Click Element    ${item_xpath}
    Add Multiple Devices Dialog Should Not Be Open
    @{added}=    Wait For Devices Added    ${tree_name}    ${before}    1    ${True}
    RETURN    ${added}[0]

# ----------------------------------------------------------------------------------------------------------------------
# Project Tree "Add Device" dialog
# ----------------------------------------------------------------------------------------------------------------------
Open Add Device Picker
    [Documentation]    Opens the Add Device dialog on ``slot_xpath`` via right-click > Add Device, or by double-clicking it.
    [Arguments]    ${slot_xpath}    ${method}=right_click
    Expand Hardware Tree
    Wait Until Element Is Visible    xpath:${slot_xpath}    timeout=10s
    IF    '${method}' == 'right_click'
        Open Context Menu for xpath    ${slot_xpath}
        Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]    timeout=10s
        Click Element    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][addDevice]
    ELSE
        # The first double-click right after the tree re-renders can just select the node.
        Wait Until Keyword Succeeds    20s    1s    Double Click Slot And Wait For Add Device Picker    ${slot_xpath}
    END
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s

Double Click Slot And Wait For Add Device Picker
    [Arguments]    ${slot_xpath}
    Double Click Element    xpath:${slot_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=4s

Get Add Device Picker Item
    [Arguments]    ${device}
    ${item_xpath}=    Custom Dynamically Change the XPath    ${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][device_item]
    ...    replacing_value={name}    new_value=${device}
    Wait Until Page Contains Element    xpath:${item_xpath}    timeout=10s
    ${item}=    Get WebElement    xpath:${item_xpath}
    Execute Javascript    arguments[0].scrollIntoView({block:'center'});    ARGUMENTS    ${item}
    Click Element    xpath:${item_xpath}
    RETURN    xpath:${item_xpath}

Open Add Multiple Devices Dialog From Add Device Picker
    [Arguments]    ${slot_xpath}    ${device}    ${method}=right_click
    Open Add Device Picker    ${slot_xpath}    ${method}
    ${item}=    Get Add Device Picker Item    ${device}
    Double Click Element With Keys Held    ${item}    SHIFT
    Add Multiple Devices Dialog Should Be Open

Add Multiple Devices From Add Device Picker
    [Arguments]    ${slot_xpath}    ${device}    ${quantity}    ${method}=right_click    ${tree_name}=${device}    ${expected}=${quantity}
    @{before}=    Get Hardware Device Ids    ${tree_name}
    Open Add Multiple Devices Dialog From Add Device Picker    ${slot_xpath}    ${device}    ${method}
    Enter Device Quantity    ${quantity}
    Confirm Add Multiple Devices
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    @{added}=    Wait For Devices Added    ${tree_name}    ${before}    ${expected}
    RETURN    @{added}

Add Single Device From Add Device Picker
    [Documentation]    Plain double-click on a device in the Add Device dialog; the dialog adds exactly one device.
    [Arguments]    ${slot_xpath}    ${device}    ${method}=right_click    ${tree_name}=${device}
    @{before}=    Get Hardware Device Ids    ${tree_name}
    Open Add Device Picker    ${slot_xpath}    ${method}
    ${item}=    Get Add Device Picker Item    ${device}
    Double Click Element    ${item}
    Add Multiple Devices Dialog Should Not Be Open
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]    timeout=10s
    @{added}=    Wait For Devices Added    ${tree_name}    ${before}    1
    RETURN    ${added}[0]

# ----------------------------------------------------------------------------------------------------------------------
# Add Multiple Devices dialog
# ----------------------------------------------------------------------------------------------------------------------
Add Multiple Devices Dialog Should Be Open
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]    timeout=10s
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][quantity_input]    timeout=5s

Add Multiple Devices Dialog Should Not Be Open
    # The dialog opens asynchronously after the double-click, so give it time to (wrongly) appear.
    Sleep    1.5s
    Element Should Not Be Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]
    ...    message=Add Multiple Devices dialog was displayed but should not be.

Get Device Quantity
    ${value}=    Get Value    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][quantity_input]
    RETURN    ${value}

Enter Device Quantity
    [Documentation]    The numeric box does not clear with Clear Element Text, so select all and type over it.
    [Arguments]    ${quantity}
    SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][quantity_input]    CTRL+a    ${quantity}
    Sleep    0.3s

Confirm Add Multiple Devices
    Wait Until Element Is Enabled    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][ok_button]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][ok_button]
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]    timeout=10s

Cancel Add Multiple Devices
    Click Element    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][cancel_button]
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]    timeout=10s

Verify Device Quantity Rejected
    [Documentation]    Inline error is shown, OK is disabled and the dialog stays open.
    [Arguments]    ${expected_error}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][error_label]    timeout=5s
    Element Text Should Be    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][error_label]    ${expected_error}
    Page Should Contain Element    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][ok_button_disabled]
    ...    message=OK is enabled although the quantity is invalid.
    Add Multiple Devices Dialog Should Be Open

# ----------------------------------------------------------------------------------------------------------------------
# Hardware tree
# ----------------------------------------------------------------------------------------------------------------------
Expand Hardware Tree
    [Documentation]    Expands every collapsed node in the Solution Explorer; children are not rendered until expanded.
    FOR    ${_}    IN RANGE    8
        # Only click items reported as collapsed; re-clicking a toggle whose icon has not refreshed yet collapses it again.
        ${clicked}=    Execute Javascript
        ...    var n = 0;
        ...    document.querySelectorAll('#solution-explorer-pane li[aria-expanded="false"]').forEach(function(li){
        ...    var t = li.querySelector('.k-treeview-toggle'); if (t && t.querySelector('span, svg')) { t.click(); n++; } });
        ...    return n;
        IF    ${clicked} == 0    BREAK
        Sleep    1s
    END

Get Hardware Device Ids
    [Documentation]    Tree ids (e.g. 'IP-ID-03: TSW-1070') of every device whose name after the slot prefix is ``tree_name``.
    [Arguments]    ${tree_name}
    ${ids}=    Execute Javascript
    ...    var name = arguments[0];
    ...    return Array.from(document.querySelectorAll('div.project-workspace-item')).map(function(e){ return e.id; })
    ...    .filter(function(id){ var i = id.indexOf(': '); return i > 0 && id.substring(i + 2) === name; });
    ...    ARGUMENTS    ${tree_name}
    RETURN    ${ids}

Hardware Device Count Should Be
    [Documentation]    ``expand`` clicks collapsed nodes open first, which moves keyboard focus in the tree.
    [Arguments]    ${tree_name}    ${expected}    ${expand}=${False}
    IF    ${expand}    Expand Hardware Tree
    @{ids}=    Get Hardware Device Ids    ${tree_name}
    ${count}=    Get Length    ${ids}
    Should Be Equal As Integers    ${count}    ${expected}    msg=Expected ${expected} '${tree_name}' devices but found ${count}: ${ids}

Wait For Devices Added
    [Documentation]    Waits until exactly ``expected`` new ``tree_name`` devices exist compared to ``before`` and returns their ids.
    [Arguments]    ${tree_name}    ${before}    ${expected}    ${expand}=${False}
    ${target}=    Evaluate    len($before) + int($expected)
    ${ok}=    Run Keyword And Return Status
    ...    Wait Until Keyword Succeeds    20s    1s    Hardware Device Count Should Be    ${tree_name}    ${target}    ${expand}
    IF    not ${ok}
        ${all_ids}=    Execute Javascript
        ...    return Array.from(document.querySelectorAll('div.project-workspace-item')).map(function(e){ return e.id; }).join(' | ');
        Log    Hardware tree ids: ${all_ids}    WARN
        Hardware Device Count Should Be    ${tree_name}    ${target}    ${expand}
    END
    @{after}=    Get Hardware Device Ids    ${tree_name}
    # Multiset difference: child ids such as 'Input-01: DMC-4K-C' repeat under each DM switcher.
    @{added}=    Evaluate    list((collections.Counter($after) - collections.Counter($before)).elements())    modules=collections
    RETURN    @{added}

Hardware Device Count Should Stay
    [Documentation]    Verifies no ``tree_name`` device was added or removed for a short while.
    [Arguments]    ${tree_name}    ${expected_ids}
    Sleep    2s
    @{ids}=    Get Hardware Device Ids    ${tree_name}
    Lists Should Be Equal    ${ids}    ${expected_ids}    msg=Hardware tree changed although no device should have been added.

Verify Device Is Focused
    [Documentation]    Focus must be on a device from this add. Tree order is not add order: devices with a default
    ...                ID (e.g. CEN-RFGW-EX -> ID-2F) are added first but listed last.
    [Arguments]    @{added_ids}
    ${focused}=    Execute Javascript
    ...    var a = document.activeElement; var item = a ? a.closest('div.project-workspace-item') : null; return item ? item.id : '';
    Should Contain    ${added_ids}    ${focused}    msg=Focus is on '${focused}' instead of a newly added device ${added_ids}.

Verify Device Name And Comment
    [Documentation]    Name must be the catalog name (no auto-increment) and Comment empty. CONSIM-6060 (known degrade on
    ...                Beta 15.01) may auto-populate the comment; that is logged as a warning, not a failure.
    [Arguments]    ${device_id}    ${expected_name}
    Click Element    xpath://div[@id='${device_id}']
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][name]    timeout=10s
    ${name}=    Get Value    ${CCIDE_Locators}[properties][name]
    Should Be Equal    ${name}    ${expected_name}    msg=${device_id} was renamed to '${name}'.
    ${comment}=    Get Value    ${CCIDE_Locators}[properties][comment]
    IF    $comment != ''
        Log    CONSIM-6060 (expected failure): ${device_id} Comment was auto-populated with '${comment}'.    WARN
    END

Verify Devices Name And Comment
    [Arguments]    ${expected_name}    @{device_ids}
    FOR    ${device_id}    IN    @{device_ids}
        Verify Device Name And Comment    ${device_id}    ${expected_name}
    END

Verify Device Ids Are Unique
    # Ids are only unique per parent (every TSW has its own "Slot-01: ... Buttons"), so compare full tree paths.
    @{ids}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('div.project-workspace-item')).map(function(e){
    ...    var path = [], li = e.closest('li');
    ...    while (li) { var own = li.querySelector('div.project-workspace-item'); if (own) { path.unshift(own.id); } li = li.parentElement ? li.parentElement.closest('li') : null; }
    ...    return path.join(' / '); });
    List Should Not Contain Duplicates    ${ids}    msg=Duplicate tree ids found.

Delete Hardware Devices
    [Arguments]    @{device_ids}
    Delete Devices From Hardware Tree Via Context Menu    @{device_ids}
    FOR    ${device_id}    IN    @{device_ids}
        Wait Until Page Does Not Contain Element    xpath://div[@id='${device_id}']    timeout=10s
    END

# ----------------------------------------------------------------------------------------------------------------------
# Toasts
# ----------------------------------------------------------------------------------------------------------------------
Verify Partial Add Toast
    [Documentation]    One "Unable to add all instances of <device>" toast is shown for the operation and does not block the UI.
    [Arguments]    ${device}
    ${toast}=    Custom Dynamically Change the XPath    ${CCIDE_Locators}[add_multiple_devices_dialog][notification_with_text]
    ...    replacing_value={text}    new_value=${AMD_PARTIAL_ADD_TOAST}
    # Earlier partial-add toasts can still be on screen, so scope to this device's toast.
    ${literal}=    Build XPath String Literal    ${device}
    ${toast}=    Set Variable    ${toast}\[contains(normalize-space(.), ${literal})]
    Wait Until Element Is Visible    xpath:${toast}    timeout=10s
    ${count}=    Get Element Count    xpath:${toast}
    Should Be Equal As Integers    ${count}    1    msg=Expected one partial-add toast but found ${count}.
    ${dismissed}=    Run Keyword And Return Status    Wait Until Element Is Not Visible    xpath:${toast}    timeout=15s
    IF    not ${dismissed}
        Log    Partial-add toast for ${device} did not auto-dismiss within 15s; closing it.    WARN
        Dismiss Kendo Notifications
    END

Verify No Toast Is Shown
    ${count}=    Get Element Count    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][notification]
    Should Be Equal As Integers    ${count}    0    msg=An unexpected toast/notification was displayed.

# ----------------------------------------------------------------------------------------------------------------------
# Routing / compile / save
# ----------------------------------------------------------------------------------------------------------------------
Route And Compile Bulk Added Devices
    [Documentation]    Names the first TSW-1070's signals (Ctrl+Shift+H), routes its O1L1 to the AND logic and builds the project.
    [Arguments]    ${device_id}    ${logic}=AND
    Add Logic using Double Click    ${logic}
    Program Signal Names For Symbols    ${device_id}
    # Symbols are titled by device name only; the first matching symbol is the first bulk-added device.
    ${symbol}=    Evaluate    $device_id.split(': ', 1)[-1]
    Route Signal Using Copy and Paste    ${symbol}    O1L1    ${logic}    I1L1
    Make All SPC Symbols Complete
    Click On Save in ToolBar Menu
    Compiling the project    type=xpath
    ...    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    ${output}=    Verify LPZ Generated In Build Output
    Should Not Contain    ${output.lower()}    finished with errors    msg=Build failed: ${output}
    # The docked Build Output pane shrinks the Devices panel so library items scroll out of reach.
    Run Keyword And Ignore Error    Click Element    dom:${CCIDE_ShadowRoot}[close_pane_build_output]

Restart CCIDE And Reopen Solution
    [Arguments]    ${solution_name}
    Click On Save in ToolBar Menu
    # Close All Browsers force-kills the app, so the save must finish first (title loses its '*' dirty marker).
    Wait Until Keyword Succeeds    30s    1s    Solution Should Be Saved
    Sleep    3s
    Close All Browsers
    Launch CCIDE Application
    Open Solution From MRU    ${solution_name}
    # The reopened solution renders with the hardware tree collapsed; slot nodes only exist once expanded.
    Wait Until Keyword Succeeds    60s    3s    Expand Hardware Tree And Wait For Ethernet Slot
    # The explorer state is restored shortly after load and can collapse the tree again, so expand once it settles.
    Sleep    5s
    Wait Until Keyword Succeeds    30s    3s    Expand Hardware Tree And Wait For Ethernet Slot

Expand Hardware Tree And Wait For Ethernet Slot
    Expand Hardware Tree
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]    timeout=3s
    Expand Hardware Tree

Solution Should Be Saved
    ${title}=    SeleniumLibrary.Get Title
    Should Not Contain    ${title}    *    msg=Solution still has unsaved changes: '${title}'

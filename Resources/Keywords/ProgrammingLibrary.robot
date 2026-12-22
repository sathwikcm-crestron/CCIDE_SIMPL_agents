*** Settings ***
Documentation     Keywords for the Programming library pane (logic/module symbols) and placing symbols in the Programming tree.
Resource          Resources/Helper/Helpers.robot
Resource          Resources/Keywords/AddFolder.robot


*** Keywords ***
Select Library View
    [Documentation]    Selects the All or Category view of the Programming library.
    [Arguments]    ${view}
    IF    '${view}' == 'All'
        Safe Click Element    ${CCIDE_Locators}[programming][all]
        Wait Until Element Is Visible    ${CCIDE_Locators}[programming][all_slected]    timeout=5s
    ELSE
        Safe Click Element    ${CCIDE_Locators}[programming][category]
        Wait Until Element Is Visible    ${CCIDE_Locators}[programming][category_slected]    timeout=5s
    END

Select Library Type
    [Documentation]    Selects the Logic or Modules radio button of the Programming library.
    [Arguments]    ${type}
    IF    '${type}' == 'Logic'
        Safe Click Element    ${CCIDE_Locators}[programming][logic]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[programming][modules_form]    timeout=5s
    ELSE
        Safe Click Element    ${CCIDE_Locators}[programming][modules]
        Wait Until Element Is Visible    ${CCIDE_Locators}[programming][modules_form]    timeout=5s
    END

Search Library
    [Arguments]    ${text}
    Clear Library Search
    Input Text    ${CCIDE_Locators}[programming][programming_search_box]    ${text}    clear=False
    Textfield Value Should Be    ${CCIDE_Locators}[programming][programming_search_box]    ${text}
    Sleep    1s

Clear Library Search
    # Clear Element Text raises no input event, so the library would keep filtering on the old text.
    ${box}=    Get WebElement    ${CCIDE_Locators}[programming][programming_search_box]
    Execute Javascript
    ...    arguments[0].value = ''; arguments[0].dispatchEvent(new Event('input', {bubbles: true})); arguments[0].dispatchEvent(new Event('change', {bubbles: true}));
    ...    ARGUMENTS    ${box}
    Textfield Value Should Be    ${box}    ${EMPTY}
    Sleep    1s

Library Should Show
    [Documentation]    Checks each name is listed in the Programming library (symbols and Category nodes are both SymbolSpec rows).
    [Arguments]    @{names}
    FOR    ${name}    IN    @{names}
        ${row}=    Replace String    ${CCIDE_Locators}[programming][symbol_spec_by_name]    {name}    ${name}
        Wait Until Element Is Visible    xpath:${row}    timeout=10s    error='${name}' is not listed in the Programming library.
    END

Library Should Not Show
    [Arguments]    @{names}
    FOR    ${name}    IN    @{names}
        ${row}=    Replace String    ${CCIDE_Locators}[programming][symbol_spec_by_name]    {name}    ${name}
        Element Should Not Be Visible    xpath:${row}    message='${name}' should not be listed in the Programming library.
    END

Add Symbol From Library
    [Documentation]    Selects ``node`` in the Programming tree and double clicks ``name`` in the library to add it there.
    [Arguments]    ${name}    ${node}    ${type}=Logic
    Safe Click Element    xpath:${node}
    Select Library Type    ${type}
    Select Library View    All
    Search Library    ${name}
    ${row}=    Replace String    ${CCIDE_Locators}[programming][symbol_spec_by_name]    {name}    ${name}
    Wait Until Element Is Visible    xpath:${row}    timeout=10s
    Safe Double Click Element    xpath:${row}
    Clear Library Search

Folder Node
    [Arguments]    ${folder}
    ${xpath}=    Replace String    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_by_name]    {folder_name}    ${folder}
    RETURN    ${xpath}

Tree Item
    [Arguments]    ${name}
    ${xpath}=    Replace String    ${CCIDE_Locators}[programming][logic_workspace_item]    {name}    ${name}
    RETURN    ${xpath}

Symbol Should Be Under Programming Node
    [Arguments]    ${name}
    ${xpath}=    Replace String    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][root_item_by_name]    {name}    ${name}
    Wait Until Element Is Visible    xpath:${xpath}    timeout=10s    error='${name}' is not directly under the Programming node.

Symbol Should Be In Folder
    [Documentation]    Checks the folder is expanded and shows ``name`` inside it.
    [Arguments]    ${name}    ${folder}
    ${expanded}=    Replace String    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_expanded_by_name]    {folder_name}    ${folder}
    Wait Until Page Contains Element    xpath:${expanded}    timeout=10s    error=Folder '${folder}' is not expanded.
    ${child}=    Replace String    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_child_by_name]    {parent_name}    ${folder}
    ${child}=    Replace String    ${child}    {child_name}    ${name}
    Wait Until Element Is Visible    xpath:${child}    timeout=10s    error='${name}' is not shown inside folder '${folder}'.

Symbol Should Not Be In Folder
    [Arguments]    ${name}    ${folder}
    ${child}=    Replace String    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_child_by_name]    {parent_name}    ${folder}
    ${child}=    Replace String    ${child}    {child_name}    ${name}
    Page Should Not Contain Element    xpath:${child}    message='${name}' is still inside folder '${folder}'.

Drag Tree Item Onto Node
    [Documentation]    Drags a Programming tree item onto another tree node with real DragEvents on the inner draggable divs.
    [Arguments]    ${item_xpath}    ${node_xpath}
    # The outer tree row ignores synthetic drags; the Blazor drag handlers sit on the inner item div.
    ${source}=    Set Variable    ${item_xpath}/div[@data-ridetype='Simpl.Base.ProjectItem']
    ${target}=    Set Variable    ${node_xpath}/div[@data-ridetype='Simpl.Base.ProjectItem']
    Scroll Element Into View    xpath:${source}
    Wait Until Element Is Visible    xpath:${target}    timeout=10s
    ${result}=    Execute Async Javascript
    ...    var done = arguments[arguments.length - 1];
    ...    function find(p){ return document.evaluate(p, document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue; }
    ...    var src = find(arguments[0]), tgt = find(arguments[1]); if (!src || !tgt) { done('missing source or target'); return; }
    ...    var dt = new DataTransfer();
    ...    function fire(type, el){ var r = el.getBoundingClientRect(); el.dispatchEvent(new DragEvent(type, {bubbles: true, cancelable: true, composed: true, dataTransfer: dt, clientX: r.left + r.width / 2, clientY: r.top + r.height / 2})); }
    ...    fire('dragstart', src);
    ...    setTimeout(function(){ fire('dragenter', tgt); fire('dragover', tgt);
    ...    setTimeout(function(){ fire('dragover', tgt);
    ...    setTimeout(function(){ fire('drop', tgt); fire('dragend', src); setTimeout(function(){ done('dropped'); }, 1500); }, 500); }, 500); }, 500);
    ...    ARGUMENTS    ${source}    ${target}
    Should Be Equal    ${result}    dropped    msg=Drag and drop could not run: ${result}

Programming Library Should Be Floating
    ${floating}=    Execute Javascript
    ...    var l = document.querySelector('igc-dockmanager').layout;
    ...    return (l.floatingPanes || []).some(f => JSON.stringify(f).indexOf('"header":"Programming"') >= 0);
    Should Be True    ${floating}    msg=The Programming library pane is not floating.

Undock Programming Library
    [Documentation]    Drags the Programming tab out of its dock so it becomes a floating pane.
    Open Logic View
    ${tab}=    Get WebElement    dom:${CCIDE_ShadowRoot}[programming_tab_header]
    Drag And Drop By Offset    ${tab}    500    -300
    Wait Until Keyword Succeeds    10s    1s    Programming Library Should Be Floating
    Element Should Be Visible    ${CCIDE_Locators}[programming][programming_search_box]

Close Programming Library
    Click Element    dom:${CCIDE_ShadowRoot}[close_programming_pane]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[programming][programming_search_box]    timeout=10s

Open Programming Library From View Menu
    Safe Click Element    ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][view][programming]    timeout=5s
    Click Element    ${CCIDE_Locators}[menu][view][programming]
    Wait Until Element Is Visible    ${CCIDE_Locators}[programming][programming_search_box]    timeout=10s

No Error Notification Should Be Shown
    ${toasts}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('.k-notification')).filter(e => e.offsetParent !== null).map(e => e.innerText.trim()).join(' | ');
    Should Be Empty    ${toasts}    msg=Unexpected notification: ${toasts}

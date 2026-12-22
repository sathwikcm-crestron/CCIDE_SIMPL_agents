*** Settings ***
Documentation     Signal Routing pane checks shared by the CONSIM-4854/4855/4856 suites.
Resource          ../Helper/Helpers.robot

*** Variables ***
${SR_PANE_JS}             var p = document.getElementById('signal-routing-pane') || document.querySelector("[slot='Signal Routing']");
${SR_SEARCH_BOX}          xpath://input[@id='signal-routing-search-box']
${SR_SEARCH_GRID}         id=signal-routing-search-grid
${SR_SEARCH_ROWS}         xpath://div[@id='signal-routing-search-grid']//tbody//tr[@role='row' and normalize-space(.)!='']
${SR_DO_NOT_GO_TO_LABEL}  xpath://label[@for='signal-routing-pane-checkbox-DoNotGoTo']
${SR_OPEN_EDITOR_TABS}    xpath://span[contains(@slot,'unpinnedHdr')]

*** Keywords ***
Open Symbol Signal In Signal Routing Pane
    [Documentation]    Opens ``symbol`` in the detail view, selects ``signal_side`` and shows the Signal Routing pane.
    [Arguments]    ${symbol}    ${signal_side}=I1L1
    Safe Close Detail Pane
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...    replacing_value={name}    new_value=${symbol}
    Scroll Element Into View    ${symbol_xpath}
    Wait Until Element Is Visible    ${symbol_xpath}    timeout=10s
    Double Click Element    ${symbol_xpath}
    Sleep    1s
    Select Signal On A Logic    ${symbol}    ${signal_side}
    Open Signal Routing Pane With Shortcut
    Validate Signal Routing Pane Is Visible
    Run Keyword And Ignore Error    Click Element    dom:${CCIDE_ShadowRoot}[close_pane_block_manager]
    Sleep    1s
    # A pin that was already selected does not fire a sync, so bounce through another pin.
    ${detail}=    Get Signal Routing Detail Text
    IF    '''${detail}''' == ''
        Click Element    xpath:(//div[contains(@title,'${symbol}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'join_div') and not(contains(@id,'${signal_side}')) and not(contains(@data-rideid,'BeginGroup'))])[1]
        Sleep    1s
        Select Signal On A Logic    ${symbol}    ${signal_side}
        Sleep    1s
    END

Get Signal Routing Detail Text
    ${detail}=    Execute Javascript
    ...    ${SR_PANE_JS} var d = p ? p.querySelector("[data-rideid='signal-routing-detail-text']") : null;
    ...    return d ? d.innerText.trim() : '';
    RETURN    ${detail}

Get Signal Routing Rows Text
    [Documentation]    Returns every non-empty Source/Destination row as ``location/name/prompt/comment`` joined by `` | ``.
    ${rows}=    Execute Javascript
    ...    ${SR_PANE_JS} if (!p) return '';
    ...    return Array.from(p.querySelectorAll('#signal-routing-destination-grid tr[role=row], #signal-routing-source-grid tr[role=row]')).map(function(r){ return Array.from(r.querySelectorAll('td')).map(function(c){ return c.innerText.trim(); }).filter(function(t){ return t; }).join('/'); }).filter(function(t){ return t; }).join(' | ');
    RETURN    ${rows}

Signal Routing Detail Should Contain
    [Arguments]    ${expected}
    ${detail}=    Get Signal Routing Detail Text
    Should Contain    ${detail}    ${expected}

Signal Routing Detail Should Be Unchanged
    [Arguments]    ${expected}
    ${detail}=    Get Signal Routing Detail Text
    Should Be Equal    ${detail}    ${expected}    msg=Signal Routing pane updated from '${expected}' to '${detail}'

Signal Routing Rows Should Contain
    [Arguments]    ${expected}
    ${rows}=    Get Signal Routing Rows Text
    Should Contain    ${rows}    ${expected}

Signal Routing Rows Should Not Contain
    [Arguments]    ${unexpected}
    ${rows}=    Get Signal Routing Rows Text
    Should Not Contain    ${rows}    ${unexpected}

Get Signal Routing Checkbox States
    [Documentation]    Returns e.g. ``TrackEditorView=true,AlwaysOpen=true,DoNotGoTo=false``.
    ${states}=    Execute Javascript
    ...    ${SR_PANE_JS} if (!p) return '';
    ...    return Array.from(p.querySelectorAll('input[type=checkbox]')).map(function(c){ return c.id.replace('signal-routing-pane-checkbox-', '') + '=' + c.checked; }).join(',');
    RETURN    ${states}

Signal Routing Destination Grid Has Scroll
    [Documentation]    Returns True when the destination grid content is taller than its viewport.
    ${scroll}=    Execute Javascript
    ...    ${SR_PANE_JS} var g = p ? p.querySelector('#signal-routing-destination-grid .k-grid-content') : null;
    ...    return g ? g.scrollHeight > g.clientHeight + 1 : false;
    RETURN    ${scroll}

Signal Routing Destination Grid Should Scroll
    [Arguments]    ${expected}
    ${scroll}=    Signal Routing Destination Grid Has Scroll
    Should Be Equal    ${scroll}    ${expected}

Clear Signal Routing Search
    Run Keyword And Ignore Error    SeleniumLibrary.Press Keys    ${SR_SEARCH_BOX}    ESCAPE
    Clear Element Text    ${SR_SEARCH_BOX}
    Run Keyword And Ignore Error    Click Element    xpath://img[@alt='prompt-dlg-close']
    Run Keyword And Ignore Error    Click Element    xpath://div[contains(@class,'fixed-to-viewport')]
    Wait Until Keyword Succeeds    5s    0.5s    Element Should Not Be Visible    ${SR_SEARCH_GRID}

Type In Signal Routing Search
    [Arguments]    ${text}
    Clear Element Text    ${SR_SEARCH_BOX}
    Click Element    ${SR_SEARCH_BOX}
    SeleniumLibrary.Press Keys    ${SR_SEARCH_BOX}    ${text}
    Wait Until Element Is Visible    ${SR_SEARCH_GRID}    timeout=10s

Get Signal Routing Search Results
    [Documentation]    Returns the dropdown rows as ``name::icon`` strings.
    Wait Until Element Is Visible    ${SR_SEARCH_ROWS}    timeout=10s
    @{results}=    Execute Javascript
    ...    var g = document.getElementById('signal-routing-search-grid'); if (!g) return [];
    ...    return Array.from(g.querySelectorAll('tbody tr[role=row]')).filter(function(r){ return r.innerText.trim(); }).map(function(r){ var i = r.querySelector('img'); return r.innerText.trim() + '::' + (i ? i.getAttribute('src') : ''); });
    RETURN    @{results}

Signal Routing Search Results Should All Contain
    [Documentation]    Every dropdown row contains ``text`` and shows a signal type icon.
    [Arguments]    ${text}    ${prefix_only}=${False}
    @{results}=    Get Signal Routing Search Results
    Should Not Be Empty    ${results}
    FOR    ${result}    IN    @{results}
        ${name}    ${icon}=    Split String    ${result}    ::    1
        Should Contain    ${name}    ${text}
        IF    ${prefix_only}    Should Start With    ${name}    ${text}
        Should Match Regexp    ${icon}    (digital|analog|serial|ambiguous)
    END
    RETURN    @{results}

*** Settings ***
Documentation    Pin-level helpers for global signal operations. A pin is written ``symbol|side|tab``;
...              the tab (Digital/Analog/Serial) is empty for logic and module pins. Device pin sides are hex (O1LA = 10th).
Resource         Resources/Helper/Helpers.robot


*** Keywords ***
Split Pin
    [Arguments]    ${pin}
    @{parts}=    Split String    ${pin}    |
    RETURN    ${parts}[0]    ${parts}[1]    ${parts}[2]

Tree Items Should Be Present
    [Arguments]    @{names}
    FOR    ${name}    IN    @{names}
        Page Should Contain Element    xpath://div[contains(@id,'${name}')]    message=${name} was not added to the project tree.
    END

Open Symbol
    [Arguments]    ${symbol}    ${keep_open}=${False}
    # A context menu left open blocks every later click with ElementClickIntercepted.
    ${menu_open}=    Run Keyword And Return Status    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][context_menu_container]
    IF    ${menu_open}    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    IF    not ${keep_open}    Close Device Logic Module
    Open Device Logic Module    ${symbol}
    Verify Device Logic Module Is Open using Double Click    ${symbol}    ${symbol}

Show Signal Tab
    [Arguments]    ${tab}
    IF    '${tab}' == '${EMPTY}'    RETURN
    ${tab_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_type_button]    replacing_value={type}    new_value=${tab}
    Wait Until Element Is Visible    xpath:${tab_xpath}    timeout=10s
    ${selected}=    Run Keyword And Return Status    Page Should Contain Element    xpath:${tab_xpath}\[contains(@class,'k-selected')]
    IF    ${selected}    RETURN
    # In tiled layouts the editor dock can overlap the tab button; Safe Click Element falls back to a JS click.
    Safe Click Element    xpath:${tab_xpath}
    Sleep    0.5s

Select Pin
    [Documentation]    Opens the pin's symbol (optionally maximized / keeping other symbols open) and selects the pin.
    [Arguments]    ${pin}    ${maximize}=${False}    ${keep_open}=${False}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Open Symbol    ${symbol}    keep_open=${keep_open}
    IF    ${maximize}    Click Element    dom:${CCIDE_ShadowRoot}[maximize]
    Show Signal Tab    ${tab}
    Select Signal On A Logic    ${symbol}    ${side}

Name Pins
    [Arguments]    ${signal}    @{pins}
    FOR    ${pin}    IN    @{pins}
        # The rename field occasionally fails to open on the first attempt.
        Wait Until Keyword Succeeds    2x    1s    Name Pin    ${pin}    ${signal}
    END
    Pins Should Have Signal    ${signal}    @{pins}

Name Pin
    [Arguments]    ${pin}    ${signal}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Open Symbol    ${symbol}
    IF    '${tab}' == '${EMPTY}'
        Add Signal name to Logic    ${symbol}    ${side}    ${signal}
    ELSE
        Add Signal Name to Device    signal_type=${tab}    signal_side=${side}    device_name=${symbol}    signal_name=${signal}
        ${editing}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${CCIDE_Locators}[signals][input_field_signal]
        IF    ${editing}    SeleniumLibrary.Press Keys    ${None}    ENTER
    END
    ${text}=    Get Signal Text    ${symbol}    ${side}
    Close Device Logic Module
    Should Be Equal As Strings    ${text}    ${signal}    msg=${pin} shows '${text}' after naming it '${signal}'.

Get Pin Text
    [Arguments]    ${pin}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Open Symbol    ${symbol}
    Show Signal Tab    ${tab}
    ${text}=    Get Signal Text    ${symbol}    ${side}
    Close Device Logic Module
    RETURN    ${text}

Get Pin Text Color
    [Arguments]    ${pin}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Open Symbol    ${symbol}
    Show Signal Tab    ${tab}
    ${pin_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${side}
    Should Be True    ${found}    msg=${pin} is not visible.
    ${span}=    Get WebElement    xpath:${pin_xpath}//span
    ${color}=    Execute Javascript    return getComputedStyle(arguments[0]).color;    ARGUMENTS    ${span}
    Close Device Logic Module
    RETURN    ${color}

Get Pin Text Colors
    [Arguments]    @{pins}
    @{colors}=    Create List
    FOR    ${pin}    IN    @{pins}
        ${color}=    Get Pin Text Color    ${pin}
        Append To List    ${colors}    ${color}
    END
    RETURN    ${colors}

Pins Should Have Signal
    [Arguments]    ${signal}    @{pins}
    FOR    ${pin}    IN    @{pins}
        ${text}=    Get Pin Text    ${pin}
        Should Be Equal As Strings    ${text}    ${signal}    msg=${pin} shows '${text}', expected '${signal}'.
    END

Pins Should Not Have Signal
    [Arguments]    ${signal}    @{pins}
    FOR    ${pin}    IN    @{pins}
        ${text}=    Get Pin Text    ${pin}
        Should Not Contain    ${text}    ${signal}    msg=${pin} still shows '${text}', expected '${signal}' to be gone.
    END

Save Solution And Verify Clean
    Click On Save in ToolBar Menu
    Wait Until Keyword Succeeds    15s    1s    Solution Should Not Be Dirty

Solution Should Not Be Dirty
    ${title}=    SeleniumLibrary.Get Title
    Should Not Contain    ${title}    *    msg=Solution is still dirty: '${title}'.

Solution Should Be Dirty
    ${title}=    SeleniumLibrary.Get Title
    Should Contain    ${title}    *    msg=Solution is not dirty: '${title}'.

Apply View Layout
    [Arguments]    ${layout}
    Click Element    xpath:${CCIDE_Locators}[menu][view][view_link]
    IF    '${layout}' == 'restore_default_layout'
        ${item}=    Set Variable    ${CCIDE_Locators}[menu][view][restore_default_layout]
    ELSE
        ${item}=    Set Variable    ${CCIDE_Locators}[menu][view][tile_horizontal][${layout}]
    END
    Wait Until Element Is Visible    xpath:${item}    timeout=5s
    Click Element    xpath:${item}
    Sleep    1s

Set Watch On Pin
    [Arguments]    ${pin}
    Select Pin    ${pin}
    Open Context Menu    xpath:${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible    ${CCIDE_Locators}[signals][right_click][set_watch]    timeout=10s
    Click Context Menu Item    ${CCIDE_Locators}[signals][right_click][set_watch]
    Wait Until Page Contains Element    xpath:${CCIDE_Locators}[signals][signal_selcted]//span[contains(@class,'watchisset')]    timeout=10s
    Close Device Logic Module

Pin Watch Should Be
    [Arguments]    ${pin}    ${expected}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Open Symbol    ${symbol}
    Show Signal Tab    ${tab}
    ${pin_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${side}
    Should Be True    ${found}    msg=${pin} is not visible.
    ${watched}=    Run Keyword And Return Status    Page Should Contain Element    xpath:${pin_xpath}//span[contains(@class,'watchisset')]
    Close Device Logic Module
    Should Be Equal    ${watched}    ${expected}    msg=${pin}: watched is ${watched}, expected ${expected}.

Click Context Menu Item
    [Documentation]    Clicks a context-menu item natively, retrying while the menu settles; a JS click does not fire the menu command.
    [Arguments]    ${locator}
    Wait Until Keyword Succeeds    10x    500ms    Click Element    ${locator}

Toggle Warnings On Pin
    [Documentation]    Toggles the "No Driving Source"/"No Destination" warnings with Alt+F2 and checks the pin ends ``disabled``
    ...                (name shown with a // prefix) or ``enabled``.
    [Arguments]    ${pin}    ${expected_state}
    ${symbol}    ${side}    ${tab}=    Split Pin    ${pin}
    Select Pin    ${pin}
    ${pin_xpath}    ${found}=    Get Exact Visible Pin    ${symbol}    ${side}
    Should Be True    ${found}    msg=${pin} is not visible.
    SeleniumLibrary.Press Keys    xpath:${pin_xpath}    ALT+F2
    ${disabled}=    Evaluate    '${expected_state}' == 'disabled'
    Wait Until Keyword Succeeds    10s    500ms    Pin Warnings Should Be Disabled    ${pin_xpath}    ${disabled}
    Sleep    1s
    Close Device Logic Module

Pin Warnings Should Be Disabled
    [Arguments]    ${pin_xpath}    ${expected}
    ${title}=    Get Element Attribute    xpath:${pin_xpath}    title
    ${disabled}=    Evaluate    $title.startswith('//')
    Should Be Equal    ${disabled}    ${expected}    msg=Pin title '${title}': warnings-disabled is ${disabled}, expected ${expected}.

Answer Prompt
    [Documentation]    Checks the prompt titled ``title`` is shown and clicks its ``button`` (ok = YES, no = NO, cancel = CANCEL).
    [Arguments]    ${title}    ${button}
    ${title_xpath}=    Replace String    ${CCIDE_Locators}[prompt_dialog][title]    {title}    ${title}
    ${button_xpath}=    Replace String    ${CCIDE_Locators}[prompt_dialog][button]    {title}    ${title}
    ${button_xpath}=    Replace String    ${button_xpath}    {button}    ${button}
    Wait Until Element Is Visible    xpath:${title_xpath}    timeout=5s    error='${title}' prompt was not shown.
    Click Element    xpath:${button_xpath}
    Wait Until Element Is Not Visible    xpath:${title_xpath}    timeout=10s

Visible Prompt Text
    ${text}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('.k-dialog')).filter(e => e.offsetParent !== null).map(e => e.innerText.trim()).join(' | ');
    RETURN    ${text}

No Prompt Should Be Open
    Sleep    1s
    ${text}=    Visible Prompt Text
    Should Be Empty    ${text}    msg=Unexpected prompt: ${text}

Clear Notifications
    [Documentation]    Closes every visible toast; earlier toasts stay on screen and would mask a new one.
    # A JS click on the close area does not dismiss Kendo toasts, so each close control is clicked natively.
    ${close}=    Set Variable    xpath:(//div[contains(@class,'k-notification')]//*[contains(@class,'k-notification-actions')])[1]
    FOR    ${_}    IN RANGE    10
        ${text}=    Visible Notification Text
        IF    not $text    RETURN
        Run Keyword And Ignore Error    Click Element    ${close}
        Sleep    0.5s
    END
    ${text}=    Visible Notification Text
    Should Be Empty    ${text}    msg=Could not close notification: ${text}

Visible Notification Text
    ${text}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('.k-notification')).filter(e => e.offsetParent !== null).map(e => e.innerText.trim()).join(' | ');
    RETURN    ${text}

Notification Should Contain
    [Arguments]    ${expected}
    ${text}=    Visible Notification Text
    Should Contain    ${text}    ${expected}    msg=Expected a '${expected}' notification, shown: '${text}'.

No Notification Should Be Shown
    ${text}=    Visible Notification Text
    Should Be Empty    ${text}    msg=Unexpected notification: ${text}

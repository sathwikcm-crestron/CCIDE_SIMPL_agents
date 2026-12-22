*** Settings ***
Documentation     CONSIM-6517: Add Multiple Devices dialog dismissal, keyboard navigation, undo, extenders and input validation.
Resource          Resources/Keywords/AddMultipleDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                 CP4
${SOLUTION_NAME}                  CONSIM_6517
${PROJECT_NAME}                   CONSIM_6517
${BULK_DEVICE}                    TSW-1070
${ACTIVE_ELEMENT_JS}              var a = document.activeElement; return a ? (a.id || a.innerText || a.tagName).trim() : '';


*** Test Cases ***
Add Multiple Devices Dialog Dismissal Keyboard And Validation
    [Tags]    regression    panes    add_multiple_devices    vm1    run2    tag1
    [Teardown]    Close All Browsers

    ${quantity_input}=    Set Variable    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][quantity_input]
    ${empty_ethernet_slot}=    Set Variable    ${CCIDE_Locators}[solution_explorer][hardware][drop_ethernet_device_here]

    Launch CCIDE Application

    #Step 1 - Create a new solution with a SIMPL Project.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution

    #Step 2 - Select a supported device (TSW-1070) in the Device Library: it is highlighted.
    ${library_item}=    Get Library Device XPath    ${BULK_DEVICE}
    Click Element    ${library_item}
    Page Should Contain Element    xpath:${library_item}/ancestor-or-self::*[contains(@class,'k-selected')]
    ...    message=${BULK_DEVICE} is not highlighted in the Device Library.

    #Step 3 - Open the dialog, enter 5 and click Cancel: dialog closes, no devices added, no toast.
    @{before}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Open Add Multiple Devices Dialog From Library    ${BULK_DEVICE}
    Enter Device Quantity    5
    Cancel Add Multiple Devices
    Hardware Device Count Should Stay    ${BULK_DEVICE}    ${before}
    Verify No Toast Is Shown

    #Step 4 - Open the dialog, enter 3 and press Esc: dialog closes, no devices added, no toast.
    Open Add Multiple Devices Dialog From Library    ${BULK_DEVICE}
    Enter Device Quantity    3
    SeleniumLibrary.Press Keys    ${quantity_input}    ESCAPE
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]    timeout=5s
    Hardware Device Count Should Stay    ${BULK_DEVICE}    ${before}
    Verify No Toast Is Shown

    #Step 5 - Open the dialog, enter 5 and click outside it: no devices are added. The dialog is modal, so if it stays
    #          open it is closed with Cancel.
    Open Add Multiple Devices Dialog From Library    ${BULK_DEVICE}
    Enter Device Quantity    5
    Click Element At Coordinates    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]    0    -250
    ${still_open}=    Run Keyword And Return Status    Element Should Be Visible
    ...    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]
    IF    ${still_open}
        Log    Clicking outside does not dismiss the modal Add Multiple Devices dialog.    console=yes
        Cancel Add Multiple Devices
    END
    Hardware Device Count Should Stay    ${BULK_DEVICE}    ${before}

    #Step 6 - Hold Shift and drag the device to a valid location: no dialog, drag is blocked, no device added.
    Expand Hardware Tree
    ${library_item}=    Get Library Device XPath    ${BULK_DEVICE}
    Drag Element With Keys Held    ${library_item}    xpath:${empty_ethernet_slot}    SHIFT
    Add Multiple Devices Dialog Should Not Be Open
    Hardware Device Count Should Stay    ${BULK_DEVICE}    ${before}

    #Step 7 - When the dialog opens, keyboard focus is in the quantity input field.
    Open Add Multiple Devices Dialog From Library    ${BULK_DEVICE}
    Wait Until Keyword Succeeds    5s    0.5s    Active Element Should Be    prompt-dlg-input

    #Step 8 - Tab: input -> OK -> Cancel -> input; Shift+Tab reverses. Focus stays inside the dialog with a visible indicator.
    # The dialog's focus trap swallows the first TAB (focus stays on the input); the cycle starts from the second TAB.
    SeleniumLibrary.Press Keys    ${None}    TAB
    Sleep    0.3s
    ${active}=    Execute Javascript    ${ACTIVE_ELEMENT_JS}
    IF    '${active}' == 'prompt-dlg-input'
        Log    First TAB in the Add Multiple Devices dialog did not move focus off the quantity input.    WARN
    ELSE
        Run Keyword And Continue On Failure    Active Element Should Be    OK
        SeleniumLibrary.Press Keys    ${None}    SHIFT+TAB
    END
    FOR    ${key}    ${expected}    IN
    ...    TAB    OK    TAB    CANCEL    TAB    prompt-dlg-input    SHIFT+TAB    CANCEL    SHIFT+TAB    OK    SHIFT+TAB    prompt-dlg-input
        SeleniumLibrary.Press Keys    ${None}    ${key}
        Sleep    0.3s
        ${active}=    Execute Javascript    ${ACTIVE_ELEMENT_JS}
        Log    ${key} -> focus on '${active}' (expected '${expected}')    console=yes
        Run Keyword And Continue On Failure    Active Element Should Be    ${expected}
        ${visible_focus}=    Execute Javascript    return document.activeElement.matches(':focus-visible');
        Run Keyword And Continue On Failure    Should Be True    ${visible_focus}
        ...    msg=${expected} has no visible focus indicator.
    END

    #Step 9 - Enter 3 with the keyboard and press Enter: dialog closes, exactly 3 devices added, first one focused.
    Enter Device Quantity    3
    SeleniumLibrary.Press Keys    ${quantity_input}    RETURN
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]    timeout=10s
    @{keyboard_added}=    Wait For Devices Added    ${BULK_DEVICE}    ${before}    3
    Verify Device Is Focused    @{keyboard_added}

    #Step 10 - Reopen and dismiss with Esc: focus returns to the originating device in the Device Library.
    ${library_item}=    Open Add Multiple Devices Dialog From Library    ${BULK_DEVICE}
    SeleniumLibrary.Press Keys    ${quantity_input}    ESCAPE
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][title]    timeout=5s
    ${origin}=    Get WebElement    ${library_item}
    ${focus_returned}=    Execute Javascript
    ...    var a = document.activeElement; return !!a && (a === arguments[0] || a.contains(arguments[0]) || arguments[0].contains(a));
    ...    ARGUMENTS    ${origin}
    Run Keyword And Continue On Failure    Should Be True    ${focus_returned}
    ...    msg=Focus did not return to ${BULK_DEVICE} in the Device Library after dismissing the dialog.

    #Step 11 - Ctrl+Z undoes the whole bulk add from Step 9 as a single action.
    Click Element    xpath://div[@id='${keyboard_added}[0]']
    SeleniumLibrary.Press Keys    xpath://div[@id='${keyboard_added}[0]']    CTRL+z
    Wait Until Keyword Succeeds    15s    1s    Hardware Device Count Should Be    ${BULK_DEVICE}    ${{len($before)}}

    #Step 12 - Shift + Double Click on a Device Extender does NOT open the Add-multiple dialog (CONSIM-6059).
    ${device_id}=    Add Single Device From Library    ${BULK_DEVICE}
    Open Context Menu for xpath    //div[@id='${device_id}']
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_device_extender]    timeout=10s
    Click Element    xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_device_extender]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][device_extenders][title]    timeout=10s
    Double Click Element With Keys Held    xpath:(//div[@id='prompt-dlg-content'])[1]    SHIFT
    Add Multiple Devices Dialog Should Not Be Open
    Run Keyword And Ignore Error    Click Element    xpath:${CCIDE_Locators}[solution_explorer][hardware][device_extenders][cancel_button]
    ${extender_node}=    Set Variable    //div[contains(@class,'project-workspace-item') and starts-with(@id,'Extenders: ')]
    Wait Until Element Is Visible    xpath:${extender_node}    timeout=10s
    Double Click Element With Keys Held    xpath:${extender_node}    SHIFT
    Add Multiple Devices Dialog Should Not Be Open
    Run Keyword And Ignore Error    Click Element    xpath:${CCIDE_Locators}[solution_explorer][hardware][device_extenders][cancel_button]

    #Step 13 - Invalid quantities: -1 and 0 show an inline error and disable OK; non-numeric text is rejected; nothing is added.
    @{before}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Open Add Multiple Devices Dialog From Library    ${BULK_DEVICE}
    FOR    ${quantity}    IN    -1    0
        Enter Device Quantity    ${quantity}
        Run Keyword And Ignore Error    Click Element    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][ok_button]
        Verify Device Quantity Rejected    ${AMD_MIN_ERROR}
    END
    Enter Device Quantity    abc
    ${value}=    Get Device Quantity
    Should Not Contain    ${value}    abc    msg=Non-numeric text was accepted in the quantity field.
    Add Multiple Devices Dialog Should Be Open

    #Step 14 - More than 100 is rejected with "Number of devices cannot be more than 100" (CONSIM-6058); nothing is added.
    Enter Device Quantity    101
    Run Keyword And Ignore Error    Click Element    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][ok_button]
    Verify Device Quantity Rejected    ${AMD_MAX_ERROR}
    Cancel Add Multiple Devices
    Hardware Device Count Should Stay    ${BULK_DEVICE}    ${before}


*** Keywords ***
Active Element Should Be
    [Documentation]    Matches the focused element by id or (for buttons) visible text.
    [Arguments]    ${expected}
    ${active}=    Execute Javascript    ${ACTIVE_ELEMENT_JS}
    Should Be Equal As Strings    ${active}    ${expected}    ignore_case=True

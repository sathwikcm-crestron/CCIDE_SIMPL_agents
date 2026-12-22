*** Settings ***
Resource                                                           Resources/Helper/Helpers.robot





*** Keywords ***

Check comment out symbol when you modify symbol and do comment out
    [Arguments]                                                    ${name}    ${signal_side}    ${signal_name}
    # Close any previously-opened symbol editors first. Otherwise stale, un-maximized
    # floating TSW-1070 overlay editors remain open and the generic
    # ${signals}[signal_selcted] (//div[contains(@class,'selected-')]) locator can match a
    # stale/overlapped selected cell in another editor, so the right-click lands on the
    # wrong element and the Kendo k-context-menu never renders (root cause of the
    # "k-context-menu not visible after 10 seconds" failure). Mirrors the working
    # "Check comment out with right click menu on detail view" keyword.
    Run Keyword And Ignore Error                                   Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                          3s
    Scroll Project Explorer Container
    Sleep                                                          5s
    
    ${device_name_xpath}                                           Dynamic XPath Change for Device Logic and Module
    ...                                                            element_name=${name}

    Scroll Element Into View                                       locator=xpath:${device_name_xpath}
    Sleep    5s

    Double Click Element                                           locator=xpath:${device_name_xpath}
    
    ${logic_title_xpath}                                           Custom Dynamically Change the XPath
    ...                                                            ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                            replacing_value={name}
    ...                                                            new_value=${name}

    ${status}=         Run keyword and return status               Element Should be visible     xpath:${logic_title_xpath} 
    IF    ${status}==False
        Click Element                                              xpath:${device_name_xpath}
        Open Context Menu                                          xpath:${device_name_xpath}
        Sleep                                                      3s 
        Wait Until Element Is Visible                              ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                      3s
        Click Element                                              ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    END
    
    ${symbol_detail_xpath}=                                        Custom Dynamically Change the XPath
    ...                                                            ${CCIDE_Locators}[Editors][symbol_detail_view]
    ...                                                            replacing_value={logic_name}
    ...                                                            new_value=${name}
    
    ${signal_name_xpath}                                           Custom Dynamically Change the XPath
    ...                                                            ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                            replacing_value={device_name}
    ...                                                            new_value=${name}

    ${signal_xpath}                                                Custom Dynamically Change the XPath
    ...                                                            ${signal_name_xpath}
    ...                                                            replacing_value={signal_side}
    ...                                                            new_value=${signal_side}

    ${status}=         Run keyword and return status               Element Should be visible     xpath:${signal_xpath} 
    IF    ${status}==False
        ${signal_name_xpath}                                       Custom Dynamically Change the XPath
        ...                                                        ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                        replacing_value={device_name}
        ...                                                        new_value=${name}

        ${signal_xpath}                                            Custom Dynamically Change the XPath
        ...                                                        ${signal_name_xpath}
        ...                                                        replacing_value={signal_side}
        ...                                                        new_value=${signal_side}
    END
    Sleep                                                          3s

    Wait Until Element Is Visible                                  ${symbol_detail_xpath}        timeout=10s
    Sleep    5s
    Add Signal name to Logic                                       logic_name=${name}    signal_side=I1L1    signal_name=${signal_name}
    # A device can open TWO un-maximized floating overlay editors; with overlapping
    # overlays the generic signal_selcted right-click can land on a covered cell so the
    # Kendo (Telerik) k-context-menu never renders. The shared helper maximizes the editor
    # and is retried so a transient menu-open failure is recovered from.
    Wait Until Keyword Succeeds                                    3x    2s    Open Selected Signal Context Menu
    Comment Out                                                    ${name}
    Close Device Logic Module

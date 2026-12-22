*** Settings ***
Resource                                               Resources/Helper/Helpers.robot
Library                                                               Resources/Utils/splitter_keywords.py



*** Keywords ***


Check rename signal globally with context menu 


    [Arguments]                                            @{DEVICE_NAMES_WITH_INPUT} 


    FOR                                                    ${device}          IN               @{DEVICE_NAMES_WITH_INPUT} 


        ${device_name}=                                        Set Variable                                                                    ${device['name']}

        ${input}=                                              Set Variable                                                                    ${device['input']}

        ${rename_input}=                                       Set Variable                                                                    ${device['rename_input']}

        ${signal_side}=                                        Set Variable                                                                   ${device['signal_side']}



        Scroll Project Explorer Container

        Sleep                               5s

        Scroll Element Into View                               locator=xpath://div[contains(@id,'${device_name}')]
        Sleep    5s

        Double Click Element                                   locator=xpath://div[contains(@id,'${device_name}')]

         ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${device_name}


        Wait Until Element Is Visible                          ${symbol_detail_xpath}                                                          timeout=10s

        Add Signal name to Logic                                ${device_name}
        ...                                                    ${signal_side}
        ...                                                   ${input}     


        SeleniumLibrary.Press Keys                             ${None}         ENTER

        ${signal_name_xpath}                                   Custom Dynamically Change the XPath
        ...                                                    ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                    replacing_value={device_name}
        ...                                                    new_value=${device_name}

        ${signal_xpath}                                        Custom Dynamically Change the XPath
        ...                                                    ${signal_name_xpath}
        ...                                                    replacing_value={signal_side}
        ...                                                    new_value=${signal_side}

        ${status_input}=                                       Run Keyword And Return Status    Element Should Be Visible    ${signal_xpath}
        IF    ${status_input}==False
            ${signal_name_xpath}                                   Custom Dynamically Change the XPath
            ...                                                    ${CCIDE_Locators}[signals][signal_input_device_1]
            ...                                                    replacing_value={device_name}
            ...                                                    new_value=${device_name}

            ${signal_xpath}                                        Custom Dynamically Change the XPath
            ...                                                    ${signal_name_xpath}
            ...                                                    replacing_value={signal_side}
            ...                                                    new_value=${signal_side}
        END

        Sleep    5s
        
        ${status}=                                                 Run Keyword And Return Status
        ...                                                        Element Should Be Visible
        ...                                                        dom:${CCIDE_ShadowRoot}[maximize]
        IF                                                                                       ${status}==True
            Click Element                                          dom:${CCIDE_ShadowRoot}[maximize]   
        END

        Click Element                                          ${signal_xpath}

        Open Context Menu                                      ${signal_xpath}

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][context_menu_container]                 timeout=3s

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][rename_signal_globally]                 timeout=3s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][rename_signal_globally]

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]        timeout=2s
        
    

        Click Element                                          ${CCIDE_Locators}[signals][right_click][rename_container][input]

        #Clear Element Text                                     ${CCIDE_Locators}[signals][right_click][rename_container][input]
        ${value}=     Get Element Attribute                    ${CCIDE_Locators}[signals][right_click][rename_container][input]      value
        ${backspaces count}=    Get Length      ${value}
        Run Keyword If    """${value}""" != ''    # if there's no current value - no need to slow down by an extra SE call
        ...     Repeat Keyword  ${backspaces count +1}  Press Key  xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]   \\08    # this is the code for the backspace key; "backspaces count +1" - just too be sure :)
        Sleep                                                  4s


        Input Text                                             ${CCIDE_Locators}[signals][right_click][rename_container][input]                text=${rename_input}

        Sleep                                                  4s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][rename_container][ok_button]

        Sleep                                                  10s

        ${text}=                                               SeleniumLibrary.Get Text                         //span[contains(@id, 'Signal:1:Input')]


        Should Be Equal As Strings                             ${text}                                                                         ${rename_input}


        Click Element                                          ${signal_xpath}

        Open Context Menu                                      ${signal_xpath}

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][context_menu_container]                 timeout=5s

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][rename_signal_globally]                 timeout=3s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][rename_signal_globally]

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][rename_container][rename_signal]        timeout=3s


        Click Element                                          ${CCIDE_Locators}[signals][right_click][rename_container][cancel_button]

        Sleep                                                  4s

        Close Device Logic Module


        
    END
    

Check rename signal globally when Auto tile horizontal / Auto tile vertical is applied


    [Arguments]                                              @{MODULE_NAMES_WITH_INPUT}

    Sleep                                                    4s


    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]               timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    
    Sleep                                                   4s

    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]               timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]   

    # Check rename signal globally with context menu                                                                @{MODULE_NAMES_WITH_INPUT}

    Sleep                                                 5s


    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]                 timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    
    Sleep                                                   4s

    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]            timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]   

    # Check rename signal globally with context menu                                                                @{MODULE_NAMES_WITH_INPUT}





Check global rename for already set watch signal

    [Arguments]                                                 ${device_name}

      Scroll Element Into View                               locator=xpath://div[contains(@id,'${device_name}')]

        Double Click Element                                   locator=xpath://div[contains(@id,'${device_name}')]

         ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${device_name}


        Wait Until Element Is Visible                          ${symbol_detail_xpath}                                                          timeout=10s


        ${signal_name_xpath}                                   Custom Dynamically Change the XPath
        ...                                                    ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                    replacing_value={device_name}
        ...                                                    new_value=${device_name}

        ${signal_xpath}                                        Custom Dynamically Change the XPath
        ...                                                    ${signal_name_xpath}
        ...                                                    replacing_value={signal_side}
        ...                                                    new_value=I1L1


        Wait Until Element Is Visible                          dom:${CCIDE_ShadowRoot}[maximize]

        Click Element                                          dom:${CCIDE_ShadowRoot}[maximize]
        
        ${status_input}=                                       Run Keyword And Return Status    Element Should Be Visible    ${signal_xpath}
        IF    ${status_input}==False
            ${signal_name_xpath}                                   Custom Dynamically Change the XPath
        ...                                                    ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                    replacing_value={device_name}
        ...                                                    new_value=${device_name}

        ${signal_xpath}                                        Custom Dynamically Change the XPath
        ...                                                    ${signal_name_xpath}
        ...                                                    replacing_value={signal_side}
        ...                                                    new_value=I1L1
 
        END

        Click Element                                          ${signal_xpath}

        Open Context Menu                                      ${signal_xpath}

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][context_menu_container]                 timeout=10s

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][set_watch]                 timeout=10s

        Wait Until Element Is Enabled                           ${CCIDE_Locators}[signals][right_click][set_watch]         timeout=10s
        Sleep                                                 5s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][set_watch]

        Sleep                                                  4s

        Wait Until Element Is Visible                         ${signal_xpath}//span[contains(@class,'watchisset')]    timeout=10s

        Sleep                                                 4s

        Close Device Logic Module




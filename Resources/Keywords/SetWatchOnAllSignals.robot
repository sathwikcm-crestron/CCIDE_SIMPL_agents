*** Settings ***
Resource                                                                                                          Resources/Helper/Helpers.robot



*** Keywords ***

Check Set watch to All on All signal of logic/device/module symbol with right click menu

    [Arguments]                                                                                                   ${name}    ${signal_side}    

    ${device_logic_xpath}=                                                                                         Dynamic XPath Change for Device Logic and Module    element_name=${name}
    Scroll Element Into View                                                                                       locator=xpath:${device_logic_xpath}


        Scroll Project Explorer Container
        Sleep                                                                                                     5s
        Scroll Element Into View                                                                                  locator=xpath:${device_logic_xpath}
        Sleep                                                                                                     5s
        Double Click Element                                                                                      locator=xpath:${device_logic_xpath}
        ${symbol_detail_xpath}=                                                                                   Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[Editors][symbol_detail_view]
        ...                                                                                                       replacing_value={logic_name}
        ...                                                                                                       new_value=${name}

        ${signal_name_xpath}                                                                                      Custom Dynamically Change the XPath
        ...                                                                                                       ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                                                                       replacing_value={device_name}
        ...                                                                                                       new_value=${name}

        ${signal_xpath}                                                                                           Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
        
        ${status}=                                                                                                Run Keyword And Return Status
        ...                                                                                                       Element Should Be Visible
        ...                                                                                                       xpath:${signal_xpath}
        IF                                                                                                        ${status}==False
            ${signal_name_xpath}                                                                                  Custom Dynamically Change the XPath
            ...                                                                                                   ${CCIDE_Locators}[signals][signal_input_device_1]
            ...                                                                                                   replacing_value={device_name}
            ...                                                                                                   new_value=${name}

            ${signal_xpath}                                                                                       Custom Dynamically Change the XPath
            ...                                                                                                   ${signal_name_xpath}
            ...                                                                                                   replacing_value={signal_side}
            ...                                                                                                   new_value=${signal_side}
        END    
        Sleep                                                                                                     4s
        Wait Until Element Is Visible                                                                             ${symbol_detail_xpath}        timeout=10s
        Click Element                                                                                             ${signal_xpath}
        Open Context Menu                                                                                         locator=${signal_xpath}
        Set Watch on All Signals on Symbol     
        Sleep                                                                                                     5s
        Validate Set Watch on All Signals on Symbol
        Close Device Logic Module


Check Clear watch to All on All signal of logic/device/module symbol with right click menu

    [Arguments]                                                                                                   ${name}    ${signal_side}    
    ${device_logic_xpath}=                                                                                       Dynamic XPath Change for Device Logic and Module    element_name=${name}
    Scroll Element Into View                                                                                     locator=xpath:${device_logic_xpath}
    Scroll Project Explorer Container
    Sleep                                                                                                         5s
    Scroll Element Into View                                                                                     locator=xpath:${device_logic_xpath}
    Sleep                                                                                                         5s
    Double Click Element                                                                                         locator=xpath:${device_logic_xpath}
    ${symbol_detail_xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[Editors][symbol_detail_view]
    ...                                                                                                           replacing_value={logic_name}
    ...                                                                                                           new_value=${name}

    ${signal_name_xpath}                                                                                          Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=${name}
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
        ...                                                                                                       new_value=${name}
        ${signal_xpath}                                                                                           Custom Dynamically Change the XPath
        ...                                                                                                       ${signal_name_xpath}
        ...                                                                                                       replacing_value={signal_side}
        ...                                                                                                       new_value=${signal_side}
    END
    Sleep                                                                                                         4s
    Wait Until Element Is Visible                                                                                 ${symbol_detail_xpath}        timeout=10s
    Click Element                                                                                                 ${signal_xpath}
    Open Context Menu                                                                                             locator=${signal_xpath}
    Clear Watch on All Signals on Symbol 
    Sleep                                                                                                         5s
    Validate Clear Watch on All Signals on Symbol
    Close Device Logic Module


Check Clear watch on a signal of logic/device/module symbol with right click menu

    [Arguments]                                                ${name}        ${signal_side}

    ${device_logic_xpath}=                                     Dynamic XPath Change for Device Logic and Module    element_name=${name}
    Scroll Element Into View                                   locator=xpath:${device_logic_xpath}


        Scroll Project Explorer Container

        Sleep                               5s

        Scroll Element Into View                               locator=xpath:${device_logic_xpath}
        Sleep    5s
        Double Click Element                                   locator=xpath:${device_logic_xpath}

         ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${name}

        ${signal_name_xpath}                                     Custom Dynamically Change the XPath
        ...                                                      ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                      replacing_value={device_name}
        ...                                                      new_value=${name}

        ${signal_xpath}                                          Custom Dynamically Change the XPath
        ...                                                      ${signal_name_xpath}
        ...                                                      replacing_value={signal_side}
        ...                                                      new_value=${signal_side}

        ${status}=                                                 Run Keyword And Return Status
        ...                                                        Element Should Be Visible
        ...                                                        xpath:${signal_xpath}
        IF                                                         ${status}==False
            ${signal_name_xpath}                                     Custom Dynamically Change the XPath
            ...                                                          ${CCIDE_Locators}[signals][signal_input_device_1]
            ...                                                      replacing_value={device_name}
            ...                                                      new_value=${name}

            ${signal_xpath}                                          Custom Dynamically Change the XPath
            ...                                                      ${signal_name_xpath}
            ...                                                      replacing_value={signal_side}
            ...                                                      new_value=${signal_side}
            END
        Sleep                                                    5s
    
        Wait Until Element Is Visible                          ${symbol_detail_xpath}                       timeout=10s
        
        Click Element                                         ${signal_xpath}

        Open Context Menu                                     locator=${signal_xpath}

        Clear Watch on a Signals on Symbol                    

        Sleep                                                 5s

        Validate Clear Watch on a Signals on Symbol            ${name}        ${signal_side}

        Close Device Logic Module


Check Clear watch on a signal of logic/device/module symbol Using Keyboard Shortcut

    [Arguments]                                                ${name}        ${signal_side}

    ${device_logic_xpath}=                                     Dynamic XPath Change for Device Logic and Module    element_name=${name}
    Scroll Element Into View                                   locator=xpath:${device_logic_xpath}


        Scroll Project Explorer Container

        Sleep                               5s

        Scroll Element Into View                               locator=xpath:${device_logic_xpath}
        Sleep    5s
        Double Click Element                                   locator=xpath:${device_logic_xpath}

         ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${name}

        ${signal_name_xpath}                                     Custom Dynamically Change the XPath
        ...                                                      ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                      replacing_value={device_name}
        ...                                                      new_value=${name}

        ${signal_xpath}                                          Custom Dynamically Change the XPath
        ...                                                      ${signal_name_xpath}
        ...                                                      replacing_value={signal_side}
        ...                                                      new_value=${signal_side}
        
        ${status}=                                                 Run Keyword And Return Status
        ...                                                        Element Should Be Visible
        ...                                                        xpath:${signal_xpath}
        IF                                                         ${status}==False
             ${signal_name_xpath}                                     Custom Dynamically Change the XPath
            ...                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
            ...                                                      replacing_value={device_name}
            ...                                                      new_value=${name}

            ${signal_xpath}                                          Custom Dynamically Change the XPath
            ...                                                      ${signal_name_xpath}
            ...                                                      replacing_value={signal_side}
            ...                                                      new_value=${signal_side}
        END
        Sleep                                                    4s
    
        Wait Until Element Is Visible                          ${symbol_detail_xpath}                       timeout=10s

        Click Element                                         ${signal_xpath}

        Sleep    5s
        SeleniumLibrary.Press Keys                                           ${signal_xpath}    ALT+SHIFT+W
        Sleep                                                 5s

        Validate Clear Watch on a Signals on Symbol            ${name}        ${signal_side}

        Close Device Logic Module


Check Set watch all for symbols from right click menu in programming/Hardware section

    [Arguments]                                           ${target_path}


    Scroll Element Into View                               locator=${target_path}


    Scroll Project Explorer Container

    Sleep                               5s

    Scroll Element Into View                               locator=${target_path} 
    Sleep    5s

    Click Element                                             ${target_path}

    Open Context Menu                                         ${target_path} 
    
    Set Watch on All Signals on Symbol


Check Clear watch all for symbols from right click menu in programming/Hardware section

    [Arguments]                                           ${target_path}


    Scroll Element Into View                               locator=${target_path}


    Scroll Project Explorer Container

    Sleep                               5s

    Scroll Element Into View                               locator=${target_path} 
    Sleep    5s

    Click Element                                             ${target_path}

    Open Context Menu                                         ${target_path} 
    
    Clear Watch on All Signals on Symbol


Open Detaiil Symbol


       [Arguments]                                            ${name}

    ${device_logic_xpath}=                                 Dynamic XPath Change for Device Logic and Module    element_name=${name}
    Scroll Element Into View                               locator=xpath:${device_logic_xpath}


        Scroll Project Explorer Container

        Sleep                                                  3s

        Scroll Element Into View                               locator=xpath:${device_logic_xpath}
        Sleep    3s

        Double Click Element                                   locator=xpath:${device_logic_xpath}
        Sleep    3s
        
        ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${name}
        Sleep                                                   3s

        Wait Until Element Is Visible                          ${symbol_detail_xpath}        timeout=10s

Check set watch on individual digital signal of symbol with right click menu

        [Arguments]                                                ${name}        ${signal_side}

    ${device_logic_xpath}=                                 Dynamic XPath Change for Device Logic and Module    element_name=${name}
    Scroll Element Into View                               locator=xpath:${device_logic_xpath}


        Scroll Project Explorer Container

        Sleep                               5s

        Scroll Element Into View                               locator=xpath:${device_logic_xpath}
        Sleep    5s

        Double Click Element                                   locator=xpath:${device_logic_xpath}

        ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${name}

        ${signal_name_xpath}                                     Custom Dynamically Change the XPath
        ...                                                      ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                      replacing_value={device_name}
        ...                                                      new_value=${name}

        ${signal_xpath}                                          Custom Dynamically Change the XPath
        ...                                                      ${signal_name_xpath}
        ...                                                      replacing_value={signal_side}
        ...                                                      new_value=${signal_side}
        
        ${status}=                                                 Run Keyword And Return Status
        ...                                                        Element Should Be Visible
        ...                                                        xpath:${signal_xpath}
        IF                                                         ${status}==False
             ${signal_name_xpath}                                     Custom Dynamically Change the XPath
            ...                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
            ...                                                      replacing_value={device_name}
            ...                                                      new_value=${name}

            ${signal_xpath}                                          Custom Dynamically Change the XPath
            ...                                                      ${signal_name_xpath}
            ...                                                      replacing_value={signal_side}
            ...                                                      new_value=${signal_side}
        END
        Sleep                                                    4s
    
        Wait Until Element Is Visible                          ${symbol_detail_xpath}                       timeout=10s

        Click Element                                         ${signal_xpath}

        Sleep                                                 5s
        Open Context Menu    ${signal_xpath}

        Sleep    5s

        Set watch on Symbol

        Sleep    5s
        Validate Set Watch on All Signals on Symbol

        Close Device Logic Module



Check set watch on individual digital signal of logic/device/module symbol with Alt/Option + W Keyboard Shortcut


    [Arguments]                                                ${name}        ${signal_side}

    ${device_logic_xpath}=                                     Dynamic XPath Change for Device Logic and Module    element_name=${name}
    Scroll Element Into View                                   locator=xpath:${device_logic_xpath}


        Scroll Project Explorer Container

        Sleep                               5s

        Scroll Element Into View                               locator=xpath:${device_logic_xpath}
        Sleep    5s

        Double Click Element                                   locator=xpath:${device_logic_xpath}

         ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${name}

        ${signal_name_xpath}                                     Custom Dynamically Change the XPath
        ...                                                      ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                      replacing_value={device_name}
        ...                                                      new_value=${name}

        ${signal_xpath}                                          Custom Dynamically Change the XPath
        ...                                                      ${signal_name_xpath}
        ...                                                      replacing_value={signal_side}
        ...                                                      new_value=${signal_side}
        
         ${status}=                                                 Run Keyword And Return Status
        ...                                                        Element Should Be Visible
        ...                                                        xpath:${signal_xpath}
        IF                                                         ${status}==False
             ${signal_name_xpath}                                     Custom Dynamically Change the XPath
            ...                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
            ...                                                      replacing_value={device_name}
            ...                                                      new_value=${name}

            ${signal_xpath}                                          Custom Dynamically Change the XPath
            ...                                                      ${signal_name_xpath}
            ...                                                      replacing_value={signal_side}
            ...                                                      new_value=${signal_side}
        END
        Sleep                                                    4s
    
        Wait Until Element Is Visible                          ${symbol_detail_xpath}                       timeout=10s

        Click Element                                         ${signal_xpath}

        Sleep    5s
        SeleniumLibrary.Press Keys                                           ${signal_xpath}    ALT+W
        Sleep                                                 5s
        Validate Set Watch on All Signals on Symbol

        Close Device Logic Module

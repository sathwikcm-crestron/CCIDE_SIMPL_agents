*** Settings ***
Resource                                                              Resources/Helper/Helpers.robot
#ibrary                                                               Resources/Utils/splitter_keywords.py



*** Keywords ***


Check Delete signal globally with context menu 


    [Arguments]                                            @{DEVICE_NAMES_WITH_INPUT} 


    FOR                                                    ${device}         IN        @{DEVICE_NAMES_WITH_INPUT} 


        ${device_name}=                                        Set Variable                 ${device['name']}

        ${input}=                                              Set Variable                 ${device['input']}

        ${rename_input}=                                       Set Variable                 ${device['rename_input']}

        ${signal_side}=                                        Set Variable                 ${device['signal_side']}

        

        Scroll Element Into View                               locator=xpath://div[contains(@id,'${device_name}')]


        Scroll Project Explorer Container

        Sleep                               1s

        Scroll Element Into View                               locator=xpath://div[contains(@id,'${device_name}')]
        Sleep    1s

        Double Click Element                                   locator=xpath://div[contains(@id,'${device_name}')]

         ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${device_name}


        Wait Until Element Is Visible                          ${symbol_detail_xpath}          timeout=10s

        Add Signal name to Logic                                ${device_name}
        ...                                                     I1L1
        ...                                                     ${input}   

        SeleniumLibrary.Press Keys                              ${None}         ENTER

        ${signal_name_xpath}                                   Custom Dynamically Change the XPath
        ...                                                    ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                    replacing_value={device_name}
        ...                                                    new_value=${device_name}

        ${signal_xpath}                                        Custom Dynamically Change the XPath
        ...                                                    ${signal_name_xpath}
        ...                                                    replacing_value={signal_side}
        ...                                                    new_value=${signal_side}


        #Wait Until Element Is Visible                          dom:${CCIDE_ShadowRoot}[maximize]

        #Click Element                                          dom:${CCIDE_ShadowRoot}[maximize]

        sleep                                                  1s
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

        Click Element                                          ${signal_xpath}
        
        Open Context Menu                                      ${signal_xpath}

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][context_menu_container]                 timeout=10s

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_globally]                 timeout=10s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][delete_signal_globally]
        
        Sleep                                                  1s
        ${status_input}=                                       Run Keyword And Return Status    Element Should Be Visible    ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]
        IF    ${status_input}==True
            
            Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]                   timeout=10s
            Sleep                                                  1s
            Click Element                                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
            Sleep                                                  1s
        END
        # Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_signal_prompt]         timeout=10s
        
        
        # ${text}=                                               SeleniumLibrary.Get Text                                                                        //div[@id='div_signal_I1L1']//span


        # Should Be Equal As Strings                             ${text}                                                                         ${rename_input}

        Add Signal name to Logic                                ${device_name}
        ...                                                    ${signal_side}
        ...                                                   ${input}   


        SeleniumLibrary.Press Keys                           ${None}    ENTER
        Sleep                                                  1s

        Click Element                                          ${signal_xpath}

        

        Sleep                                                    1s


        Open Context Menu                                      ${signal_xpath}

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][context_menu_container]                 timeout=10s

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_globally]                 timeout=10s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][delete_signal_globally]

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]        timeout=10s
        
        # Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_signal_prompt]         timeout=10s
        
        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][cancel_button]                   timeout=10s

        Click Element                                        ${CCIDE_Locators}[signals][right_click][delete_signal_container][cancel_button] 
        Sleep                                                  1s

        Close Device Logic Module


        
    END
    

Check delete signal globally when Auto tile horizontal / Auto tile vertical is applied


    [Arguments]                                              @{MODULE_NAMES_WITH_INPUT}

    Sleep                                                    1s


    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]                                                                             timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    
    Sleep                                                   1s

    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]                                                                             timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]   

    # Check rename signal globally with context menu                                                                @{MODULE_NAMES_WITH_INPUT}

    Sleep                                                 1s


    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]                                                                             timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    
    Sleep                                                   1s

    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                 xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]                                                                             timeout=5s
    Click Element                                                                                                 xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]   

    # Check rename signal globally with context menu                                                                @{MODULE_NAMES_WITH_INPUT}





Check global delete for already set watch signal

    [Arguments]                                                 ${device_name}

      Scroll Element Into View                                  locator=xpath://div[contains(@id,'${device_name}')]

        Double Click Element                                    locator=xpath://div[contains(@id,'${device_name}')]
        
        Add Signal name to Logic                                ${device_name}        Signal:1:Input        CBBS      
        
         ${symbol_detail_xpath}=                                Custom Dynamically Change the XPath
         ...                                                    ${CCIDE_Locators}[Editors][symbol_detail_view]
         ...                                                    replacing_value={logic_name}
         ...                                                    new_value=${device_name}


        Wait Until Element Is Visible                          ${symbol_detail_xpath}                                                          timeout=10s


        ${signal_name_xpath}                                   Custom Dynamically Change the XPath
        ...                                                    ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                    replacing_value={device_name}
        ...                                                    new_value=${device_name}

        ${signal_xpath}                                        Custom Dynamically Change the XPath
        ...                                                    ${signal_name_xpath}
        ...                                                    replacing_value={signal_side}
        ...                                                    new_value=I1L1


        #Wait Until Element Is Visible                          dom:${CCIDE_ShadowRoot}[maximize]

        #Click Element                                          dom:${CCIDE_ShadowRoot}[maximize]

        Click Element                                          ${signal_xpath}
        
        Open Context Menu                                      ${signal_xpath}

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][context_menu_container]                 timeout=10s

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][set_watch]                 timeout=10s

        Wait Until Element Is Enabled                           ${CCIDE_Locators}[signals][right_click][set_watch]         timeout=10s
        Sleep                                                  5s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][set_watch]

        Sleep                                                  4s

        Wait Until Element Is Visible                         ${signal_xpath}//span[contains(@class,'watchisset')]    timeout=10s

        Sleep                                                 4s
        
        Click Element                                          ${signal_xpath}

        Open Context Menu                                      ${signal_xpath}

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][context_menu_container]                 timeout=10s

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_globally]                 timeout=10s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][delete_signal_globally]

        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]        timeout=10s
        
        # Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_signal_prompt]         timeout=10s
        
        Wait Until Element Is Visible                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]                   timeout=10s

        Sleep                                                  4s

        Click Element                                          ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]


        Close Device Logic Module



delete Signal from device
    [Arguments]                                                 ${device_name}        ${signal_side}

   Scroll Element Into View                                     ${device_name}


   Double Click Element                                         ${device_name}

   ${signal_name_xpath}                                         Custom Dynamically Change the XPath
        ...                                                     ${CCIDE_Locators}[signals][signal_input_device]
        ...                                                     replacing_value={device_name}
        ...                                                     new_value=${device_name}

   ${signal_xpath}                                              Custom Dynamically Change the XPath
        ...                                                     ${signal_name_xpath}
        ...                                                     replacing_value={signal_side}
        ...                                                     new_value=${signal_side} 

     
   Wait Until Element Is Visible                                 dom:${CCIDE_ShadowRoot}[maximize]

   Click Element                                                 dom:${CCIDE_ShadowRoot}[maximize]

   Click Element                                                 ${signal_xpath}

   Open Context Menu                                             ${signal_xpath}

   Wait Until Element Is Visible                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s

   Wait Until Element Is Visible                                 ${CCIDE_Locators}[signals][right_click][remove_signal_parameter_field]          timeout=10s

   Click Element                                                 ${CCIDE_Locators}[signals][right_click][remove_signal_parameter_field]

   Wait Until Element Is Visible                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]        timeout=10s

   Wait Until Element Is Visible                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]                   timeout=10s

   Sleep                                                         5s

   Click Element                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]

   Sleep                                                         10s
   
   Close Device Logic Module

delete device

    [Arguments]                                                  ${device}

    Scrll project Explorer Container Up

    Scroll Element Into View                                     //div[contains(@id,'${device}')]
        
    Sleep                                                        5s

    Click Element                                                //div[contains(@id,'${device}')]

    Open Context Menu                                            //div[contains(@id,'${device}')]

    Wait Until Element Is Visible                                ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    
    Wait Until Element Is Visible                                ${CCIDE_Locators}[signals][right_click][delete_menu_item]          timeout=10s

    Click Element                                                ${CCIDE_Locators}[signals][right_click][delete_menu_item]

    Wait Until Element Is Visible                                ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]        timeout=10s
    
    Element Should Be Visible                                    ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]

    Sleep                                                        5s

    Click Element                                                ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]

    ${device_deleted}=                                           Run Keyword And Return Status
    ...                                                          Wait Until Element Is Not Visible
    ...                                                          //div[contains(@id,'${device}')]
    ...                                                          timeout=5s
    IF                                                           ${device_deleted}==False
        Log Screenshot and Fail                                  message=Product bug: ${device} is still visible after delete confirmation.
    END

delete Logic Symbol

    [Arguments]                                                  ${logic_name}

    Scroll Element Into View                                     //div[contains(@id,'${logic_name}')]
        
    Sleep                                                        5s

    Click Element                                                //div[contains(@id,'${logic_name}')]

    Open Context Menu                                            //div[contains(@id,'${logic_name}')]

    Wait Until Element Is Visible                                ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    
    Wait Until Element Is Visible                                ${CCIDE_Locators}[signals][right_click][delete_menu_item]         timeout=10s

    Click Element                                                ${CCIDE_Locators}[signals][right_click][delete_menu_item]

    Wait Until Element Is Visible                                ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]          timeout=10s

    Click Element                                                ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]

    ${logic_deleted}=                                            Run Keyword And Return Status
    ...                                                          Wait Until Element Is Not Visible
    ...                                                          //div[contains(@id,'${logic_name}')]
    ...                                                          timeout=5s
    IF                                                           ${logic_deleted}==False
        Log Screenshot and Fail                                  message=Product bug: ${logic_name} logic is still visible after delete confirmation.
    END

    Sleep                                                        5s


*** Settings ***
Resource                                         Resources/Helper/Helpers.robot




*** Variables ***

&{logic1}                                        SpeedKey=IL            name=Interlock
&{logic2}                                        SpeedKey=TOGGLE        name=Toggle
&{logic3}                                        SpeedKey=JK            name=JK Flip Flop
&{logic4}                                        SpeedKey=AND           name=AND
&{logic5}                                        SpeedKey=OR            name=OR
&{logic6}                                        SpeedKey=INIT          name=Analog Initialize
&{logic7}                                        SpeedKey=PRESET        name=Analog Preset
&{logic8}                                        SpeedKey=RAMP          name=Analog Ramp
&{logic9}                                        SpeedKey=RAM           name=Analog RAM


@{logic_list}                                    &{logic1}
# ...                                            &{logic2} 
# ...                                            &{logic3}
# ...                                            &{logic4}
# ...                                            &{logic5} 
# ...                                            &{logic6} 
# ...                                            &{logic7} 
# ...                                            &{logic8} 
# ...                                            &{logic9} 
# ...                                            &{logic10} 

*** Keywords ***


Check With right Click Menu Insert 

    [Arguments]                                      ${logic_name}        ${signal_side}

    Scroll Element Into View                         xpath://div[contains(@id,'Simpl') and contains(text(),'${logic_name}')]
    Wait Until Element Is Visible                    xpath://div[contains(@id,'Simpl') and contains(text(),'${logic_name}')]
    ...                                              timeout=5s

    Double Click Element                             //div[contains(@id,'Simpl') and contains(text(),'${logic_name}')]

    Sleep                                            4s

    Click Element                                    dom:${CCIDE_ShadowRoot}[maximize]

    ${original_count}=                               Get Element Count
    ...                                              //div[contains(@title,'${logic_name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]

    Log                                              ${original_count}               console=yes

    Wait Until Element Is Visible                    xpath://div[contains(@title,'${logic_name}')]
    ...                                              timeout=10s
    ${signal_name_xpath}                             Custom Dynamically Change the XPath
    ...                                              ${CCIDE_Locators}[signals][signal_input_device]
    ...                                              replacing_value={device_name}
    ...                                              new_value=${logic_name}

    ${signal_xpath}                                  Custom Dynamically Change the XPath
    ...                                              ${signal_name_xpath}
    ...                                              replacing_value={signal_side}
    ...                                              new_value=${signal_side}

    Click Element                                    xpath:${signal_xpath}

    Wait Until Element Is Visible                    xpath:${CCIDE_Locators}[signals][signal_selcted]
    ...                                              timeout=10s


    Open Context Menu                                ${signal_xpath}

    Wait Until Element Is Visible                    ${CCIDE_Locators}[signals][right_click][context_menu_container]              timeout=10s

    Wait Until Element Is Visible                    ${CCIDE_Locators}[signals][right_click][insert_signal_parameter_field]        timeout=10s

    Click Element                                    ${CCIDE_Locators}[signals][right_click][insert_signal_parameter_field]


    Sleep                                            4s

    ${count}=                                        Get Element Count
    ...                                              //div[contains(@title,'${logic_name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]

    Log                                              ${count}              console=yes
    Log                                              ${original_count}                console=yes

    ${num}=                                          Set Variable            1

    IF                                               "${logic_name}"=="Stepper with Progress & Reset"
        ${num}=                                          Set Variable          2

    END

     Sleep                                            4s

     ${status}=                                       Evaluate
      ...                                              (${original_count}+${num}==${count})
    log                                              ${status}
 
    
    IF                                               ${status}==False
         Log Screenshot and Fail                          message=Signals are not getting increased. 
    END 

    Sleep                                            4s

    Close Device Logic Module

   
    





Check With ALT+ Menu Insert 


    [Arguments]                                      ${logic_name}               ${signal_side}

     Scroll Element Into View                         xpath://div[contains(@id,'Simpl') and contains(text(),'${logic_name}')]
    Wait Until Element Is Visible                    xpath://div[contains(@id,'Simpl') and contains(text(),'${logic_name}')]
    ...                                              timeout=5s

    Double Click Element                             //div[contains(@id,'Simpl') and contains(text(),'${logic_name}')]

    Sleep                                            5s

    Click Element                                    dom:${CCIDE_ShadowRoot}[maximize]

    ${original_count}=                               Get Element Count
    ...                                              //div[contains(@title,'${logic_name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]

    Log                                              ${original_count}                console=yes

    Wait Until Element Is Visible                    xpath://div[contains(@title,'${logic_name}')]
    ...                                              timeout=10s
    ${signal_name_xpath}                             Custom Dynamically Change the XPath
    ...                                              ${CCIDE_Locators}[signals][signal_input_device]
    ...                                              replacing_value={device_name}
    ...                                              new_value=${logic_name}

    ${signal_xpath}                                  Custom Dynamically Change the XPath
    ...                                              ${signal_name_xpath}
    ...                                              replacing_value={signal_side}
    ...                                              new_value=${signal_side}

    Click Element                                    xpath:${signal_xpath}

    Wait Until Element Is Visible                    xpath:${CCIDE_Locators}[signals][signal_selcted]
    ...                                              timeout=10s

    SeleniumLibrary.Press Keys                       ${CCIDE_Locators}[signals][signal_selcted]
    ...                                              ALT+ADD

    Sleep                                            5s

    ${count}=                                        Get Element Count
    ...                                              //div[contains(@title,'${logic_name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]

    Log                                              ${count}               console=yes

    ${num}=                                          Set Variable        1

    IF                                               "${logic_name}"=="Stepper with Progress & Reset"
        ${num}=                                          Set Variable                  2

    END

    Sleep                                            4s

     ${status}=                                       Evaluate
      ...                                              (${original_count}+${num}==${count})
    log                                              ${status}
 
    
    IF                                               ${status}==False
         Log Screenshot and Fail                          message=Signals are not getting increased. 
    END 

    Sleep                                            4s



     ${fixed_xpath}=                                  Run Keyword And Return Status
    ...                                              Element Should Be Visible
    ...                                              //div[contains(@class,'fixed')]
    IF                                               ${fixed_xpath}==True

        Click Element                                    //div[contains(@class,'fixed')]
        SeleniumLibrary.Press Keys                       ${CCIDE_Locators}[signals][signal_selcted]
        ...                                              ALT+ADD
        ${expanded_count}=                               Get Element Count
        ...                                              //div[contains(@title,'${logic_name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]

        Should Not Be True                               ${expanded_count}>${count}
    END
    Close Device Logic Module




Check with 1000 join scenario in Stepper2

    ${stepper_xpath}=    Custom Dynamically Change the XPath
    ...                  ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...                  replacing_value={logic_name}    new_value=Stepper with Progress & Reset
    ${stepper_title}=    Custom Dynamically Change the XPath
    ...                  ${CCIDE_Locators}[logics][generic_logic_title]
    ...                  replacing_value={name}    new_value=Stepper with Progress & Reset
    Scroll Element Into View                         xpath:${stepper_xpath}
    Wait Until Element Is Visible                    xpath:${stepper_xpath}
    ...                                              timeout=5s

    Double Click Element                             xpath:${stepper_xpath}

    Sleep                                            4s

    Click Element                                    dom:${CCIDE_ShadowRoot}[maximize]

    Sleep                                            4s

    Click Element                                    xpath:${stepper_title}//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@id,'O1L5')]

    Wait Until Element Is Visible                    xpath:${CCIDE_Locators}[signals][signal_selcted]
    ...                                              timeout=10s


    SeleniumLibrary.Press Keys                       ${CCIDE_Locators}[signals][signal_selcted]
    ...                                              ALT+SHIFT+ADD
    Check Multiple Selction Tab                      input=1000

    Sleep                                            5s

    Wait Until Element Is Visible                    xpath:${CCIDE_Locators}[signals][notification_content]               timeout=10s


    ${content}=                                      SeleniumLibrary.Get Text
    ...                                              locator=${CCIDE_Locators}[signals][notification_content]//span 

    Log                                              ${content}             console=yes


    Sleep                                            4s

    Close Device Logic Module







Add toggle and try to expand

    Open Logic View
    Add Module or Logic				                 Toggle
    Verify Module or Logic				             Toggle

    #Add Logic using Double Click                     text=Toggle              name=Toggle

    Scroll Element Into View                         xpath://div[contains(@id,'Simpl') and contains(text(),'Toggle')]
    Wait Until Element Is Visible                    xpath://div[contains(@id,'Simpl') and contains(text(),'Toggle')]
    ...                                              timeout=5s

    Sleep                                           5s

    Double Click Element                             //div[contains(@id,'Simpl') and contains(text(),'Toggle')]

    Sleep                                            5s

    Click Element                                    dom:${CCIDE_ShadowRoot}[maximize]

    ${original_count}=                               Get Element Count
    ...                                              //div[contains(@title,'Toggle')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]

    Log                                              ${original_count}                  console=yes

    Wait Until Element Is Visible                    xpath://div[contains(@title,'Toggle')]
    ...                                              timeout=10s
    ${signal_name_xpath}                             Custom Dynamically Change the XPath
    ...                                              ${CCIDE_Locators}[signals][signal_input_device]
    ...                                              replacing_value={device_name}
    ...                                              new_value=Toggle

    ${signal_xpath}                                  Custom Dynamically Change the XPath
    ...                                              ${signal_name_xpath}
    ...                                              replacing_value={signal_side}
    ...                                              new_value=Signal:2:Input


    Click Element                                    xpath:${signal_xpath}

    Wait Until Element Is Visible                    xpath:${CCIDE_Locators}[signals][signal_selcted]
    ...                                              timeout=10s

    SeleniumLibrary.Press Keys                       ${None}
    ...                                              ALT+ADD

    Sleep                                            5s

    ${count}=                                        Get Element Count
    ...                                              //div[contains(@title,'Toggle')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]

    Should Be Equal As Numbers                       ${original_count}          ${count}




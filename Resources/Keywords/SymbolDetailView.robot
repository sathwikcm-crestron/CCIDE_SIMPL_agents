*** Settings ***
Resource                                                                Resources/Helper/Helpers.robot



*** Variables ***

&{logic1}                                                               SpeedKey=IL                                                                             name=Interlock
&{logic2}                                                               SpeedKey=TOGGLE                                                                         name=Toggle
&{logic3}                                                               SpeedKey=JK                                                                             name=JK Flip Flop
&{logic4}                                                               SpeedKey=AND                                                                            name=AND
&{logic5}                                                               SpeedKey=OR                                                                             name=OR
&{logic6}                                                               SpeedKey=INIT                                                                           name=Analog Initialize
&{logic7}                                                               SpeedKey=PRESET                                                                         name=Analog Preset
&{logic8}                                                               SpeedKey=RAMP                                                                           name=Analog Ramp
&{logic9}                                                               SpeedKey=RAM                                                                            name=Analog RAM
&{logic10}                                                              SpeedKey=RAM2                                                                           name=Analog RAM From Database
&{logic11}                                                              SpeedKey=SEND                                                                           name=Serial Send
&{logic12}                                                              SpeedKey=STRINGIO                                                                       name=Serial I/O
&{logic13}                                                              SpeedKey=SRAM                                                                           name=Serial RAM
&{logic14}                                                              SpeedKey=SBUFFER                                                                        name=Serial Buffer
&{logic15}                                                              SpeedKey=ABUFFER                                                                        name=Analog Buffer
&{logic16}                                                              SpeedKey=XSIG                                                                           name=Intersystem Communications


@{logic_list}                                                          &{logic1}
...                                                                   &{logic2} 
...                                                                   &{logic3}
...                                                                   &{logic4}
...                                                                   &{logic5} 
...                                                                   &{logic6} 
...                                                                   &{logic7} 
...                                                                   &{logic8} 
...                                                                   &{logic9} 
...                                                                   &{logic10} 
...                                                                   &{logic11}
...                                                                   &{logic12} 
...                                                                   &{logic13} 
...                                                                   &{logic14} 
...                                                                   &{logic15} 
...                                                                   &{logic16} 





*** Keywords ***

Set Logic Comment And Extended Comment And Verify
  [Arguments]    ${logic_name}    ${comment}    ${extended_comment}
  ${logic_xpath}=    Dynamic XPath Change for Device Logic and Module    element_name=${logic_name}
  Click Element    xpath:${logic_xpath}
  Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=10s
  Clear Element Text    ${CCIDE_Locators}[properties][comment]
  Input Text    ${CCIDE_Locators}[properties][comment]    ${comment}
  SeleniumLibrary.Press Keys    ${CCIDE_Locators}[properties][comment]    ENTER
  ${actual_comment}=    Get Comment Text
  Should Be Equal As Strings    ${actual_comment}    ${comment}

  Wait Until Element Is Visible    ${CCIDE_Locators}[properties][extended_comment]    timeout=10s
  Clear Element Text    ${CCIDE_Locators}[properties][extended_comment]
  Input Text    ${CCIDE_Locators}[properties][extended_comment]    ${extended_comment}
  SeleniumLibrary.Press Keys    ${CCIDE_Locators}[properties][extended_comment]    ENTER
  ${actual_extended_comment}=    Get Element Attribute    ${CCIDE_Locators}[properties][extended_comment]    value
  Should Be Equal As Strings    ${actual_extended_comment}    ${extended_comment}


Add Logics and Check when Logic is Double Clicked on Programming


    [Documentation]



    FOR              ${logic}                 IN                         @{logic_list}
              Wait Until Element Is Visible                                           xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
              ...                                                                     timeout=10s
    
              Click Element                                                           xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

              ${speed_key}=                                                           Set Variable                            ${logic['SpeedKey']}

              ${name}=                                                                Set Variable                            ${logic['name']}

              Add the Logic using the speedKey                                        ${speed_key}

              Scroll Project Explorer Container
              ${xpath_name}=                                                          Custom Dynamically Change the XPath
              ...                                                                     ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
              ...                                                                     replacing_value={logic_name}
              ...                                                                     new_value=${name}

              Wait Until Element Is Visible                                           xpath:${xpath_name}             timeout=10s

              Double Click Element                                                    xpath:${xpath_name}

              ${symbol_detail_xpath}=                                                 Custom Dynamically Change the XPath
              ...                                                                     ${CCIDE_Locators}[Editors][symbol_detail_view]
              ...                                                                     replacing_value={logic_name}
              ...                                                                     new_value=${name}


              Wait Until Element Is Visible                                           ${symbol_detail_xpath}                   timeout=10s

              Click Element                                                           dom:${CCIDE_ShadowRoot}[maximize]

              Wait Until Element Is Visible                                           ${symbol_detail_xpath}              timeout=10s

              Wait Until Element Is Visible                                           ${CCIDE_Locators}[Editors][symbol_detail_view_container]          timeout=10s

              Sleep                                                                   4s

              Execute Javascript                                                      ${CCIDE_ShadowRoot}[close].click()

              Sleep                                                                   4s


    END



Check Symbols in Canvas after pin and unpin




     Sleep                                                                   4s

     Wait Until Element Is Visible
    ...                                                                     xpath:${CCIDE_Locators}[menu][view][view_link]
    ...                                                                     timeout=5s

     Click Element                                                           xpath:${CCIDE_Locators}[menu][view][view_link]
     Sleep                                                                   4s

     ${status}=                                                              Run Keyword And Return Status
     ...                                                                     Element Should be visible
     ...                                                                     ${CCIDE_Locators}[menu][view][tile_horizontal][active_sign]

     IF                                                                      '${status}'=='False'
         Wait Until Element Is Visible
         ...                                                                     xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]
         ...                                                                     timeout=5s
        Click Element                                                           locator=${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]
     END


     FOR                                                                     ${logic}                IN                    @{logic_list}

              ${speed_key}=                                                           Set Variable                ${logic['SpeedKey']}

              ${name}=                                                                Set Variable                ${logic['name']}


              ${xpath_name}=                                                          Custom Dynamically Change the XPath
              ...                                                                     ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
              ...                                                                     replacing_value={logic_name}
              ...                                                                     new_value=${name}

              Wait Until Element Is Visible                                           xpath:${xpath_name}              timeout=10s

              Double Click Element                                                    xpath:${xpath_name}

              ${symbol_detail_xpath}=                                                 Custom Dynamically Change the XPath
              ...                                                                     ${CCIDE_Locators}[Editors][symbol_detail_view]
              ...                                                                     replacing_value={logic_name}
              ...                                                                     new_value=${name}


              Wait Until Element Is Visible                                           ${symbol_detail_xpath}           timeout=10s

              Wait Until Element Is Visible                                           dom:${CCIDE_ShadowRoot}[symbol_detail_view_lock]           timeout=10s

              Click Element                                                           dom:${CCIDE_ShadowRoot}[symbol_detail_view_lock]

              ${logic_pinunpin_xpath}=                                                Custom Dynamically Change the XPath
              ...                                                                     ${CCIDE_Locators}[Editors][pin_and_unpin][unpin] 
              ...                                                                     replacing_value={logic_name}
              ...                                                                     new_value=${name}

              Wait Until Element Is Visible                                           dom:${CCIDE_ShadowRoot}[symbol_detail_view_pin]            timeout=10s

              Sleep                                                                   5s
              # Double Click Element                                                    dom:${CCIDE_ShadowRoot}[symbol_detail_view_pin]
              # Click Element                                                           dom:${CCIDE_ShadowRoot}[symbol_detail_view_pin]

              # Click Element                                                           dom:${CCIDE_ShadowRoot}[symbol_detail_view_pin]
              # Sleep                                                                   5s

            #                                                                       Double Click Element              dom:${CCIDE_ShadowRoot}[symbol_detail_view_pin]

            #                                                                       Execute Javascript                 dom:${CCIDE_ShadowRoot}[symbol_detail_view_pin].click()

            #                                                                       Click Element                  dom:${CCIDE_ShadowRoot}[symbol_detail_view_pin_2] 

              # Wait Until Element Is Visible                                           ${symbol_detail_xpath}                     timeout=10s

              # Wait Until Element Is Visible                                           ${CCIDE_Locators}[Editors][symbol_detail_view_container]             timeout=10s

              # Wait Until Element Is Visible                                           dom:${CCIDE_ShadowRoot}[symbol_detail_view_unlock]                   timeout=10s

              # Click Element                                                           dom:${CCIDE_ShadowRoot}[symbol_detail_view_unlock]

              # Sleep                                                                   4s

              # Element Should Be Visible                                               ${logic_pinunpin_xpath}

              # Execute Javascript                                                      ${CCIDE_ShadowRoot}[close].click()

              # Sleep                                                                   4s
        
    END

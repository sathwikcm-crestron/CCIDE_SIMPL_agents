*** Settings ***
Resource                                                                                                   Resources/Helper/Helpers.robot




*** Keywords ***

Drag and drop a logic symbol to a programming node under solution explorer

    [Documentation]

    Select Any Logic Symbol From Programming Library To Programming Node                                       text=memo                                                          name=Memory Interlock

    Wait Until Element Is Visible                                                                              locator=xpath:${CCIDE_Locators}[speed_key][incomplete]             timeout=10s
    

Drag and drop a logic symbol to a programming node under solution explorer and DOuble Click Element

    [Arguments]                                                                                                ${name}

    Sleep                                                                                                      5s
  
    Double Click Element                                                                                       locator=xpath://div[contains(@id,': ${name}')]

    ${xpath}=                                                                                                  Custom Dynamically Change the XPath
    ...                                                                                                        ${CCIDE_Locators}[speed_key][pane_incomplete]
    ...                                                                                                        replacing_value={name}
    ...                                                                                                        new_value=${name}

    Wait Until Page Contains Element                                                                           locator=${xpath}                                                   timeout=10s

    Close Device Logic Module



Drag and drop a logic symbol to a subfolder under programming node in solution explorer

    [Documentation]

    [Arguments]                                                                                                ${text}        ${name}

    Use Alt+S key combination from keyboard after programming node selection

    
    Wait Until Element Is Visible                                                                              locator=xpath://div[contains(@id,'New Subsystem')]
    ...                                                                                                        timeout=10s

    Click Element                                                                                              locator=xpath://div[contains(@id,'New Subsystem')]
    
    Open Logic View
    Add Module or Logic				                                                                           ${text}
    Verify Module or Logic				                                                                       ${text}

    #Add Logic using Double Click                                                                               ${text}                                                            ${name}


    ${xpath}=                                                                                                  Custom Dynamically Change the XPath
    ...                                                                                                        ${CCIDE_Locators}[speed_key][logic_incomplete]
    ...                                                                                                        replacing_value={name}
    ...                                                                                                        new_value=${name}

    Wait Until Element Is Visible                                                                              locator=${xpath}
    ...                                                                                                        timeout=10s


    ${sub_folder_xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                        ${CCIDE_Locators}[speed_key][sub_folder_incomplete]
    ...                                                                                                        replacing_value={name}
    ...                                                                                                        new_value=${name}


    Wait Until Element Is Visible                                                                              locator=${sub_folder_xpath}
    ...                                                                                                        timeout=10s



Drag and drop a logic symbol to a subfolder and Create All Required Signal Names

    [Documentation]

    [Arguments]                                                                                                ${name}


    
    Double Click Element                                                                                       //div[contains(@id,'Simpl') and contains(text(),'${name}')]

    Wait Until Element Is Visible                                                                              xpath://div[contains(@title,'${name}')]
    ...                                                                                                        timeout=10s

    Add Signal name to Logic                                                                                   logic_name=${name}
    ...                                                                                                        signal_side=I1L1
    ...                                                                                                        signal_name=ON

    SeleniumLibrary.Press Keys                                                                                 ${None}           ENTER

    Signal Edit Color                                                                                          original_color=rgba(219, 26, 26, 0.98)

    Add Signal name to Logic                                                                                   logic_name=${name}
    ...                                                                                                        signal_side=O1L1
    ...                                                                                                        signal_name=OFF

    SeleniumLibrary.Press Keys                                                                                 ${None}           ENTER

    Signal Edit Color                                                                                          original_color=rgba(219, 26, 26, 0.98)

    Add Signal name to Logic                                                                                   logic_name=${name}
    ...                                                                                                        signal_side=I1L2
    ...                                                                                                        signal_name=ON

    SeleniumLibrary.Press Keys                                                                                 ${None}            ENTER

    Signal Edit Color                                                                                          original_color=rgba(219, 26, 26, 0.98)

    Add Signal name to Logic                                                                                   logic_name=${name}
    ...                                                                                                        signal_side=O1L2
    ...                                                                                                        signal_name=OFF

    SeleniumLibrary.Press Keys                                                                                 ${None}             ENTER

    Signal Edit Color                                                                                          original_color=rgba(219, 26, 26, 0.98)

    Add Signal name to Logic                                                                                   logic_name=${name}
    ...                                                                                                        signal_side=I1L3
    ...                                                                                                        signal_name=ON

    SeleniumLibrary.Press Keys                                                                                                 ${None}             ENTER

    Signal Edit Color                                                                                          original_color=rgba(219, 26, 26, 0.98)

    
    ${xpath}=                                                                                                  Custom Dynamically Change the XPath
    ...                                                                                                        ${CCIDE_Locators}[speed_key][logic_incomplete]
    ...                                                                                                        replacing_value={name}
    ...                                                                                                        new_value=${name}

    Wait Until Element Is Not Visible                                                                          locator=${xpath}
    ...                                                                                                        timeout=10s


    ${sub_folder_xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                        ${CCIDE_Locators}[speed_key][sub_folder_incomplete]
    ...                                                                                                        replacing_value={name}
    ...                                                                                                        new_value=${name}


    Wait Until Element Is Not Visible                                                                          locator=${sub_folder_xpath}
    ...                                                                                                        timeout=10s

Remove signal names already created on logic symbol

    [Documentation]
    [Arguments]                                                                                                ${logic_name}
    ...                                                                                                        ${signal_side}
    
    Wait Until Element Is Visible                                                                              xpath://div[contains(@title,'${logic_name}')]
    ...                                                                                                        timeout=10s
    ${signal_name_xpath}                                                                                       Custom Dynamically Change the XPath
    ...                                                                                                        ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                                        replacing_value={device_name}
    ...                                                                                                        new_value=${logic_name}

    ${signal_xpath}                                                                                            Custom Dynamically Change the XPath
    ...                                                                                                        ${signal_name_xpath}
    ...                                                                                                        replacing_value={signal_side}
    ...                                                                                                        new_value=${signal_side}
    
    ${stat}=                                                                                                   Run Keyword And Return Status
    ...                                                                                                        Element Should Be Visible
    ...                                                                                                        xpath:${signal_xpath}
    IF   ${stat}==False
        ${signal_name_xpath}                                                                                   Custom Dynamically Change the XPath
        ...                                                                                                    ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                                    replacing_value={device_name}
        ...                                                                                                    new_value=${logic_name}

        ${signal_xpath}                                                                                        Custom Dynamically Change the XPath
        ...                                                                                                    ${signal_name_xpath}
        ...                                                                                                    replacing_value={signal_side}
        ...                                                                                                    new_value=${signal_side}
    END
    
    Click Element                                                                                              xpath:${signal_xpath}

    #Double Click Element                                                                                       ${CCIDE_Locators}[signals][signal_selcted]

    #Wait Until Element Is Visible                                                                              xpath:${CCIDE_Locators}[signals][input_field_signal]
    #...                                                                                                        timeout=2s
    # ${os_name}=   Get Operating System Name
    # IF    '${os_name}'=='Darwin'
    #     Press Keys                                                                                             ${CCIDE_Locators}[signals][input_field_signal]    COMMAND+A     BACKSPACE
    # ELSE
    #     Press Keys                                                                                             ${CCIDE_Locators}[signals][input_field_signal]        CTRL+a         BACKSPACE

    # END
    #Sleep                                                                                                      3s
    # Clear Element Text                                                                                         ${CCIDE_Locators}[signals][input_field_signal]

    # Sleep                                                                                                      3s    
    # ${xpath}=                                                                                                  Custom Dynamically Change the XPath
    # ...                                                                                                        ${CCIDE_Locators}[speed_key][logic_incomplete]
    # ...                                                                                                        replacing_value={name}
    # ...                                                                                                        new_value=${logic_name}
    
    # Sleep                                                                                                      3s 
    # Wait Until Element Is Visible                                                                              locator=${xpath}
    # ...                                                                                                        timeout=10s


    # ${sub_folder_xpath}=                                                                                       Custom Dynamically Change the XPath
    # ...                                                                                                        ${CCIDE_Locators}[speed_key][sub_folder_incomplete]
    # ...                                                                                                        replacing_value={name}
    # ...                                                                                                        new_value=${logic_name}

    # Sleep                                                                                                      3s 
    # Wait Until Element Is Visible                                                                              locator=${sub_folder_xpath}

















    



    





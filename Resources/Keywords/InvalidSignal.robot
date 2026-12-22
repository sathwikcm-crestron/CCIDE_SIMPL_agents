*** Settings ***
Resource                                                        Resources/Helper/Helpers.robot



*** Variables ***
${DIGITAL_NAME}                                                 digital
${ANALOG_NAME}                                                  analog
${SERIAL_NAME}                                                  serial
${DEVICE_NAME}                                                  TSW-1070

*** Keywords ***

Add a Device
    [Documentation]

    Click Element                                                   xpath:${CCIDE_Locators}[menu][view][view_link]
     Wait Until Element Is Visible
    ...                                                             xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                             timeout=5s
    Click Element                                                   xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                           2s
    # ${status}                                                     Run Keyword And Ignore Error
    Element Should Be Visible
    ...                                                             dom:${CCIDE_ShadowRoot}[devices]
    # IF                                                            ${status}==True
    Click Element
        ...                                                             dom:${CCIDE_ShadowRoot}[devices]
    # END
     Wait Until Element Is Visible
    ...                                                             xpath:${CCIDE_Locators}[devices][all]
    ...                                                             timeout=5s
    Click Element                                                   xpath:${CCIDE_Locators}[devices][all]
    # TSW1050
    Wait Until Element Is Visible
    ...                                                             xpath:${CCIDE_Locators}[devices][all_selcted]
    ...                                                             timeout=5s
    Input Text
    ...                                                             xpath:${CCIDE_Locators}[devices][search_box]
    ...                                                             text=tsw-1070
    Wait Until Element Is Visible                                   xpath:${CCIDE_Locators}[devices][tsw1070_label]              timeout=10s
    Double Click Element                                            locator=xpath:${CCIDE_Locators}[devices][tsw1070_label]
    Wait Until Element Is Visible
    ...                                                             xpath:${CCIDE_Locators}[devices][tsw1070device]
    ...                                                             timeout=5s

    ${tsw_slot_xpath}=    Dynamic XPath Change for Device Logic and Module
    ...                   element_name=IP-ID-03: TSW-1070
    Wait Until Element Is Visible                                   xpath:${tsw_slot_xpath}          timeout=3s
    Double Click Element                                            locator=xpath:${tsw_slot_xpath} 

    #Add Digital Name
    Add Signal Name to Device                                       signal_type=Digital
    ...                                                             signal_side=I1L1
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${DIGITAL_NAME}

    SeleniumLibrary.Press Keys                                                      ${None}           ENTER

    #Add Analog Name
    Add Signal Name to Device                                       signal_type=Analog
    ...                                                             signal_side=I2L1
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${ANALOG_NAME}

    SeleniumLibrary.Press Keys                                                      ${None}          ENTER

    #Add Serial Name
    Add Signal Name to Device                                       signal_type=Serial
    ...                                                             signal_side=I3L1
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${SERIAL_NAME}

    SeleniumLibrary.Press Keys                                                      ${None}          ENTER




Check digital signal name with analog and serial signals

    [Documentation]

    Add Signal Name to Device                                       signal_type=Digital
    ...                                                             signal_side=O1L1
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${ANALOG_NAME}

    SeleniumLibrary.Press Keys                                                      ${None}             ENTER

    Error Toast Message                                             ${ANALOG_NAME} 

    Add Signal Name to Device                                       signal_type=Digital
    ...                                                             signal_side=O1L2
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${SERIAL_NAME} 

    SeleniumLibrary.Press Keys                                                      ${None}             ENTER

    Error Toast Message                                             ${SERIAL_NAME}


    




Check analog signal name with digital and serial signals

    [Documentation]

    Add Signal Name to Device                                       signal_type=Analog
    ...                                                             signal_side=O2L1
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${DIGITAL_NAME}

    SeleniumLibrary.Press Keys                                                      ${None}              ENTER

    Error Toast Message                                             ${DIGITAL_NAME} 

    Add Signal Name to Device                                       signal_type=Analog
    ...                                                             signal_side=O2L2
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${SERIAL_NAME} 

    SeleniumLibrary.Press Keys                                                      ${None}             ENTER

    Error Toast Message                                             ${SERIAL_NAME}


Check serial signal name with analog and digital signals
    
    [Documentation]

    Add Signal Name to Device                                       signal_type=Serial
    ...                                                             signal_side=I3L1
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${DIGITAL_NAME}

    SeleniumLibrary.Press Keys                                                      ${None}            ENTER

    Error Toast Message                                             ${DIGITAL_NAME} 

    Add Signal Name to Device                                       signal_type=Serial
    ...                                                             signal_side=I3L2
    ...                                                             device_name=${DEVICE_NAME}
    ...                                                             signal_name=${ANALOG_NAME} 

    SeleniumLibrary.Press Keys                                                      ${None}          ENTER

    Error Toast Message                                             ${ANALOG_NAME}



Check invalid signal name by giving space
    
    [Documentation]


    ${xpath}                                                        Custom Dynamically Change the XPath
    ...                                                             ${CCIDE_Locators}[signals][signal_type_button]
    ...                                                             replacing_value={type}
    ...                                                             new_value=Digital
    
    ${signal_name_xpath}                                            Custom Dynamically Change the XPath
    ...                                                             ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                             replacing_value={device_name}
    ...                                                             new_value=${DEVICE_NAME}

    ${signal_xpath}                                                 Custom Dynamically Change the XPath
    ...                                                             ${signal_name_xpath}
    ...                                                             replacing_value={signal_side}
    ...                                                             new_value=I1L2

    Wait Until Element Is Visible                                   xpath:${xpath}
    ...                                                             timeout=10s

    Click Element                                                   xpath:${xpath}

    Wait Until Element Is Visible                                   xpath:${signal_xpath}
    ...                                                             timeout=10s

  
    Click Element                                                   xpath:${signal_xpath}
    #Set Focus To Element                                            ${signal_xpath}
    Double Click Element                                            ${signal_xpath}
    SeleniumLibrary.Press Keys                                                      ${signal_xpath}         SPACE        12        ENTER
    Sleep                                                           2s
    # Validation

   Wait Until Element Is Visible                                   xpath://span[contains(text(),'_') and contains(@id,'Signal')]             timeout=5s




When signal is in edit mode press tab
    [Documentation]

    Wait Until Element Is Visible                                   xpath://div[contains(@title,'12-Button')] 
    ...                                                             timeout=10s
    Click Element                                                   xpath://span[contains(@id,'Signal:1:Input')]
    Sleep                                                           4s
    Double Click Element                                            ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                   xpath:${CCIDE_Locators}[signals][input_field_signal]
    ...                                                             timeout=10s
    SeleniumLibrary.Press Keys                                                      ${CCIDE_Locators}[signals][input_field_signal] 
    ...                                                             TAB
    Sleep                                                           3s
    Wait Until Element Is Visible                                   //div[contains(@id, 'O1L1') and contains(@class,'selected')]
    ...                                                             timeout=10s

keep clicking signal for logic or device
    [Documentation]
    Wait Until Element Is Visible                                   //div[contains(@title,'12-Button')] 
    ...                                                             timeout=10s
    Click Element                                                   xpath://span[contains(@id,'Signal:1:Input')]
    Sleep                                                           2s
    Click Element                                                   xpath://span[contains(@id,'Signal:1:Input')]


keep pressing enter in symbol
    [Documentation]

    Wait Until Element Is Visible                                   xpath://div[contains(@title,'12-Button')] 
    ...                                                             timeout=10s

    Click Element                                                   xpath://span[contains(@id,'Signal:1:Input')]

    SeleniumLibrary.Press Keys                                                      ${None}               ENTER

    SeleniumLibrary.Press Keys                                                      ${None}               ENTER



















    











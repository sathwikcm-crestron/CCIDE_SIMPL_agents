*** Settings ***
Resource                                                                                             Resources/Keywords/SetWatchOnAllSignals.robot





*** Variables ***

@{LOGIC_LIST}                                                                                        Interlock
...                                                                                                  Serial Buffer
...                                                                                                  Analog Buffer

@{MODULE_NAMES}                                                                                      AccuWater R116 (cm)
...                                                                                                  12-button Numeric Keypad v1.1 (cm)
...                                                                                                  Crestron C2N-TXM/Adagio XM MLX-2 GUI Interface v1.2 (cm)
...                                                                                                  12-button Numeric Keypad v1.1 (cm)

@{LOGIC_LIST2}                                                                                       Toggle 
...                                                                                                  Serial I/O
...                                                                                                  Analog Ramp

&{LOGIC_TYPE_1}                                                                                      name=Toggle            signal_side=I1L1    signal_name=ONEEE        signal_type=Digital 
&{LOGIC_TYPE_2}                                                                                      name=Interlock         signal_side=I1L1    signal_name=ONEEE        signal_type=Digital
&{LOGIC_TYPE_3}                                                                                      name=Serial I/O        signal_side=O1L1    signal_name=ThREEEE      signal_type=Serial
&{LOGIC_TYPE_4}                                                                                      name=Serial Buffer     signal_side=O1L1    signal_name=ThREEEE      signal_type=Serial
&{LOGIC_TYPE_5}                                                                                      name=Analog Ramp       signal_side=O1L1    signal_name=TWOOO        signal_type=Analog
&{LOGIC_TYPE_6}                                                                                      name=Analog Buffer     signal_side=O1L1    signal_name=TWOOO        signal_type=Analog

@{LOGIC_TYPE_LIST}                                                                                   &{LOGIC_TYPE_1}
...                                                                                                  &{LOGIC_TYPE_2}
...                                                                                                  &{LOGIC_TYPE_3}
...                                                                                                  &{LOGIC_TYPE_4}
...                                                                                                  &{LOGIC_TYPE_5}                    

@{DEVICE_NAMES}                                                                                      HZ2-KPCN
...                                                                                                  SNMP
...                                                                                                  Fusion Room                                                                                             

@{DEVICE_NAMES_1}                                                                                    TSW-1070
...                                                                                                  TSW-1060

&{DEVICE_INPUT_SIGNAL_1}                                                                             name=TSW-1070    signal_type=Digital    signal_side=O1L2    signal_name=ONEEE
&{DEVICE_INPUT_SIGNAL_2}                                                                             name=TSW-1070    signal_type=Analog     signal_side=I2L1    signal_name=TWOOO
&{DEVICE_INPUT_SIGNAL_3}                                                                             name=TSW-1070    signal_type=Serial     signal_side=I3L3    signal_name=ThREEEE
&{DEVICE_INPUT_SIGNAL_4}                                                                             name=TSW-1060    signal_type=Digital    signal_side=O1L2    signal_name=ONEEE
&{DEVICE_INPUT_SIGNAL_5}                                                                             name=TSW-1060    signal_type=Analog     signal_side=I2L1    signal_name=TWOOO
&{DEVICE_INPUT_SIGNAL_6}                                                                             name=TSW-1060    signal_type=Serial     signal_side=I3L3    signal_name=ThREEEE

@{DEVICE_INPUT_LIST}                                                                                 &{DEVICE_INPUT_SIGNAL_1}
...                                                                                                  &{DEVICE_INPUT_SIGNAL_2}
...                                                                                                  &{DEVICE_INPUT_SIGNAL_3}
...                                                                                                  &{DEVICE_INPUT_SIGNAL_4}
...                                                                                                  &{DEVICE_INPUT_SIGNAL_5}
...                                                                                                  &{DEVICE_INPUT_SIGNAL_6}

${CONTROL_SYSTEM}                                                                                    MC4
${SOLUTION_NAME}                                                                                     CONSIM_3277
${PROJECT_NAME}                                                                                      CONSIM_3277

*** Test Cases ***

Delete Signal And Parameter

    [Tags]                                                                                           regression    application_operation    vm1    run3    tag2


    [Teardown]                                                                                       Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system MC4

    Custom Create SIMPLE Solution                                                                    sol_name=${SOLUTION_NAME}
    ...                                                                                              proj_name=${PROJECT_NAME}
    ...                                                                                              content_type=${CONTROL_SYSTEM}
    ...                                                                                              programming_type=Audio_Distribution
    
    #Step 2 - Add following symbols one by one using speedkey from device, TSW-1060, TSW-1070, HZ2-KPCN, SNMP, C3COM-3, Fusion Room

    Add Devices                                                                                      @{DEVICE_NAMES}

    #Step 3 - Add following symbols one by one JK, Interlock, Analog Ramp, SBuffer, ABuffer, Toggle.
    #FOR                                                                                              ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                     @{LOGIC_LIST}
    #END
    
    Open Logic View
    Add Module or Logic				                                                                 JK Flip Flop
    Verify Module or Logic				                                                             JK Flip Flop

    #Add Logic using Double Click                                                                     text=JK Flip Flop        name=JK Flip Flop
    #Step 4 - Add following symbols one by one AccuWater R116, Adaigo, 12-Button Numeric Keypad.
    Add Modules                                                                                      @{MODULE_NAMES}
    
    #Step 5 - Give appropriate name to all required signals in symbol/Device.
    FOR    ${device_name}    IN    @{DEVICE_NAMES}
        Scroll Element Into View                                                                     locator=xpath://div[contains(@id,'${device_name}')]
        Sleep    5s
        Double Click Element                                                                         locator=xpath://div[contains(@id,'${device_name}')]
        Sleep    5s
        Click Element                                                                                locator=xpath://div[contains(@id,'${device_name}')]
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                               xpath://div[contains(@id,'${device_name}')]    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                                               xpath://div[contains(@id,'${device_name}')]    CTRL+SHIFT+B        ENTER
        END
        Sleep    5s
        
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END

    Scroll Element Into View                                                                         locator=xpath://div[contains(@id,'JK Flip Flop')]
    Sleep    5s
    Double Click Element                                                                             locator=xpath://div[contains(@id,'JK Flip Flop')]
    Sleep    5s
    Click Element                                                                                    locator=xpath://div[contains(@id,'JK Flip Flop')]
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                                   xpath://div[contains(@id,'JK Flip Flop')]    COMMAND+SHIFT+B     ENTER
    ELSE
        SeleniumLibrary.Press Keys                                                                                   xpath://div[contains(@id,'JK Flip Flop')]    CTRL+SHIFT+B        ENTER
    END
    
    ${element_present}=        Run Keyword And Return Status                                         Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
    Run Keyword If    ${element_present}        Click Element                                        dom:${CCIDE_ShadowRoot}[close]
    
    FOR    ${module_name}    IN    @{MODULE_NAMES}
        Scroll Element Into View                                                                     locator=xpath://div[contains(@id,'${module_name}')]
        Sleep    5s
        Double Click Element                                                                         locator=xpath://div[contains(@id,'${module_name}')]
        Sleep    5s
        Click Element                                                                                locator=xpath://div[contains(@id,'${module_name}')]
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                               xpath://div[contains(@id,'${module_name}')]    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                                               xpath://div[contains(@id,'${module_name}')]    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END
    
    #Step 6 - Check deleting digital signal with delete key from device symbol one by one on both input and output que, Check deleting analog signal 
    # with delete key from device symbol, Check deleting serial signal with delete key from device symbol, Check deleting ambugious signal with delete key device symbol
    Add Devices                                                                                      @{DEVICE_NAMES_1}
    
    Remove Signal Field from Device using Keyboard Shortcut                                          TSW-1070        O1L1        Digital

    Remove Signal Field from Device using Keyboard Shortcut                                          TSW-1070        I2L1         Analog

    Remove Signal Field from Device using Keyboard Shortcut                                          TSW-1070        I3L1        Serial
    
    #Step 7 - Check deleting multiple signals with delete key from device symbol
    Remove Multiple Signal Field from Device                                                         TSW-1070        O1L1        Digital

    
    #Step 8 - Add a TSW-1060 give signals name and make routed signals for all 3 types after adding toggle,string buffer and analog ramp. 
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        
        ${name}=    Set Variable                                                                     ${device['name']}
        ${signal_type}=    Set Variable                                                              ${device['signal_type']}
        ${signal_side}=   Set Variable                                                               ${device['signal_side']}
        ${signal_name}=   Set Variable                                                               ${device['signal_name']}
        
        ${device_name_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${name}

        Scroll Element Into View                                                                     ${device_name_xpath}
        Click Element                                                                                xpath:${device_name_xpath}
        Open Context Menu                                                                            xpath:${device_name_xpath}
        Sleep                                                                                        3s 
        Wait Until Element Is Visible                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                        3s
        Click Element                                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                        5s
    
        Add Signal Name to Device                                                                    signal_type=${signal_type}    signal_side=${signal_side}    device_name=${name}    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                                   ${NONE}    ENTER  
        Close Device Logic Module
        Sleep                                                                                        2s
    END
    Sleep                                                                                            3s

    #FOR                                                                                              ${logic_name}        IN        @{LOGIC_LIST2}
    Add Logic using Double Click                                                                     @{LOGIC_LIST2}
    #END
    
    FOR    ${sig}    IN            @{LOGIC_TYPE_LIST}

        ${name}=    Set Variable                                                                     ${sig['name']}
        ${signal_side}=   Set Variable                                                               ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                               ${sig['signal_name']}
        ${signal_type}=   Set Variable                                                               ${sig['signal_type']}
        
        Scroll Project Explorer Container
        ${logic_name_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${name}

        Scroll Element Into View                                                                     ${logic_name_xpath}
        Double Click Element                                                                         ${logic_name_xpath}

        Sleep                                                                                        5s
        Add Signal Name to Logic                                                                     logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}         
        Sleep                                                                                        5s
        ${color}                                                                                     Get Color Of the Text           type=${signal_type}
        #Should Be Equal As Strings                                                                   ${color}     rgba(54, 59, 64, 0.98)
        Should Be Equal As Strings                                                                  ${color}     rgba(0, 0, 0, 1) 
        Close Device Logic Module
        Sleep                                                                                        5s
    END
    
   
    #Step 9 - Delete all 3 types of signals with delete key from different device symbol.
    Remove Signal Field from Device                                                                  TSW-1070        O1L2        Digital
    Remove Signal Field from Device                                                                  TSW-1070        I2L1        Analog
    Remove Signal Field from Device                                                                  TSW-1070        I3L3        Serial
    
    #Step 10 - Delete multiple signals /parameters togather when selected with ctrl/Shift/ Mouse key
    Remove Multiple Signal Field from Device                                                         TSW-1070        O1L1        Digital
    
    #Step 11 - Check deleteing signal when they are unrouted
    Remove Multiple Signal Field from Device                                                         TSW-1070        O1L1        Digital
    
    #Step 12 - Check deleting signal when symbol or device is maximized

    Remove Signal Field from Device                                                                  TSW-1070        I1L2        Digital

    #Step 13 - Check deleting signal when symbols or devices are having auto tile vertical
    Click Element                                                                                    xpath:${CCIDE_Locators}[menu][view][view_link]
    Sleep                                                                                            2s 
    Click Element                                                                                    xpath:${CCIDE_Locators}[menu][view][menu_vertical]
    
    Sleep                                                                                            3s 
    
    Remove Signal Field from Device                                                                  TSW-1070        I1L3        Digital
    #Step 14 - Check deleting signal when symbols or devices are having auto tile horizontal
    Click Element                                                                                    xpath:${CCIDE_Locators}[menu][view][view_link]
    Sleep                                                                                            2s 
    Click Element                                                                                    xpath:${CCIDE_Locators}[menu][view][menu_horizontal]
    
    Sleep                                                                                            3s 
    
    Remove Signal Field from Device                                                                  TSW-1070        I1L1        Digital

    #Step 15 - Verify dirty status of symbol
    ${title}=        Get Title
    Should Contain                                                                                   ${title}    *
    Log                                                                                              The window title is: ${title}
    #Step 16 - Save solution and verify dirty status
    Click Element                                                                                    xpath:${CCIDE_Locators}[menu][file][file_link]
    Sleep                                                                                            3s 
    Click Element                                                                                    xpath:${CCIDE_Locators}[menu][file][file_hover][save_all]
    Sleep                                                                                            3s 
    
    ${title}=        Get Title
    Should Not Contain                                                                               ${title}    *
    Log                                                                                              The window title is: ${title}
    #Step 17 - Compile project
    Compiling the project
    ...                                                                                              type=xpath
    ...                                                                                              locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    
    #Check EULA File Exists in the system
    Check EULA File Exists

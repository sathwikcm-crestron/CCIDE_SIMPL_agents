*** Settings ***
Resource                                                                                             Resources/Keywords/SetWatchOnAllSignals.robot



*** Variables ***

@{LOGIC_LIST}                                                                                        Multiple Serial Send 
...                                                                                                  Analog Non-Volatile Ramp
...                                                                                                  Analog Initialize
...                                                                                                  Interlock
...                                                                                                  Toggle
...                                                                                                  Analog Preset
...                                                                                                  Analog Equate                            


@{MODULE_LIST}                                                                                       AccuWater R116 (cm)
...                                                                                                  12-button Numeric Keypad v1.1 (cm)
...                                                                                                  Adcom GTP-602 (cm)
...                                                                                                  Animator v1.1 (cm)
...                                                                                                  Channel Presets Extender (8 presets) (cm)


@{DEVICE_LIST}                                                                                       TSW-1070
...                                                                                                  CNX-B8

${CONTROL_SYSTEM}                                                                                    MC4
${SOLUTION_NAME}                                                                                     CONSIM_3281
${PROJECT_NAME}                                                                                      CONSIM_3281

*** Test Cases ***

Clear Watch On ALl Signals

    [Tags]                                                                                           regression    application_operation    vm2    run2    tag2


    [Teardown]                                                                                       Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system MC4

    Custom Create SIMPLE Solution                                                                    sol_name=${SOLUTION_NAME}
    ...                                                                                              proj_name=${PROJECT_NAME}
    ...                                                                                              content_type=${CONTROL_SYSTEM}
    ...                                                                                              programming_type=Audio_Distribution

    
    #Step 2 - Add following logic/device/module symbol, 
    #         Logic symbols: SEND, RAMPNV, INIT, IL, TOGGLE, Analog PreClear, Analog Equate
    #         Device Symbols: COM 2-Way Serial Driver, COM 2-Way Serial Driver (3-pin), TSW-1070, HZ2-KPCN, CNX-B8
    #         Module symbols: AccuWater R116, Adaigo, 12Button Numeric Keypad, Adcom GTP-602(cm), Animator v1.1(cm), Channel preClear
    #FOR                                                                                              ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                     @{LOGIC_LIST}
    #END

    Add Modules                                                                                      @{MODULE_LIST}

    Add Devices                                                                                      @{DEVICE_LIST}

    #Step 3 - Use Ctrl +Shift + B to add signal names to all symbols, Perform following actions on all symbols one by one. Apply Set watch to all needed signals
    FOR                                                                                              ${logic_name}        IN        @{LOGIC_LIST}
        ${stat}=                                                                                     Run Keyword And Return Status
        ...                                                                                          Element Should Be Visible
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        IF   ${stat}==True
            Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        END
        ${logic_name_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${logic_name}

        Scroll Element Into View                                                                     locator=xpath:${logic_name_xpath}
        Sleep    5s
        Double Click Element                                                                         locator=xpath:${logic_name_xpath}
        Sleep    5s
        Click Element                                                                                locator=xpath:${logic_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                               xpath:${logic_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                                               xpath:${logic_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END

    FOR                                                                                              ${module_name}        IN        @{MODULE_LIST}
        ${mod_name_xpath}                                                                            Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${module_name}

        Scroll Element Into View                                                                     locator=xpath:${mod_name_xpath}
        Sleep    5s
        Double Click Element                                                                         locator=xpath:${mod_name_xpath}
        Sleep    5s
        Click Element                                                                                locator=xpath:${mod_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                               xpath:${mod_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                                               xpath:${mod_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END

    FOR                                                                                              ${device_name}        IN        @{DEVICE_LIST}
        ${dev_name_xpath}                                                                            Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${device_name}

        Scroll Element Into View                                                                     locator=xpath:${dev_name_xpath}
        Sleep    5s
        Double Click Element                                                                         locator=xpath:${dev_name_xpath}
        Sleep    5s
        Click Element                                                                                locator=xpath:${dev_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                               xpath:${dev_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                                               xpath:${dev_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        Sleep    5s
        
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END
    
    FOR    ${device_name}    IN    @{DEVICE_LIST}
        Check Set watch to All on All signal of logic/device/module symbol with right click menu     name=${device_name}    signal_side=I1L1
    END

    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        Check Set watch to All on All signal of logic/device/module symbol with right click menu     name=${logic_name}    signal_side=I1L1
    END
    
    FOR    ${module_name}    IN    @{MODULE_LIST}
        Check Set watch to All on All signal of logic/device/module symbol with right click menu     name=${module_name}    signal_side=I1L1
    END

    #Step 4 - Check Clear watch to All on All digital signal of logic/device/module symbol with right click menu
    #Step 5 - Check Clear watch to All on All analog signal of logic/device/module symbol with right click menu
    #Step 6 - Check Clear watch to All on All serial signal of logic/device/module symbol with right click menu
    FOR    ${device_name}    IN    @{DEVICE_LIST}
        Check Clear watch to All on All signal of logic/device/module symbol with right click menu    name=${device_name}    signal_side=I1L1
    END

    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        Check Clear watch to All on All signal of logic/device/module symbol with right click menu    name=${logic_name}    signal_side=I1L1
    END
    
    FOR    ${module_name}    IN    @{MODULE_LIST}
        Check Clear watch to All on All signal of logic/device/module symbol with right click menu    name=${module_name}    signal_side=I1L1
    END

    #Step 7 - Check Dirty state when Clear watch to All is applied on signal
    ${title}=        Get Title
    Should Contain                                                                                    ${title}    *
    Log                                                                                               The window title is: ${title}
    #Step 8 - Check Clear watch all for symbols from right click menu in programming section
    
    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        Open Detaiil Symbol                                                                           name=${logic_name}

        Validate Clear Watch on All Signals on Symbol

        Close Device Logic Module
    END

    #Step 9 - Check Clear watch all for symbols from right click menu in Hardware section
    
    FOR    ${device_name}    IN    @{DEVICE_LIST}
        Open Detaiil Symbol                                                                           name=${device_name}

        Validate Clear Watch on All Signals on Symbol

        Close Device Logic Module
    END
    
    #Step 10 - Repeat same actions to all symbols
    
    FOR    ${module_name}    IN    @{MODULE_LIST}
        Open Detaiil Symbol                                                                           name=${module_name}

        Validate Clear Watch on All Signals on Symbol

        Close Device Logic Module
    END
    
    #Step 11 - Apply clear watch on all 3 signals, rename it to a signal which is having set watch applied verify
    
    Open Detaiil Symbol                                                                               name=Toggle

    Select Signal                                                                                     Toggle     I1L1     Digital
     ${signal_name_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                               ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                               replacing_value={device_name}
    ...                                                                                               new_value=Toggle

    ${signal_xpath}                                                                                   Custom Dynamically Change the XPath
    ...                                                                                               ${signal_name_xpath}
    ...                                                                                               replacing_value={signal_side}
    ...                                                                                               new_value=Signal:1:Input

    Open Context Menu                                                                                 ${signal_xpath}

    Rename Signal Globally                                                                            rename_input=PQR

    Validate Clear Watch on All Signals on Symbol
    
    Click Element                                                                                     ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    #Check EULA File Exists in the system
    Check EULA File Exists

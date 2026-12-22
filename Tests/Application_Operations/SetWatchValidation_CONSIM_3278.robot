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
${SOLUTION_NAME}                                                                                     CONSIM_3278
${PROJECT_NAME}                                                                                      CONSIM_3278

*** Test Cases ***

Set Watch Validation

    [Tags]                                                                                     regression    application_operation    vm2    run4    tag2


    [Teardown]                                                                                 Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system PRO4 in Mac machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                             sol_name=${SOLUTION_NAME}
    ...                                                                                       proj_name=${PROJECT_NAME}
    ...                                                                                       content_type=${CONTROL_SYSTEM}
    ...                                                                                       programming_type=Audio_Distribution

    
    #Step 2 - Add following logic/device/module symbol, 
    #         Logic symbols: SEND, RAMPNV, INIT, IL, TOGGLE, Analog Preset, Analog Equate
    #         Device Symbols: COM 2-Way Serial Driver, COM 2-Way Serial Driver (3-pin), TSW-1070, HZ2-KPCN, CNX-B8
    #         Module symbols: AccuWater R116, Adaigo, 12Button Numeric Keypad, Adcom GTP-602(cm), Animator v1.1(cm), Channel preset
    #FOR                                                                                          ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                 @{LOGIC_LIST}
    #END

    Add Modules                                                                                  @{MODULE_LIST}

    Add Devices                                                                                  @{DEVICE_LIST}

    #Step 3 - Use Ctrl +Shift + B to add signal names to all symbols, Perform following actions on all symbols one by one. Apply Set watch to all needed signals
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    FOR                                                                                              ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${logic_name}

        
        Scroll Element Into View                                                                     ${logic_name_xpath}
        Sleep    3s
        Double Click Element                                                                         ${logic_name_xpath}
        Sleep    3s
        Click Element                                                                                ${logic_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                               ${logic_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                               ${logic_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END

    FOR                                                                                              ${module_name}        IN        @{MODULE_LIST}
        ${mod_name_xpath}                                                                            Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${module_name}

        Scroll Element Into View                                                                     ${mod_name_xpath}
        Sleep    5s
        Double Click Element                                                                         ${mod_name_xpath}
        Sleep    5s
        Click Element                                                                                ${mod_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                               ${mod_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                               ${mod_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END

    FOR                                                                                              ${device_name}        IN        @{DEVICE_LIST}
        ${dev_name_xpath}                                                                            Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${device_name}

        Scroll Element Into View                                                                     ${dev_name_xpath}
        Sleep    5s
        Double Click Element                                                                         ${dev_name_xpath}
        Sleep    5s
        Click Element                                                                                ${dev_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                               ${dev_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                               ${dev_name_xpath}    CTRL+SHIFT+B        ENTER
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
    
    #Step 4 - Check set watch on individual digital signal of logic/device/module symbol with right click menu
    
    Check Clear watch on a signal of logic/device/module symbol with right click menu               name=TSW-1070    signal_side=I1L1

    Check set watch on individual digital signal of symbol with right click menu                    name=TSW-1070    signal_side=I1L1

    #Step 5 - Check set watch on individual analog signal of logic/device/module symbol with right click menu
    
    Check Clear watch on a signal of logic/device/module symbol with right click menu               name=Analog Initialize    signal_side=O1L1    
    
    Check set watch on individual digital signal of symbol with right click menu                    name=Analog Initialize    signal_side=O1L1

    #Step 6 - Check set watch on individual serial signal of logic/device/module symbol with right click menu
    
    Check Clear watch on a signal of logic/device/module symbol with right click menu               name=AccuWater R116 (cm)    signal_side=O1L5

    Check set watch on individual digital signal of symbol with right click menu                    name=AccuWater R116 (cm)    signal_side=O1L5
   
    #Step 7 - Check set watch on individual digital signal of logic/device/module symbol with Alt/Option + W Keyboard Shortcut

    Check Clear watch on a signal of logic/device/module symbol Using Keyboard Shortcut             name=Toggle    signal_side=I1L1

    Check set watch on individual digital signal of logic/device/module symbol with Alt/Option + W Keyboard Shortcut        name=Toggle    signal_side=I1L1

    #Step 8 - Check set watch on individual analog signal of logic/device/module symbol with Alt/Option + W Keyboard Shortcut

    Check Clear watch on a signal of logic/device/module symbol Using Keyboard Shortcut               name=Adcom GTP-602 (cm)    signal_side=O1L7

    Check set watch on individual digital signal of logic/device/module symbol with Alt/Option + W Keyboard Shortcut        name=Adcom GTP-602 (cm)    signal_side=O1L7

    #Step 9 - Check set watch on individual serial signal of logic/device/module symbol with Alt/Option + W Keyboard Shortcut

    Check Clear watch on a signal of logic/device/module symbol Using Keyboard Shortcut               name=AccuWater R116 (cm)    signal_side=O1L3

    Check set watch on individual digital signal of logic/device/module symbol with Alt/Option + W Keyboard Shortcut        name=AccuWater R116 (cm)    signal_side=O1L3

    #Step 10 - Repeat same actions to all symbols
    
    Check Clear watch on a signal of logic/device/module symbol with right click menu               name=CNX-B8    signal_side=I1L1
    Check set watch on individual digital signal of symbol with right click menu                    name=CNX-B8    signal_side=I1L1

    Check Clear watch on a signal of logic/device/module symbol with right click menu               name=Analog Non-Volatile Ramp    signal_side=O1L1
    Check set watch on individual digital signal of symbol with right click menu                    name=Analog Non-Volatile Ramp    signal_side=O1L1

    Check Clear watch on a signal of logic/device/module symbol with right click menu               name=12-button Numeric Keypad v1.1 (cm)    signal_side=O1L5
    Check set watch on individual digital signal of symbol with right click menu                    name=12-button Numeric Keypad v1.1 (cm)    signal_side=O1L5

    #Step 11 - Apply set watch on a signal, rename it and verify
    Open Detaiil Symbol    name=Toggle

    Select Signal        Toggle     I1L1     Digital
     ${signal_name_xpath}                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=Toggle

    ${signal_xpath}           
    ...                                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=I1L1

    Open Context Menu                           ${signal_xpath}

    Rename Signal Globally    rename_input=XYZ

    Validate Set Watch on All Signals on Symbol
    
    Click Element                                                                                ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    #Check EULA File Exists in the system
    Check EULA File Exists

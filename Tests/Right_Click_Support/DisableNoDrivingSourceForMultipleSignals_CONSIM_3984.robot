*** Settings ***
Resource                                                                                          Resources/Keywords/SetWatchOnAllSignals.robot
Resource                                                                                          Resources/Keywords/CompilationLogic.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Analog Compare 
...                                                                                               Interlock
...                                                                                               Toggle
...                                                                                               Analog Ramp

@{DEVICE_NAMES}                                                                                   TSW-1070
...                                                                                               HZ2-KPCN

@{DEVICE_NAMES_1}                                                                                 TSW-1070
...                                                                                               HZ2-KPCN Button/LED Functions

@{DEVICE_SLOTS}                                                                                   ${CCIDE_Locators}[devices][slot5_toggle]
...                                                                                               ${CCIDE_Locators}[devices][slot4_toggle]

@{MODULE_NAMES}                                                                                   Animator v1.1 (cm)
...                                                                                               Adagio (ADMS) OSD Navigation v1.0 (cm)            

@{MODULE_NAMES_1}                                                                                 Animator
...                                                                                               Adagio            

${CONTROL_SYSTEM}                                                                                 PRO4
${SOLUTION_NAME}                                                                                  CONSIM_3984
${PROJECT_NAME}                                                                                   CONSIM_3984

*** Test Cases ***

Disable or Enable No Driving Source for Multiple Signals

    [Tags]                                                                                        regression    right_click_support    vm2    run1    tag3


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 -Create a new solution with SIMPL project with control system PRO4 in Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - Add following logic/device/module symbol, Logic symbols: INIT, IL, TOGGLE. Device Symbols: TSW-1070, HZ2-KPCN, CNX-B8. Module symbols: AccuWater R116, Adaigo
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    Add Modules                                                                                   @{MODULE_NAMES}
    FOR                                                                                           ${module_name}        IN        @{MODULE_NAMES_1}
        ${mod_name_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${module_name}

        Double Click Element                                                                      locator=${mod_name_xpath}
        Sleep                                                                                     3s
        Click Element                                                                             locator=${mod_name_xpath}
        Sleep                                                                                     3s
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                            ${mod_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                            ${mod_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${status}=                                                                                Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                        ${status}==True
            Close Device Logic Module
        END
    END
    
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
        
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Scroll Element Into View                                                                  locator=${logic_name_xpath}
        Sleep    2s
        Click Element                                                                             locator=${logic_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                            ${logic_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                            ${logic_name_xpath}    CTRL+SHIFT+B        ENTER
        END
    END
    
    Add Module or Logic				                                                              Serial I/O
    Verify Module or Logic				                                                          Serial I/O
    #Add Logic using Double Click                                                                  Serial I/O        Serial I/O

    Add Devices                                                                                   @{DEVICE_NAMES}
    
    FOR                                                                                           ${device_name}        IN        @{DEVICE_SLOTS}
        ${stat}=                                                                                  Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       ${device_name}
        IF   ${stat}==True
            Click Element                                                                         ${device_name}
        END
    END
    FOR                                                                                           ${device_name}        IN        @{DEVICE_NAMES_1}
        ${dev_name_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${device_name}

        Scroll Element Into View                                                                  ${dev_name_xpath}
        Sleep    2s
        Click Element                                                                             ${dev_name_xpath}
        Sleep    2s
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                            ${dev_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                            ${dev_name_xpath}    CTRL+SHIFT+B        ENTER
        END
    END
  
    #Step 3 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Digital Join in the Logic/Module/Device Symbol

    Disable No Driving Source for Multiple Signals                                                HZ2-KPCN Button/LED Functions        I1L1
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Disable No Driving Source for Multiple Signals                                                Interlock                            I1L1
    Disable No Driving Source for Multiple Signals                                                Animator v1.1 (cm)                   I1L1
    compile the project without any Warnings
    
    #Step 4 -Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Digital Join in the Logic/Module/Device Symbol

    Disable No Driving Source For Multiple Signals Using Keyboard Shortcut                        HZ2-KPCN Button/LED Functions        I1L9
    Disable No Driving Source For Multiple Signals Using Keyboard Shortcut                        Analog Ramp                          I1L1
    compile the project without any Warnings
      
    #Step 5 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Analog Join in the Logic/Module/Device Symbol
    Disable No Driving Source for Multiple Signals                                                TSW-1070                             I2L1    Analog
    Disable No Driving Source for Multiple Signals                                                Analog Compare                       I1L1
    compile the project without any Warnings
    
    #Step 6 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Analog Join in the Logic/Module/Device Symbol
    Disable No Driving Source For Multiple Signals Using Keyboard Shortcut                        TSW-1070                             I2L5    Analog
    compile the project without any Warnings
    
    #Step 7 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Serial Join in the Logic/Module/Device Symbol
    Disable No Driving Source for Multiple Signals                                                TSW-1070                             I3L1     Serial
    compile the project without any Warnings
    
    #Step 8 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Serial Join in the Logic/Module/Device Symbol
    Disable No Driving Source For Multiple Signals Using Keyboard Shortcut                        TSW-1070                             I3L5    Serial
    compile the project without any Warnings
    
    #Step 9 - Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Digital Join in the Logic/Module/Device Symbol
    Enable No Driving Source for Multiple Signals                                                 HZ2-KPCN Button/LED Functions        I1L1
    Enable No Driving Source for Multiple Signals                                                 Interlock                            I1L1
    Enable No Driving Source for Multiple Signals                                                 Animator v1.1 (cm)                   I1L1
    compile the project with Errors
    

    #Step 10 - Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Digital Join in the Logic/Module/Device Symbol, 
    Enable No Driving Source for Multiple Signals Using Keyboard Shortcut                         HZ2-KPCN Button/LED Functions        I1L9
    Enable No Driving Source for Multiple Signals Using Keyboard Shortcut                         Analog Ramp                          I1L1
    compile the project with Errors
    
    #Step 11 -  Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Analog Join in the Logic/Module/Device Symbol, 
    Enable No Driving Source for Multiple Signals                                                 TSW-1070                             I2L1    Analog
    Enable No Driving Source for Multiple Signals                                                 Analog Compare                       I1L1
    compile the project with Errors

    #Step 12 -  Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Analog Join in the Logic/Module/Device Symbol
    Enable No Driving Source for Multiple Signals Using Keyboard Shortcut                         TSW-1070                             I2L5    Analog
    compile the project with Errors
    
    #Step 13 - Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Serial Join in the Logic/Module/Device Symbol
    Enable No Driving Source for Multiple Signals                                                 TSW-1070                            I3L1     Serial
    compile the project with Errors
    
    #Step 14 - Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Serial Join in the Logic/Module/Device Symbol
    Enable No Driving Source for Multiple Signals Using Keyboard Shortcut                         TSW-1070                            I3L5    Serial
    
    #Step 15 - Check dirty state after Disable or Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}   
    
    #Step 16 - Check for prompt for save when try to close after Disable or Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings.
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution] 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[save_changes][save_changes_title_text]        timeout=10s
    Click Element                                                                                 ${CCIDE_Locators}[save_changes][cancel_solution] 
    Sleep                                                                                         5s
    
    compile the project with Errors
    
    # Step 17 - Repeat above operations on all symbols
    Disable No Driving Source for Multiple Signals                                                Toggle                       I1L1
    compile the project without any Warnings
    Enable No Driving Source for Multiple Signals                                                 Toggle                       I1L1
    
    #Check EULA File Exists in the system
    Check EULA File Exists                                                                       

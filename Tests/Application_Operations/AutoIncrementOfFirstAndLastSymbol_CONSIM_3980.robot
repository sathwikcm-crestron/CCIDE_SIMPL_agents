*** Settings ***
Resource                                                                                         Resources/Keywords/DeleteSignalGlobally.robot


*** Variables ***

@{LOGIC_LIST}                                                                                    Interlock 
...                                                                                              Serial I/O
...                                                                                              Analog Ramp

&{SIGNAL_TYPE_1}                                                                                 name=Interlock                 signal_side=I1L1     signal_name=d1_test1     signal_type=Digital
&{SIGNAL_TYPE_2}                                                                                 name=Serial I/O                signal_side=I1L2     signal_name=d1_test1     signal_type=Serial
&{SIGNAL_TYPE_3}                                                                                 name=Analog Ramp               signal_side=I1L1     signal_name=d1_test1     signal_type=Digital

@{SIGNAL_INPUT_LIST}                                                                             &{SIGNAL_TYPE_1}
...                                                                                              &{SIGNAL_TYPE_2}
...                                                                                              &{SIGNAL_TYPE_3}

@{MODULE_NAMES}                                                                                  Animator v1.1 (cm)

&{LOGIC_SIGNAL_SIDE_MAP}                                                                         Interlock=I1L2    Serial I/O=I1L3    Analog Ramp=I1L2

&{DEVICE_INPUT_SIGNAL_1}                                                                         signal_type=Digital    signal_side=I1L1    signal_name=d1_test1
&{DEVICE_INPUT_SIGNAL_2}                                                                         signal_type=Analog     signal_side=I2L1    signal_name=a1_test1
&{DEVICE_INPUT_SIGNAL_3}                                                                         signal_type=Serial     signal_side=I3L1    signal_name=s1_test1

@{DEVICE_INPUT_LIST}                                                                             &{DEVICE_INPUT_SIGNAL_1}
...                                                                                              &{DEVICE_INPUT_SIGNAL_2}
...                                                                                              &{DEVICE_INPUT_SIGNAL_3}

${LONG_NAME}                                                                                     s1_abcdeakinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345_1 
${LONG_NAME_INC_FIRST}                                                                           s2_abcdeakinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345_1 
${LONG_NAME_DEC_FIRST}                                                                           s0_abcdeakinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345_1 
${LONG_NAME_INC_LAST}                                                                            s1_abcdeakinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345_2 
${LONG_NAME_DEC_LAST}                                                                            s1_abcdeakinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345_0 
${NUMBERS}                                                                                       s1_2_3_4_5

${CONTROL_SYSTEM}                                                                                MC4
${SOLUTION_NAME}                                                                                 CONSIM_3980
${PROJECT_NAME}                                                                                  CONSIM_3980

*** Test Cases ***

Auto Increment of First and Last Symbol

    [Tags]                                                                                        regression    application_operation    vm1    run3    tag1


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system Mc4 in Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME} 
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution

    
    #Step 2 - Add logics like Interlock, Serial IO, RAMP, devices like TSW-1070, Module like Animator.
    Add Device                                                                                    TSW-1070        1

    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    
    Add Modules                                                                                   @{MODULE_NAMES}

    #Step 3 - Give valid name for input/output/parameter Eg.d5_test5 for digital , a5_test5 for analog1, s5_test5 for serial in logic/device/modules
    FOR    ${sig}    IN            @{SIGNAL_INPUT_LIST}
        ${name}=    Set Variable                                                                 ${sig['name']}
        ${signal_side}=   Set Variable                                                           ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                           ${sig['signal_name']}
        ${signal_type}=   Set Variable                                                           ${sig['signal_type']}
        
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${name}

        Scroll Element Into View                                                                  locator=xpath:${logic_name_xpath}
        Double Click Element                                                                      locator=xpath:${logic_name_xpath}

        Add Signal Name to Logic                                                                  logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}                 
        Sleep                                                                                     1s
        ${status}=                                                                                Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                        ${status}==True
            Close Device Logic Module
        END
    END

    Scroll Element Into View                                                                      locator=xpath:${CCIDE_Locators}[devices][tsw1070device]
    Double Click Element                                                                          locator=xpath:${CCIDE_Locators}[devices][tsw1070device]  
    
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        ${signal_type}=    Set Variable                                                           ${device['signal_type']}

        ${signal_side}=   Set Variable                                                            ${device['signal_side']}

        ${signal_name}=   Set Variable                                                            ${device['signal_name']}
        
        Add Signal Name to Device                                                                 signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                ${NONE}    ENTER
        Sleep                                                                                     1s
    END
    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END
    #Step 4 - Check auto increment first for multiple signals with edit menu option or shortcut f4.
   #Step 4 - Check auto increment first for multiple signals with edit menu option or shortcut f4.
    FOR    ${sig}    IN            @{LOGIC_LIST}

        ${signal_side}=   Set Variable                                                           ${LOGIC_SIGNAL_SIDE_MAP}[${sig}]
        Auto Increment or Decrement First or Last Digit using Menu Bar                           ${sig}        ${signal_side}        inc_last        d1_test2
    END
      
    
    #Step 5 - Check auto increment last for multiple signals with edit menu option or shortcut shift +f4.
    FOR    ${sig}    IN            @{LOGIC_LIST}

        ${signal_side}=   Set Variable                                                           ${LOGIC_SIGNAL_SIDE_MAP}[${sig}]
        Auto Increment or Decrement First or Last Digit using Menu Bar                           ${sig}        ${signal_side}        inc_first        d2_test1
    END
    
    #Step 6 - Check auto decrement first for multiple signals with edit menu option or shortcut f11.
    FOR    ${sig}    IN            @{LOGIC_LIST}

        ${signal_side}=   Set Variable                                                           ${LOGIC_SIGNAL_SIDE_MAP}[${sig}]
        Auto Increment or Decrement First or Last Digit using Menu Bar                           ${sig}        ${signal_side}        dec_last        d1_test0
    END
        
    #Step 7 - Check auto decrement last for multiple signals with edit menu option or shortcut shift +f11.
    FOR    ${sig}    IN            @{LOGIC_LIST}

        ${signal_side}=   Set Variable                                                           ${LOGIC_SIGNAL_SIDE_MAP}[${sig}]
        Auto Increment or Decrement First or Last Digit using Menu Bar                           ${sig}        ${signal_side}        dec_first        d0_test1
    END
 
    #Step 8 - Check first increment /decrement with 250 char long name with _
    Scroll Element Into View                                                                      locator=xpath:${CCIDE_Locators}[modules][Animator]
    Double Click Element                                                                          locator=xpath:${CCIDE_Locators}[modules][Animator]
    Add Signal Name to Logic                                                                      logic_name=Animator    signal_side=I1L1    signal_name=${LONG_NAME}                 
    Sleep                                                                                         1s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    Auto Increment or Decrement First or Last Digit using Menu Bar                                Animator        I1L2        inc_first        ${LONG_NAME_INC_FIRST}
    Auto Increment or Decrement First or Last Digit using Menu Bar                                Animator        I1L2        dec_first        ${LONG_NAME_DEC_FIRST}
    
    #Step 9 - Check last increment /decrement with 250 char long name with _
    Auto Increment or Decrement First or Last Digit using Menu Bar                                Animator        I1L2        inc_last       ${LONG_NAME_INC_LAST}
    Auto Increment or Decrement First or Last Digit using Menu Bar                                Animator        I1L2        dec_last       ${LONG_NAME_DEC_LAST}
    
    #Step 10 - Check for decrement, it is not going below 0
    Scroll Element Into View                                                                      locator=xpath:${CCIDE_Locators}[modules][Animator]
    Double Click Element                                                                          locator=xpath:${CCIDE_Locators}[modules][Animator]
    Add Signal Name to Logic                                                                      logic_name=Animator    signal_side=I1L3    signal_name=${LONG_NAME_DEC_LAST}                 
    Sleep                                                                                         1s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    Auto Increment or Decrement First or Last Digit using Menu Bar                                Animator        I1L2        dec_last       ${LONG_NAME_DEC_LAST}
    
    #Step 11 - check with signal name having 10 different numbers in signal/parameter name separated with _ , increment or decrement should happen to first and 
    # last number only, other number should not change.
    Scroll Element Into View                                                                      locator=xpath:${CCIDE_Locators}[devices][tsw1070device]
    Double Click Element                                                                          locator=xpath:${CCIDE_Locators}[devices][tsw1070device]  
    Add Signal Name to Logic                                                                      logic_name=TSW-1070    signal_side=I1L3    signal_name=${NUMBERS}                 
    
    Auto Increment or Decrement First or Last Digit using Menu Bar                                TSW-1070        I1L4        inc_first        s2_2_3_4_5
    Auto Increment or Decrement First or Last Digit using Menu Bar                                TSW-1070        I1L4        dec_first        s0_2_3_4_5
    Auto Increment or Decrement First or Last Digit using Menu Bar                                TSW-1070        I1L4        inc_last         s1_2_3_4_6
    Auto Increment or Decrement First or Last Digit using Menu Bar                                TSW-1070        I1L4        dec_last         s1_2_3_4_4
    
    #Step 12 - Check after closing and opening construct signal/parameter names for logic/device/modules are not changing.
    Click On Save in ToolBar Menu
    Sleep                                                                                         1s 
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         3s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    Sleep                                                                                         1s
    Wait Until Page Contains Element                                                              id=OpenExistingSolution    timeout=10s
    Click Element                                                                                 xpath://div[contains(@id,'${SOLUTION_NAME}')]
    Sleep                                                                                         1s
    Wait For SIMPL Program Title                                                                  timeout=10s

    #Check EULA File Exists in the system
    Check EULA File Exists

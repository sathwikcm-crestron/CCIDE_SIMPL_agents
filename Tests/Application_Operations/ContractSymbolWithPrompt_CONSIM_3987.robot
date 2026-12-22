*** Settings ***
Resource                                                                                         Resources/Keywords/DeleteSignalGlobally.robot



*** Variables ***

@{LOGIC_LIST}                                                                                    Interlock 
...                                                                                              Serial I/O
...                                                                                              Logic Wave Delay
...                                                                                              Analog Buffer

${CONTROL_SYSTEM}                                                                                CP4
${SOLUTION_NAME}                                                                                 CONSIM_3987
${PROJECT_NAME}                                                                                  CONSIM_3987

*** Test Cases ***

Contract Symbol With Prompt Validation

    [Tags]                                                                                     regression    application_operation    vm1    run3    tag1


    [Teardown]                                                                                 Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a simple program in Construct with CP4

    Custom Create SIMPLE Solution                                                               sol_name=${SOLUTION_NAME}
    ...                                                                                         proj_name=${PROJECT_NAME} 
    ...                                                                                         content_type=${CONTROL_SYSTEM}
    ...                                                                                         programming_type=Audio_Distribution

    
    #Step 2 - Add Symbol Fusion Analogs , String IO, Wdelay, interlock and Serials with double click or drag and drop , expand symbol to its maximum limit.
    Add Device                                                                                  Fusion Room        1

    Add Logic using Double Click                                                                @{LOGIC_LIST}
    

    #Step 3 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals in input/output/parameter after a prompt when user keys in Alt-Shift-/Option-Shift- from 
    # input.
    Insert Multiple Signal Fields Using Keyboard Shortcut                                       Fusion Analogs        I2L34        500
    Remove Multiple Signals Using Keyboard Shortcut                                             Fusion Analogs        I2L34        500

    Insert Multiple Signal Fields Using Keyboard Shortcut                                       Interlock             I1L3        300
    Remove Multiple Signals Using Keyboard Shortcut                                             Interlock             I1L3        300

    #Step 4 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals in input/output/parameter after a prompt when user does right click and chooses Remove 
    # Multiple Signal/Parameter Fields from context menu from input.
    
    Insert Multiple Signal Fields                                                               Serial I/O            I1L3        450
    # Remove Multiple Signal Fields                                                               Serial I/O            I1L3        450

    Insert Multiple Signal Fields                                                               Logic Wave Delay      I1L1        450
    Remove Multiple Signal Fields                                                               Logic Wave Delay      I1L1        450
        
    #Step 5 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals in input/output/parameter after a prompt when user keys in Alt-Shift-/Option-Shift- from 
    # output.

    Insert Multiple Signal Fields Using Keyboard Shortcut                                       Fusion Analogs        O2L34        700
    Remove Multiple Signals Using Keyboard Shortcut                                             Fusion Analogs        O2L34        700

    Insert Multiple Signal Fields Using Keyboard Shortcut                                       Interlock             O1L1        700
    Remove Multiple Signals Using Keyboard Shortcut                                             Interlock             O1L1        700

    Insert Multiple Signal Fields Using Keyboard Shortcut                                       Logic Wave Delay      O1L1        700
    Remove Multiple Signals Using Keyboard Shortcut                                             Logic Wave Delay      O1L1        700
    
    #Step 6 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals in input/output/parameter after a prompt when user does right click and chooses Remove 
    # Multiple Signal/Parameter Fields from context menu from output.
    
    Insert Multiple Signal Fields                                                               Fusion Digitals       O1L35       250
    Remove Multiple Signal Fields                                                               Fusion Digitals       O1L35       250
    
    Insert Multiple Signal Fields                                                               Interlock             O1L1        250
    Remove Multiple Signal Fields                                                               Interlock             O1L1        250
    
    Insert Multiple Signal Fields                                                               Logic Wave Delay      O1L1        250
    Remove Multiple Signal Fields                                                               Logic Wave Delay      O1L1        250
        
    #Step 7 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals in input/output/parameter after a prompt when user keys in Alt-Shift-/Option-Shift- from 
    # parameter.
    
    Insert Multiple Parameter Fields Using Keyboard Shortcut                                    Fusion Analogs        param        10
    Remove Multiple Parameter Fields Using Keyboard Shortcut                                    Fusion Analogs        param        10

    Insert Multiple Parameter Fields Using Keyboard Shortcut                                    Logic Wave Delay      P1           10
    Remove Multiple Parameter Fields Using Keyboard Shortcut                                    Logic Wave Delay      P1           10
    
    #Step 8 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals in input/output/parameter after a prompt when user does right click and chooses Remove 
    # Multiple Signal/Parameter Fields from context menu from parameter.
    
    Insert Multiple Parameter Fields                                                            Fusion Digitals         param        12
    Remove Multiple Parameter Fields                                                            Fusion Digitals         param        12
    
    Insert Multiple Parameter Fields                                                            Logic Wave Delay        P1           12
    Remove Multiple Parameter Fields                                                            Logic Wave Delay        P1           12
    
    
    #Step 9 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals to the limit when signal value for Contraction is more than the limit.
    ${logic_name_xpath}                                                                         Custom Dynamically Change the XPath
    ...                                                                                         ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                         replacing_value={name}
    ...                                                                                         new_value=Interlock

    Scroll Element Into View                                                                    ${logic_name_xpath}
    Double Click Element                                                                        ${logic_name_xpath}
    
    Sleep                                                                                       3s
    Select Signal On A Logic                                                                    Interlock        I1L3
    Open Context Menu                                                                           ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]          timeout=10s
    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_field]
    Sleep                                                                                       3s
    Check Multiple Selction Tab                                                                 1000
    Sleep                                                                                       5s
    Wait Until Element Is Visible                                                               xpath:${CCIDE_Locators}[signals][notification_content]
    ...                                                                                         timeout=10s
    Click Element                                                                               xpath:${CCIDE_Locators}[signals][cancel_popup]
    Close Device Logic Module
    Sleep                                                                                       3s
    
    #Insert Multiple Signal Fields                                                               Interlock             I1L3        2
    
    Scroll Element Into View                                                                    ${logic_name_xpath}
    Double Click Element                                                                        ${logic_name_xpath}
    
    Sleep                                                                                       3s
    Select Signal On A Logic                                                                    Interlock        I1L3
    Open Context Menu                                                                           ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]          timeout=10s
    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]
    Sleep                                                                                       3s
    Check Multiple Selction Tab                                                                 1000
    Sleep                                                                                       30s
    ${after_count}=                                                                             SeleniumLibrary.Get Value    id=symbolListCurrentId
    Should Be Equal As Integers                                                                 ${after_count}        1
    Close Device Logic Module
    Sleep                                                                                       3s

    #Step 10 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals when signal value for Contraction is on the limit.
    Insert Multiple Signal Fields                                                               Interlock             I1L3        100
    
    Scroll Element Into View                                                                    ${logic_name_xpath}
    Double Click Element                                                                        ${logic_name_xpath}
    
    Sleep                                                                                       3s
    Select Signal On A Logic                                                                    Interlock        I1L3
    Open Context Menu                                                                           ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]          timeout=10s
    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]
    Sleep                                                                                       3s
    Check Multiple Selction Tab                                                                 150
    Sleep                                                                                       3s
    ${after_count}=                                                                             SeleniumLibrary.Get Value    id=symbolListCurrentId
    Should Be Equal As Integers                                                                 ${after_count}        1
    Close Device Logic Module
    Sleep                                                                                       3s
    
    #Step 11 - Fusion Analogs , String IO, Wdelay, interlock Contracts signals when signal value for Contraction is less than the limit.
    Insert Multiple Signal Fields                                                               Fusion Digitals       O1L35       5

    ${logic_name_xpath}                                                                         Custom Dynamically Change the XPath
    ...                                                                                         ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                         replacing_value={name}
    ...                                                                                         new_value=Fusion Digitals

    Scroll Element Into View                                                                    ${logic_name_xpath}
    Double Click Element                                                                        ${logic_name_xpath}
    Sleep                                                                                       2s
    Select Signal On A Logic                                                                    Fusion Digitals        O1L35
    Open Context Menu                                                                           ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]          timeout=10s
    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]
    Sleep                                                                                       3s
    Check Negative Value in Multiple Selction Tab                                               -50
    Sleep                                                                                       2s
    ${after_count}=                                                                             SeleniumLibrary.Get Value    id=symbolListCurrentId
    Should Be Equal As Integers                                                                 ${after_count}        6
    Close Device Logic Module
    Sleep                                                                                       3s

    #Step 12 - Fusion Analogs , String IO, Wdelay, interlock does not Contract signals when signal value for Contraction is zero.
    
    ${logic_name_xpath}                                                                         Custom Dynamically Change the XPath
    ...                                                                                         ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                         replacing_value={name}
    ...                                                                                         new_value=Analog Buffer

    Scroll Element Into View                                                                    ${logic_name_xpath}
    Double Click Element                                                                        ${logic_name_xpath}

    Sleep                                                                                       5s
    
    Select Signal On A Logic                                                                    Analog Buffer        I1L2
    
    Open Context Menu                                                                           ${CCIDE_Locators}[signals][signal_selcted]

    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s

    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field_disabled]          timeout=10s
    
    Close Device Logic Module
    Sleep                                                                                       3s
    
    #Step 13 - Fusion Analogs , String IO, Wdelay, interlock does not Contract signals when signal value for Contraction is -4000.
    
    Insert Multiple Signal Fields                                                               Interlock      I1L3        50
    
    ${logic_name_xpath}                                                                         Custom Dynamically Change the XPath
    ...                                                                                         ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                         replacing_value={name}
    ...                                                                                         new_value=Interlock

    Scroll Element Into View                                                                    ${logic_name_xpath}
    Double Click Element                                                                        ${logic_name_xpath}
    Sleep                                                                                       3s
    Select Signal On A Logic                                                                    Interlock        I1L3
    Open Context Menu                                                                           ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]          timeout=10s
    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][remove_multiple_signal_parameter_field]
    Sleep                                                                                       3s
    Check Multiple Selction Tab                                                                 4000
    Sleep                                                                                       10s
    ${after_count}=                                                                             SeleniumLibrary.Get Value    id=symbolListCurrentId
    Should Be Equal As Integers                                                                 ${after_count}        1
    Close Device Logic Module
    Sleep                                                                                       3s

    #Check EULA File Exists in the system
    Check EULA File Exists

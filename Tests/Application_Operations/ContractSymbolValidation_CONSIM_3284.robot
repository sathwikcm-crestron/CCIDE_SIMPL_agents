*** Settings ***
Resource                                                                                         Resources/Keywords/DeleteSignalGlobally.robot



*** Variables ***

@{LOGIC_LIST}                                                                                    Memory Interlock 
...                                                                                              Analog Initialize
...                                                                                              Multiple Discrete Serial Send
...                                                                                              Signal Debugger with Label

&{SIGNAL_TYPE_1}                                                                                 name=Memory                 signal_side=I1L2     signal_name=ONE      signal_type=Digital 
&{SIGNAL_TYPE_2}                                                                                 name=Analog                 signal_side=O1L1     signal_name=TWO      signal_type=Analog
&{SIGNAL_TYPE_3}                                                                                 name=Multiple Discrete      signal_side=O1L1     signal_name=THREE    signal_type=Serial
&{SIGNAL_TYPE_4}                                                                                 name=Signal Debugger        signal_side=I1L1     signal_name=ONEEE    signal_type=Digital

@{SIGNAL_TYPE_LIST}                                                                              &{SIGNAL_TYPE_1}
...                                                                                              &{SIGNAL_TYPE_2}
...                                                                                              &{SIGNAL_TYPE_3}

&{DEVICE_INPUT_SIGNAL_1}                                                                         signal_type=Digital    signal_side=O1L1    signal_name=ONE
&{DEVICE_INPUT_SIGNAL_2}                                                                         signal_type=Digital    signal_side=O1L3    signal_name=ONEEE
&{DEVICE_INPUT_SIGNAL_3}                                                                         signal_type=Analog     signal_side=I2L1     signal_name=TWO
&{DEVICE_INPUT_SIGNAL_4}                                                                         signal_type=Serial     signal_side=I3L2     signal_name=THREE

@{DEVICE_INPUT_LIST}                                                                             &{DEVICE_INPUT_SIGNAL_1}
...                                                                                              &{DEVICE_INPUT_SIGNAL_2}    
...                                                                                              &{DEVICE_INPUT_SIGNAL_3}
...                                                                                              &{DEVICE_INPUT_SIGNAL_4}

${CONTROL_SYSTEM}                                                                                MC4
${SOLUTION_NAME}                                                                                 CONSIM_3284
${PROJECT_NAME}                                                                                  CONSIM_3284


*** Test Cases ***

Contract Symbol Validation

    [Tags]                                                                                     regression    application_operation    vm2    run1    tag6


    [Teardown]                                                                                 Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system MC4

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME} 
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution

    
    #Step 2 - Add Interlock, Analog Init, Discrete Serial send, XSIG
    #FOR                                                                                         ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                 @{LOGIC_LIST}
    #END


    #Step 3 - Check with right click menu Insert paramter /signal field for digital signal for interlock symbol
    
    Insert Signal Field                                                                          Memory Interlock        I1L2

    #Step 4 - Check with right click menu Insert paramter /signal field for analog signal for analog init symbol

    Insert Signal Field                                                                          Analog Initialize        O1L1
    
    #Step 5 - Check with right click menu Insert paramter /signal field for serial signal for multiple discrete serial send symbol

    Insert Signal Field                                                                          Multiple Discrete Serial Send        O1L1
    
    #Step 6 - Check with right click menu Insert paramter /signal field for ambigious signal for intersystem communication

    Insert Signal Field                                                                          Signal Debugger with Label        I1L1
    
    #Step 7 - check with alt - for removing digital signal for interlock symbol
    
    Remove Signal Field                                                                          Memory Interlock        I1L2

    #Step 8 - check with alt - for removing analog signal from logic
    
    Remove Signal Field                                                                          Analog Initialize         O1L1

    #Step 9 - check with alt - for removing serial signal from logic
    
    Remove Signal Field                                                                          Multiple Discrete        O1L1

    #Step 10 - check with alt - for removing ambigious signal from logic
    
    Remove Signal Field                                                                          Signal Debugger with Label        I1L1
   
    #Step 11 - Add device TSW-1070 and make necessary routing for all logics with TSW-1070
    Add Device                                                                                   TSW-1070        1

    Scroll Element Into View                                                                     ${CCIDE_Locators}[devices][tsw1070device]

    Double Click Element                                                                         ${CCIDE_Locators}[devices][tsw1070device]  
     
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        ${signal_type}=    Set Variable                                                          ${device['signal_type']}

        ${signal_side}=   Set Variable                                                           ${device['signal_side']}

        ${signal_name}=   Set Variable                                                           ${device['signal_name']}
        
        Add Signal Name to Device                                                                signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                               ${NONE}    ENTER  
    END
    
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    Sleep                                                                                        5s

    FOR    ${sig}    IN            @{SIGNAL_TYPE_LIST}
        ${stat}=                                                                                 Run Keyword And Return Status
        ...                                                                                      Element Should Be Visible
        ...                                                                                      ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        IF   ${stat}==True
            Click Element                                                                        ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        END
        
        ${name}=    Set Variable                                                                 ${sig['name']}
        ${signal_side}=   Set Variable                                                           ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                           ${sig['signal_name']}
        ${signal_type}=   Set Variable                                                           ${sig['signal_type']}
        
        Scroll Project Explorer Container

        Scroll Element Into View                                                                 //div[contains(@id, "${name}")]

        Double Click Element                                                                     //div[contains(@id, "${name}")]

        Sleep                                                                                    5s
    
        Add Signal Name to Logic                                                                 logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}         
        
        Sleep                                                                                    5s
        
        ${color}                                                                                 Get Color Of the Text           type=${signal_type}
        Sleep                                                                                    5s
        Should Be Equal As Strings                                                               ${color}     rgba(0, 0, 0, 1) 
        
        Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        Sleep                                                                                    3s
    END
    
    #Step 12 - Check with right click menu remove routed signal for digital join

    Remove Signal Field from Device                                                               TSW-1070        O1L1        Digital
    
    #Step 13 - Check with right click menu remove routed signal for analog join
    #Step 14 - Signal should be deleted after prompt
    
    Remove Signal Field from Device                                                               TSW-1070        I2L1        Analog

    #Step 15 - Check with right click menu remove routed signal for serial join
    
    Remove Signal Field from Device                                                               TSW-1070        I3L2        Serial        

    #Step 16 - Check with right click menu remove routed signal for ambigious join, signal should be deleted after prompt
    
    Remove Signal Field from Device                                                               TSW-1070        O1L3        Digital
    
    #Step 17 - Check symbol get dirty after contraction
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}
    #Step 18 - Try to contract symbol/ device further when only 1 signal is there
    
    Scroll Project Explorer Container
    Scroll Element Into View                                                                      ${CCIDE_Locators}[logics][analog_initilize]

    Double Click Element                                                                          ${CCIDE_Locators}[logics][analog_initilize] 

    Select Signal On A Logic                                                                      Analog Initialize        I1L1
    
    Open Context Menu                                                                             ${CCIDE_Locators}[signals][signal_selcted]

    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[signals][right_click][remove_signal_parameter_field_disabled]        timeout=10s

    Log                                                                                           Remove Signal Field is Disable        console=yes

    Click Element                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    #Check EULA File Exists in the system
    Check EULA File Exists

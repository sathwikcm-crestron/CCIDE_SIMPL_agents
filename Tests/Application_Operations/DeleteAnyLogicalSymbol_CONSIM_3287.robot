*** Settings ***
Resource                                                                                         Resources/Keywords/DeleteSignalGlobally.robot





*** Variables ***

@{LOGIC_LIST}                                                                                    Toggle 
...                                                                                              JK Flip Flop
...                                                                                              Analog Initialize
...                                                                                              Analog Preset
...                                                                                              Multiple Serial Send
...                                                                                              Serial Substring
...                                                                                              Analog Buffer
...                                                                                              Signal Debugger with Label

&{DEVICE_INPUT_SIGNAL_1}                                                                          signal_type=Digital    signal_side=O1L2    signal_name=ONEEE
&{DEVICE_INPUT_SIGNAL_2}                                                                          signal_type=Analog     signal_side=I2L2    signal_name=TWOOO
&{DEVICE_INPUT_SIGNAL_3}                                                                          signal_type=Serial     signal_side=I3L3    signal_name=ThREEEE

@{DEVICE_INPUT_LIST}                                                                              &{DEVICE_INPUT_SIGNAL_1}
...                                                                                               &{DEVICE_INPUT_SIGNAL_2}
...                                                                                               &{DEVICE_INPUT_SIGNAL_3}

@{LOGIC_LIST2}                                                                                   Toggle 
...                                                                                              Serial I/O
...                                                                                              Analog Ramp

&{LOGIC_TYPE_1}                                                                                  name=Toggle         signal_side=I1L1    signal_name=ONEEE        signal_type=Digital 
&{LOGIC_TYPE_2}                                                                                  name=Serial I/O     signal_side=I1L2    signal_name=ONEEE        signal_type=Digital
&{LOGIC_TYPE_3}                                                                                  name=Serial I/O     signal_side=O1L1    signal_name=ThREEEE      signal_type=Serial
&{LOGIC_TYPE_4}                                                                                  name=Analog Ramp    signal_side=I1L2    signal_name=ONEEE        signal_type=Digital
&{LOGIC_TYPE_5}                                                                                  name=Analog Ramp    signal_side=O1L1    signal_name=TWOOO        signal_type=Analog

@{LOGIC_TYPE_LIST}                                                                               &{LOGIC_TYPE_1}
...                                                                                              &{LOGIC_TYPE_2}
...                                                                                              &{LOGIC_TYPE_3}
...                                                                                              &{LOGIC_TYPE_4}
...                                                                                              &{LOGIC_TYPE_5}                    

${CONTROL_SYSTEM}                                                                                MC4
${SOLUTION_NAME}                                                                                 CONSIM_3287
${PROJECT_NAME}                                                                                  CONSIM_3287

*** Test Cases ***

Delete Any Logical Symbol

    [Tags]                                                                                       regression    application_operation    vm2    run2    tag1


    [Teardown]                                                                                   Close All Browsers

    Launch CCIDE Application

    #Step 1 - CCreate a new solution with SIMPL project, with MC4 Control system

    Custom Create SIMPLE Solution                                                                sol_name=${SOLUTION_NAME}
    ...                                                                                          proj_name=${PROJECT_NAME}
    ...                                                                                          content_type=${CONTROL_SYSTEM}
    ...                                                                                          programming_type=Audio_Distribution


    
    #Step 2 - Add following symbols, TOGGLE, JK, INIT, PRESET, SEND, STRINGIO, ABUFFER, XSIG
    #FOR                                                                                          ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                 @{LOGIC_LIST}
    #END


    #Step 3 - Check deleting logic symbol with delete key from programming editor.
    
    Click Element                                                                                //div[contains(@id, "Toggle")]

    SeleniumLibrary.Press Keys                                                                   //div[contains(@id, "Toggle")]     DELETE
    
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]          timeout=10s

    Click Element                                                                                ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    ${toggle_deleted}=                                                                           Run Keyword And Return Status
    ...                                                                                          Wait Until Element Is Not Visible
    ...                                                                                          //div[contains(@id, "Toggle")]
    ...                                                                                          timeout=5s
    IF                                                                                           ${toggle_deleted}==False
        Log Screenshot and Fail                                                                  message=Product bug: Toggle logic is still visible after delete confirmation.
    END
    
    #Step 4 - Delete logic symbol with right click menu from programming editor
    
    delete Logic Symbol                                                                          JK Flip Flop

    #Step 5 - Delete logic symbol from folder with right click menu
   
    delete Logic Symbol                                                                          Analog Initialize

    #Step 6 - Delete logic symbol from folder with delete key

    Click Element                                                                                //div[contains(@id, "Analog Preset")]

    SeleniumLibrary.Press Keys                                                                   //div[contains(@id, "Analog Preset")]     DELETE
    
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]          timeout=5s

    Click Element                                                                                ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    ${analog_preset_deleted}=                                                                    Run Keyword And Return Status
    ...                                                                                          Wait Until Element Is Not Visible
    ...                                                                                          //div[contains(@id, "Analog Preset")]
    ...                                                                                          timeout=5s
    IF                                                                                           ${analog_preset_deleted}==False
        Log Screenshot and Fail                                                                  message=Product bug: Analog Preset logic is still visible after delete confirmation.
    END
    
    Sleep                                                                                        3s
    #Step 7 - Delete logic symbol with right click menu from symbol detail view
    
    Click Element                                                                                //div[contains(@id, "Multiple Serial")]

    delete Logic Symbol                                                                          Multiple Serial

    #Step 8 - Repeat step with all symbols
   
    delete Logic Symbol                                                                          Serial Substring
    delete Logic Symbol                                                                          Analog Buffer
    delete Logic Symbol                                                                          Signal Debugger with Label
    
    #Step 9 - Add logic, toggle, serial io and analog ramp. Add device TSW-1070, Make routing with all 3 logics with at least one signal of TSW-1070
    Add Device                                                                                   TSW-1070        1
    
    Scroll Element Into View                                                                     ${CCIDE_Locators}[devices][tsw1070device]

    Double Click Element                                                                         ${CCIDE_Locators}[devices][tsw1070device]  
     
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        ${signal_type}=    Set Variable                                                           ${device['signal_type']}

        ${signal_side}=   Set Variable                                                           ${device['signal_side']}

        ${signal_name}=   Set Variable                                                           ${device['signal_name']}
        
        Add Signal Name to Device                                                                signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                                ${NONE}    ENTER  
    END

    Close Device Logic Module
    
    Sleep                                                                                        5s

    Add Logic using Double Click                                                                 @{LOGIC_LIST2}
    
    FOR    ${sig}    IN            @{LOGIC_TYPE_LIST}

        ${name}=    Set Variable                                                                 ${sig['name']}
        ${signal_side}=   Set Variable                                                           ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                           ${sig['signal_name']}
        ${signal_type}=   Set Variable                                                           ${sig['signal_type']}
        
        Scroll Project Explorer Container

        Scroll Element Into View                                                                 //div[contains(@id, "${name}")]

        Double Click Element                                                                     //div[contains(@id, "${name}")]

        Sleep                                                                                     5s
    
        Add Signal Name to Logic                                                                  logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}         
        
        Click Element                                                                              ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

        Sleep                                                                                     5s
        
        ${color}                                                                                  Get Color Of the Text           type=${signal_type}
        #Should Be Equal As Strings                                                                ${color}     rgba(54, 59, 64, 0.98)
        Should Be Equal As Strings                                                                ${color}     rgba(0, 0, 0, 1) 

        Close Device Logic Module
        
        Sleep                                                                                     5s
    END
    
    #Step 10 - Delete Toggle, Serial IO and Analog Ramp.
    
    delete Logic Symbol                                                                          Toggle
    delete Logic Symbol                                                                          Serial I/O
    delete Logic Symbol                                                                          Analog Ramp
    
    Scroll Element Into View                                                                     ${CCIDE_Locators}[devices][tsw1070device]

    Double Click Element                                                                         ${CCIDE_Locators}[devices][tsw1070device]

    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        ${signal_type}=    Set Variable                                                           ${device['signal_type']}

        ${signal_side}=   Set Variable                                                           ${device['signal_side']}
        
        Select Signal Field on a Logic or a Device                                               TSW-1070        ${signal_side}        ${signal_type}

        ${color}                                                                                  Get Color Of the Text           type=${signal_type}
        Should Be Equal As Strings                                                                ${color}     rgba(219, 26, 26, 0.98)       
    END

    Click Element                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    #Check EULA File Exists in the system
        Check EULA File Exists

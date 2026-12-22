*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Analog Buffer 
...                                                                                               Analog Ramp
...                                                                                               Analog Equate
...                                                                                               Analog Initialize
...                                                                                               Buffer
...                                                                                               AND
...                                                                                               OR
...                                                                                               Interlock
...                                                                                               Serial I/O
...                                                                                               Oscillator

&{LOGIC_TYPE_1}                                                                                   name=Analog Buffer     signal_side=I1L2    signal_name=ONE          sign_opp_side=O1L1 
&{LOGIC_TYPE_2}                                                                                   name=Interlock         signal_side=I1L3    signal_name=ONEEE        sign_opp_side=O1L1
&{LOGIC_TYPE_3}                                                                                   name=AND               signal_side=I1L1    signal_name=ThRE         sign_opp_side=O1L1
&{LOGIC_TYPE_4}                                                                                   name=OR                signal_side=I1L1    signal_name=TWO          sign_opp_side=O1L1
&{LOGIC_TYPE_5}                                                                                   name=Oscillator        signal_side=I1L1    signal_name=TWOOO        sign_opp_side=O1L1

@{LOGIC_TYPE_LIST}                                                                                &{LOGIC_TYPE_1}
...                                                                                               &{LOGIC_TYPE_2}
...                                                                                               &{LOGIC_TYPE_3}
...                                                                                               &{LOGIC_TYPE_4}
...                                                                                               &{LOGIC_TYPE_5}                    

@{DEVICE_NAMES}                                                                                   TSW-1070
...                                                                                               HZ2-KPCN

@{DEVICE_NAMES_1}                                                                                 TSW-1070
...                                                                                               HZ2-KPCN Button/LED Functions

@{DEVICE_SLOTS}                                                                                   ${CCIDE_Locators}[devices][slot2_toggle]
...                                                                                               ${CCIDE_Locators}[devices][slot1_toggle]

@{MODULE_NAMES}                                                                                   AccuWater R116 (cm)
...                                                                                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)            

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3977
${PROJECT_NAME}                                                                                   CONSIM_3977

*** Test Cases ***
Copy Signal From Input To Output

    [Tags]                                                                                        regression    application_operation    vm1    run3    tag5


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution and Simpl Program with control system CP3 in Windows Construct Simpl Plugin App. Drag different devices - Cresnet, ethernet, 
    # COM Port, SNMP to program. Drag mentioned logic symbols to Programming node. Analog Buffer, Analog Ramp, Analog Equate, Analog Initialize, Buffer, AND, OR, 
    # Interlock, Serial I/O, Oscillator. Drag or double click modules to Programming node.
    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END

    Add Devices                                                                                   @{DEVICE_NAMES}
    FOR                                                                                           ${device_name}        IN        @{DEVICE_SLOTS}
        ${stat}=                                                                                      Run Keyword And Return Status
        ...                                                                                           Element Should Be Visible
        ...                                                                                           ${device_name}
        IF   ${stat}==True
            Click Element                                                                             ${device_name}
        END
    END
    
    #Step 2 - enter input digital signals. Multi-select signals. Click Edit-> Connect Input to Output
    Scrll project Explorer Container Up
    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'TSW-1070')]
    Click Element                                                                                 locator=xpath://div[contains(@id,'IP-ID-03')]
    Sleep                                                                                         3s 
    Open Context Menu                                                                             xpath:${CCIDE_Locators}[devices][tsw1070device]
    Sleep                                                                                         3s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
 
    Add Signal Name to Device                                                                     signal_type=Digital    signal_side=I1L2    device_name=TSW-1070    signal_name=ABC
    Add Signal Name to Device                                                                     signal_type=Digital    signal_side=I1L1    device_name=TSW-1070    signal_name=ABC
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 

    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O1L1
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        ABC
       
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O1L2
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        ABC
    
    #Step 3 - check dirty flag for solution is shown after signals get connected.
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}

    #Step 4 - enter input analog signals. Multi-select signals. Click Edit-> Connect Input to Output
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=I2L2    device_name=TSW-1070    signal_name=BBC
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=I2L1    device_name=TSW-1070    signal_name=BBC
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O2L1
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BBC

    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O2L2
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BBC

    #Step 5 - enter input serial signals. Multi-select signals. Click Edit-> Connect Input to Output
    Add Signal Name to Device                                                                     signal_type=Serial    signal_side=I3L2    device_name=TSW-1070    signal_name=BCC
    Add Signal Name to Device                                                                     signal_type=Serial    signal_side=I3L1    device_name=TSW-1070    signal_name=BCC
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O3L1
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BCC
    
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O3L2
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BCC
    
    #Step 6 - enter output digital signals. Multi-select signals. Click F6
    
    Add Signal Name to Device                                                                     signal_type=Digital    signal_side=O1L6    device_name=TSW-1070    signal_name=ABCC
    Add Signal Name to Device                                                                     signal_type=Digital    signal_side=O1L5    device_name=TSW-1070    signal_name=ABCC
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 

    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O1L5
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        ABCC
       
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O1L5
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        ABCC
    
    #Step 3 - check dirty flag for solution is shown after signals get connected.
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}

    #Step 7 - enter any output analog signals. Multi-select signals. Click F6
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=O2L6    device_name=TSW-1070    signal_name=BBCC
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=O2L5    device_name=TSW-1070    signal_name=BBCC
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I2L5
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BBCC

    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I2L6
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BBCC

    #Step 8 - enter any output serial signals. Multi-select signals. Click F6
    Add Signal Name to Device                                                                     signal_type=Serial    signal_side=O3L6    device_name=TSW-1070    signal_name=BCCC
    Add Signal Name to Device                                                                     signal_type=Serial    signal_side=O3L5    device_name=TSW-1070    signal_name=BCCC
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I3L5
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BCCC
    
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I3L6
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BCCC

    #Step 9 - enter input and output digital/analog/serial signals inSig & outSig. Multi-select signals. Select only input join and click Edit option or F6.
    Add Signal Name to Device                                                                     signal_type=Serial    signal_side=I3L6    device_name=TSW-1070    signal_name=AAA
    Add Signal Name to Device                                                                     signal_type=Serial    signal_side=I3L5    device_name=TSW-1070    signal_name=AAA
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I3L5
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BCCC
    
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I3L6
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BCCC
    
    #Step 10 - enter input and output digital/analog/serial signals inSig & outSig. Multi-select signals. Select only output join and click Edit option or F6.
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=O2L6    device_name=TSW-1070    signal_name=BBB
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=O2L5    device_name=TSW-1070    signal_name=BBB
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O2L5
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BBCC

    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O2L6
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        BBCC
    
    #Step 11 - enter input and output digital/analog/serial signals inSig & outSig. Multi-select signals. Select both input and output joins and click Edit option or F6.
    Add Signal Name to Device                                                                     signal_type=Digital    signal_side=O1L8    device_name=TSW-1070    signal_name=QQQ
    Add Signal Name to Device                                                                     signal_type=Digital    signal_side=O1L7    device_name=TSW-1070    signal_name=PPP
    Add Signal Name to Device                                                                     signal_type=Digital    signal_side=I1L8    device_name=TSW-1070    signal_name=YYY
    Add Signal Name to Device                                                                     signal_type=Digital    signal_side=I1L7    device_name=TSW-1070    signal_name=ZZZ
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 

    # ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    # ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    # ...                                                                                           replacing_value={device_name}
    # ...                                                                                           new_value=TSW-1070
        
    # ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    # ...                                                                                           ${signal_name_xpath}
    # ...                                                                                           replacing_value={signal_side}
    # ...                                                                                           new_value=O1L1

    # ${signal_xpath_1}                                                                             Custom Dynamically Change the XPath
    # ...                                                                                           ${signal_name_xpath}
    # ...                                                                                           replacing_value={signal_side}
    # ...                                                                                           new_value=O1L2
    
    # Press Keys                                                                                    ${signal_xpath}    CONTROL 
    # Click Element                                                                                 ${signal_xpath}
    # Click Element                                                                                 ${signal_xpath_1}
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I1L7
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        PPP
       
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I1L8
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        QQQ
    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    #Step 12 - Do not enter digital/analog/serial signals, Multi-select signals and click Edit option or F6.
    Scroll Project Explorer Container
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
         Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
        
    ${logic_name_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=Interlock

    Scroll Element Into View                                                                      locator=xpath:${logic_name_xpath}
    Double Click Element                                                                          locator=xpath:${logic_name_xpath}

    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=Interlock
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=O1L1

    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}

    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output]        timeout=5s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[notification][cannot_route]
    IF                                                                                            ${status}==False
        Log                                                                                       No Error Found
    END

    #Step 13 - check with no corresponding join, Multi-select signals and F6
    
    Add Signal name to Logic                                                                      Interlock        I1L1        OPP                 
    Sleep                                                                                         3s
        
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output]        timeout=5s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
        
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[notification][no_oopsite_join]          timeout=5s

    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END 
    
    #Step 14 - check with wrong signal type, Multi-select signals and F6
    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'AccuWater R116 (cm)')]
    Double Click Element                                                                          locator=xpath://div[contains(@id,'AccuWater R116 (cm)')]

    Add Signal name to Logic                                                                      AccuWater R116 (cm)        I1L3        DDD                 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output]        timeout=5s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[notification][cannot_route]          timeout=5s
    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    #Step 15 - Edit the input/output signals after F6, Multi-select signals, and again perform F6 on each of signals
    Scrll project Explorer Container Up
    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'TSW-1070')]
    Click Element                                                                                 locator=xpath://div[contains(@id,'IP-ID-03')]
    Sleep                                                                                         3s 
    Open Context Menu                                                                             xpath:${CCIDE_Locators}[devices][tsw1070device]
    Sleep                                                                                         3s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
 
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=O2L8    device_name=TSW-1070    signal_name=RRR
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=O2L7    device_name=TSW-1070    signal_name=TTT
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=I2L8    device_name=TSW-1070    signal_name=UUU
    Add Signal Name to Device                                                                     signal_type=Analog    signal_side=I2L7    device_name=TSW-1070    signal_name=VVV
    
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 

    # ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    # ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    # ...                                                                                           replacing_value={device_name}
    # ...                                                                                           new_value=TSW-1070
        
    # ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    # ...                                                                                           ${signal_name_xpath}
    # ...                                                                                           replacing_value={signal_side}
    # ...                                                                                           new_value=O1L1

    # ${signal_xpath_1}                                                                             Custom Dynamically Change the XPath
    # ...                                                                                           ${signal_name_xpath}
    # ...                                                                                           replacing_value={signal_side}
    # ...                                                                                           new_value=O1L2
    
    # Press Keys                                                                                    ${signal_xpath}    CONTROL 
    # Click Element                                                                                 ${signal_xpath}
    # Click Element                                                                                 ${signal_xpath_1}
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
    Sleep                                                                                         3s    
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I2L7
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        TTT
       
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I2L8
        
    Sleep                                                                                         3s
        
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Be Equal                                                                               ${text}        RRR
    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    #Step 16 - Repeat above steps for digital, analog and serial signals and for different devices/logics/modules
    Scroll Project Explorer Container
    FOR                                                                                              ${sig}        IN        @{LOGIC_TYPE_LIST}
         
        ${name}=    Set Variable                                                                     ${sig['name']}
        ${signal_side}=   Set Variable                                                               ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                               ${sig['signal_name']}
        ${sign_opp_side}=   Set Variable                                                             ${sig['sign_opp_side']}
         
        Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'${name}')]
        Double Click Element                                                                          locator=xpath://div[contains(@id,'${name}')]

        Add Signal name to Logic                                                                      ${name}        ${signal_side}        ${signal_name}                 
        
        Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
        ...                                                                                           timeout=10s
        Sleep                                                                                         3s
        Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
        Sleep                                                                                         2s
        Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output]        timeout=5s
        Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][input_to_output] 
        Sleep                                                                                         3s    
        
        ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                           replacing_value={device_name}
        ...                                                                                           new_value=${name}
            
        ${signal_xpath}                                                                               Custom Dynamically Change the XPath
        ...                                                                                           ${signal_name_xpath}
        ...                                                                                           replacing_value={signal_side}
        ...                                                                                           new_value=${sign_opp_side}
            
        Sleep                                                                                         3s
            
        Click Element                                                                                 ${signal_xpath}
        Sleep                                                                                         3s    
        ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
        Sleep                                                                                         5s
        Should Be Equal                                                                               ${text}        ${signal_name}
        
        ${status}=                                                                                    Run Keyword And Return Status
        ...                                                                                           Element Should Be Visible
        ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                            ${status}==True
            Close Device Logic Module
        END

    END    

    #Check EULA File Exists in the system
    Check EULA File Exists

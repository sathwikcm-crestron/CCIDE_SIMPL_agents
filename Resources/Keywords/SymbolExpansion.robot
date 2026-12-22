*** Comments ***
Outputs With Params Category:                                   Analog Preset (PRESET)

Inputs With OutPuts Category:                                   Memory Interlock 

Inputs With Params                                              Category:                                                                                                                  Double-Precision Analog Initialize (DPINT)

Output With First List Of Inputs Category:                      Double-Precision Analog Variable Preset (DPPREETV)

Outputs With 2 Parameters:                                      Stepper With Progress and Reset (STEPPER2)





*** Settings ***
Documentation


Resource                                                        Resources/Helper/Helpers.robot



*** Variables ***
@{logic_list}                                                   PRESET
...                                                             MI
...                                                             DPINIT
...                                                             DPPRESETV
...                                                             STEPPER2

@{logic_list2}                                                  STRINGIO
...                                                             WDELAY
...                                                             INIT

@{logic_name_list}                                              Analog Preset
...                                                             Memory Interlock
...                                                             Double-Precision Analog Initialize
...                                                             Double-Precision Analog Variable Preset
...                                                             Stepper with Progress & Reset 

@{logic_name_list2}                                             Serial I/O
...                                                             Logic Wave Delay
...                                                             Analog Initialize




*** Keywords ***
 
Add Logic Symbols
    [Documentation]
   Wait Until Element Is Visible                                   xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                             timeout=5s
    
    Click Element                                                   xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    
    FOR                                                             ${logic}                                                                                                                   IN                                                @{logic_list}
        Add the Logic using the speedKey                                ${logic}
        Sleep                                                           4s
    END

    
    FOR                                                             ${name}                                                                                                                    IN                                                @{logic_name_list}
        ${xpath}=                                                       Custom Dynamically Change the XPath
        ...                                                             ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
        ...                                                             replacing_value={logic_name}
        ...                                                             new_value=${name}
        Wait Until Element Is Visible                                   xpath:${xpath}                                                                                                             timeout=10s
    END

Add Logic Symbols 2
    [Documentation]
   Wait Until Element Is Visible                                   xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                             timeout=5s
    
    Click Element                                                   xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    
    FOR                                                             ${logic}                                                                                                                   IN                                                @{logic_list2}
        Add the Logic using the speedKey                                ${logic}
        Sleep                                                           4s
    END

    
    FOR                                                             ${name}                                                                                                                    IN                                                @{logic_name_list2}
        ${xpath}=                                                       Custom Dynamically Change the XPath
        ...                                                             ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
        ...                                                             replacing_value={logic_name}
        ...                                                             new_value=${name}
         Wait Until Element Is Visible                                   xpath:${xpath}                                                                                                             timeout=10s
    END

Expand Outputs With Params Category
    [Documentation]
    log                                                             in 66                                                                                                                      console=yes

    Common Symbol Expansion                                         logic_name=Analog Preset
    ...                                                             siignal_side=Signal:1:Output
    ...                                                             input1=1
    ...                                                             input2=2
    ...                                                             input3=1

Expand Inputs With OutPuts Category
    Common Symbol Expansion                                         logic_name=Memory Interlock
    ...                                                             siignal_side=Signal:2:Input
    ...                                                             input1=1
    ...                                                             input2=2
    ...                                                             input3=1

Expand Inputs With Params Category
    Common Symbol Expansion                                         logic_name=Double-Precision Analog Initialize
    ...                                                             siignal_side=Signal:1:Input
    ...                                                             input1=0
    ...                                                             input2=2
    ...                                                             input3=1
    

Expand Outputs with First List Of Inputs Category
    Common Symbol Expansion                                         logic_name=Double-Precision Analog Variable Preset
    ...                                                             siignal_side=Signal:3:Input
    ...                                                             input1=1
    ...                                                             input2=2
    ...                                                             input3=1

Expand Outputs with Two Parameters Category
     Common Symbol Expansion                                         logic_name=Stepper with Progress & Reset
    ...                                                             siignal_side=Signal:5:Output
    ...                                                             input1=2
    ...                                                             input2=4
    ...                                                             input3=2

###                                                             Expansion 2

Expand All With Any Category
    Common Symbol Expansion                                         logic_name=Logic Wave Delay
    ...                                                             siignal_side=Signal:1:Input
    ...                                                             input1=1
    ...                                                             input2=2
    ...                                                             input3=1

Expand P with I XOR O Category
    Common Symbol Expansion                                         logic_name=Analog Initialize
    ...                                                             siignal_side=Signal:1:Input
    ...                                                             input1=1
    ...                                                             input2=2
    ...                                                             input3=1

Expand Parameters with Total Inputs and Outputs Category
    Common Symbol Expansion                                         logic_name=Serial I/O
    ...                                                             siignal_side=Signal:3:Input
    ...                                                             input1=1
    ...                                                             input2=2
    ...                                                             input3=1
    
    

                                                

Press Keys to Logic Signals
    [Arguments]                                                     ${action}
    ...                                                             ${logic_name}
    SeleniumLibrary.Press Keys                                                      ${None}
    ...                                                             ALT+${action}

    Sleep                                                           4s



Common Symbol Expansion
    [Arguments]                                                     ${logic_name}
    ...                                                             ${siignal_side}
    ...                                                             ${input1}
    ...                                                             ${input2}
    ...                                                             ${input3}


    ${logic_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...    replacing_value={logic_name}    new_value=${logic_name}
    Wait Until Element Is Visible                                   ${logic_xpath}
    ...                                                             timeout=5s

    Double Click Element                                            ${logic_xpath}

    Sleep                                                           4s

    Click Element                                                   dom:${CCIDE_ShadowRoot}[maximize]

    ${signal_rows_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_rows_under_logic]
    ...    replacing_value={logic_name}    new_value=${logic_name}
    ${original_count}=                                              Get Element Count
    ...                                                             ${signal_rows_xpath}

    Log                                                             ${original_count}                      console=yes

    Select Signal On A Logic                                        logic_name=${logic_name}
    ...                                                             signal_side=${siignal_side}
    Sleep                                                           2s

    SeleniumLibrary.Press Keys                                                      ${None}
    ...                                                             ALT+ADD
    Sleep                                                           3s
    ${count}=                                                       Get Element Count
    ...                                                             ${signal_rows_xpath}
                                                                  

    Log                                                             ${count}                                  console=yes
    Sleep                                                           2s

    ${status}=                                                      Evaluate
    ...                                                             (${original_count}+${input1}==${count})
    log                                                             ${status}
 
    
    IF                                                              ${status}==False
         Log Screenshot and Fail                                         message=Signals are not getting increased. 
    END 
    ${original_count}                                               Set Variable
    ...                                                             ${count}

    IF                                                              "${logic_name}"=="Serial I/O"
        Select Signal On A Logic                                        logic_name=${logic_name}
        ...                                                             signal_side=Signal:4:Input
    END
    
    SeleniumLibrary.Press Keys                                                      ${None}
    ...                                                             ALT+SHIFT+ADD
    Check Multiple Selction Tab                                     input=2

    Sleep                                                           3s

     ${count}=                                                       Get Element Count
    ...                                                             ${signal_rows_xpath}
    log                                                             ${count}                           console=yes
    
    ${status}=                                                      Evaluate
    ...                                                             (${original_count}+${input2}==${count})
    IF                                                              ${status}==False
         Log Screenshot and Fail                                         message=Signals are not increasing As per the given input
    END 

    ${original_count}                                               Set Variable
    ...                                                             ${count}

    SeleniumLibrary.Press Keys                                                      ${None}
    ...                                                             ALT+SUBTRACT
    Sleep                                                           3s

    ${count}=                                                       Get Element Count
    ...                                                             ${signal_rows_xpath}

    log                                                             ${count}                                                                                                                   console=yes
    
    ${status}=                                                      Evaluate
    ...                                                             (${original_count}-${input3}==${count})
    IF                                                              ${status}==False
         Log Screenshot and Fail                                         message=Signal is not decreasing individually.
    END 
    Sleep                                                           4s

   
    Close Device Logic Module



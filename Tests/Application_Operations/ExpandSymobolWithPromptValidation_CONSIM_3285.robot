*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
@{logicLists}                                                                                    
...                                                                                          Memory Interlock    
...                                                                                          Analog Initialize    
...                                                                                          Serial I/O    
...                                                                                          Analog RAM
...                                                                                          Analog Preset
...                                                                                          Logic Wave Delay

&{logic_signal1}                                                                             name=Memory Interlock                            signal_side=Signal:2:Input    parameter=FALSE    input1=2    input2=0    input3=-1    input4=4050
&{logic_signal2}                                                                             name=Analog Initialize                           signal_side=Signal:1:Input    parameter=TRUE    input1=2    input2=0    input3=-1    input4=4050
&{logic_signal3}                                                                             name=Serial I/O                                  signal_side=Signal:3:Input    parameter=TRUE    input1=2    input2=0    input3=-1    input4=4050
&{logic_signal4}                                                                             name=Analog RAM                                  signal_side=Signal:1:Input    parameter=FALSE    input1=2    input2=0    input3=-1    input4=4050
&{logic_signal5}                                                                             name=Double-Precision Analog Initialize          signal_side=Signal:1:Input    parameter=TRUE    input1=2    input2=0    input3=-1    input4=4050
&{logic_signal6}                                                                             name=Double-Precision Analog Variable Preset     signal_side=Signal:1:Input    parameter=FALSE    input1=2    input2=0    input3=-1    input4=4050
&{logic_signal7}                                                                             name=Analog Preset                               signal_side=Signal:1:Output    parameter=TRUE     input1=2    input2=0    input3=-1    input4=4050
&{logic_signal8}                                                                             name=Stepper with Progress & Reset               signal_side=Signal:5:Output    parameter=TRUE    input1=2    input2=0    input3=-1    input4=4050
&{logic_signal9}                                                                             name=Logic Wave Delay                            signal_side=Signal:1:Input    parameter=TRUE    input1=2    input2=0    input3=-1    input4=4050

@{LOGIC_SIGNAL_LIST}                                                                         &{logic_signal1}     
...                                                                                          &{logic_signal2}
...                                                                                          &{logic_signal3}
...                                                                                          &{logic_signal7}    
...                                                                                          &{logic_signal9}

@{moduleLists}                                                                               Analog Buffer    Memory Interlock    Analog Initialize    
@{deviceLists}                                                                               TSW-1070    TSW-1070    TSW-1070    
@{controls}                                                                                  button    slider    toggle    textinput    signalgauge    widgetlist   
    
@{MODULE_NAMES}                                                                              12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)
...                                                                                          1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                                          50 Button Sequencer v2 (cm)
...                                                                                          AAS Hardware Interface For Four Zones v1.3 (cm)

${CONTROL_SYSTEM}                                                                            MC4
${SOLUTION_NAME}                                                                             CONSIM_3285
${PROJECT_NAME}                                                                              CONSIM_3285

*** Test Cases ***
Expand Symbol with Prompt Validation

    [Tags]                                                                                   regression    application_operation    vm2    run3    tag2


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    # Step 1 - Create a construct simpl program with MC4.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Sleep                                                                                    2s

    #Step 2 - Add following logic/ device with double click or drag and drop
    #Analog RAM, PRESET, MI, DPINIT, DPPRESETV, STEPPER2, STRINGIO, WDELAY, INIT, TSW-1070, Perform following operations on first logic
    
    Add Logic using Double Click            @{logicLists}
        
    FOR    ${logic}    IN    @{LOGIC_SIGNAL_LIST}
    
        ${name}=                                        Set Variable                         ${logic['name']}
        ${input1}=                                      Set Variable                         ${logic['input1']}
        ${input2}=                                      Set Variable                         ${logic['input2']}
        ${input3}=                                      Set Variable                         ${logic['input3']}
        ${input4}=                                      Set Variable                         ${logic['input4']}
        ${signal_side}=                                 Set Variable                         ${logic['signal_side']}
        ${parameter}=                                   Set Variable                         ${logic['parameter']}

        Scroll Element Into View                                                             //div[contains(@id,'${name}')]
        Double Click Element                                                                 //div[contains(@id,'${name}')]

        ${symbol_detail_xpath}=                                                              Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[Editors][symbol_detail_view]
        ...                                                                                  replacing_value={logic_name}
        ...                                                                                  new_value=${name}

        Wait Until Element Is Visible                                                        ${symbol_detail_xpath}         timeout=10s

        Use Alt-Shift-()/Option-Shift-() from keyboard    name=${name}    signal_side=${signal_side}    input=${input1}
        Select Insert Multiple Signal/Parameter Fields from context menu after right click    name=${name}    signal_side=${signal_side}    input=${input1}
        IF    '${parameter}'=='TRUE'
            Click Element                                                                    //div[contains(@id,'P1')]
            Use Alt-Shift-()/Option-Shift-() from keyboard                                   name=${name}    signal_side=${signal_side}    input=${input1}
            Select Insert Multiple Signal/Parameter Fields from context menu after right click    name=${name}    signal_side=${signal_side}    input=${input1}

        END
        # Use Alt-Shift-()/Option-Shift-() from keyboard     name=${name}    signal_side=${signal_side}    input=${input2}
        # Use Alt-Shift-()/Option-Shift-() from keyboard    name=${name}    signal_side=${signal_side}    input=${input3}

        Use Alt-Shift-()/Option-Shift-() from keyboard                                      name=${name}    signal_side=${signal_side}    input=${input4}
        Sleep                                                                               2s
        Close Device Logic Module

    END

    # Add Device    device_name=TSW-1070    num=0
    # Scroll Element Into View                               locator=xpath://div[contains(@id,'TSW-1070')]
    # Double Click Element                                   locator=xpath://div[contains(@id,'TSW-1070')]
    # Use Alt-Shift-()/Option-Shift-() from keyboard    name=TSW-1070    signal_side=I1L1    input=4050
    
    #Step 3 - Use Alt-Shift-()/Option-Shift-() from keyboard.
    #Step 4 - Select Insert Multiple Signal/Parameter Fields from context menu after right click
    #Step 5 - Use Alt-Shift-()/Option-Shift-() from keyboard after parameter selection
    #Step 6 - Select Insert Multiple Signal/Parameter Fields from context menu after right click in parameter
    #Step 7 - Enter value more than the signal limit in expansion popup
    #Step 8 - Enter value on signal limit in expansion popup
    #Step 9 - Enter value less than signal limit in expansion popup
    #Step 10 - Enter value zero in expansion popup
    #Step 11 - Enter value -1 in expansion popup
    #Step 12 - Repeate above mentioned scenarios for all logic
    #Step 13 - FOR TSW-1070 try expansion with 4050 join for digital/ analog/serial joins
    #Check EULA File Exists in the system
    Check EULA File Exists

*** Keywords ***
Use Alt-Shift-()/Option-Shift-() from keyboard
    
    [Arguments]                                                                              ${name}
    ...                                                                                      ${signal_side}
    ...                                                                                      ${input}

    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${name}

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=${signal_side}

    Sleep                                                                                    2s
    Click Element                                                                            ${signal_xpath}
    ${original_count}=                                                                       Get Element Count
    ...                                                                                      //div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]

    Log                                                                                      ${original_count}           console=yes
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][signal_selcted]          timeout=10s
    Sleep                                                                                    1s
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[signals][signal_selcted]        ALT+SHIFT+ADD
    Check Multiple Selction Tab                                                              input=${input}
    Sleep                                                                                    10s
    ${count}=                                                                                Get Element Count
    ...                                                                                      //div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]
    log                                                                                      ${count}             console=yes
        
    ${status}=                                                                               Evaluate
    ...                                                                                      (${original_count}+${input}==${count})

    IF    '${input}'=='4050'
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[signals][notification_content]         timeout=10s
        ${text}=    SeleniumLibrary.Get Text                                                 ${CCIDE_Locators}[signals][notification_content]  
        Log                                                                                  ${text}    console=yes
        Sleep                                                                                1s
        Close All Cancel Popups
    ELSE IF   ${status}==False
    
            Log Screenshot and Fail                                                          message=Signals are not increasing As per the given input
    END 

Select Insert Multiple Signal/Parameter Fields from context menu after right click

    [Arguments]                                                                              ${name}
    ...                                                                                      ${signal_side}
    ...                                                                                      ${input}

    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_input_device]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=${name}

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=${signal_side}

    Click Element                                                                            ${signal_xpath}

    ${original_count}=                                                                       Get Element Count
    ...                                                                                      //div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]
    Log                                                                                      ${original_count}                                                                                                          console=yes

    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][signal_selcted]             timeout=10s

    Open Context Menu                                                                        ${signal_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]           timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_fields]        timeout=10s
    sleep                                                                                    1s
    Click Element                                                                            ${CCIDE_Locators}[signals][right_click][insert_multiple_signal_parameter_fields] 
    Check Multiple Selction Tab                                                              input=${input}
    Sleep                                                                                    2s
    ${count}=                                                                                Get Element Count
    ...                                                                                      //div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')]//div[contains(@class,'vrow')]
    log                                                                                      ${count}                                                                                                                   console=yes
        
    ${status}=                                                                               Evaluate
    ...                                                                                      (${original_count}+${input}==${count})
    IF                                                                                       ${status}==False
            Log Screenshot and Fail                                                          message=Signals are not increasing As per the given input
    END 

Close All Cancel Popups
    ${popup_count}=                                                                          Get Element Count    ${CCIDE_Locators}[signals][cancel_popup]
    WHILE    ${popup_count} > 0
        Click Element                                                                        ${CCIDE_Locators}[signals][cancel_popup]
        Sleep                                                                                200ms
        ${popup_count}=                                                                      Get Element Count    ${CCIDE_Locators}[signals][cancel_popup]
    END

Use Alt-Shift-()/Option-Shift-() from keyboard after parameter selection
    Sleep                                                                                    2s
    Click Element                                                                            //div[contains(@id,'div_signal_P1')]
    sleep                                                                                    2s
        
    Double Click Element                                                                     //div[contains(@id,'div_signal_P1')]
    Wait Until Element Is Visible                                                            //input[contains(@id,'inputField_signal_P1')] 
    ...                                                                                      timeout=10s
    Input Text                                                                               //input[contains(@id,'inputField_signal_P1')]        text=3

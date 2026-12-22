*** Comments ***

Search and Replace modal should get open
Active symbol should be searched and replaced with given special chars (@%^$#*&<>) value.
All occurrence should get replaced.
Other string should not get changed.


*** Settings ***
Resource                                                                                       Resources/Helper/Helpers.robot


*** Variables ***
@{LOGIC_LIST}                                                                                  Interlock    
...                                                                                            Toggle
...                                                                                            Serial Send
...                                                                                            Analog Non-Volatile Ramp
...                                                                                            Analog Initialize
...                                                                                            Analog Equate

@{DEVIE_LIST}                                                                                  TSW-1070
...                                                                                            CNX-B8


@{MODULE_LIST}                                                                                 AccuWater R116 (cm)
...                                                                                            Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
...                                                                                            12-button Numeric Keypad v1.1 (cm)
...                                                                                            Adcom GTP-602 (cm)
...                                                                                            Animator v1.1 (cm)

&{DEVICE_WITH_INPUTS1}                                                                         symbol_name=TSW-1070                               
...                                                                                            input=SEARCH    
...                                                                                            string5=REPLACE    
...                                                                                            alphabets=ABCD    
...                                                                                            numbers=_1234    
...                                                                                            alphanumeric=ABC12    
...                                                                                            special_chars=@%^$#*&<>     
...                                                                                            foreign=Ã¤Â¸Â­Ã¦â€“â€¡    
...                                                                                            parameter=FALSE    
...                                                                                            signal_inputside=I1L1
...                                                                                            signal_outputside=O1L1

&{DEVICE_WITH_INPUTS2}                                                                         symbol_name=CNX-B8                                
...                                                                                            input=SEARCH    
...                                                                                            string5=REPLACE    
...                                                                                            alphabets=ABCD    
...                                                                                            numbers=_1234   
...                                                                                            alphanumeric=ABC12    
...                                                                                            special_chars=@%^$#*&<>     
...                                                                                            foreign=Ã¤Â¸Â­Ã¦â€“â€¡    
...                                                                                            parameter=FALSE  
...                                                                                            signal_inputside=I1L1
...                                                                                            signal_outputside=O1L1

&{LOGIC_WITH_INPUTS1}                                                                          symbol_name=Serial Send                           
...                                                                                            input=SEARCH    
...                                                                                            string5=REPLACE    
...                                                                                            alphabets=ABCD    
...                                                                                            numbers=1234    
...                                                                                            alphanumeric=ABC12    
...                                                                                            special_chars=@%^$#*&<>     
...                                                                                            foreign=Ã¤Â¸Â­Ã¦â€“â€¡    
...                                                                                            parameter=TRUE     
...                                                                                            signal_inputside=I1L1
...                                                                                            signal_outputside=O1L1

&{LOGIC_WITH_INPUTS2}                                                                          symbol_name=Interlock                              
...                                                                                            input=SEARCH    
...                                                                                            string5=REPLACE    
...                                                                                            alphabets=ABCD    
...                                                                                            numbers=1234    
...                                                                                            alphanumeric=ABC12    
...                                                                                            special_chars=@%^$#*&<>     
...                                                                                            foreign=Ã¤Â¸Â­Ã¦â€“â€¡    
...                                                                                            parameter=FALSE
...                                                                                            signal_inputside=I1L1
...                                                                                            signal_outputside=O1L1

&{MODULE_WITH_INPUTS1}                                                                         symbol_name=AccuWater R116 (cm)                    
...                                                                                            input=SEARCH    
...                                                                                            string5=REPLACE    
...                                                                                            alphabets=ABCD    
...                                                                                            numbers=1234    
...                                                                                            alphanumeric=ABC12    
...                                                                                            special_chars=@%^$#*&<>     
...                                                                                            foreign=Ã¤Â¸Â­Ã¦â€“â€¡    
...                                                                                            parameter=FALSE
...                                                                                            signal_inputside=I1L1
...                                                                                            signal_outputside=O1L1

&{MODULE_WITH_INPUTS2}                                                                         symbol_name=12-button Numeric Keypad v1.1 (cm)     
...                                                                                            input=SEARCH    
...                                                                                            string5=REPLACE    
...                                                                                            alphabets=ABCD    
...                                                                                            numbers=1234    
...                                                                                            alphanumeric=ABC12    
...                                                                                            special_chars=@%^$#*&<>     
...                                                                                            foreign=Ã¤Â¸Â­Ã¦â€“â€¡    
...                                                                                            parameter=TRUE
...                                                                                            signal_inputside=I1L1
...                                                                                            signal_outputside=O1L1

@{DEVICE_WITH_INPUTS_LIST}                                                                     &{DEVICE_WITH_INPUTS1}
...                                                                                            &{DEVICE_WITH_INPUTS2}

@{LOGIC_WITH_INPUTS_LIST}                                                                      &{LOGIC_WITH_INPUTS1}
...                                                                                            &{LOGIC_WITH_INPUTS2}

@{MODULE_WITH_INPUTS_LIST}                                                                     &{MODULE_WITH_INPUTS1}
...                                                                                            &{MODULE_WITH_INPUTS2}

${CONTROL_SYSTEM}                                                                              PRO4
${SOLUTION_NAME}                                                                               CONSIM_3289
${PROJECT_NAME}                                                                                CONSIM_3289

*** Keywords ***
Check Search And Replace Strings 
    [Arguments]                                                                   ${name}    ${input1}    ${input2}    ${input_signal}    ${output_signal}    ${parameter}

    Scroll Element Into View                                                                   //div[contains(@id,'${name}')]
    Scroll Project Explorer Container
    Sleep                                                                                      3s
    Scroll Element Into View                                                                   //div[contains(@id,'${name}')]
    Sleep                                                                                      3s
    Double Click Element                                                                       //div[contains(@id,'${name}')]
    ${symbol_detail_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                        ${CCIDE_Locators}[Editors][symbol_detail_view]
    ...                                                                                        replacing_value={logic_name}
    ...                                                                                        new_value=${name}
    Wait Until Element Is Visible                                                              ${symbol_detail_xpath}             timeout=10s
    Sleep                                                                                      3s
    Rename/Comment                                                                             name=${input1}
    Sleep                                                                                      3s
    Set symbol signal                                                                          ${name}    signal_side=${input_signal}    signal_name=${input1}
    Sleep                                                                                      3s
    Set symbol signal                                                                          ${name}    signal_side=${output_signal}   signal_name=${input1}
    IF    '${parameter}'=='TRUE'
        Set Symbol Parameter                                                                   parameter_side=P1    text=${input1}
    END
    Scroll Element Into View                                                                   //div[contains(@id,'${name}')]
    Search And Replace Using Context Menu                                                      name=${name}        search_input=${input1}        replace_input=${input2}
    Sleep                                                                                      3s
    Click Element                                                                              //div[contains(@id,'${name}')]
    Sleep                                                                                      3s
    ${comment_text}=                                                                           Get Comment Text    
    Sleep                                                                                      3s
    ${signal_input_text}=                                                                      Get Signal Text    name=${name}    signal_side=${input_signal}
    Sleep                                                                                      3s
    ${signal_output_text}=                                                                     Get Signal Text    name=${name}    signal_side=${output_signal}
    IF    '${parameter}'=='TRUE'
        ${parameter_text}=                                                                     Get Parameter Text    parameter_side=P1
        Should Contain In Sequence                                                             full_text=${parameter_text}    search_text=${input2}
    END
    Should Contain In Sequence                                                                 full_text=${comment_text}             search_text=${input2}   
    Should Contain In Sequence                                                                 full_text=${signal_input_text}        search_text=${input2}  
    Should Contain In Sequence                                                                 full_text=${signal_output_text}       search_text=${input2}   
    Close Device Logic Module


*** Test Cases ***
Search and Replace - Symbol level from Project Tree and Symbol Editor Validation
    [Documentation]
    [Tags]                                                                                     regression    application_operation    vm2    run1    tag6
    [Teardown]                                                                                 Close All Browsers

    Launch CCIDE Application

    # Step-1 Create a new solution with SIMPL project with control system PRO4 in Mac/Windows machine construct simpl plugin app
    Custom Create SIMPLE Solution                                                              sol_name=${SOLUTION_NAME}
    ...                                                                                        proj_name=${PROJECT_NAME}
    ...                                                                                        content_type=${CONTROL_SYSTEM}
    ...                                                                                        programming_type=Audio_Distribution

    #  Step -2 Add  logics/devices/modules symbol

    # FOR    ${logic_name}    IN    @{LOGIC_LIST}
    #       Add Logic using Drag and Drop On Target    text=${logic_name}    target_xpath=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    # END
     
    # Add Modules on Target           @{MODULE_LIST}    target_xpath=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    Add Devices    @{DEVIE_LIST}

    FOR    ${device}    IN       @{DEVICE_WITH_INPUTS_LIST}
        ${device_name}=          Set Variable    ${device['symbol_name']}
        ${input}=                Set Variable    ${device['input']}
        ${string5}=              Set Variable    ${device['string5']}
        ${alphabets}=            Set Variable    ${device['alphabets']}
        ${numbers}=              Set Variable    ${device['numbers']}
        ${alphanumeric}=         Set Variable    ${device['alphanumeric']}
        ${special_chars}=        Set Variable    ${device['special_chars']}
        ${foreign}=              Set Variable    ${device['foreign']}
        ${parameter}=            Set Variable    ${device['parameter']}
        ${input_signal}=         Set Variable    ${device['signal_inputside']}
        ${output_signal}=        Set Variable    ${device['signal_outputside']}

        Toggle Hardware Expand    control_system=PRO4

        # check search and replace of 5 letters string
        Check Search And Replace Strings     name=${device_name}    input1=${input}        input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}
        
        # Check search and replace of full length of input/output/parameter/comment
        Check Search And Replace Strings     name=${device_name}    input1=${input}        input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}

        # Check search and replace of partial value at beginning

        Check Search And Replace Strings     name=${device_name}    input1=${input}[0:2]     input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}
        
        # Check search and replace of partial value at end
        Check Search And Replace Strings     name=${device_name}    input1=${input}[-2:0]    input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}

        # Check search and replace of partial value having multiple occurance in
        Check Search And Replace Strings     name=${device_name}    input1=${input}           input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}

        # check search and replace of input/output/parameter/comment having alphabets only,
        Check Search And Replace Strings     name=${device_name}    input1=${alphabets}        input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}


        # check search and replace of input/output/parameter/comment having numbers only.
        Check Search And Replace Strings     name=${device_name}    input1=${numbers}           input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}

        Check Search And Replace Strings     name=${device_name}    input1=${alphanumeric}       input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}

        # check search and replace of input/output/parameter/comment for special chars
        Check Search And Replace Strings     name=${device_name}    input1=${special_chars}      input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}

        # check search and replace of input/output/parameter/comment forinput/output/parameter/commented signals (//)
        Check Search And Replace Strings     name=${device_name}    input1=//          input2=${string5}    input_signal=${input_signal}    output_signal=${output_signal}    parameter=${parameter}



    END
    

    #Check EULA File Exists in the system
    Check EULA File Exists








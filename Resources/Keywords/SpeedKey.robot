*** Settings ***
Resource                                                                                           Resources/Helper/Helpers.robot
Resource                                                                                           Resources/Keywords/Solution.robot


*** Variables ***
${speed_key_sol_name}                                                                              spedkeysol
${speed_key_proj_name}                                                                             spedkeyproj
${id_text}
${id1}


*** Keywords ***

Enter speed key value after programming node selection
   Click Element
    ...                                                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible
    ...                                                                                            xpath:${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                            timeout=4s
    Add the Logic using the speedKey                                                               MI
    ${xpath}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                            ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...                                                                                            replacing_value={logic_name}
    ...                                                                                            new_value=Memory Interlock
   Wait Until Element Is Visible                                                                   xpath:${xpath}                                                                          timeout=10s
    ${id1}=                                                                                        SeleniumLibrary.Get Text                                                                                ${xpath}
    Log                                                                                            ${id1}
     Set Suite Variable                                                                            ${id1}                                                                                  ${id1}

Enter speed key value after logic selection
    ${xpath}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                            ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...                                                                                            replacing_value={logic_name}
    ...                                                                                            new_value=Memory Interlock
    Click Element                                                                                  xpath:${xpath}
     Wait Until Element Is Visible
    ...                                                                                            xpath:${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                            timeout=4s
    Add the Logic using the speedKey                                                               INIT
    ${xpath}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                            ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...                                                                                            replacing_value={logic_name}
    ...                                                                                            new_value=Analog Initialize
   Wait Until Element Is Visible                                                                   xpath:${xpath}              timeout=10s
    ${id2}=                                                                                        SeleniumLibrary.Get Text         locator=${xpath}
    Log                                                                                            ${id2}
    ${parts}=                                                                                      Split String         ${id2}        :        
    Log                                                                                            ${parts}[0]
    ${trimmed}=                                                                                    Strip String         ${parts}[0]
    Log                                                                                            ${trimmed}
    ${number_parts}=                                                                               Split String         ${trimmed}                -
    ${number1}=                                                                                    Set Variable         ${number_parts}[1]
    Log                                                                                            ${number1}
    Log                                                                                            ${id1}
    ${parts}=                                                                                      Split String          ${id1}                    :
    Log                                                                                            ${parts}
    ${trimmed}=                                                                                    Strip String          ${parts}[0]
    ${number_parts}=                                                                               Split String          ${trimmed}                -
    ${number2}=                                                                                    Set Variable          ${number_parts}[1]
    Convert To Integer                                                                             ${number1}
    Convert To Integer                                                                             ${number2}
    # Validation
    Should Be True                                                                                 ${number1}>${number2}

Enter speed key value after subfolder selection
    Click Element                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                          1s
    SeleniumLibrary.Press Keys                                                                     ${None}        ALT+s        ENTER
    Sleep                                                                                          0.2s
    SeleniumLibrary.Press Keys                                                                     ${None}        ENTER
    Sleep                                                                                          1s
    Wait Until Element Is Visible                                                                  //div[(@id='S-3 : New Subsystem')]
    ...                                                                                            timeout=10s
    Click Element                                                                                  //div[(@id='S-3 : New Subsystem')]
    Wait Until Element Is Visible
    ...                                                                                            ${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                            timeout=10s
    Add the Logic using the speedKey                                                               INIT
    ${xpath}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                            ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...                                                                                            replacing_value={logic_name}
    ...                                                                                            new_value=Analog Initialize
   Wait Until Element Is Visible                                                                   xpath:${xpath}          timeout=10s

Enter invalid speed key value after folder selection
    Click Element
    ...                                                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible
    ...                                                                                            xpath:${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                            timeout=5s
    Type Invalid Speed Key Without Submit                                                         KKZ
    ${footer_before_submit}=                                                                      SeleniumLibrary.Get Text    ${CCIDE_Locators}[speed_key][speed_key_message]
    Should Contain                                                                                ${footer_before_submit}    KKZ
    SeleniumLibrary.Press Keys                                                                     ${None}    ENTER
    Sleep                                                                                          0.3s
    ${invalid_message_visible}=                                                                   Run Keyword And Return Status
    ...                                                                                            Element Should Be Visible
    ...                                                                                            xpath:${CCIDE_Locators}[speed_key][speed_key_invalid_message]
    IF    ${invalid_message_visible}
        ${element}=                                                                                Get WebElement    css=.error
        ${color}=                                                                                  Call Method    ${element}    value_of_css_property    color
        Should Be Equal                                                                            ${color}    rgba(255, 0, 0, 1)
    ELSE
        ${footer_after_submit}=                                                                    SeleniumLibrary.Get Text    ${CCIDE_Locators}[speed_key][speed_key_message]
        Should Contain                                                                            ${footer_after_submit}    Type a symbol name
        Log                                                                                       Current CCIDE behavior: invalid speed key is rejected and the footer resets without an error message.    console=yes
    END

Enter speed key value followed by ctrl+enter key combination to enter a numerical value
    [Arguments]                                                                                    ${PROJ_NAME}
    Sleep                                                                                          1s
    Click Element                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                          1s
    Wait Until Element Is Visible
    ...                                                                                            ${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                            timeout=4s
    SeleniumLibrary.Press Keys                                                                     ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        MI
    SeleniumLibrary.Press Keys                                                                     ${None}            CTRL+ENTER
    Wait Until Element Is Visible                                                                  //div[@data-rideid='title' and text()='Add Multiple Copies']
    ...                                                                                            timeout=10s
    Wait Until Element Is Visible                                                                  //input[@id='prompt-dlg-input']              timeout=5s
    Clear Element Text                                                                             //input[@id='prompt-dlg-input'] 
    Input Text                                                                                     //input[@id='prompt-dlg-input']            text=2
    SeleniumLibrary.Press Keys                                                                     ${None}            ENTER

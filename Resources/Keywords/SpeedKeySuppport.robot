*** Settings ***
Resource                                                                                          Resources/Helper/Helpers.robot

*** Keywords ***

Check user can add comment to logic symbol using a speedkey
    [Documentation]

    [Arguments]                                                                                       ${comment}

   Wait Until Element Is Visible                                                                     xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                               timeout=5s

    Sleep                                                                                             4s
    
    Click Element                                                                                     xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    Set Focus To Element                                                                              xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    SeleniumLibrary.Press Keys                                                                        ${None}        IL:${comment}

    SeleniumLibrary.Press Keys                                                                                        ${None}                                                                                 ENTER

    Sleep                                                                                             3s

    ${xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                               ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                               replacing_value={comment}
    ...                                                                                               new_value=${comment}
    
    Sleep                                                                                             5s

    ${status}=                                                                                        Run Keyword And Return Status
    ...                                                                                               Element should be visible             locator=${CCIDE_Locators}[speed_key][speed_key_invalid_message]


    IF                                                                                                '${status}'=='True'
        Log                                                                                               Invalid Comment                                                                         console=yes 
    ELSE
        Wait Until Element Is Visible                                                                     xpath:${xpath}
        ...                                                                                               timeout=5s
    END
    




Check user can add comment to folder using a speedkey
    [Documentation]

    [Arguments]                                                                                       ${comment}
   Wait Until Element Is Visible                                                                     xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                               timeout=5s
    
    Click Element                                                                                     xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    Set Focus To Element                                                                              xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    SeleniumLibrary.Press Keys                                                                        ${None}        SUB:${comment}

    SeleniumLibrary.Press Keys                                                                                        ${None}                                                                                 ENTER

    Sleep                                                                                             3s

    ${xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                               ${CCIDE_Locators}[speed_key][speed_key_folder_comment]
    ...                                                                                               replacing_value={comment}
    ...                                                                                               new_value=${comment}

    ${status}=                                                                                        Run Keyword And Return Status
    ...                                                                                               Element should be visible                                                               locator=${CCIDE_Locators}[speed_key][speed_key_invalid_message]


    IF                                                                                                '${status}'=='True'
        Log                                                                                               Invalid Comment                                                                         console=yes 
    ELSE
        Wait Until Element Is Visible                                                                     xpath:${xpath}
        ...                                                                                               timeout=5s
    END

Check Adding a comment via a speedkey will work when adding a single instance

    [Documentation]

    [Arguments]                                                                                       ${comment}

    Check user can add comment to logic symbol using a speedkey                                       comment=${comment}



Check Adding a comment via a speedkey will work when adding multiple instances of a symbol
    [Documentation]

    [Arguments]                                                                                       ${comment}                                                                              ${input}

    

    Wait Until Element Is Visible                                                                     ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                               timeout=5s
    
    Click Element                                                                                     ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    Set Focus To Element                                                                              ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    SeleniumLibrary.Press Keys                                                                        ${None}        AND:${comment}

    SeleniumLibrary.Press Keys                                                                        ${None}        CTRL+ENTER

    Wait Until Element Is Visible                                                                     ${CCIDE_Locators}[speed_key][add_multiple_copies]
    ...                                                                                               timeout=5s

    Sleep                                                                                             2s

    SeleniumLibrary.Press Keys                                                                        ${CCIDE_Locators}[signals][insert_multiple_signals][input]
    ...                                                                                               CTRL+a
    ...                                                                                               BACKSPACE

    Input Text                                                                                        xpath:${CCIDE_Locators}[signals][insert_multiple_signals][input]
    ...                                                                                               text=${input}
    Click Element                                                                                     xpath:${CCIDE_Locators}[signals][insert_multiple_signals][ok]

    ${xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                               ${CCIDE_Locators}[speed_key][multiple_logics]
    ...                                                                                               replacing_value={comment}
    ...                                                                                               new_value=${comment}
    
    Sleep                                                                                             5s
    ${count}=                                                                                         Get Element Count    ${xpath}
    Sleep                                                                                             3s
    Should Be Equal                                                                                   first="${input}"    second="${count}"





    



    


















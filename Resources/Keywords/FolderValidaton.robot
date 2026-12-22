*** Settings ***
Resource                                                                                         Resources/Helper/Helpers.robot



*** Variables ***


*** Keywords ***



    
Use speed key after programming node selection using speed key sub
    
    [Documentation]                                                                              This validates after using speed key the corresponding logic should get added in the programming node.
 
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                              timeout=5s
    
    Click Element                                                                                    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    
    # validation
    Wait Until Element Is Visible                                                                    xpath:${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                              timeout=4s
    
    # Typing to ${None} can be lost on slower VMs when focus moves; target the Programming node and retry.
    FOR    ${attempt}    IN RANGE    1    4
        Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=5s
        Set Focus To Element    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    IL
        SeleniumLibrary.Press Keys    ${None}    ENTER
        ${added}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[logics][interlock]    timeout=10s
        IF    ${added}    BREAK
        Log    Attempt ${attempt}: Interlock not added by speed key, retrying.    console=yes
        Click Element    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        Sleep    1s
    END

    Wait Until Element Is Visible                                                                    xpath:${CCIDE_Locators}[logics][interlock]
    ...                                                                                              timeout=5s


Use speed key after logic symbol selection using speed key sub
    
    [Documentation]                                                                                  Using speed key after selecting a logic symbol and validating  wether logic gets added or not.

   Wait Until Element Is Visible                                                                    xpath:${CCIDE_Locators}[logics][interlock]
    ...                                                                                              timeout=4s
    
    Click Element                                                                                    xpath:${CCIDE_Locators}[logics][interlock]

    # Validation
   Wait Until Element Is Visible                                                                    xpath:${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                              timeout=10s


Use Alt+S key combination from keyboard after folder selection
    [Documentation]                                                                                  Validates new subfolder adder or not under the desired folder.

    ${status}                                                                                        Run Keyword And Return Status
    ...                                                                                              Element Should Be Visible
    ...                                                                                              ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_icon]
    IF                                                                                               ${status}==True
        Click Element                                                                                ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
        Wait Until Element Is Visible                                                                ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]
        ...                                                                                          timeout=5s
    ELSE
        Log                                                                                          message=No Subfolder Exists
    END
    
    ${s1_folder}=    Custom Dynamically Change the XPath
    ...              ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_text_node]
    ...              replacing_value={folder_text}    new_value=S-1 : New Subsystem
    SeleniumLibrary.Press Keys                                                                       xpath:${s1_folder}        ALT+s        ENTER
    Sleep                                                                                            0.2s                
    SeleniumLibrary.Press Keys                                                                       ${None}        ENTER
    # Validation
    ${s11_folder}=    Custom Dynamically Change the XPath
    ...               ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_text_node]
    ...               replacing_value={folder_text}    new_value=S-1.1 : New Subsystem
    Wait Until Element Is Visible                                                                    xpath:${s11_folder}
    ...                                                                                              timeout=4s
    


Use Alt+S key combination from keyboard to add multiple subfolders after folder selection

    [Documentation]                                                                                  Adds Multiple sub folders under a folder usning ALT+s 

    ${Base}                                                                                          Set Variable        S-1.1
    ${newval}                                                                                        Set Variable        ${Base}

    ${s11_folder}=    Custom Dynamically Change the XPath
    ...               ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_text_node]
    ...               replacing_value={folder_text}    new_value=S-1.1 : New Subsystem
    Click Element                                                                                    xpath:${s11_folder}
    Sleep                                                                                            3s
    FOR                                                                                              ${i}            IN RANGE       1                  5
        SeleniumLibrary.Press Keys                                                                   ${None}        ALT+s        ENTER
        Sleep                                                                                        0.2s                
        SeleniumLibrary.Press Keys                                                                   ${None}        ENTER   
        Wait Until Element Is Visible                                                                //div[(@id='${newval} : New Subsystem')]
        ...                                                                                          timeout=10s
        ${newval}                                                                                    Set Variable            ${newval}.1
    END
    Sleep                                                                                            1s
    Double Click Element                                                                             //div[(@id='${newval} : New Subsystem')]
    Sleep                                                                                            2s
    Click Element                                                                                    //div[(@id='${newval} : New Subsystem')]
    Sleep                                                                                            2s
    SeleniumLibrary.Press Keys                                                                       ${None}        IL        ENTER
    Sleep                                                                                            2s
    ${logicval}=                                                                                     Set Variable          ${newval}.1
    Sleep                                                                                            2s
    Wait Until Element Is Visible                                                                    //div[(@id='${logicval} : Interlock')]
    ...                                                                                              timeout=5s
    Use Right Click Menu to add Multiple Folder


Use Right Click Menu to add Multiple Folder

    ${Base}                                                                                          Set Variable                S-3
    ${newval}                                                                                        Set Variable               ${Base}

    Wait Until Element Is Visible                                                                    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                              timeout=5s
    Click Element                                                                                    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                            2s
    Open Context Menu                                                                                locator=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                    locator=${CCIDE_Locators}[solution_explorer][programming][programming_container]                              
    ...                                                                                              timeout=10s
    Wait Until Element Is Visible                                                                    locator=${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]                                   
    ...                                                                                              timeout=10s
    Click Element                                                                                    locator=${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]    
    Wait Until Element Is Visible                                                                    xpath://div[(@id='${newval} : New Subsystem')]
    ...                                                                                              timeout=10s

    FOR                                                                                              ${i}           IN RANGE          1                  5
        Open Context Menu                                                                            xpath://div[(@id='${newval} : New Subsystem')]
        Wait Until Element Is Visible                                                                locator=${CCIDE_Locators}[solution_explorer][programming][programming_container]        timeout=10s
        Wait Until Element Is Visible                                                                locator=${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]           timeout=10s

        Click Element                                                                                locator=${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]

         ${newval}                                                                                   Set Variable         ${newval}.1
        
        Wait Until Element Is Visible                                                                xpath://div[(@id='${newval} : New Subsystem')]
        ...                                                                                          timeout=3s
    END

    Sleep                                                                                            3s
    Double Click Element                                                                             xpath://div[(@id='${newval} : New Subsystem')]
    Sleep                                                                                            3s
    Click Element                                                                                    xpath://div[(@id='${newval} : New Subsystem')]
    Sleep                                                                                            3s
    SeleniumLibrary.Press Keys                                                                       ${None}
    ...                                                                                              IL
    ...                                                                                              ENTER

    ${logicval}=                                                                                     Set Variable            ${newval}.1


    Wait Until Element Is Visible                                                                    xpath://div[(@id='${logicval} : Interlock')]
    ...                                                                                              timeout=5s

Use speed key after logic symbol selection in multiple levels using speed key sub
    
    [Documentation]                                                                                  Adds logic symbol in multiple levels using speed key 

    ${Base}                                                                                          Set Variable        S-1
    ${newval}                                                                                        Set Variable        ${Base}
    Wait Until Element Is Visible                                                                    xpath://div[(@id='${newval} : New Subsystem')]
    ...                                                                                              timeout=3s
    Click Element                                                                                    xpath://div[(@id='${newval} : New Subsystem')]
    
    ${logicnew}                                                                                      Set Variable       ${newval}.2
        # Validation
    Wait Until Element Is Visible                                                                    xpath:${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                              timeout=10s
    SeleniumLibrary.Press Keys                                                                       ${CCIDE_Locators}[speed_key][speed_key_message]
    ...                                                                                              IL
    ...                                                                                              ENTER     
    Sleep                                                                                            3s
    Wait Until Element Is Visible                                                                    //div[(@id='${logicnew} : Interlock')]
    ...                                                                                              timeout=5s

Nested Folder from Keyboard Shortcut with Logic or Module at Each Level

    [Documentation]                                                                                  Adds Multiple sub folders under a folder using ALT+s with logic / module 
    [Arguments]                                                                                      ${name}    ${speedkey}
    
    ${Base}                                                                                          Set Variable        S-13
    ${newval}                                                                                        Set Variable        ${Base}

    Click Element                                                                                    //div[contains(text(), "${Base} : New Subsystem")]
    Sleep                                                                                            3s
    FOR                                                                                              ${i}            IN RANGE       1             6
        Log To Console    \n--- Iteration ${i} (nested under ${newval}) ---
        Wait Until Element Is Visible                                                                //div[@id="${newval} : New Subsystem"]    10s
        Scroll Element Into View                                                                     //div[@id="${newval} : New Subsystem"]
        Click Element                                                                                //div[@id="${newval} : New Subsystem"]
        SeleniumLibrary.Press Keys                                                                   //div[@id="${newval} : New Subsystem"]     ALT+s      ENTER
        Sleep                                                                                        0.2s
        SeleniumLibrary.Press Keys                                                                   ${None}      ENTER
        Sleep                                                                                        3s
        ${newval}                                                                                    Set Variable            ${newval}.2
        Sleep                                                                                        3s
        Wait Until Element Is Visible                                                                //div[@id="${newval} : New Subsystem"]
        ...                                                                                          timeout=5s
        Sleep                                                                                        3s
        Double Click Element                                                                         //div[@id="${newval} : New Subsystem"]
        Sleep                                                                                        3s
        Click Element                                                                                //div[@id="${newval} : New Subsystem"]
        Sleep                                                                                        3s
        SeleniumLibrary.Press Keys                                                                   //div[@id="${newval} : New Subsystem"]    ${speedkey}    ENTER
        Sleep                                                                                        3s
        ${logicval}=                                                                                 Set Variable          ${newval}.1
        Sleep                                                                                        3s
        Wait Until Element Is Visible                                                                xpath://div[@id="${logicval} : ${name}"]
        ...                                                                                          timeout=5s       
        Sleep                                                                                        3s
    END
    

Nested Folder upto Level 5 from Keyboard Shortcut
    [Arguments]                                                                                      ${base_folder}
    ${newval}                                                                                        Set Variable        ${base_folder}

    Click Element                                                                                    //div[contains(text(), "${base_folder} : New Subsystem")]
    Sleep                                                                                            2s
    FOR                                                                                              ${i}            IN RANGE       1             6
        Log To Console    \n--- Iteration ${i} (nested under ${newval}) ---
        Wait Until Element Is Visible                                                                //div[@id="${newval} : New Subsystem"]    10s
        Scroll Element Into View                                                                     //div[@id="${newval} : New Subsystem"]
        Click Element                                                                                //div[@id="${newval} : New Subsystem"]
        SeleniumLibrary.Press Keys                                                                   //div[@id="${newval} : New Subsystem"]     ALT+s      ENTER
        Sleep                                                                                        0.2s
        SeleniumLibrary.Press Keys                                                                   ${None}        ENTER
        Sleep                                                                                        1s
        ${newval}                                                                                    Set Variable            ${newval}.1
        Sleep                                                                                        3s
        Wait Until Element Is Visible                                                                //div[@id="${newval} : New Subsystem"]
        ...                                                                                          timeout=5s
        Sleep                                                                                        3s
    END
    

*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
@{LOGIC_LIST}                                                                                Interlock 
...                                                                                          Analog Buffer
...                                                                                          Toggle
...                                                                                          Analog Initialize 
...                                                                                          Memory Interlock
...                                                                                          Analog Compare
...                                                                                          Serial I/O 
...                                                                                          Analog Ramp
...                                                                                          Analog Preset
...                                                                                          Analog Equate

${LONG_NAME}                                                                                 s2_abcdeakinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345kahsujnkaskljklsjabcdeajdlkinmdmnaulnmd12345_1 


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4393
${PROJECT_NAME}                                                                              CONSIM_4393


** Test Cases ***
Find Next Node
    [Tags]                                                                                   regression    right_click_support    vm1    run4    tag5
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a simple program in Construct with CP4
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add multiple symbols (Logic/Device/Modules) to Project Tree in Window/ Mac Window/ Machine
    Add Device                                                                               TSW-1070        1
    
    Add Logic using Double Click                                                              @{LOGIC_LIST}
    
    #Step 3 - Find node in Window/ Mac for Logic/Module/Device/Nested folder.
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=Analog
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    #Step 4 - Find node with Ctrl / Cmd +F on Name/Slot Number.
    # ${os_name}=                                                                              Get Operating System Name
    # IF    '${os_name}'=='Darwin'
    #     SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        COMMAND+F
    #     Sleep                                                                                2s
    # ELSE
    #     SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]         CTRL+f
    #     Sleep                                                                                2s
    # END
    
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=Analog
    Sleep                                                                                    3s
    Page Should Contain Checkbox                                                             id:includeCommentCheckbox
    Unselect Checkbox                                                                        id:includeCommentCheckbox
    Checkbox Should Not Be Selected                                                          id:includeCommentCheckbox
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
        
    #Step 5 - Find node with Ctrl / Cmd +F on Comment/Extended Comment.
    # ${os_name}=                                                                              Get Operating System Name
    # IF    '${os_name}'=='Darwin'
    #     SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        COMMAND+F
    #     Sleep                                                                                2s
    # ELSE
    #     SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]         CTRL+f
    #     Sleep                                                                                2s
    # END
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=Analog
    Sleep                                                                                    3s
    Page Should Contain Checkbox                                                             id:includeSymbolNumberCheckbox
    Unselect Checkbox                                                                        id:includeSymbolNumberCheckbox
    Checkbox Should Not Be Selected                                                          id:includeSymbolNumberCheckbox
    Sleep                                                                                    3s
    Page Should Contain Checkbox                                                             id:includeCommentCheckbox
    Select Checkbox                                                                          id:includeCommentCheckbox
    Checkbox Should Be Selected                                                              id:includeCommentCheckbox
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Visible                                                            xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    Click Element                                                                            xpath:${CCIDE_Locators}[signals][cancel_popups]
    
    #Step 6 - Find node with Ctrl / Cmd +F on Name and Comment/Extended Comment both are checked in prompt and find is clicked.
    # ${os_name}=                                                                              Get Operating System Name
    # IF    '${os_name}'=='Darwin'
    #     SeleniumLibrary.Press Keys                                                           ${None}        COMMAND+F
    #     Sleep                                                                                2s
    # ELSE
    #     SeleniumLibrary.Press Keys                                                           ${None}         CONTROL+F
    #     Sleep                                                                                2s
    # END
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=Analog
    Sleep                                                                                    3s
    Page Should Contain Checkbox                                                             id:includeSymbolNumberCheckbox
    Select Checkbox                                                                          id:includeSymbolNumberCheckbox
    Checkbox Should Be Selected                                                              id:includeSymbolNumberCheckbox
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    #Step 7 - Find node with F3 on last searched given in prompt and find is clicked.
    # ${os_name}=                                                                              Get Operating System Name
    # IF    '${os_name}'=='Darwin'
    #     SeleniumLibrary.Press Keys                                                           ${None}        COMMAND+F
    #     Sleep                                                                                2s
    # ELSE
    #     SeleniumLibrary.Press Keys                                                           ${None}         CONTROL+F
    #     Sleep                                                                                2s
    # END
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_next_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_next_symbol_in_program]
    Sleep                                                                                    3s
    
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    # ${speedkeymsg_xpath}                                                                     Custom Dynamically Change the XPath
    # ...                                                                                      ${CCIDE_Locators}[speed_key][speed_key_search_msg]
    # ...                                                                                      replacing_value={name}
    # ...                                                                                      new_value=Analog
        
    # Wait Until Element Is Visible                                                            xpath:${speedkeymsg_xpath}
    # ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    #Step 8 - Find node with Edit Menu on Name/Slot Number given in prompt and find is clicked.
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=Analog
    Sleep                                                                                    3s
    Page Should Contain Checkbox                                                             id:includeCommentCheckbox
    Unselect Checkbox                                                                        id:includeCommentCheckbox
    Checkbox Should Not Be Selected                                                          id:includeCommentCheckbox
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    #Step 9 - Find node with Edit Menu on Comment/Extended Comment given in prompt and find is clicked.
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=Analog
    Sleep                                                                                    3s
    Page Should Contain Checkbox                                                             id:includeSymbolNumberCheckbox
    Unselect Checkbox                                                                        id:includeSymbolNumberCheckbox
    Checkbox Should Not Be Selected                                                          id:includeSymbolNumberCheckbox
    Sleep                                                                                    3s
    Page Should Contain Checkbox                                                             id:includeCommentCheckbox
    Select Checkbox                                                                          id:includeCommentCheckbox
    Checkbox Should Be Selected                                                              id:includeCommentCheckbox
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Visible                                                            xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    Click Element                                                                            xpath:${CCIDE_Locators}[signals][cancel_popups]
    Sleep                                                                                    3s
    
    #Step 10 - Find node with Edit Menu on Next Search
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_next_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_next_symbol_in_program]
    Sleep                                                                                    3s
    
    # ${speedkeymsg_xpath}                                                                     Custom Dynamically Change the XPath
    # ...                                                                                      ${CCIDE_Locators}[speed_key][speed_key_search_msg]
    # ...                                                                                      replacing_value={name}
    # ...                                                                                      new_value=Analog
        
    # Wait Until Element Is Visible                                                            xpath:${speedkeymsg_xpath}
    # ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${popup_xpath}
    IF    ${status}==True
        Click Element                                                                        xpath:${CCIDE_Locators}[signals][cancel_popups]
    END
    
    #Step 11 - Find node with full Name given in prompt and find is clicked.
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=Toggle
    Sleep                                                                                    3s
    Page Should Contain Checkbox                                                             id:includeSymbolNumberCheckbox
    Select Checkbox                                                                          id:includeSymbolNumberCheckbox
    Checkbox Should Be Selected                                                              id:includeSymbolNumberCheckbox
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Toggle
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    #Step 12 - Find node with full Partial Name given in prompt and find is clicked.
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=Analog
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    #Step 13 - Find node with 255 chars long name/comment given in prompt and find is clicked.
    Double Click Element                                                                     xpath://div[contains(@id,'Analog Buffer')]
    
    Click Element                                                                            xpath://div[contains(@id,'Analog Buffer')]
    Sleep                                                                                    3s
    SeleniumLibrary.Press Keys                                                               ${None}        TAB
    Element Should be visible                                                                xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                               xpath:${CCIDE_Locators}[properties][comment]    text=${LONG_NAME}
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[properties][comment]    ENTER

    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=${LONG_NAME}
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    
    #Step 14 - Nothing should be found when empty string is given in prompt
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][title]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[find_a_program][find_input]        text=" "
    Sleep                                                                                    3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[find_a_program][find]
    Sleep                                                                                    3s
    ${popup_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Analog
        
    Wait Until Element Is Not Visible                                                        xpath:${popup_xpath}
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    

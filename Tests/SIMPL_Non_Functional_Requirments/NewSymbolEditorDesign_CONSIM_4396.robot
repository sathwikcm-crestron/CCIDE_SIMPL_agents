*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot


*** Variables ***
@{LOGIC_LIST}                                                                                Interlock 
...                                                                                          Analog Buffer
...                                                                                          Toggle
...                                                                                          Analog Initialize 

@{ALL_LIST}                                                                                  Interlock 
...                                                                                          Analog Buffer
...                                                                                          Toggle
...                                                                                          TSW-1070

${LOWER_CASE}                                                                                lowercase

${CONTROL_SYSTEM}                                                                            MC4
${SOLUTION_NAME}                                                                             CONSIM_4396
${PROJECT_NAME}                                                                              CONSIM_4396


** Test Cases ***
New Symbol Editor Design
    [Tags]                                                                                   regression    SIMPL_Non_Func    vm2    run1    tag1
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a SIMPL program with MC4
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add 5 different device /logics from different Manufacturers by double click or drag and drop
    Add Device                                                                               TSW-1070        1
    
    #FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    #END

    #Step 3 - Check that all devices are clearly visible in Symbol detail view in normal and maximize tile view
    FOR                                                                                      ${logic_name}        IN        @{ALL_LIST}
        ${logic_name_xpath}                                                                  Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Double Click Element                                                                 ${logic_name_xpath}
        Sleep                                                                                3s
        Click Element                                                                        dom:${CCIDE_ShadowRoot}[maximize]
        Wait Until Element Is Visible                                                        //div[contains(@title,'${logic_name}')]
        Sleep                                                                                3s
        Click Element                                                                        dom:${CCIDE_ShadowRoot}[minimize]
        Sleep                                                                                3s
        Wait Until Element Is Visible                                                        //div[contains(@title,'${logic_name}')]    
        Sleep                                                                                3s
        Close Device Logic Module
    END

    #Step 4 - Check tile vertical and tile horizontal for all devices
    FOR                                                                                      ${logic_name}        IN        @{ALL_LIST}
        ${logic_name_xpath}                                                                  Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Double Click Element                                                                 ${logic_name_xpath}
        Sleep                                                                                3s
    END

    Set Auto Tile                                                                            vertical    on=${True}
    Sleep                                                                                    3s    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                               ${aria_orientation}    horizontal                                                                                1
    Log                                                                                      Tabs Orientation is: Verical
    Sleep                                                                                    3s    
    
    
    Set Auto Tile                                                                            horizontal    on=${True}
    Sleep                                                                                    3s 
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                               ${aria_orientation}    vertical                                                                                1
    Log                                                                                      Tabs Orientation is: Horizontal                 
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 5 - Check prefix and suffix for all joins of device /logic
    FOR                                                                                      ${logic_name}        IN        @{ALL_LIST}
        ${logic_name_xpath}                                                                  Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Double Click Element                                                                 ${logic_name_xpath}
        Sleep                                                                                3s
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                       ${logic_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                       ${logic_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        Sleep                                                                                3s      
        
        ${signal_name_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                  replacing_value={device_name}
        ...                                                                                  new_value=${logic_name}
        
        ${signal_xpath}                                                                      Custom Dynamically Change the XPath
        ...                                                                                  ${signal_name_xpath}
        ...                                                                                  replacing_value={signal_side}
        ...                                                                                  new_value=I1L2
        
        Sleep                                                                                3s      
        Click Element                                                                        ${signal_xpath}
        Sleep                                                                                3s
    
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[menu][Edit][edit_link]     
        ...                                                                                  timeout=10s
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[menu][Edit][edit_link]
        Sleep                                                                                2s
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[menu][Edit][add_prefix] 
        Click Element                                                                        ${CCIDE_Locators}[menu][Edit][add_prefix] 
        Sleep                                                                                3s      
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[signals][prefix_dialog][prefix_title]
        ...                                                                                  timeout=10s
        Input Text                                                                           xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=pre_
        Sleep                                                                                3s    
        Click Element                                                                        xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
        Sleep                                                                                3s    
        ${text}=    SeleniumLibrary.Get Text                                                 ${signal_xpath}
        Sleep                                                                                5s
        Should Contain                                                                       ${text}    pre_
        Sleep                                                                                3s    
        
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[menu][Edit][edit_link]     
        ...                                                                                  timeout=10s
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[menu][Edit][edit_link]
        Sleep                                                                                2s
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[menu][Edit][add_suffix] 
        Click Element                                                                        ${CCIDE_Locators}[menu][Edit][add_suffix] 
        Sleep                                                                                3s      
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[signals][suffix_dialog][suffix_title]
        ...                                                                                  timeout=10s
        Input Text                                                                           xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=_suf
        Sleep                                                                                3s    
        Click Element                                                                        xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
        Sleep                                                                                3s    
        ${text}=    SeleniumLibrary.Get Text                                                 ${signal_xpath}
        Sleep                                                                                5s
        Should Contain                                                                       ${text}    _suf
        Sleep                                                                                3s
        Close Device Logic Module
    END

    #Step 6 - Check search and replace for join names in device /logic
    Open Logic View
    Add Module or Logic				                                                         Memory Interlock
    Verify Module or Logic				                                                     Memory Interlock
    #Add Logic using Double Click                                                             text=Memory Interlock        name=Memory Interlock
    
    ${logic_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Memory Interlock

    Double Click Element                                                                     ${logic_xpath}
    Sleep                                                                                    3s
    Add Signal Name to Logic                                                                 logic_name=Memory Interlock    signal_side=O2L1    signal_name=ABCD   
    Sleep                                                                                    3s
    Search And Replace Using Context Menu                                                    name=Memory Interlock        search_input=ABCD        replace_input=BBC
    
    ${signal_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][sianl_input_device_with_text]
    ...                                                                                      replacing_value={device_name}
    ...                                                                                      new_value=Memory Interlock

    ${signal_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${signal_name_xpath}
    ...                                                                                      replacing_value={signal_side}
    ...                                                                                      new_value=O2L1
    
    ${replaced_text_xpath}                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${signal_xpath}
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BBC
    
    Wait Until Element Is Visible                                                            ${replaced_text_xpath}        timeout=10s
    Sleep                                                                                    3s
    Close Device Logic Module

    #Step 7 - Check the disable warning of all signals of any one device /logic.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Initialize

    Double Click Element                                                                     ${logic_name_xpath}
    Sleep                                                                                    3s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           ${logic_name_xpath}    COMMAND+SHIFT+B     ENTER
    ELSE
        SeleniumLibrary.Press Keys                                                           ${logic_name_xpath}    CTRL+SHIFT+B        ENTER
    END
    Sleep                                                                                    3s      
        
    Select Signal On A Logic                                                                 Analog Initialize        I1L1
    Open Context Menu                                                                        ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving]          timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving]
    
    Sleep                                                                                    3s
    compile the project without any Warnings
    
    #Step 8 - Check adding // for all signals of any one device /logic.
    FOR                                                                                      ${logic_name}        IN        @{ALL_LIST}
        Insert '//' to Logics/Modules                                                        ${logic_name}            I1L1
        Sleep                                                                                3s
    END

    #Step 9 - Check edit comment for device /logic.
    Add Comments to Device or Logic or Module using Tab Key                                  Analog Initialize        ${LOWER_CASE}        
    Add Comments to Device or Logic or Module using Tab Key                                  TSW-1070        ${LOWER_CASE}        
    
    #Step 10 - Check the comment out device.
    Check comment out with right click menu on Project tree                                  name=TSW-1070
    
    #Step 11 - Check make complete for device.
    Complete Logics/Modules                                                                  Analog Initialize

    #Step 12 - Check expansion with Alt + and Shift Alt +.
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Initialize

    Double Click Element                                                                     ${logic_name_xpath}
    Sleep                                                                                    3s
    ${original_count}=                                                                       SeleniumLibrary.Get Value        ${CCIDE_Locators}[component_property][count]
    Log                                                                                      ${original_count}        console=yes
    Select Signal On A Logic                                                                 Analog Initialize        I1L1
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[signals][signal_selcted]     ALT+ADD
    Sleep                                                                                    3s
    ${after_count}=                                                                          SeleniumLibrary.Get Value    ${CCIDE_Locators}[component_property][count]
    Log                                                                                      ${after_count}        console=yes
    Should Not Be Equal As Integers                                                          ${after_count}        ${original_count}
    
    Insert Multiple Signal Fields Using Keyboard Shortcut                                    Analog Initialize        I1L1        10
    
    #Step 13 - Check Contraction with Alt - and Shift Alt -.
    Remove Multiple Signals Using Keyboard Shortcut                                          Analog Initialize        I1L1        10
    Sleep                                                                                    20s
    ${logic_name_xpath}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Initialize

    Double Click Element                                                                     ${logic_name_xpath}
    Sleep                                                                                    3s
    ${original_count}=                                                                       SeleniumLibrary.Get Value        ${CCIDE_Locators}[component_property][count]
    Log                                                                                      ${original_count}        console=yes
    Select Signal On A Logic                                                                 Analog Initialize        I1L1
    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[signals][signal_selcted]     ALT+SUBTRACT
    Sleep                                                                                    3s
    ${after_count}=                                                                          SeleniumLibrary.Get Value    ${CCIDE_Locators}[component_property][count]
    Log                                                                                      ${after_count}        console=yes
    Should Not Be Equal As Integers                                                          ${after_count}        ${original_count}
    
    

    

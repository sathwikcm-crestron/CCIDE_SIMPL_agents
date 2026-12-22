*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
@{LOGIC_LIST}                                                                                Interlock 
...                                                                                          Analog Buffer
...                                                                                          Toggle
...                                                                                          Analog Initialize 


@{PIN_LIST}                                                                                  Analog Initialize
...                                                                                          Interlock 
...                                                                                          TSW-1070
...                                                                                          Toggle

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4395
${PROJECT_NAME}                                                                              CONSIM_4395


** Test Cases ***
Pin Detail View
    [Tags]                                                                                   regression    application_operation    vm2    run3    tag5
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create simple program in Construct with CP4
    #Step 2 - Set Default layout in current simpl program
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 3 - Add 20 different logic/ Modules/devices using double click in Window/ Mac system
    Add Device                                                                               TSW-1070        1
    
    #FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    #END

    #Step 4 - Apply pin symbols to any 4 device/symbol using Alt / Option + Q in Window/ Mac system.
    Set Auto Tile                                                                            vertical    on=${False}
    
    FOR                                                                                      ${logic_name}        IN        @{PIN_LIST}
        ${name_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        Double Click Element                                                                 xpath:${name_xpath}
        Sleep                                                                                3s
        Select Signal Field in a Logic or in a Module                                        ${logic_name}        I1L1
        Sleep                                                                                3s
        SeleniumLibrary.Press Keys                                                           ${None}         ALT+q
        Sleep                                                                                2s
        ${pin_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[signals][pin_signal]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        Wait Until Element Is Visible                                                        ${pin_xpath}
        ...                                                                                  timeout=5s
    END
    
    #Step 5 - unpin and repin symbols using right click menu in Window/ Mac system.
    Set Auto Tile                                                                            horizontal    on=${True}
    
    FOR                                                                                      ${logic_name}        IN        @{PIN_LIST}
        ${name_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        Double Click Element                                                                 xpath:${name_xpath}
        Select Signal Field in a Logic or in a Module                                        ${logic_name}        I1L1
        Sleep                                                                                3s
        ${sig_selected_xpath}                                                                Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[signals][signal_selcted_for_logic]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Open Context Menu                                                                    ${sig_selected_xpath}
        Sleep                                                                                3s
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[signals][right_click][context_menu_container]
        ...                                                                                  timeout=10s
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[signals][right_click][unpin_symbol]
        ...                                                                                  timeout=10s
        Click Element                                                                        ${CCIDE_Locators}[signals][right_click][unpin_symbol]
        
        ${pin_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[signals][pin_signal]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
       
        Wait Until Element Is Not Visible                                                    ${pin_xpath}
        ...                                                                                  timeout=5s
        Sleep                                                                                3s
        Open Context Menu                                                                    ${sig_selected_xpath}
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[signals][right_click][context_menu_container]
        ...                                                                                  timeout=10s
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[signals][right_click][pin_symbol]
        ...                                                                                  timeout=10s
        Click Element                                                                        ${CCIDE_Locators}[signals][right_click][pin_symbol]
    
        Wait Until Element Is Visible                                                        ${pin_xpath}
        ...                                                                                  timeout=5s
    END
    
    Set Auto Tile                                                                            horizontal    on=${True}
    
    #Step 6 - Check Pinned symbol in symbol detail view when tiling is auto vertical.
    Set Auto Tile                                                                            vertical    on=${True}
    Sleep                                                                                    3s
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                               ${aria_orientation}    horizontal                                                                                1
    Log                                                                                      Tabs Orientation is: Verical
    Sleep                                                                                    2s
    
    #Step 7 - Check Pinned symbols tile horizontal when auto vertical is applied.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_horizontal]        timeout=10s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_horizontal]
    Sleep                                                                                    3s
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                               ${aria_orientation}    vertical                                                                                1
    Log                                                                                      Tabs Orientation is: Horizontal
    Sleep                                                                                    2s

    #Step 8 - Add and open one more symbol , verify pinned symbol are not closed after change in tile.
    Open Logic View
    Add Module or Logic				                                                         Analog Ramp
    Verify Module or Logic				                                                     Analog Ramp

    #Add Logic using Double Click                                                             text=Analog Ramp        name=Analog Ramp
    ${name_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Ramp
    Double Click Element                                                                     xpath:${name_xpath}
    Sleep                                                                                    3s

    FOR                                                                                      ${logic_name}        IN        @{PIN_LIST}
        ${title_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[logics][generic_logic_title]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Scroll Element Into View                                                             xpath:${title_xpath}
        Wait Until Element Is Visible                                                        xpath:${title_xpath} 
        ...                                                                                  timeout=10s    
    END   
    
    #Step 9 - Close all symbols from toolbar, Verify pinned symbols are not closed.
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                    3s
    FOR                                                                                      ${logic_name}        IN        @{PIN_LIST}
        ${title_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[logics][generic_logic_title]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Scroll Element Into View                                                             xpath:${title_xpath}
        Wait Until Element Is Visible                                                        xpath:${title_xpath} 
        ...                                                                                  timeout=10s    
    END   
    
    #Step 10 - Verify manually pinned symbol can be closed.
    FOR                                                                                      ${logic_name}        IN        @{PIN_LIST}
        ${title_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[logics][generic_logic_title]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        
        Scroll Element Into View                                                             xpath:${title_xpath}
        Wait Until Element Is Visible                                                        xpath:${title_xpath} 
        ...                                                                                  timeout=10s    
        Close Device Logic Module
    END   
    
    #Step 11 - Open all symbols again, and verify no symbols are pinned
    FOR                                                                                      ${logic_name}        IN        @{PIN_LIST}
        ${name_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        Double Click Element                                                                 xpath:${name_xpath}
        Sleep                                                                                3s
        ${pin_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[signals][pin_signal]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
       
        Wait Until Element Is Not Visible                                                    ${pin_xpath}
        ...                                                                                  timeout=5s
    END
        

    
   
    

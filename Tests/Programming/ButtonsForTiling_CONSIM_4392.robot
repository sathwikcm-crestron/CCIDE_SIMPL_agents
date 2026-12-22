*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
@{LOGIC_LIST}                                                                                Interlock 
...                                                                                          Analog Buffer
...                                                                                          Toggle

@{LOGIC_LIST_1}                                                                              Analog Initialize 
...                                                                                          Memory Interlock
...                                                                                          Analog Compare

@{LOGIC_LIST_2}                                                                              Serial I/O 
...                                                                                          Analog Ramp
...                                                                                          Analog Preset
...                                                                                          Analog Equate


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4392
${PROJECT_NAME}                                                                              CONSIM_4392

*** Keywords ***
Press Verical Toolbar and Verify
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_vertical]        timeout=10s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_vertical]
    Sleep                                                                                    3s
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                               ${aria_orientation}    horizontal                                                                                1
    Log                                                                                      Tabs Orientation is: Verical
    Sleep                                                                                    2s
    

Press Horizontal Toolbar and Verify
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_horizontal]        timeout=10s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_horizontal]
    Sleep                                                                                    3s
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                               ${aria_orientation}    vertical                                                                                1
    Log                                                                                      Tabs Orientation is: Horizontal
    Sleep                                                                                    2s

** Test Cases ***
Buttons For Tiling
    [Tags]                                                                                   regression    programming    vm1    run3    tag1
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a new solution with SIMPL Project with CP4 control system.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add touch panel TSW-770 from devices and symbols(and, nand, toggle) from programming.
    Add Device                                                                               TSW-770        1
    
    #FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    #END

    #Step 3 - Verify the "Tile Vertical/Horizontal" button is clearly visible and correctly aligned as the rest of the buttons in the toolbar or not.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_vertical]        timeout=10s
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_horizontal]        timeout=10s
    
    #Step 4 - Go to Toolbar > Tools > Options > Show text labels in toolbar > Check the box > Verify the "Names/label" of icons are appearing correctly or not.
    Click Element                                                                            ${CCIDE_Locators}[menu][Tools][tools_link]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][Tools][options]                timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[menu][Tools][options]
    
    Page Should Contain Checkbox                                                             id:ShowTextInToolbar
    Select Checkbox                                                                          id:ShowTextInToolbar
    Checkbox Should Be Selected                                                              id:ShowTextInToolbar
    
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][Tools][save]                timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[menu][Tools][save]

    #Step 5 - Verify the "Name/label" disappear/appear when clicked on show text on label in Tools > Options > Check box for show text labels in toolbar.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[tool_bar][tool_bar_tile_vertical_icon_text]        timeout=10s
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[tool_bar][tool_bar_tile_horizontal_icon_text]        timeout=10s
    
    Click Element                                                                            ${CCIDE_Locators}[menu][Tools][tools_link]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][Tools][options]                timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[menu][Tools][options]
    
    Page Should Contain Checkbox                                                             id:ShowTextInToolbar
    Unselect Checkbox                                                                        id:ShowTextInToolbar
    Checkbox Should Not Be Selected                                                          id:ShowTextInToolbar
    
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[menu][Tools][save]                timeout=5s
    Click Element                                                                            ${CCIDE_Locators}[menu][Tools][save]

    #Step 6 - Add 10 symbols and open them in detail view and press "Tile Symbol Vertical/Horizontal" and check whether the layout has been changed accordingly and scroll 
    # bar is visible and functional.
    Add Logic using Double Click                                                             @{LOGIC_LIST_1}
        
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST_1}
        ${name_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        Double Click Element                                                                 ${name_xpath}
        Sleep                                                                                2s
    END

    #Step 7 - Add signal names to symbols and press "Tile Vertical/Horizontal" and verify the names are retained after the layout changed.
    Press Verical Toolbar and Verify
    
    Press Horizontal Toolbar and Verify

    #Step 8 - Right click on any symbol's signal and choose "Pin Symbol" and verify the symbol is pinned and press "Close All Symbol Details" button from toolbar and 
    # check if the symbol is still pinned or not and press "Tile Horizontally/Vertically" the symbol should retain it's state.
    Select Signal Field in a Logic or in a Module                                            Analog Initialize        I1L1
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][signal_selcted]        timeout=10s
    Open Context Menu                                                                        ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]     
    ...                                                                                      timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][pin_symbol]     
    ...                                                                                      timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[signals][right_click][pin_symbol] 
    Sleep                                                                                    3s
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                    3s
    ${name_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Initialize

    Wait Until Element Is Visible                                                            xpath:${name_xpath} 
    ...                                                                                      timeout=10s    
    
    ${name_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST_1}[1]
    Double Click Element                                                                     xpath:${name_xpath}
    Sleep                                                                                    3s
    Press Verical Toolbar and Verify
    Press Horizontal Toolbar and Verify

    #Step 9 - Turn on Auto-tile Vertical from toolbar (view) and then press the "Tile Symbols vertical" button and verify the detailed views are getting arranged 
    # vertically.
    Set Auto Tile                                                                            vertical    on=${True}
    
    Press Verical Toolbar and Verify
    
    #Step 10 - Add another symbol to the project(toggle) and open it in detailed view and verify when opened all of the opened detailed views were arranged horizontally 
    # (because auto-horizontal was turned on).
    Set Auto Tile                                                                            horizontal    on=${True}
    
    ${name_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${LOGIC_LIST}[2]
    Double Click Element                                                                     xpath:${name_xpath}
    Sleep                                                                                    3s
    
    Press Horizontal Toolbar and Verify

    #Step 11 - Turn off the auto tile horizontal and press the "Tile Symbols Vertical" button.
    Set Auto Tile                                                                            horizontal    on=${False}
    
    Press Verical Toolbar and Verify
    
    #Step 12 - Lock any one of the detailed views and then press "Tile Symbols Vertical" button verify all of them are getting vertically arranged.
    # Click Element                                                                            dom:${CCIDE_ShadowRoot}[symbol_detail_view_lock]
    Sleep                                                                                    3s
    Press Verical Toolbar and Verify
    
    #Step 13 - For any of the symbol detailed view press maximize ( next to lock icon) and then press the "Tile Symbols Vertical/Horizontal" button.
    Click Element                                                                            dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                    3s
    Press Verical Toolbar and Verify
    Sleep                                                                                    3s
    Press Horizontal Toolbar and Verify

    #Step 14 - Add 50 symbols and open them in detailed views and press "Tile Symbol Vertical/Horizontal" button from toolbar.
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                    3s
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        ${name_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        Double Click Element                                                                 xpath:${name_xpath}
        Sleep                                                                                3s
    END
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST_1}
        ${name_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        Double Click Element                                                                 xpath:${name_xpath}
        Sleep                                                                                3s
    END
    
    Add Logic using Double Click                                                             @{LOGIC_LIST_2}
        
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST_2}
        ${name_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
        Double Click Element                                                                 xpath:${name_xpath}
        Sleep                                                                                3s
    END
    
    Press Verical Toolbar and Verify
    Press Horizontal Toolbar and Verify

    #Step 15 - While the 50 detailed views are open Press "Tile Symbol Vertical" and "Tile Symbol Horizontal" rapidly in alternative manner.
    Press Verical Toolbar and Verify
    Press Horizontal Toolbar and Verify
    Press Verical Toolbar and Verify
    Press Horizontal Toolbar and Verify
    Press Verical Toolbar and Verify
    Press Horizontal Toolbar and Verify

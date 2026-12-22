*** Settings ***
Resource                                                                                          Resources/Keywords/DeleteSignalGlobally.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Interlock
...                                                                                               Toggle 
...                                                                                               Analog Preset
...                                                                                               Analog Ramp

@{LOGIC_LIST_1}                                                                                   Multiple Discrete Serial Send
...                                                                                               Signal Debugger with Label
...                                                                                               Analog Buffer

@{DEVICE_NAMES}                                                                                   C2N-CBD-E
...                                                                                               HZ2-KPCN
...                                                                                               CLX-1DIM8
...                                                                                               Crestron One

@{MODULE_NAMES}                                                                                   AccuWater R116 (cm)
...                                                                                               12-button Numeric Keypad v1.1 (cm)
...                                                                                               Adcom GTP-602 (cm)
...                                                                                               Animator v1.1 (cm)

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3528
${PROJECT_NAME}                                                                                   CONSIM_3528

*** Test Cases ***

Auto Tile Vertical

    [Tags]                                                                                        regression    application_menu    vm1    run4    tag2


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system Mc4 in Mac/ Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - check with 4 symbols in detail view applied when Auto-tile vertical button is clicked first time on mac machine
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END
    Sleep                        5s
    Set Auto Tile                                                                                 vertical    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Sleep                                                                                         2s
    ${aria_orientation}=                                                                          Read Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                                1
    Log                                                                                           Tabs Orientation is: Verical
    
    
    #Step 3 - check with 4 symbols in detail view removed when Auto-tile vertical button is clicked second time on mac machine
    
    Set Auto Tile                                                                                 vertical    on=${False}
    
    ${aria_orientation}=                                                                          Read Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                               1
    Log                                                                                           Tabs Orientation is: Verical
    
    #Step 4 - check Auto-tile vertical minimum width=330 px and min height = 130px , for all
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    
        ${width}=                                                                                 Get Window Width
        Log                                                                                       ${width}

        ${height}                                                                                 Get Window Height
        Log                                                                                       ${height}

    END
    
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
        
    
    #Step 5 - Check Auto-tile vertical There should be scrollbar added when detail view width is not able to handle, width required by all symbol tile
    Set Auto Tile                                                                                 vertical    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Sleep                                                                                         2s
    ${width}=                                                                                     Get Window Width
    Log                                                                                           ${width}

    ${height}                                                                                     Get Window Height
    Log                                                                                           ${height}

    
    ${aria_orientation}=                                                                          Read Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                                1
    Log                                                                                           Tabs Orientation is: Verical
    
    #Step 6 - Check Auto-tile Vertical remove all symbols from detail view, by closing thme and again add 5 symbols in detail view, Verify tile of symbols
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
    Add Logic using Double Click                                                                  @{LOGIC_LIST_1}
    #END
    
    Set Auto Tile                                                                                 vertical    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Click Element                                                                                 xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 7 - Check Auto-tile vertical every time a new symbol is double clicked , it comes at right most position, and it is autoscrolled
    Set Auto Tile                                                                                 vertical    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Sleep                                                                                         2s
    ${aria_orientation}=                                                                          Read Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                               1
    Log                                                                                           Tabs Orientation is: Verical
    
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 8 - check Auto-tile vertical with logic, device, modules and their children nodes all are applied with auto vertical tiling
    Add Devices                                                                                   @{DEVICE_NAMES}
    Add Modules                                                                                   @{MODULE_NAMES}
    
    # Click Element                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    # Wait Until Element Is Visible
    # ...                                                                                           xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]
    # ...                                                                                           timeout=5s
    # ${status_input}=        Run Keyword And Return Status
    # ...                     Element Should Not Be Visible                                         xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical_check]
    # IF    ${status_input}==True
    #     Click Element                                                                             xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]
    #     Sleep                                                                                     5s    
    # END        
    Sleep                                                                                         2s
    FOR                                                                                           ${dev_name}        IN        @{DEVICE_NAMES}
        ${device_name_xpath}                                                                      Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${dev_name}

        Double Click Element                                                                      ${device_name_xpath}
    END
    Sleep                                                                                         2s
    FOR                                                                                           ${mod_name}        IN        @{MODULE_NAMES}
        ${mod_name_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${mod_name}

        Double Click Element                                                                      ${mod_name_xpath}
    END
    Sleep                                                                                         2s
    ${aria_orientation}=                                                                          Read Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                               1
    Log                                                                                           Tabs Orientation is: Verical
    Click Element                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

    #Step 9 - Check Auto-tile vertical after dragging out symbols from auto tile, try to put on other tile, but all tiles should be auto adjusted when new symbol is added.
    #Step 10 - Check Auto-tile vertical when 10 symbols are open, manually navigate to 3rd symbol, now add a symbol, it should move to right most position, once new symbol is added
    # On macOS, leaving an already-checked option untouched (menu dismissed) left the symbols untiled.
    Reapply Auto Tile Option                                                                      Vertical
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Sleep                                                                                         2s
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Sleep                                                                                         2s
    ${aria_orientation}=                                                                          Read Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                               1
    Log                                                                                           Tabs Orientation is: Verical

    #Check EULA File Exists in the system
    Check EULA File Exists


*** Keywords ***
Read Splitter Orientation
    ${orientation}=    Get Splitter Orientation
    RETURN    ${orientation}

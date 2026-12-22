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
${SOLUTION_NAME}                                                                                  CONSIM_3527
${PROJECT_NAME}                                                                                   CONSIM_3527

*** Test Cases ***

Auto Tile Horizontal

    [Tags]                                                                                        regression    application_menu    vm1    run2    known_failure_2026_09_25    tag1


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system Mc4 in Mac/Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - check with 4 symbols in detail view applied when Auto-tile Horizontal button is clicked first time on mac/windows machine
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END

    Set Auto Tile                                                                                 horizontal    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Sleep                                                                                         2s   
    ${aria_orientation}=                                                                          Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                                1
    Log                                                                                           Tabs Orientation is: Horizontal
    

    #Step 3 - check Auto-tile Horizontal minimum width=330 px and min height = 130px , for all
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
    
    Click Element                                                                                 xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                         2s
    
    #Step 4 - Check Auto-tile Horizontal There should be scrollbar added when detail view width is not able to handle, width required by all symbol tile
    Set Auto Tile                                                                                 horizontal    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
        #Double Click Element                                                                      xpath://div[contains(@id,'${logic_name}')]
    END
    
    Sleep                                                                                         2s
    ${width}=                                                                                     Get Window Width
    Log                                                                                           ${width}

    ${height}                                                                                     Get Window Height
    Log                                                                                           ${height}

    
    ${aria_orientation}=                                                                          Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                                1
    Log                                                                                           Tabs Orientation is: Horizontal
    
    
    #Step 5 - Check Auto-tile Horizontal remove all symbols from detail view, by closing thme and again add 5 symbols in detail view, Verify tile of symbols
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
    Add Logic using Double Click                                                                  @{LOGIC_LIST_1}
    #END
    
    Set Auto Tile                                                                                 horizontal    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Click Element                                                                                 xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                         2s

    #Step 6 - Check Auto-tile Horizontal every time a new symbol is double clicked , it comes at Bottom most position, and it is autoscrolled
    Set Auto Tile                                                                                 horizontal    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    Sleep                                                                                         2s

    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                               1
    Log                                                                                           Tabs Orientation is: Horizontal   
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

    #Step 7 - check Auto-tile Horizontal with logic, device, modules and their children nodes all are applied with auto Horizontal tilining
    Add Devices                                                                                   @{DEVICE_NAMES}
    Add Modules                                                                                   @{MODULE_NAMES}
    
    # Sleep                                                                                         2s
    # Click Element                                                                                 xpath:${CCIDE_Locators}[menu][view][view_link]
    # Wait Until Element Is Visible
    # ...                                                                                           xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]
    # ...                                                                                           timeout=5s
    # ${status_input}=        Run Keyword And Return Status
    # ...                     Element Should Not Be Visible                                         xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal_check]
    # IF    ${status_input}==True
    #     Click Element                                                                             xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]
    #     Sleep                                                                                     2s    
    # END        
    Sleep                                                                                         1s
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
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                               1
    Log                                                                                           Tabs Orientation is: Horizontal
    Click Element                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                         2s

    #Step 8 - Check Auto-tile Horizontal after dragging out symbols from auto tile, try to put on other tile, but all tiles should be auto adjusted when new symbol is added.
    #Step 9 - Check Auto-tile Horizontal when 10 symbols are open, manually navigate to 3rd symbol, now add a symbol, it should move to Bottom most position, once new symbol is added
    Set Auto Tile                                                                                 horizontal    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
        #Double Click Element                                                                      xpath://div[contains(@id,'${logic_name}')]
    END
    Sleep                                                                                         2s
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
        #Double Click Element                                                                      xpath://div[contains(@id,'${logic_name}')]
    END
    Sleep                                                                                         2s
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                               1
    Log                                                                                           Tabs Orientation is: Horizontal

    #Check EULA File Exists in the system
    Check EULA File Exists

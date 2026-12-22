*** Settings ***
Resource                                                                                          Resources/Keywords/DeleteSignalGlobally.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Interlock
...                                                                                               Toggle 
...                                                                                               Analog Preset
...                                                                                               Analog Ramp
...                                                                                               Serial Substring (Expandable)
...                                                                                               Serial I/O
...                                                                                               Multiple Discrete Serial Send
...                                                                                               Signal Debugger with Label
...                                                                                               Analog Buffer

@{MODULE_LIST}                                                                                    AccuWater R116 (cm)
...                                                                                               12-button Numeric Keypad v1.1 (cm)

@{MODULE_LIST_1}                                                                                  Adcom GTP-602 (cm)
...                                                                                               Animator v1.1 (cm)

@{DEVICE_NAMES}                                                                                   Crestron One
...                                                                                               HZ2-KPCN
...                                                                                               CLX-1DIM8
...                                                                                               C2N-CBD-E
...                                                                                               CEN-CI3-1
...                                                                                               CEN-CI3-3
...                                                                                               CEN-IO-RY-104
...                                                                                               INET-IOEX-IRCOM

@{MODULE_NAMES}                                                                                   AccuWater R116 (cm)
...                                                                                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)            
...                                                                                               12-button Numeric Keypad v1.1 (cm)
...                                                                                               Adcom GTP-602 (cm)
...                                                                                               Animator v1.1 (cm)

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3534
${PROJECT_NAME}                                                                                   CONSIM_3534

*** Test Cases ***

Basic Programming

    [Tags]                                                                                        regression    application_menu    vm2    run2    tag3


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system Mc4 in Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - Add 15 device/ logic / modules. Check Auto tile vertical for 10 device/symbols.
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END
    
    Set Auto Tile                                                                                 vertical    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                                1
    Log                                                                                           Tabs Orientation is: Verical
    Click Element                                                                                 xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

    #Step 3 - Check Auto tile Horizontal for 10 device/symbols.
    Set Auto Tile                                                                                 horizontal    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                                1
    Log                                                                                           Tabs Orientation is: Horizontal
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 4 - Check tile vertical for 10 device/symbols.
    Add Devices                                                                                   @{DEVICE_NAMES}
    
    Set Auto Tile                                                                                 vertical    on=${True}
    
    FOR                                                                                           ${dev_name}        IN        @{DEVICE_NAMES}
        ${device_name_xpath}                                                                      Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${dev_name}

        Double Click Element                                                                      ${device_name_xpath}
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                                1
    Log                                                                                           Tabs Orientation is: Verical
    Click Element                                                                                 xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 5 - Check tile Horizontal for 10 device/symbols.
    Set Auto Tile                                                                                 horizontal    on=${True}
    
    FOR                                                                                           ${dev_name}        IN        @{DEVICE_NAMES}
        ${device_name_xpath}                                                                      Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${dev_name}

        Double Click Element                                                                      ${device_name_xpath}
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                                1
    Log                                                                                           Tabs Orientation is: Horizontal
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    
    #Step 6 - Check Cascade at beginning of solution and after removing auto tiling.
    Set Auto Tile                                                                                 vertical    on=${False}
    Set Auto Tile                                                                                 horizontal    on=${False}
    
    Scroll Project Explorer Container   
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    #Step 7 - Check close all after multiple times.
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

    #Step 8 - Check difty state for all 5 operations.
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log    The window title is: ${title}
    
    #Step 9 - Switch from Auto tile vertical to Auto tile horizontal multiple times
    Set Auto Tile                                                                                 vertical    on=${True}
    
    Scroll Project Explorer Container   
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}
        
        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                                1
    Log                                                                                           Tabs Orientation is: Verical
    Click Element                                                                                 xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]

    Set Auto Tile                                                                                 horizontal    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                                1
    Log                                                                                           Tabs Orientation is: Horizontal
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 10 - Uncheck Auto tile vertical / Auto Horizontal and check back multiple times
    Set Auto Tile                                                                                 vertical    on=${False}
    Set Auto Tile                                                                                 horizontal    on=${False}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    #Step 11 - Check for restart solution when auto tile vertical/ auto horizontal is applied
    
    #Step 12 - Check for restart solution when auto tile vertical/ auto horizontal is not applied.
      
    #Step 13 - Apply Auto tile vertical for atleast 7 tiles and change to tile horizontal
    Set Auto Tile                                                                                 vertical    on=${True}
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                                1
    Log                                                                                           Tabs Orientation is: Verical
    
    Set Auto Tile                                                                                 horizontal    on=${True}
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                                1
    Log                                                                                           Tabs Orientation is: Horizontal
    
    #Step 14 - Add two more tiles
    Add Modules                                                                                   @{MODULE_LIST}
    FOR                                                                                           ${logic_name}        IN        @{MODULE_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    #Step 15 - Remove auto tile vertical, and add 2 more tiles
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 16 - Apply Auto tile horizontal for atleast 7 tiles and change to tile vertical
    # On macOS, leaving an already-checked option untouched (menu left open) left the symbols untiled.
    Reapply Auto Tile Option                                                                      Horizontal
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                                1
    Log                                                                                           Tabs Orientation is: Horizontal
    
    Set Auto Tile                                                                                 vertical    on=${True}
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                                1
    Log                                                                                           Tabs Orientation is: Verical
    
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 17 - Add two more tiles
    Add Modules                                                                                   @{MODULE_LIST_1}
    FOR                                                                                           ${logic_name}        IN        @{MODULE_LIST_1}
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Double Click Element                                                                      ${logic_name_xpath}
    END
    
    #Step 18 - Remove auto tile horizontal, and add 2 more tiles
    Click Element                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Check EULA File Exists in the system
    Check EULA File Exists

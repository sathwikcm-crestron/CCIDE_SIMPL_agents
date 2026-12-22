*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
&{CONTROL_1}                                                                                 component=dpad         left=20    top=20      name=Dpad
&{CONTROL_2}                                                                                 component=toggle       left=300   top=50      name=Toggle

@{CONTROL_LIST}                                                                              &{CONTROL_1}
...                                                                                          &{CONTROL_2}

@{LOGIC_LIST}                                                                                Analog Preset
...                                                                                          Buffer
...                                                                                          Delay

@{DEVICE_LIST}                                                                               TSW-1070
...                                                                                          XPanel
...                                                                                          CEN-RGBHV12x8 (Cresnet)

@{MODULE_NAMES}                                                                              Analog to Digital Pulses (2 digits) v1.1 (cm)           

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4851
${PROJECT_NAME}                                                                              CONSIM_4851

${UI_PROJ_1}                                                                                 ui_proj_1
${UI_PAGE_1}                                                                                 page1
${TOAST_MSG_1}                                                                               A new contract file has been created

** Test Cases ***
Close Detail
    [Tags]                                                                                   regression    application_operation    vm1    run4    tag4
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Launch SIMPL Windows and create a new solution with a SIMPL Project, filling in all required project details.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    2s

    #Step 2 - Navigate to the device section . In the device selection dialog under programming, locate and select TSW-1070, Xpanel, CEN-RGBHV12x8(Cresnet).
    # Double-click the selected device to add it to the list of hardware [Add 5 more devices]
    Add Devices                                                                              @{DEVICE_LIST}

    #Step 3 - Navigate to Programming ,add logic and module'[Analog Preset, Analog to Digital Pulses(2 digits) v1.1 (cm), Buffer, Delay]. Double-click the selected 
    # logic and module to add it to the list of programming. Double click on added logic and module to open {Add 2-3 logics and modules each]
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    Add Modules                                                                              @{MODULE_NAMES}
    
    #Step 4 - Configure all four types of signals i.e. digital, analog , serial and ambiguous signal using Ctrl+Shift+H for windows and Command+Shift+B for MAC
    FOR    ${element}    IN    @{DEVICE_LIST}
        ${dev_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${element}
        
        Scrll project Explorer Container Up
        Scroll Element Into View                                                             ${dev_xpath}
        Sleep                                                                                1s
        Click Element                                                                        ${dev_xpath}   
        Sleep                                                                                1s
        Press Configure Shortcut
    Sleep                                                                                    1s    
    END
    
    Scroll Project Explorer Container
    FOR    ${element}    IN    @{LOGIC_LIST}
        ${ele_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${element}
        Sleep                                                                                1s    
        Click Element                                                                        ${ele_xpath}   
        Sleep                                                                                1s
        Press Configure Shortcut
    Sleep                                                                                    1s    
    END
    FOR    ${element}    IN    @{MODULE_NAMES}
        ${ele_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${element}
        Sleep                                                                                1s    
        Click Element                                                                        ${ele_xpath}   
        Sleep                                                                                1s
        Press Configure Shortcut
    Sleep                                                                                    1s    
    END
    
    #Step 5 - Open both logic and module. Arrange the symbols opened in Editors in horizontal view using Tile Horizontal form View
    Set Auto Tile                                                                            horizontal    on=${True}
    
    FOR    ${element}    IN    @{LOGIC_LIST}
        ${name_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${element}
        Wait Until Element Is Visible                                                        ${name_xpath}        10s
        Double Click Element                                                                 ${name_xpath}
        Sleep                                                                                1s
    END
    FOR    ${element}    IN    @{MODULE_NAMES}
       ${name_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${element}
        Wait Until Element Is Visible                                                        ${name_xpath}        10s
        Double Click Element                                                                 ${name_xpath}
        Sleep                                                                                1s
    END
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                               ${aria_orientation}    vertical                                                                                1
    Log                                                                                      Tabs Orientation is: Horizontal
    Sleep                                                                                    1s
    
    #Step 6 - Check the applications focus
    ${name_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Delay
    Double Click Element                                                                     ${name_xpath}
    Select Signal On A Logic                                                                 Delay        I1L1
    Sleep                                                                                    1s
        
    #Step 7 - Use keyboard shortcut Ctrl+F4 /Command+F4 on any 1 of the open symbol[one of each logic/module/device] in Editors
    ${count}=    Get Element Count                                                           ${CCIDE_Locators}[Editors][unpinned_header]
    Should Be Equal As Integers                                                              ${count}    4
    Press Close Detail Shortcut                                                              ${name_xpath}
    Sleep                                                                                    1s
    ${after_count}=    Get Element Count                                                     ${CCIDE_Locators}[Editors][unpinned_header]
    # Should Be Equal As Integers                                                              ${after_count}    3
    
    #Step 8 - Right click and check the 'Close Detail' in context menu is present and functionality of the close detail[Check all logic/module/device ] in Editors.
    ${name_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Buffer
    Double Click Element                                                                     ${name_xpath}
    Sleep                                                                                    1s
    Select Signal Field in a Logic or in a Module                                            Buffer        I1L1
    Sleep                                                                                    1s
    ${sig_selected_xpath}                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_for_logic]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Buffer
        
    Open Context Menu                                                                        ${sig_selected_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                      timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][close_detail]
    ...                                                                                      timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][close_detail]
    Sleep                                                                                    1s
    ${after_count}=    Get Element Count                                                     ${CCIDE_Locators}[Editors][unpinned_header]
    # Should Be Equal As Integers                                                              ${after_count}    2
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep                                                                                    1s
        
    #Step 9 - Create a UI Project in the same solution with multiple components with multiple contracts enabled.
    Create UI Project And Add Page                                                           ${UI_PROJ_1}        ${UI_PAGE_1}
    Drag and Drop Components                                                                 @{CONTROL_LIST}
    Sleep                                                                                    1s
    Click On Save in ToolBar Menu
    Sleep                                                                                    0.2s
    ${notify_path}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=${TOAST_MSG_1}
    Wait Until Element Is Visible                                                            ${notify_path}          timeout=5s
    
    #Step 10 - In SIMPL project, click on TSW-1070 device in programming tree and in Properties grid > UI Project > In Solution Project : Select the UI Project 
    # that was just created. Verify GUI Extenders are added under the device TSW-1070. and open th edevice
    ${solution_title_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][project_tab_title]
    ...    replacing_value={project}    new_value=${SOLUTION_NAME}
    Click Element                                                                            ${solution_title_xpath}
    Sleep                                                                                    1s
    
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    1s
    Click Element                                                                            ${device_name_xpath}
    Sleep                                                                                    1s
    Select From List By Label                                                                id=UIProjectSolutionProjectId        ${UI_PROJ_1}
    Sleep                                                                                    2s
    Capture Page Screenshot
    Sleep                                                                                    1s
    Click On Save in ToolBar Menu
    Sleep                                                                                    0.2s
    
    #Step 11 - Try to close the opened symbol via shortcut i.e. Ctrl+F4.
    Select Signal Field in a Logic or in a Module                                            TSW-1070        I1L1
    Sleep                                                                                    1s
    
    ${count}=    Get Element Count                                                           ${CCIDE_Locators}[Editors][unpinned_header]
    Should Be Equal As Integers                                                              ${count}    1
    Press Close Detail Shortcut
    Sleep                                                                                    1s
    ${after_count}=    Get Element Count                                                     ${CCIDE_Locators}[Editors][unpinned_header]
    # Should Be Equal As Integers                                                              ${after_count}    0
    
    #Step 12 - Open again and try to close from right click option 'Close Detail'.
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    1s
    Select Signal Field in a Logic or in a Module                                            TSW-1070        I1L1
    Sleep                                                                                    1s
    ${sig_selected_xpath}                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_for_logic]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
        
    Open Context Menu                                                                        ${sig_selected_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                      timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][close_detail]
    ...                                                                                      timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][close_detail]
    Sleep                                                                                    1s
    ${after_count}=    Get Element Count                                                     ${CCIDE_Locators}[Editors][unpinned_header]
    # Should Be Equal As Integers                                                              ${after_count}    2
    
    #Step 13 - Open 'Logic/module with parameters', and check close detail are available on both signal and parameter right click.
    ${ele_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset
    Double Click Element                                                                     ${ele_xpath}
    
    Select Signal Field in a Logic or in a Module                                            Analog Preset        I1L1
    Sleep                                                                                    1s
    ${sig_selected_xpath}                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_for_logic]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset
        
    Open Context Menu                                                                        ${sig_selected_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                      timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][close_detail]
    ...                                                                                      timeout=10s

    Select Signal Field in a Logic or in a Module                                            Analog Preset        P2
    Sleep                                                                                    1s
    ${sig_selected_xpath}                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_for_logic]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset
        
    Open Context Menu                                                                        ${sig_selected_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                      timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][close_detail]
    ...                                                                                      timeout=10s
        
    #Step 14 - Use shortcut and right click Outside Editors when focus is on aplication menu and project tree.
    ${name_xpath}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset
    Open Context Menu                                                                        ${name_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                      timeout=10s
    Close Device Logic Module
    Sleep                                                                                    1s
    
    #Step 15 - Editor is open, but no detail view is selected or focused.
    Double Click Element                                                                     ${ele_xpath}
    Sleep                                                                                    1s
    Open Context Menu                                                                        ${name_xpath}
    Sleep                                                                                    1s
    Wait Until Element Is Not Visible                                                        ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                      timeout=10s
    Close Device Logic Module
    
    #Step 16 - Try to close already closed symbol and then try closing multiple times.
    ${tab_count_before}=                                                                      Get Element Count    ${CCIDE_Locators}[Editors][unpinned_header]
    Should Be Equal As Integers                                                              ${tab_count_before}    0

    Press Close Detail Shortcut
    Sleep                                                                                    1s
    ${tab_count_after}=                                                                       Get Element Count    ${CCIDE_Locators}[Editors][unpinned_header]
    Should Be Equal As Integers                                                              ${tab_count_after}    0

    Double Click Element                                                                     ${ele_xpath}
    Sleep                                                                                    1s
    FOR    ${i}    IN RANGE    1    4
        Press Close Detail Shortcut
        Sleep                                                                                0.5s
    END
    ${tab_count_after_multi}=                                                                Get Element Count    ${CCIDE_Locators}[Editors][unpinned_header]
    Should Be Equal As Integers                                                              ${tab_count_after_multi}    0
    
    #Step 17 - Try closing the symbol when 1 of the signal is in edit mode.
    Double Click Element                                                                     ${ele_xpath}
    Sleep                                                                                    1s
    Select Signal Field in a Logic or in a Module                                            Analog Preset        I1L1
    Sleep                                                                                    1s
    ${sig_selected_xpath}                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_for_logic]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Analog Preset
    Double Click Element                                                                     ${sig_selected_xpath}
    ${inline_editor_open}=                                                                   Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[signals][inline_signal_editor]
    IF                                                                                        ${inline_editor_open}==True
        SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[signals][inline_signal_editor]    ESCAPE
    END
    Press Close Detail Shortcut
    Sleep                                                                                    1s
    ${tab_count_after_edit}=                                                                 Get Element Count    ${CCIDE_Locators}[Editors][unpinned_header]
    Should Be Equal As Integers                                                              ${tab_count_after_edit}    0
    
    #Step 18 - Try to close when editing in property grid [like comments]
    Double Click Element                                                                     ${ele_xpath}
    Sleep                                                                                    1s
    Click Element                                                                            ${ele_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[properties][comment]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[properties][comment]
    Clear Element Text                                                                       ${CCIDE_Locators}[properties][comment]
    Input Text                                                                               ${CCIDE_Locators}[properties][comment]    close detail comment check
    Press Close Detail Shortcut
    Sleep                                                                                    1s
    ${tab_count_final}=                                                                      Get Element Count    ${CCIDE_Locators}[Editors][unpinned_header]
    Should Be Equal As Integers                                                              ${tab_count_final}    1
    

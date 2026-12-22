*** Settings ***

Resource                                                                                     Resources/Helper/Helpers.robot




*** Variables ***
@{LOGIC_LIST}                                                                                Analog Buffer    
...                                                                                          Memory Interlock    
...                                                                                          Analog Initialize

@{DEVICE_LIST}                                                                               TSW-1070    
...                                                                                          TSW-1060   

@{MODULE_NAMES}                                                                              1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                                          50 Button Sequencer v2 (cm)

@{MODULE_SUB_TYPES}                                                                          Analog Increment with Variable Limits (cm)
...                                                                                          Analog to Digital Pulses (2 digits) v1.1 (cm)   

@{MODULE_ALL_CATEGORY}                                                                       12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)

@{MODULE_CATEGORY_1}                                                                         AADS Front Panel XM Tuner GUI Interface v2.0 (cm)
...                                                                                          APAD XM Tuner GUI Interface (AADS-XM) v2.0 (cm)

@{MODULE_CATEGORY_2}                                                                         AADS Front Panel AAS GUI Interface v1 (cm)
...                                                                                          AADS Front Panel AMFM Tuner GUI Interface v1 (cm)

@{MODULE_CATEGORY_3}                                                                         12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)

${SOURCE_ELEMENT}          //*[contains(text(), '{name}')]
${TARGET_ELEMENT_ID}      //*[contains(text(), 'Programming')]

*** Test Cases ***

Program Mgr Library With Module Support

    [Tags]                                                                                   regression    panes    vm2    run1    known_failure_2026_09_25    tag3


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system MC4.

    Custom Create SIMPLE Solution                                                            sol_name=prgmgr
    ...                                                                                      proj_name=prgmgr
    ...                                                                                      content_type=MC4
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s

    #Step 2 - Restore deault layout, go to programming

    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                    3s

    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Sleep                                                                                    3s
    Wait Until Element Is Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][view][programming]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][programming]
    Sleep                                                                                    3s
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][all]
    Sleep                                                                                    3s
    
    #Step 3 - Check programming for logic and modules.

    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][logic]
    Sleep                                                                                    3s

    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][modules]
    Sleep                                                                                    3s

    #Step 4 - Check modules can be dragged and dropped to Programming
    #Add Modules                                                                            @{MODULE_NAMES}
    FOR         ${mod_name}        IN        @{MODULE_NAMES}
        Search Module                                                                        ${mod_name}
        Sleep                                                                                3s
        ${SOURCE_ELEMENT_ID}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${SOURCE_ELEMENT}
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${mod_name}

        ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
        Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
        Sleep  5s
        Capture Page Screenshot
        Sleep  5s
    END
    #Step 5 - Check it has 3 groups, SDK, User and Project
    
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Sleep                                                                                    5s
    Wait Until Element Is Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][view][programming]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][programming]

    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][modules]
    Sleep                                                                                    5s
    Click Element                                                                            ${CCIDE_Locators}[programming][modules]

    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][sdk]
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][user]
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][local]
    Sleep                                                                                    5s
    
    #Step 6 - Check group, User and Project are disabled.
    # Element Should Be Visible                                                                ${CCIDE_Locators}[programming][user_disabled]
    # Element Should Be Visible                                                                ${CCIDE_Locators}[programming][project_disabled]
    Sleep                                                                                    5s

    #Step 7 - Check SDK is subdivided in 3 subgroups SIMPL, SIMPL + and .Net
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][simpl]
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][simpleplus]
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][net]
    Sleep                                                                                    5s

    #Step 8 - Check Simpl+ and .Net are disabled.
    #Element Should Be Visible                                                                ${CCIDE_Locators}[programming][simpleplus_disabled]
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][net_disabled]
    Sleep                                                                                    5s

    #Step 9 - Check Modules can be dragged and dropped from subgroups.
    Add Modules from Category                                                                @{MODULE_SUB_TYPES}
    
    #Step 10 - Check Module can be seleted from All categories
    Add Modules                                                                              @{MODULE_ALL_CATEGORY}

    #Step 11 - Check Module can be seleted from random individual category1
    Add Modules from Category                                                                @{MODULE_CATEGORY_1}

    #Step 12 - Check Module can be seleted from random individual category2
    Add Modules from Category                                                                @{MODULE_CATEGORY_2}

    #Step 13 - Check Module can be seleted from random individual category3
    Add Modules from Category                                                                @{MODULE_CATEGORY_3}

    #Step 14 - Add few modules by drag and drop, add few devices and logics
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Sleep                                                                                    2s
    Wait Until Element Is Visible
    ...                                                                                      xpath:${CCIDE_Locators}[menu][view][programming]
    ...                                                                                      timeout=2s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][programming]
    Wait Until Element Is Visible
    ...                                                                                      xpath:${CCIDE_Locators}[programming][logic]
    ...                                                                                      timeout=2s
    Click Element                                                                            ${CCIDE_Locators}[programming][logic]

    #FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    #END

    Add Devices                                                                              @{DEVICE_LIST}

    #Step 15 - Check signals can be dragged and droped from device to modules
    Wait Until Element Is Visible    (//igc-dockmanager)[1]//div[@id='solution-explorer-pane']//div[@class='project-details-visible']//li//div[contains(@id,'Hardware')]    timeout=10s
    SeleniumLibrary.Click Element    (//igc-dockmanager)[1]//div[@id='solution-explorer-pane']//div[@class='project-details-visible']//li//div[contains(@id,'Hardware')]
    Sleep  1s
    Scroll Element Into View         (//igc-dockmanager)[1]//div[@id='solution-explorer-pane']//div[@class='project-details-visible']//li//div[@id='Programming']
    SeleniumLibrary.Click Element    (//igc-dockmanager)[1]//div[@id='solution-explorer-pane']//div[@class='project-details-visible']//li//div[@id='Programming']
    
    Log    Will do DnD now    console=yes
    
    Sleep                                                                                    2s
    ${stat}=                                                                                 Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    Drag and Drop Signal from Device/Logic/Module to Device/Logic/Module                     TSW-1070        
    ...                                                                                      1Beyond AutoTracker_IV-CAMA3_v1.0      
    ...                                                                                      I1L1        
    ...                                                                                      I1L1     
    
    Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 16 - Check signals can be dragged and droped from logic to modules
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'!='Darwin'
        Drag and Drop Signal from Device/Logic/Module to Device/Logic/Module                     Analog Buffer        
        ...                                                                                      50 Button Sequencer v2 (cm)        
        ...                                                                                      I1L1        
        ...                                                                                      I1L1
    
        Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    #Step 17 - Check signals can be dragged and droped from one module to another modules
        Drag and Drop Signal from Device/Logic/Module to Device/Logic/Module                     Analog Increment with Variable        
        ...                                                                                      12-button Numeric Keypad       
        ...                                                                                      I1L1        
        ...                                                                                      I1L1 
    
        Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    
    #Step 18 - Check signals can be dragged and droped within same module
    
        Drag and Drop Signal from Device/Logic/Module to Device/Logic/Module                     12-Button Keypad GUI Interface        
        ...                                                                                      12-Button Keypad GUI Interface       
        ...                                                                                      I1L1        
        ...                                                                                      I1L3 
    
        Click Element                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    END
    
    #Step 19 - Check module signals can be deleted with delete

    Scroll Element Into View                                                                 xpath://div[contains(@id,'AADS Front Panel AAS GUI')]

    Click Element                                                                            xpath://div[contains(@id,'AADS Front Panel AAS GUI')]

    SeleniumLibrary.Press Keys                                                                               xpath://div[contains(@id,'AADS Front Panel AAS GUI')]    DELETE

    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]          timeout=10s

    Click Element                                                                            ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    
    #Step 20 - Double click on any module.
    Scroll Element Into View                                                                 xpath://div[contains(@id,'12-button Numeric Keypad v1.1 (cm)')]

    Double Click Element                                                                     xpath://div[contains(@id,'12-button Numeric Keypad v1.1 (cm)')]
    
    #Click Element                                                                            ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    #Check EULA File Exists in the system
    Check EULA File Exists

*** Settings ***
Resource                                                                                          Resources/Keywords/SetWatchOnAllSignals.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Analog Compare 
...                                                                                               Interlock
...                                                                                               Toggle

@{LOGIC_LIST_1}                                                                                   Analog 
...                                                                                               Interlock
...                                                                                               Toggle

@{MODULE_NAMES}                                                                                   Animator v1.1 (cm)
...                                                                                               Adagio (ADMS) OSD Navigation v1.0 (cm)            

${CONTROL_SYSTEM}                                                                                 CP4
${SOLUTION_NAME}                                                                                  CONSIM_3981
${PROJECT_NAME}                                                                                   CONSIM_3981

${ANALOG_COMPARE_XAPTH}                                                                           //div[contains(@id,'Analog')]
${ANALOG_COMPARE_DETAIL_XAPTH}                                                                    //div[contains(@title,'Analog')]
${INTERLOCK_XAPTH}                                                                                //div[contains(@id,'Interlock')]
${INTERLOCK_DETAIL_XAPTH}                                                                         //div[contains(@title,'Interlock')]
${TSW_1070_DETAIL_XAPTH}                                                                          //div[contains(@title,'TSW-1070')]
${ANIMTOR_XAPTH}                                                                                  //div[contains(@id,'Animator v1.1 (cm)')]
${ANIMTOR_DETAIL_XAPTH}                                                                           //div[contains(@title,'Animator v1.1 (cm)')]
${ADAGIO_XAPTH}                                                                                   //div[contains(@id,'Adagio (ADMS)')]
${ADAGIO_DETAIL_XAPTH}                                                                            //div[contains(@title,'Adagio (ADMS)')]

*** Test Cases ***

Show Details For Logic Module And Device

    [Tags]                                                                                        regression    right_click_support    vm1    run4    tag6


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 -Create a simple program in Construct with CP4 on Windows or Mac

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - Add logic, device, and module symbols to Project Tree 
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    Add Modules                                                                                   @{MODULE_NAMES}
    
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    
    Add Device                                                                                    TSW-1070        1
    Sleep                                                                                         1s
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    #Step 3 - Use context menu 'Show Detail' on logic
    Scroll Element Into View                                                                      ${ANALOG_COMPARE_XAPTH}
    Click Element                                                                                 locator=xpath:${ANALOG_COMPARE_XAPTH}
    Sleep                                                                                         1s
    Open Context Menu                                                                             xpath:${ANALOG_COMPARE_XAPTH}
    Sleep                                                                                         1s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                         1s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Wait Until Element Is Visible                                                                 xpath:${ANALOG_COMPARE_DETAIL_XAPTH}
    ...                                                                                           timeout=10s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    #Step 4 - Use context menu 'Show Detail' on device
    Scroll Element Into View                                                                      ${CCIDE_Locators}[devices][tsw1070device]
    Click Element                                                                                 locator=xpath:${CCIDE_Locators}[devices][tsw1070device]
    Sleep                                                                                         3s
    Open Context Menu                                                                             xpath:${CCIDE_Locators}[devices][tsw1070device]
    Sleep                                                                                         3s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Wait Until Element Is Visible                                                                 xpath:${TSW_1070_DETAIL_XAPTH}
    ...                                                                                           timeout=5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    #Step 5 - Use context menu 'Show Detail' on module
    Scroll Element Into View                                                                      ${ANIMTOR_XAPTH}
    Click Element                                                                                 locator=xpath:${ANIMTOR_XAPTH}
    Sleep                                                                                         3s
    Open Context Menu                                                                             xpath:${ANIMTOR_XAPTH}
    Sleep                                                                                         3s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Wait Until Element Is Visible                                                                 xpath:${ANIMTOR_DETAIL_XAPTH}
    ...                                                                                           timeout=5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END
    
    #Step 6 - Repeat show detail for each symbol multiple times
    Scroll Element Into View                                                                      ${INTERLOCK_XAPTH}
    Click Element                                                                                 locator=xpath:${INTERLOCK_XAPTH}
    Sleep                                                                                         3s
    Open Context Menu                                                                             xpath:${INTERLOCK_XAPTH}
    Sleep                                                                                         3s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Wait Until Element Is Visible                                                                 xpath:${INTERLOCK_DETAIL_XAPTH}
    ...                                                                                           timeout=5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    Scroll Element Into View                                                                      ${ADAGIO_XAPTH} 
    Click Element                                                                                 locator=xpath:${ADAGIO_XAPTH} 
    Sleep                                                                                         3s
    Open Context Menu                                                                             xpath:${ADAGIO_XAPTH} 
    Sleep                                                                                         3s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Wait Until Element Is Visible                                                                 xpath:${ADAGIO_DETAIL_XAPTH}
    ...                                                                                           timeout=5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END
    
    
    #Step 7 - Delete and add modules again and check show detail
   
    FOR                                                                                           ${mod_name}        IN        @{MODULE_NAMES}
        Click Element                                                                             //div[contains(@id,'${mod_name}')]
        Sleep                                                                                     3s
        SeleniumLibrary.Press Keys                                                                                //div[contains(@id,'${mod_name}')]     DELETE
        Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]          timeout=10s
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Sleep                                                                                     3s
    END
    
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         2s
    Add Modules                                                                                   @{MODULE_NAMES}
    
    FOR                                                                                           ${mod_name}        IN        @{MODULE_NAMES}
        Scroll Element Into View                                                                  //div[contains(@id,'${mod_name}')] 
        Click Element                                                                             locator=xpath://div[contains(@id,'${mod_name}')] 
        Sleep                                                                                     3s
        Open Context Menu                                                                         xpath://div[contains(@id,'${mod_name}')] 
        Sleep                                                                                     3s 
        Wait Until Element Is Visible                                                             ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                     3s
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Wait Until Element Is Visible                                                             //div[contains(@title,'${mod_name}')]
        ...                                                                                       timeout=5s
        ${status}=                                                                                Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                        ${status}==True
            Close Device Logic Module
        END
    END
    
    
    #Step 8 - Check for various tiling in Windows or Mac, tile should correctly focused when show detail is triggered.
    Set Auto Tile                                                                                 horizontal    on=${True}
    Sleep                                                                                         5s 
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
        Double Click Element                                                                      xpath://div[contains(@id,'${logic_name}')]
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    vertical                                                                                1
    Log                                                                                           Tabs Orientation is: Horizontal                 
   
    Click Element                                                                                 xpath:${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Set Auto Tile                                                                                 vertical    on=${True}
    Sleep                                                                                         5s    
    
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
        Double Click Element                                                                      xpath://div[contains(@id,'${logic_name}')]
    END
    
    ${aria_orientation}=    Get Splitter Orientation
    Should Be Equal As Strings                                                                    ${aria_orientation}    horizontal                                                                                1
    Log                                                                                           Tabs Orientation is: Verical
    
    
   #Check EULA File Exists in the system
    Check EULA File Exists

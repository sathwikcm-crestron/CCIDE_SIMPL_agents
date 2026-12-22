*** Settings ***
Resource                                                       Resources/Keywords/CommentOutSymbol.robot



*** Variables ***

@{DEVICE_LIST}                                                        TSW-1070
...                                                                   HZ2-KPCN

@{DEVICE_NAMES_1}                                                     TSW-1070
...                                                                   HZ2-KPCN Button/LED Functions

@{DEVICE_SLOTS}                                                       ${CCIDE_Locators}[devices][slot5_toggle]
...                                                                   ${CCIDE_Locators}[devices][slot4_toggle]


@{LOGIC_LIST}                                                         Serial Send
...                                                                   Analog Non-Volatile Ramp
...                                                                   Analog Initialize
...                                                                   Interlock
...                                                                   Toggle

@{logic_list_1}                                                       Memory Interlock

@{MODULE_LIST}                                                         AccuWater R116 (cm)
#...                                                                    Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
...                                                                    12-button Numeric Keypad v1.1 (cm)
...                                                                    Adcom GTP-602 (cm)
...                                                                    Animator v1.1 (cm)


${CONTROL_SYSTEM}                                                      PRO3.
${SOLUTION_NAME}                                                       CONSIM_3282
${PROJECT_NAME}                                                        CONSIM_3282



*** Test Cases ***

Comment Out Symbol Validation

    [Tags]                                                             regression    application_operation    vm1    run3    tag5
    [Teardown]                                                         Close All Browsers


    Launch CCIDE Application

    Custom Create SIMPLE Solution                                         sol_name=${SOLUTION_NAME}
    ...                                                                   proj_name=${PROJECT_NAME}
    ...                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                   programming_type=Audio_Distribution

    #  Step -2 Add  logics/devices/modules symbol
    #FOR    ${logic_name}    IN    @{LOGIC_LIST}
    Add Logic using Drag and Drop On Target                                 @{LOGIC_LIST}    target_xpath=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    #END
    
    Add Modules on Target                                                   @{MODULE_LIST}    target_xpath=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    Add Devices                                                             @{DEVICE_LIST}
    Sleep    2s
    FOR                                                                     ${device_name}        IN        @{DEVICE_SLOTS}
        ${stat}=                                                            Run Keyword And Return Status
        ...                                                                 Element Should Be Visible
        ...                                                                 ${device_name}
        IF   ${stat}==True
            Click Element                                                   ${device_name}
        END
    END
    
    #Step -3 Give appropritate requred signals names for routed and unrouted signals

    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        ${stat}=                                                                                     Run Keyword And Return Status
        ...                                                                                          Element Should Be Visible
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        IF   ${stat}==True
            Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        END
        ${stat}=                                                                                     Run Keyword And Return Status
        ...                                                                                          Element Should Be Visible
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        IF   ${stat}==True
            Double Click Element                                                                     ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        END
        Complete Logics/Modules on Project Tree    name=${logic_name}
    END

    FOR    ${module_name}    IN    @{MODULE_LIST}
        Complete Logics/Modules on Project Tree    name=${module_name}
    END
    
    # #Step -4 Check comment out with right click menu on Project tree for logic/device/modules symbol
    # # Check comment out symbol for all 3 types of unrouted signals
    # # Check comment out symbol operation multiple times on same symbol

    #Toggle Hardware Expand    control_system=PRO3

    FOR    ${device_name}    IN    @{DEVICE_LIST}
            Check comment out with right click menu on Project tree    name=${device_name}

            Sleep    5s
            # Check toggle of comment out symbol in second time operation on same symbol.
            Check comment out with right click menu on Project tree    name=${device_name}
    END

    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        Scroll Project Explorer Container
        ${stat}=                                                                                     Run Keyword And Return Status
        ...                                                                                          Element Should Be Visible
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        IF   ${stat}==True
            Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        END
        Check comment out with right click menu on Project tree    name=${logic_name}

        Sleep    5s
        # Check toggle of comment out symbol in second time operation on same symbol.
        Check comment out with right click menu on Project tree    name=${logic_name}
    END

    FOR    ${module_name}    IN    @{LOGIC_LIST}
            Check comment out with right click menu on Project tree    name=${module_name}

            Sleep    5s
            # Check toggle of comment out symbol in second time operation on same symbol.
            Check comment out with right click menu on Project tree    name=${module_name}
    END

    # # # Step -5 Check comment out with right click menu on detail view for logic/device/modules symbol
    # # # Check comment out symbol for all 3 types of unrouted signals
    # # # Check comment out symbol operation multiple times on same symbol

    #Toggle Hardware Expand    control_system=PRO3

    FOR    ${device_name}    IN     @{DEVICE_NAMES_1}
        Check comment out with right click menu on detail view    name=${device_name}    signal_side=I1L1

        Sleep    5s
        # Check toggle of comment out symbol in second time operation on same symbol.
        Check comment out with right click menu on detail view    name=${device_name}    signal_side=I1L1
    END


    FOR    ${logic_name}    IN     @{LOGIC_LIST}
        Check comment out with right click menu on detail view    name=${logic_name}    signal_side=I1L1

        Sleep    5s
        # Check toggle of comment out symbol in second time operation on same symbol.
        Check comment out with right click menu on detail view    name=${logic_name}    signal_side=I1L1
    END


    FOR    ${module_name}    IN     @{MODULE_LIST}
        Check comment out with right click menu on detail view    name=${module_name}    signal_side=I1L1

        Sleep    5s
        # Check toggle of comment out symbol in second time operation on same symbol.
        Check comment out with right click menu on detail view    name=${module_name}    signal_side=I1L1
    END
    
    # # Step-9 Check comment out symbol when you modify symbol and do comment out, changes should not apply


    #Toggle Hardware Expand    control_system=PRO3

    FOR    ${device_name}    IN     @{DEVICE_NAMES_1}
        Check comment out symbol when you modify symbol and do comment out   name=${device_name}    signal_side=I1L1    signal_name=AB
    END


    FOR    ${logic_name}    IN     @{LOGIC_LIST}
        Check comment out symbol when you modify symbol and do comment out    name=${logic_name}    signal_side=I1L1    signal_name=AB
    END


    FOR    ${module_name}    IN     @{MODULE_LIST}
        Check comment out symbol when you modify symbol and do comment out    name=${module_name}    signal_side=I1L1    signal_name=AB
    END


    # Step -10 Check comment out symbol without saving solution
    

    Compiling the project                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]

    Check Console Output Finished           ${project_name}

    Sleep    5s

    Click Element    dom:${CCIDE_ShadowRoot}[close_pane_build_output]

    # # Step -11 Check comment out symbol after saving solution
    # Check in runtime working of all 3 types joins for logic/device/modules symbol after comment out

    Click On Save in ToolBar Menu

    Compiling the project                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]

    Check Console Output Finished           ${project_name}

    Sleep    5s

    Click Element    dom:${CCIDE_ShadowRoot}[close_pane_build_output]

    # step-12 Check in runtime working of all 3 types joins for logic/device/modules symbol before comment out

    Compiling the project                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]

    # Check Console Output Finished           ${project_name}
    
    Sleep    5s

    Click Element    dom:${CCIDE_ShadowRoot}[close_pane_build_output]

    # step -13 Check in runtime working of all 3 types joins for logic/device/modules symbol after comment out

    #Toggle Hardware Expand    control_system=PRO3

    FOR    ${device_name}    IN    @{DEVICE_NAMES_1}
        Check comment out with right click menu on Project tree    name=${device_name}
    END

    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        ${stat}=                                                                                     Run Keyword And Return Status
        ...                                                                                          Element Should Be Visible
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        IF   ${stat}==True
            Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        END
        Check comment out with right click menu on Project tree    name=${logic_name}
    END

    FOR    ${module_name}    IN    @{LOGIC_LIST}
        Check comment out with right click menu on Project tree    name=${module_name}
    END


    Compiling the project                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]

    Check Console Output Finished           ${project_name}

     Sleep    5s

    Click Element    dom:${CCIDE_ShadowRoot}[close_pane_build_output]


    # Check comment out symbol when 1 parent and multiple symbols are there, parent is commented and all chidren are commented.
    Add Folder Using ALT+S                     host_name=Programming

    Add Logic using Drag and Drop On Target    @{logic_list_1}    target_xpath=//div[contains(@id,': New Subsystem')]

    Check comment out with right click menu on Project tree    name=New Subsystem

    ${number_of_children_xpath}=                             Custom Dynamically Change the XPath
        ...                                                      ${CCIDE_Locators}[solution_explorer][programming][sub_folder][number_of_subfolders]
        ...                                                      replacing_value={device_name}
        ...                                                      new_value=New Subsystem      

    ${count}=    Get Element Count    locator=${number_of_children_xpath}

    FOR    ${i}    IN RANGE    ${count}
        ${xpath}=     Set Variable   ${number_of_children_xpath}[${i}]//span[contains(@title,'Symbol is commented out.')]
        Wait Until Element Is Visible    locator=${xpath}    timeout=10s
    END
    



    # Check comment out symbol when 1 parent and multiple symbols are there, parent is uncommented and all chidren are commented.
    Check comment out with right click menu on Project tree    name=New Subsystem

    ${number_of_children_xpath}=                             Custom Dynamically Change the XPath
        ...                                                      ${CCIDE_Locators}[solution_explorer][programming][sub_folder][number_of_subfolders]
        ...                                                      replacing_value={device_name}
        ...                                                      new_value=New Subsystem      

    ${count}=    Get Element Count    locator=${number_of_children_xpath}

    FOR    ${i}    IN RANGE    ${count}
        ${xpath}=     Set Variable   ${number_of_children_xpath}[${i}]//span[contains(@title,'Symbol is commented out.')]
        Wait Until Element Is Not Visible    locator=${xpath}    timeout=10s
    END

    # Check comment out symbol when 1 parent and multiple symbols are there, parent is uncommented and all children are not commented.
    # Check comment out symbol when 1 parent and multiple symbols are there, parent is uncommented and few children are commented.

    #Check EULA File Exists in the system
    Check EULA File Exists




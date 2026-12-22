*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                                 CP4
${SOLUTION_NAME}                                                                                  CONSIM_4618
${PROJECT_NAME}                                                                                   CONSIM_4618

*** Test Cases ***
Addition Of Third Party IR Devices

    [Tags]                                                                                        regression    hardware    vm1    run1    tag2


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL Project with CP4 Hardware.

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution

    #Step 2 - Open the devices pane and verify the 3rd party is option is visible and design is similar to that of the Crestron option.
    Wait Until Element Is Visible                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Click Element                                                                                 dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                         1s
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][third_party_label]    10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][third_library]    10s
    
    #Step 3 - Verify the filter field is present down below the 3rd party option and editable.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][filter]    10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    TSW-1070
    Sleep                                                                                         1s
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=TSW-1070
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    10s
    Clear Element Text                                                                            ${CCIDE_Locators}[devices][search_box]
    Sleep                                                                                         1s
    
    #Step 4 - Verify Show drivers from is present and with that only SDK Option is highlighted.
    Click Element                                                                                 ${CCIDE_Locators}[devices][third_library]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[programming][show_driver_from]    10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[programming][sdk]    10s
    
    #Step 5 - Verify the "Group By" option is present with options for type and manufacturer.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][group_by]    10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][type]    10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][manufacturer]    10s
    
    #Step 6 - Verify the "Control Method" is present or not.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][control_method]    10s
    
    #Step 7 - Verify inside the subfolders in the list of devices, They have the standard device icon or not.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][folder_icon]    10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][device_list]    10s
    

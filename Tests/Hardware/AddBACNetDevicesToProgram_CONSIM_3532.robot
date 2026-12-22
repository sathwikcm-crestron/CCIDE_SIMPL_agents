*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                                 PRO4
${SOLUTION_NAME}                                                                                  CONSIM_3532
${PROJECT_NAME}                                                                                   CONSIM_3532

*** Test Cases ***
Add BAC Net Device

    [Tags]                                                                                        regression    hardware    vm2    run1    tag4


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system PRO4 in Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    #Step 2 - Check BACnet card is visible in Device library
    #Step 3 - Check BACnet card can be added in hardware from device library with drag and drop
    
    Add Device                                                                                    device_name=BACnet v1.0    num=0
    # ${status_input}=        Run Keyword And Return Status
    # ...                     Element Should Be Visible                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    # IF    ${status_input}==$True
    #     Click Element                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_down]
    #     Sleep                                                                                     5s    
    # END        
    
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][bacnet_1.0_device_slot]  
    ...                                                                                           timeout=10s
    
    #Step 4 - Check BACnet card can be added in hardware from device library with double click
    Search Device                                                                                 C2I-REMOTE-BACNET-DEVICE v1.0
    ${bacnet_source_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=C2I-REMOTE-BACNET-DEVICE v1.0
    Wait Until Element Is Visible    ${bacnet_source_xpath}    timeout=10s
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][hardware][bacnet_remote_device_drop_target]    timeout=10s
    Execute DragNDrop Or Fail    ${bacnet_source_xpath}    ${CCIDE_Locators}[solution_explorer][hardware][bacnet_remote_device_drop_target]
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s               
    
    #Add Device                                                                                    device_name=C2I-REMOTE-BACNET-DEVICE v1.0    num=0
    #Step 5 - Check slots are added when BACnet card is added.
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][bacnet_host_device_slot]    timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][bacnet_remote_device_slot]    timeout=10s
    
    #Step 6 - Check available objects in BACnet card property grid
    Click Element                                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][bacnet_1.0_device_slot] 
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][bacnet_objects]    timeout=10s
    #Step 7 - Check available objects number get changed is when BACnet device is added or removed
    ${status}=                                                                                    SeleniumLibrary.Get Text    xpath:${CCIDE_Locators}[solution_explorer][hardware][bacnet_objects_count]
    #Step 8 - Check various Hosted BACnet devices can be added.
    Add Device                                                                                    device_name=Hosted Analog Input Object        num=0
    #Step 9 - Check various Hosted Analog Input Object can be added.
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][hosted_analog_input_object]    timeout=10s
    #Step 10 - Check various Hosted Analog Value Object can be added.
    Add Device                                                                                    device_name=Hosted Analog Value Object        num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][hosted_analog_value_object]    timeout=10s
    #Step 11 - Check various Binary Input Object can be added.
    Add Device                                                                                    device_name=Hosted Binary Input Object        num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][hosted_binary_input_object]    timeout=10s
    
    #Step 12 - Check various Binary Value Object can be added.
    Add Device                                                                                    device_name=Hosted Binary Value Object       num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][hosted_binary_value_object]    timeout=10s
    
    #Step 13 - Check various Multistate Input Object can be added.
    Add Device                                                                                    device_name=Hosted Multistate Input Object       num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][hosted_multistate_input_object]    timeout=10s
      
    #Step 14 - Check various Multistate value Object can be added.
    Add Device                                                                                    device_name=Hosted Multistate Value Object       num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][hosted_multistate_value_object]    timeout=10s
    
    #Step 15 - Check various Hosted Remote devices can be added.
    Add Device                                                                                    device_name=C2I-REMOTE-BACNET-DEVICE v1.0       num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][c2i_remote_bacnet_device]    timeout=10s
    
    #Step 16 - Check Bacnet devices are saved after closing and reopening of solution multiple times
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]

    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]

    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[save_changes][save_changes_title_text]        timeout=10s
    
    Click Element                                                                                 ${CCIDE_Locators}[save_changes][save_solution] 
    
    Sleep                                                                                         1s
    
    ${reopen_solution}                                                                            Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_create][re_open_solution]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${SOLUTION_NAME}                                                                                   
    
    Wait Until Element Is Visible                                                                 ${reopen_solution}        timeout=10s
    
    Click Element                                                                                 ${reopen_solution}
    
    Wait For SIMPL Program Title                                                                  30s
    
    #Step 17 - Try to compile solution without and with programming
    Sleep                                                                                         1s
    compile the project without any Warnings
    
    #Check EULA File Exists in the system
    Check EULA File Exists

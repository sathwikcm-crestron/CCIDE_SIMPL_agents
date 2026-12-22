*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot



*** Variables ***

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3533
${PROJECT_NAME}                                                                                   CONSIM_3533

*** Test Cases ***
Add RF Device

    [Tags]                                                                                        regression    hardware    vm2    run1    tag3


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system Mc4 in Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    #Step 2 - Check RF Device is visible in Device library
    #Step 3 - Check RF Device can be added in hardware from device library with drag and drop
    Add Device                                                                                    device_name=C2N-IRGW    num=0
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    IF    ${status}==True
        Click Element                                                                             xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_down]
        Sleep                                                                                     5s    
    END        
    
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][slot8_RF_devices]  
    ...                                                                                           timeout=10s
           
    #Step 4 - Check RF Device can be added in hardware from device library with double click
    Add Device                                                                                    device_name=TST-602 (EX)    num=0
    #Step 5 - Check by deleting RF devices.
    Scroll Element Into View                                                                      //div[contains(@id, "C2N-IRGW")]
    Click Element                                                                                 //div[contains(@id, "C2N-IRGW")]

    SeleniumLibrary.Press Keys                                                                    //div[contains(@id, "C2N-IRGW")]    DELETE
    sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
    IF                                                                                            ${status}==True
        Element Should Be Visible                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    
    END
    Sleep                                                                                         3s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot8_RF_device_toggle]
    IF    ${status}==True
        Click Element                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][slot8_RF_device_toggle]
        Sleep                                                                                     5s    
    END        
    Scroll Element Into View                                                                      //div[contains(@id, "TST-602 (EX)")]
    Click Element                                                                                 //div[contains(@id, "TST-602 (EX)")]

    SeleniumLibrary.Press Keys                                                                                    //div[contains(@id, "TST-602 (EX)")]    DELETE
    sleep                                                                                         5s    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
    IF                                                                                            ${status}==True
        Element Should Be Visible                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    
    END
    
    #Step 6 - Check RF device is working fine for MC4 and MC3
    #Step 7 - Check RF device can be added to Ethernet Gateway CEN-GWEXER
    Add Device                                                                                    device_name=CEN-GWEXER    num=0
    
    #Step 8 - Check RF device can be added to Cresnet Gateway C2N-IRGW
    Add Device                                                                                    device_name=C2N-IRGW    num=0 
    #Step 9 - Add and remove multiple RF ID devices directly and through RF gateway.
    Add Device                                                                                    device_name=TST-602 (EX)    num=0
    
    Scroll Element Into View                                                                      //div[contains(@id, "TST-602 (EX)")]
    Click Element                                                                                 //div[contains(@id, "TST-602 (EX)")]

    SeleniumLibrary.Press Keys                                                                                    //div[contains(@id, "TST-602 (EX)")]    DELETE
    sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
    IF                                                                                            ${status}==True
        Element Should Be Visible                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    
    END
    #Step 10 - Check connection RF devices can be added and it blocks multiple RF devices ID
    Add Device                                                                                    device_name=TST-602 (EX)    num=0
    sleep                                                                                         5s
    ${count}=                                                                                     Get Element Count        xpath:${CCIDE_Locators}[solution_explorer][hardware][blocked_slots]
    Should Be True                                                                                ${count} > 2
    ...                                                                                           msg=Expected multiple RF slots to be blocked by TST-602 (EX), found ${count}.
    #Step 11 - Check connection RF devices can be removes and it frees multiple RF devices ID
    Scroll Element Into View                                                                      //div[contains(@id, "TST-602 (EX)")]
    Click Element                                                                                 //div[contains(@id, "TST-602 (EX)")]

    SeleniumLibrary.Press Keys                                                                                    //div[contains(@id, "TST-602 (EX)")]    DELETE
    sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
    IF                                                                                            ${status}==True
        Element Should Be Visible                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    
    END
    sleep                                                                                         5s
    Wait Until Element Is Not Visible                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][blocked_slots]    timeout=10s
    #Step 12 - Check user can add multiple Contiguous RF devices.
    #Step 13 - Check with TST-602 10 RFid slots are blocked.
    Add Device                                                                                    device_name=TST-602 (EX)    num=0
    sleep                                                                                         5s
    ${count}=                                                                                     Get Element Count        xpath:${CCIDE_Locators}[solution_explorer][hardware][blocked_slots]
    Should Be Equal As Integers                                                                   ${count}    9
    ...                                                                                           msg=Expected 9 blocked RF slots for the 10-slot TST-602 (EX), found ${count}.
    #Step 14 - Check with CNRFGWA-418 , RFdevices can be added and program under CRESNET tab.
    Add Device                                                                                    device_name=CNRFGWA-418    num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][cnrfgwa_418_device]    timeout=10s
    #Step 15 - Check 1 Way Touchpanel/UK under CNRFGWA-418 blocks 16 RF devices
    Add Device                                                                                    device_name=1 Way Touchpanel/UK    num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][1_way_touchpanel]    timeout=10s
    #Step 16 - Check for CEN-GWEXER gateway and TSR-302
    Add Device                                                                                    device_name=TSR-302 (EX)    num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][tsr_302_in_cen_gwexer_device_slot]    timeout=10s
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][connected_to]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][connected_to]    RF Gateway
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][connected_to]  RF Gateway
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][tsr_302_in_rf_gateway_slot]    timeout=10s
    
    #Step 17 - Check for C2N-IRGW gateway and ST-1700
    Scroll Element Into View                                                                      //div[contains(@id, "C2N-IRGW")]
    Click Element                                                                                 //div[contains(@id, "C2N-IRGW")]

    SeleniumLibrary.Press Keys                                                                                    //div[contains(@id, "C2N-IRGW")]    DELETE
    sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
    IF                                                                                            ${status}==True
        Element Should Be Visible                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
    
    END
    sleep                                                                                         5s
    Add Device                                                                                    device_name=C2N-IRGW    num=0 
    sleep                                                                                         3s
    Add Device                                                                                    device_name=ST-1700CIR (IR:ID 00/10 Only)    num=0
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][st_1700_in_c2n_irgw]    timeout=10s
    
    #Step 18 - Check if multiple RF device slots are not avaliable it can not be added and appropriate message would be displayed.   
    #Step 19 - Check RF devices are saved after closing and reopening of solution multiple times
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]

    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]

    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[save_changes][save_changes_title_text]        timeout=10s
    
    Click Element                                                                                 ${CCIDE_Locators}[save_changes][save_solution] 
    
    Sleep                                                                                         3s
    
    ${reopen_solution}                                                                            Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_create][re_open_solution]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${SOLUTION_NAME}                                                                                   
    
    Wait Until Element Is Visible                                                                 ${reopen_solution}        timeout=10s
    
    Click Element                                                                                 ${reopen_solution}
    
    Sleep                                                                                         5s
    #Step 20 - Try to compile solution without and with programming
    compile the project without any Warnings

    #Check EULA File Exists in the system
    Check EULA File Exists

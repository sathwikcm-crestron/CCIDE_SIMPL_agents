*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot



*** Variables ***

${CONTROL_SYSTEM}                                                                                 PRO4
${SOLUTION_NAME}                                                                                  CONSIM_3525
${PROJECT_NAME}                                                                                   CONSIM_3525

*** Test Cases ***
Support Move Device To Empty Slot

    [Tags]                                                                                        regression    hardware    vm2    run3    known_failure_2026_09_25    tag5


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Add 2 devices C3COM-3 by double click PRo3/ PRO4 Control system

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    sleep                                                                                         5s
    Add Device                                                                                    device_name=C3COM-3    num=0
    
    #Step 2 - Move C3COM-3 from slot 2 to slot 3, Move C3COM-3 from slot 1 to slot 2
    ${text}=        SeleniumLibrary.Get Text                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][get_slot_no]
    Log                                                                                           Current C3COM-3 Slot- ${text}
    
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    02
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    02
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=02            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    03
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    03
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=03            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    02
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    02
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=02            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    
    #Step 3 - Add C3IO-16 by double click, ADD TSW-1070 by drag and drop from devices to Hardware Ethernet Section
    Add Device                                                                                    device_name=C3IO-16    num=0
    sleep                                                                                         5s
    Add Device                                                                                    device_name=TSW-1070    num=0
           
    #Step 4 - Try to drag and drop C3COM-3 on slot 1
    
    #Step 5 - ADD CLW-SW by drag and drop from devices to Hardware Cresnet Section
    Add Device                                                                                    device_name=CLW-SW    num=0
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][clw_sw]    timeout=10s
    ${text}=        SeleniumLibrary.Get Text                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][get_id_no]
    Log                                                                                           Current CLW-SW Slot- ${text}
    
    #Step 6 - Change Cresnet ID from Property grid for CLW-SW
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    6A
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    6A
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=6A            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    
    #Step 7 - Change IPID from Property grid for TSW-1070
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[devices][slot5_toggle]
    IF    ${status}==True
        Click Element                                                                             xpath:${CCIDE_Locators}[devices][slot5_toggle]
        Sleep                                                                                     5s    
    END
    ${tsw_1070_xpath}=    Dynamic XPath Change for Device Logic and Module    TSW-1070
    Scroll Element Into View                                                                      xpath:${tsw_1070_xpath}
    Click Element                                                                                 xpath:${tsw_1070_xpath}
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][get_id_no]    timeout=10s
    ${text}=        SeleniumLibrary.Get Text                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][get_id_no]
    Log                                                                                           Current TSW-1070 Slot- ${text}
    
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    05
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    05
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=05            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    
    #Step 8 - ADD CEN-RFGW-Ex by drag and drop from devices to Hardware Cresnet Section
    Add Device                                                                                    device_name=CEN-RFGW-EX (Cresnet)    num=0
    sleep                                                                                         5s
    ${text}=        SeleniumLibrary.Get Text                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][get_id_no]
    Log                                                                                           Current CEN-RFGW-EX (Cresnet) Slot- ${text}
    #Step 9 - Change Cresnet ID from Property grid for CEN-RFGW-Ex
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    2A
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    2A
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=2A            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    
    #Step 10 - ADD CEW-SWEX-E by drag and drop from devices to Hardware Cresnet Section gateway CEN-RFGW-Ex
    Add Device                                                                                    device_name=CLW-SWEX-230-E    num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][clw_swex_230]    timeout=10s
    ${text}=        SeleniumLibrary.Get Text                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][get_id_no]
    Log                                                                                           Current CLW-SWEX-230-E Slot- ${text}
    
    #Step 11 - Change RF ID from Property grid forCEW-SWEX-E
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    05
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    05
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=05            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    
    
    #Step 12 - Add DM-MD 64x64, Add in input blade DMB-4k-i-C (1-8) for 1-8 slot, Add DM-TX-200-C-2G on Slot 1, Move device on slot 5
    Add Device                                                                                    device_name=DM-MD64x64    num=0
    sleep                                                                                         5s
    Add Device                                                                                    device_name=DMB-4K-I-C (1-8)    num=0
    sleep                                                                                         5s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[solution_explorer][hardware][dmb_4k_i_c]    timeout=10s

    Add Device                                                                                    device_name=DM-TX-200-C-2G    num=0
    ${text}=        SeleniumLibrary.Get Text                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][get_id_no]
    Log                                                                                           Current DM-TX-200-C-2G Slot- ${text}

    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    07
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    07
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=07            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    
    #Step 13 - Try to drag and drop DM-MD 64x64 to any other IPID
    ${dm_md64x64_xpath}=    Dynamic XPath Change for Device Logic and Module    DM-MD64x64
    Scroll Element Into View                                                                      xpath:${dm_md64x64_xpath}
    Click Element                                                                                 xpath:${dm_md64x64_xpath}
    # The property grid re-renders after selection, which can stale the first lookup.
    ${text}=        Wait Until Keyword Succeeds    5x    1s
    ...             SeleniumLibrary.Get Text                                                      xpath:${CCIDE_Locators}[solution_explorer][hardware][get_id_no]
    Log                                                                                           Current DM-MD64x64 Slot- ${text}
    
    Page Should Contain Element                                                                   xpath:${CCIDE_Locators}[component_property][slot]    5s
    Select From List By Label                                                                     xpath:${CCIDE_Locators}[component_property][slot]    06
    sleep                                                                                         3s
    List Selection Should Be                                                                      xpath:${CCIDE_Locators}[component_property][slot]    06
    
    ${slot_no}                                                                                    Custom Dynamically Change the XPath
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][hardware][slot_no]
    ...                                                                                           replacing_value={num}
    ...                                                                                           new_value=06            
    Wait Until Element Is Visible                                                                 ${slot_no}    timeout=10s
    

    #Check EULA File Exists in the system
    Check EULA File Exists

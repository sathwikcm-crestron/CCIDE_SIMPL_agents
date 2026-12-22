*** Settings ***
Resource                                                                                          Resources/Keywords/DeleteSignalGlobally.robot
Resource                                                                                          Resources/Keywords/SetWatchOnAllSignals.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Analog Initialize 

@{LOGIC_LIST_1}                                                                                   Toggle 
...                                                                                               Analog Preset
...                                                                                               Analog Equate
...                                                                                               Interlock
...                                                                                               Serial I/O
...                                                                                               Analog Ramp
...                                                                                               Analog Buffer
...                                                                                               Intersystem Communications
...                                                                                               Analog RAM


@{MODULE_NAMES}                                                                                   AccuWater R116 (cm)
...                                                                                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)            

&{SIGNAL_TYPE_1}                                                                                 name=Toggle                         signal_side=I1L1     signal_name=ONE      signal_type=Digital 
&{SIGNAL_TYPE_2}                                                                                 name=Analog Preset                  signal_side=O1L1     signal_name=TWO      signal_type=Analog
&{SIGNAL_TYPE_3}                                                                                 name=Analog Equate                  signal_side=I1L2     signal_name=THREE    signal_type=Digital
&{SIGNAL_TYPE_4}                                                                                 name=Interlock                      signal_side=I1L1     signal_name=FOUR     signal_type=Digital
&{SIGNAL_TYPE_5}                                                                                 name=Serial I/O                     signal_side=I1L1     signal_name=FIVE     signal_type=Serial
&{SIGNAL_TYPE_6}                                                                                 name=Analog Ramp                    signal_side=I1L1     signal_name=SIX      signal_type=Digital
&{SIGNAL_TYPE_7}                                                                                 name=Analog Buffer                  signal_side=I1L1     signal_name=SEVE     signal_type=Digital
&{SIGNAL_TYPE_8}                                                                                 name=Intersystem Communications     signal_side=I1L1     signal_name=EIG      signal_type=Serial
&{SIGNAL_TYPE_9}                                                                                 name=Analog RAM                     signal_side=I1L1     signal_name=NIN      signal_type=Digital

@{SIGNAL_INPUT_LIST}                                                                             &{SIGNAL_TYPE_1}
...                                                                                              &{SIGNAL_TYPE_2}
...                                                                                              &{SIGNAL_TYPE_3}
...                                                                                              &{SIGNAL_TYPE_4}
...                                                                                              &{SIGNAL_TYPE_5}
...                                                                                              &{SIGNAL_TYPE_6}
...                                                                                              &{SIGNAL_TYPE_7}
...                                                                                              &{SIGNAL_TYPE_8}
...                                                                                              &{SIGNAL_TYPE_9}

&{DEVICE_INPUT_SIGNAL_1}                                                                         signal_type=Digital    signal_side=O1L1    signal_name=ONE
&{DEVICE_INPUT_SIGNAL_2}                                                                         signal_type=Analog     signal_side=I2L1    signal_name=TWO
&{DEVICE_INPUT_SIGNAL_3}                                                                         signal_type=Digital    signal_side=O1L2    signal_name=THREE
&{DEVICE_INPUT_SIGNAL_4}                                                                         signal_type=Digital    signal_side=O1L3    signal_name=FOUR
&{DEVICE_INPUT_SIGNAL_5}                                                                         signal_type=Serial     signal_side=O3L1    signal_name=FIVE
&{DEVICE_INPUT_SIGNAL_6}                                                                         signal_type=Digital    signal_side=O1L4    signal_name=SIX
&{DEVICE_INPUT_SIGNAL_7}                                                                         signal_type=Digital    signal_side=O1L5    signal_name=SEVE
&{DEVICE_INPUT_SIGNAL_8}                                                                         signal_type=Serial     signal_side=O3L2    signal_name=EIG
&{DEVICE_INPUT_SIGNAL_9}                                                                         signal_type=Digital    signal_side=O1L6    signal_name=NIN

@{DEVICE_INPUT_LIST}                                                                              &{DEVICE_INPUT_SIGNAL_1}
...                                                                                               &{DEVICE_INPUT_SIGNAL_2}
...                                                                                               &{DEVICE_INPUT_SIGNAL_3}
...                                                                                               &{DEVICE_INPUT_SIGNAL_4}
...                                                                                               &{DEVICE_INPUT_SIGNAL_5}
...                                                                                               &{DEVICE_INPUT_SIGNAL_6}
...                                                                                               &{DEVICE_INPUT_SIGNAL_7}
...                                                                                               &{DEVICE_INPUT_SIGNAL_8}
...                                                                                               &{DEVICE_INPUT_SIGNAL_9}

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3982
${PROJECT_NAME}                                                                                   CONSIM_3982
${SOLUTION_NAME_1}                                                                                CONSIM_3982_1
${PROJECT_NAME_1}                                                                                 CONSIM_3982_1
${SOLUTION_NAME_2}                                                                                CONSIM_3982_2
${PROJECT_NAME_2}                                                                                 CONSIM_3982_2

*** Test Cases ***
Copy Paste In Same and Different Solution 

    [Tags]                                                                                        regression    application_operation    vm2    run1    tag2


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Open Crestron Construct. Create a Simpl program using MC4

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    
    #Step 2 - Set Default layout for CCIDE, Use Drag and drop or double click to add multiple logics/modules from bottom programming section.
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}        
    #END
    
    #Step 3 - Use Ctrl + Shift + B (For automatically) or manually add signal names to logics/modules
    FOR                                                                                              ${logic_name}        IN        @{LOGIC_LIST}
        ${stat}=                                                                                     Run Keyword And Return Status
        ...                                                                                          Element Should Be Visible
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        IF   ${stat}==True
            Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
        END
        ${logic_name_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${logic_name}

        Scroll Element Into View                                                                     ${logic_name_xpath}
        Sleep    5s
        Double Click Element                                                                         ${logic_name_xpath}
        Sleep    5s
        Click Element                                                                                ${logic_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                               ${logic_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                               ${logic_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END

    FOR                                                                                              ${module_name}        IN        @{MODULE_NAMES}
        ${mod_name_xpath}                                                                            Custom Dynamically Change the XPath
        ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                          replacing_value={name}
        ...                                                                                          new_value=${module_name}

        Wait Until Keyword Succeeds    5x    1s    Scroll Element Into View                          ${mod_name_xpath}
        Sleep    5s
        Double Click Element                                                                         ${mod_name_xpath}
        Sleep    5s
        Click Element                                                                                ${mod_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                               ${mod_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                               ${mod_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                     Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                    dom:${CCIDE_ShadowRoot}[close]
    END

    #Step 4 - Open 2-5 Construct instances with different solutions
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    
    Sleep                                                                                         3s
    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME_1}
    ...                                                                                           proj_name=${PROJECT_NAME_1}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    Sleep    5s
    Open Logic View
    Add Module or Logic				                                                              Serial I/O
    Verify Module or Logic				                                                          Serial I/O

    #Add Logic using Double Click                                                                  text=Serial I/O        name=Serial I/O
    Sleep    5s
    
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    
    Sleep                                                                                         3s

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME_2}
    ...                                                                                           proj_name=${PROJECT_NAME_2}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    Sleep    5s

    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    
    Sleep                                                                                         3s

    #Step 5 - Select a logic symbol in Instance A
    Open Solution From MRU    ${SOLUTION_NAME}
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][programming_toggle_right]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][speed_key_div][programming_toggle_right]
    END
    
    Sleep                                                                                         3s

    #Step 6 - Copy using any method
    Copy Logic or Module Using Tool Bar For Copy Paste Same And Different Solution               Analog Initialize
    
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         3s
    
    #Step 7 - Switch to Instance B, select a folder node
    Open Solution From MRU    ${SOLUTION_NAME_1}
    Sleep                                                                                         3s
      
    #Step 8 - Paste on Programming section
    ${logic_xpath}                                                                                Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=S-2 : Analog Initialize

    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                 xpath:${logic_xpath}     
    ...                                                                                           timeout=3s
    
    #Step 9 - Paste on first position
    ${logic_xpath}                                                                                Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=S-1 : Serial I/O
    Paste Logic or Module Using Tool Bar                                                          xpath:${logic_xpath}
    
    ${logic_xpath_1}                                                                              Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=S-3 : Analog Initialize
    Wait Until Element Is Visible                                                                 xpath:${logic_xpath_1}
    ...                                                                                           timeout=3s
    
    #Step 10 - Paste on logic/folder in between position
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         2s
    SeleniumLibrary.Press Keys                                                                    ${None}   ALT+s        ENTER
    Sleep                                                                                         0.3s
    SeleniumLibrary.Press Keys                                                                    ${None}        ENTER
    Sleep                                                                                         2s
    ${new_subsystem_xpath}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-4 : New Subsystem
    Paste Logic or Module Using Tool Bar                                                          xpath:${new_subsystem_xpath}
    ${logic_s41_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-4.1 : Analog Initialize
    Wait Until Element Is Visible                                                                 xpath:${logic_s41_xpath}
    ...                                                                                           timeout=5s
    
    #Step 11 - Paste on laste position
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${logic_s5_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-5 : Analog Initialize
    Wait Until Element Is Visible                                                                 xpath:${logic_s5_xpath}
    ...                                                                                           timeout=5s
    
    #Step 12 - Paste using any method
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${logic_s6_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-6 : Analog Initialize
    Wait Until Element Is Visible                                                                 xpath:${logic_s6_xpath}
    ...                                                                                           timeout=5s
    
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    
    Sleep                                                                                         2s

    #Step 13 - Repeat paste in Instances C, D, E
    Open Solution From MRU    ${SOLUTION_NAME_2}
    Sleep                                                                                         2s
    
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${logic_s1_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-1 : Analog Initialize
    Wait Until Element Is Visible                                                                 xpath:${logic_s1_xpath}
    ...                                                                                           timeout=5s
    
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                 xpath:${logic_s1_xpath}
    ...                                                                                           timeout=5s
    
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         2s
    SeleniumLibrary.Press Keys                                                                    ${None}   ALT+s    ENTER
    Sleep                                                                                         0.3s
    SeleniumLibrary.Press Keys                                                                    ${None}        ENTER
    Sleep                                                                                         1s
    ${new_subsystem_s3_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-3 : New Subsystem
    Paste Logic or Module Using Tool Bar                                                          xpath:${new_subsystem_s3_xpath}
    ${logic_s31_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-3.1 : Analog Initialize
    Wait Until Element Is Visible                                                                 xpath:${logic_s31_xpath}
    ...                                                                                           timeout=5s
    
    ${logic_s2_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-2 : Analog Initialize
    Paste Logic or Module Using Tool Bar                                                          xpath:${logic_s2_xpath}
    Wait Until Element Is Visible                                                                 xpath:${logic_s2_xpath}
    ...                                                                                           timeout=5s
    
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                                 xpath:${logic_s5_xpath}
    ...                                                                                           timeout=5s
    
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    
    Sleep                                                                                         3s

    #Step 14 - Create a folder add 50 logics/modules, program it with ctrl +shift +b
    Open Solution From MRU    ${SOLUTION_NAME}
    Sleep                                                                                         5s
    
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         3s
    SeleniumLibrary.Press Keys                                                                    ${None}   ALT+s        ENTER
    Sleep                                                                                         0.3s
    SeleniumLibrary.Press Keys                                                                    ${None}        ENTER
    Sleep                                                                                         1s
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
    ${s4_folder_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-4 : New Subsystem
    Add Logic using Drag and Drop On Target                                                       @{LOGIC_LIST_1}            target_xpath=${s4_folder_xpath}
    #END
    
    FOR    ${sig}        IN                                                                      @{SIGNAL_INPUT_LIST}
        ${name}=    Set Variable                                                                 ${sig['name']}
        ${signal_side}=   Set Variable                                                           ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                           ${sig['signal_name']}
        ${signal_type}=   Set Variable                                                           ${sig['signal_type']}
        
        ${sig_xpath}                                                                             Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                      replacing_value={name}
        ...                                                                                      new_value=${name}
    
        Scroll Element Into View                                                                  locator=${sig_xpath}
        Double Click Element                                                                      locator=${sig_xpath}

        Add Signal Name to Logic                                                                  logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}                 
        Sleep                                                                                     5s
        ${color}                                                                                  Get Color Of the Text    ${signal_type}
        Should Be Equal As Strings                                                                ${color}     rgba(219, 26, 26, 0.98)  
        Sleep                                                                                     5s
        ${status}=                                                                                Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                        ${status}==True
            Close Device Logic Module
        END
    END

    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    
    Sleep                                                                                         3s

    #Step 15 - Open another instance B, Add TSW-1070
    Open Solution From MRU    ${SOLUTION_NAME_1}
    Sleep                                                                                         5s
    
    Add Device                                                                                    TSW-1070        1
    
    #Step 16 - Drag and drop on logic's auto generated signal name to that TSW-1070
    ${tsw1070_xpath}=                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                           replacing_value={name}    new_value=TSW-1070
    Scroll Element Into View                                                                      locator=xpath:${tsw1070_xpath}
    Double Click Element                                                                          locator=xpath:${tsw1070_xpath}
    
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        ${signal_type}=    Set Variable                                                           ${device['signal_type']}

        ${signal_side}=   Set Variable                                                            ${device['signal_side']}

        ${signal_name}=   Set Variable                                                            ${device['signal_name']}
        
        Add Signal Name to Device                                                                 signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                                ${NONE}    ENTER
        Sleep                                                                                     5s
        ${color}                                                                                  Get Color Of the Text    ${signal_type}
        Should Be Equal As Strings                                                                ${color}     rgba(219, 26, 26, 0.98)  
        Sleep                                                                                     5s
    END
    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END
    
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    
    Sleep                                                                                         3s

    #Step 17 - Copy paste folder to B and other 3 instances
    Open Solution From MRU    ${SOLUTION_NAME}
    Sleep                                                                                         5s
    toggle Programming
    Sleep                                                                                         3s

    Copy Folder Using Tool Bar                                                                    //div[contains(@id,'S-4 : New Subsystem')]
    
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                         5s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                            ${status}==True
        Click Element                                                                             ${CCIDE_Locators}[save_changes][save_solution]
    END
    
    Sleep                                                                                         1s
    
    Open Solution From MRU    ${SOLUTION_NAME_1}
    Sleep                                                                                         5s

    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${s7_folder_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                           replacing_value={name}    new_value=S-7 : New Subsystem
    Wait Until Element Is Visible                                                                 xpath:${s7_folder_xpath}
    ...                                                                                           timeout=5s
    
    ${folder_path}                                                                                Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][folder_toggle_right]
    ...                                                                                           replacing_value={folder_name}
    ...                                                                                           new_value=S-7 : New Subsystem

    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${folder_path}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${folder_path}
        Sleep                                                                                     3s
    END
    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           locator=${CCIDE_Locators}[logics][toggle]
    IF                                                                                            ${status}==False
        Double Click Element                                                                      xpath:${s7_folder_xpath}
        Sleep                                                                                     3s
    END
    
    FOR    ${sig}    IN            @{SIGNAL_INPUT_LIST}
        ${name}=    Set Variable                                                                 ${sig['name']}
        ${signal_side}=   Set Variable                                                           ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                           ${sig['signal_name']}
        ${signal_type}=   Set Variable                                                           ${sig['signal_type']}
        
        ${logic_xpath}=                                                                           Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}    new_value=${name}
        Scroll Element Into View                                                                  locator=xpath:${logic_xpath}
        Double Click Element                                                                      locator=xpath:${logic_xpath}

        Select Signal Field in a Logic or in a Module                                             ${name}    ${signal_side}                 
        Sleep                                                                                     5s
        ${color}                                                                                  Get Color Of the Text    ${signal_type}
        Should Be Equal As Strings                                                                ${color}     rgba(0, 0, 0, 1)   
        Sleep                                                                                     5s
        ${status}=                                                                                Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                        ${status}==True
            Close Device Logic Module
        END
    END
    
    # Scrll project Explorer Container Up
    # ${hardware_sec}                                                                               Custom Dynamically Change the XPath
    # ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    # ...                                                                                           replacing_value={control_system-name}
    # ...                                                                                           new_value=${CONTROL_SYSTEM}

    # ${status}=                                                                                    Run Keyword And Return Status
    # ...                                                                                           Element Should Be Visible
    # ...                                                                                           ${hardware_sec}
    # IF                                                                                            ${status}==True
    #     Click Element                                                                             ${hardware_sec}
    #     Sleep                                                                                     3s
    # END
    
    # ${status}=                                                                                    Run Keyword And Return Status
    # ...                                                                                           Element Should Be Visible
    # ...                                                                                           locator=xpath:xpath://div[contains(@id,'TSW-1070')]
    # IF                                                                                            ${status}==False
    #     Double Click Element                                                                      xpath://div[contains(@id, '${CONTROL_SYSTEM}')]
    #     Sleep                                                                                     3s
    # END

    # Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'TSW-1070')]
    # Double Click Element                                                                          locator=xpath://div[contains(@id,'TSW-1070')]  
    
    # FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
    #     ${signal_type}=    Set Variable                                                           ${device['signal_type']}

    #     ${signal_side}=   Set Variable                                                            ${device['signal_side']}

    #     ${signal_name}=   Set Variable                                                            ${device['signal_name']}
        
    #     Select Signal Field on a Logic or a Device                                                name=TSW-1070    signal_side=${signal_side}   signal_type=${signal_type}    
    #     Press Keys                                                                                ${NONE}    ENTER
    #     Sleep                                                                                     5s
    #     ${color}                                                                                  Get Color Of the Text    ${signal_type}
    #     Should Be Equal As Strings                                                                ${color}     rgba(0, 0, 0, 1)  
    #     Sleep                                                                                     5s
    # END
    

    #Check EULA File Exists in the system
    Check EULA File Exists

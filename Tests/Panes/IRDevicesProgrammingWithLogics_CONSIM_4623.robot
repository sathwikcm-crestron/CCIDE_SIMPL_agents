*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot


*** Variables ***
# 15LA6R was removed from the LG > TV > Ir catalog (1800.0072); 32LG40 is the first model there.
@{DEVICE_NAMES}                                                                                   DRC 4+4
...                                                                                               16-button Box
...                                                                                               JX-S700
...                                                                                               IPN330HD
...                                                                                               PD-F1006
...                                                                                               WesternDigital HD
...                                                                                               DVP-415
...                                                                                               32LG40

@{DEL_DEVICE}                                                                                     WesternDigital HD
...                                                                                               DVP-415
...                                                                                               32LG40

@{LOGIC_LIST}                                                                                     Interlock    
...                                                                                               Serial I/O    
...                                                                                               Memory Interlock
...                                                                                               One Shot
...                                                                                               Multiple Serial Send
...                                                                                               Intersystem Communications

&{LOGIC_INPUT_1}                                                                                  device=Biamp                    side=O1L1        logic=Interlock           
&{LOGIC_INPUT_2}                                                                                  device=Xantech                  side=O1L2        logic=Interlock           
&{LOGIC_INPUT_3}                                                                                  device=JVC                      side=O1L3        logic=Interlock           
&{LOGIC_INPUT_4}                                                                                  device=Cisco                    side=O1L4        logic=Interlock           
&{LOGIC_INPUT_5}                                                                                  device=Pioneer                  side=O1L2        logic=Serial I/O          
&{LOGIC_INPUT_6}                                                                                  device=WesternDigital           side=O1L3        logic=Serial I/O          
&{LOGIC_INPUT_7}                                                                                  device=Hitachi                  side=O1L1        logic=Memory Interlock    
&{LOGIC_INPUT_8}                                                                                  device=LG                   side=O2L1        logic=Memory Interlock    

@{LOGIC_INPUT_LIST}                                                                               &{LOGIC_INPUT_1}
...                                                                                               &{LOGIC_INPUT_2}
...                                                                                               &{LOGIC_INPUT_3}
...                                                                                               &{LOGIC_INPUT_4}
...                                                                                               &{LOGIC_INPUT_5}
...                                                                                               &{LOGIC_INPUT_6}
...                                                                                               &{LOGIC_INPUT_7}
...                                                                                               &{LOGIC_INPUT_8}


${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_4623
${PROJECT_NAME}                                                                                   CONSIM_4623

*** Keywords ***
drag and drop device to IR port
    [Arguments]                                                                                   ${IR_Folder}        ${IR_Sub_Folder}        ${Device}
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Clear Element Text                                                                            ${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    ${IR_Folder}
    Sleep                                                                                         1s
    
    ${IR_Sub_Folder_XPATH}=    Set Variable                                                       //span[text()='${IR_Sub_Folder}']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    Scroll Element Into View                                                                      ${IR_Sub_Folder_XPATH}
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_Sub_Folder_XPATH}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_Sub_Folder_XPATH}
    END
    Sleep                                                                                         1s

    ${IR_togle_right}=    Set Variable                                                            //span[text()='Ir']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_togle_right}
    END
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${Device}
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    10s
    
    Scroll Element Into View                                                                      ${symbol_xpath}

*** Test Cases ***
IR Devices Programming With Logics

    [Tags]                                                                                        regression    panes    vm2    run1    tag1
    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a SIMPL program with MC4.

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    
    #Step 2 - Go to Device tab, Select 'Third Party Device' radio button.
    Wait Until Element Is Visible                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Click Element                                                                                 dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][third_library]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][third_library]
    Sleep                                                                                         1s
    
    
    #Step 3 - Click on 'Group by Manufacturer' button.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][manufacturer]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][manufacturer]
    Sleep                                                                                         1s
    
    #Step 4 - In the filter field, Enter "4+4" and verify device "DRC 4+4" is showing up in the below list of devices. Verify drag and drop on the IR Ports it 
    # should get added under the IR Ports.
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    DRC 4+4
    Sleep                                                                                         1s
    
    ${audio_togle_right}=    Set Variable                                                         //span[text()='Audio Mixer']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${audio_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${audio_togle_right}
    END
    Sleep                                                                                         1s
    
    ${IR_togle_right}=    Set Variable                                                            //span[text()='Ir']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    Scroll Element Into View                                                                      ${IR_togle_right}
    Sleep                                                                                         1s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_togle_right}
    END
    
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=DRC 4+4
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    10s
    
    Scroll Element Into View                                                                      ${symbol_xpath}
    Double Click Element                                                                          ${symbol_xpath}
    
    #Step 5 - Select 'Biamp' from Manufacturer dropdown, Select 'Audio Mixer' from Type dropdown.
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    Biamp
    Sleep                                                                                         1s
    ${biamp_XPATH}=    Set Variable                                                               //span[text()='Biamp']
    Wait Until Element Is Visible                                                                 ${biamp_XPATH}    10s

    #Step 6 - Select 'Biamp' from Manufacturer dropdown, Select 'Audio Mixer' from Type dropdown, Open IR folder, Drag and drop 'DRC 4+4' device to slot and 
    # Double click "DRC 4+4" to add device to the IR Slots.
    ${audio_togle_right}=    Set Variable                                                         //span[text()='Audio Mixer']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${audio_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${audio_togle_right}
    END
    Sleep                                                                                         1s

    ${IR_togle_right}=    Set Variable                                                            //span[text()='Ir']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    Scroll Element Into View                                                                      ${IR_togle_right}
    Sleep                                                                                         1s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_togle_right}
    END
    
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=DRC 4+4
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    10s
    
    Scroll Element Into View                                                                      ${symbol_xpath}
    Double Click Element                                                                          ${symbol_xpath}
    
    

    #Step 7 - Repeat step 5 four times.
    FOR                                                                                           ${i}            IN RANGE       1             5
        Double Click Element                                                                      ${symbol_xpath}
    
    END
    
    ${notify_path}                                                                                Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][notification]
    ...                                                                                           replacing_value={type}
    ...                                                                                           new_value=Unable to add device
    Wait Until Element Is Visible                                                                 ${notify_path}          timeout=5s
    
    #Step 8 - Select 'Xantech' from Manufacturer dropdown, Select 'Audio Switcher' from Type dropdown, Select '16 Button Box', Drag and drop to first IR Devices Folder.
    drag and drop device to IR port                                                               Xantech        Audio Switcher        16-button Box

    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), '16-button Box')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 9 - Select 'JVC' from Manufacturer dropdown, Select 'AV Switcher' from Type dropdown, Select 'JX-5700', Drag and drop to slot.
    drag and drop device to IR port                                                               JVC        AV Switcher        JX-S700

    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'JX-S700')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 10 - Select 'Cisco' from Manufacturer dropdown, Select 'Cable Box' from Type dropdown, Select 'IPN330HD', Drag and drop to slot.
    drag and drop device to IR port                                                               Cisco        Cable Box        IPN330HD

    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'IPN330HD')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 11 - Select 'Pioneer' from Manufacturer dropdown, Select 'CD Jukebox' from Type dropdown, Select 'PD-F1006', Drag and drop to slot.
    drag and drop device to IR port                                                               Pioneer       CD Jukebox        PD-F1006
    
    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'PD-F1006')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 12 - Select 'WesternDigital' from Manufacturer dropdown, Select 'Digital Media' from Type dropdown, Select 'WesternDigitalHD', Drag and drop to slot.
    drag and drop device to IR port                                                               WesternDigital       Digital Media        WesternDigital HD
    
    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'WesternDigital HD')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 13 - Select 'Hitachi' from Manufacturer dropdown, Select 'DVD' from Type dropdown, Select 'DVP-415', Drag and drop to slot.
    drag and drop device to IR port                                                               Hitachi       DVD        DVP-415
    
    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'DVP-415')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 14 - Select 'LG' from Manufacturer dropdown, Select 'TV' from Type dropdown, Select '32LG40', Drag and drop to slot.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Clear Element Text                                                                            ${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    LG
    Sleep                                                                                         1s
    
    ${IR_Folder_XPATH}=    Set Variable                                                           //span[text()='LG']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    Scroll Element Into View                                                                      ${IR_Folder_XPATH}
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_Folder_XPATH}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_Folder_XPATH}
    END
    Sleep                                                                                         1s

    ${IR_Sub_Folder_XPATH}=    Set Variable                                                       //span[text()='TV']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    Scroll Element Into View                                                                      ${IR_Sub_Folder_XPATH}
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_Sub_Folder_XPATH}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_Sub_Folder_XPATH}
    END
    Sleep                                                                                         1s

    ${IR_togle_right}=    Set Variable                                                            //span[text()='Ir']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_togle_right}
    END
    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=32LG40
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    10s
    
    Scroll Element Into View                                                                      ${symbol_xpath}

    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), '32LG40')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 15 - Use Ctrl +Shift +B for all devices.
    # Scroll Project Explorer Container Left
    FOR    ${device}    IN    @{DEVICE_NAMES}
          ${device_xpath}                                                                         Set Variable    //div[contains(@id,'Port-01:') and contains(normalize-space(.),'${device}')]
          ${device_visible}=                                                                      Run Keyword And Return Status
          ...                                                                                     Wait Until Element Is Visible    ${device_xpath}    timeout=5s
          IF                                                                                      not ${device_visible}
            ${device_xpath}                                                                       Custom Dynamically Change the XPath
            ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
            ...                                                                                   replacing_value={name}
            ...                                                                                   new_value=${device}
            Wait Until Element Is Visible                                                         ${device_xpath}    timeout=10s
          END
          Wait Until Keyword Succeeds    5x    1s    Scroll Element Into View                     ${device_xpath}
          Click Element                                                                           ${device_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                            ${device_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                            ${device_xpath}    CTRL+SHIFT+B        ENTER
        END
        
    END
    
    #Step 16 - Add logics Interlock, Serial IO and Analog Ramp.
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    Insert Multiple Signal Fields                                                                 Interlock            O1L1        3
    Insert Multiple Signal Fields                                                                 Serial I/O           O1L2        2
    
    #Step 17 - Copy and paste signals from all IR devices to Interlock,Analog Ramp and Serial IO.
    FOR    ${logic_input}    IN    @{LOGIC_INPUT_LIST}    
        
        ${device}=    Set Variable                                                                ${logic_input['device']}
        ${logic}=   Set Variable                                                                  ${logic_input['logic']}
        ${signal}=   Set Variable                                                                 ${logic_input['side']}
        
        ${device_xpath}                                                                           Set Variable    //span[contains(@title,'${device}')]
        ${device_visible}=                                                                        Run Keyword And Return Status
        ...                                                                                       Wait Until Element Is Visible    ${device_xpath}    timeout=5s
        IF                                                                                        not ${device_visible}
            ${device_xpath}                                                                       Custom Dynamically Change the XPath
            ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
            ...                                                                                   replacing_value={name}
            ...                                                                                   new_value=${device}
            Wait Until Element Is Visible                                                         ${device_xpath}    timeout=10s
        END

        Wait Until Keyword Succeeds    5x    1s    Scroll Element Into View                       ${device_xpath}
        Double Click Element                                                                      ${device_xpath}
        Sleep                                                                                     1s
        
        Select Signal Field in a Logic or in a Module                                             ${device}        I1L2    
        
        ${original_text}=                                                                         Get Signal Text    name=${device}    signal_side=I1L2
        Sleep                                                                                     1s
        
        ${sig_selected_xpath}                                                                     Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[signals][signal_selcted_for_logic]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${device}
            
        Open Context Menu                                                                         ${sig_selected_xpath}
        Sleep                                                                                     1s
        Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]
        ...                                                                                       timeout=10s
        Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][copy]
        ...                                                                                       timeout=10s
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][copy]
        Sleep                                                                                     1s
        Close Device Logic Module
        Sleep                                                                                     1s
        
        ${device_xpath}                                                                           Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic}
        
        Double Click Element                                                                      ${device_xpath}
        Sleep                                                                                     2s
        Select Signal On A Logic                                                                  ${logic}        ${signal}
        ${selected_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[signals][signal_selcted_for_logic]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic}
        
        Open Context Menu                                                                         ${selected_xpath}
        Sleep                                                                                     2s
        Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]
        ...                                                                                       timeout=10s
        Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][paste]
        ...                                                                                       timeout=10s
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][paste]
        Sleep                                                                                     1s
        ${copied_text}=                                                                           Get Signal Text    name=${logic}    signal_side=${signal}
        Sleep                                                                                     1s
        Should Be Equal As Strings                                                                ${original_text}    ${copied_text}
        Sleep                                                                                     1s
        Close Device Logic Module
        Sleep                                                                                     1s
    END
    
    #Step 18 - Compile Construct SIMPL program.
    Sleep                                                                                         1s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         1s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep                                                                                     1s
        SeleniumLibrary.Press Keys                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    COMMAND+i
    ELSE
        Sleep                                                                                     1s
        SeleniumLibrary.Press Keys                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    CTRL+i
    END
    Sleep                                                                                         1s 
    
    compile the project                                                                           ${SOLUTION_NAME} 

    #Step 19 - Delete any 3 IR devices.
    FOR    ${device}    IN    @{DEL_DEVICE}
        ${device_xpath}                                                                           Set Variable    //div[contains(@id,'Port-01:') and contains(normalize-space(.),'${device}')]
        ${device_visible}=                                                                         Run Keyword And Return Status
        ...                                                                                        Wait Until Element Is Visible    ${device_xpath}    timeout=5s
        IF                                                                                         not ${device_visible}
            ${device_xpath}                                                                       Custom Dynamically Change the XPath
            ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
            ...                                                                                   replacing_value={name}
            ...                                                                                   new_value=${device}
            Wait Until Element Is Visible                                                         ${device_xpath}    timeout=10s
        END
        Wait Until Keyword Succeeds    5x    1s    Scroll Element Into View                       ${device_xpath}
        Click Element                                                                             ${device_xpath}
        Sleep                                                                                     1s
        SeleniumLibrary.Press Keys                                                                ${device_xpath}    DELETE
        Sleep                                                                                     1s
        ${status}=                                                                                Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
        IF                                                                                        ${status}==True
            Element Should Be Visible                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
            Sleep                                                                                 2s
            Click Element                                                                         ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
            Sleep                                                                                 1s   
        END
    END
    
    #Step 20 - Compile Construct SIMPL program.
    compile the project                                                                           ${SOLUTION_NAME} 

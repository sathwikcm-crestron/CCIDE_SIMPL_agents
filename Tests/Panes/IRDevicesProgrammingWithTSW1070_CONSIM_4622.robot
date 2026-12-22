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

@{DEVICE_TITLE_NAMES}                                                                             Biamp
...                                                                                               Xantech
...                                                                                               JVC
...                                                                                               Cisco
...                                                                                               Pioneer
...                                                                                               WesternDigital
...                                                                                               Hitachi
...                                                                                               LG

@{DEL_DEVICE}                                                                                     WesternDigital HD
...                                                                                               DVP-415
...                                                                                               32LG40

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_4622
${PROJECT_NAME}                                                                                   CONSIM_4622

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
IR Devices Programming With TSW-1070

    [Tags]                                                                                        regression    panes    vm2    run3    tag2
    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a SIMPL program with MC4.

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution

    #Step 2 - Go to Device tab, Select 'Third Party Device' radio button
    Wait Until Element Is Visible                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Click Element                                                                                 dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                         1s
    
    #Step 3 - Click on 'Group by Type' button.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][third_library]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][third_library]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][type]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][type]
    Sleep                                                                                         1s
    
    #Step 4 - Select 'Audio Mixer' from Control Method dropdown.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    Audio Mixer
    Sleep                                                                                         1s
    
    #Step 5 - Navigate to Biamp folder, Open IR folder, Double-click on DRC 4+4 device.
    ${biamp_togle_right}=    Set Variable                                                         //span[text()='Biamp']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${biamp_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${biamp_togle_right}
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
    ...    replacing_value={name}    new_value=DRC 4+4
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    10s
    
    Scroll Element Into View                                                                      ${symbol_xpath}
    Double Click Element                                                                          ${symbol_xpath}
    
    #Step 6 - Repeat step 5 four times.
    FOR                                                                                           ${i}            IN RANGE       1             5
        Double Click Element                                                                      ${symbol_xpath}
    
    END
    
    ${notify_path}                                                                                Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][notification]
    ...                                                                                           replacing_value={type}
    ...                                                                                           new_value=Unable to add device
    Wait Until Element Is Visible                                                                 ${notify_path}          timeout=5s
    
    #Step 7 - Select 'Audio Switcher' type, Choose Xantech, Select 16 Button Box, Drag and drop to first slot.
    
    drag and drop device to IR port                                                               Audio Switcher        Xantech        16-button Box

    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), '16-button Box')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 8 - Select 'AV Switcher' type, Choose 'JVC', Select 'JX-5700', Drag and drop to slot

    drag and drop device to IR port                                                               AV Switcher        JVC        JX-S700

    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'JX-S700')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 9 - Select 'Cable Box' type, Choose 'Cisco', Select 'IPN330HD', Drag and drop to slot
    
    drag and drop device to IR port                                                               Cable Box        Cisco        IPN330HD

    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'IPN330HD')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 10 - Select 'CD Jukebox' type, Choose 'Pioneer', Select 'PD-F1006', Drag and drop to slot.
    drag and drop device to IR port                                                               CD Jukebox       Pioneer        PD-F1006
    
    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'PD-F1006')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 11 - Select 'Digital Media' type, Choose 'WesternDigital', Select 'WesternDigitalHD', Drag and drop to slot.
    drag and drop device to IR port                                                               Digital Media       WesternDigital        WesternDigital HD
    
    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'WesternDigital HD')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 12 - Select 'DVD' type, Choose 'Hitachi', Select 'DVP-415', Drag and drop to slot
    drag and drop device to IR port                                                               DVD       Hitachi        DVP-415
    
    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), 'DVP-415')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 13 - Select 'TV' type, Choose 'LG', Select '32LG40', Drag and drop to slot.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Clear Element Text                                                                            ${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]   TV
    Sleep                                                                                         1s
    Scroll Project Library                                                                        400
    Sleep                                                                                         1s   
    Scroll Element Into View                                                                      //span[text()='TV']
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 //span[text()='TV']    10s
    ${TV_Folder_XPATH}=    Set Variable                                                           //span[text()='TV']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    Sleep                                                                                         1s    
    Scroll Element Into View                                                                      ${TV_Folder_XPATH}
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${TV_Folder_XPATH}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${TV_Folder_XPATH}
    END
    Sleep                                                                                         1s

    ${IR_Sub_Folder_XPATH}=    Set Variable                                                       //span[text()='LG']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    Scroll Project Library                                                                        50
    Sleep                                                                                         1s    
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
    Scroll Project Library                                                                        20   
    Scroll Element Into View                                                                      ${symbol_xpath}
    Wait Until Element Is Visible                                                                 ${symbol_xpath}    10s
       
    ${SOURCE_ELEMENT_ID}=    Set Variable      //*[contains(text(), '32LG40')]
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 14 - Use Ctrl +Shift +B for all devices.
    FOR    ${device}    IN    @{DEVICE_NAMES}
        ${device_xpath}                                                                           Set Variable    //div[contains(@id,'Port-01:') and contains(normalize-space(.),'${device}')]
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
        Click Element                                                                             ${device_xpath}
        Sleep                                                                                     1s
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                            ${device_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                            ${device_xpath}    CTRL+SHIFT+B        ENTER
        END
        
    END
    
    #Step 15 - Add new device TSW-1070.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][crestron]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][crestron]
    Sleep                                                                                         1s
    Add Device                                                                                    device_name=TSW-1070    num=0
    Sleep                                                                                         1s
    
    #Step 16 - Copy and paste signals from all IR devices to TSW-1070.
    FOR    ${index}    ${device_title}    IN ENUMERATE   @{DEVICE_TITLE_NAMES}    start=1
        ${device_xpath}                                                                           Set Variable    //span[contains(@title,'${device_title}')]
        ${device_visible}=                                                                        Run Keyword And Return Status
        ...                                                                                       Wait Until Element Is Visible    ${device_xpath}    timeout=5s
        IF                                                                                        not ${device_visible}
            ${device_xpath}                                                                       Custom Dynamically Change the XPath
            ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
            ...                                                                                   replacing_value={name}
            ...                                                                                   new_value=${device_title}
            Wait Until Element Is Visible                                                         ${device_xpath}    timeout=10s
        END
        Wait Until Keyword Succeeds    5x    1s    Scroll Element Into View                       ${device_xpath}
        Double Click Element                                                                      ${device_xpath}
        Sleep                                                                                     1s
        Select Signal Field in a Logic or in a Module                                             ${device_title}        I1L2
        ${original_text}=                                                                         Get Signal Text    name=${device_title}    signal_side=I1L2
        Sleep                                                                                     1s
        
        ${sig_selected_xpath}                                                                     Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[signals][signal_selcted_for_logic]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${device_title}
            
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
        ...                                                                                       new_value=TSW-1070
        Double Click Element                                                                      ${device_xpath}
        Sleep                                                                                     2s
        ${combined_string}=    Set Variable                                                       O1L${index}    
        Select Signal On A Logic                                                                  TSW-1070        ${combined_string}
        ${selected_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[signals][signal_selcted_for_logic]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=TSW-1070
        
        Open Context Menu                                                                         ${selected_xpath}
        Sleep                                                                                     2s
        Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][context_menu_container]
        ...                                                                                       timeout=10s
        Wait Until Element Is Visible                                                             ${CCIDE_Locators}[signals][right_click][paste]
        ...                                                                                       timeout=10s
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][paste]
        Sleep                                                                                     1s
        ${copied_text}=                                                                           Get Signal Text    name=TSW-1070    signal_side=${combined_string}
        Sleep                                                                                     1s
        Should Be Equal As Strings                                                                ${original_text}    ${copied_text}
        Sleep                                                                                     1s
        Close Device Logic Module
        Sleep                                                                                     1s
    END
    
    #Step 17 - Compile Construct SIMPL program.
    compile the project                                                                           ${SOLUTION_NAME} 
    
    #Step 18 - Delete any 3 IR devices.
    FOR    ${device}    IN    @{DEL_DEVICE}
        ${device_xpath}                                                                           Set Variable    //div[contains(@id,'Port-01:') and contains(normalize-space(.),'${device}')]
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
    
    #Step 19 - Compile Construct SIMPL program.
    compile the project                                                                           ${SOLUTION_NAME} 

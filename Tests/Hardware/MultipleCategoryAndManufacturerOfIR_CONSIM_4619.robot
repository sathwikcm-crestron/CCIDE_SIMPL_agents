*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot
Resource                                                                                          Resources/Keywords/DeviceLibrary.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_4619
${PROJECT_NAME}                                                                                   CONSIM_4619

*** Test Cases ***
Multiple Type Category And Manufacure Of IR

    [Tags]                                                                                        regression    hardware    vm2    run4    tag3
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
    
    #Step 6 - Repeat step 5 three more times.
    FOR                                                                                           ${i}            IN RANGE       1             5
        Double Click Element                                                                      ${symbol_xpath}
    
    END
    
    ${notify_path}                                                                                Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][notification]
    ...                                                                                           replacing_value={type}
    ...                                                                                           new_value=Unable to add device
    Wait Until Element Is Visible                                                                 ${notify_path}          timeout=5s
    
    #Step 7 - Select 'Audio Switcher' type, Choose Xantech, Select 16 Button Box, Drag and drop to first slot.
    
        ${ir_port_xpath}=    Add Third Party IR Device To Port    Audio Switcher    16-button Box    01    Xantech    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 8 - Select 'AV Switcher' type, Choose 'JVC', Select 'JX-5700', Drag and drop to slot

    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    AV Switcher    JX-S700    01    JVC    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 9 - Select 'Cable Box' type, Choose 'Cisco', Select 'IPN330HD', Drag and drop to slot
    
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    Cable Box    IPN330HD    01    Cisco    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 10 - Select 'CD Jukebox' type, Choose 'Pioneer', Select 'PD-F1006', Drag and drop to slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    CD Jukebox    PD-F1006    01    Pioneer    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 11 - Select 'Digital Media' type, Choose 'WesternDigital', Select 'WesternDigitalHD', Drag and drop to slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    Digital Media    WesternDigital HD    01    WesternDigital    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 12 - Select 'DVD' type, Choose 'Hitachi', Select 'DVP-415', Drag and drop to slot
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    DVD    DVP-415    01    Hitachi    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 13 - Select 'TV' type, Choose 'LG', Select '32LG40' (15LA6R was removed from the catalog), Drag and drop to slot.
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
       
    ${TARGET_ELEMENT_ID}=    Drag Third Party IR Device To Port    ${symbol_xpath}    01
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 14 - Go to Device tab Select 'Third Party Device' radio button.
    

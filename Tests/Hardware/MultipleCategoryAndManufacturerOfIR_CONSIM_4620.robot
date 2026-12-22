*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot
Resource                                                                                          Resources/Keywords/DeviceLibrary.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                                 CP4
${SOLUTION_NAME}                                                                                  CONSIM_4620
${PROJECT_NAME}                                                                                   CONSIM_4620

*** Test Cases ***
Multiple Type Category And Manufacure Of IR Part1

    [Tags]                                                                                        regression    hardware    vm1    run1    tag4
    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL Project with CP4 Hardware. "Go to Device tab, Select 'Third Party Device' radio button" "Radio button should be highlighted, 
    # Only third-party manufacturer devices should be visible, No Crestron devices should be listed".

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    Wait Until Element Is Visible                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Click Element                                                                                 dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][third_library]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][third_library]
    Sleep                                                                                         1s
    
    #Step 2 - Click on 'Group by Manufacturer' button.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][manufacturer]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][manufacturer]
    Sleep                                                                                         1s
    
    #Step 3 - Select 'Biamp' from Manufacturer dropdown, Select 'Audio Mixer' from Type dropdown.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    Biamp
    Sleep                                                                                         1s
    
    ${audio_togle_right}=    Set Variable                                                         //span[text()='Audio Mixer']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${audio_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${audio_togle_right}
    END
    Sleep                                                                                         1s

    #Step 4 - Select 'Biamp' from Manufacturer dropdown, Select 'Audio Mixer' from Type dropdown, Open IR folder, Drag and drop 'DRC 4+4' device to slot.
    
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
    

    #Step 5 - Repeat step 5 eight times.
    FOR                                                                                           ${i}            IN RANGE       1             9
        Double Click Element                                                                      ${symbol_xpath}
    
    END
    
    ${notify_path}                                                                                Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][notification]
    ...                                                                                           replacing_value={type}
    ...                                                                                           new_value=Unable to add device
    Wait Until Element Is Visible                                                                 ${notify_path}          timeout=5s
    
    #Step 6 - Select 'Xantech' from Manufacturer dropdown, Select 'Audio Switcher' from Type dropdown, Select '16 Button Box', Drag and drop to first slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    Xantech    16-button Box    01    Audio Switcher    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 7 - Select 'JVC' from Manufacturer dropdown, Select 'AV Switcher' from Type dropdown, Select 'JX-5700', Drag and drop to slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    JVC    JX-S700    01    AV Switcher    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 8 - Select 'Cisco' from Manufacturer dropdown, Select 'Cable Box' from Type dropdown, Select 'IPN330HD', Drag and drop to slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    Cisco    IPN330HD    01    Cable Box    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 9 - Select 'Pioneer' from Manufacturer dropdown, Select 'CD Jukebox' from Type dropdown, Select 'PD-F1006', Drag and drop to slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    Pioneer    PD-F1006    01    CD Jukebox    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 10 - Select 'WesternDigital' from Manufacturer dropdown, Select 'Digital Media' from Type dropdown, Select 'WesternDigitalHD', Drag and drop to slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    WesternDigital    WesternDigital HD    01    Digital Media    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 11 - Select 'Hitachi' from Manufacturer dropdown, Select 'DVD' from Type dropdown, Select 'DVP-415', Drag and drop to slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    Hitachi    DVP-415    01    DVD    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 12 - Select 'LG' from Manufacturer dropdown, Select 'TV' from Type dropdown, Select '32LG40' (15LA6R was removed from the catalog), Drag and drop to slot.
    ${TARGET_ELEMENT_ID}=    Add Third Party IR Device To Port
    ...    LG    32LG40    01    LG    TV    Ir
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s
    
    #Step 13 - Comment out a folder of IR Devices that contains multiple IR Devices and verify if it is getting commented out with all the child devices also commented out.
    Open Context Menu                                                                             ${TARGET_ELEMENT_ID}
    Sleep                                                                                         1s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    ...                                                                                           timeout=10s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Sleep                                                                                         2s
    ${SYMBOL_COMMENT}=    Set Variable                                                            "//div//span[contains(@title,'Symbol is commented out.')]"
    ${comment_count}=       Get Element Count                                                     ${SYMBOL_COMMENT}
    Should Be Equal As Integers                                                                   ${comment_count}    9
    ${slash_count}=       Get Element Count                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]
    Should Be Equal As Integers                                                                   ${slash_count}    9
    
    #Step 14 - Uncomment any one of the child device while the folder is commented out and verify the folder is uncommented and the child device is also uncommented except 
    # for the others.
    Open Context Menu                                                                             ${TARGET_ELEMENT_ID}
    Sleep                                                                                         1s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    ...                                                                                           timeout=10s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Sleep                                                                                         2s
    ${SYMBOL_COMMENT}=    Set Variable                                                            "//div//span[contains(@title,'Symbol is commented out.')]"
    ${comment_count}=       Get Element Count                                                     ${SYMBOL_COMMENT}
    Should Be Equal As Integers                                                                   ${comment_count}    0
    ${slash_count}=       Get Element Count                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]
    Should Be Equal As Integers                                                                   ${slash_count}    0
    
    #Step 15 - Comment out the same parent folder again verify all the devices are commented out including the parent folder.
    Open Context Menu                                                                             ${TARGET_ELEMENT_ID}
    Sleep                                                                                         1s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]        10s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    ...                                                                                           timeout=10s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][comment_out_device]
    Sleep                                                                                         2s
    ${SYMBOL_COMMENT}=    Set Variable                                                            "//div//span[contains(@title,'Symbol is commented out.')]"
    ${comment_count}=       Get Element Count                                                     ${SYMBOL_COMMENT}
    Should Be Equal As Integers                                                                   ${comment_count}    9
    ${slash_count}=       Get Element Count                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input_only]
    Should Be Equal As Integers                                                                   ${slash_count}    9
    
    #Step 16 - In Device Library, Select Manufacturer, And Enter "DRC" in filter field. Verify the Manufacturer folder is displayed in the list.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Clear Element Text                                                                            ${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    DRC
    Sleep                                                                                         1s
    ${Biamp_XPATH}=    Set Variable                                                               //span[text()='Biamp']
    Wait Until Element Is Visible                                                                 ${Biamp_XPATH}        10s
    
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
    

*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                                 CP4
${SOLUTION_NAME}                                                                                  CONSIM_4621
${PROJECT_NAME}                                                                                   CONSIM_4621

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
Validation Of Type And Manufacure Option

    [Tags]                                                                                        regression    hardware    vm1    run3    tag6
    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL Project with CP4 Hardware.

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    #Step 2 - Open the devices pane and verify the types option and manufacturer option under group by is selectable or not.
    
    Wait Until Element Is Visible                                                                 dom:${CCIDE_ShadowRoot}[devices]    10s
    Click Element                                                                                 dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][third_library]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][third_library]
    Sleep                                                                                         1s
    
    
    #Step 3 - Verify when the manufacturer option is selected in the list manufacturers are present and no type is present.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][manufacturer]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][manufacturer]
    Sleep                                                                                         1s
    
    ${3M_XPATH}=    Set Variable                                                                  //span[text()='3M']
    Wait Until Element Is Visible                                                                 ${3M_XPATH}        10s
    
    ${ABB_XPATH}=    Set Variable                                                                 //span[text()='ABB']
    Wait Until Element Is Visible                                                                 ${ABB_XPATH}        10s
    
    #Step 4 - Verify when the types option is selected in the list types are present and no manufacturer is present in the highest hierarchy.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][type]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][type]
    Sleep                                                                                         1s
    
    ${35M_XPATH}=    Set Variable                                                                 //span[text()='35mm Slide Projector']
    Wait Until Element Is Visible                                                                 ${35M_XPATH}        10s
    
    ${AIR_XPATH}=    Set Variable                                                                 //span[text()='Air Conditioner']
    Wait Until Element Is Visible                                                                 ${AIR_XPATH}        10s
    
    #Step 5 - Verify if the user is able to expand the subfolders in manufacturers list and type list.
    #Step 6 - Verify if the IR folder is present as last subfolder in hierarchy inside each subfolder or not.
    #Step 7 - Verify if the user is able to add the devices by double clicking on them or not.
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    Audio Mixer
    Sleep                                                                                         1s
    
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
    Sleep                                                                                         1s
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][manufacturer]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][manufacturer]
    Sleep                                                                                         1s
    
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
    Sleep                                                                                         1s

    #Step 8 - Verify when the device is added a folder is created for that device.
    ${SLOT1_FOLDER_ICON}=    Set Variable                                                         //*[@id='Port-01']//img[@src='./icons/folder.png']
    Wait Until Element Is Visible                                                                 ${SLOT1_FOLDER_ICON}    10s
    

    #Step 9 - Verify when the user clicks on the folder and then double clicks on another device the device is getting added to the same folder.
    Click Element                                                                                 //*[@id='Port-02']//div
    Sleep                                                                                         1s
    Double Click Element                                                                          ${symbol_xpath}
    Sleep                                                                                         1s
    ${count}=    Get Element Count                                                                //div[@id='Port-02: Biamp DRC 4+4']
    Should Be Equal As Integers                                                                   ${count}    2

    #Step 10 - Verify when the user clicks on the slot of IR devices (here slot-06) and then double clicks on any of the IR devices, a new folder is created under the 
    # slot and then inside the folder the device is added.
    ${SLOT3_CONTROL}=    Set Variable                                                             //div[@id='Port-03: Biamp DRC 4+4']
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${SLOT3_CONTROL}                                                                                                           
    IF                                                                                            ${status}==True
        Wait Until Element Is Visible                                                             ${SLOT3_CONTROL}    10s
        SeleniumLibrary.Press Keys                                                                ${SLOT3_CONTROL}    DELETE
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
    ${SLOT3_HARDWARE_ICON}=    Set Variable                                                       //*[@id='Port-03: ']//img[@src='./icons/hardware_port.svg']
    Wait Until Element Is Visible                                                                 ${SLOT3_HARDWARE_ICON}    10s
    
    Double Click Element                                                                          ${symbol_xpath}
    Sleep                                                                                         1s

    ${SLOT3_FOLDER_ICON}=    Set Variable                                                         //*[@id='Port-03']//img[@src='./icons/folder.png']
    Wait Until Element Is Visible                                                                 ${SLOT3_FOLDER_ICON}    10s
    
    #Step 11 - Click on any empty port under IR Ports and add a device by double clicking on it and then verify the device is added to the selected port before.
    Click Element                                                                                  //*[@id='Port-04: ']//div
    Sleep                                                                                         1s
    Double Click Element                                                                          ${symbol_xpath}
    Sleep                                                                                         1s
    ${SLOT4_CONTROL}=    Set Variable                                                             //div[@id='Port-04: Biamp DRC 4+4']
    Wait Until Element Is Visible                                                                 ${SLOT4_CONTROL}    10s
    SeleniumLibrary.Press Keys                                                                    ${SLOT4_CONTROL}    DELETE
    Sleep                                                                                         1s
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]                                                                                                           
    IF                                                                                            ${status}==True
        Element Should Be Visible                                                                 ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Sleep                                                                                     2s
        Click Element                                                                             ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]
        Sleep                                                                                     1s   
    END    
    
    #Step 12 - Click on the slot-06 IR Ports, Verify if user is able to drag and drop devices from list to slot-06: IR Ports.
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-01']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${symbol_xpath}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s

    #Step 13 - Verify the user is able to drag and drop the devices into folders and the device is getting added to the sub-systems (folders) as intended.
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-02']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${symbol_xpath}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s

    #Step 14 - Verify if the user is able to drag and drop the devices directly to the empty ports inside the IR ports.
    ${TARGET_ELEMENT_ID}=    Set Variable      //*[@id='Port-04: ']//div

    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${symbol_xpath}", "${TARGET_ELEMENT_ID}");
    Sleep                                                                                         10s
    Capture Page Screenshot
    Sleep                                                                                         1s

    #Step 15 - Verify when manufacturers is selected in the list first manufacturers names should come and then the types should come inside the manufacturers.
    Clear Element Text                                                                            ${CCIDE_Locators}[devices][search_box]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][crestron]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][crestron]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][third_library]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][third_library]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][manufacturer]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][manufacturer]
    Sleep                                                                                         2s
    
    Wait Until Element Is Visible                                                                 //span[text()='3M']        10s
    
    ${3M_XPATH}=    Set Variable                                                                  //span[text()='3M']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${3M_XPATH}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${3M_XPATH}
    END
    Sleep                                                                                         1s

    Wait Until Element Is Visible                                                                 //span[text()='Codec']        10s
    ${Codec_XPATH}=    Set Variable                                                               //span[text()='Codec']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${Codec_XPATH}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${Codec_XPATH}
    END
    Sleep                                                                                         1s

    ${IR_togle_right}=    Set Variable                                                            //span[text()='Ir']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_togle_right}
    END
    
    #Step 16 - Verify when types is selected in the option and the hierarch in the list changes to first types and inside the types folders manufacturers are present.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][type]    10s
    Click Element                                                                                 ${CCIDE_Locators}[devices][type]
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[devices][search_box]    10s
    
    Input Text                                                                                    ${CCIDE_Locators}[devices][search_box]    Codec
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 //span[text()='3M']        10s
    
    ${3M_XPATH}=    Set Variable                                                                  //span[text()='3M']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${3M_XPATH}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${3M_XPATH}
    END
    Sleep                                                                                         1s
    ${IR_togle_right}=    Set Variable                                                            //span[text()='Ir']//ancestor::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${IR_togle_right}
    IF                                                                                            ${status}==True
        Click Element                                                                             ${IR_togle_right}
    END
    

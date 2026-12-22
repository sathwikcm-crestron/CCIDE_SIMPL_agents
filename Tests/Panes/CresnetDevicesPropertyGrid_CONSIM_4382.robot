*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot




*** Variables ***
@{logic_gen_prop_list} =                                                                     Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Serial Number
...                                                                                          Comment
...                                                                                          Extended Comment

@{com_connction_prop_list} =                                                                 Full Address    
...                                                                                          Connected To
...                                                                                          ID

@{non_editable_field_ids} =                                                                  configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId

@{DEVICE_NAMES}                                                                              PC-200 (Cresnet)
...                                                                                          QM-AE4
...                                                                                          QM-AE1
...                                                                                          ST-PC
...                                                                                          C2N-CAMIDSPT

&{SLOT_PROP_VALUE_1}                                                                         slot=xpath://div[contains(@id,'PC-200')]             name=PC-200 (Cresnet)        desc=3 outlet rackmount power conditioner
&{SLOT_PROP_VALUE_2}                                                                         slot=xpath://div[contains(@id,'QM-AE4')]             name=QM-AE4                  desc=QM-AE4
&{SLOT_PROP_VALUE_3}                                                                         slot=xpath://div[contains(@id,'QM-AE1')]             name=QM-AE1                  desc=QM-AE Audio Extracter
&{SLOT_PROP_VALUE_4}                                                                         slot=xpath://div[contains(@id,'ST-PC')]              name=ST-PC                   desc=Dual Power Control Module
&{SLOT_PROP_VALUE_5}                                                                         slot=xpath://div[contains(@id,'C2N-CAMIDSPT')]       name=C2N-CAMIDSPT            desc=Camera Pan/Tilt & Lens Controller with RS-232

@{SLOT_LIST}                                                                                 &{SLOT_PROP_VALUE_1}
...                                                                                          &{SLOT_PROP_VALUE_2}
...                                                                                          &{SLOT_PROP_VALUE_3}
...                                                                                          &{SLOT_PROP_VALUE_4}
...                                                                                          &{SLOT_PROP_VALUE_5}

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4382
${PROJECT_NAME}                                                                              CONSIM_4382


** Test Cases ***
Cresnet Devices Property Grid
    [Tags]                                                                                   regression    panes    vm1    run2    tag5


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a Solution with SIMPL Project with CP4 Hardware

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add 5 Cresnet devices: PC-200, QM-AE4, QM-AE1, ST-PC, C2n-CAMIDSPT and verify if these devices are getting added to Slot-01:Cresnet Devices.
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][view][restore_default_layout]                timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    sleep    5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][view][devices]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][devices]

    FOR                                                                                      ${device}        IN            @{DEVICE_NAMES}
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[devices][all]              timeout=5s
        Click Element                                                                        xpath:${CCIDE_Locators}[devices][all]
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[devices][all_selcted]        timeout=5s
        Input Text                                                                           xpath:${CCIDE_Locators}[devices][search_box]          text=${device}
        Wait Until Element Is Visible                                                        xpath://span[text()='${device}']     timeout=10s
        Scroll Element into view                                                             xpath://span[text()='${device}']
        # Sleep    5s
        ${status}=         Run keyword and return status     Element Should be visible    dom:document.querySelector('#Programming .k-virtual-scroller')   
        IF    ${status}==True
             Scroll Search Container
        END
        Sleep                                                                                3s
        Scroll Element into view                                                             xpath://span[text()='${device}']
        Sleep                                                                                3s
        Double Click Element                                                                 locator=xpath://span[text()='${device}']
        Sleep                                                                                3s
    END
    
    #Step 3 - Click on the first device PC-200 in Slot-01(Cresnet Devices), Verify in Properties grid is getting updated with 2 sections: General and Connection
    Scrll project Explorer Container Up
    Scroll Element into view                                                                 xpath://div[contains(@id,'PC-200')]
    Click Element                                                                            xpath://div[contains(@id,'PC-200')]

    #Step 4 - Verify in Properties grid in General section if following fields are present in the following order: Type (Grayed Out), Name (Grayed Out), 
    # Description (Grayed Out), Comment (Editable), Extended Comment (Editable).
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
    ${logic_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${logic_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${logic_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${logic_gen_prop_list}            ${logic_gen_prop_dom_list}
    
    #Step 5 - verify that grayed out fields are not editable and editable fields are taking user values.
    FOR                                                                                      ${prop_id}        IN        @{non_editable_field_ids}
    
        ${original_value}=                                                                   SeleniumLibrary.Get Value    id=${prop_id}
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Input Text
        ...                                                                                  id=${prop_id}    New Text
        IF                                                                                   ${status}==False
            Log                                                                              Text Filed is Disabled
        END
        ${current_value}=                                                                    SeleniumLibrary.Get Value    id=${prop_id}
        Should Be Equal                                                                      ${original_value}    ${current_value}  
    END
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=COMMENT-1
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${value}=                                                                                SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${value}    COMMENT-1  

    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]       text=123
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_serial_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=123
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
        
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BBC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BBC
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    
    #Step 6 - Verify in Properties grid in Connection section if following fields are present in the following order: Full Address(grayed out), 
    # Connected to(Editable with a dropdown), ID (Editable, with a dropdown). Also verify with dropdown the user can change the values.
    ${connection_section_xpath}                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[propertycatageory_extended]
    ...                                                                                      replacing_value={num}
    ...                                                                                      new_value=2
    Log                                                                                      ${connection_section_xpath}

    ${elements} =    Get WebElements                                                         xpath:${connection_section_xpath}
        ${com_connection_prop_dom_list} =    Create List
        FOR   ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${com_connection_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${com_connection_prop_dom_list}
    
    FOR    ${index}    ${item1}    IN ENUMERATE    @{com_connection_prop_dom_list}
        ${item2}=    Get From List    ${com_connction_prop_list}    ${index}
        Should Contain    ${item1}    ${item2}    msg=String '${item1}' at index ${index} does not contain substring '${item2}'
    END  
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][full_address]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][full_address_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][connected_to]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ID]      timeout=3s
    Sleep                                                                                    2s
    
    #Step 7 - Click on various cresnet devices added (QM-AE4,AE1, ST-PC) and verify that the grayed out fields changes the values according to the device or not.
    FOR                                                                                      ${slot_name}        IN        @{SLOT_LIST}
        
        ${slot}=    Set Variable                                                             ${slot_name['slot']}
        ${name}=   Set Variable                                                              ${slot_name['name']}
        ${desc}=   Set Variable                                                              ${slot_name['desc']}
        
        Scroll Element into view                                                             ${slot}
        Click Element                                                                        ${slot}

        ${type_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationTypeId
        Should Be Equal                                                                      ${type_field_value}        Device  
        
        ${name_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationNameId
        Should Be Equal                                                                      ${name_field_value}        ${name}  
        
        ${desc_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationDescriptionId
        Should Be Equal                                                                      ${desc_field_value}        ${desc}  
    END
    
    #Step 8 - Click on QM-AE4 device in cresnet device and in Properties grid > Connection > ID, Change the value of this field(for example: 6) and verify if the 
    # device is now added in IP-IP (IP-ID 6) Changed value.
    Sleep                                                                                    2s
    Scroll Element into view                                                                 xpath://div[contains(@id,'QM-AE4')]
    Click Element                                                                            xpath://div[contains(@id,'QM-AE4')]
    Sleep                                                                                    2s
    ${original_value}=                                                                       SeleniumLibrary.Get Value         id=connectionAddressId
    Sleep                                                                                    2s
    Select From List By Label                                                                id=connectionAddressId        06
    Sleep                                                                                    3s
    ${value}=                                                                                SeleniumLibrary.Get Value        id=configurationAddressId
    Should Contain                                                                           ${value}        06
    
    #Check EULA File Exists in the system
    Check EULA File Exists

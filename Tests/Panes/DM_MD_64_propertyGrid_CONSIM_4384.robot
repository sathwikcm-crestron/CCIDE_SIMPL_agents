*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot



*** Variables ***
@{device_gen_prop_list} =                                                                    Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Serial Number
...                                                                                          Comment
...                                                                                          Extended Comment

@{dmb_device_gen_prop_list} =                                                                Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Comment
...                                                                                          Extended Comment

@{dm_com_connction_prop_list} =                                                              Full Address    
...                                                                                          Connected To
...                                                                                          IP ID
...                                                                                          IP Address / Hostname

@{com_connction_prop_list} =                                                                 Full Address    
...                                                                                          Connected To
...                                                                                          Slot

@{non_editable_field_ids} =                                                                  configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId

@{conn_prop_non_editable_fields} =                                                           configurationAddressId
...                                                                                          connectionIpAddressId

${SLOT_CHANGE_OF_DM_TX_200}=                                                                 //div[contains(@id, 'DMB-4K-I-C (17-24)')]//following::div[contains(@id, 'DM-TX-200-C-2G')]

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4384
${PROJECT_NAME}                                                                              CONSIM_4384

*** Keywords ***
Select and verify value from list
    [Arguments]                                                                              ${xpath}        ${old_value}        ${new_value}
    
    ${selected_value}=                                                                       Get Selected List Value         id=${xpath}
    Should Be Equal                                                                          ${selected_value}    ${old_value}
    Sleep                                                                                    2s
    
    Select From List By Label                                                                id=${xpath}        ${new_value}
    Sleep                                                                                    3s
    
    ${selected_value}=                                                                       Get Selected List Value         id=${xpath}
    Should Be Equal                                                                          ${selected_value}    ${new_value}
    Sleep                                                                                    3s
    
    Select From List By Label                                                                id=${xpath}        ${old_value}
    Sleep                                                                                    3s
    
    ${selected_value}=                                                                       Get Selected List Value         id=${xpath}
    Should Be Equal                                                                          ${selected_value}    ${old_value}
    Sleep                                                                                    3s
    

** Test Cases ***
DM MD 64 Property Grid
    [Tags]                                                                                   regression    panes    vm2    run2    tag6


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a Solutin with SIMPL Project with CP4 Hardware.

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - From devices add DM-MD 64x64, Verify if the device gets added or not.
    Add Device                                                                               DM-MD64x64    0
    
    #Step 3 - Verify that When clicked on IP-ID-03: DM-MD64x64 The properties grid is updated with general and connection sections.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection]      timeout=3s
    
    
    #Step 4 - Verify in Properties grid in General section if following fields are present in the following order: Type (Grayed Out), Name (Grayed Out), 
    # Description (Grayed Out),Serial Number(Editable), Comment (Editable), Extended Comment (Editable)
    
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
    ${device_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${device_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${device_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${device_gen_prop_list}            ${device_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]      timeout=3s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]       text=123
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_serial_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=123
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    Sleep                                                                                    2s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=ABC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${current_value}        ABC  

    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BBC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BBC
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    Sleep                                                                                    2s
    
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
    
    #Step 6 - Verify in Properties grid in Connection section if following fields are present in the following order: Full Address(grayed out), Connected 
    # to(Editable with a dropdown), ID (Editable, with a dropdown), IP Address/Hostname (grayed out). Also verify with dropdown the user can change the values and 
    # the grayed out fields are not editable..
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
        ${item2}=    Get From List    ${dm_com_connction_prop_list}    ${index}
        Should Contain    ${item1}    ${item2}    msg=String '${item1}' at index ${index} does not contain substring '${item2}'
    END  
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][full_address]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][full_address_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][connected_to]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][IP_ID]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ip_address]      timeout=3s
    Sleep                                                                                    2s
    
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][connected_to_prop]    Ethernet Devices
    Select and verify value from list                                                        connectionAddressId        03        05
    Sleep                                                                                    2s
    
    FOR                                                                                      ${prop_id}        IN        @{conn_prop_non_editable_fields}
    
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
    Sleep                                                                                    2s
    
    #Step 7 - Add Device DMB-4k-I-C(1-8) For Input Blades - 01: DM64x64 and verify if the device is added.
    Add Device                                                                               DMB-4K-I-C (1-8)    0
    Sleep                                                                                    2s
    
    #Step 8 - Add Device DM-TX-200-C-2G(DMNet) to Device DMB-4k-I-C(1-8).
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                    2s
    Element Should Be Visible                                                                dom:${CCIDE_ShadowRoot}[devices]
    Click Element                                                                            dom:${CCIDE_ShadowRoot}[devices]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[devices][all]        timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][all]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[devices][all_selcted]
    ...                                                                                      timeout=5s
    Input Text                                                                               xpath:${CCIDE_Locators}[devices][search_box]
    ...                                                                                      text=DM-TX-200-C-2G (DMNet)
    Sleep    5s

    ${status}=         Run keyword and return status     Element Should be visible    dom:document.querySelector('#Programming .k-virtual-scroller') 
    IF    ${status}==True
             Scroll Search Container
    END

    Wait Until Element Is Visible                                                            xpath://span[text()='DM-TX-200-C-2G (DMNet)']        
    ...                                                                                      timeout=10s
    Double Click Element                                                                     locator=xpath://span[text()='DM-TX-200-C-2G (DMNet)']
        
    #Step 9 - Add Device DMB-4K-I-C (17-24) for input blade-03 of DM64x64.
    Add Device                                                                               DMB-4K-I-C (17-24)    0
    Sleep                                                                                    2s
    
    #Step 10 - Click on Input Blade-01:DMB-4k-I-C(1-8) and verify if the Properties grid is updated with general section with the fields Type (grayed out), 
    # Name(grayed out), Description (grayed out), Comment(Editable), Extended Comment(Editable).
    Click Element                                                                            xpath://div[contains(@id,'DMB-4K-I-C (1-8)')]
    
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
    ${device_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${device_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${device_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${dmb_device_gen_prop_list}            ${device_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description_prop]      timeout=3s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=ABC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${current_value}        ABC  

    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BBC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BBC
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    Sleep                                                                                    2s
    
    #Step 11 - Verfiy the grayed out fields are not editable and the editable fields are taking the user given values.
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
    Sleep                                                                                    2s
    
    #Step 12 - Click on the Slot-01:DM-TX-200-C-2G (Slot-02:Ethernet Devices > IP-ID-03:DM-MD64x64 > Input Blades-01: DM64x64 Input Blades > 
    # Input Blade-01: DMB-4k-I-C(1.8) > Slot-01: DM-TX-200-C-2G) and verify that the properties grid is getting updated with general and connection sections.
    Click Element                                                                            xpath://div[contains(@id,'DM-TX-200-C-2G')]
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection]      timeout=3s
    
    #Step 13 - Verify in Properties grid in General section if following fields are present in the following order: Type (Grayed Out), Name (Grayed Out), 
    # Description (Grayed Out),Serial Number(Editable), Comment (Editable), Extended Comment (Editable).
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
    ${device_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${device_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${device_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${device_gen_prop_list}            ${device_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]      timeout=3s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]       text=123
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_serial_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=123
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    Sleep                                                                                    2s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=ABC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${current_value}        ABC  

    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BBC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BBC
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    Sleep                                                                                    2s
    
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
    Sleep                                                                                    2s
    
    #Step 14 - Verify in Properties grid in Connection section if following fields are present in the following order: Full Address(grayed out), Connected 
    # to(Editable with a dropdown), ID (Editable, with a dropdown). Also verify with dropdown the user can change the values and the grayed out fields are not editable.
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
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][slot]      timeout=3s
    Sleep                                                                                    2s
    
    ${original_value}=                                                                       SeleniumLibrary.Get Value    id=configurationAddressId
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Input Text
    ...                                                                                      id=configurationAddressId    New Text
    IF                                                                                       ${status}==False
        Log                                                                                  Text Filed is Disabled
    END
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationAddressId
    Should Be Equal                                                                          ${original_value}    ${current_value}  
    Sleep                                                                                    2s
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][com_prop]    DMB-4K-I-C (1-8)
    Sleep                                                                                    2s
    Select and verify value from list                                                        connectionAddressId        01        03
    
    #Step 15 - In connection Section: Connected To: when clicked on drop down menu, the user should see the other devices that are connected to the DM64x64 Device. Since 
    # DM-TX-200-C-2G was added to Input blade:01: DMB-4k-I-C(1-8), This should be reflected by default in connected to field. But when pressed on drop down menu, verify 
    # the it also shows the other device DMB-4k-1C(17-24) as well.
    Select From List By Index                                                                id=connectionParentId        1
    Sleep                                                                                    3s
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][com_prop]    DMB-4K-I-C (17-24)
    
    #Step 16 - Verify In connected to field when user clicks on drop down menu and chooses the device DMB-4k-I-C(17-24) the device DM-TX-200-C-2G should get added 
    # to Input Blade 03:DMB-4k-I-C(17-24).
    Wait Until Element Is Visible                                                            xpath:${SLOT_CHANGE_OF_DM_TX_200}
    #Check EULA File Exists in the system
    Check EULA File Exists

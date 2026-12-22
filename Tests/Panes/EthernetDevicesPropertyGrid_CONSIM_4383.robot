*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot



*** Variables ***
@{device_gen_prop_list} =                                                                    Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Serial Number
...                                                                                          Comment
...                                                                                          Extended Comment

@{com_connction_prop_list} =                                                                 Full Address    
...                                                                                          Connected To
...                                                                                          IP ID
...                                                                                          IP Address / Hostname

@{ui_project_prop_list} =                                                                    Solution Project
...                                                                                          External Project

@{gen_prop_non_editable_fields} =                                                            configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId

@{conn_prop_non_editable_fields} =                                                           configurationAddressId
...                                                                                          connectionIpAddressId

@{DEVICE_NAMES}                                                                              TSW-1070
...                                                                                          TSW-770
...                                                                                          TST-1080
...                                                                                          TSW-570

&{DEVICE_PROP_VALUE_1}                                                                       name=TSW-1070        desc=10" In-Wall Wired Touch Screen
&{DEVICE_PROP_VALUE_2}                                                                       name=TSW-770         desc=7" Touch Screen
&{DEVICE_PROP_VALUE_3}                                                                       name=TST-1080        desc=TST-1080
&{DEVICE_PROP_VALUE_4}                                                                       name=TSW-570         desc=5" Wired Touch Screen

@{DEVICE_LIST}                                                                               &{DEVICE_PROP_VALUE_1}
...                                                                                          &{DEVICE_PROP_VALUE_2}
...                                                                                          &{DEVICE_PROP_VALUE_3}
...                                                                                          &{DEVICE_PROP_VALUE_4}

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4383
${PROJECT_NAME}                                                                              CONSIM_4383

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
Ethernet Devices Property Grid
    [Tags]                                                                                   regression    panes    vm1    run3    tag4


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a Solution with SIMPL Project with CP4 Hardware

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add 5 Ethernet devices TSW-1070, TSW-770, TST-1080, TSW-570 and verify if the device are added or not.
    Add Devices                                                                              @{DEVICE_NAMES}
    
    #Step 3 - Click on the first device TSW-1070 in Slot-02(Ethernet Devices), Verify in Properties grid is getting updated with 2 sections: General and Connection
    Scroll Element into view                                                                 xpath://div[contains(@id,'TSW-1070')]
    Click Element                                                                            xpath://div[contains(@id,'TSW-1070')]

    #Step 4 - Verify in Properties grid in General section if following fields are present in the following order: Type (Grayed Out), Name (Grayed Out), 
    # Description (Grayed Out), Comment (Editable), Extended Comment (Editable)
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
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_number]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]      timeout=3s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]       text=123
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]    ENTER
    ${serial_text}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_serial_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=123
    Wait Until Element Is Visible                                                            ${serial_text}     timeout=3s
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
    
    FOR                                                                                      ${prop_id}        IN        @{gen_prop_non_editable_fields}
    
        ${original_value}=                                                                    SeleniumLibrary.Get Value    id=${prop_id}
        ${status}=                                                                            Run Keyword And Return Status
        ...                                                                                   Input Text
        ...                                                                                   id=${prop_id}    New Text
        IF                                                                                    ${status}==False
            Log                                                                               Text Filed is Disabled
        END
        ${current_value}=                                                                     SeleniumLibrary.Get Value    id=${prop_id}
        Should Be Equal                                                                        ${original_value}    ${current_value}  
    END
    
    #Step 5 - Verify in Properties grid in Connection section if following fields are present in the following order: Full Address(grayed out), Connected to(Editable 
    # with a dropdown), ID (Editable, with a dropdown), IP Address/Hostname (grayed out). Also verify with dropdown the user can change the values and the grayed out 
    # fields are not editable.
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
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][IP_ID]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ip_address]      timeout=3s
    Sleep                                                                                    2s
    
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][connected_to_prop]    Ethernet Devices
    Select and verify value from list                                                        connectionAddressId        03        07
    
    FOR                                                                                      ${prop_id}        IN        @{conn_prop_non_editable_fields}
    
        ${original_value}=                                                                    SeleniumLibrary.Get Value    id=${prop_id}
        ${status}=                                                                            Run Keyword And Return Status
        ...                                                                                   Input Text
        ...                                                                                   id=${prop_id}    New Text
        IF                                                                                    ${status}==False
            Log                                                                               Text Filed is Disabled
        END
        ${current_value}=                                                                     SeleniumLibrary.Get Value    id=${prop_id}
        Should Be Equal                                                                        ${original_value}    ${current_value}  
    END
    
    #Verify in Properties grid in UI Project section if following fields are present
    ${ui_project_section_xpath}                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[propertycatageory_extended]
    ...                                                                                      replacing_value={num}
    ...                                                                                      new_value=3
    Log                                                                                      ${ui_project_section_xpath}

    ${elements} =    Get WebElements                                                         xpath:${ui_project_section_xpath}
        ${com_ui_project_prop_dom_list} =    Create List
        FOR   ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${com_ui_project_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${com_ui_project_prop_dom_list}
    
    FOR    ${index}    ${item1}    IN ENUMERATE    @{com_ui_project_prop_dom_list}
        ${item2}=    Get From List    ${ui_project_prop_list}    ${index}
        Should Contain    ${item1}    ${item2}    msg=String '${item1}' at index ${index} does not contain substring '${item2}'
    END  
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project]        timeout=3s
    
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][uiproject_prop][solution_project_prop]    None
    Sleep                                                                                    0.2s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]       text=PROJ
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][uiproject_prop][external_project_prop]    ENTER
    ${project_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][uiproject_prop][verify_external_project_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=PROJ
    Wait Until Element Is Visible                                                            ${project_text}     timeout=3s
    Sleep                                                                                    2s
    
    #Step 6 - Click on various Ethernet devices added (CEN-GWEXER, TSW-1070,770,TST-1080) and verify that the grayed out fields changes the values according to the 
    # device or not.
    FOR                                                                                      ${dev_list}        IN        @{DEVICE_LIST}
        
        ${name}=   Set Variable                                                              ${dev_list['name']}
        ${desc}=   Set Variable                                                              ${dev_list['desc']}
        
        Click Element                                                                        xpath://div[contains(@id,'${name}')]

        ${type_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationTypeId
        Should Be Equal                                                                      ${type_field_value}        Device  
        
        ${name_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationNameId
        Should Be Equal                                                                      ${name_field_value}        ${name}  
        
        ${desc_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationDescriptionId
        Should Be Equal                                                                      ${desc_field_value}        ${desc}  
    END
    #Step 7 - Click on QM-AE4 device in cresnet device and in Properties grid > Connection > ID, Change the value of this field(for example: 6) and verify if the 
    # device is now added in IP-IP (IP-ID 6) Changed value.
    Add Device                                                                               QM-AE4        0
    ${id_field_value}=                                                                       SeleniumLibrary.Get Value    id=connectionAddressId
    ${device_full_name}=                                                                     SeleniumLibrary.Get Text    xpath://div[contains(@id,'QM-AE4')]
    Should Contain                                                                           ${device_full_name}    ${id_field_value}            

    Select From List By Label                                                                id=connectionAddressId        14
    Sleep                                                                                    3s
    ${device_full_name}=                                                                     SeleniumLibrary.Get Text    xpath://div[contains(@id,'QM-AE4')]
    Should Contain                                                                           ${device_full_name}    14            
    
    #Check EULA File Exists in the system
    Check EULA File Exists

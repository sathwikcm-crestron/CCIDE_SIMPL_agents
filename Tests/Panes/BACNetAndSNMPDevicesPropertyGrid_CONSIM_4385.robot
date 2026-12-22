*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot



*** Variables ***
@{device_gen_prop_list} =                                                                    Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Comment
...                                                                                          Extended Comment

@{bacnet_gen_prop_list} =                                                                    Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Comment
...                                                                                          Extended Comment
...                                                                                          Objects Available

@{com_connction_prop_list} =                                                                 Full Address    
...                                                                                          Connected To
...                                                                                          Slot
...                                                                                          IP Address / Hostname

@{gen_prop_non_editable_fields} =                                                            configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId

@{bacnet_gen_prop_non_editable_fields} =                                                     configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId
...                                                                                          configurationObjectAvailableId

@{conn_prop_non_editable_fields} =                                                           configurationAddressId
...                                                                                          connectionIpAddressId

@{DEVICE_NAMES}                                                                              SNMP
...                                                                                          BACnet v1.0

&{DEVICE_PROP_VALUE_1}                                                                       name=TSW-1070        desc=10" In-Wall Wired Touch Screen
&{DEVICE_PROP_VALUE_2}                                                                       name=TSW-770         desc=7" Touch Screen
&{DEVICE_PROP_VALUE_3}                                                                       name=TST-1080        desc=TST-1080
&{DEVICE_PROP_VALUE_4}                                                                       name=TSW-570         desc=5" Wired Touch Screen

@{DEVICE_LIST}                                                                               &{DEVICE_PROP_VALUE_1}
...                                                                                          &{DEVICE_PROP_VALUE_2}
...                                                                                          &{DEVICE_PROP_VALUE_3}
...                                                                                          &{DEVICE_PROP_VALUE_4}

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4385
${PROJECT_NAME}                                                                              CONSIM_4385
    

** Test Cases ***
BACNet And SNMP Devices Property Grid
    [Tags]                                                                                   regression    panes    vm2    run3    tag4


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL Project with CP4 Hardware.

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    
    #Step 2 - Add BACnet. , C2I-Remote-Bacnet-Device v1.0 and C2I-Hosted-Bacnet-Device and SNMP.
    Add Devices                                                                              @{DEVICE_NAMES}
    
    #Step 3 - Click on the Slot-09:SNMP and verify if the properties grid is updated with general section and connection section or not.
    Sleep                                                                                    1s
    ${snmp_device_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name_match]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=SNMP
    Wait Until Element Is Visible                                                            ${snmp_device_xpath}    timeout=10s
        
    Click Element                                                                            ${snmp_device_xpath}
    Sleep                                                                                    1s
    
    #Step 4 - Verify if General section contains these fields in this order: Type(grayed out), Name(Grayed out), Description(Grayed out), Comment(Editable), 
    # Extended Comment(Editable) and also verify the grayed out fields are not editable and edtiable fields are taking user values or not.
    ${elements} =    Get WebElements                                                         ${CCIDE_Locators}[propertycatageory]
    Sleep                                                                                    1s
    ${device_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${device_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${device_gen_prop_dom_list}
    Sleep                                                                                    1s
    Lists Should Be Equal                                                                    ${device_gen_prop_list}            ${device_gen_prop_dom_list}
    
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
    
    #Step 5 - Verify if the connection section contains these fields in this order: Full Address (Grayed out), Connected To(Editable with a drop down), 
    # Slot (Editable with a drop down), IP Address/Hostname (Editable).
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
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ip_address]      timeout=3s
    Sleep                                                                                    2s
    
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][com_prop]    09
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ip_address_prop]
    Sleep                                                                                    2s
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ip_address_prop]        COMMAND+a    BACKSPACE
        Sleep                                                                                2s
    ELSE
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ip_address_prop]        CONTROL+a    BACKSPACE
        Sleep                                                                                2s        
    END
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ip_address_prop]       text=1.1.1.1
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][ip_address_prop]    ENTER
    ${ip_address_text}                                                                       Custom Dynamically Change the XPath
    ...                                                                                      xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][verify_ip_address_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=1.1.1.1
    Wait Until Element Is Visible                                                            ${ip_address_text}     timeout=3s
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
    
    
    #Step 6 - Click on Slot-09: BACnet Slot and verify with properties grid if it is updated with general section or not.
    ${bacnet_device_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name_match]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BACnet v1.0
    Wait Until Element Is Visible                                                            ${bacnet_device_xpath}    timeout=10s
        
    Click Element                                                                            ${bacnet_device_xpath} 
    Sleep                                                                                    1s
    
    #Step 7 - Verify in general section, these fields are present in the following order: Type(grayed out), Name(Grayed out), Description(Grayed out), Comment(Editable), 
    # Extended Comment(Editable), Objects Available (grayed out). Also verify if the grayed out field are editable or not and the editable fields are taking user values 
    # or not.
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
    ${device_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${device_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${device_gen_prop_dom_list}
    Lists Should Be Equal                                                                    ${bacnet_gen_prop_list}            ${device_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][objects_available]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][objects_available_prop]      timeout=3s
    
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
    
    ${bacnet_slot_value}=                                                                    SeleniumLibrary.Get Value    id=configurationObjectAvailableId
    Should Be Equal                                                                          ${bacnet_slot_value}    999  
    
    FOR                                                                                      ${prop_id}        IN        @{bacnet_gen_prop_non_editable_fields}
    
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
    
    #Step 8 - Add another device C2I-Remote-Bacnet-Device-v1.0 and click on Slot-09:BACnet and verify in the general section and Objects Available is updating or not.
    Add Device                                                                               C2I-REMOTE-BACNET-DEVICE v1.0    0
    Sleep                                                                                    2s
    Click Element                                                                            ${bacnet_device_xpath} 
    Sleep                                                                                    2s
    ${bacnet_slot_value}=                                                                    SeleniumLibrary.Get Value    id=configurationObjectAvailableId
    Should Be Equal                                                                          ${bacnet_slot_value}    998  
    
    #Check EULA File Exists in the system
    Check EULA File Exists

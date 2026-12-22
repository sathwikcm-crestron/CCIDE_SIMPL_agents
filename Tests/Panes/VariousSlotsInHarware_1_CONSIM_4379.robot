*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot




*** Variables ***
@{slot_gen_prop_list} =                                                                      Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Comment
...                                                                                          Extended Comment

@{com_connction_prop_list} =                                                                 Full Address    
...                                                                                          Connected To
...                                                                                          COM
...                                                                                          Baud Rate
...                                                                                          Data bits
...                                                                                          Stop bits
...                                                                                          Parity
...                                                                                          Pacing
...                                                                                          HWHandshaking
...                                                                                          SWHandshaking
...                                                                                          Protocol
...                                                                                          Format

@{non_editable_field_ids} =                                                                  configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4379
${PROJECT_NAME}                                                                              CONSIM_4379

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
Various Hardware Slots Part_1

    [Tags]                                                                                   regression    panes    vm2    run1    tag4


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a Solution with SIMPL Project with CP4 Hardware

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - In Solution Explorer > Hardware: CP4 > Slot: 01: Cresnet Devices, Click on that and verify if the property grid is updated with the general section or not.
    ${hardware_path}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      identifier_value=${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    
    ${hw_toggel_path}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                      identifier_value=${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_right]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    
    
    Click Element                                                                            ${hardware_path}
    Sleep                                                                                    2s
    
    Double Click Element                                                                     ${hardware_path}
    Sleep                                                                                    2s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[devices][slot1]
    IF                                                                                       ${status}==False
        Click Element                                                                        ${hw_toggel_path}
        Sleep                                                                                3s
    
    END
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot1]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=Cresnet Address
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 3 - Verify if general section has these fields in the following order: 1. Type (grayed out), 2. Name (grayed out), 3. Description (grayed out), 
    # 4. Comment (Editable), 5. Extended Comment (Editable)
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
        ${slot_gen_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${slot_gen_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${slot_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${slot_gen_prop_list}            ${slot_gen_prop_dom_list}
    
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
    
    #Step 4 - Verify if the grayed out fields (Type,Name,Description) are editable or not and also verify if the fields comment and extended comment are taking the user 
    # values.
    FOR                                                                                      ${prop_id}        IN        @{non_editable_field_ids}
    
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
    
    #Step 5 - In Solution Explorer > Hardware: CP4 > Slot: 02: Ethernet Devices, Click on that and verify if the property grid is updated with the general section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot2]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=Ethernet Address
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 6 - Verify if general section has these fields in the following order: 1. Type (grayed out), 2. Name (grayed out), 3. Description (grayed out), 
    # 4. Comment (Editable), 5. Extended Comment (Editable)
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
        ${slot_gen_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${slot_gen_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${slot_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${slot_gen_prop_list}            ${slot_gen_prop_dom_list}
    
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
    
    #Step 7 - Verify if the grayed out fields (Type,Name,Description) are editable or not and also verify if the fields comment and extended comment are taking the user 
    # values.
    FOR                                                                                      ${prop_id}        IN        @{non_editable_field_ids}
    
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
    
    #Step 8 - In Solution Explorer > Hardware: CP4 > Slot: 03: COM Ports, Click on that and verify if the property grid is updated with the general section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot3]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=1 RS323/RS422/RS485 and 2 Full RS-232 Ports
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    
    #Step 9 - Verify if general section has these fields in the following order: 1. Type (grayed out), 2. Name (grayed out), 3. Description (grayed out), 
    # 4. Comment (Editable), 5. Extended Comment (Editable)
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
        ${slot_gen_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${slot_gen_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${slot_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${slot_gen_prop_list}            ${slot_gen_prop_dom_list}
    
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
    
    #Step 10 - Verify if the grayed out fields (Type,Name,Description) are editable or not and also verify if the fields comment and extended comment are taking the 
    # user values.
    FOR                                                                                      ${prop_id}        IN        @{non_editable_field_ids}
    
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
    
    #Step 11 - Inside Slot-03: COM Ports, Select COM-01: COM 2-Way Serial Driver and verify in the properties grid section there are two sections: General and Connection.
    Double Click Element                                                                     xpath:${CCIDE_Locators}[devices][slot3]
    Sleep                                                                                    2s
    
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[devices][slot3_com1]
    IF                                                                                       ${status}==False
        Double Click Element                                                                 xpath:${CCIDE_Locators}[devices][slot3]
        Sleep                                                                                3s
    
    END
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[devices][slot3_com1]    timeout=3s
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot3_com1]
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=COM 2-Way Serial Driver
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 12 - In General Section: Verify if these fields are present in the same order: 1. Type(grayed out), 2. Name (grayed out), 3. Description (grayed out), 
    # 4. Comment (Editable), 5. Extended Comment (Editable), Also verify that the greyed out fields are not editable and editable fields can take the user values.
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
        ${slot_gen_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${slot_gen_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${slot_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${slot_gen_prop_list}            ${slot_gen_prop_dom_list}
    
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
    
    #Step 13 - In Connection Section: Full Address(grayed out), Connected To(not grayed out), COM(not grayed out), Baud Rate(not grayed out), Data bits(not grayed out), 
    # Stop bits(not grayed out), Parity(not grayed out), Pacing(not grayed out), HWHandshaking(not grayed out), SWHandshaking(not grayed out), Protocol(not grayed out), 
    # Format(not grayed out), These fields are present in the following manner and grayed out fields are not editable and the not grayed out fields are editable or not.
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
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][com]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][baud_rate]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][data_bits]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][stop_bits]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][parity]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][pacing]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][hwhandsshaking]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][swhandsshaking]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][protocol]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][format]      timeout=3s
    
    #Step 14 - For COM-01, Check for each field if there is a dropdown or not:
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][connected_to_prop]    COM Ports
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][com_prop]    01
    
    Select and verify value from list                                                        connectionBaudId        9600        115200
    Select and verify value from list                                                        connectionDataBitsId        8        7
    Select and verify value from list                                                        connectionStopBitsId        1        2
    Select and verify value from list                                                        connectionParityId        N        E
    Select and verify value from list                                                        connectionHardwareHandshakingId       (None)        RTS
    Select and verify value from list                                                        connectionSoftwareHandshakingId       (None)        XON
    Select and verify value from list                                                        connectionProtocolId       (RS232)        RS422
    # Select and verify value from list                                                        connectionFormatId      RS-232        RS-422

    #Step 15 - Select COM-02: COM 2-Way Serial Driver and check for these fields are present.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot3_com2]
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=COM 2-Way Serial Driver
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 16 - Check for each field if there is a dropdown or not:
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][connected_to_prop]    COM Ports
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][com_prop]    01
    
    Select and verify value from list                                                        connectionBaudId        9600        115200
    Select and verify value from list                                                        connectionDataBitsId        8        7
    Select and verify value from list                                                        connectionStopBitsId        1        2
    Select and verify value from list                                                        connectionParityId        N        E
    Select and verify value from list                                                        connectionSoftwareHandshakingId       (None)        XON
    
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][protocol_prop]    (RS232)
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][format_prop]    RS-232
    
    #Step 17 - Select COM-03: COM 2-Way Serial Driver and check for these fields are present.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot3_com3]
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][connection]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=COM 2-Way Serial Driver
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 18 - Check for each field if there is a dropdown or not:
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][connected_to_prop]    COM Ports
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][com_prop]    01
    
    Select and verify value from list                                                        connectionBaudId        9600        115200
    Select and verify value from list                                                        connectionDataBitsId        8        7
    Select and verify value from list                                                        connectionStopBitsId        1        2
    Select and verify value from list                                                        connectionParityId        N        E
    Select and verify value from list                                                        connectionSoftwareHandshakingId       (None)        XON
    
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][protocol_prop]    (RS232)
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][connection_prop][format_prop]    RS-232
    
    #Check EULA File Exists in the system
    Check EULA File Exists

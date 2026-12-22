*** Settings ***

Resource                                                                                     Resources/Helper/Helpers.robot




*** Variables ***
@{logic_gen_prop_list} =                                                                     Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Serial Number

@{non_editable_field_ids} =                                                                  configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId

@{logic_prog_hearder_prop_list} =                                                            Encoding Type    
...                                                                                          SDK    
...                                                                                          Program ID Tag
...                                                                                          Programmer
...                                                                                          Dealer
...                                                                                          Comment

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4377
${PROJECT_NAME}                                                                              CONSIM_4377


** Test Cases ***

Hardware Property Grid

    [Tags]                                                                                   regression    panes    vm2    run2    tag6


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a Solution with SIMPL Project with CP4 Hardware

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Click on Hardware: CP4 in solution explorer and verify the Properties grid(if not visible enable it from toolbar > view > Properties) Verify if the 
    # properties is updated with sections General and Program Header
    ${hardware_path}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      identifier_value=${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    
    Click Element                                                                            ${hardware_path}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    #Step 3 - In General Section: Verify if these fields are present in the same order: 1. Type(grayed out), 2. Name (grayed out), 3. Description (grayed out), 
    # 4. Serial Number (Editable), Also verify that the greyed out fields are not editable and editable fields can take values.
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
        ${logic_gen_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${logic_gen_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${logic_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${logic_gen_prop_list}            ${logic_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_number]      timeout=3s
    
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
    
    ${control_sys_nane}                                                                      Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=CP4 Control Processor
    Wait Until Element Is Visible                                                            ${control_sys_nane}     timeout=3s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]       text=ABC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][serial_prop]    ENTER
    ${serial_text}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_serial_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=ABC
    Wait Until Element Is Visible                                                            ${serial_text}     timeout=3s
    
    

    #Step 4 - In Program Header Section: Verify if these fields are present in the same order: 1. Encoding Type (Editable), 2. SDK (grayed out), 3. Program ID Tag 
    # (Editable with a dropdown), 4. Programmer (Editable), 5. Dealer (Editable), 6. Comment (Editable), verify the greyed out fields are not editable.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header]      timeout=3s
    
    ${program_hearder_section_xpath}                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[propertycatageory_extended]
    ...                                                                                      replacing_value={num}
    ...                                                                                      new_value=2
    Log                                                                                      ${program_hearder_section_xpath}

    ${elements} =    Get WebElements                                                         xpath:${program_hearder_section_xpath}
    ${logic_prog_hearder_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            ${status}=       Run Keyword And Return Status    Should Contain                 ${text}    ASCII
            IF                                                                               ${status}==True
                ${text}=            Get Substring                                            ${text}    0    13
            END
            Append To List                                                                   ${logic_prog_hearder_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${logic_prog_hearder_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${logic_prog_hearder_prop_list}            ${logic_prog_hearder_prop_dom_list}
    
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][encoding_type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][sdk]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][sdk_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][program_id_tag]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][programmer]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][dealer]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][commnet]      timeout=3s

    ${original_value}=                                                                       SeleniumLibrary.Get Value    id=programHdrSdkId
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Input Text      id=programHdrSdkId    New Text
    IF                                                                                       ${status}==False
        Log                                                                                  Text Filed is Disabled
    END
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=programHdrSdkId
    Should Be Equal                                                                          ${original_value}    ${current_value}  
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][programmer_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][programmer_prop]       text=BBB
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][programmer_prop]    ENTER
    ${program_text}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][program_header_prop][verify_programmer_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BBB
    Wait Until Element Is Visible                                                            ${program_text}     timeout=3s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][dealer_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][dealer_prop]       text=DEALER
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][dealer_prop]    ENTER
    ${dealer_text}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][program_header_prop][verify_dealer_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=DEALER
    Wait Until Element Is Visible                                                            ${dealer_text}     timeout=3s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][comment_prop]       text=COMMENT
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][comment_prop]    ENTER
    ${comment_text}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][program_header_prop][verify_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=COMMENT
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    

    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][encoding_type_option]    ASCII
    Select From List By Label                                                                xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][encoding_type_option]    UTF16
    Sleep                                                                                    3s
    List Selection Should Be                                                                 xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][encoding_type_option]    UTF16
    Sleep                                                                                    3s
    Select From List By Label                                                                xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][encoding_type_option]    ASCII
    Sleep                                                                                    3s
    List Selection Should Be                                                                 xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][encoding_type_option]    ASCII
    

    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][program_id_tag_prop]    Audio_Distribution
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][program_id_tag_prop_btn]
    Sleep                                                                                    3s
    Mouse Down                                                                               xpath=//li[contains(.,'AV')]
    Click Element                                                                            xpath=//li[contains(.,'AV')]
    Sleep                                                                                    3s
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][program_id_tag_prop]    AV
    Sleep                                                                                    3s
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][program_id_tag_prop_btn]
    Sleep                                                                                    3s
    Mouse Down                                                                               xpath=//li[contains(.,'Audio_Distribution')]
    Click Element                                                                            xpath=//li[contains(.,'Audio_Distribution')]
    Sleep                                                                                    3s
    Page Should Contain Element                                                               xpath:${CCIDE_Locators}[property_grid_properites][program_header_prop][program_id_tag_prop]    Audio_Distribution

    #Step 5 - Verify the details entered while the creation of project are retained in these fields.
    ${hardware_path}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      identifier_value=${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                      replacing_value={control_system-name}
    ...                                                                                      new_value=${CONTROL_SYSTEM}
    
    Wait Until Element Is Visible                                                            ${hardware_path}        timeout=3s
    
    #Check EULA File Exists in the system
    Check EULA File Exists

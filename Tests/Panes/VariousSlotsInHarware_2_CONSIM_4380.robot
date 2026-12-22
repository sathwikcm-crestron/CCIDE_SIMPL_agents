*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot




*** Variables ***
@{slot_gen_prop_list} =                                                                      Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Comment
...                                                                                          Extended Comment

&{SLOT_PROP_VALUE_1}                                                                         slot=${CCIDE_Locators}[devices][slot4]        name=CP4 I/O Ports         desc=Digital Input/Output, Analog Input Card
&{SLOT_PROP_VALUE_2}                                                                         slot=${CCIDE_Locators}[devices][slot5]        name=CP4 Relay             desc=8 Isolated N.O. Relays
&{SLOT_PROP_VALUE_3}                                                                         slot=${CCIDE_Locators}[devices][slot6]        name=CP4 IR                desc=8 Port IR/Serial Card
&{SLOT_PROP_VALUE_4}                                                                         slot=${CCIDE_Locators}[devices][slot7]        name=CP4 System Monitor    desc=System Monitor
&{SLOT_PROP_VALUE_5}                                                                         slot=${CCIDE_Locators}[devices][slot10]       name=CP4 USB-HID           desc=USB port for HID Devices

@{SLOT_LIST}                                                                                 &{SLOT_PROP_VALUE_1}
...                                                                                          &{SLOT_PROP_VALUE_2}
...                                                                                          &{SLOT_PROP_VALUE_3}
...                                                                                          &{SLOT_PROP_VALUE_4}
...                                                                                          &{SLOT_PROP_VALUE_5}

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4380
${PROJECT_NAME}                                                                              CONSIM_4380


** Test Cases ***

Various Hardware Slots Part_2

    [Tags]                                                                                   regression    panes    vm2    run2    tag5


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a Solution with SIMPL Project with CP4 Hardware

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Click on Slot-04: I/O Ports and verify with properties grid if it is updated with general section or not.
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
    
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[devices][slot4]
    IF                                                                                       ${status}==False
        Double Click Element                                                                 ${hardware_path}
    END
    
    Sleep                                                                                    2s
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      xpath:${CCIDE_Locators}[devices][slot4]
    IF                                                                                       ${status}==False
        Click Element                                                                        ${hw_toggel_path}
    END
    
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot4]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=Digital Input/Output, Analog Input Card
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 3 - Verify if the general section has these fields in this order: Type (Grayed Out), Name (Grayed Out), Description (Grayed Out), Comment (Editable), 
    # Extended Comment (Editable) and also verify that grayed out fields are not editable and editable fields are taking user values.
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
    
    #Step 4 - Click on Slot-05: Relays and verify with properties grid if it is updated with general section or not.
    Scroll Project Explorer Container
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot5]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=8 Isolated N.O. Relays
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 5 - Verify if the general section has these fields in this order: Type (Grayed Out), Name (Grayed Out), Description (Grayed Out), Comment (Editable), 
    # Extended Comment (Editable) and also verify that grayed out fields are not editable and editable fields are taking user values.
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
    
    #Step 6 - Click on Slot-06: IR Ports and verify with properties grid if it is updated with general section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot6]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=8 Port IR/Serial Card
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 7 - Verify if the general section has these fields in this order: Type (Grayed Out), Name (Grayed Out), Description (Grayed Out), Comment (Editable), 
    # Extended Comment (Editable) and also verify that grayed out fields are not editable and editable fields are taking user values.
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
    
    #Step 8 - Click on Slot-07: System Monitor and verify with properties grid if it is updated with general section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot7]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=System Monitor
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 9 - Verify if the general section has these fields in this order: Type (Grayed Out), Name (Grayed Out), Description (Grayed Out), Comment (Editable), 
    # Extended Comment (Editable) and also verify that grayed out fields are not editable and editable fields are taking user values.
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
    
    #Step 10 - Click on Slot-08: SNMP Slot and verify with properties grid if it is updated with general section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot8]
    Sleep                                                                                    2s
    
    Element Should Not Be Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]
    
    
    #Step 11 - Click on Slot-09: BACnet Slot and verify with properties grid if it is updated with general section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot9]
    Sleep                                                                                    2s
    
    Element Should Not Be Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]
    
    #Step 12 - Click on Slot-10: USB-HID, Verify with properties grid if it is updated with general section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot10]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    ${updated_desc}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][description_controller_name]
    ...                                                                                      replacing_value={control_system}
    ...                                                                                      new_value=USB port for HID Devices
    Wait Until Element Is Visible                                                            ${updated_desc}     timeout=3s
    
    #Step 13 - Verify if the general section has these fields in this order: Type (Grayed Out), Name (Grayed Out), Description (Grayed Out), Comment (Editable), 
    # Extended Comment (Editable) and also verify that grayed out fields are not editable and editable fields are taking user values.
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
    
    #Step 14 - Click on Slot-15: Xio Cloud Room Slot and verify with properties grid if it gets updated with general section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[devices][slot15]
    Sleep                                                                                    2s
    
    Element Should Not Be Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]
    
    #Step 15 - Verify for each slot when clicked the grayed out fields are getting updated accordingly for example for Slot-01: Cresnet Device, Type: Device, 
    # Name: CP4 Cresnet Device, Description : Crenet Devices.
    FOR                                                                                      ${slot_name}        IN        @{SLOT_LIST}
        
        ${slot}=    Set Variable                                                             ${slot_name['slot']}
        ${name}=   Set Variable                                                              ${slot_name['name']}
        ${desc}=   Set Variable                                                              ${slot_name['desc']}
        
        Click Element                                                                        ${slot}

        ${type_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationTypeId
        Should Be Equal                                                                      ${type_field_value}        Device  
        
        ${name_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationNameId
        Should Be Equal                                                                      ${name_field_value}        ${name}  
        
        ${desc_field_value}=                                                                 SeleniumLibrary.Get Value    id=configurationDescriptionId
        Should Be Equal                                                                      ${desc_field_value}        ${desc}  
    END
    
    #Check EULA File Exists in the system
    Check EULA File Exists

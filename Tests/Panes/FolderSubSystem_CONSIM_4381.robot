*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot




*** Variables ***
@{logic_gen_prop_list} =                                                                     Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Address
...                                                                                          Comment
...                                                                                          Extended Comment
...                                                                                          Speed Keys

@{prog_gen_prop_list} =                                                                      Type    Name    Description

@{non_editable_field_ids} =                                                                  configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId

@{logic_non_editable_field_ids} =                                                            configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId
...                                                                                          configurationAddressId
...                                                                                          configurationSpeedKeyId

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4381
${PROJECT_NAME}                                                                              CONSIM_4381
    

** Test Cases ***
Folder Subsystem Property Grid
    [Tags]                                                                                   regression    panes    vm1    run2    tag5


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a Solution with SIMPL Project with CP4 Hardware

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    3s
    
    #Step 2 - Click on Programming in Solution explorer, and create a SubSystem by right click on Programming and click on Insert Subsystem.
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    2s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    Open Context Menu                                                                        xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]
    ...                                                                                      timeout=3s
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]
    Sleep                                                                                    3s

    #Step 3 - Verify with properties grid if it is getting updated with the General Section or not.
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${current_value}    New Subsystem  
    
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationAddressId
    Should Be Equal                                                                          ${current_value}    S-1  
    
    #Step 4 - Verify if the general section has these fields in this order: Type (Grayed Out), Name (Grayed Out), Description (Grayed Out),Address(Grayed Out), 
    # Comment (Editable), Extended Comment (Editable), Speed Keys (Grayed out) and also verify that grayed out fields are not editable and editable fields are taking 
    # user values.
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
    ${logic_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${logic_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${logic_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${logic_gen_prop_list}            ${logic_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][address]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][speed_keys]      timeout=3s
    
    FOR                                                                                      ${prop_id}        IN        @{logic_non_editable_field_ids}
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
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=FOLDER-1
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${value}=                                                                                SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${value}    FOLDER-1  
        
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BBC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BBC
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    
    #Step 5 - Click on Programming in Solution explorer, Add another Subsystem(Folder) by using keyboard short cut "Alt + S" verify the Subsystem is added under 
    # programming section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    2s
    SeleniumLibrary.Press Keys                                                               ${None}        ALT+s         ENTER
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}   ENTER
    Sleep                                                                                    1s
    
    #Step 6 - Verify with properties grid if it is getting updated with the General Section or not.
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${current_value}    New Subsystem  
    
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationAddressId
    Should Be Equal                                                                          ${current_value}    S-2  
    
    #Step 7 - Verify if the general section has these fields in this order: Type (Grayed Out), Name (Grayed Out), Description (Grayed Out),Address(Grayed Out), 
    # Comment (Editable), Extended Comment (Editable), Speed Keys (Grayed out) and also verify that grayed out fields are not editable and editable fields are taking 
    # user values.
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
    ${logic_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${logic_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${logic_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${logic_gen_prop_list}            ${logic_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][address]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][speed_keys]      timeout=3s
    
    FOR                                                                                      ${prop_id}        IN        @{logic_non_editable_field_ids}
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
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=FOLDER-2
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${value}=                                                                                SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${value}    FOLDER-2  
        
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BQQ
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BQQ
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    
    #Step 8 - Click on Programming in Solution explorer, Add another Subsystem(Folder) by just typing SUB: FOLDER_1 (Using the speed keys method) verify the Subsystem 
    # is added under programming section or not.
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    2s
    SeleniumLibrary.Press Keys                                                                               xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        SUB:FOLDER_1
    SeleniumLibrary.Press Keys                                                                               ${None}        ENTER
    Sleep                                                                                    2s
    
    #Step 9 - Verify with properties grid if it is getting updated with the General Section or not.
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationAddressId
    Should Be Equal                                                                          ${current_value}    S-3  
    
    #Step 10 - Verify if the general section has these fields in this order: Type (Grayed Out), Name (Grayed Out), Description (Grayed Out),Address(Grayed Out), 
    # Comment (Editable), Extended Comment (Editable), Speed Keys (Grayed out) and also verify that grayed out fields are not editable and editable fields are taking 
    # user values.
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
    ${logic_gen_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${logic_gen_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${logic_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${logic_gen_prop_list}            ${logic_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][address]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][speed_keys]      timeout=3s
    
    FOR                                                                                      ${prop_id}        IN        @{logic_non_editable_field_ids}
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
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=FOLDER-3
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
    ${value}=                                                                                SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${value}    FOLDER-3  
        
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BAC
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
    ${comment_text}                                                                          Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=BAC
    Wait Until Element Is Visible                                                            ${comment_text}     timeout=3s
    
    #Step 11 - Verify in Comment field the value entered during the creation of the subsystem that is FOLDER_1 should be retained.
    ${current_value}=                                                                        SeleniumLibrary.Get Value    id=configurationCommentId
    Should Be Equal                                                                          ${current_value}    FOLDER-3  
    
    #Check EULA File Exists in the system
    Check EULA File Exists

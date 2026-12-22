*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot



*** Variables ***
@{MODULE_NAMES}                                                                              Animator v1.1 (cm)
...                                                                                          Adagio (ADMS) OSD Navigation v1.0 (cm)            

@{LOGIC_LIST}                                                                                JK Flip Flop 
...                                                                                          Toggle
...                                                                                          NAND
...                                                                                          Analog Flip
...                                                                                          Serial I/O

@{LOGIC_LIST_1}                                                                              NAND
...                                                                                          Analog Flip

@{prog_gen_prop_list} =                                                                      Type    Name    Description

@{logic_gen_prop_list} =                                                                     Type    
...                                                                                          Name    
...                                                                                          Description
...                                                                                          Address
...                                                                                          Comment
...                                                                                          Extended Comment
...                                                                                          Speed Keys

@{logic_signal_prop_list} =                                                                  Name    
...                                                                                          Type    
...                                                                                          Prompt
...                                                                                          Data Type

@{logic_inputs_prop_list} =                                                                  Range    Count    

@{logic_parameter_prop_list} =                                                               Name    
...                                                                                          Type    
...                                                                                          Encoding Type
...                                                                                          Default Value
...                                                                                          Short Description
...                                                                                          Long Description
...                                                                                          Notes

@{logic_parameters_prop_list} =                                                              Range    Input Count        Output Count    

@{non_editable_field_ids} =                                                                  configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId

@{logic_non_editable_field_ids} =                                                            configurationTypeId
...                                                                                          configurationNameId
...                                                                                          configurationDescriptionId
...                                                                                          configurationAddressId
...                                                                                          configurationSpeedKeyId

@{logic_sig_non_editable_field_ids} =                                                        symbolJoinName
...                                                                                          symbolJoinDirection
...                                                                                          symbolJoinPromptId
...                                                                                          symbolJoinSignalTypeId

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4378
${PROJECT_NAME}                                                                              CONSIM_4378


** Test Cases ***

Programming Property Grid

    [Tags]                                                                                   regression    panes    vm1    run4    known_failure_2026_09_25    tag5


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a Solution with SIMPL Project with CP4 Hardware

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Click on Programming in Solution explorer, Verify if properties grid is updated with general section
    
    Click Element                                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                    2s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=3s
    
    #Step 3 - Verify in General Section: Type (grayed out), Name (grayed out), Description (grayed out), fields are present in same order or not.
    ${elements} =    Get WebElements                                                         xpath:${CCIDE_Locators}[propertycatageory]
        ${prog_gen_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${prog_gen_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${prog_gen_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${prog_gen_prop_list}            ${prog_gen_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name_prop]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description_prop]      timeout=3s
    
    #Step 4 - Verify if grayed out fields are editable or not. Type (grayed out), Name (grayed out), Description (grayed out)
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
    
    #Step 5 - Add 5 Symbols and any 2 modules (JK Flip Flop, Toggle, nand, and, Analog Flip, Serial I/O)
    Add Modules                                                                              @{MODULE_NAMES}

    #FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                              @{LOGIC_LIST}
    #END

    #Step 6 - Click on each symbol once in programming tree and verify the properties grid is getting updated with general section or not.
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]

        ${speedkey_path}=                                                                    Custom Dynamically Change the XPath
        ...                                                                                  xpath:${CCIDE_Locators}[property_grid_properites][general_prop][verify_speed_keys]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
    
        Wait Until Element Is Visible                                                        ${speedkey_path}        timeout=3s
    
    END

    #Step 7 - Verify these fields are present in the general section: Type (grayed out), Name (grayed out), Description (grayed out), Address (grayed out), 
    # Comment (Editable), Extended Comment (Editable), Speed keys (grayed out), in the same order given..
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]

        ${elements} =    Get WebElements                                                     xpath:${CCIDE_Locators}[propertycatageory]
        ${logic_gen_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${logic_gen_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${logic_gen_prop_dom_list}
    
        Lists Should Be Equal                                                                ${logic_gen_prop_list}            ${logic_gen_prop_dom_list}
    
    END

    #Step 8 - Verify the greyed out fields are not editable(Type,Name,Description,Address,Speed Keys) and editable fields like Comment and Extended comment can take 
    # the values given by the user.
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]

        FOR                                                                                  ${prop_id}        IN        @{logic_non_editable_field_ids}
            ${original_value}=                                                               SeleniumLibrary.Get Value    id=${prop_id}
            ${status}=                                                                       Run Keyword And Return Status
            ...                                                                              Input Text
            ...                                                                              id=${prop_id}    New Text
            IF                                                                               ${status}==False
                Log                                                                          Text Filed is Disabled
            END
            ${current_value}=                                                                SeleniumLibrary.Get Value    id=${prop_id}
            Should Be Equal                                                                  ${original_value}    ${current_value}  
        END
        
        Click Element                                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
        Sleep                                                                                2s
        Input Text                                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=ABC
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
        
        Click Element                                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
        Sleep                                                                                2s
        Input Text                                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BBC
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
        ${comment_text}                                                                      Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=BBC
        Wait Until Element Is Visible                                                        ${comment_text}     timeout=3s
    END

    #Step 9 - Verify each non editable or grayed out fields for each device is getting updated with values according to the device selected.
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]

        ${speedkey_path}=                                                                    Custom Dynamically Change the XPath
        ...                                                                                  xpath:${CCIDE_Locators}[property_grid_properites][general_prop][verify_speed_keys]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${logic_name}
    
        Wait Until Element Is Visible                                                        ${speedkey_path}        timeout=3s
    END

    #Step 10 - Open all the symbols in detailed views, click on the analog flipflop symbol detailed view and check if the properties grid is getting updated with the 
    # sections : 1. General, 2. Signal, 3. Inputs
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s
        Open Context Menu                                                                    xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_property]        timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal]        timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs]      timeout=3s
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                   ${status}==True
            Close Device Logic Module
        END
    END

    #Step 11 - Verify in General Section: Type (grayed out), Name (grayed out), Description (grayed out), Address (grayed out), Comment (Editable), Extended 
    # Comment (Editable), Speed Keys (grayed out), fields are present in same order or not.
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s
        Open Context Menu                                                                    xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        
        ${elements} =    Get WebElements                                                     xpath:${CCIDE_Locators}[propertycatageory]
        ${logic_gen_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${logic_gen_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${logic_gen_prop_dom_list}
    
        Lists Should Be Equal                                                                ${logic_gen_prop_list}            ${logic_gen_prop_dom_list}
    
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type]        timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][type_prop]        timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][name_prop]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][description_prop]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][address]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][address_prop]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][speed_keys]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][speedkey_prop]      timeout=3s
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                   ${status}==True
            Close Device Logic Module
        END
    END
    
    
    #Step 12 - Verify the grayed out fields (Type,Name,Description,Address,Speed Keys) should not be editable and editable fields(Comment and Extended comment) is 
    # taking user values.
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s
        Open Context Menu                                                                    xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        
        FOR                                                                                  ${prop_id}        IN        @{logic_non_editable_field_ids}
            ${original_value}=                                                               SeleniumLibrary.Get Value    id=${prop_id}
            ${status}=                                                                       Run Keyword And Return Status
            ...                                                                              Input Text
            ...                                                                              id=${prop_id}    New Text
            IF                                                                               ${status}==False
                Log                                                                          Text Filed is Disabled
            END
            ${current_value}=                                                                SeleniumLibrary.Get Value    id=${prop_id}
            Should Be Equal                                                                  ${original_value}    ${current_value}  
        END
    
        Click Element                                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
        Sleep                                                                                2s
        Input Text                                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]       text=ABC
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]    ENTER
        
        Click Element                                                                        xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
        Sleep                                                                                2s
        Input Text                                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]       text=BBC
        SeleniumLibrary.Press Keys                                                           xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
        ${comment_text}                                                                      Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=BBC
        Wait Until Element Is Visible                                                        ${comment_text}     timeout=3s
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                   ${status}==True
            Close Device Logic Module
        END
    END 

    #Step 13 - Verify in Signal Section the following fields are present in the given order or not: 1. Name (greyed out), 2. Type (greyed out), 3. Prompt (greyed out), 
    # 4. Data type (greyed out), Also verify that none of these fields are editable..
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s
        Open Context Menu                                                                    xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        
        ${signal_section_xpath}                                                              Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[propertycatageory_extended]
        ...                                                                                  replacing_value={num}
        ...                                                                                  new_value=2
        Log                                                                                  ${signal_section_xpath}

        ${elements} =    Get WebElements                                                     xpath:${signal_section_xpath}
        ${logic_signal_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${logic_signal_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${logic_signal_prop_dom_list}
    
        Lists Should Be Equal                                                                ${logic_signal_prop_list}            ${logic_signal_prop_dom_list}
    
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal_prop][name]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal_prop][name_prop]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal_prop][type]        timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal_prop][type_prop]        timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal_prop][prompt]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal_prop][prompt_prop]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal_prop][data_type]        timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][signal_prop][data_type_prop]        timeout=3s
        
        FOR                                                                                  ${prop_id}        IN        @{logic_sig_non_editable_field_ids}
            ${original_value}=                                                               SeleniumLibrary.Get Value    id=${prop_id}
            ${status}=                                                                       Run Keyword And Return Status
            ...                                                                              Input Text
            ...                                                                              id=${prop_id}    New Text
            IF                                                                               ${status}==False
                Log                                                                          Text Filed is Disabled
            END
            ${current_value}=                                                                SeleniumLibrary.Get Value    id=${prop_id}
            Should Be Equal                                                                  ${original_value}    ${current_value}  
        END
    
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                   ${status}==True
            Close Device Logic Module
        END
    END
    
    #Step 14 - Verify in the Inputs Section these two fields are present in this order: 1. Range, 2. Count and Range field should not be editable and count should be 
    # editable for analog flip symbol detailed view(which is currently open and highlighted).
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
        Click Element                                                                        xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s
        Open Context Menu                                                                    xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                3s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        
        ${inputs_section_xpath}                                                              Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[propertycatageory_extended]
        ...                                                                                  replacing_value={num}
        ...                                                                                  new_value=3
        
        ${elements} =    Get WebElements                                                     xpath:${inputs_section_xpath}
        ${logic_inputs_prop_dom_list} =    Create List
        FOR    ${element}    IN    @{elements}
            ${text} =    SeleniumLibrary.Get Text                                            ${element}
            Append To List                                                                   ${logic_inputs_prop_dom_list}    ${text}
        END
        Log To Console                                                                       ${logic_inputs_prop_dom_list}
    
        Lists Should Be Equal                                                                ${logic_inputs_prop_list}            ${logic_inputs_prop_dom_list}
    
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][range]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][range_prop]      timeout=3s
        Wait Until Element Is Visible                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count]        timeout=3s
        
        ${original_value}=                                                                   SeleniumLibrary.Get Value    id=symbolListMaxId
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Input Text
        ...                                                                                  id=symbolListMaxId    New Text
        IF                                                                                   ${status}==False
            Log                                                                              Text Filed is Disabled
        END
        ${current_value}=                                                                    SeleniumLibrary.Get Value    id=symbolListMaxId
        Should Be Equal                                                                      ${original_value}    ${current_value}  
        
        ${status}=                                                                           Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible
        ...                                                                                  dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                   ${status}==True
            Close Device Logic Module
        END
    END
    
    #Step 15 - For Count field verify if it takes negative value or zero or any value above 999 . (Enter the value and press enter and then check).
    FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST_1}
        Double Click Element                                                                  xpath://div[contains(@id,'${logic_name}')]
        Sleep                                                                                 2s
        Click Element                                                                         xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]
        Sleep                                                                                 2s
        ${os_name}=                                                                                                   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]        COMMAND+a    BACKSPACE
            Sleep                                                                             2s
            Input Text                                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]        text=0 
        ELSE
            SeleniumLibrary.Press Keys                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]          CONTROL+a    BACKSPACE
            Sleep                                                                             2s
            Input Text                                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]        text=0
        END
        
        Sleep                                                                                 2s
        SeleniumLibrary.Press Keys                                                            xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]          ENTER
        Sleep                                                                                 2s
            
        ${count}=                                                                             Get Element Count        ${CCIDE_Locators}[signals][number_of_signals_present]
        ${int_value}=    Convert To Integer                                                   ${count}
        Should Be Equal As Integers                                                           ${int_value}        1

        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]        COMMAND+a    BACKSPACE
            Sleep                                                                             2s
            Input Text                                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]        text=100 
        ELSE
            SeleniumLibrary.Press Keys                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]          CONTROL+a    BACKSPACE
            Sleep                                                                             2s
            Input Text                                                                        xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]        text=100
        END
        
        Sleep                                                                                 2s
        SeleniumLibrary.Press Keys                                                            xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop]          ENTER
        Sleep                                                                                 2s
            
        ${count}=                                                                             Get Element Count        ${CCIDE_Locators}[signals][number_of_signals_present]
        #${int_value}=    Convert To Integer                                                   ${count}
        Should Not Be Equal As Integers                                                       ${count}        1

        ${status}=                                                                            Run Keyword And Return Status
        ...                                                                                   Element Should Be Visible
        ...                                                                                   dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                    ${status}==True
            Close Device Logic Module
        END    
    END  
    
    #Step 16 - Select the detialed view for toggle and verify in input sections the count field is disabled or not.
    Double Click Element                                                                     xpath://div[contains(@id,'Toggle')]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop_disabled]        timeout=3s       
    Double Click Element                                                                     xpath:${CCIDE_Locators}[property_grid_properites][inputs_prop][count_prop_disabled]
    Sleep                                                                                    2s
    Wait Until Element Is Not Visible                                                        xpath:${CCIDE_Locators}[signals][input_field_signal]    timeout=3s 
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                       ${status}==True
        Close Device Logic Module
    END    
    #Step 17 - Open the detailed view of Serial I/O and click on the parameters in the detailed view and verify if General, Parameter, Parameters sections are present 
    # in the properties grid or not.
    Double Click Element                                                                     xpath://div[contains(@id,'Serial I/O')]
    Sleep                                                                                    3s
    Click Element                                                                            xpath://div[contains(@id, 'P2')]
    Sleep                                                                                    3s
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][general_property]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameter]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameters]      timeout=3s
    
    #Step 18 - In Parameter Section verify if these fields are present or not in this order: Name (Grayed out), Type(Grayed out), Encoding type(Editable), 
    # Default values(Grayed out), Short description(editable), Long description(editable), Note(editable), and also verify the grayed out fields are not editable and 
    # the edtable fields are taking user given values.
    ${parameter_section_xpath}                                                               Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[propertycatageory_extended]
    ...                                                                                      replacing_value={num}
    ...                                                                                      new_value=2
    Log                                                                                      ${parameter_section_xpath}

    ${parameter_elements} =    Get WebElements                                               xpath:${parameter_section_xpath}
    ${logic_parameter_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{parameter_elements}
        ${ptext} =    SeleniumLibrary.Get Text                                               ${element}
        ${status}=       Run Keyword And Return Status    Should Contain                     ${ptext}    ASCII
        IF                                                                                   ${status}==True
            ${ptext}=            Get Substring                                               ${ptext}    0    13
        END
        Append To List                                                                       ${logic_parameter_prop_dom_list}    ${ptext}
    END
    Log To Console                                                                           ${logic_parameter_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${logic_parameter_prop_list}            ${logic_parameter_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][name_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][type_prop]        timeout=3s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][default_value_prop]        timeout=3s
    
    Page Should Contain Element                                                              xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][encoding_type_option]    ASCII
    Select From List By Label                                                                xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][encoding_type_option]    UTF16
    Sleep                                                                                    3s
    List Selection Should Be                                                                 xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][encoding_type_option]    UTF16
    Sleep                                                                                    3s
    Select From List By Label                                                                xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][encoding_type_option]    ASCII
    Sleep                                                                                    3s
    List Selection Should Be                                                                 xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][encoding_type_option]    ASCII
    
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][short_desc_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][short_desc_prop]        text=COMMENT
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][short_desc_prop]        ENTER
    ${short_desc_text}                                                                       Custom Dynamically Change the XPath
    ...                                                                                      xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][verify_short_desc_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=COMMENT
    Wait Until Element Is Visible                                                            ${short_desc_text}     timeout=3s
    Sleep                                                                                    2s
    
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][long_desc_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][long_desc_prop]       text=LONG_COMMENT
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][long_desc_prop]    ENTER
    ${long_desc_text}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][parameter_prop][verify_long_desc_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=LONG_COMMENT
    Wait Until Element Is Visible                                                            ${long_desc_text}     timeout=3s
    
    Sleep                                                                                    2s
    Click Element                                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][notes_prop]
    Sleep                                                                                    2s
    Input Text                                                                               xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][notes_prop]       text=NOTESSSS
    SeleniumLibrary.Press Keys                                                               xpath:${CCIDE_Locators}[property_grid_properites][parameter_prop][notes_prop]    ENTER
    ${notes_text}                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][parameter_prop][verify_notes_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=NOTESSSS
    Wait Until Element Is Visible                                                            ${notes_text}     timeout=3s
    Sleep                                                                                    2s
    
    #Step 19 - In Parameters Section verify if these fields are present or not in this order: Range(grayed out), Input count(editable, increment/decrement), 
    # Output count(increment/decrement). Also verify the grayed out fields are not editable and editable ones are taking the values and try to increment the input count 
    # and output count and verify if it is reflected in the detailed view or not.
    ${parameters_section_xpath}                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[propertycatageory_extended]
    ...                                                                                      replacing_value={num}
    ...                                                                                      new_value=3
    Log                                                                                      ${parameters_section_xpath}

    ${elements} =    Get WebElements                                                         xpath:${parameters_section_xpath}
    ${logic_parameters_prop_dom_list} =    Create List
    FOR    ${element}    IN    @{elements}
        ${text} =    SeleniumLibrary.Get Text                                                ${element}
        Append To List                                                                       ${logic_parameters_prop_dom_list}    ${text}
    END
    Log To Console                                                                           ${logic_parameters_prop_dom_list}
    
    Lists Should Be Equal                                                                    ${logic_parameters_prop_list}            ${logic_parameters_prop_dom_list}
    
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[property_grid_properites][parameters_prop][range_prop]        timeout=3s
    
    ${status}=                                                                               Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                       ${status}==True
        Close Device Logic Module
    END    
    
    #Check EULA File Exists in the system
    Check EULA File Exists

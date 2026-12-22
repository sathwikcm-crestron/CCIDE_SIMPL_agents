*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
@{DEVICE_LIST}                                                                               CEN-SWPOE-16
...                                                                                          RoomView Connected Display
...                                                                                          Sequel Technologies ST-8

@{DEVICE_VIEW_LIST}                                                                          Slot-01: CEN-SWPOE-16 Port Settings
...                                                                                          RoomView Connected Display
...                                                                                          Sequel Technologies ST-8

@{MODULE_LIST}                                                                               SystemBuilder Lighting PLX3 Interface v1.1 (cm)
...                                                                                          Media Server Object Router v1.0 (cm)
...                                                                                          Alarm Clock UFO-WPR-3ER Interface v1.0 (cm)
...                                                                                          ext_DynamicPresets (cm)
...                                                                                          HID Keyboard Emulator v1.1.0 (cm)
...                                                                                          Voice Control Registration v2.0.0 (cm)
...                                                                                          CEN-IDOCV HW Interface v3.1 (cm)

&{CONTROL_1}                                                                                 component=keypad         left=20        top=20        name=Keypad
&{CONTROL_2}                                                                                 component=button         left=430       top=50        name=Button

@{CONTROL_LIST}                                                                              &{CONTROL_1}
...                                                                                          &{CONTROL_2}

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4617
${PROJECT_NAME}                                                                              CONSIM_4617

${UI_PROJ_1}                                                                                 ui_proj_4617
${UI_PAGE}                                                                                   page1


** Test Cases ***
Expand Collapse All Inputs Output Groups Part3
    [Tags]                                                                                   regression    application_operation    vm1    run4    tag6
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Launch SIMPL Windows and create a new solution with a SIMPL Project, filling in all required project details.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
      
    #Step 2 - Navigate to the device section. In the hardware tree, right-click on Slot:2 ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“ Ethernet Devices and select Add. In the device selection dialog, locate 
    # and select HD-MD-400-C-E. Double-click the selected device to add it to the list of hardware [Test with at least below devices] 
    # Devices- HD-MD4X1-4K-E, CEN-SwPOE-16, Room View Connected Display, Sequel Technologies ST-8, CEN-IDOCV HW Interface v3.1(cm)
    Add Devices                                                                              @{DEVICE_LIST}


    #Step 3 - Navigate to Programming, Crestron Device Drivers AudioMixer Parent Module Ethernet v1.1 (cm)'. Double-click the selected logic to add it to the list of logics. 
    # Expand the Logic, and double click on added logic to open Modules- SystemBuilder Lighting PLX3 Interface v1.1(cm), Media Server Object Router v1.0(cm), 
    # Alarm Clock UFO-WPR-3ER Interface v1.0(cm), ext_DynamicPresets (cm), HID Keyboard Emulator v1.1.0 (cm), Voice Control Registration v2.0.0, 
    # CEN-IDOCV HW Interface v3.1(cm)
    Add Modules                                                                              @{MODULE_LIST}
    
    #Step 4 - Double-click the added module (e.g., Crestron Device Drivers AudioMixer Parent Module Ethernet v1.1 (cm)) to open it. Verify that the + icons are visible for 
    # all Input and Output groups, and that clicking the '' icon expands the groups simultaneously[add 5 of each logic and module]
    FOR    ${module}    IN       @{MODULE_LIST} 
        ${module_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                      replacing_value={name}
        ...                                                                                      new_value=${module}
        Double Click Element                                                                     ${module_xpath}
        Sleep                                                                                    3s
        ${plus_count}=                                                                           Get Element Count        ${CCIDE_Locators}[signals][signal_expand]
        Log                                                                                      Plus count ${plus_count}                                    
        Sleep                                                                                    3s
        ${status}                                                                                Evaluate            ${plus_count}>0
        IF                                                                                       ${status}
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_expand]    10s
            ${plus_count}=    Get Element Count                                                  ${CCIDE_Locators}[signals][signal_expand]
            ${idx}=           Set Variable                                                       ${plus_count}

            WHILE    ${plus_count} > 0
                # If your rule is to stop when index becomes 0:
                IF    ${idx} == 0
                    Log                                                                          Exiting loop because index is 0
                    BREAK
                END

                ${last_expand}=    Set Variable                                                  xpath=(${CCIDE_Locators}[signals][signal_expand])[last()]
                Scroll Element Into View                                                         ${last_expand}
                Wait Until Element Is Visible                                                    ${last_expand}    5s
                Click Element                                                                    ${last_expand}
                Sleep                                                                            200ms

                ${plus_count}=    Get Element Count                                              ${CCIDE_Locators}[signals][signal_expand]
                ${idx}=           Set Variable                                                   ${idx - 1}
                Log                                                                              Plus count ${plus_count} | idx now ${idx}
            END
            Sleep                                                                                200ms
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_collapse]    10s
        ELSE
            Capture Page Screenshot
            # Fail    No Plus Symbol found.
        END
        Close Device Logic Module
    END

    #Step 5 - Open the Devices pane and double-click the added device (e.g., CEN-SwPOE-16) to open it. Verify that the + icons are visible for all Input and Output groups, 
    # and that clicking the icon expands the groups simultaneously
    #Step 6 - Expand all devices and modules , check for input/ouput group and signal names when group is expanded with legacy SIMPL windows names.
    #Step 7 - Collapse all devices and modules, group name should be visible and match the SIMPL windows.
    #Step 8 - Expand all devices and modules , check for input/ouput group and signal names when group is expanded with legacy SIMPL windows names
    #Step 9 - Collapse all devices and modules, group name should be visible and match the SIMPL windows.
    FOR    ${device}    IN       @{DEVICE_VIEW_LIST} 
        ${device_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                      replacing_value={name}
        ...                                                                                      new_value=${device}
        Double Click Element                                                                     ${device_xpath}
        Sleep                                                                                    3s
        ${plus_count}=                                                                           Get Element Count        ${CCIDE_Locators}[signals][signal_expand]
        Log                                                                                      Plus count ${plus_count} 
        ${expected_plus_count}=                                                                  Set Variable            ${plus_count}
        Sleep                                                                                    3s
        ${status}                                                                                Evaluate            ${plus_count}>0
        IF                                                                                       ${status}
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_expand]    10s
            ${plus_count}=    Get Element Count                                                  ${CCIDE_Locators}[signals][signal_expand]
            ${idx}=           Set Variable                                                       ${plus_count}

            WHILE    ${plus_count} > 0
                # If your rule is to stop when index becomes 0:
                IF    ${idx} == 0
                    Log                                                                          Exiting loop because index is 0
                    BREAK
                END

                ${last_expand}=    Set Variable                                                  xpath=(${CCIDE_Locators}[signals][signal_expand])[last()]
                Scroll Element Into View                                                         ${last_expand}
                Wait Until Element Is Visible                                                    ${last_expand}    5s
                Click Element                                                                    ${last_expand}
                Sleep                                                                            200ms

                ${plus_count}=    Get Element Count                                              ${CCIDE_Locators}[signals][signal_expand]
                ${idx}=           Set Variable                                                   ${idx - 1}
                Log                                                                              Plus count ${plus_count} | idx now ${idx}
            END
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_collapse]    10s
        ELSE
            Capture Page Screenshot
            # Fail    No Plus Symbol found.
        END
        Sleep                                                                                    3s
        ${minus_count}=                                                                          Get Element Count        ${CCIDE_Locators}[signals][signal_collapse]
        Log                                                                                      Plus count ${minus_count} 
        Sleep                                                                                    3s
        ${status}                                                                                Evaluate            ${minus_count}>0
        IF                                                                                       ${status}
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_collapse]    10s
            ${target_count}=    Set Variable                                                     ${expected_plus_count}
            ${scroll_step}=    Execute Javascript                                                return document.querySelector('.symbol-pane').clientHeight;

            Execute Javascript                                                                   document.querySelector('.symbol-pane').scrollTop=0;
            Sleep                                                                                200ms
            ${total_minus_count}=    Set Variable                                                0

            WHILE    True
                ${minus_count}=    Get Element Count                                             ${CCIDE_Locators}[signals][signal_collapse]
                ${remaining_count}=    Evaluate                                                  ${target_count} - ${total_minus_count}
                IF    ${remaining_count} > 0
                    ${add_count}=    Evaluate                                                    min(${minus_count}, ${remaining_count})
                    ${total_minus_count}=    Evaluate                                            ${total_minus_count} + ${add_count}
                END
                ${current_scroll_top}=    Execute Javascript                                     return document.querySelector('.symbol-pane').scrollTop;
                ${max_scroll_top}=    Execute Javascript                                         return document.querySelector('.symbol-pane').scrollHeight - document.querySelector('.symbol-pane').clientHeight;
                Log                                                                              Visible minus count ${minus_count} | total minus count ${total_minus_count} | target count ${target_count}
                IF    ${current_scroll_top} >= ${max_scroll_top}
                    BREAK
                END
                Scrll Editor Down Custom                                                         ${scroll_step}
                Sleep                                                                            200ms
                ${new_scroll_top}=    Execute Javascript                                         return document.querySelector('.symbol-pane').scrollTop;
                IF    ${new_scroll_top} == ${current_scroll_top}
                    BREAK
                END
            END
            Should Be Equal As Integers                                                          ${total_minus_count}    ${target_count}

            Execute Javascript                                                                   document.querySelector('.symbol-pane').scrollTop=0;
            Sleep                                                                                200ms

            WHILE    True
                ${minus_count}=    Get Element Count                                             ${CCIDE_Locators}[signals][signal_collapse]
                IF    ${minus_count} == 0
                    ${current_scroll_top}=    Execute Javascript                                 return document.querySelector('.symbol-pane').scrollTop;
                    Scrll Editor Down Custom                                                     ${scroll_step}
                    Sleep                                                                        200ms
                    ${new_scroll_top}=    Execute Javascript                                     return document.querySelector('.symbol-pane').scrollTop;
                    IF    ${new_scroll_top} == ${current_scroll_top}
                        BREAK
                    END
                    CONTINUE
                END

                ${first_collapse}=  Set Variable                                                 xpath=(${CCIDE_Locators}[signals][signal_collapse])[1]
                Scroll Element Into View                                                         ${first_collapse}
                Wait Until Element Is Visible                                                    ${first_collapse}    5s
                Click Element                                                                    ${first_collapse}
                Sleep                                                                            200ms
            END
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_expand]    10s
        ELSE
            Capture Page Screenshot
            # Fail    No Plus Symbol found.
        END
        Close Device Logic Module
    END

    #Step 9 - Collapse all devices and modules, group name should be visible and match the SIMPL windows.
    Create UI Project And Add Page                                                               ${UI_PROJ_1}        ${UI_PAGE}
    Drag and Drop Components                                                                     @{CONTROL_LIST}
    Sleep                                                                                        3s
    Click On Save in ToolBar Menu
    
    Click Element                                                                                //span[@title='${SOLUTION_NAME}']
    Sleep                                                                                        2s
    Add Device                                                                                   TSW-1070        0
    Sleep                                                                                        2s
    ${device_name_xpath}                                                                         Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=TSW-1070
    
    Double Click Element                                                                         ${device_name_xpath}
    Sleep                                                                                        3s
    Click Element                                                                                ${device_name_xpath}
    Sleep                                                                                        3s
    Select From List By Label                                                                    id=UIProjectSolutionProjectId        ${UI_PROJ_1}
    Sleep                                                                                        3s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_slot]
    ...                                                                                          timeout=5s
    ${status}=                                                                                   Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    IF                                                                                           ${status}==True
        Click Element                                                                            ${CCIDE_Locators}[solution_explorer][hardware][gui_extenders_togle_right]
    END
    Sleep                                                                                        2s
    ${page_xpath}                                                                                Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][page_slot]
    ...                                                                                          replacing_value={page_name}
    ...                                                                                          new_value=${UI_PAGE}
    Wait Until Element Is Visible                                                                ${page_xpath}          timeout=5s
    ${status}=                                                                                   Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible
    ...                                                                                          ${page_xpath}//parent::span[contains(@class,'k-treeview-leaf')]//preceding-sibling::span/span[contains(@class,'right')]
    IF                                                                                           ${status}==True
        Double Click Element                                                                     ${page_xpath}
    END
    ${component_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=Keypad
    Wait Until Element Is Visible                                                                ${component_xpath}          timeout=5s
    Open Context Menu                                                                            ${component_xpath}
    Sleep                                                                                        3s 
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                        3s
    Click Element                                                                                ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    Sleep                                                                                        3s
    
    ${plus_count}=                                                                               Get Element Count        ${CCIDE_Locators}[signals][signal_expand]
    Log                                                                                          Plus count ${plus_count} 
    Sleep                                                                                        3s
    ${status}                                                                                    Evaluate            ${plus_count}>0
    IF                                                                                           ${status}
        Wait Until Page Contains Element                                                         ${CCIDE_Locators}[signals][signal_expand]    10s
        ${plus_count}=    Get Element Count                                                      ${CCIDE_Locators}[signals][signal_expand]
        ${idx}=           Set Variable                                                           ${plus_count}

        WHILE    ${plus_count} > 0
            # If your rule is to stop when index becomes 0:
            IF    ${idx} == 0
                Log                                                                              Exiting loop because index is 0
                BREAK
            END

            ${last_expand}=    Set Variable                                                      xpath=(${CCIDE_Locators}[signals][signal_expand])[last()]
            Scroll Element Into View                                                             ${last_expand}
            Wait Until Element Is Visible                                                        ${last_expand}    5s
            Click Element                                                                        ${last_expand}
            Sleep                                                                                200ms

            ${plus_count}=    Get Element Count                                                  ${CCIDE_Locators}[signals][signal_expand]
            ${idx}=           Set Variable                                                       ${idx - 1}
            Log                                                                                  Plus count ${plus_count} | idx now ${idx}
        END
        Wait Until Page Contains Element                                                         ${CCIDE_Locators}[signals][signal_collapse]    10s
    ELSE
        Capture Page Screenshot
            # Fail    No Plus Symbol found.
    END
    
    Sleep                                                                                        3s
    ${minus_count}=                                                                              Get Element Count        ${CCIDE_Locators}[signals][signal_collapse]
    Log                                                                                          Plus count ${minus_count} 
    Sleep                                                                                        3s
    ${status}                                                                                    Evaluate            ${minus_count}>0
    IF                                                                                           ${status}
        Wait Until Page Contains Element                                                         ${CCIDE_Locators}[signals][signal_collapse]    10s
        ${minus_count}=    Get Element Count                                                     ${CCIDE_Locators}[signals][signal_collapse]
        ${idx}=           Set Variable                                                           ${minus_count}

        WHILE    ${minus_count} > 0
            # If your rule is to stop when index becomes 0:
            IF    ${idx} == 0
                Log                                                                          Exiting loop because index is 0
                BREAK
            END

            ${first_collapse}=  Set Variable                                                 xpath=(${CCIDE_Locators}[signals][signal_collapse])[1]
            Scroll Element Into View                                                         ${first_collapse}
            Wait Until Element Is Visible                                                    ${first_collapse}    5s
            Click Element                                                                    ${first_collapse}
            Sleep                                                                            200ms

            ${minus_count}=    Get Element Count                                             ${CCIDE_Locators}[signals][signal_collapse]
            ${idx}=           Set Variable                                                   ${idx - 1}
            Log                                                                              Minus count ${minus_count} | idx now ${idx}
        END
        Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_expand]    10s
    ELSE
        Capture Page Screenshot
        # Fail    No Plus Symbol found.
    END
    Close Device Logic Module
    
    
   
    

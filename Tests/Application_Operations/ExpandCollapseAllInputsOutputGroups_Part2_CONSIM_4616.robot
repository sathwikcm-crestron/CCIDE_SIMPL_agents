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

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4616
${PROJECT_NAME}                                                                              CONSIM_4616


** Test Cases ***
Expand Collapse All Inputs Output Groups Part2
    [Tags]                                                                                   regression    application_operation    vm2    run1    tag5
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

    #Step 3 - Navigate to Programming ,Crestron Device Drivers AudioMixer Parent Module Ethernet v1.1 (cm)'. Double-click the selected logic to add it to the list of logics. 
    # Expand the Logic, and double click on added logic to open Modules- SystemBuilder Lighting PLX3 Interface v1.1(cm), Media Server Object Router v1.0(cm), 
    # Alarm Clock UFO-WPR-3ER Interface v1.0(cm), ext_DynamicPresets (cm), HID Keyboard Emulator v1.1.0 (cm), Voice Control Registration v2.0.0, CEN-IDOCV HW Interface v3.1(cm)
    Add Modules                                                                              @{MODULE_LIST}
    
    #Step 4 - Open the Logic pane and double-click the added device (e.g., Crestron Device Drivers AudioMixer Parent Module Ethernet v1.1 (cm)) to open it. Verify that 
    # the '+' icons are visible for all Input and Output groups, and that clicking the '' icon expands the groups simultaneously[add 5 of each logic and module]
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
    #Step 6 - Verify that the '+' icon is expanding on clicking and alongs side expands both the input/output signal of one group at a time. Perform same click action 
    # for all the + icons
    #Step 7 - After expanding the Input and Output signal groups using the '+' icon, verify that the '-' icon appears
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
    
    #Step 8 - Verify that the '-' icon is collapsing on clicking and alongs side collapses both the input/output signal of one group at a time. Perform same click action 
    # for all the - icons.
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

    #Step 9 - Verify that Alt F10 shortcut is expanding all + icons and alongs side expands both the input/output signal of one group at a time. Perform same click 
    # action for all the + icons using shortcut Alt F10.
    #Step 10 - After expanding the Input and Output signal groups using the shortcut, verify that the '-' icon appears.
    FOR    ${device}    IN       @{DEVICE_VIEW_LIST} 
        ${device_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                      replacing_value={name}
        ...                                                                                      new_value=${device}
        Double Click Element                                                                     ${device_xpath}
        Sleep                                                                                    3s
        ${plus_count}=                                                                           Get Element Count        ${CCIDE_Locators}[signals][signal_expand]
        Log                                                                                      Plus count ${plus_count} 
        Sleep                                                                                    3s
        ${status}                                                                                Evaluate            ${plus_count}>0
        IF                                                                                       ${status}
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_expand]    10s
            SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[signals][signal_expand]        ALT+F10
            Sleep                                                                                1s
            ${plus_count}=                                                                       Get Element Count        ${CCIDE_Locators}[signals][signal_expand]
            Log                                                                                  Plus count ${plus_count} 
            Sleep                                                                                1s
            ${status}                                                                            Evaluate            ${plus_count}==0
            IF                                                                                   ${status}
                Log                                                                              All Join are Expanded - Plus count ${plus_count}
            END
        ELSE
            Capture Page Screenshot
            # Fail    No Plus Symbol found.
        END
    
    #Step 11 - Verify that the '-' icon is collapsing on using Alt F11 shortcut and alongs side collapses both the input/output signal of all group at a time.
        Sleep                                                                                    3s
        ${minus_count}=                                                                          Get Element Count        ${CCIDE_Locators}[signals][signal_collapse]
        Log                                                                                      Minus count ${minus_count} 
        Sleep                                                                                    3s
        ${status}                                                                                Evaluate            ${minus_count}>0
        IF                                                                                       ${status}
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_collapse]    10s
            SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[signals][signal_collapse]        ALT+F11
            Sleep                                                                                1s
            ${minus_count}=                                                                      Get Element Count        ${CCIDE_Locators}[signals][signal_collapse]
            Log                                                                                  Minus count ${minus_count} 
            Sleep                                                                                1s
            ${status}                                                                            Evaluate            ${minus_count}==0
            IF                                                                                   ${status}
                Log                                                                              All Join are Collapsed - Minus count ${minus_count}
            END
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_expand]    10s
        ELSE
            Capture Page Screenshot
            # Fail    No Plus Symbol found.
        END
        Close Device Logic Module
    END 

    #Step 12 - Expand all groups on the device symbols , check for input/ouput group and signal names when group is expanded with legacy SIMPL windows names.
    #Step 13 - Collapse all groups on all device symbols, group name should be visible and match the SIMPL windows.
    #Step 14 - Verify that the on right click the options of Exapand / Collapse asll Input/Output Groups is present and clicking on expand will expand the groups and 
    # alongs side expands both the input/output signal for all groups present.
    #Step 15 - After expanding the Input and Output signal groups using the right click, verify that the '-' icon appears and vice versa.
    FOR    ${device}    IN       @{DEVICE_VIEW_LIST} 
        ${device_xpath}                                                                          Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                      replacing_value={name}
        ...                                                                                      new_value=${device}
        Double Click Element                                                                     ${device_xpath}
        Sleep                                                                                    3s
        ${plus_count}=                                                                           Get Element Count        ${CCIDE_Locators}[signals][signal_expand]
        Log                                                                                      Plus count ${plus_count} 
        Sleep                                                                                    3s
        ${status}                                                                                Evaluate            ${plus_count}>0
        IF                                                                                       ${status}
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_expand]    10s
            Open Context Menu                                                                    ${CCIDE_Locators}[signals][signal_expand]
            Sleep                                                                                3s 
            Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][expand_all]
            Sleep                                                                                3s
            Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][expand_all]
    
            #SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[signals][signal_expand]        ALT+F10
            Sleep                                                                                1s
            ${plus_count}=                                                                       Get Element Count        ${CCIDE_Locators}[signals][signal_expand]
            Log                                                                                  Plus count ${plus_count} 
            Sleep                                                                                1s
            ${status}                                                                            Evaluate            ${plus_count}==0
            IF                                                                                   ${status}
                Log                                                                              All Join are Expanded - Plus count ${plus_count}
            END
        ELSE
            Capture Page Screenshot
            # Fail    No Plus Symbol found.
        END
    
    #Step 16 - Verify that the '-' icon is collapsing on clicking and alongs side collapses both the input/output signal of one group at a time. Perform same click 
    # action for all the - icons
    #Step 17 - Verify that Right click option[Expand all Input/Output Groups] is expanding all + icons and alongs side expands both the input/output signal of all groups 
    # at a time.
    #Step 18 - After expanding the Input and Output signal groups using the right click option[[Expand all Input/Output Groups]], verify that the '-' icon appears
    #Step 19 - Verify that the '-' icon is collapsing on using the right click option[[Collapse all Input/Output Groups]]and alongs side collapses both the input/output 
    # signal of all group at a time.
        Sleep                                                                                    3s
        ${minus_count}=                                                                          Get Element Count        ${CCIDE_Locators}[signals][signal_collapse]
        Log                                                                                      Minus count ${minus_count} 
        Sleep                                                                                    3s
        ${status}                                                                                Evaluate            ${minus_count}>0
        IF                                                                                       ${status}
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_collapse]    10s
            Open Context Menu                                                                    ${CCIDE_Locators}[signals][signal_collapse]
            Sleep                                                                                3s 
            Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][collapse_all]
            Sleep                                                                                3s
            Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][collapse_all]
    
            #SeleniumLibrary.Press Keys                                                           ${CCIDE_Locators}[signals][signal_collapse]        ALT+F11
            Sleep                                                                                1s
            ${minus_count}=                                                                      Get Element Count        ${CCIDE_Locators}[signals][signal_collapse]
            Log                                                                                  Minus count ${minus_count} 
            Sleep                                                                                1s
            ${status}                                                                            Evaluate            ${minus_count}==0
            IF                                                                                   ${status}
                Log                                                                              All Join are Collapsed - Minus count ${minus_count}
            END
            Wait Until Page Contains Element                                                     ${CCIDE_Locators}[signals][signal_expand]    10s
        ELSE
            Capture Page Screenshot
            # Fail    No Plus Symbol found.
        END
        Close Device Logic Module
    END
    
    #Step 20 - Ctrl+C and Ctrl+V on collapsed signal on groups for any symbol   
    Add Device                                                                                   TSW-1070        0
    
    ${device_xpath}                                                                              Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=TSW-1070
    Double Click Element                                                                         ${device_xpath}
    Sleep                                                                                        2s
    Click Element                                                                                ${device_xpath}
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                               ${device_xpath}    COMMAND+SHIFT+B     ENTER
    ELSE
        SeleniumLibrary.Press Keys                                                               ${device_xpath}    CTRL+SHIFT+B        ENTER
    END
    Sleep                                                                                        2s
    Double Click Element                                                                         ${device_xpath}
    Sleep                                                                                        2s
    Select Signal Field in a Logic or in a Module                                                TSW-1070        I1L1
    Sleep                                                                                        2s
    ${original_text}=                                                                            Get Signal Text    name=TSW-1070    signal_side=I1L1
    Sleep                                                                                        2s
    
    ${sig_selected_xpath}                                                                        Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[signals][signal_selcted_for_logic]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=TSW-1070
        
    Open Context Menu                                                                            ${sig_selected_xpath}
    Sleep                                                                                        2s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                          timeout=10s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][right_click][copy]
    ...                                                                                          timeout=10s
    Click Element                                                                                ${CCIDE_Locators}[signals][right_click][copy]
    Sleep                                                                                        1s
    Close Device Logic Module
    Sleep                                                                                        1s
    
    ${device_xpath}                                                                              Custom Dynamically Change the XPath
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                          replacing_value={name}
    ...                                                                                          new_value=Slot-01: CEN-SWPOE-16 Port Settings
    Double Click Element                                                                         ${device_xpath}
    Sleep                                                                                        2s    
    Open Context Menu                                                                            ${CCIDE_Locators}[signals][signal_expand]
    Sleep                                                                                        2s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                          timeout=10s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][right_click][paste]
    ...                                                                                          timeout=10s
    Click Element                                                                                ${CCIDE_Locators}[signals][right_click][paste]
    Sleep                                                                                        1s
    ${copied_text}=                                                                              Get Signal Text    name=CEN-SWPOE-16 Port Settings    signal_side=I1L2
    Sleep                                                                                        1s
    Should Be Equal As Strings                                                                   ${original_text}    ${copied_text}
    Sleep                                                                                        1s
    Close Device Logic Module
    Sleep                                                                                        1s
    

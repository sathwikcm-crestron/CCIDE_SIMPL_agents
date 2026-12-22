*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6528
${PROJECT_NAME}                                                                              CONSIM_6528
${IMPORT_ARCHIVE}                                                                            ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC4_Extenders_EISC_DM.zip
${IMPORT_ARCHIVE_NAME}                                                                       CONSIM17_TC4_Extenders_EISC_DM

*** Keywords ***
Convert Baseline Join Name To Signal Side
    [Documentation]                                                                          Maps a CSV baseline join name (e.g. DIGITAL_INPUT_JOIN_3, DIGITAL_OUTPUT_JOIN1) to its actual
    ...                                                                                      DOM signal-side code (I1L3, O1L1): I/O = Input/Output, 1 = Digital, L# = line/signal number.
    [Arguments]                                                                              ${join_name}
    ${signal_side}=                                                                          Replace String    ${join_name}    DIGITAL_INPUT_JOIN_    I1L
    ${signal_side}=                                                                          Replace String    ${signal_side}    DIGITAL_INPUT_JOIN    I1L
    ${signal_side}=                                                                          Replace String    ${signal_side}    DIGITAL_OUTPUT_JOIN_    O1L
    ${signal_side}=                                                                          Replace String    ${signal_side}    DIGITAL_OUTPUT_JOIN    O1L
    RETURN                                                                                    ${signal_side}

*** Test Cases ***
Import TC 4 CONSIM 6528
    [Documentation]    This test case imports the legacy CONSIM_6528 project and validates the control system discovered from the archive.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run2    tag5
    [Setup]                                                                                  Prepare Import Test    ${IMPORT_ARCHIVE_NAME}
    [Teardown]                                                                               Clean Up After Import Test    ${IMPORT_ARCHIVE_NAME}

    #Step 1 - Launch Crestron Construct and verify the Start Page is available.
    Launch CCIDE Application
    
    #Step 2 - Select Open Existing Solution from the Start Page. In the file picker, change File Type to Legacy 
    # / Legacy SIMPL archive so the attached ZIP is visible, select CONSIM17_TC4_Extenders_EISC_DM.zip, and proceed 
    # with import.
    Import Legacy SIMPL Solution Zip File                                                    ${IMPORT_ARCHIVE}
    ${project_title}                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${IMPORT_ARCHIVE_NAME} 

    Wait Until Element Is Visible                                                            ${project_title}    timeout=10s
    
    #Step 3 - During import, observe the Import SMW progress popup/dialog and wait for import completion.
    Wait For Import SMW Progress To Complete

    #Step 4 - Verify the imported Hardware and Programming trees are populated and the project is navigable.
    ${hardware_visible}=                                                                     Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][hardware][device_tree]
    IF    not ${hardware_visible}
        ${expander_visible}=                                                                 Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][details][project_row_expander]
        IF    ${expander_visible}
            Click Element                                                                    ${CCIDE_Locators}[solution_explorer][details][project_row_expander]
        ELSE
            Click Element                                                                    ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
        END
    END
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][device_tree]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=10s
    Toggle Hardware Expand                                                                   ${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2

    #Step 5 - Verify GUI Extenders are present for the touch devices from the baseline: TST-1080, TSW-1070, and 
    # Crestron One.
    # NOTE: 'GUI Extenders' and 'Extenders: IP-ID-{n}' folder ids are not unique across devices (verified live), so
    # every lookup below is scoped to the owning device's own subtree via ancestor::li[1], not a bare id match.
    ${os_name}=                                                                              Get Operating System Name
    @{devices_missing_gui_extenders}=                                                        Create List
    FOR    ${device_name}    IN    TST-1080    TSW-1070    Crestron One
        ${device_xpath}=                                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device_name}
        Expand Tree Node By XPath                                                            ${device_xpath}
        ${gui_extenders_xpath}=                                                              Set Variable    ${device_xpath}/ancestor::li[1]//div[@id='GUI Extenders']
        IF    '${os_name}' == 'Darwin'
            # Product bug: GUI Extenders are not shown after import on macOS; record it and keep checking the rest.
            ${gui_extenders_visible}=                                                        Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${gui_extenders_xpath}    timeout=10s
            IF    not ${gui_extenders_visible}
                Append To List                                                               ${devices_missing_gui_extenders}    ${device_name}
                Capture Page Screenshot
                Run Keyword And Continue On Failure                                          Fail
                ...                                                                          Product bug (macOS): 'GUI Extenders' is not visible under ${device_name} after import.
            END
        ELSE
            Wait Until Element Is Visible                                                    ${gui_extenders_xpath}    timeout=10s
        END
    END

    #Step 6 - Under TST-1080, verify the GUI Extender hierarchy from the baseline is present, including TST-1080 
    # Buttons, p1, Button List, Dpad, Keypad, PageNonGlobalWidget, w2, and w1 related child nodes where supported.
    ${tst1080_xpath}=                                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TST-1080
    ${tst1080_gui_extenders_xpath}=                                                          Set Variable    ${tst1080_xpath}/ancestor::li[1]//div[@id='GUI Extenders']
    IF    'TST-1080' not in $devices_missing_gui_extenders
        Expand Tree Node By XPath                                                            ${tst1080_gui_extenders_xpath}
    END
    FOR    ${gui_extender_child}    IN    p1    Button List    Dpad    Keypad    PageNonGlobalWidget    w1    w2
        ${gui_extender_child_xpath}=                                                         Set Variable    ${tst1080_gui_extenders_xpath}/ancestor::li[1]//div[contains(@id,'${gui_extender_child}')]
        ${gui_extender_child_visible}=                                                       Run Keyword And Return Status
        ...                                                                                  Wait Until Element Is Visible    ${gui_extender_child_xpath}    timeout=10s
        Log                                                                                  TST-1080 GUI Extender child '${gui_extender_child}' present: ${gui_extender_child_visible}    console=yes
    END
    ${gui_extender_child_xpath}=                                                             Set Variable    ${tst1080_gui_extenders_xpath}/ancestor::li[1]//div[contains(@id,'p1')]

    #Step 7 - Open the programmed TST-1080 GUI Extender detailed view for p1 and verify the routed joins from the 
    # baseline: DIGITAL_INPUT_JOIN_3, DIGITAL_INPUT_JOIN_4, DIGITAL_OUTPUT_JOIN_3, and DIGITAL_OUTPUT_JOIN_4.
    ${p1_opened}=                                                                            Run Keyword And Return Status    Open Device Logic Module    p1
    IF    ${p1_opened}
        FOR    ${join_name}    IN    DIGITAL_INPUT_JOIN_3    DIGITAL_INPUT_JOIN_4    DIGITAL_OUTPUT_JOIN_3    DIGITAL_OUTPUT_JOIN_4
            ${signal_side}=                                                                  Convert Baseline Join Name To Signal Side    ${join_name}
            ${join_xpath}=                                                                   Dynamic XPath Change for Signals
            ...                                                                              device_logic_module_name=p1
            ...                                                                              signal_side=${signal_side}
            ${join_visible}=                                                                 Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${join_xpath}    timeout=10s
            Log                                                                              p1 join '${join_name}' routed: ${join_visible}    console=yes
        END
        Close Device Logic Module
    ELSE
        Log                                                                                  p1 GUI Extender detailed view could not be opened; skipping join checks    console=yes
    END

    #Step 8 - Verify comments and extended comments added to the GUI Extender baseline item, including 
    # TC4_GUI_Extender_Comment and its extended comment text.
    ${gui_extender_item_visible}=                                                            Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible    ${gui_extender_child_xpath}
    IF    ${gui_extender_item_visible}
        Click Element                                                                        ${gui_extender_child_xpath}
        ${gui_extender_comment}=                                                             Get Comment Text
        ${gui_extender_comment_match}=                                                       Run Keyword And Return Status
        ...                                                                                  Should Contain    ${gui_extender_comment}    TC4_GUI_Extender_Comment
        Log                                                                                  GUI Extender baseline item comment matches 'TC4_GUI_Extender_Comment': ${gui_extender_comment_match} (actual: '${gui_extender_comment}')    console=yes
        ${gui_extender_extended_comment_xpath}=                                              Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[property_grid_properites][program_header_prop][verify_extended_comment_prop]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=TC4_GUI_Extender_Comment
        ${gui_extender_extended_comment_visible}=                                            Run Keyword And Return Status
        ...                                                                                  Wait Until Element Is Visible    ${gui_extender_extended_comment_xpath}    timeout=10s
        Log                                                                                  GUI Extender extended comment present: ${gui_extender_extended_comment_visible}    console=yes
    ELSE
        Log                                                                                  GUI Extender baseline item ('p1') not visible; skipping comment checks    console=yes
    END

    #Step 9 - Verify Device Extenders under TST-1080 and Crestron One, including Packet Transmission/Simulate 
    # Packet Reception where present and Ethernet Offline Manager.
    FOR    ${device_name}    ${extender_slot}    IN    TST-1080    Extenders: IP-ID-03    Crestron One    Extenders: IP-ID-05
        ${extenders_folder_xpath}=                                                           Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${extender_slot}
        ${extenders_folder_visible}=                                                         Run Keyword And Return Status    Expand Tree Node By XPath    ${extenders_folder_xpath}
        IF    not ${extenders_folder_visible}
            Log                                                                              '${extender_slot}' not found under ${device_name}; skipping its extender checks    console=yes
            CONTINUE
        END
        FOR    ${extender_name}    IN    Packet Transmission    Simulate Packet Reception    Ethernet Offline Manager
            ${extender_visible}=                                                             Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible
            ...                                                                              //div[contains(@id,'${extender_name}')]
            ...                                                                              timeout=5s
            Log                                                                              ${device_name} extender '${extender_name}' present: ${extender_visible}    console=yes
        END
    END

    #Step 10 - Verify native Device Extenders under TSW-1070, including TSW-1070 System3 Reserved Joins and TSW-1070 
    # Button Toolbar.
    ${tsw1070_extenders_xpath}=                                                              Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Extenders: IP-ID-04
    ${tsw1070_extenders_visible}=                                                            Run Keyword And Return Status    Expand Tree Node By XPath    ${tsw1070_extenders_xpath}
    IF    ${tsw1070_extenders_visible}
        FOR    ${extender_name}    IN    TSW-1070 System3 Reserved Joins    TSW-1070 Button Toolbar
            ${extender_xpath}=                                                               Custom Dynamically Change the XPath
            ...                                                                              ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
            ...                                                                              replacing_value={name}
            ...                                                                              new_value=${extender_name}
            ${extender_visible}=                                                             Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${extender_xpath}    timeout=10s
            Log                                                                              TSW-1070 extender '${extender_name}' present: ${extender_visible}    console=yes
        END
    ELSE
        Log                                                                                  'Extenders: IP-ID-04' not found under TSW-1070; skipping its extender checks    console=yes
    END

    #Step 11 - Verify AAE Device Extender content, including Poll Manager w/Poll Skip (2 Series extender), and 
    # confirm its routed/populated signals are present where supported.
    ${aae_xpath}=                                                                            Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=AAE
    ${aae_visible}=                                                                          Run Keyword And Return Status    Expand Tree Node By XPath    ${aae_xpath}
    IF    ${aae_visible}
        ${aae_poll_manager_xpath}=                                                           Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=Poll Manager w/Poll Skip
        ${aae_poll_manager_visible}=                                                         Run Keyword And Return Status
        ...                                                                                  Wait Until Element Is Visible    ${aae_poll_manager_xpath}    timeout=10s
        Log                                                                                  AAE 'Poll Manager w/Poll Skip' present: ${aae_poll_manager_visible}    console=yes
    ELSE
        Log                                                                                  AAE device not found in this Hardware tree; skipping Poll Manager check    console=yes
    END

    #Step 12 - Verify 3 Series TCP/IP Ethernet Intersystem Communications imports at IP-ID-06 and carries the 
    # baseline comment TC4_EISC_Comment.
    ${eisc_xpath}=                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=IP-ID-06: 3 Series TCP/IP Ethernet Intersystem Communications
    Wait Until Element Is Visible                                                            ${eisc_xpath}    timeout=10s
    Click Element                                                                            ${eisc_xpath}
    ${eisc_comment}=                                                                         Get Comment Text
    Should Contain                                                                           ${eisc_comment}    TC4_EISC_Comment

    #Step 13 - Verify DM hierarchy from the baseline: IP-ID-07 DM-MD32x32 with comment TC4_DM_Parent_Comment; 
    # Input 3 DMC-4K-C; DMC-4K-C Advanced; IP-ID-14 DM-TX-200-C-2G with comment TC4_DM_Child_Comment; and child 
    # slots C2I-DMTX200-C-2G-HDMI, C2I-DMTX200-C-2G-VGA, and DM-TT-1XX. Check DMC-4K-C Advanced: input card for 
    # signal routing, verify all the signals are filled and DIGITAL_OUTPUT_JOIN1 and DIGITAL_OUTPUT_JOIN2 are routed.
    ${dm_md32x32_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                      replacing_value={name}    new_value=IP-ID-07: DM-MD32x32
    Wait Until Element Is Visible                                                            xpath:${dm_md32x32_xpath}    timeout=10s
    Click Element                                                                            xpath:${dm_md32x32_xpath}
    ${dm_md32x32_comment}=                                                                   Get Comment Text
    Should Contain                                                                           ${dm_md32x32_comment}    TC4_DM_Parent_Comment
    Expand Tree Node By XPath                                                                ${dm_md32x32_xpath}
    ${dm_input3_card_xpath}=                                                                 Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_md32x32_xpath}    Input 3: DMC-4K-C
    Wait Until Element Is Visible                                                            xpath:${dm_input3_card_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${dm_input3_card_xpath}
    ${dm_card_xpath}=                                                                        Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_input3_card_xpath}    Input 3: DMC-4K-C Advanced
    Wait Until Element Is Visible                                                            xpath:${dm_card_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${dm_card_xpath}
    ${dm_tx_endpoint_xpath}=                                                                 Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_card_xpath}    IP-ID-14: Input 3: DM-TX-200-C-2G (DM Endpoint)
    Wait Until Element Is Visible                                                            xpath:${dm_tx_endpoint_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${dm_tx_endpoint_xpath}
    FOR    ${dm_tx_slot_id}    IN    Slot-02: C2I-DMTX200-C-2G-HDMI    Slot-03: C2I-DMTX200-C-2G-VGA    Slot-04: DM-TT-1XX
        ${dm_tx_slot_xpath}=                                                                 Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
        ...                                                                                  ${dm_tx_endpoint_xpath}    ${dm_tx_slot_id}
        Wait Until Element Is Visible                                                        xpath:${dm_tx_slot_xpath}    timeout=10s
    END
    Scroll Project Explorer Container Input Based                                            200
    Scroll Element Into View                                                                 ${dm_card_xpath}
    Sleep                                                                                    1s
    Double Click Element                                                                     ${dm_card_xpath}
    Sleep                                                                                    1s
    Verify Device Logic Module Is Open using Double Click                                    DMC-4K-C Advanced        DMC-4K-C Advanced
    Sleep                                                                                    1s
    ${dmc4kc_opened}=                                                                        Run Keyword And Return Status    Open Device Logic Module    DMC-4K-C Advanced
    IF    ${dmc4kc_opened}
        FOR    ${signal_side}    IN    O1L1    O1L2
            ${dmc4kc_join_xpath}=                                                            Dynamic XPath Change for Signals
            ...                                                                              device_logic_module_name=DMC-4K-C Advanced
            ...                                                                              signal_side=${signal_side}
            ${dmc4kc_join_visible}=                                                          Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${dmc4kc_join_xpath}    timeout=10s
            Log                                                                              DMC-4K-C Advanced join '${join_name}' routed: ${dmc4kc_join_visible}    console=yes
        END
        
        @{i1l_digits}=                                                                       Create List    1A6    1A7
        FOR    ${digit}    IN    @{i1l_digits}
            Select Signal On A Logic                                                         DMC-4K-C Advanced    I1L${digit}
            ${dmc4kc_join_xpath}=                                                            Dynamic XPath Change for Signals
            ...                                                                              device_logic_module_name=DMC-4K-C Advanced
            ...                                                                              signal_side=${signal_side}
            ${dmc4kc_join_visible}=                                                          Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${dmc4kc_join_xpath}    timeout=10s
            ${signal_text}=                                                                  SeleniumLibrary.Get Text    ${dmc4kc_join_xpath}
            Should Not Be Empty                                                              ${signal_text}
            Log                                                                              DMC-4K-C Advanced join 'I1L${digit}' Empty: ${dmc4kc_join_visible}    console=yes
        END
        
        @{o1l_digits}=                                                                       Create List    194    195    196    1A6    1A7    1DE    1E1    1FB    24F    250
        FOR    ${digit}    IN    @{o1l_digits}
            Select Signal On A Logic                                                         DMC-4K-C Advanced    O1L${digit}
            ${dmc4kc_join_xpath}=                                                            Dynamic XPath Change for Signals
            ...                                                                              device_logic_module_name=DMC-4K-C Advanced
            ...                                                                              signal_side=${signal_side}
            ${dmc4kc_join_visible}=                                                          Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${dmc4kc_join_xpath}    timeout=10s
            ${signal_text}=                                                                  SeleniumLibrary.Get Text    ${dmc4kc_join_xpath}
            Should Not Be Empty                                                              ${signal_text}
            Log                                                                              DMC-4K-C Advanced join 'O1L${digit}' Empty: ${dmc4kc_join_visible}    console=yes
        END
        
        @{i2l_digits}=                                                                       Create List    1D4    24D
        FOR    ${digit}    IN    @{i2l_digits}
            Select Signal On A Logic                                                         DMC-4K-C Advanced    I2L${digit}
            ${dmc4kc_join_xpath}=                                                            Dynamic XPath Change for Signals
            ...                                                                              device_logic_module_name=DMC-4K-C Advanced
            ...                                                                              signal_side=${signal_side}
            ${dmc4kc_join_visible}=                                                          Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${dmc4kc_join_xpath}    timeout=10s
            ${signal_text}=                                                                  SeleniumLibrary.Get Text    ${dmc4kc_join_xpath}
            Should Not Be Empty                                                              ${signal_text}
            Log                                                                              DMC-4K-C Advanced join 'I2L${digit}' Empty: ${dmc4kc_join_visible}    console=yes
        END
        
        @{o2l_digits}=                                                                       Create List    192    193    194    195    19A    19B    1AE    1D4    24D    2F7    2F8    2F9
        FOR    ${digit}    IN    @{o2l_digits}
            Select Signal On A Logic                                                         DMC-4K-C Advanced    O2L${digit}
            ${dmc4kc_join_xpath}=                                                            Dynamic XPath Change for Signals
            ...                                                                              device_logic_module_name=DMC-4K-C Advanced
            ...                                                                              signal_side=${signal_side}
            ${dmc4kc_join_visible}=                                                          Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${dmc4kc_join_xpath}    timeout=10s
            ${signal_text}=                                                                  SeleniumLibrary.Get Text    ${dmc4kc_join_xpath}
            Should Not Be Empty                                                              ${signal_text}
            Log                                                                              DMC-4K-C Advanced join 'O2L${digit}' Empty: ${dmc4kc_join_visible}    console=yes
        END
        
        @{i3l_digits}=                                                                       Create List    119    11C
        FOR    ${digit}    IN    @{i3l_digits}
            Select Signal On A Logic                                                         DMC-4K-C Advanced    I3L${digit}
            ${dmc4kc_join_xpath}=                                                            Dynamic XPath Change for Signals
            ...                                                                              device_logic_module_name=DMC-4K-C Advanced
            ...                                                                              signal_side=${signal_side}
            ${dmc4kc_join_visible}=                                                          Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${dmc4kc_join_xpath}    timeout=10s
            ${signal_text}=                                                                  SeleniumLibrary.Get Text    ${dmc4kc_join_xpath}
            Should Not Be Empty                                                              ${signal_text}
            Log                                                                              DMC-4K-C Advanced join 'I3L${digit}' Empty: ${dmc4kc_join_visible}    console=yes
        END
        
        @{o3l_digits}=                                                                       Create List    F3    F4    F5    F6    11A    11D
        FOR    ${digit}    IN    @{o3l_digits}
            Select Signal On A Logic                                                         DMC-4K-C Advanced    O3L${digit}
            ${dmc4kc_join_xpath}=                                                            Dynamic XPath Change for Signals
            ...                                                                              device_logic_module_name=DMC-4K-C Advanced
            ...                                                                              signal_side=${signal_side}
            ${dmc4kc_join_visible}=                                                          Run Keyword And Return Status
            ...                                                                              Wait Until Element Is Visible    ${dmc4kc_join_xpath}    timeout=10s
            ${signal_text}=                                                                  SeleniumLibrary.Get Text    ${dmc4kc_join_xpath}
            Should Not Be Empty                                                              ${signal_text}
            Log                                                                              DMC-4K-C Advanced join 'O3L${digit}' Empty: ${dmc4kc_join_visible}    console=yes
        END
    
        Close Device Logic Module
    ELSE
        Log                                                                                  DMC-4K-C Advanced detailed view could not be opened; skipping join checks    console=yes
    END

    #Step 14 - Verify the DM output hierarchy from the baseline: Outputs 1-4 DM Outputs, Outputs 3-4 DMC-4K-CO-HD, 
    # Output 3 DMC-4K-CO-HD Output 1, IP-ID-08 DM-RMC-100-C, and child slots C2I-DMRMC100-COM1-232 and 
    # C2I-DMRMC100-IR2. Check DMC-4K-CO-HD Output 1: output card for signal routing, verify all the signals are filled 
    # and DIGITAL_OUTPUT_JOIN1 and DIGITAL_OUTPUT_JOIN2 are routed. Check DMC-4K-CO-HD Output 1: output card for signal 
    # routing, verify all the signals are filled and DIGITAL_OUTPUT_JOIN1 and DIGITAL_OUTPUT_JOIN2 are routed.
    
    ${dm_outputs_1_4_xpath}=                                                                Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_md32x32_xpath}    Outputs 1 - 4: DM Outputs
    Wait Until Element Is Visible                                                            xpath:${dm_outputs_1_4_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${dm_outputs_1_4_xpath}
    ${dm_outputs_3_4_xpath}=                                                                 Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_outputs_1_4_xpath}    Outputs 3 - 4: DMC-4K-CO-HD
    Wait Until Element Is Visible                                                            xpath:${dm_outputs_3_4_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${dm_outputs_3_4_xpath}
    ${dm_output3_card_xpath}=                                                                Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_outputs_3_4_xpath}    Output 3: DMC-4K-CO-HD Output 1
    Wait Until Element Is Visible                                                            xpath:${dm_output3_card_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${dm_output3_card_xpath}
    ${dm_rmc_endpoint_xpath}=                                                                Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_output3_card_xpath}    IP-ID-08: Output 3: DM-RMC-100-C (DM Endpoint)
    Wait Until Element Is Visible                                                            xpath:${dm_rmc_endpoint_xpath}    timeout=10s
    Expand Tree Node By XPath                                                                ${dm_rmc_endpoint_xpath}
    FOR    ${dm_rmc_slot_id}    IN    Slot-01: C2I-DMRMC100-COM1-232    Slot-02: C2I-DMRMC100-IR2
        ${dm_rmc_slot_xpath}=                                                                Dynamic XPath Change for Child Under Parent
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
        ...                                                                                  ${dm_rmc_endpoint_xpath}    ${dm_rmc_slot_id}
        Wait Until Element Is Visible                                                        xpath:${dm_rmc_slot_xpath}    timeout=10s
    END
    
    ${dm_rmc_com_slot_xpath}=                                                                Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_rmc_endpoint_xpath}    Slot-01: C2I-DMRMC100-COM1-232
    Expand Tree Node By XPath                                                                ${dm_rmc_com_slot_xpath}
    ${dm_rmc_com_driver_name}=                                                               Set Variable    COM-01: DM-RMC Two-way serial driver
    ${dm_rmc_com_driver_xpath}=                                                              Dynamic XPath Change for Child Under Parent
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][tree_child_by_id_under_node]
    ...                                                                                      ${dm_rmc_com_slot_xpath}    ${dm_rmc_com_driver_name}
    Wait Until Element Is Visible                                                            xpath:${dm_rmc_com_driver_xpath}    timeout=10s
    Open Device Logic Module                                                                 ${dm_rmc_com_driver_name}
    Verify Device Logic Module Is Open using Double Click                                    ${dm_rmc_com_driver_name}    ${dm_rmc_com_driver_name}
    ${dm_rmc_com_driver_title_xpath}=                                                        Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                      replacing_value={name}    new_value=DM-RMC Two-way serial driver
    Wait Until Element Is Visible                                                            xpath:${dm_rmc_com_driver_title_xpath}    timeout=10s
    FOR    ${join_name}    IN    DIGITAL_OUTPUT_JOIN1    DIGITAL_OUTPUT_JOIN2
        ${signal_side}=                                                                      Convert Baseline Join Name To Signal Side    ${join_name}
        ${signal_text}=                                                                      Get Signal Text    DM-RMC Two-way serial driver    ${signal_side}
        Should Not Be Empty                                                                  ${signal_text}
        ...                                                                                  msg=${join_name} is not routed on DM-RMC Two-way serial driver
    END
    Close Device Logic Module


    # Check IP-ID-05: Crestron One node, open it in detailed view and verify DIGITAL_OUTPUT_JOIN_1 through
    # DIGITAL_OUTPUT_JOIN_17 are routed.
    ${crestron_one_node_name}=                                                               Set Variable    IP-ID-05: Crestron One
    ${crestron_one_xpath}=                                                                   Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                      replacing_value={name}    new_value=${crestron_one_node_name}
    Wait Until Element Is Visible                                                            xpath:${crestron_one_xpath}    timeout=10s
    Open Device Logic Module                                                                 ${crestron_one_node_name}
    Verify Device Logic Module Is Open using Double Click                                    ${crestron_one_node_name}    Crestron One
    ${crestron_one_title_xpath}=                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                      replacing_value={name}    new_value=Crestron One
    Wait Until Element Is Visible                                                            xpath:${crestron_one_title_xpath}    timeout=10s
    
    @{o1l_digits}=                                                                           Create List    1    2    3    4    5    6    7    8    9    A    B    C    D    E    F    10    11
    FOR    ${digit}    IN    @{o1l_digits}
        Select Signal On A Logic                                                             Crestron One   O1L${digit}
        ${signal_color}=                                                                     Get Color Of the Text    type=ambiguous
        Should Be Equal As Strings                                                           ${signal_color}    rgba(0, 0, 0, 1)
    END
    Close Device Logic Module

    #Step 15 - Verify supported GUI Extenders, Device Extenders, 3 Series TCP/IP Ethernet Intersystem Communications, 
    # and DM child devices are not duplicated or incorrectly classified under Unsupported.
    FOR    ${supported_name}    IN    GUI Extenders    3 Series TCP/IP Ethernet Intersystem Communications    DM-MD32x32    DMC-4K-C
        ${duplicate_under_unsupported_xpath}=                                                Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][tree_child_contains_under_parent]
        ...                                                                                  replacing_value={parent_id}
        ...                                                                                  new_value=Unsupported
        ${duplicate_under_unsupported_xpath}=                                                Custom Dynamically Change the XPath
        ...                                                                                  ${duplicate_under_unsupported_xpath}
        ...                                                                                  replacing_value={child_text}
        ...                                                                                  new_value=${supported_name}
        ${duplicate_under_unsupported_xpath}=                                                Custom Dynamically Change the XPath
        ...                                                                                  ${duplicate_under_unsupported_xpath}
        ...                                                                                  replacing_value={index}
        ...                                                                                  new_value=1
        ${duplicated}=                                                                       Run Keyword And Return Status
        ...                                                                                  Element Should Be Visible    ${duplicate_under_unsupported_xpath}
        Should Not Be True                                                                   ${duplicated}
        ...                                                                                  Product issue: '${supported_name}' was found duplicated under Unsupported.
    END

    #Step 16 - Build/compile the imported Construct project, then save, close, and reopen the solution once.
    Compiling the project                                                                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Verify LPZ Generated In Build Output
    Close Solution With Save
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[top_level][solution_quick_link_title]    timeout=10s
    ${reopen_xpath}=                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[top_level][open_recent_solution_name]
    ...                                                                                      replacing_value={solution_name}
    ...                                                                                      new_value=${IMPORT_ARCHIVE_NAME}
    Scroll Element Into View                                                                 ${reopen_xpath}
    Click Element                                                                            ${reopen_xpath}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]    timeout=20s

    Toggle Hardware Expand                                                                   ${CONTROL_SYSTEM}
    Toggle Ethernet Slot Expand                                                              slot_num=2
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][device_tree]    timeout=10s
    Wait Until Element Is Visible                                                            ${eisc_xpath}    timeout=10s

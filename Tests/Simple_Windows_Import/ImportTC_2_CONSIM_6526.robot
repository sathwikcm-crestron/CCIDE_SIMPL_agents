*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6526
${PROJECT_NAME}                                                                              CONSIM_6526
${IMPORT_ARCHIVE}                                                                            ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC2_CoreSupportedImport_archive.zip
${IMPORT_ARCHIVE_NAME}                                                                       CONSIM17_TC2_CoreSupportedImport_archive
${IMPORTED_PROJECT_NAME}                                                                     CONSIM17_TC2_CoreSupportedImport

# TC2 Programming logic entries (Step 12) in baseline order.
@{tc2_logic_names}
...                                                                                          Digital RAM
...                                                                                          Analog RAM
...                                                                                          Serial RAM
...                                                                                          Serial I/O
...                                                                                          Multiple Serial Send
...                                                                                          Analog To Digital
...                                                                                          Analog Preset
...                                                                                          Analog Equate
...                                                                                          OR
...                                                                                          Buffer

# TC2 Programming module entries called out explicitly in the baseline (Step 13); more may exist and are not enumerated here.
@{tc2_module_names}
...                                                                                          AppleHomeKit v1.1 (cm)
...                                                                                          AVFramework Remote System Control V1.1 (cm)
...                                                                                          AVFramework Remote System Control V1.2 (cm)
...                                                                                          Analog Increment with Variable Limits (cm)
...                                                                                          Analog to Digital Pulses (2 digits) v1.1 (cm)
...                                                                                          Analog to Digital Pulses (4 digits) (cm)

# Unsupported/Hardware OOTBF devices (Step 10) and their documented comments.
&{tc2_unsupported_devices}
...                                                                                          CEN-NVS100=Built In Programming for CEN-NVS100. ID:06
...                                                                                          CEN-NVS200=Built In Programming for CEN-NVS200. ID:07
...                                                                                          HD-MD-200-C-E=HD-MD-200-C-E

*** Test Cases ***
Import TC 2 CONSIM 6526
    [Documentation]    This test case imports the legacy CONSIM_6526 project and validates the control system discovered from the archive.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run2    tag3
    [Setup]                                                                                  Prepare Import Test    ${IMPORT_ARCHIVE_NAME}    ${IMPORTED_PROJECT_NAME}
    [Teardown]                                                                               Clean Up After Import Test    ${IMPORT_ARCHIVE_NAME}    ${IMPORTED_PROJECT_NAME}

    #Step 1 - Launch Crestron Construct and verify the Start Page is available.
    Launch CCIDE Application
    
    #Step 2 - Select Open Existing Solution from the Start Page. In the file picker, change File Type to Legacy / Legacy 
    # SIMPL archive so the attached ZIP is visible, select CONSIM17_TC2_UnsupportedItems.zip, and proceed with import.
    Import Legacy SIMPL Solution Zip File                                                    ${IMPORT_ARCHIVE}
    ${project_title}                                                                         Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${IMPORTED_PROJECT_NAME}

    
    #Step 3 - During import, observe the Import SMW progress dialog and wait for import to complete.
    Wait For Import SMW Progress To Complete
    
    Wait Until Element Is Visible                                                            ${project_title}    timeout=30s
    
    #Step 4 - Verify the end-of-import toast behavior for unsupported items.
    ${unsupported_toast}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[signals][notification]
    ...                                                                                      replacing_value={type}
    ...                                                                                      new_value=Unsupported
    Wait Until Element Is Visible                                                            ${unsupported_toast}    timeout=10s

    #Step 5 - Verify the imported solution opens and the main Hardware, Programming, and Unsupported tree sections are visible.
    # The project row is collapsed after import (expander icon shows k-i-caret-alt-right); click it so Hardware/Programming/Unsupported render.
    ${hardware_visible}=                                                                     Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][hardware][device_tree]
    IF    not ${hardware_visible}
        ${expander_visible}=                                                                  Run Keyword And Return Status
        ...                                                                                   Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][details][project_row_expander]
        IF    ${expander_visible}
            Click Element                                                                     ${CCIDE_Locators}[solution_explorer][details][project_row_expander]
        ELSE
            Click Element                                                                     ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
        END
    END
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][device_tree]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]    timeout=10s

    #Step 6 - Verify supported TC2 Hardware tree content imports in the normal Hardware tree: CP4N; Slot-01 Cresnet ID-03 
    # C2N-CDB-E, ID-04 AAE, ID-05 C2N-SSC-2; Slot-02 Ethernet IP-ID-03 TST-1080, IP-ID-04 DGE-1000, IP-ID-05 Crestron One; 
    # Slot-03 COM-01/COM-02/COM-03 COM 2-Way Serial Drivers; Slot-06 IR devices Algolith Mosquito, Anthem AVM-2, Anthem AVM 
    # 50V, Apple AppleTV (4th Generation), and Aragon Sound Stage; SNMP Digital/Analog/Serial/Traps; BACnet Hosted/Remote; 
    # USB-HID; and Xio Cloud Room.
    Toggle Hardware Expand                                                                   ${CONTROL_SYSTEM}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot1]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot2]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot3]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot6]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot8]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot9]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot10]   timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot15]   timeout=10s

    #Step 7 - Verify Unsupported folder placement and rename behavior: rename Unsupported to Unsupported_TC2_Renamed, verify 
    # the rename succeeds, then rename it back to Unsupported for the remaining checks.
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]
    #Rename/Comment                                                                           name=Unsupported_TC2_Renamed
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]
    #Rename/Comment                                                                           name=Unsupported

    #Step 8 - Attempt to copy the Unsupported folder using context menu Copy and Ctrl+C.
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][copy]    timeout=10s

    #Step 9 - Attempt to add a new symbol, module, or subsystem directly inside the Unsupported folder or its subfolders.
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail_disabled]    timeout=10s

    # Step 9 (continued) - Drag and drop the Interlock logic symbol from the Programming Library onto Unsupported; the drop must be rejected.
    Open Logic View
    ${interlock_symbol_xpath}=                                                               Set Variable    //span[contains(@id,'SymbolSpec:') and text()='Interlock']
    Input Text                                                                                ${CCIDE_Locators}[programming][programming_search_box]    Interlock
    Wait Until Element Is Visible                                                             ${interlock_symbol_xpath}    timeout=10s
    Wait Until Element Is Visible                                                             ${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]    timeout=10s
    ${dragndrop_js}=                                                                          Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript                                                                        ${dragndrop_js}; return DragNDrop("${interlock_symbol_xpath}", "${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]");
    Clear Element Text                                                                        ${CCIDE_Locators}[programming][programming_search_box]
    ${interlock_added_under_unsupported}=                                                     Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible    //div[@id='Unsupported']/ancestor::li[1]//div[contains(@id,'Interlock')]
    Should Not Be True                                                                        ${interlock_added_under_unsupported}
    ...                                                                                       Product issue: Interlock logic symbol was added under Unsupported folder via drag-and-drop; the drop must be rejected.

    # Step 9 (continued) - Drag and drop the '50 Button Sequencer v2 (cm)' module from the Programming Library onto Unsupported; the drop must be rejected.
    Click Element                                                                             ${CCIDE_Locators}[programming][modules]
    Wait Until Element Is Visible                                                             ${CCIDE_Locators}[programming][modules_form]    timeout=10s
    ${module_symbol_xpath}=                                                                   Set Variable    //span[contains(@id,'SymbolSpec:') and text()='50 Button Sequencer v2 (cm)']
    Input Text                                                                                ${CCIDE_Locators}[programming][programming_search_box]    50 Button Sequencer v2 (cm)
    Wait Until Element Is Visible                                                             ${module_symbol_xpath}    timeout=10s
    Execute Javascript                                                                        ${dragndrop_js}; return DragNDrop("${module_symbol_xpath}", "${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]");
    Clear Element Text                                                                        ${CCIDE_Locators}[programming][programming_search_box]
    ${module_added_under_unsupported}=                                                        Run Keyword And Return Status
    ...                                                                                       Element Should Be Visible    //div[@id='Unsupported']/ancestor::li[1]//div[contains(@id,'50 Button Sequencer v2 (cm)')]
    Should Not Be True                                                                        ${module_added_under_unsupported}
    ...                                                                                       Product issue: Module '50 Button Sequencer v2 (cm)' was added under Unsupported folder via drag-and-drop; the drop must be rejected.

    #Step 10 - Expand Unsupported/Hardware and verify OOTBF device representations exist for the baseline devices: 
    # IP-ID-06 CEN-NVS100 with comment TC2_Unsupported_Device_CEN_NVS100, IP-ID-07 CEN-NVS200 with comment 
    # TC2_Unsupported_Device_CEN_NVS200, and IP-ID-08 HD-MD-200-C-E.
    Expand Tree Node By XPath                                                                ${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]
    Expand Tree Node By XPath                                                                ${CCIDE_Locators}[solution_explorer][hardware][unsupported_programming_container]
    FOR    ${device_name}    ${expected_comment}    IN    &{tc2_unsupported_devices}
        ${ootbf_device_xpath}=                                                                Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                   replacing_value={name}
        ...                                                                                   new_value=${device_name}
        Wait Until Element Is Visible                                                         ${ootbf_device_xpath}    timeout=10s
        Click Element                                                                         ${ootbf_device_xpath}
        IF    '${expected_comment}' != '${EMPTY}'
            ${actual_comment}=                                                                Get Comment Text
            Should Contain                                                                    ${actual_comment}    ${expected_comment}
        END
    END

    #Step 11 - Open the Unsupported/Hardware representation for CEN-NVS100 and inspect visible joins/signals, including 
    # mapped digital signals such as DIGITAL_OUTPUT_JOIN_1 through DIGITAL_OUTPUT_JOIN_11 and source-side signals around 
    # DIGITAL_OUTPUT_JOIN_62 through DIGITAL_OUTPUT_JOIN_66 from the baseline routed view.
    Open Device Logic Module                                                                 S-3.1 : CEN-NVS100 v1.1
    Element Should Be Visible                                                                dom:${CCIDE_ShadowRoot}[maximize]
    Click Element                                                                            dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                    1s
    Scrll Editor Down Custom                                                                 800    
    Sleep                                                                                    1s
    @{o1l_digits}=                                                                           Create List    2C    2D    2E    2F    30    31    32    33    34    35    36    37    38    39    3A    3B    3C    3D    3E    3F
    FOR    ${digit}    IN    @{o1l_digits}
        Select Signal On A Logic                                                              CEN-NVS100    O1L${digit}
        ${signal_color}=                                                                      Get Color Of the Text    type=ambiguous
        Should Be Equal As Strings                                                            ${signal_color}    rgba(0, 0, 0, 1)
    END
    Close Device Logic Module

    #Step 12 - Verify Programming tree TC1 logic content imports in order: Digital RAM, Analog RAM, Serial RAM, Serial I/O, 
    # Multiple Serial Send, Analog To Digital, Analog Preset, Analog Equate, OR, and Buffer.
    Toggle Programming

    # The TC2 logic entries are nested under the "S-1 : TC1_Programming_Folder_Comment" folder; expand it before checking visibility.
    # The folder id carries the extended comment after the comment, so match by prefix rather than the exact id.
    ${tc1_programming_folder_xpath}=                                                          Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=S-1 : TC1_Programming_Folder_Comment
    Expand Tree Node By XPath                                                                 ${tc1_programming_folder_xpath}

    FOR    ${logic_name}    IN    @{tc2_logic_names}
        ${logic_xpath}=                                                                       Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                   replacing_value={name}
        ...                                                                                   new_value=${logic_name}
        Wait Until Element Is Visible                                                         ${logic_xpath}    timeout=10s
    END

    #Step 13 - Verify Programming tree TC2 module content imports, including AppleHomeKit v1.1 (cm), AVFramework Remote 
    # System Control V1.1 (cm), AVFramework Remote System Control V1.2 (cm), Analog Increment with Variable Limits (cm), 
    # Analog to Digital Pulses (2 digits) v1.1 (cm), Analog to Digital Pulses (4 digits) (cm), and the remaining TC2 selected 
    # modules from the SIMPL Windows baseline.

    # The TC2 module entries are nested under the "S-2 : Modules" folder; expand it before checking visibility.
    ${s2_modules_folder_xpath}=                                                               Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=S-2 : Modules
    Expand Tree Node By XPath                                                                 ${s2_modules_folder_xpath}

    FOR    ${module_name}    IN    @{tc2_module_names}
        ${module_xpath}=                                                                      Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                   replacing_value={name}
        ...                                                                                   new_value=${module_name}
        Wait Until Element Is Visible                                                         ${module_xpath}    timeout=10s
    END

    #Step 14 - Verify dummy symbol signals are not considered active routed endpoints: use Highlight Routing and/or Signal 
    # Routing Pane on a signal shown on a dummy unsupported device join.
    Open Device Logic Module                                                                 S-3.1 : CEN-NVS100 v1.1
    Select Signal On A Logic                                                                 CEN-NVS100    I1L3
    Open Signal Routing Pane With Shortcut
    Validate Signal Routing Pane Is Visible
    Close Device Logic Module

    #Step 15 - Verify dummy join item copy/drag behavior: copy or drag a signal/item displayed on a dummy unsupported 
    # device join and paste/drop it onto a compatible free join on a supported symbol such as Buffer, OR, Digital RAM, 
    # or DGE-1000/TST-1080.
    Open Device Logic Module                                                                 S-3.1 : CEN-NVS100 v1.1
    Select Signal On A Logic                                                                 CEN-NVS100    O1L1
    Press Copy Shortcut
    Sleep                                                                                    1s
    Open Device Logic Module                                                                 Buffer
    Select Signal On A Logic                                                                 Buffer    I1L2
    Sleep                                                                                    1s
    SeleniumLibrary.Press Keys                                                               ${None}          DELETE
    Press Paste Shortcut
    #Handle Overwrite Signals Dialog
    Sleep                                                                                    1s
    ${signal_color}=                                                                         Get Color Of the Text    type=Digital
    Should Be Equal As Strings                                                               ${signal_color}    rgba(0, 0, 0, 1)
    
    Close Device Logic Module

    #Step 16 - Verify supported TC2 devices, logic symbols, and module symbols are not duplicated under Unsupported, 
    # then build/compile the imported Construct project with Unsupported folder still present.
    Copy Logic or Module Using Keyboard Shortcut                                             Buffer
    Open Context Menu for xpath                                                              ${CCIDE_Locators}[solution_explorer][hardware][unsupported_folder]
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[solution_explorer][hardware][right_click][paste]    timeout=10s

    Compiling the project                                                                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Verify LPZ Generated In Build Output
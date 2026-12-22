*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             CONSIM_6525
${PROJECT_NAME}                                                                              CONSIM_6525
${IMPORT_ARCHIVE}                                                                            ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC1_CoreSupportedImport_archive.zip
${IMPORT_ARCHIVE_NAME}                                                                       CONSIM17_TC1_CoreSupportedImport_archive
${IMPORT_ARCHIVE_NAME_1}                                                                     CONSIM17_TC1_CoreSupportedImport_archive-1

# S-1 Programming folder logic entries and their expected comment (empty = no comment asserted for that logic).
&{s1_logic_comments}
...                                                                                          S-1.1 : Interlock=TC1_Interlock_Comment
...                                                                                          S-1.2 : Toggle=${EMPTY}
...                                                                                          S-1.3 : Set/Reset Latch=${EMPTY}
...                                                                                          S-1.4 : Memory Interlock=${EMPTY}
...                                                                                          S-1.5 : Serial Buffer=${EMPTY}
...                                                                                          S-1.6 : Analog Buffer=${EMPTY}
...                                                                                          S-1.7 : Multiple Discrete Serial Send=${EMPTY}
...                                                                                          S-1.8 : AND=${EMPTY}
...                                                                                          S-1.9 : One Shot=${EMPTY}
...                                                                                          S-1.10 : Analog Initialize=${EMPTY}

&{s2_module_comments}
...                                                                                          S-2.1 : AADS Front Panel XM Tuner GUI Interface v2.0 (cm)=TC1_AADS_Module_Comment
...                                                                                          S-2.2 : Adagio (AES) 12 Button Keypad Interface v2.3 (cm)=${EMPTY}
...                                                                                          S-2.3 : AMFM Hardware Interface v2.3 (cm)=${EMPTY}
...                                                                                          S-2.4 : AADS Front Panel iPod GUI Interface v1 (cm)=${EMPTY}
...                                                                                          S-2.5 : Adagio (AES) Room Host Interface (RSD) v1.0 (cm)=${EMPTY}
...                                                                                          S-2.6 : Europlex Adplex (cm)=${EMPTY}
...                                                                                          S-2.7 : Faroudja DV1000 DVD/CD (cm)=${EMPTY}
...                                                                                          S-2.8 : Fusion SSI Broadcast Message v1.0.1 (cm)=${EMPTY}
...                                                                                          S-2.9 : GE Interlogix Networx Zone Module v4.0 (cm)=${EMPTY}

*** Test Cases ***
Import TC 1 CONSIM 6525
    [Documentation]    This test case imports the legacy CONSIM_6525 project and validates the control system discovered from the archive.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run4    tag2
    [Setup]                                                                                  Prepare Import Test    ${IMPORT_ARCHIVE_NAME}
    [Teardown]                                                                               Clean Up After Import Test    ${IMPORT_ARCHIVE_NAME}

    #Step 1 - Launch Crestron Construct and verify the Start Page is available.
    Launch CCIDE Application
    
    #Step 2 - From the Start Page, select Open Existing Solution. In the file picker, change File Type to Legacy / Legacy SIMPL 
    # archive so the attached ZIP is visible, select CONSIM17_TC1_CoreSupportedImport.zip, and proceed with import.
    Import Legacy SIMPL Solution Zip File                                                    ${IMPORT_ARCHIVE}
    ${project_title}                                                                         Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${IMPORT_ARCHIVE_NAME} 

    
    #Step 3 - While import is running, observe the Import SMW progress popup/dialog, and wait for it to disappear once import completes.
    Wait For Import SMW Progress To Complete
    
    Wait Until Element Is Visible                                                            ${project_title}    timeout=30s
    
    #Step 4 - After import completes, verify a new Construct solution/project opens successfully.
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]    timeout=20s
    
    # The project row is collapsed after import (expander icon shows k-i-caret-alt-right); click it so Hardware/Programming render.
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

    #Step 5 - Close the imported solution. Import the same attached ZIP again using File > Open from the Application Host menu, 
    # again setting File Type to Legacy / Legacy SIMPL archive before selecting the ZIP.
    Close Solution
    
    Import Legacy SIMPL Solution Zip File                                                    ${EXECDIR}/Data/Legacy_simpl_solution_zip/CONSIM17_TC1_CoreSupportedImport_archive.zip
    ${project_title_1}                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][details][UI_Project]
    ...                                                                                      replacing_value={project}
    ...                                                                                      new_value=${IMPORT_ARCHIVE_NAME_1} 
    
    Wait For Import SMW Progress To Complete
    
    Wait Until Element Is Visible                                                            ${project_title_1}    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]    timeout=20s
   
    # The project row is collapsed after import (expander icon shows k-i-caret-alt-right); click it so Hardware/Programming render.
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

    #Step 6 - In the latest imported solution, capture the imported control-system label and verify Hardware tree placement and addresses
    # from the SIMPL Windows baseline: Slot-01 Cresnet devices ID-03 C2N-CDB-E, ID-04 AAE, ID-05 C2N-SSC-2; Slot-02 Ethernet devices IP-ID-03 TST-1080,
    #  IP-ID-04 TSW-1070, IP-ID-05 Crestron One; Slot-03 COM Ports with COM-01, COM-02, and COM-03 COM 2-Way Serial Driver entries; 
    # Slot-08 SNMP; Slot-09 BACnet; Slot-10 USB-HID; and Slot-15 Xio Cloud Room.
    
    Toggle Hardware Expand                                                                   ${CONTROL_SYSTEM}
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot1]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot2]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot3]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot8]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot9]    timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot10]   timeout=10s
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot15]   timeout=10s
    
    Toggle Ethernet Slot Expand                                                              slot_num=1
    @{crestnet_devices_slot1}=                                                               Create List    Cresnet Devices    C2N-CBD-E    AAE    C2N-SSC-2
    FOR    ${device}    IN    @{crestnet_devices_slot1}
        ${device_xpath}=                                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device}
        Wait Until Element Is Visible                                                        ${device_xpath}    timeout=10s
        Click Element                                                                        ${device_xpath}
    END
    
    Toggle Ethernet Slot Expand                                                              slot_num=2
    @{ethernet_devices_slot2}=                                                               Create List    Ethernet Devices    TST-1080    TSW-1070    Crestron One
    FOR    ${device}    IN    @{ethernet_devices_slot2}
        ${device_xpath}=                                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device}
        Wait Until Element Is Visible                                                        ${device_xpath}    timeout=10s
        Click Element                                                                        ${device_xpath}
    END
    
    Toggle Ethernet Slot Expand                                                              slot_num=3
    @{comport_devices_slot3}=                                                               Create List    COM Ports    COM 2-Way Serial Driver    COM 2-Way Serial Driver (3-pin)    COM 2-Way Serial Driver (3-pin)
    FOR    ${device}    IN    @{comport_devices_slot3}
        ${device_xpath}=                                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device}
        Wait Until Element Is Visible                                                        ${device_xpath}    timeout=10s
        Click Element                                                                        ${device_xpath}
    END
    
    @{devices_slots}=                                                                        Create List    Slot-08: SNMP    Slot-09: BACnet.    Slot-10: USB-HID    Slot-15: XiO-Cloud-Room
    FOR    ${device}    IN    @{devices_slots}
        ${device_xpath}=                                                                     Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${device}
        Wait Until Element Is Visible                                                        ${device_xpath}    timeout=10s
        Click Element                                                                        ${device_xpath}
    END
    
    #Step 7 - Verify device names and comments for TST-1080 and AAE in the Hardware tree and Properties Grid.
    Toggle Ethernet Slot Expand                                                              slot_num=1
    ${aae_device_xpath}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=AAE
    Wait Until Element Is Visible                                                            ${aae_device_xpath}    timeout=10s
    Click Element                                                                            ${aae_device_xpath}
    ${verify_comment}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][program_header_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TC1_AAE_Extended_Comment
    Wait Until Element Is Visible                                                            ${verify_comment}    timeout=10s
    
    Toggle Ethernet Slot Expand                                                              slot_num=2
    ${1080_device_xpath}=                                                                    Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TST-1080
    Wait Until Element Is Visible                                                            ${1080_device_xpath}    timeout=10s
    Click Element                                                                            ${1080_device_xpath}
    ${verify_comment_1}=                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[property_grid_properites][program_header_prop][verify_extended_comment_prop]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TC1_TST1080_Extended_Comment
    Wait Until Element Is Visible                                                            ${verify_comment_1}    timeout=10s
    
    
    #Step 8 - Select the imported project/hardware node and verify imported Program Header fields from the SMW baseline: Programmer, 
    # Dealer, Program Tag, and Program Comments.
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][hardware][device_tree]
    Verify Imported Program Header Fields

    #Step 9 - Verify Programming tree Logic folder structure from the baseline: S-1 TC1_Programming_Folder_Comment; S-1.1 Interlock 
    # with comment; S-1.2 Toggle; S-1.3 Set/Reset Latch; S-1.4 Memory Interlock; S-1.5 Serial Buffer; S-1.6 Analog Buffer; S-1.7 
    # Multiple Discrete Serial Send; S-1.8 AND; S-1.9 One Shot; and S-1.10 Analog Initialize.
    Scroll Project Explorer Container
    Toggle Programming
    ${s1_folder_xpath}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=S-1 :
    Expand Tree Node By XPath                                                                 ${s1_folder_xpath}
    Click Element                                                                             ${s1_folder_xpath}
    ${s1_folder_comment}=                                                                     Get Comment Text
    Should Contain                                                                            ${s1_folder_comment}    TC1_Programming_Folder_Comment

    #create a list of logic comments for verification - S-1.1 Interlock; S-1.2 Toggle; S-1.3 Set/Reset Latch; S-1.4 Memory Interlock; S-1.5 Serial Buffer; S-1.6 Analog Buffer; S-1.7 Multiple Discrete Serial Send; S-1.8 AND; S-1.9 One Shot; and S-1.10 Analog Initialize.    
    
    FOR    ${logic_id}    ${expected_comment}    IN    &{s1_logic_comments}
        ${logic_xpath}=                                                                       Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                   replacing_value={name}
        ...                                                                                   new_value=${logic_id}
        Wait Until Element Is Visible                                                         ${logic_xpath}    timeout=10s
        Click Element                                                                         ${logic_xpath}
        IF    '${expected_comment}' != '${EMPTY}'
            ${actual_comment}=                                                                Get Comment Text
            Should Contain                                                                    ${actual_comment}    ${expected_comment}
        END
    END

    #Step 10 - Verify Programming tree Modules folder structure from the baseline: S-2.1 AADS Front Panel XM Tuner GUI Interface v2.0 
    # (cm) with comment; S-2.2 Adagio (AES) 12 Button Keypad Interface v2.3 (cm); S-2.3 AMFM Hardware Interface v2.3 (cm); S-2.4 AADS 
    # Front Panel iPod GUI Interface v1 (cm); S-2.5 Adagio (AES) Room Host Interface (RSD) v1.0 (cm); S-2.6 Europlex Adplex (cm);
    #  S-2.7 Faroudja DV1000 DVD/CD (cm); S-2.8 Fusion SSI Broadcast Message v1.0.1 (cm); and S-2.9 GE Interlogix NetworX Zone Module 
    # v4.0 (cm).
    ${s2_folder_xpath}=                                                                       Custom Dynamically Change the XPath
    ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                       replacing_value={name}
    ...                                                                                       new_value=S-2 :
    Expand Tree Node By XPath                                                                 ${s2_folder_xpath}
    Click Element                                                                             ${s2_folder_xpath}
    
    FOR    ${module_id}    ${expected_comment}    IN    &{s2_module_comments}
        ${module_xpath}=                                                                       Custom Dynamically Change the XPath
        ...                                                                                   ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                   replacing_value={name}
        ...                                                                                   new_value=${module_id}
        Wait Until Element Is Visible                                                         ${module_xpath}    timeout=10s
        Click Element                                                                         ${module_xpath}
        IF    '${expected_comment}' != '${EMPTY}'
            ${actual_comment}=                                                                Get Comment Text
            Should Contain                                                                    ${actual_comment}    ${expected_comment}
        END
    END

    #Step 11 - Verify comments and extended comments on TST-1080, AAE, Interlock, the S-1 programming folder, and AADS Front Panel 
    # XM Tuner GUI Interface v2.0 (cm).
    # Already verified: TST-1080/AAE extended comments in Step 7, Interlock/S-1 folder comments in Step 9, AADS module comment in Step 10.
    
    #Step 12 - Open TST-1080 detailed views and verify routed signal preservation: Digital output joins 18 through 32 remain routed 
    # as baseline, Analog output joins 14 through 32 remain routed as baseline, and Serial output joins SERIAL_OUTPUT_JOIN_1 and 
    # SERIAL_OUTPUT_JOIN_2 remain routed.
    Open Device Logic Module                                                                 TST-1080
    # I1L1-I1L9, I1LA-I1LF are unrouted baseline joins; their selected text must stay default black.
    @{i1l_digits}=                                                                            Create List    1    2    3    4    5    6    7    8    9    A    B    C    D    E    F
    FOR    ${digit}    IN    @{i1l_digits}
        Select Signal On A Logic                                                              TST-1080    I1L${digit}
        ${signal_color}=                                                                      Get Color Of the Text    type=Digital
        Should Be Equal As Strings                                                            ${signal_color}    rgba(0, 0, 0, 1)
    END
    #  O1L1-O1L9, O1LA-O1LF are unrouted baseline joins; their selected text must stay default black.
    @{o1l_digits}=                                                                            Create List    1    2    3    4    5    6    7    8    9    A    B    C    D    E    F    10    11
    FOR    ${digit}    IN    @{o1l_digits}
        Select Signal On A Logic                                                              TST-1080    O1L${digit}
        ${signal_color}=                                                                      Get Color Of the Text    type=Digital
        Should Be Equal As Strings                                                            ${signal_color}    rgba(0, 0, 0, 1)
    END
    # O1L13-O1L19, O1L1A-O1L20 are unrouted baseline joins; their selected text are in red color.
    @{o1l_red_digits}=                                                                       Create List    13    14    15    16    17    18    19    1A    1B    1C    1D    1E    1F    20
    FOR    ${digit}    IN    @{o1l_red_digits}
        Select Signal On A Logic                                                              TST-1080    O1L${digit}
        ${signal_color}=                                                                      Get Color Of the Text    type=Digital
        Should Be Equal As Strings                                                            ${signal_color}    rgba(219, 26, 26, 0.98)
    END
    
    Click Element                                                                            ${CCIDE_Locators}[signals][signal_analog_button]
    #  O2L1-O2L9, O2LA-O1LD are unrouted baseline joins; their selected text must stay default black.
    @{o2l_digits}=                                                                            Create List    1    2    3    4    5    6    7    8    9    A    B    C    D
    FOR    ${digit}    IN    @{o2l_digits}
        Select Signal On A Logic                                                              TST-1080    O2L${digit}
        ${signal_color}=                                                                      Get Color Of the Text    type=Analog
        Should Be Equal As Strings                                                            ${signal_color}    rgba(0, 0, 0, 1)
    END
    
    @{o2l_red_digits}=                                                                       Create List    E    F    10    11    12    13    14    15    16    17    18    19    1A    1B    1C    1D    1E    1F    20
    FOR    ${digit}    IN    @{o2l_red_digits}
        Select Signal On A Logic                                                              TST-1080    O2L${digit}
        ${signal_color}=                                                                      Get Color Of the Text    type=Analog
        Should Be Equal As Strings                                                            ${signal_color}    rgba(219, 26, 26, 0.98)
    END
    
    Close Device Logic Module

    #Step 13 - In TST-1080 Digital detailed view, verify the legacy comment signal on press18 displays as //.
    Open Device Logic Module                                                                 TST-1080
    Select Signal On A Logic                                                                 TST-1080    O1L12
    ${press18_comment}=                                                                      Get Signal Text    name=TST-1080    signal_side=O1L12
    Should Be Equal As Strings                                                               ${press18_comment}    //
    Close Device Logic Module

    #Step 14 - Open the first COM 2-Way Serial Driver properties and verify imported serial settings: Baud Rate 115200, Data Bits 7, 
    # Stop Bits 2, Parity 0, Pacing 1235 ms, Comm Std RS485, HW Handshaking RTS/C, and SW Handshaking XON.
    Expand Tree Node By XPath                                                                ${CCIDE_Locators}[devices][slot3]
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[devices][slot3_com1]    timeout=10s
    Click Element                                                                            ${CCIDE_Locators}[devices][slot3_com1]
    Verify Imported Serial Property Fields

    #Step 15 - Verify Unsupported folder behavior for this supported archive.
    ${unsupported_visible}=                                                                  Run Keyword And Return Status
    ...                                                                                      Element Should Be Visible
    ...                                                                                      //div[contains(@id,'Unsupported')]
    Should Not Be True                                                                       ${unsupported_visible}

    #Step 16 - Build/compile the imported Construct project and locate the generated Construct LPZ output, then compare the .lpz 
    # files of the imported Construct project and the attached SIMPL Windows baseline LPZ CONSIM17_TC1_CoreSupportedImport.lpz 
    # using the Dump Utility tool.
    Compiling the project                                                                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Verify LPZ Generated In Build Output
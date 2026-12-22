*** Settings ***
Resource                                                                                     Resources/Keywords/FolderValidaton.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot



*** Variables ***


${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_4607
${PROJECT_NAME}                                                                              CONSIM_4607

${SOURCE_ELEMENT_ID}      //*[contains(text(), 'Parkervision Cameraman High Reliability')]
${TARGET_ELEMENT_ID}      //*[contains(text(), 'Programming')]

@{MODULE_NAMES}                                                                              Dynamic Message To Computer Port (cm)

@{MODULE_NAMES_1}                                                                            Adagio Source-Type XPoint Map (cm)
...                                                                                          Address Book Manager v1.0.0 (cm)
...                                                                                          Address Book Provider - Cisco C-Series v1.0.0 (cm)
...                                                                                          Address Book Provider - JSON File v1.0.0 (cm)
...                                                                                          Address Book Provider - JSON Serial v1.0.0 (cm)

@{LOGIC_LIST}                                                                                Serial I/O 
...                                                                                          Interlock
...                                                                                          Analog Ramp
...                                                                                          Analog Buffer 
...                                                                                          Serial Buffer

** Test Cases ***
SIMPL Plus Modules
    [Tags]                                                                                   regression    legacy_crestron_modules    vm1    run1    tag1
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with a SIMPL Project with CP4 hardware.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - In programming library, click on modules and verify by default both SIMPL and SIMPL+ buttons are enabled and both SIMPL and SIMPL+ modules are 
    # visible in the list available in programming library.
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][view_link]
    Sleep                                                                                    5s
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[menu][view][programming]
    ...                                                                                      timeout=5s
    Click Element                                                                            xpath:${CCIDE_Locators}[menu][view][programming]
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][modules]
    Sleep                                                                                    5s
    Click Element                                                                            ${CCIDE_Locators}[programming][modules]
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][simpl]
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][simpleplus]
    Sleep                                                                                    3s
    

    #Step 3 - In programming library, click on modules and then just enable SIMPL+ button and disable the SIMPL Modules button and verify only SIMPL+ modules 
    # are present below the list. ( "+" icon will be present).
    Click Element                                                                            ${CCIDE_Locators}[programming][simpl]
    Sleep                                                                                    3s
    Element Should Be Visible                                                                ${CCIDE_Locators}[programming][simpl_disabled]
    Sleep                                                                                    3s
    
    #Step 4 - Add S+ modules using drag-and-drop, Verify the modules are added in programming tree.
    Search Module                                                                            Parkervision Cameraman High Reliability CRC (cm)
    
    ${js}      Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript     ${js}; return DragNDrop("${SOURCE_ELEMENT_ID}", "${TARGET_ELEMENT_ID}");
    Sleep  10s
    Capture Page Screenshot
    Sleep  5s

    #Step 5 - Open the detailed view of added modules in programming tree with Right click menu > Show detail.
    ${logic_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Parkervision Cameraman High Reliability CRC (cm)
    Click Element                                                                            ${logic_xpath}
    Open Context Menu                                                                        ${logic_xpath}
    Sleep                                                                                    3s 
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    
    ${logic_title_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=Parkervision Cameraman High Reliability CRC (cm)
    Wait Until Element Is Visible                                                            ${logic_title_xpath}
    Sleep                                                                                    3s
    Close Device Logic Module
    
    #Step 6 - Add s + modules with double click. Verify the modules are added in programming tree.
    Add Modules                                                                              @{MODULE_NAMES}
    
    #Step 7 - Open the detailed view of added modules in programming tree by double clicking on the modules in programming tree.
    ${logic_xpath}                                                                           Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${MODULE_NAMES}[0]
    
    Double Click Element                                                                     ${logic_xpath}
    Sleep                                                                                    3s 
    ${logic_title_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[logics][generic_logic_title]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${MODULE_NAMES}[0]
    Wait Until Element Is Visible                                                            ${logic_title_xpath}
    Sleep                                                                                    3s
    Close Device Logic Module
    
    #Step 8 - Add s + modules with speedkey (Adagio Source-Type XPoint Map (cm), Address Book Manager v1.0.0 (cm), Address Book Provider - Cisco C-Series vl.0.0 (cm), 
    # Address Book Provider - JSON File v1.0.0 (cm), Address Book Provider - JSON Serial vl.0.0 (cm)).
    FOR                                                                                      ${mod_name}        IN        @{MODULE_NAMES_1}
        Add the Logic using the speedKey                                                     ${mod_name}
    END

    #Step 9 - Open all the modules detailed view by ctrl + d.
    #Step 10 - Assign signal names with Ctrl Shift B for each modules.
    FOR                                                                                      ${mod_name}        IN        @{MODULE_NAMES_1}
        ${logic_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${mod_name}
        Click Element                                                                        ${logic_xpath}
        Sleep                                                                                3s
        ${os_name}=                                                                          Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                       ${logic_xpath}       COMMAND+d
            Sleep                                                                            2s
            SeleniumLibrary.Press Keys                                                       ${logic_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                       ${logic_xpath}          CONTROL+d
            Sleep                                                                            2s
            SeleniumLibrary.Press Keys                                                       ${logic_xpath}        CTRL+SHIFT+B        ENTER
        END

        ${logic_title_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[logics][generic_logic_title]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${mod_name}
        Wait Until Element Is Visible                                                        ${logic_title_xpath}
        Sleep                                                                                3s
        Close Device Logic Module
    
    END

    #Step 11 - Add logic String IO, Interlock, Analog ramp, Analog buffer and Serial Buffer and DeviceTSW-1070.
    Add Device                                                                               TSW-1070        1
    
    #FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    #END

    #Step 12 - Open detailed view of Analog buffer and serial buffer and copy a analog signal from Address Book Manager SIMPL+ module and paste it on analog buffer 
    # and delete the signal and then copy a serial signal from Adress book manager and paste it on the same signal and verify the signals is getting added and no 
    # toast notification is shown.
    
    #Step 13 - Give signal names and Do signal routing for s+ modules
    ${device_name_xpath}                                                                     Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=TSW-1070
    
    Double Click Element                                                                     ${device_name_xpath}
    Sleep                                                                                    3s 
    Add Signal Name to Logic                                                                 logic_name=TSW-1070    signal_side=O1L1    signal_name=ABCC
    Sleep                                                                                    3s 
    Close Device Logic Module
    
    ${mod_xpath}                                                                             Custom Dynamically Change the XPath
    ...                                                                                      ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                      replacing_value={name}
    ...                                                                                      new_value=${MODULE_NAMES_1}[1]
    
    Double Click Element                                                                     ${mod_xpath}
    Sleep                                                                                    3s 
    Add Signal Name to Logic                                                                 logic_name=${MODULE_NAMES_1}[1]    signal_side=I1L1    signal_name=ABCC
    Sleep                                                                                    5s
    ${color}                                                                                 Get Color Of the Text    Digital
    Should Be Equal As Strings                                                               ${color}     rgba(0, 0, 0, 1) 
    Sleep                                                                                    3s
    
    #Step 14 - Verify S+ module addition within nested folders.
    Click Element                                                                            ${TARGET_ELEMENT_ID} 
    Sleep  3s
    SeleniumLibrary.Press Keys                                                               ${None}        ALT+s        ENTER
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}   ENTER
    Sleep                                                                                    1s
    SeleniumLibrary.Press Keys                                                               //div[@id="S-13 : New Subsystem"]    Adagio Source-Type XPoint Map (cm)    ENTER
    Sleep                                                                                    3s
    Capture Page Screenshot
    Sleep  3s
    Nested Folder from Keyboard Shortcut with Logic or Module at Each Level                  Adagio Source-Type XPoint Map (cm)        Adagio Source-Type XPoint Map (cm)
    
    #Step 15 - Check signal both input and output names as well as parameters for S+ modules
    #Step 16 - Compile the program
    Open Context Menu                                                                        ${TARGET_ELEMENT_ID}
    Sleep                                                                                    3s 
    Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    ...                                                                                      timeout=5s
    Sleep                                                                                    3s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                    3s
    compile the project                                                                      ${SOLUTION_NAME}

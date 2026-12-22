*** Settings ***
Resource                                                                                          Resources/Keywords/DeleteSignalGlobally.robot
Resource                                                                                          Resources/Keywords/FolderValidaton.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Interlock
...                                                                                               Toggle 
...                                                                                               Analog Preset
...                                                                                               Analog Ramp
...                                                                                               Serial Substring (Expandable)
...                                                                                               Serial I/O
...                                                                                               Multiple Discrete Serial Send
...                                                                                               Signal Debugger with Label
...                                                                                               Analog Buffer

@{LOGIC_LIST_1}                                                                                   Memory Interlock
...                                                                                               Toggle 
...                                                                                               Analog Preset
...                                                                                               Analog Ramp

@{DEVICE_NAMES}                                                                                   Crestron One
...                                                                                               HZ2-KPCN
...                                                                                               CLX-1DIM8
...                                                                                               C2N-CBD-E
...                                                                                               CEN-CI3-1
...                                                                                               CEN-CI3-3
...                                                                                               CEN-IO-RY-104
...                                                                                               INET-IOEX-IRCOM

@{MODULE_NAMES}                                                                                   AccuWater R116 (cm)
...                                                                                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)            
...                                                                                               12-button Numeric Keypad v1.1 (cm)
...                                                                                               Adcom GTP-602 (cm)
...                                                                                               Animator v1.1 (cm)

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3275
${PROJECT_NAME}                                                                                   CONSIM_3275
${PROJECT_NAME_1}                                                                                 CONSIM_3275_1

*** Test Cases ***

Make Symbol Complete of Logic or Module or Device

    [Tags]                                                                                        regression    application_operation    vm1    run4    tag6


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system MC4

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - Add following logic symbols to program. Interlock, toggle, Preset, RAMP, STRINGIO, Multiple Descrete Serial Send, XSIG, ABUFFER
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END


    #Step 3 - Check make symbol complete for logic symbols with input and output digital signals from context menu and parameters for interlock and toggle
    # Check make symbol complete using ctrl + i for logic symbols with input and output analog signals and parameters for analog preset and RAMP
    # Check make symbol complete for logic symbols with input and output serial signals and parameters for Seral IO and multiple descrete send
    # Check make symbol complete for logic symbols with input and output ambugious signals and parameters for Xsig and Analog Buffer
    
    Complete Logics/Modules                                                                       Interlock
    Complete Logics/Modules                                                                       Toggle

    Complete Logics/Modules Using Keyboard Shortcut                                               Analog Preset
    Complete Logics/Modules Using Keyboard Shortcut                                               Analog Ramp
    
    Complete Logics/Modules                                                                       Serial Substring (Expandable)
    Complete Logics/Modules                                                                       Multiple Discrete Serial Send

    Complete Logics/Modules                                                                       Signal Debugger with Label
    
    #Step 4 - Check Make Symbol Complete from detail view of logic for remaining symbols in detail view and maximize view

    Complete Logics/Modules                                                                       Analog Buffer

    
    #Step 5 - Add Following Devices, Crestron One, HZ2KPCN, C3COM3, CLX-1DIM8, C2N-CBD-E, CEN-CI3-1, CEN-CI3-3, CEN-IO-RY-104, INET-IOEX-IRCOM-IR2
    Add Devices                                                                                   @{DEVICE_NAMES}
    
    #Step 6 - Check make symbol complete for Ethernet devices with right click menu and Ctrl + i (Crestron One), Check make symbol complete for Cresnet devices with 
    # right click menu and Ctrl + i (HZ2KPCN), Check make symbol complete for COM devices with right click menu and Ctrl + i (C3COM3)
    Complete Logics/Modules Using Keyboard Shortcut                                               Crestron One
    
    #Complete Logics/Modules                                                                       CLX-1DIM8
    
    #Step 7 - Check Make Symbol Complete from detail view of device for remaining device in detail view and maximize view
    #Complete Logics/Modules                                                                       C2N-CBD-E
    #Complete Logics/Modules                                                                       CEN-CI3-1
    #Complete Logics/Modules                                                                       CEN-CI3-3

    #Step 8 - Add following modules symbols to program. AccuWater R116, Adagio, 12Button Numeric Keypad, Adcom GTP-602(cm), Animator v1.1(cm)
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #Step 9 - For given modules check make symbol complete with right click menu and Ctrl + I shortcut (Adcom GTP-602(cm),Animator v1.1(cm))
    Complete Logics/Modules Using Keyboard Shortcut                                               Adcom GTP-602 (cm)

    Complete Logics/Modules                                                                       Animator v1.1 (cm)   
    
    Click On Save in ToolBar Menu
    #Step 10 - Perform make symbol complete on 1 symbol. After that try to close construct solution and verify.
    Complete Logics/Modules                                                                       AccuWater R116 (cm)

    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[save_changes][save_changes_title_text]        timeout=10s
    
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}
    
    Click Element                                                                                 ${CCIDE_Locators}[save_changes][dont_save_solution] 
    Sleep                                                                                         2s
    
    #Step 11 - After Make symbol complete now restart construct without saving it.
    Click Element                                                                                 //div[contains(@id,'${SOLUTION_NAME}')]
    Sleep                                                                                         3s
    toggle Programming
    Sleep                                                                                         2s

    ${symbol_incomplete_xpath}                                                                    Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_incomplete]
    ...                                                                                           replacing_value={logic_name}
    ...                                                                                           new_value=AccuWater R116 (cm)
    
    Wait Until Element Is Visible                                                                 ${symbol_incomplete_xpath}    timeout=10s

    #Step 12 - Make changes in project of having 5 levels of subsystems. Eg. Parent (level1)> child1(level2) >child2(level3)>child3(level4)>child4(level5). 
    # Add 15 different logic on lowermost folder (child4), Do not program any of logic, check make symbol complete from top level (Parent).
    Sleep                                                                                         1s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         1s
    SeleniumLibrary.Press Keys                                                                    ${None}    ALT+s        ENTER
    Sleep                                                                                         0.2s
    SeleniumLibrary.Press Keys                                                                    ${None}        ENTER
    Sleep                                                                                         2s
    Capture Page Screenshot
    
    
    Nested Folder upto Level 5 from Keyboard Shortcut                                             S-15 
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST_1}
    Add Logic using Drag and Drop On Target                                                       @{LOGIC_LIST_1}        target_xpath=//div[@id="S-15.1.1.1.1.1 : New Subsystem"]
    #END


    Click Element                                                                                 //div[@id="S-15 : New Subsystem"]
    Scroll Project Explorer Container   
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep                                                                                     2s
        SeleniumLibrary.Press Keys                                                                //div[@id="S-15 : New Subsystem"]    COMMAND+i
    ELSE
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                //div[@id="S-15 : New Subsystem"]    CTRL+i
    END
    Sleep                                                                                         2s 
    
    ${folder_complete}=                                                                           Replace String    
    ...                                                                                           ${CCIDE_Locators}[speed_key][folder_incomplete]    {name}    "S-15 : New Subsystem"
    Wait Until Element Is Not Visible                                                             ${folder_complete}    timeout=10s       
    Capture Page Screenshot
    
    #Step 13 - Create a project 5 levels of subsystem, add 15 different logic , check make symbol complete from top level when few logic are programmed
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][save_all]
    Sleep                                                                                         3s

    Custom Add SIMPL Project                                                                      proj_name=${PROJECT_NAME_1}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    Click Element                                                                                 //div[@title='${PROJECT_NAME_1}']

    Double Click Element                                                                          //div[@title='${PROJECT_NAME_1}']
    Sleep                                                                                         1s
    ${prg_xpath}                                                                                  Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][project_wise_prg_folder]
    ...                                                                                           replacing_value={name}
    ...                                                                                           new_value=${PROJECT_NAME_1}
    Sleep                                                                                         1s    
    Click Element                                                                                 ${prg_xpath}
    Sleep                                                                                         1s
    SeleniumLibrary.Press Keys                                                                    ${None}        ALT+s        ENTER
    Sleep                                                                                         0.2s
    SeleniumLibrary.Press Keys                                                                    ${None}        ENTER
    Sleep                                                                                         1s
    
    Nested Folder upto Level 5 from Keyboard Shortcut                                             S-1        
    
    Add Logic using Drag and Drop On Target                                                       @{LOGIC_LIST_1}       target_xpath=//div[@id="S-1.1.1.1.1.1 : New Subsystem"]

    Click Element                                                                                 //div[@id="S-1 : New Subsystem"]
    Scroll Project Explorer Container   
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep                                                                                     3s
        SeleniumLibrary.Press Keys                                                                //div[@id="S-1 : New Subsystem"]    COMMAND+i
    ELSE
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                //div[@id="S-1 : New Subsystem"]    CTRL+i
    END
    Sleep                                                                                         3s 
    
    ${folder_complete}=                                                                           Replace String    
    ...                                                                                           ${CCIDE_Locators}[speed_key][folder_incomplete]    {name}    "S-1 : New Subsystem"
    Wait Until Element Is Not Visible                                                             ${folder_complete}    timeout=10s       
    Capture Page Screenshot
    
    #Check EULA File Exists in the system
    Check EULA File Exists

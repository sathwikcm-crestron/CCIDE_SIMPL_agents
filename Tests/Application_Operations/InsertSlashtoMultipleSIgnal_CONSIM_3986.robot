*** Settings ***
Resource                                                                                          Resources/Keywords/DeleteSignalGlobally.robot
Resource                                                                                          Resources/Keywords/SetWatchOnAllSignals.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Analog Compare 
...                                                                                               Interlock
...                                                                                               Serial I/O
...                                                                                               Toggle
...                                                                                               Analog Buffer

@{DEVICE_NAMES}                                                                                   TSW-1070
...                                                                                               HZ2-KPCN
...                                                                                               CLX-1DIM8

@{MODULE_NAMES}                                                                                   AccuWater R116 (cm)
...                                                                                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)            

${CONTROL_SYSTEM}                                                                                 PRO4
${SOLUTION_NAME}                                                                                  CONSIM_3986
${PROJECT_NAME}                                                                                   CONSIM_3986

*** Test Cases ***

Insert Slash to Multiple Signal

    [Tags]                                                                                        regression    application_operation    vm1    run4    tag4


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system PRO4 in Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - Add following logic/device/module symbol, Logic symbols: INIT, IL, TOGGLE. Device Symbols: TSW-1070, HZ2-KPCN, CNX-B8. Module symbols: AccuWater R116, Adaigo
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END
    
    
    Add Devices                                                                                   @{DEVICE_NAMES}
      
    #Step 3 - Check adding // through context menu on Digital Join in the Logic/Module/Device Symbol

    Insert '//' to Multiple Signals in Logics/Modules                                             HZ2-KPCN Button/LED Functions                I1L1
    Insert '//' to Multiple Signals in Logics/Modules                                             Interlock                                    I1L1
    Insert '//' to Multiple Signals in Logics/Modules                                             AccuWater R116 (cm)                          I1L1
    

    #Step 4 - Check adding // through Option Alt + F5 on Digital Join in the Logic/Module/Device Symbol

    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut            HZ2-KPCN Button/LED Functions                O1L2
    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut            AccuWater R116 (cm)                          O1L1
    
    
    #Step 5 - Check adding // through context menu on Analog Join in the Logic/Module/Device Symbol
    Insert '//' to Multiple Signals in Logics/Modules                                             Analog Compare                                            I1L1
    Insert '//' to Multiple Signals in Logics/Modules                                             Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)        I1L1
    
    
    #Step 6 - Check adding // through Option Alt + F5 on Analog Join in the Logic/Module/Device Symbol
    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut            Analog Compare                                            I1L2
    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut            Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)        O1L6
    
    
    #Step 7 - Check adding // through context menu on Serial Join in the Logic/Module/Device Symbol
    Insert '//' to Multiple Signals in Logics/Modules                                             Serial I/O                 I1L1
    Insert '//' to Multiple Signals in Logics/Modules                                             AccuWater R116 (cm)        O1L11
    
    #Step 8 - Check adding // through Option Alt + F5 on Serial Join in the Logic/Module/Device Symbol
    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut            Serial I/O                 O1L1
    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut            AccuWater R116 (cm)        O1L16
    
    #Step 9 - Check removing // through context menu on Digital Join in the Logic/Module/Device Symbol
    Remove '//' to Multiple Signals in Logics/Modules                                             Interlock               I1L1
    
    #Step 10 - Check removing // through Option + F5 on Digital Join in the Logic/Module/Device Symbol
    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut           AccuWater R116 (cm)     I1L1
    
    #Step 11 - Check removing // through context menu on Analog Join in the Logic/Module/Device Symbol
    Remove '//' to Multiple Signals in Logics/Modules                                             Analog Compare                                            I1L1
    
    #Step 12 - Check removing // through Option + F5 on Analog Join in the Logic/Module/Device Symbol
    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut            Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)        O1L6
    
    #Step 13 - Check removing // through context menu on Serial Join in the Logic/Module/Device Symbol
    Remove '//' to Multiple Signals in Logics/Modules                                             Serial I/O                 I1L1
    
    #Step 14 - Check removing // through Option + F5 on Serial Join in the Logic/Module/Device Symbol
    Insert or Remove '//' to Multiple Signal in Logics/Modules Using Keyboard Shortcut            AccuWater R116 (cm)        O1L16
    
    #Step 15 - Check dirty state after adding or removing //.
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}
    
    #Step 16 - Check for prompt for save when try to close after adding or removing //.
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]

    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]

    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[save_changes][save_changes_title_text]        timeout=10s
    
    Click Element                                                                                 ${CCIDE_Locators}[save_changes][cancel_solution] 
    
    Sleep                                                                                         3s
    
    #Step 17 - Repeat above operations on all symbols
    Insert '//' to Multiple Signals in Logics/Modules                                             Interlock               I1L2
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               Interlock               I1L2
    Insert '//' to Multiple Signals in Logics/Modules                                             Serial I/O              I1L2
    Remove '//' to Multiple Signals in Logics/Modules                                             Serial I/O              I1L2
    
    #Check EULA File Exists in the system
    Check EULA File Exists

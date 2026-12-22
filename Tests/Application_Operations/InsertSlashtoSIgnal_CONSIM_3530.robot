*** Settings ***
Resource                                                                                          Resources/Keywords/DeleteSignalGlobally.robot
Resource                                                                                          Resources/Keywords/SetWatchOnAllSignals.robot
Resource                                                                                          Resources/Keywords/CompilationLogic.robot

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
${SOLUTION_NAME}                                                                                  CONSIM_3530
${PROJECT_NAME}                                                                                   CONSIM_3530
${TARGET_ELEMENT_ID}                                                                              //*[contains(text(), 'Programming')]

*** Test Cases ***

Insert Slash to Signal

    [Tags]                                                                                        regression    application_operation    vm2    run2    tag5


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system PRO4 in Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - Add following logic/device/module symbol, Logic symbols: INIT, IL, TOGGLE. Device Symbols: TSW-1070, HZ2-KPCN, CNX-B8. Module symbols: AccuWater R116, Adaigo
    Sleep                                                                                         3s
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END
    
    
    Add Devices                                                                                   @{DEVICE_NAMES}
      
    #Step 3 - Check adding // through context menu on Digital Join in the Logic/Module/Device Symbol

    Insert '//' to Logics/Modules                                                                 HZ2-KPCN Button/LED Functions                I1L1
    Insert '//' to Logics/Modules                                                                 Interlock                                    I1L1
    Insert '//' to Logics/Modules                                                                 AccuWater R116 (cm)                          I1L1
    
    #Step 4 - Check adding // through Option Alt + F5 on Digital Join in the Logic/Module/Device Symbol

    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               HZ2-KPCN Button/LED Functions                I1L2
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               Interlock                                    I1L3
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               AccuWater R116 (cm)                          I1L3
    
    
    #Step 5 - Check adding // through context menu on Analog Join in the Logic/Module/Device Symbol
    Insert '//' to Logics/Modules                                                                 Analog Compare                                            I1L1
    Insert '//' to Logics/Modules                                                                 Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)        I1L6
    
    
    #Step 6 - Check adding // through Option Alt + F5 on Analog Join in the Logic/Module/Device Symbol
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               Analog Compare                                            I1L2
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)        O1L6
    
    
    #Step 7 - Check adding // through context menu on Serial Join in the Logic/Module/Device Symbol
    Insert '//' to Logics/Modules                                                                 Serial I/O                 I1L1
    Insert '//' to Logics/Modules                                                                 AccuWater R116 (cm)        O1L11
    
    #Step 8 - Check adding // through Option Alt + F5 on Serial Join in the Logic/Module/Device Symbol
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               Serial I/O                 O1L1
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               AccuWater R116 (cm)        O1L12
    
    #Step 9 - Check removing // through context menu on Digital Join in the Logic/Module/Device Symbol, Check removing // through Option Alt + F5 on Digital Join in 
    # the Logic/Module/Device Symbol
    Remove '//' to Logics/Modules                                                                 Interlock               I1L1
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               AccuWater R116 (cm)     I1L3
    
    #Step 10 - Check removing // through context menu on Analog Join in the Logic/Module/Device Symbol, Check removing // through Option Alt + F5 on Analog Join in 
    # the Logic/Module/Device Symbol
    Remove '//' to Logics/Modules                                                                 Analog Compare                                            I1L1
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)        O1L6
    
    
    #Step 11 - Check removing // through context menu on Serial Join in the Logic/Module/Device Symbol, Check removing // through Option Alt + F5 on Serial Join in 
    # the Logic/Module/Device Symbol
    Remove '//' to Logics/Modules                                                                 Serial I/O                 I1L1
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               AccuWater R116 (cm)        O1L12
    
    #Step 12 - Check dirty state after adding or removing //.
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}
    
    #Step 13 - Check for prompt for save when try to close after adding or removing //.
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]

    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution]

    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[save_changes][save_changes_title_text]        timeout=10s
    
    Click Element                                                                                 ${CCIDE_Locators}[save_changes][cancel_solution] 
    
    Sleep                                                                                         3s
    
    #Step 14 - Repeat above operations on all symbols
    Insert '//' to Logics/Modules                                                                 Interlock               I1L2
    Insert or Remove '//' to Logics/Modules Using Keyboard Shortcut                               Interlock               I1L2
    Insert '//' to Logics/Modules                                                                 Serial I/O              I1L2
    Remove '//' to Logics/Modules                                                                 Serial I/O              I1L2
    
    #Step 15 - Check with Routed signals (Logic-Device having same signal) on logic symbols
    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'HZ2-KPCN Button/LED Functions')]
    Double Click Element                                                                          xpath://div[contains(@id,'HZ2-KPCN Button/LED Functions')]
        
    Add Signal name to Logic                                                                      HZ2-KPCN Button/LED Functions     O1L2        XYZ
    Close Device Logic Module

    Scroll Project Explorer Container
    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'Toggle')]
    Double Click Element                                                                          xpath://div[contains(@id,'Toggle')]
    Add Signal name to Logic                                                                      Toggle     I1L1    XYZ
    Insert '//' to Logics/Modules                                                                 Toggle     I1L1

    #Step 16 - Check adding // to watched signals
    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'Toggle')]
    Double Click Element                                                                          xpath://div[contains(@id,'Toggle')]
    Add Signal name to Logic                                                                      Toggle         I1L2    ABC
    Check set watch on individual digital signal of symbol with right click menu                  name=Toggle    signal_side=I1L2
    Insert '//' to Logics/Modules                                                                 Toggle         I1L2
    
    Click On Save in ToolBar Menu
    #Step 17 - Check // to incomplete symbol and compile
    Open Context Menu                                                                             ${TARGET_ELEMENT_ID}
    Sleep                                                                                         1s 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    ...                                                                                           timeout=5s
    Sleep                                                                                         1s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                         1s
    
    Check comment out with right click menu on Project tree                                       name=AccuWater R116 (cm)
    Sleep                                                                                         1s
    Check comment out with right click menu on Project tree                                       name=Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
    Sleep                                                                                         1s
    compile the project                                                                           ${SOLUTION_NAME}

    
    #Check EULA File Exists in the system
    Check EULA File Exists

*** Settings ***
Resource                                                                                          Resources/Keywords/SetWatchOnAllSignals.robot
Resource                                                                                          Resources/Keywords/CompilationLogic.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Analog Compare 
...                                                                                               Interlock
...                                                                                               Toggle
...                                                                                               Analog Initialize

@{DEVICE_NAMES}                                                                                   TSW-1070
...                                                                                               HZ2-KPCN
...                                                                                               CLX-1DIM8

@{MODULE_NAMES}                                                                                   Animator v1.1 (cm)
...                                                                                               Adagio (ADMS) OSD Navigation v1.0 (cm)            

${CONTROL_SYSTEM}                                                                                 PRO4
${SOLUTION_NAME}                                                                                  CONSIM_3531
${PROJECT_NAME}                                                                                   CONSIM_3531

*** Test Cases ***

Disable or Enable No Driving Source

    [Tags]                                                                                        regression    right_click_support    vm2    run2    tag2


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 -Create a new solution with SIMPL project with control system PRO4 in Windows machine construct simpl plugin app

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution


    
    #Step 2 - Add following logic/device/module symbol, Logic symbols: INIT, IL, TOGGLE. Device Symbols: TSW-1070, HZ2-KPCN, CNX-B8. Module symbols: AccuWater R116, Adaigo
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END
    
    Add Module or Logic				                                                              Serial I/O
    Verify Module or Logic				                                                          Serial I/O
    #Add Logic using Double Click                                                                  Serial I/O        Serial I/O

    Add Devices                                                                                   @{DEVICE_NAMES}
      
    #Step 3 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Digital Join in the Logic/Module/Device Symbol

    Disable No Driving Source                                                                     HZ2-KPCN Button/LED Functions                I1L1    AB
    
    Scroll Project Explorer Container
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Disable No Driving Source                                                                     Interlock                                    I1L1    BC
    Disable No Driving Source                                                                     Animator v1.1 (cm)                           I1L1    AC
    compile the project without any Warnings
    
    #Step 4 -Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Digital Join in the Logic/Module/Device Symbol

    Disable No Driving Source Using Keyboard Shortcut                                             HZ2-KPCN Button/LED Functions                I1L2    ON
    Disable No Driving Source Using Keyboard Shortcut                                             Interlock                                    I1L3    OE
    Disable No Driving Source Using Keyboard Shortcut                                             Adagio (ADMS) OSD Navigation v1.0 (cm)       I1L2    NE
    compile the project without any Warnings
      
    #Step 5 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Analog Join in the Logic/Module/Device Symbol
    Disable No Driving Source                                                                     Analog Compare                                I1L1    TW
    Disable No Driving Source                                                                     Animator v1.1 (cm)                            O1L1    TO
    compile the project without any Warnings
    
    #Step 6 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Analog Join in the Logic/Module/Device Symbol
    Disable No Driving Source Using Keyboard Shortcut                                             Analog Compare                                I1L2    AY
    Disable No Driving Source Using Keyboard Shortcut                                             Adagio (ADMS) OSD Navigation v1.0 (cm)        I1L3    XY
    compile the project without any Warnings
    
    #Step 7 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Serial Join in the Logic/Module/Device Symbol
    Disable No Driving Source                                                                     Serial I/O                 I1L1     PQ
    compile the project without any Warnings
    
    #Step 8 - Check Disable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Serial Join in the Logic/Module/Device Symbol
    Disable No Driving Source Using Keyboard Shortcut                                             Serial I/O                 O1L1     XX
    compile the project without any Warnings
    
    #Step 9 - Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Digital Join in the Logic/Module/Device Symbol
    Enable No Driving Source                                                                      HZ2-KPCN Button/LED Functions                I1L1
    Enable No Driving Source                                                                      Interlock                                    I1L1
    Enable No Driving Source                                                                      Animator v1.1 (cm)                           I1L1
    compile the project with Warnings or Errors
    

    #Step 10 - Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Digital Join in the Logic/Module/Device Symbol, 
    # Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Analog Join in the Logic/Module/Device Symbol, 
    # Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Analog Join in the Logic/Module/Device Symbol
    Enable No Driving Source Using Keyboard Shortcut                                              HZ2-KPCN Button/LED Functions                I1L2
    Enable No Driving Source Using Keyboard Shortcut                                              Interlock                                    I1L3
    Enable No Driving Source Using Keyboard Shortcut                                              Adagio (ADMS) OSD Navigation v1.0 (cm)       I1L2
    compile the project with Warnings or Errors
    
    Enable No Driving Source                                                                      Analog Compare                                I1L1
    Enable No Driving Source                                                                      Animator v1.1 (cm)                            O1L1
    compile the project with Warnings or Errors

    Enable No Driving Source Using Keyboard Shortcut                                              Analog Compare                                I1L2
    Enable No Driving Source Using Keyboard Shortcut                                              Adagio (ADMS) OSD Navigation v1.0 (cm)        I1L3
    compile the project with Warnings or Errors
    
    #Step 11 - Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through context menu on Serial Join in the Logic/Module/Device Symbol
    Enable No Driving Source                                                                      Serial I/O                 I1L1
    compile the project with Warnings or Errors
    
    #Step 12 - Check Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings through Option + F2 on Serial Join in the Logic/Module/Device Symbol
    Enable No Driving Source Using Keyboard Shortcut                                              Serial I/O                 O1L1
    
    #Step 13 - Check dirty state after Disable or Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings
    ${title}=                                                                                     Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}   
    
    #Step 14 - Check for prompt for save when try to close after Disable or Enable signal Driving Source Ã¯Â¿Â½No Destination Ã¯Â¿Â½ Warnings.
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_link]
    Click Element                                                                                 ${CCIDE_Locators}[menu][file][file_hover][close_solution] 
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[save_changes][save_changes_title_text]        timeout=10s
    Click Element                                                                                 ${CCIDE_Locators}[save_changes][cancel_solution] 
    Sleep                                                                                         3s
    
    compile the project with Warnings or Errors
    
    #Step 15 - Repeat above operations on all symbols
    Disable No Driving Source                                                                     Interlock               I1L2    BB
    compile the project without any Warnings
    Enable No Driving Source                                                                      Interlock               I1L2

    #Step 16 - Check with disable warning Routed signals (Logic-Device having same signal) on logic symbols
    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'HZ2-KPCN Button/LED Functions')]
    Double Click Element                                                                          xpath://div[contains(@id,'HZ2-KPCN Button/LED Functions')]
        
    Add Signal name to Logic                                                                      HZ2-KPCN Button/LED Functions     O1L2        XYZ
    Close Device Logic Module

    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'Toggle')]
    Double Click Element                                                                          xpath://div[contains(@id,'Toggle')]
    Add Signal name to Logic                                                                      Toggle     I1L1    XYZ
    Select Signal On A Logic                                                                      Toggle     I1L1
    Open Context Menu                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving_disabled]
    ...                                                                                           timeout=5s
    
    #Step 17 - Check disable warning to watched signals
    Scroll Element Into View                                                                      locator=xpath://div[contains(@id,'Toggle')]
    Double Click Element                                                                          xpath://div[contains(@id,'Toggle')]
    Add Signal name to Logic                                                                      Toggle     I1L2    ABC
    Select Signal On A Logic                                                                      Toggle     I1L2
    Open Context Menu                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Set watch on Symbol
    Open Context Menu                                                                             ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[signals][right_click][context_menu_container]
    ...                                                                                           timeout=5s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving]
    ...                                                                                           timeout=5s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][disable_no_driving] 
    Sleep                                                                                         5s
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][speed_key_div][special_input]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=Toggle

    Wait Until Element Is Visible                                                                 ${signal_name_xpath}
    ...                                                                                           timeout=5s
    Sleep                                                                                         5s
    compile the project without any Warnings
    Close Device Logic Module
    
    #Step 18 - Check disable warning to incomplete symbol and compile
    Open Logic View
    Add Module or Logic				                                                              Analog Initialize
    Verify Module or Logic				                                                          Analog Initialize
    #Add Logic using Double Click                                                                  Analog Initialize            Analog Initialize
    Disable No Driving Source                                                                     Analog Initialize            I1L1    ZZ
    compile the project with Errors
    Enable No Driving Source                                                                      Analog Initialize            I1L1
    compile the project with Errors

    #Check EULA File Exists in the system
    Check EULA File Exists

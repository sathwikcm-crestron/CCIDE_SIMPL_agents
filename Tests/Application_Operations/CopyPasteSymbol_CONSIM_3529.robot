*** Settings ***
Resource                                                                                          Resources/Keywords/DeleteSignalGlobally.robot
Resource                                                                                          Resources/Keywords/SetWatchOnAllSignals.robot


*** Variables ***

@{LOGIC_LIST}                                                                                     Analog Initialize 
...                                                                                               Interlock
...                                                                                               Serial I/O
...                                                                                               Toggle

@{DEVICE_NAMES}                                                                                   TSW-1070
...                                                                                               HZ2-KPCN

@{DEVICE_NAMES_1}                                                                                 TSW-1070
...                                                                                               HZ2-KPCN Button/LED Functions

@{DEVICE_SLOTS}                                                                                   ${CCIDE_Locators}[devices][slot5_toggle]
...                                                                                               ${CCIDE_Locators}[devices][slot4_toggle]

@{MODULE_NAMES}                                                                                   AccuWater R116 (cm)
...                                                                                               Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)            

${CONTROL_SYSTEM}                                                                                 PRO4
${SOLUTION_NAME}                                                                                  CONSIM_3529
${PROJECT_NAME}                                                                                   CONSIM_3529

*** Test Cases ***
Copy Paste Symbol

    [Tags]                                                                                        regression    application_operation    vm1    run3    tag4


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new Simpl Solution and project, add the logics / modules to the programming node

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    Add Modules                                                                                   @{MODULE_NAMES}
    
    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END
    
    Add Devices                                                                                   @{DEVICE_NAMES} 
    Sleep    2s
    FOR                                                                                           ${device_name}        IN        @{DEVICE_SLOTS}
        ${stat}=                                                                                  Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       ${device_name}
        IF   ${stat}==True
            Click Element                                                                         ${device_name}
        END
    END
    
    Sleep                                                                                         2s
    Scroll Project Explorer Container
    ${stat}=                                                                                      Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
        
    #Step 2 - Copy paste module to the programming node by clicking on the programming node, Use Shortcut key
    Copy Logic or Module Using Keyboard Shortcut                                                  Analog Initialize
    Paste Logic or Module Using Keyboard Shortcut                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    
    ${count}=        Get count of Logic or Module or device                                       Analog Initialize
    Should Be Equal As Integers                                                                   ${count}    2

    #Step 3 - Copy paste the module to the programming node by clicking on the module, Use menu bar
    Copy Logic or Module Using Menu Bar                                                           Interlock
    Paste Logic or Module Using Menu Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${count}=        Get count of Logic or Module or device                                       Interlock
    Should Be Equal As Integers                                                                   ${count}    2
    
    #Step 4 - Copy paste the module in the folder to the programming node by clicking on the folder, Use tool bar
    Copy Logic or Module Using Tool Bar                                                           AccuWater R116 (cm)
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${count}=        Get count of Logic or Module or device                                       AccuWater R116 (cm)
    Should Be Equal As Integers                                                                   ${count}    2
    
    #Step 5 - Copy paste the module in the folder to the programming node by clicking on the folder, Use Right Click Context Menu
    Copy Logic or Module Using Right Click Context Menu                                           Toggle        
    Paste Logic or Module Using Right Click Context Menu                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        
    ${count}=        Get count of Logic or Module or device                                       Toggle
    Should Be Equal As Integers                                                                   ${count}    2
    
    #Step 6 - Copy the module using toolbar and try to paste the module multiple times using shortcut key
    Copy Logic or Module Using Tool Bar                                                           Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
    
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Paste Logic or Module Using Keyboard Shortcut                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    
    ${count}=        Get count of Logic or Module or device                                       Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
    Should Be Equal As Integers                                                                   ${count}    3
      
    #Step 7 - Copy the module using shortcut key multiple times and paste using toolbar
    Copy Logic or Module Using Keyboard Shortcut                                                  Serial I/O
    
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    
    ${count}=        Get count of Logic or Module or device                                       Serial I/O
    Should Be Equal As Integers                                                                   ${count}    3
    
    #Step 8 - Copy paste different logics / modules to the programming node or folders in the programming node
    Sleep                                                                                         1s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         1s
    SeleniumLibrary.Press Keys                                                                    ${None}        ALT+s        ENTER
    Sleep                                                                                         0.2s
    SeleniumLibrary.Press Keys                                                                    ${None}        ENTER
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    ...                                                                                           timeout=10s

    Copy Logic or Module Using Tool Bar                                                           AccuWater R116 (cm)
    Paste Logic or Module Using Tool Bar                                                          ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    ${count}=        Get count of Logic or Module or device                                       AccuWater R116 (cm)
    Should Be Equal As Integers                                                                   ${count}    3
    ${name}=    SeleniumLibrary.Get Text                                                          ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]/div
    Log                                                                                           ${name}                                                    
    Capture Page Screenshot

    #Step 9 - Copy and paste folder 5 times continuely using shortcut key Ctrl C + Ctrl V(5times) inside folder
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Copy Folder Using Keyboard Shortcut                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    
    FOR                                                                                           ${i}      IN RANGE    1    ${6}
        Sleep    3s
        Paste Logic or Module Using Keyboard Shortcut                                             ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]  
    END
    
    ${count}=        Get count of Folder                                                          ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Should Be Equal As Integers                                                                   ${count}    6
    Capture Page Screenshot

    #Step 10 - Copy and paste folder 5 times continuely using shortcut key Ctrl C + Ctrl V(5times) inside programming
    Sleep                                                                                         1s
    Click Element                                                                                 ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep                                                                                         1s
    SeleniumLibrary.Press Keys                                                                    ${None}        ALT+s        ENTER
    Sleep                                                                                         0.2s
    SeleniumLibrary.Press Keys                                                                    ${None}        ENTER
    Sleep                                                                                         1s
    Wait Until Element Is Visible                                                                 //div[contains(@id,"S-16")]
    ...                                                                                           timeout=3s
    Copy Folder Using Keyboard Shortcut                                                           //div[contains(@id,"S-16")]
    
    FOR                                                                                           ${i}      IN RANGE    1    ${6}
        Sleep    3s
        Paste Logic or Module Using Keyboard Shortcut                                             ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    END
    ${count}=        Get count of Folder                                                          ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Wait Until Element Is Visible                                                                 //div[contains(@id,"S-21")]
    ...                                                                                           timeout=3s
    Capture Page Screenshot
    Should Be Equal As Integers                                                                   ${count}    12

    #Step 11 - Copy and paste folder to different levels of folder
    Copy Folder Using Tool Bar                                                                    //div[contains(@id,"S-16")]
    
    Paste Logic or Module Using Tool Bar                                                          //div[contains(@id,"S-15.3")]                                                                         
    ${count}=        Get count of Folder                                                          ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Capture Page Screenshot
    Should Be Equal As Integers                                                                   ${count}    13

    Paste Logic or Module Using Tool Bar                                                          //div[contains(@id,"S-15.6")]                                                                         
    ${count}=        Get count of Folder                                                          ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Capture Page Screenshot
    Should Be Equal As Integers                                                                   ${count}    14

    # #Step 12 - Copy a parent folder which has 3 levels of folder as child, paste it to another folder
    Copy Folder Using Tool Bar                                                                    //div[contains(@id,"S-15")]
    Paste Logic or Module Using Tool Bar                                                          //div[contains(@id,"S-16")]                                                                         
    ${count}=        Get count of Folder                                                          ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name]
    Capture Page Screenshot
    Should Be Equal As Integers                                                                   ${count}    21

    #Check EULA File Exists in the system
    Check EULA File Exists

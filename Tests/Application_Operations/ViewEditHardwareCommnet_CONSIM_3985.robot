*** Settings ***
Resource                                                                                          Resources/Keywords/CompilationLogic.robot



*** Variables ***

@{DEVICE_LIST}                                                                                    TSW-1070
...                                                                                               HZ2-KPCN

@{DEVICE_NAMES_1}                                                                                 TSW-1070
...                                                                                               HZ2-KPCN Button/LED Functions

@{DEVICE_SLOTS}                                                                                   ${CCIDE_Locators}[devices][slot5_toggle]
...                                                                                               ${CCIDE_Locators}[devices][slot4_toggle]

@{LOGIC_LIST}                                                                                     Serial Send
...                                                                                               Analog Initialize
...                                                                                               Interlock


@{MODULE_LIST}                                                                                    AccuWater R116 (cm)
...                                                                                               12-button Numeric Keypad v1.1 (cm)
...                                                                                               Animator v1.1 (cm)

${LOWER_CASE}                                                                                     lowercase
${UPPER_CASE}                                                                                     UPPERCASE
${NUMBERS}                                                                                        12345

${CONTROL_SYSTEM}                                                                                 PRO4
${SOLUTION_NAME}                                                                                  CONSIM_3985
${PROJECT_NAME}                                                                                   CONSIM_3985

*** Test Cases ***
View or Edit Hardware Commnets

    [Tags]                                                                                        regression    application_operation    vm1    run3    tag3


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a solution with the Simpl project and add few devices, logic and modules

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME}
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution
    
    sleep                                                                                         5s
    
    #FOR    ${logic_name}    IN    @{LOGIC_LIST}
    Add Logic using Drag and Drop On Target                                                       @{LOGIC_LIST}    target_xpath=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    #END
    
    Add Modules on Target                                                                         @{MODULE_LIST}    target_xpath=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    Add Devices                                                                                   @{DEVICE_LIST}
    Sleep                                                                                         2s
    FOR                                                                                           ${device_name}        IN        @{DEVICE_SLOTS}
        ${stat}=                                                                                  Run Keyword And Return Status
        ...                                                                                       Element Should Be Visible
        ...                                                                                       ${device_name}
        IF   ${stat}==True
            Click Element                                                                         ${device_name}
        END
    END
    
    #Step 2 - Click on the device in the project tree and try to edit comment using Tab key, Shortcut key and Right Click menu
    Add Comments to Device or Logic or Module using Shortcut key                                  TSW-1070        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Tab Key                                       TSW-1070        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Context menu                                  TSW-1070         I1L1        ${NUMBERS}
    
    #Step 3 - Click on the logic in the project tree and try to edit comment using Tab key, Shortcut key and Right Click menu
    ${stat}=                                                                                     Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Scroll Project Explorer Container
    
    Add Comments to Device or Logic or Module using Shortcut key                                  Serial Send        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Tab Key                                       Serial Send        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Context menu                                  Serial Send         I1L1        ${NUMBERS}
           
    #Step 4 - Click on the module in the project tree and try to edit comment using Tab key, Shortcut key and Right Click menu
    Add Comments to Device or Logic or Module using Shortcut key                                  AccuWater R116 (cm)        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Tab Key                                       AccuWater R116 (cm)        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Context menu                                  AccuWater R116 (cm)         I1L1        ${NUMBERS}
    
    
    #Step 5 - Click on the device in the symbol editor and try to edit comment using Tab key, Shortcut key and Right Click menu
    Add Comments to Device or Logic or Module using Shortcut key                                  TSW-1070        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Tab Key                                       TSW-1070        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Context menu                                  TSW-1070         I1L1        ${NUMBERS}
        
    #Step 6 - Click on the logic in the symbol editor and try to edit comment using Tab key, Shortcut key and Right Click menu
    ${stat}=                                                                                     Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    Add Comments to Device or Logic or Module using Shortcut key                                  Analog Initialize        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Tab Key                                       Analog Initialize        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Context menu                                  Analog Initialize         I1L1        ${NUMBERS}
    
    #Step 7 - Click on the module in the symbol editor and try to edit comment using Tab key, Shortcut key and Right Click menu
    Add Comments to Device or Logic or Module using Shortcut key                                  12-button Numeric Keypad v1.1 (cm)        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Tab Key                                       12-button Numeric Keypad v1.1 (cm)        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Context menu                                  12-button Numeric Keypad v1.1 (cm)         I1L1        ${NUMBERS}
    
    #Step 8 - Shift between different devices, logics, modules and use the Ctrl + R to shift to the comments section to edit the comment
    Add Comments to Device or Logic or Module using Shortcut key                                  HZ2-KPCN        ${UPPER_CASE}
    
    #Step 9 - Shift between different devices, logics, modules and use the Tab Key to shift to the comments section to edit the comment
    ${stat}=                                                                                     Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible
    ...                                                                                          ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                            ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    Add Comments to Device or Logic or Module using Tab Key                                       Interlock        ${LOWER_CASE}        
    sleep                                                                                         3s
    Close Device Logic Module
    #Step 10 - Shift between different devices, logics, modules and use the Right Click Menu to shift to the comments section to edit the comment
    Add Comments to Device or Logic or Module using Context menu                                  Animator v1.1 (cm)         I1L1        ${NUMBERS}
    
    #Check EULA File Exists in the system
    Check EULA File Exists

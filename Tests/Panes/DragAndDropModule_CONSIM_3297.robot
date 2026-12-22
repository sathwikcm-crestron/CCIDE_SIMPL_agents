*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot




*** Variables ***
@{logicLists}                                                                                Analog Buffer    Memory Interlock    Analog Initialize
@{moduleLists}                                                                               Analog Buffer    Memory Interlock    Analog Initialize    
@{deviceLists}                                                                               TSW-1070    TSW-1070    TSW-1070    
@{controls}                                                                                  button    slider    toggle    textinput    signalgauge    widgetlist   
    
@{MODULE_ALL_CATEGORY}                                                                       12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                          12-Button Keypad GUI Interface (AMS) Host (RSD) v1.2 (cm)
...                                                                                          12-Button Keypad GUI Interface Client (RSD) v1.0 (cm)
...                                                                                          12-Button Keypad GUI Interface Host (RSD) v1.0 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)

@{MODULE_NAMES}                                                                              12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)
...                                                                                          1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                                          50 Button Sequencer v2 (cm)
...                                                                                          AAS Hardware Interface For Four Zones v1.3 (cm)

${CONTROL_SYSTEM}                                                                            CP3
${SOLUTION_NAME}                                                                             CONSIM_3297
${PROJECT_NAME}                                                                              CONSIM_3297

*** Keywords ***
Drag and Drop from one Folder to Another Folder
    [Arguments]                                                                              ${src_path}    ${dst_path}     ${result}  
    ${src_content}=                                                                          SeleniumLibrary.Get Text
    ...                                                                                      locator=${src_path}
    Log                                                                                      ${src_content}        console=yes
    
    ${js}                                                                                    Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript                                                                       ${js}; return DragNDrop("${src_path}", "${dst_path}");
    
    Sleep                                                                                    5s
    ${dst_content}=                                                                          SeleniumLibrary.Get Text
    ...                                                                                      locator=${dst_path}
    Log                                                                                      ${dst_content}        console=yes


*** Test Cases ***
Drag And Drop Module 

    [Tags]                                                                                   regression    panes    vm1    run3    tag2


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with CP3 when Construct is installed with ALL Users mode

    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    3s

    Use Alt+S key combination from keyboard after programming node selection
    Sleep                                                                                    3s

    SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_icon]        
    ...                                                                                      ALT+s        ENTER
    Sleep                                                                                    0.2s
    SeleniumLibrary.Press Keys                                                               ${None}   ENTER
    Sleep                                                                                    1s
    
    #Step 2 - Drag and drop any 5 modules from all modules to programming tree one by one.

    Sleep                                                                                    3s
    Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Add Modules                                                                              @{MODULE_ALL_CATEGORY}
    
    #Step 3 - Drag and drop any 5 modules from different categories modules to programming tree one by one.

    Click Element                                                                            //div[contains(@id,'S-1 :')]//div
    Add Modules                                                                              @{MODULE_NAMES}

    Sleep                                                                                   5s
    Click Element                                                                           xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                                     xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    ...                                                                                     timeout=5s
    Click Element                                                                           ${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                   4s
    #Step 4 - Check dragging and dropping modules at first position of programming tree
    
    Sleep                                                                                   5s
    Click Element                                                                           xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                                     xpath:${CCIDE_Locators}[menu][view][menu_horizontal]
    ...                                                                                     timeout=5s
    Click Element                                                                           xpath:${CCIDE_Locators}[menu][view][menu_horizontal]
    Sleep                                                                                   4s
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-5')]/div
    ...                                                                                     //div[contains(@id,'S-2')]/div
    ...                                                                                     S-2 : 12-Button Keypad GUI Interface Host (RSD) v1.0 (cm)
    
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    Sleep                                                                                   5s
    #Step 5 - Check dragging and dropping modules at last position of programming tree
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-3')]//div
    ...                                                                                     //div[contains(@id,'S-6')]//div
    ...                                                                                     S-6 : 12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
    
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    Sleep                                                                                   5s
    #Step 6 - Check dragging and dropping modules inside folder first position
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-1.4')]//div
    ...                                                                                     //div[contains(@id,'S-1.2')]//div
    ...                                                                                     S-1.2 : 1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
    
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    Sleep                                                                                   5s
    #Step 7 - Check dragging and dropping modules in between position

    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-1.5')]//div
    ...                                                                                     //div[contains(@id,'S-1.3')]//div
    ...                                                                                     S-1.3 : 50 Button Sequencer v2 (cm)
    
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    Sleep                                                                                   5s
    #Step 8 - Check dragging and dropping modules inside folder last position
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-1.2')]//div
    ...                                                                                     //div[contains(@id,'S-1.6')]//div
    ...                                                                                     S-1.6 : 1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
    
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    Sleep                                                                                   5s
    #Step 9 - Check dragging and dropping modules in nested folders

    SeleniumLibrary.Press Keys                                                              //div[contains(@id,'S-1.1 :')]//div        ALT+s        ENTER
    Sleep                                                                                   0.2s
    SeleniumLibrary.Press Keys                                                              ${None}   ENTER
    Sleep                                                                                   1s
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-1.2')]//div
    ...                                                                                     //div[contains(@id,'S-1.1.1')]//div
    ...                                                                                     S-1.1.2 : 1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
   
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    Sleep                                                                                   5s
    #Step 10 - Check dragging and dropping modules from one node to first position of programming tree
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-5')]//div
    ...                                                                                     //div[contains(@id,'S-2')]//div
    ...                                                                                     S-1.1.2 : 1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
   
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    #Step 11 - Check dragging and dropping modules from one node to last position of programming tree
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-3')]//div
    ...                                                                                     //div[contains(@id,'S-6')]//div
    ...                                                                                     S-6 : AAS Hardware Interface For Four Zones v1.3 (cm)
   
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    #Step 12 - Check dragging and dropping modules from one folder to another folder at first position
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-3')]//div
    ...                                                                                     //div[contains(@id,'S-1.2')]//div
    ...                                                                                     S-1.2 : 12-button Numeric Keypad v1.1 (cm)
   
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    #Step 13 - Check dragging and dropping modules from one folder to another folder in between position
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-1.3')]//div
    ...                                                                                     //div[contains(@id,'S-3')]//div
    ...                                                                                     S-3 : 50 Button Sequencer v2 (cm)
   
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    # #Step 14 - Check dragging and dropping modules from one folder to another folder last position
    
    Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-2')]//div
    ...                                                                                     //div[contains(@id,'S-5')]//div
    ...                                                                                     S-5 : 1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
   
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

    # #Step 15 - Check dragging and dropping modules in nested folders
    
   Drag and Drop from one Folder to Another Folder                                         //div[contains(@id,'S-1.3')]//div
    ...                                                                                     //div[contains(@id,'S-2')]//div
    ...                                                                                     S-2 : 12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
   
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
   
    #Step 14 - Repeat above mentioned scenarios when construct is installed with single user mode
    Click Element                                                                           ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    Sleep                                                                                   5s

    #Check EULA File Exists in the system
    Check EULA File Exists

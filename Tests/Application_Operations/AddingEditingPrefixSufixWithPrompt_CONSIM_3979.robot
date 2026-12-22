*** Settings ***
Resource                                                                                          Resources/Keywords/DeleteSignalGlobally.robot
#Library                                                                                           Browser


*** Variables ***

@{LOGIC_LIST}                                                                                     Interlock 
...                                                                                               Serial I/O
...                                                                                               Analog Ramp

&{SIGNAL_TYPE_1}                                                                                 name=Interlock                 signal_side=I1L1     signal_name=d1_test1     signal_type=Digital
&{SIGNAL_TYPE_2}                                                                                 name=Serial I/O                signal_side=I1L1     signal_name=d1_test1     signal_type=Serial
&{SIGNAL_TYPE_3}                                                                                 name=Analog Ramp               signal_side=I1L1     signal_name=d1_test1     signal_type=Digital
&{SIGNAL_TYPE_4}                                                                                 name=Animator v1.1 (cm)        signal_side=I1L1     signal_name=d1_test1     signal_type=Digital
&{SIGNAL_TYPE_5}                                                                                 name=Adagio                    signal_side=I1L2     signal_name=d1_test1     signal_type=Digital

@{SIGNAL_INPUT_LIST}                                                                             &{SIGNAL_TYPE_1}
...                                                                                              &{SIGNAL_TYPE_2}
...                                                                                              &{SIGNAL_TYPE_3}
...                                                                                              &{SIGNAL_TYPE_4}
...                                                                                              &{SIGNAL_TYPE_5}

&{SIGNAL_TYPE_11}                                                                                name=Interlock                 signal_side=I1L2     signal_name=d1_test2     signal_type=Digital
&{SIGNAL_TYPE_12}                                                                                name=Serial I/O                signal_side=I1L2     signal_name=d1_test2     signal_type=Serial
&{SIGNAL_TYPE_13}                                                                                name=Analog Ramp               signal_side=I1L2     signal_name=d1_test2     signal_type=Digital
&{SIGNAL_TYPE_14}                                                                                name=Animator v1.1 (cm)        signal_side=I1L2     signal_name=d1_test2     signal_type=Digital
&{SIGNAL_TYPE_15}                                                                                name=Adagio                    signal_side=I1L3     signal_name=d1_test2     signal_type=Digital

@{SIGNAL_INPUT_LIST_1}                                                                           &{SIGNAL_TYPE_11}
...                                                                                              &{SIGNAL_TYPE_12}
...                                                                                              &{SIGNAL_TYPE_13}
...                                                                                              &{SIGNAL_TYPE_14}
...                                                                                              &{SIGNAL_TYPE_15}

@{MODULE_NAMES}                                                                                   Animator v1.1 (cm)
...                                                                                               Adagio (ADMS) OSD Navigation v1.0 (cm)            


&{DEVICE_INPUT_SIGNAL_1}                                                                         signal_type=Digital    signal_side=I1L1    signal_name=d1_test1
&{DEVICE_INPUT_SIGNAL_2}                                                                         signal_type=Analog     signal_side=I2L1    signal_name=a1_test1
&{DEVICE_INPUT_SIGNAL_3}                                                                         signal_type=Serial     signal_side=I3L1    signal_name=s1_test1

@{DEVICE_INPUT_LIST}                                                                              &{DEVICE_INPUT_SIGNAL_1}
...                                                                                               &{DEVICE_INPUT_SIGNAL_2}
...                                                                                               &{DEVICE_INPUT_SIGNAL_3}


${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3979
${PROJECT_NAME}                                                                                   CONSIM_3979

*** Test Cases ***

Adding or Editing Prefix or Sufix with Prompt

    [Tags]              regression    application_operation    vm1    run2    tag5


    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Launch the CCIDE application, Add SIMPL Program

    Custom Create SIMPLE Solution                                                                 sol_name=${SOLUTION_NAME}
    ...                                                                                           proj_name=${PROJECT_NAME} 
    ...                                                                                           content_type=${CONTROL_SYSTEM}
    ...                                                                                           programming_type=Audio_Distribution

    
    #Step 2 - Add a Device, Logic, Module that has one or multiple signals.
    Add Device                                                                                    TSW-1070        1

    #FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                  @{LOGIC_LIST}
    #END

    Add Modules                                                                                   @{MODULE_NAMES}

    #Step 3 - Name the signals on Digital/Analog/Serail values and the Device, Logic, Module Paramenters
    FOR                                                                                           ${logic_name}        IN        @{LOGIC_LIST}
        
        ${logic_name_xpath}                                                                       Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${logic_name}

        Scroll Element Into View                                                                  locator=xpath:${logic_name_xpath}
        Sleep    5s
        Double Click Element                                                                      locator=xpath:${logic_name_xpath}
        Sleep    5s
        Click Element                                                                             locator=xpath:${logic_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                            xpath:${logic_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                                            xpath:${logic_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                  Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                 dom:${CCIDE_ShadowRoot}[close]
    END

    FOR                                                                                           ${module_name}        IN        @{MODULE_NAMES}
        
        ${mod_name_xpath}                                                                         Custom Dynamically Change the XPath
        ...                                                                                       ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                       replacing_value={name}
        ...                                                                                       new_value=${module_name}

        Scroll Element Into View                                                                  locator=xpath:${mod_name_xpath}
        Sleep    5s
        Double Click Element                                                                      locator=xpath:${mod_name_xpath}
        Sleep    5s
        Click Element                                                                             locator=xpath:${mod_name_xpath}
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                            xpath:${mod_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                                            xpath:${mod_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        ${element_present}=        Run Keyword And Return Status                                  Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
        Run Keyword If    ${element_present}        Click Element                                 dom:${CCIDE_ShadowRoot}[close]
    END
    
    Scroll Element Into View                                                                      locator=xpath:${CCIDE_Locators}[devices][tsw1070device]
    Sleep    5s
    Double Click Element                                                                          locator=xpath:${CCIDE_Locators}[devices][tsw1070device]
    Sleep    5s
    Click Element                                                                                 locator=xpath:${CCIDE_Locators}[devices][tsw1070device]
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[devices][tsw1070device]    COMMAND+SHIFT+B     ENTER
    ELSE
        SeleniumLibrary.Press Keys                                                                                xpath:${CCIDE_Locators}[devices][tsw1070device]    CTRL+SHIFT+B        ENTER
    END
    Sleep    5s
        
    ${element_present}=        Run Keyword And Return Status                                      Page Should Contain Element        dom:${CCIDE_ShadowRoot}[close]
    Run Keyword If    ${element_present}        Click Element                                     dom:${CCIDE_ShadowRoot}[close]
    

    
    #Step 4 - Select a signal and press the shortcut key to open the Prefix and Suffix popup prompt. Windows Alt-Shift-6, MacOS: OPTION-SHIFT-6
    
    Scroll Element Into View                                                                      locator=xpath:${CCIDE_Locators}[logics][interlock]
    Sleep    5s
    Double Click Element                                                                          locator=xpath:${CCIDE_Locators}[logics][interlock]
    Sleep    5s
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=Interlock
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I1L2
        
    Sleep                                                                                         3s      
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s
    #Press Keys                                                                                    ${None}        ALT+SHIFT+6
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Click Edit Menu Item                                                                          ${CCIDE_Locators}[menu][Edit][add_prefix]
    Sleep                                                                                         3s      
    
    #Step 5 - Ensure the popup contains the title "Enter a New signal Prefix" a text field to enter values, and options for OK and Cancel buttons.
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][prefix_dialog][prefix_title]
    ...                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    ...                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][cancel_button]
    ...                                                                                           timeout=10s
    
    #Step 6 - Open the Prefix prompt, add values, and check that the values get updated in the signal values.
    
    Input Text                                                                                    xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=pre_
    Sleep                                                                                         3s    
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Contain                                                                                ${text}    pre_
    
    #Step 7 - Check the solution becomes dirty on adding the prefix values and on OK.
     ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}
    
    #Step 8 - Open the Prefix prompt by keyboard shortcut and Applcation Edit menu, the existing text should be highlighted. When the user enters new text, 
    # the existing text should be replaced with the new text.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Click Edit Menu Item                                                                          ${CCIDE_Locators}[menu][Edit][add_prefix]
    Sleep                                                                                                     2s
    Sleep                                                                                         3s    

    Input Text                                                                                    xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=newpre_
    Sleep                                                                                         3s    
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Contain                                                                                ${text}    newpre_
    
    #Step 9 - Multi-Select signals and press the shortcut key to open the Prefix popup prompt.(Windows: ALT-SHIFT-6, MacOS: OPTION-SHIFT-6) - add values, 
    # and check that the values get updated in all the signal values and dirty flag should be observed.
    ${signal_xpath_1}                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I1L3

    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I1L2
       
    Sleep                                                                                         3s      
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Click Edit Menu Item                                                                          ${CCIDE_Locators}[menu][Edit][add_prefix]
    Sleep                                                                                                     2s
    Sleep                                                                                         3s    

    Input Text                                                                                    xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=multipre_
    Sleep                                                                                         3s    
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Sleep                                                                                         3s    
    
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Contain                                                                                ${text}    multipre_
    
    Click Element                                                                                 ${signal_xpath_1}
    Sleep                                                                                         3s
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Contain                                                                                ${text}    multipre_

    #Step 10 - Open the Prefix prompt, add values, and check the cancel option.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Click Edit Menu Item                                                                          ${CCIDE_Locators}[menu][Edit][add_prefix]
    Sleep                                                                                         3s    
    Input Text                                                                                    xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=cancel
    Sleep                                                                                         3s    
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][cancel_button]
    Sleep                                                                                         3s    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END
   
    #Step 11 - Select a signal and press the shortcut key to open the Suffix popup prompt. MacOS: OPTION-6
    Scroll Element Into View                                                                      locator=xpath:${CCIDE_Locators}[devices][tsw1070device]
    Sleep    5s
    Double Click Element                                                                          locator=xpath:${CCIDE_Locators}[devices][tsw1070device]
    Sleep    5s
    
    ${signal_name_xpath}                                                                          Custom Dynamically Change the XPath
    ...                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                           replacing_value={device_name}
    ...                                                                                           new_value=TSW-1070
        
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I1L1
        
    Sleep                                                                                         3s      
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s
    #Press Keys                                                                                    ${signal_xpath}        ALT+6
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Click Edit Menu Item                                                                          ${CCIDE_Locators}[menu][Edit][add_suffix]
    Sleep                                                                                         3s      
    
    #Step 12 - Ensure the popup contains the title "Enter a New signal Suffix" a text field to enter values, and options for OK and Cancel buttons.
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][suffix_dialog][suffix_title]
    ...                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    ...                                                                                           timeout=10s
    Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][cancel_button]
    ...                                                                                           timeout=10s
    
    #Step 13 - Open the Suffix prompt, add values, and check that the values get updated in the signal values.
    Input Text                                                                                    xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=_suf
    Sleep                                                                                         3s    
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Contain                                                                                ${text}    _suf
    
    #Step 14 - Check the solution becomes dirty on adding the Suffix values and on OK.
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}

    #Step 15 - Open the Suffix prompt by keyboard shortcut and Applcation Edit menu, the existing text should be highlighted. When the user enters new text, 
    # the existing text should be replaced with the new text.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Click Edit Menu Item                                                                          ${CCIDE_Locators}[menu][Edit][add_suffix]
    Sleep                                                                                         3s    
    
    Input Text                                                                                    xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=_newsuf
    Sleep                                                                                         3s    
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Sleep                                                                                         3s    
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Contain                                                                                ${text}    _newsuf
    
    #Step 16 - Multi-Select signals and press the shortcut key to open the Suffix popup prompt.(Windows: ALT-6, MacOS: OPTION-6) - add values, and check that the 
    # values get updated in all the signal values and dirty flag should be observed.
    ${signal_xpath_1}                                                                             Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I1L7
    
    ${signal_xpath}                                                                               Custom Dynamically Change the XPath
    ...                                                                                           ${signal_name_xpath}
    ...                                                                                           replacing_value={signal_side}
    ...                                                                                           new_value=I1L6
    
    Sleep                                                                                         3s      
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s
    SeleniumLibrary.Press Keys                                                                    ${None}                     SHIFT+ARROW_DOWN
    ${count}=                                                                                     Get Element Count           ${CCIDE_Locators}[signals][signal_selcted]
    ${status}                                                                                     Evaluate                    ${count}>1
    IF                                                                                            ${status}==False
       Log Screenshot and Fail                                                                    message=Not selecting multiple signals. 
    END 
    
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Click Edit Menu Item                                                                          ${CCIDE_Locators}[menu][Edit][add_suffix]
    Sleep                                                                                                     2s
    Sleep                                                                                         3s    

    Input Text                                                                                    xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=multisuf_
    Sleep                                                                                         3s    
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][ok_button]
    Sleep                                                                                         3s    
    
    Click Element                                                                                 ${signal_xpath}
    Sleep                                                                                         3s
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Contain                                                                                ${text}    multisuf_
    
    Click Element                                                                                 ${signal_xpath_1}
    Sleep                                                                                         3s
    ${text}=    SeleniumLibrary.Get Text                                                          ${signal_xpath}
    Sleep                                                                                         5s
    Should Contain                                                                                ${text}    multisuf_

    #Step 17 - Open the Suffix prompt, add values, and check the cancel option.
    Wait Until Element Is Visible                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]     
    ...                                                                                           timeout=10s
    Sleep                                                                                         3s
    Click Element                                                                                 ${CCIDE_Locators}[menu][Edit][edit_link]
    Sleep                                                                                         2s
    Click Edit Menu Item                                                                          ${CCIDE_Locators}[menu][Edit][add_suffix]
    Sleep                                                                                         3s    
    Input Text                                                                                    xpath:${CCIDE_Locators}[signals][right_click][rename_container][input]    text=cancel
    Sleep                                                                                         3s    
    Click Element                                                                                 xpath:${CCIDE_Locators}[signals][right_click][rename_container][cancel_button]
    Sleep                                                                                         3s    
    ${status}=                                                                                    Run Keyword And Return Status
    ...                                                                                           Element Should Be Visible
    ...                                                                                           dom:${CCIDE_ShadowRoot}[close]
    IF                                                                                            ${status}==True
        Close Device Logic Module
    END

    #Check EULA File Exists in the system
    Check EULA File Exists


*** Keywords ***
Click Edit Menu Item
    [Arguments]    ${item_locator}
    # On slower VMs the Edit dropdown can fail to open on the first click.
    FOR    ${attempt}    IN RANGE    1    4
        ${visible}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    ${item_locator}    timeout=5s
        IF    ${visible}
            Click Element    ${item_locator}
            RETURN
        END
        Log    Attempt ${attempt}: Edit menu not open, clicking Edit again.    console=yes
        Click Element    ${CCIDE_Locators}[menu][Edit][edit_link]
        Sleep    2s
    END
    Log Screenshot and Fail    message=Edit menu item '${item_locator}' did not appear.

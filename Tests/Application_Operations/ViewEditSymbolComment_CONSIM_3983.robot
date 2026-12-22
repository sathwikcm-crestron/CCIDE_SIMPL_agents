*** Settings ***
Resource                                                                                            Resources/Keywords/CommentOutSymbol.robot



*** Variables ***

@{LOGIC_LIST}                                                                                       Analog Initialize
...                                                                                                 Serial I/O
...                                                                                                 Equipment Crosspoint Routing.
...                                                                                                 Equipment/Control Crosspoint Connect.
...                                                                                                 Make String Permanent
...                                                                                                 Intersystem Communications
...                                                                                                 Analog Buffer
...                                                                                                 Analog Equate


@{MODULE_LIST}                                                                                      Aprilaire Thermostat Emulator (cm)
...                                                                                                 ASPEN SPN812 - SPN1612 - SPN2412 Output Selector (cm)
...                                                                                                 Barco IQ (Basic) Projector (cm)


${CONTROL_SYSTEM}                                                                                   MC4
${SOLUTION_NAME}                                                                                    CONSIM_3983
${PROJECT_NAME}                                                                                     CONSIM_3983

${LOWER_CASE}                                                                                       lowercase
${UPPER_CASE}                                                                                       UPPERCASE
${SPECIAL_CHARS}                                                                                    @#!$&&
${LONGER_TEXT}                                                                                      ThisLongTextisVeryBigToCheckTheCommment
${SHORT_TEXT}                                                                                       srt
${NUMBERS}                                                                                          12345


*** Test Cases ***

View Edit Symbol Commnet

    [Tags]                                                                                          regression    application_operation    vm2    run3    known_failure_2026_09_25    tag4
    [Teardown]                                                                                      Close All Browsers

    # Step -1 Create a solution with the Simpl project and add the following logics: INIT, Fusion Room, STRINGIO, Equipment Crosspoint Routing, 
    # Equipment/Control Crosspoint Connect, MSP, Intersystem Communications, Analog Buffer. Add following Modules: Aprilaire Thermostat Emulator (cm), 
    # ASPEN SPN812 - SPN1612 - SPN2412 Output Selector (cm), Barco IQ (Basic) Projector (cm)
    
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                   sol_name=${SOLUTION_NAME}
    ...                                                                                             proj_name=${PROJECT_NAME}
    ...                                                                                             content_type=${CONTROL_SYSTEM}
    ...                                                                                             programming_type=Audio_Distribution
    
    #FOR    ${logic_name}    IN    @{LOGIC_LIST}
    Add Logic using Double Click                                                                    @{LOGIC_LIST}
    #END
    
    Add Modules                                                                                     @{MODULE_LIST}

    Add Device                                                                                      Fusion Room        1

    # Step -2 Click on the INIT logic from Symbol Editor and properties are shown in the property grid Use Tab Key to shift focus to comment section and add comments
    # Click on the INIT logic in the Symbol Editor and click on Ctrl + R to shift the focus to the comment section and edit the existing text. Right Click on the INIT 
    # logic in the Symbol Editor and click on "Edit Comment" from the menu and focus should shift to the comment section and existing text should be selected 
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    Scroll Project Explorer Container
    ${stat}=                                                                                        Run Keyword And Return Status
    ...                                                                                             Element Should Be Visible
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                               ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    Add Comments to Device or Logic or Module using Tab Key                                         Analog Initialize        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Analog Initialize        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Context menu                                    Analog Initialize         I1L1        ${SPECIAL_CHARS}
    
    # Step -3 Click on the Fusion Room logic from Symbol Editor and properties are shown in the property grid Use Tab Key to shift focus to comment section and add comments
    # Click on the Fusion Room logic in the Symbol Editor and click on Ctrl + R to shift the focus to the comment section and edit the existing text. Right Click on the 
    # Fusion Room logic in the Symbol Editor and click on "Edit Comment" from the menu and focus should shift to the comment section and existing text should be selected
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    
    Add Comments to Device or Logic or Module using Tab Key                                         Fusion Room        ${LONGER_TEXT}       
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Fusion Room        ${SHORT_TEXT}
    
    #Add Comments to Device or Logic or Module using Context menu                                    Fusion Room         I1L1       ${NUMBERS}
    
    ${fusion_xpath}=                                                                                Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
    ...                                                                                             replacing_value={name}
    ...                                                                                             new_value=Fusion Room
    Wait Until Element Is Visible                                                                   ${fusion_xpath}    timeout=10s
    Click Element                                                                                   ${fusion_xpath}
    Sleep                                                                                           3s
    ${stat}=                                                                                        Run Keyword And Return Status
    ...                                                                                             Element Should Be Visible
    ...                                                                                             ${CCIDE_Locators}[properties][comment]
    IF   ${stat}==False
        Double Click Element                                                                        ${fusion_xpath}
    END
    Sleep                                                                                           3s
    Click Element                                                                                   ${fusion_xpath}
    Sleep                                                                                           3s
    Open Context Menu                                                                               ${fusion_xpath}
    Sleep                                                                                           3s
    Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[signals][right_click][context_menu_container]     
    ...                                                                                             timeout=10s
    Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    ...                                                                                             timeout=5s
    Wait Until Element Is Enabled                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    ...                                                                                             timeout=5s
    Sleep                                                                                           3s
    Click Element                                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment] 
    Sleep                                                                                           5s
    
    Element Should be visible                                                                       xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                      xpath:${CCIDE_Locators}[properties][comment]    text=${NUMBERS}
    SeleniumLibrary.Press Keys                                                                                      xpath:${CCIDE_Locators}[properties][comment]    ENTER
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=${NUMBERS}

    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
    
    # Step -4 Click on the STRINGIO logic from Symbol Editor and properties are shown in the property grid Use Tab Key to shift focus to comment section and add comments 
    # Click on the STRINGIO logic in the Symbol Editor and click on Ctrl + R to shift the focus to the comment section and edit the existing text. Right Click on the 
    # STRINGIO logic in the Symbol Editor and click on "Edit Comment" from the menu and focus should shift to the comment section and existing text should be selected 
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    ${stat}=                                                                                        Run Keyword And Return Status
    ...                                                                                             Element Should Be Visible
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                               ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    Add Comments to Device or Logic or Module using Tab Key                                         Serial I/O        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Serial I/O        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Context menu                                    Serial I/O         I1L1        ${SPECIAL_CHARS}
    
    # Step -5 Click on the Equipment Crosspoint Routing logic from Symbol Editor and properties are shown in the property grid, Use Tab Key to shift focus to comment 
    # section and add comments. Click on the Equipment Crosspoint Routing logic in the Symbol Editor and click on Ctrl + R to shift the focus to the comment section and 
    # edit the existing text. Right Click on the Equipment Crosspoint Routing logic in the Symbol Editor and click on "Edit Comment" from the menu and focus should shift 
    # to the comment section and existing text should be selected
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    Add Comments to Device or Logic or Module using Tab Key                                         Equipment Crosspoint Routing.        ${LONGER_TEXT}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Equipment Crosspoint Routing.        ${SHORT_TEXT}
    
    Add Comments to Device or Logic or Module using Context menu                                    Equipment Crosspoint Routing.         I1L1        ${NUMBERS}
    
    # Step -6 Click on the Equipment/Control Crosspoint Connect logic from Symbol Editor and properties are shown in the property grid, Use Tab Key to shift focus to 
    # comment section and add comments. Click on the Equipment/Control Crosspoint Connect logic in the Symbol Editor and click on Ctrl + R to shift the focus to the 
    # comment section and edit the existing text. Right Click on the Equipment/Control Crosspoint Connect logic in the Symbol Editor and click on "Edit Comment" from the 
    # menu and focus should shift to the comment section and existing text should be selected
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers 
    Add Comments to Device or Logic or Module using Tab Key                                         Equipment/Control Crosspoint Connect.        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Equipment/Control Crosspoint Connect.        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Context menu                                    Equipment/Control Crosspoint Connect.         I1L1        ${SPECIAL_CHARS}
    
    
    # Step -7 Click on the MSP logic from Symbol Editor and properties are shown in the property grid, Use Tab Key to shift focus to comment section and add comments
    # Click on the MSP logic in the Symbol Editor and click on Ctrl + R to shift the focus to the comment section and edit the existing text. Right Click on the MSP logic 
    # in the Symbol Editor and click on "Edit Comment" from the menu and focus should shift to the comment section and existing text should be selected 
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    Add Comments to Device or Logic or Module using Tab Key                                         Make String Permanent        ${LONGER_TEXT}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Make String Permanent        ${SHORT_TEXT}
    
    Add Comments to Device or Logic or Module using Context menu                                    Make String Permanent         I1L1        ${NUMBERS}

    # Step -8 Click on the Intersystem Communications logic from Symbol Editor and properties are shown in the property grid, Use Tab Key to shift focus to comment 
    # section and add comments. Click on the Intersystem Communications logic in the Symbol Editor and click on Ctrl + R to shift the focus to the comment section and 
    # edit the existing text. Right Click on the Intersystem Communications logic in the Symbol Editor and click on "Edit Comment" from the menu and focus should shift to 
    # the comment section and existing text should be selected 
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    Add Comments to Device or Logic or Module using Tab Key                                         Intersystem Communications        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Intersystem Communications        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Context menu                                    Intersystem Communications         I1L1        ${SPECIAL_CHARS}
    
    # Step -9 Click on the Analog Buffer logic from Symbol Editor and properties are shown in the property grid, Use Tab Key to shift focus to comment section and add 
    # comments. Click on the Analog Buffer logic in the Symbol Editor and click on Ctrl + R to shift the focus to the comment section and edit the existing text. 
    # Right Click on the Analog Buffer logic in the Symbol Editor and click on "Edit Comment" from the menu and focus should shift to the comment section and existing 
    # text should be selected 
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    Add Comments to Device or Logic or Module using Tab Key                                         Analog Buffer        ${LONGER_TEXT}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Analog Buffer        ${SHORT_TEXT}
    
    Add Comments to Device or Logic or Module using Context menu                                    Analog Buffer        I1L1        ${NUMBERS}

    # Step -10 Click on the EQU logic from Symbol Editor and properties are shown in the property grid, Use Tab Key to shift focus to comment section and add comments
    # Click on the EQU logic in the Symbol Editor and click on Ctrl + R to shift the focus to the comment section and edit the existing text. Right Click on the EQU logic 
    # in the Symbol Editor and click on "Edit Comment" from the menu and focus should shift to the comment section and existing text should be selected
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    Add Comments to Device or Logic or Module using Tab Key                                         Intersystem Communications        First        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Intersystem Communications        ModifedFirst
    
    Add Comments to Device or Logic or Module using Context menu                                    Intersystem Communications         I1L1        Second
    
    # Step -11 Click on the Crestron Device Drivers Set Top Box v2.3 (cmi) module from project tree Crestron Weather Processor Interface properties are shown in the 
    # property grid. Use Tab Key to shift focus to comment section Crestron Weather Processor Interface add comments. Click on the Crestron Device Drivers Set Top Box 
    # v2.3 (cmi) module in the project tree Crestron Weather Processor Interface click on Ctrl + R to shift the focus to the comment section Crestron Weather Processor 
    # Interface edit the existing text. Right Click on the Crestron Device Drivers Set Top Box v2.3 (cmi) module in the project tree Crestron Weather Processor Interface 
    # click on "Edit Comment" from the menu Crestron Weather Processor Interface focus should shift to the comment section Crestron Weather Processor Interface existing 
    # text should be selected
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    Add Comments to Device or Logic or Module using Tab Key                                         Aprilaire Thermostat Emulator (cm)        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Aprilaire Thermostat Emulator (cm)        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Context menu                                    Aprilaire Thermostat Emulator (cm)         I1L1        ${SPECIAL_CHARS}

    # step-12 Click on the Crestron Device Drivers TV Tuner v2.3 (cmi) module from project tree Crestron Weather Processor Interface properties are shown in the property 
    # grid. Use Tab Key to shift focus to comment section Crestron Weather Processor Interface add comments. Click on the Crestron Device Drivers TV Tuner v2.3 (cmi) 
    # module in the project tree Crestron Weather Processor Interface click on Ctrl + R to shift the focus to the comment section Crestron Weather Processor Interface 
    # edit the existing text. Right Click on the Crestron Device Drivers TV Tuner v2.3 (cmi) module in the project tree Crestron Weather Processor Interface click on 
    # "Edit Comment" from the menu Crestron Weather Processor Interface focus should shift to the comment section Crestron Weather Processor Interface existing text 
    # should be selected
    # Note : In Comment section add different text with Lower Case, Upper Case, Special character, Longer texts, Shorter Texts, Numbers
    Add Comments to Device or Logic or Module using Tab Key                                         ASPEN SPN812 - SPN1612 - SPN2412 Output Selector (cm)        ${LONGER_TEXT}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    ASPEN SPN812 - SPN1612 - SPN2412 Output Selector (cm)        ${SHORT_TEXT}
    
    Add Comments to Device or Logic or Module using Context menu                                    ASPEN SPN812 - SPN1612 - SPN2412 Output Selector (cm)        I1L1        ${NUMBERS}

    # step -13 Click on the Crestron Device Drivers TV Tuner CEC v2.0 (cmi) module from project tree Crestron Weather Processor Interface properties are shown in the 
    # property grid. Use Tab Key to shift focus to comment section Crestron Weather Processor Interface add comments. Click on the Crestron Device Drivers TV Tuner CEC 
    # v2.0 (cmi) module in the project tree Crestron Weather Processor Interface click on Ctrl + R to shift the focus to the comment section Crestron Weather Processor 
    # Interface edit the existing text. Right Click on the Crestron Device Drivers TV Tuner CEC v2.0 (cmi) module in the project tree Crestron Weather Processor Interface 
    # click on "Edit Comment" from the menu Crestron Weather Processor Interface focus should shift to the comment section Crestron Weather Processor Interface existing 
    # text should be selected
    Add Comments to Device or Logic or Module using Tab Key                                         Barco IQ (Basic) Projector (cm)        ${LOWER_CASE}        
    
    Add Comments to Device or Logic or Module using Shortcut key                                    Barco IQ (Basic) Projector (cm)        ${UPPER_CASE}
    
    Add Comments to Device or Logic or Module using Context menu                                    Barco IQ (Basic) Projector (cm)         I1L1        ${SPECIAL_CHARS}

    # step -14 After copy paste of the logic try to set the focus on the comment section from Symbol Editor using shortcut key, tab key or right click menu
    Copy Logic or Module Using Menu Bar                                                             Analog Equate
    Paste Logic or Module Using Menu Bar                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    
    Click Element                                                                                   xpath://div[contains(@id,'S-12')]
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=Second

    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
    
    SeleniumLibrary.Press Keys                                                                                      ${None}        TAB
    Element Should be visible                                                                       xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                      xpath:${CCIDE_Locators}[properties][comment]    text=Copied
    SeleniumLibrary.Press Keys                                                                                      xpath:${CCIDE_Locators}[properties][comment]    ENTER
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=Copied

    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
    
    Double Click Element                                                                            xpath://div[contains(@id,'S-12')]
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                  ${None}    COMMAND+R
    ELSE
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                  ${None}    CTRL+R
    END
    Element Should be visible                                                                       xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                      xpath:${CCIDE_Locators}[properties][comment]    text=ModifedCopied
    SeleniumLibrary.Press Keys                                                                                      xpath:${CCIDE_Locators}[properties][comment]    ENTER
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=ModifedCopied

    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
     
    Select Signal On A Logic                                                                        Analog Equate        I1L1
    
    Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[signals][signal_selcted]        timeout=10s
    Open Context Menu                                                                               ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[signals][right_click][context_menu_container]     
    ...                                                                                             timeout=10s
    Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    ...                                                                                             timeout=5s
    Wait Until Element Is Enabled                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    ...                                                                                             timeout=5s
    Click Element                                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment] 
    Sleep                                                                                           5s
    
    Element Should be visible                                                                       xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                      xpath:${CCIDE_Locators}[properties][comment]    text=CopiedSecond
    SeleniumLibrary.Press Keys                                                                                      xpath:${CCIDE_Locators}[properties][comment]    ENTER
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=CopiedSecond

    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
    ${status}=                                                                                      Run Keyword And Return Status
        ...                                                                                         Element Should Be Visible
        ...                                                                                         dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                          ${status}==True
            Close Device Logic Module
        END 

    # step -15 Close and open the logics multiple times and try to set the focus on the comment section from Symbol Editor using shortcut key, tab key or right click menu
    Click Element                                                                                   xpath://div[contains(@id,'S-12')]
    Sleep                                                                                           3s
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=Second
    
    ${stat}=                                                                                        Run Keyword And Return Status
    ...                                                                                             Element Should Be Visible
    ...                                                                                             ${CCIDE_Locators}[properties][comment]
    IF   ${stat}==False
        Double Click Element                                                                        xpath://div[contains(@id,'S-12')]
    END
    Sleep                                                                                           3s
    Click Element                                                                                   xpath://div[contains(@id,'S-12')]
    Sleep                                                                                           3s
    
    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
    
    SeleniumLibrary.Press Keys                                                                                      ${None}        TAB
    Element Should be visible                                                                       xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                      xpath:${CCIDE_Locators}[properties][comment]    text=CloseOpen
    SeleniumLibrary.Press Keys                                                                                      xpath:${CCIDE_Locators}[properties][comment]    ENTER
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=CloseOpen

    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
    
    Double Click Element                                                                            xpath://div[contains(@id,'S-12')]
    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                  ${None}    COMMAND+R
    ELSE
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                  ${None}    CTRL+R
    END
    Element Should be visible                                                                       xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                      xpath:${CCIDE_Locators}[properties][comment]    text=ModifedOpen
    SeleniumLibrary.Press Keys                                                                                      xpath:${CCIDE_Locators}[properties][comment]    ENTER
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=ModifedOpen

    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
       
    Select Signal On A Logic                                                                        Analog Equate        I1L1
    
    Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[signals][signal_selcted]        timeout=10s
    Open Context Menu                                                                               ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[signals][right_click][context_menu_container]     
    ...                                                                                             timeout=10s
    Wait Until Element Is Visible                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    ...                                                                                             timeout=5s
    Wait Until Element Is Enabled                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment]
    ...                                                                                             timeout=5s
    Click Element                                                                                   ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][edit_comment] 
    Sleep                                                                                           5s
    
    Element Should be visible                                                                       xpath:${CCIDE_Locators}[properties][comment]
    Input Text                                                                                      xpath:${CCIDE_Locators}[properties][comment]    text=CopiedOpen
    SeleniumLibrary.Press Keys                                                                                      xpath:${CCIDE_Locators}[properties][comment]    ENTER
    
    ${xpath}=                                                                                       Custom Dynamically Change the XPath
    ...                                                                                             ${CCIDE_Locators}[speed_key][speed_key_comment]
    ...                                                                                             replacing_value={comment}
    ...                                                                                             new_value=CopiedOpen

    Wait Until Element Is Visible                                                                   xpath:${xpath}
    ...                                                                                             timeout=5s
    ${status}=                                                                                      Run Keyword And Return Status
        ...                                                                                         Element Should Be Visible
        ...                                                                                         dom:${CCIDE_ShadowRoot}[close]
        IF                                                                                          ${status}==True
            Close Device Logic Module
        END 

    


    #Check EULA File Exists in the system
    Check EULA File Exists

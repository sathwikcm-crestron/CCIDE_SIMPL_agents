*** Settings ***
Resource                                                                                             Resources/Helper/Helpers.robot

Library                                                                                              Resources/Utils/file_selector.py
Library                                                                                              Resources/Utils/file_utils.py




*** Variables ***

@{logic_list}                                                                                        IL                                                                                        INIT                                          MSEND                 xsig                                                         toggle

@{logic_name_list}                                                                                   Interlock
...                                                                                                  Analog Initialize
...                                                                                                  Multiple Serial Send
...                                                                                                  Intersystem Communications
...                                                                                                  Toggle
${DEVICE_NAME}                                                                                       TSW-1070
${SOLUTION_NAME2}                                                                                    toolbarmenu2


*** Keywords ***
Add Some Logic and Device
    [Documentation]
    
    FOR                                                                                              ${logic}      IN    @{logic_list}
        Add the Logic using the speedKey                                                             ${logic}
        Sleep                                                                                        1s
    END
    Check All Logics Are Present                                                                     @{logic_name_list}
    
    Add Device                                                                                       TSW-1070    0
    
    

Perform Some Programmig
    [Documentation]


    #${status}=                                                                                           Run Keyword And Return Status
    #...                                                                                                  Element Should Be Visible
    #...                                                                                                  ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_expansion]
    #IF                                                                                                   ${status}==True
    #    Click Element                                                                                        xpath://div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]
    #END

    Select Device

 

    Add Signal Name to Device                                                                            signal_type=Digital
    ...                                                                                                  signal_side=Signal:1:Input
    ...                                                                                                  device_name=${DEVICE_NAME}
    ...                                                                                                  signal_name=ON

    SeleniumLibrary.Press Keys                                                                                           ${None}                                                                                   ENTER

    Add Signal Name to Device                                                                            signal_type=Digital
    ...                                                                                                  signal_side=Signal:1:Output
    ...                                                                                                  device_name=${DEVICE_NAME}
    ...                                                                                                  signal_name=OFF

    SeleniumLibrary.Press Keys                                                                                           ${None}                                                                                   ENTER




Add Another Simpl Program In Construct

    [Documentation]
    Sleep                                                                                                5s
    Click Element                                                                                        xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible
    ...                                                                                                  locator=xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]
    ...                                                                                                  timeout=10s
     Click Element
    ...                                                                                                  xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]

    Sleep                                                                                                5s

    Create A SIMPL Solution From Tool Bar                                                                sol_name=${SOLUTION_NAME2}
    ...                                                                                                  proj_name=${SOLUTION_NAME2}
    ...                                                                                                  content_type=AV3
    ...                                                                                                  programming_type=Audio_Distribution
   

Add Another Simpl Program Using Open in Toolbar

    [Documentation]
    Sleep                                                                                                5s
    Click Element                                                                                        xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible
    ...                                                                                                  locator=xpath:${CCIDE_Locators}[menu][file][file_hover][open]
    ...                                                                                                  timeout=2s
     Click Element
    ...                                                                                                  xpath:${CCIDE_Locators}[menu][file][file_hover][open]

    Sleep                                                                                                4s
     ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
       ${file_path}=                           Catenate    /Users/%{USER}/Documents/Crestron/Solutions/globaldelete/globaldelete.csln
    ELSE
         ${file_path}                         Catenate          SEPARATOR=\                                   %{USERPROFILE}        \\Documents\\Solutions\\${SOLUTION_NAME2}.csln
    END

    # ${file_path}                       Catenate               SEPARATOR=\                                   %{USERPROFILE}        \Documents\${SOLUTION_NAME2}.csln

    Select File                                                                                          file_path=${file_path}

    ${xpath}=                                                                                            Custom Dynamically Change the XPath
    ...                                                                                                  ${CCIDE_Locators}[solution_explorer][details][summary_details_project_name]
    ...                                                                                                  replacing_value={project_name}
    ...                                                                                                  new_value=${SOLUTION_NAME2}

    Wait Until Element Is Visible                                                                        ${xpath}        timeout=10s


Click On Clean in Toolbar
    [Documentation]

    Click Element                                                                                        ${CCIDE_Locators}[menu][build][build_link]
    Wait Until Element Is Visible                                                                        ${CCIDE_Locators}[menu][build][clean_the_solution]    timeout=4s
    Click Element                                                                                        ${CCIDE_Locators}[menu][build][clean_the_solution]


    ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
       ${file_path}=                           Catenate    /Users/%{USER}/Documents/Crestron/Solutions/${SOLUTION_NAME2}/${SOLUTION_NAME2}/__TEMP
    ELSE
         ${file_path}                         Catenate          SEPARATOR=\                                   %{USERPROFILE}        \\Documents\\Solutions\\${SOLUTION_NAME2}.csln
    END

    # ${file_path}                                                                                         Catenate                                                                                  SEPARATOR=\                                   %{USERPROFILE}        \\Documents\\${SOLUTION_NAME2}\\${SOLUTION_NAME2}\\__TEMP

    ${status}                                                                                            File Exists                                                                               file_path=${file_path}

    IF                                                                                                   ${status}==True
        Log Screenshot and Fail                                                                              message=Unable to Delete _TEMP folder
    END



Check signal edit when multiple pane are open in symbol detail view

    [Documentation]



    Click Element                                                                                        xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible
    ...                                                                                                  locator=xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]
    ...                                                                                                  timeout=2s
     Click Element
    ...                                                                                                  xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]

    sleep                                                                                                4s



   Wait Until Element Is Visible                                                                        xpath://div[contains(@id,'Simpl') and contains(text(),'12-button Numeric Keypad v1.1 (cm)')]
    ...                                                                                                  timeout=5s

    Double Click Element                                                                                 //div[contains(@id,'Simpl') and contains(text(),'12-button Numeric Keypad v1.1 (cm)')]

    Sleep                                                                                                4s

   Wait Until Element Is Visible                                                                        xpath://div[contains(@title,'12-button Numeric Keypad v1.1 (cm)')]
    ...                                                                                                  timeout=10s

   Wait Until Element Is Visible                                                                        xpath://div[contains(@id,'Simpl') and contains(text(),'50 Button Sequencer v2 (cm)')]
    ...                                                                                                  timeout=5s

    Double Click Element                                                                                 //div[contains(@id,'Simpl') and contains(text(),'50 Button Sequencer v2 (cm)')]

    Sleep                                                                                                4s

   Wait Until Element Is Visible                                                                        xpath://div[contains(@title,'50 Button Sequencer v2 (cm)')]
    ...                                                                                                  timeout=10s

    # Add Signal name to Logic                                                                           logic_name=Interlock
    # ...                                                                                                signal_side=div_div_signal_I1L1
    # ...                                                                                                signal_name=ON

    # Press Keys                                                                                         ${None}                                                                                   ENTER

    # Signal Edit Color                                                                                  original_color=rgba(219, 26, 26, 0.98)

    # Add Signal name to Logic                                                                           logic_name=Analog Initialize
    # ...                                                                                                signal_side=div_div_signal_I1L1
    # ...                                                                                                signal_name=ON

    # Press Keys                                                                                         ${None}                                                                                   ENTER

    # Signal Edit Color                                                                                  original_color=rgba(219, 26, 26, 0.98)










Check Signal Edit When Symbol Is Opened With Maximized view

    [Documentation]

    #Wait Until Element Is Visible                                                                       xpath
    # ...                                                                                                //div[contains(@id,'Simpl') and contains(text(),'Interlock')]
    # ...                                                                                                time=5s

    # Double Click Element                                                                               //div[contains(@id,'Simpl') and contains(text(),'Interlock')]

    #Wait Until Element Is Visible                                                                       xpath
    # ...                                                                                                //div[contains(@title,'Interlock')]
    # ...                                                                                                time=10s

    Sleep                                                                                                4s

    # Click Element                                                                                      dom:${CCIDE_ShadowRoot}[maximize]

    # Sleep                                                                                              4s

    #                                                                                                    Add Signal name to Logic                                                                  logic_name=Interlock
    #                                                                                                    ...                                                                                       signal_side=I1L1
    #                                                                                                    ...                                                                                       signal_name=ON

    #                                                                                                    Press Keys                                                                                ${None}                                       ENTER

    #                                                                                                    Signal Edit Color                                                                         original_color=rgba(219, 26, 26, 0.98)

    #                                                                                                    Click Element                                                                             locator=${CCIDE_ShadowRoot}[close]



    
Check Signal Edit After Doing Context Switching From UI Project

    [Documentation]

    Click Element                                                                                        xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible
    ...                                                                                                  locator=xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]
    ...                                                                                                  timeout=2s
     Click Element
    ...                                                                                                  xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]

    Create A SIMPL Solution From Tool Bar                                                                sol_name=newhamburgermenu
    ...                                                                                                  proj_name=newhamburgermenu
    ...                                                                                                  content_type=AV3
    ...                                                                                                  programming_type=Audio_Distribution

    

   Wait Until Element Is Visible                                                                        xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]
    ...                                                                                                  timeout=4s

    Click Element                                                                                        xpath:${CCIDE_Locators}[solution_explorer][solution_hamburger_button]

    Sleep                                                                                                4s

    Click Element                                                                                        xpath:${CCIDE_Locators}[solution_explorer][hamburger][add_new_project]

    Input Text                                                                                           xpath:${CCIDE_Locators}[solution_create][project_name]
    ...                                                                                                  text=newUi

    Sleep                                                                                                4s

    Click Element                                                                                        xpath:${CCIDE_Locators}[solution_create][create]

    Wait Until Element Is Visible
    ...                                                                                                  xpath:${CCIDE_Locators}[solution_explorer][details][UI_Project_title]
    ...                                                                                                  timeout=10s


    

    

    

    




    














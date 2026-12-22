*** Settings ***
Resource                                                                                                          Resources/Helper/Helpers.robot


*** Variables ***
${content_type}                                                                                                   AV3
${programming_type}                                                                                               Audio_Distribution
${solution}                                                                                                       MySolution
${projectname}                                                                                                    MyNewproject
${module}                                                                                                         SIMPL+ Module
${default_sdk_version}                                                                                            500.009.000
${default_encoding_type}                                                                                          ASCII
${other_location}                                                                                                 C:/CCIDE/SIMPL
${common_solution_name}                                                                                           commonsol
${interlock}                                                                                                      IL
${analoginit}                                                                                                     INIT
${multipleserialsend}                                                                                             MSEND
${intersyetemcommunicaion}                                                                                        xsig
@{logic_list}                                                                                                     IL        INIT        MSEND        xsig


*** Keywords ***



Check if SIMPL Program Option is available under Programmming Section
    [Documentation]                                                                                                   This will Check if SIMPL Program option is available under Programming section below User Interfaces section under "Select Project Type". Click on SIMPL Program and check the related fields are shown in the right pane under "Programming > SIMPL Program"
    Log                                                                                                               in check if simpl program
    Click Element
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][create_new_solution]
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][simpl_program]
    ...                                                                                                               timeout=10s
    Click Element                                                                                                     xpath:${CCIDE_Locators}[solution_create][simpl_program]
    Check the related fields of SIMPL Program

# Enter valid Solution Name. Change Project Name

Enter valid Solution Name Change Project Name
    [Documentation]                                                                                                   This will check weather Solution Name will be allowed to enter and project name is auto populated as same as solution name. Project name will be allowed to be edited which is different from solution name
    Input Solution Name And Verify Project Name
    Edit Project Name And Verify

Input Solution Name And Verify Project Name
    Input Text                                                                                                        xpath:${CCIDE_Locators}[solution_create][solution_name]        text=${solution}
    Sleep                                                                                                             2s
    ${pro_name}=                                                                                                      SeleniumLibrary.Get Value                                      xpath:${CCIDE_Locators}[solution_create][project_name]
    Sleep                                                                                                             2S
    Should Be Equal                                                                                                   ${pro_name}        ${solution}

Edit Project Name And Verify
    Input Text                                                                                                        xpath:${CCIDE_Locators}[solution_create][project_name]         text=${projectname}
    Sleep                                                                                                             2s
    ${edited}=                                                                                                        SeleniumLibrary.Get Value        xpath:${CCIDE_Locators}[solution_create][project_name]
    Sleep                                                                                                             2S
    Should Be Equal                                                                                                   ${edited}        ${projectname}



##Click on any other project type and back to SIMPL Program

Click on any other project type and back to SIMPL Program
    [Documentation]                                                                                                   This will check The relevant fields will be displayed in the right pane as per Project type.
    Click On Project Type                                                                                             replace={module_name}            value=${module}
    Click Element                                                                                                     xpath:${CCIDE_Locators}[solution_create][simpl_program]
    Check the related fields of SIMPL Program
    Log                                                                                                               in 70
    # ${location}=                                                                                                    SeleniumLibrary.Get Text         locator=xpath:${CCIDE_Locators}[solution_create][solution_directory]
    # Log                                                                                                             ${location}
    # Should Not Be Empty                                                                                             ${location}

# Enter any other location or use browse and select any folder

Enter any other location
    Clear Element Text                                                                                                xpath:${CCIDE_Locators}[solution_create][solution_directory]
    Input Text                                                                                                        locator=xpath:${CCIDE_Locators}[solution_create][solution_directory]              text=${other_location}
    Sleep                                                                                                             2s
    ${textval}=                                                                                                       SeleniumLibrary.Get Text            locator=xpath:${CCIDE_Locators}[solution_create][solution_directory]
    Sleep                                                                                                             2s
    # Should Be Equal                                                                                                 ${textval}                                                                ${other_location}
    # button should be desabled
     Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][create_desable]
    ...                                                                                                               timeout=10s



Enter valid control system or select one from combo
    Give Control System
    # button should be desabled
     Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][create_desable]
    ...                                                                                                               timeout=5s
    Give Program name details
    Wait Until Element Is Enabled                                                                                     xpath:${CCIDE_Locators}[solution_create][create]                 timeout=10s
     ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][control_system_list]        COMMAND+A            BACKSPACE
    # Press Keys                                                                                                      xpath:${CCIDE_Locators}[solution_create][control_system_list]                                     ENTER
        Sleep                                                                                                             5s
    # Clear Element Text     xpath:${CCIDE_Locators}[solution_create][control_system_list]
        SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][program_id_list]        COMMAND+A          BACKSPACE
   
    ELSE
        SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][control_system_list]        CTRL+A         BACKSPACE
    # Press Keys                                                                                                      xpath:${CCIDE_Locators}[solution_create][control_system_list]           ENTER
        Sleep                                                                                                             5s
    # Clear Element Text     xpath:${CCIDE_Locators}[solution_create][control_system_list]
        SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][program_id_list]    CTRL+A             BACKSPACE
   
    END
    # Clear Element Text     xpath:${CCIDE_Locators}[solution_create][control_system_list]
 # Press Keys                                                                                                      xpath:${CCIDE_Locators}[solution_create][program_id_list]               ENTER
    # Sleep                                                                                                           10s
    # # button should be desabled
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][create_desable]
    ...                                                                                                               timeout=5s


Delete values entered in solution name or project name or location.
    # Clear Element Text                                                                                              locator=xpath:${CCIDE_Locators}[solution_create][solution_name]
    
       ${os_name}=   Get Operating System Name
    IF    '${os_name}'=='Darwin'
        SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][solution_name]             COMMAND+A                BACKSPACE
        Sleep                                                                                                             2s
        SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][project_name]             COMMAND+A             BACKSPACE
        Sleep              5S
        SeleniumLibrary.Press Keys                                                                                                        ${CCIDE_Locators}[solution_create][solution_directory]    COMMAND+A    BACKSPACE
    ELSE
        SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][solution_name]               CTRL+a               BACKSPACE
        Sleep                                                                                                             2s
        SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][project_name]            CTRL+a                  BACKSPACE
        Sleep    5s
        SeleniumLibrary.Press Keys                                                                                                        ${CCIDE_Locators}[solution_create][solution_directory]    CTRL+A    BACKSPACE
    END
  # Press Keys                                                                                                      xpath:${CCIDE_Locators}[solution_create][solution_name]               ENTER
    Sleep                                                                                                             2s
     Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][solution_name_is_required]
    ...                                                                                                               timeout=10s
   Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][solution_name_is_required]
    ...                                                                                                               timeout=10s
    SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][solution_directory]                CTRL+a                   BACKSPACE
    Sleep                                                                                                             2s
    # button should be desabled
     Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][create_desable]
    ...                                                                                                               timeout=5s
     Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][project_location_is_required]
    ...                                                                                                               timeout=10s


Click on UI Project, Zoom Room Control and then SIMPL Program
    Click On Project Type                                                                                             replace={module_name}                     value=UI Project
    Click On Project Type                                                                                             replace={module_name}                     value=Zoom Room Control
    Click Element                                                                                                     xpath:${CCIDE_Locators}[solution_create][simpl_program]


Click on Back option and then on Create New Solution
    Click Element                                                                                                     xpath:${CCIDE_Locators}[solution_create][back]
    Create a new Construct Program With the common Solution name
    Sleep                                                                                                             5s
    Check Solution Exist And Click Ok To Continue
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                                               replacing_value={control_system-name}
    ...                                                                                                               new_value=${content_type}
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${xpath}
    ...                                                                                                               timeout=2s
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                                               timeout=2s

Close the solution and check in MRU for recently created SIMPL program
    Click Element                                                                                                     xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    ...                                                                                                               timeout=10s
    Click Element
    ...                                                                                                               xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                                             2s
    ${status}=                                                                                                        Run Keyword And Return Status
    ...                                                                                                               Element Should Be Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                                                ${status}==True
        Click Element
        ...                                                                                                           xpath:${CCIDE_Locators}[save_changes][dont_save_solution]
    END
    Sleep                                                                                                             2s
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[top_level][solution_quick_link_title]
    ...                                                                                                               timeout=10s
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[top_level][open_recent_solution_name]
    ...                                                                                                               replacing_value={solution_name}
    ...                                                                                                               new_value=${common_solution_name}
    Scroll Element Into View                                                                                          locator=xpath:${xpath}
    Wait Until Element Is Enabled
    ...                                                                                                               xpath:${xpath}

    Click Element                                                                                                     xpath:${xpath}
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    ...                                                                                                               timeout=3s
    Click Element                                                                                                     xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    ...                                                                                                               timeout=10s
    Click Element
    ...                                                                                                               xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                                             2s
    ${status}=                                                                                                        Run Keyword And Return Status
    ...                                                                                                               Element Should Be Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                                                ${status}==True
         Click Element
        ...                                                                                                               xpath:${CCIDE_Locators}[save_changes][dont_save_solution]
    END
    Sleep                                                                                                             2s


Create another SIMPL Program with Put solution and project in the same location
    Create a new Construct Program With the common Solution name
    Sleep                                                                                                             2s
    ${visibilityStatus}=                                                                                              Element Should Be Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_already_exists_pop_up][solution_already_exists]
    IF                                                                                                                ${visibilityStatus} == False
        Log Screenshot and Fail
        ...                                                                                                               message=The ${CCIDE_Locators}[solution_already_exists_pop_up][solution_already_exists] is not visibile
    ELSE
        #                                                                                                                 Click Cancel Change Solution/Project name
         Click Element
        ...                                                                                                               xpath:${CCIDE_Locators}[solution_already_exists_pop_up][solution_already_exists_cancel]
    END
    Clear Element Text                                                                                                locator=xpath:${CCIDE_Locators}[solution_create][solution_name]
    Input Text
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][solution_name]
    ...                                                                                                               text=newsol44
    SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][solution_name]           ENTER
    
    ${os_name}=                                                                                                       Get Operating System Name
    IF    '${os_name}'=='Darwin'
            ${directory_path}=                                                                                        Catenate        /Users/%{USER}/Documents/Crestron/Solutions 
    ELSE
            ${directory_path}=                                                                                        Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions
    END

    Clear Element Text                                                                                                locator=${CCIDE_Locators}[solution_create][solution_directory]
    Input Text                                                                                                        locator=${CCIDE_Locators}[solution_create][solution_directory]         text=${directory_path}

    Click Element                                                                                                     xpath:${CCIDE_Locators}[solution_create][create]
    
    Sleep                                                                                                             5s
    Check Solution Exist And Click Ok To Continue
    
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                                                               replacing_value={control_system-name}
    ...                                                                                                               new_value=${content_type}
     Wait Until Element Is Visible
    ...                                                                                                               xpath:${xpath}
    ...                                                                                                               timeout=2s
     Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...                                                                                                               timeout=2s

# Verify Hardware Slots that are shown after expanding Hardware Slot. That should match with SIMPL windows

Verify Hardware Slots that are shown after expanding Hardware Slot
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_button]
    ...                                                                                                               replacing_value={control_system-name}
    ...                                                                                                               new_value=${content_type}
    Click Element                                                                                                     xpath:${xpath}


Check Programming Slot Logic can be added
     Click Element
    ...                                                                                                               xpath
    ...                                                                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Add the Logic using the speedKey                                                                                  EQU
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...                                                                                                               replacing_value={logic_name}
    ...                                                                                                               new_value=Analog Equate
   Wait Until Element Is Visible                                                                                     xpath:${xpath}                     timeout=10s
    # FOR                                                                                                             ${logic}              IN                  @{logic_list}
    #                                                                                                                 Add the Logic using the speedKey          speedkey=${logic}
    # END
    # ${count}=                                                                                                       Get Element Count                locator=xpath:${CCIDE_Locators}[solution_explorer][programming][programming_no_of_logics]
    # ${original_count}=                                                                                              Get Length                  @{logic_list}
    # Should Be Equal                                                                                                 ${count}              ${original_count}



Close and re-open the solution/SIMPL project
    Click Element                                                                                                     xpath:${CCIDE_Locators}[menu][file][file_link]
       Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    ...                                                                                                               timeout=10s
     Click Element
    ...                                                                                                               xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Sleep                                                                                                             2s
    ${status}=                                                                                                        Run Keyword And Return Status
    ...                                                                                                               Element Should Be Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[save_changes][save_changes_title_text]
    IF                                                                                                                ${status}==True
         Click Element
        ...                                                                                                               xpath:${CCIDE_Locators}[save_changes][save_solution]
    END
    Sleep                                                                                                             2s
     Click Element
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
    ...                                                                                                               replacing_value={logic_name}
    ...                                                                                                               new_value=Analog Equate
    Wait Until Element Is Visible                                                                                     xpath:${xpath}                                                                             timeout=10s


Check signal edit for blank signal with single click of mouse
   Wait Until Element Is Visible                                                                                     xpath:${CCIDE_Locators}[logics][interlock]                                        timeout=3s
    Double Click Element                                                                                              locator=xpath:${CCIDE_Locators}[logics][interlock] 
   Wait Until Element Is Visible                                                                                     xpath:${CCIDE_Locators}[signals][signal_selcted]                              timeout=3s
    Click Element                                                                                                     xpath:${CCIDE_Locators}[signals][signal_selcted] 
    #                                                                                                                 Validaton whether the signal is active or not 
   Wait Until Element Is Visible                                                                                     xpath:${CCIDE_Locators}[signals][signal_activate]                           timeout=3s
    ${elem}                                                                                                           Get WebElement                                                       css=div.selected-digital-cell
    ${bg_color}                                                                                                       Call Method                                                   ${elem}        value_of_css_property        background-color

    Log                                                                                                               ${bg_color}                                                console=yes
    Should Be Equal                                                                                                   ${bg_color}                                            rgba(235, 235, 235, 1)
    SeleniumLibrary.Press Keys                                                                                                        ${None}                                                     0
   Wait Until Element Is Visible                                                                                     xpath:${CCIDE_Locators}[signals][input_field_signal]                           timeout=2s
    SeleniumLibrary.Press Keys                                                                                                        ${None}                                            ENTER
    Signal Edit Color                                                                                                 rgba(219, 26, 26, 0.98)
   Wait Until Element Is Visible                                                                                     xpath://div[contains(@id,'Signal:2:Input') and contains(@class,'active-cell')]         timeout=2s







Add logic interlock, analog init, multiple serial send and xig
    # Click Element                                                                                                   xpath                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][hardware][hardware_toggle_button]
    ${status}=                                                                                                        Run Keyword And Return Status
    ...                                                                                                               Element Should Be Visible
    ...                                                                                                               //div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]//parent::div//parent::li[@aria-expanded='true']
    IF                                                                                                                ${status}==True
        Click Element                                                                                                 //div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]
    END
     Click Element
    ...                                                                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    FOR                                                                                                               ${logic}         IN          @{logic_list}
        Add the Logic using the speedKey                                                                              ${logic}
        Sleep                                                                                                         2s
    END
    @{logic_name_list}=                                                                                               Create List
    ...                                                                                                               Interlock
    ...                                                                                                               Analog Initialize
    ...                                                                                                               Multiple Serial Send
    ...                                                                                                               Intersystem Communications
    FOR                                                                                                               ${name}       IN       @{logic_name_list}
        ${xpath}=                                                                                                     Custom Dynamically Change the XPath
        ...                                                                                                           ${CCIDE_Locators}[solution_explorer][programming][program_list_dynamic]
        ...                                                                                                           replacing_value={logic_name}
        ...                                                                                                           new_value=${name}
        Wait Until Element Is Visible                                                                                 ${xpath}         timeout=10s
    END
# verifying the realted fields of simpl program

Check the related fields of SIMPL Program
    Log                                                                                                               in related fields
    @{right_pane}=                                                                                                    Create List
    ...                                                                                                               sdk_version
    ...                                                                                                               control_system
    ...                                                                                                               encoding_type
    ...                                                                                                               program_id_tag
    ...                                                                                                               user_repo
    ...                                                                                                               programmer
    ...                                                                                                               dealer_name
    ...                                                                                                               comment
    ...                                                                                                               resultng_project_structure
    Log                                                                                                               ${right_pane}
    FOR                                                                                                               ${fields}      IN                   @{right_pane}
        Log                                                                                                               ${fields}
           Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][${fields}] 
    ...                                                                                                               timeout=2s
        Wait Until Element Is Enabled                                                                                     xpath:${CCIDE_Locators}[solution_create][${fields}]           timeout=10s
    END

# Providing the control system name

Give Control System
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[solution_create][control_system_name]
    ...                                                                                                               replacing_value={contol_name}
    ...                                                                                                               new_value=${content_type}
     Click Element
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][control_system_button]
    sleep                                                                                                             2s
    Click Element                                                                                                     xpath:${xpath}
    ${input_value}=                                                                                                   get element attribute
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][control_system_button]
    ...                                                                                                               value
    Log                                                                                                               ${input_value}
    Sleep                                                                                                             2s

# Providing the program name details

Give Program name details
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[solution_create][program_id_name]
    ...                                                                                                               replacing_value={program_id_name}
    ...                                                                                                               new_value=${programming_type}
     Click Element
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][program_id_tag_button]
    Sleep                                                                                                             2s
    Click Element                                                                                                     xpath:${xpath}
    ${input_value}=                                                                                                   get element attribute
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][program_id_tag_button]
    ...                                                                                                               value
    Log                                                                                                               ${input_value}
    Sleep                                                                                                             2s

Give Solution name
    Set The SolutionName
     Input Text
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][solution_name]
    ...                                                                                                               text=${Solution_Name}
    SeleniumLibrary.Press Keys                                                                                                        xpath:${CCIDE_Locators}[solution_create][solution_name]                                                     ENTER

Verify Right Pane Fields Of SIMPL Program
    ${solutions_name}=                                                                                                SeleniumLibrary.Get Value                                     xpath:${CCIDE_Locators}[solution_create][solution_name]
    Should Not Be Empty                                                                                               ${solutions_name}
    ${projects_name}=                                                                                                 SeleniumLibrary.Get Value                                     xpath:${CCIDE_Locators}[solution_create][project_name]
    Should Not Be Empty                                                                                               ${projects_name}
    ${control_system}=                                                                                                get element attribute
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][control_system_button]
    ...                                                                                                               value
    Should Not Be Empty                                                                                               ${control_system}
    ${encoding_type}=                                                                                                 Get Element Attribute            xpath:${CCIDE_Locators}[solution_create][encoding_type]                 value
    Should Not Be Empty                                                                                               ${encoding_type}
    Should Be Equal                                                                                                   ${default_encoding_type}         ${encoding_type}
    ${program_id_tag}=                                                                                                Get Element Attribute            xpath:${CCIDE_Locators}[solution_create][program_id_tag]              value
    Should Not Be Empty                                                                                               ${program_id_tag}
    ${sdk_version}=                                                                                                   Get Element Attribute         xpath:${CCIDE_Locators}[solution_create][sdk_version]                    value
    Should Not Be Empty                                                                                               ${program_id_tag}
    Should Be Equal                                                                                                   ${sdk_version}            ${default_sdk_version}

Click On Project Type
    [Arguments]                                                                                                       ${replace}           ${value}
    ${xpath}=                                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                               ${CCIDE_Locators}[solution_create][dynamic_module]
    ...                                                                                                               replacing_value=${replace}
    ...                                                                                                               new_value=${value}
    Click Element                                                                                                     xpath:${xpath}
    Sleep                                                                                                             2s

# Check each hardware slot is shown with default ID, IP ID, COM Port

Create a new Construct Program With the common Solution name
    sleep                                                                                                             2s
    Click Element
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][create_new_solution]
    Wait Until Element Is Visible
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][simpl_program]
    ...                                                                                                               timeout=10s
    Click Element                                                                                                     xpath:${CCIDE_Locators}[solution_create][simpl_program]
    Input Text
    ...                                                                                                               xpath:${CCIDE_Locators}[solution_create][solution_name]
    ...                                                                                                               text=${common_solution_name}
    
    ${os_name}=                                                                                                       Get Operating System Name
    IF    '${os_name}'=='Darwin'
            ${directory_path}=                                                                                        Catenate        /Users/%{USER}/Documents/Crestron/Solutions 
    ELSE
            ${directory_path}=                                                                                        Catenate        SEPARATOR=\    %{USERPROFILE}    /Documents/Solutions
    END

    Clear Element Text                                                                                                locator=${CCIDE_Locators}[solution_create][solution_directory]
    Input Text                                                                                                        locator=${CCIDE_Locators}[solution_create][solution_directory]         text=${directory_path}

    Give Control System
    Give Program name details
    Click Element                                                                                                     xpath:${CCIDE_Locators}[solution_create][create]
                                                              

Use speed key by passing value after colon
    [Documentation]

    Click Element                                                                                                     xpath://div[(@id='S-1 : Edited Folder Name')]
    
    SeleniumLibrary.Press Keys                                                                                        ${None}        IL        ENTER
    # Validating 
    Sleep                                                                                                             1s
    Wait Until Element Is Visible                                                                                    //div[(@id='S-1.1 : Interlock')]
    ...                                                                                                              timeout=4s
    

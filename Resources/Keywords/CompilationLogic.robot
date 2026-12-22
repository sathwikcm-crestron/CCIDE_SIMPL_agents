*** Settings ***
Resource                                                                                                 Resources/Helper/Helpers.robot
Resource                                                                                                 SymbolExpansion.robot
#Library                                                                                                 Resources/Utils/file_selector.py
Library                                                                                                  OperatingSystem
Library                                                                                                  BuiltIn
Library                                                                                                  Resources/Utils/power_shell.py
Library                                                                                                  Resources/Utils/user_folders.py

*** Variables ***
${HOST}                                                                                                  10.88.2.29
${USERNAME}                                                                                              qeadmin
${PASSWORD}                                                                                              Cr3$tr0n321!

${dump_folder_path}                                                                                      ${EXECDIR}/Data/Dump_Utility/simpldumputil.ps1
${dump_utility_path}                                                                                     ${EXECDIR}/Data/Dump_Utility/SimplDumpUtility.exe

@{logic_list}                                                                                            IL    INIT    MSEND        xsig        toggle        abuf
${interlock_signal_input_name}                                                                           ON
${interlock_signal_output_name}                                                                          OFF
${DEVICE_NAME}                                                                                           TSW-1070
${analog_input_name}                                                                                     IN
${analog_output_name}                                                                                    OUT
${inter_system_input_name}                                                                               HIGH
${inter_system_output_name}                                                                              LOW
${mutiple_serial_input_name}                                                                             Go
${multiple_serial_output_name}                                                                           Not
${xsig_serial_input_name}                                                                                s1
${xsig_serial_output_name}                                                                               s2
@{logic_name_list}                                                                                       Interlock
...                                                                                                      Analog Initialize
...                                                                                                      Multiple Serial Send
...                                                                                                      Intersystem Communications
...                                                                                                      Toggle
...                                                                                                      Analog Buffer

${compilation_project_name}                                                                              CONSIM_2285
${compilation_sol_name}                                                                                  complogsol


&{LOGIC_TYPE_1}                                                                                          name=Interlock                      signal_side=I1L3    signal_name=${interlock_signal_input_name}     signal_type=Digital 
&{LOGIC_TYPE_2}                                                                                          name=Interlock                      signal_side=O1L1    signal_name=${interlock_signal_output_name}    signal_type=Digital
&{LOGIC_TYPE_3}                                                                                          name=Analog Initialize              signal_side=I1L1    signal_name=${analog_input_name}               signal_type=Digital
&{LOGIC_TYPE_4}                                                                                          name=Analog Initialize              signal_side=O1L1    signal_name=${analog_output_name}              signal_type=Analog
&{LOGIC_TYPE_5}                                                                                          name=Multiple Serial Send           signal_side=I1L1    signal_name=${mutiple_serial_input_name}       signal_type=Digital
&{LOGIC_TYPE_6}                                                                                          name=Multiple Serial Send           signal_side=O1L1    signal_name=${multiple_serial_output_name}     signal_type=Serial
&{LOGIC_TYPE_7}                                                                                          name=Intersystem Communications     signal_side=I1L1    signal_name=${xsig_serial_input_name}          signal_type=Serial
&{LOGIC_TYPE_8}                                                                                          name=Intersystem Communications     signal_side=O1L1    signal_name=${xsig_serial_output_name}         signal_type=Serial

@{LOGIC_TYPE_LIST}                                                                                       &{LOGIC_TYPE_1}
...                                                                                                      &{LOGIC_TYPE_2}
...                                                                                                      &{LOGIC_TYPE_3}
...                                                                                                      &{LOGIC_TYPE_4}
...                                                                                                      &{LOGIC_TYPE_5}
...                                                                                                      &{LOGIC_TYPE_6}
...                                                                                                      &{LOGIC_TYPE_7}
...                                                                                                      &{LOGIC_TYPE_8}

&{DEVICE_INPUT_SIGNAL_1}                                                                                 signal_type=Digital    signal_side=I1L1    signal_name=${interlock_signal_output_name}
&{DEVICE_INPUT_SIGNAL_2}                                                                                 signal_type=Digital    signal_side=O1L1    signal_name=${interlock_signal_input_name}
&{DEVICE_INPUT_SIGNAL_3}                                                                                 signal_type=Digital    signal_side=O1L2    signal_name=${analog_input_name}
&{DEVICE_INPUT_SIGNAL_4}                                                                                 signal_type=Analog     signal_side=I2L2    signal_name=${analog_output_name}
&{DEVICE_INPUT_SIGNAL_5}                                                                                 signal_type=Digital    signal_side=O1L3    signal_name=${mutiple_serial_input_name}
&{DEVICE_INPUT_SIGNAL_6}                                                                                 signal_type=Serial     signal_side=I3L1    signal_name=${multiple_serial_output_name}
&{DEVICE_INPUT_SIGNAL_7}                                                                                 signal_type=Serial     signal_side=I3L3    signal_name=${xsig_serial_output_name}
&{DEVICE_INPUT_SIGNAL_8}                                                                                 signal_type=Serial     signal_side=O3L3    signal_name=${xsig_serial_input_name}

@{DEVICE_INPUT_LIST}                                                                                     &{DEVICE_INPUT_SIGNAL_1}
...                                                                                                      &{DEVICE_INPUT_SIGNAL_2}
...                                                                                                      &{DEVICE_INPUT_SIGNAL_3}
...                                                                                                      &{DEVICE_INPUT_SIGNAL_4}
...                                                                                                      &{DEVICE_INPUT_SIGNAL_5}
...                                                                                                      &{DEVICE_INPUT_SIGNAL_6}
...                                                                                                      &{DEVICE_INPUT_SIGNAL_7}
...                                                                                                      &{DEVICE_INPUT_SIGNAL_8}

*** Keywords ***

Add signal names in all logic and device
    # Adding signal name to InterLock
    [Documentation]
    
    FOR    ${logic}    IN    @{LOGIC_TYPE_LIST}
        ${name}=    Set Variable                                                                         ${logic['name']}
        ${signal_side}=   Set Variable                                                                   ${logic['signal_side']}
        ${signal_name}=   Set Variable                                                                   ${logic['signal_name']}

        ${logic_xpath}=    Dynamic XPath Change for Device Logic and Module    element_name=${name}
        Scroll Element Into View                                                                         xpath:${logic_xpath}
        Double Click Element                                                                             xpath:${logic_xpath}
        
        ${logic_title_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[logics][generic_logic_title]
        ...    replacing_value={name}
        ...    new_value=${name}
        Wait Until Element Is Visible                                                                    xpath:${logic_title_xpath}
        ...                                                                                              timeout=10s
        
        Add Signal Name to Logic                                                                         logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}                 
        Sleep                                                                                            5s
        Close Device Logic Module
    END

    Scroll Element Into View                                                                             ${CCIDE_Locators}[devices][tsw1070device]

    Double Click Element                                                                                 ${CCIDE_Locators}[devices][tsw1070device]                                                                      
    
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        ${signal_type}=    Set Variable                                                                  ${device['signal_type']}
        ${signal_side}=   Set Variable                                                                   ${device['signal_side']}
        ${signal_name}=   Set Variable                                                                   ${device['signal_name']}
        
        Add Signal Name to Device                                                                        signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                       ${NONE}    ENTER  
        ${color}                                                                                         Get Color Of the Text    ${signal_type}
        Should Be Equal As Strings                                                                       ${color}     rgba(0, 0, 0, 1) 
        Sleep                                                                                            5s
    END 
    Sleep                                                                                                5s
    
    Close Device Logic Module
    
    ${stat}=                                                                                             Run Keyword And Return Status
    ...                                                                                                  Element Should Be Visible
    ...                                                                                                  ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    IF   ${stat}==True
        Click Element                                                                                    ${CCIDE_Locators}[solution_explorer][programming][programming_toggle]
    END
    
    FOR    ${logic}    IN    @{LOGIC_TYPE_LIST}
        ${name}=    Set Variable                                                                         ${logic['name']}
        ${signal_side}=   Set Variable                                                                   ${logic['signal_side']}
        ${signal_name}=   Set Variable                                                                   ${logic['signal_name']}
        ${signal_type}=    Set Variable                                                                  ${logic['signal_type']}

        ${simpl_logic_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[logics][simpl_logic_name]
        ...    replacing_value={name}    new_value=${name}
        Scroll Element Into View                                                                         xpath:${simpl_logic_xpath}
        Double Click Element                                                                             xpath:${simpl_logic_xpath}
        
        ${logic_title_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[logics][generic_logic_title]
        ...    replacing_value={name}    new_value=${name}
        Wait Until Element Is Visible                                                                    xpath:${logic_title_xpath}
        ...                                                                                              timeout=10s
        
        Select Signal                                                                                    ${name}    ${signal_side}    ${signal_type}
        ${color}                                                                                         Get Color Of the Text    ${signal_type}
        Should Be Equal As Strings                                                                       ${color}     rgba(0, 0, 0, 1) 
        Sleep                                                                                            5s
        Close Device Logic Module
    END
    
    Scroll Element Into View                                                                                 xpath=${CCIDE_Locators}[logics][toggle_symbol]
    Wait Until Element Is Visible                                                                            xpath=${CCIDE_Locators}[logics][toggle_symbol]    timeout=5s
    Double Click Element                                                                                     xpath=${CCIDE_Locators}[logics][toggle_symbol]
    
    ${stat}=                                                                                                 Run Keyword And Return Status
    ...                                                                                                      Element Should Be Visible
    ...                                                                                                      xpath:${CCIDE_Locators}[logics][toggle]
    IF   ${stat}==False
        Sleep                                                                                                3s
        ${stat}=                                                                                             Run Keyword And Return Status
        ...                                                                                                  Element Should Be Visible
        ...                                                                                                  dom:${CCIDE_ShadowRoot}[close]
        IF   ${stat}==True
            Close Device Logic Module
            Sleep                                                                                            4s
        END
        Wait Until Element Is Visible                                                                        xpath=${CCIDE_Locators}[logics][toggle_symbol]
        Sleep                                                                                                3s 
        Open Context Menu                                                                                    xpath=${CCIDE_Locators}[logics][toggle_symbol]
        Sleep                                                                                                3s 
        Wait Until Element Is Visible                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                                3s
        Click Element                                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    END
    Sleep                                                                                                    4s
    
    Add Signal To Logic                                                                                      Toggle    I1L1    ${interlock_signal_input_name}
    Add Signal To Logic                                                                                      Toggle    O1L1    ${interlock_signal_output_name}
    Add Signal To Logic                                                                                      Toggle    I1L2    ${interlock_signal_input_name}
    Add Signal To Logic                                                                                      Toggle    O1L2    ${interlock_signal_output_name}
    Add Signal To Logic                                                                                      Toggle    I1L3    ${interlock_signal_input_name}

    Click Element                                                                                            xpath=${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Sleep    5s

    ${status}=    Run Keyword And Return Status    
    ...    Element Should Be Visible    ${CCIDE_Locators}[logics][memory_interlock_incomplete_icon]

    Run Keyword If    ${status} == True    Compilation Log Screenshot and Fail                              message=The Logic Is Incomplete


Open Simpl Symbol
    [Arguments]    ${symbol_name}
    ${simpl_logic_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[logics][simpl_logic_name]
    ...    replacing_value={name}    new_value=${symbol_name}
    ${logic_title_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[logics][generic_logic_title]
    ...    replacing_value={name}    new_value=${symbol_name}
    Double Click Element                                                                                     xpath:${simpl_logic_xpath}
    Wait Until Element Is Visible                                                                            xpath:${logic_title_xpath}    timeout=10s
    Sleep    5s

Configure Signal with Retry
    [Arguments]                                                                                              ${symbol_xpath}    ${signal_name}
    Click Element                                                                                            xpath=${symbol_xpath}
    Wait Until Element Is Visible                                                                            xpath=${CCIDE_Locators}[signals][signal_selcted]    timeout=5s
    Double Click Element                                                                                     ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                            xpath=${CCIDE_Locators}[signals][input_field_signal]    timeout=3s
    
    Clear Input Field                                                                                        ${CCIDE_Locators}[signals][input_field_signal]
    
    ${status}=    Run Keyword And Return Status    Element Should Be Visible                                 xpath=${CCIDE_Locators}[signals][input_field_signal]
    Run Keyword If    ${status} == False    Double Click Element                                             ${CCIDE_Locators}[signals][signal_selcted]
    
    Input Text                                                                                               xpath=${CCIDE_Locators}[signals][input_field_signal]    text=${signal_name}

Configure Signal
    [Arguments]                                                                                              ${symbol_xpath}    ${signal_name}
    Click Element                                                                                            xpath=${symbol_xpath}
    Wait Until Element Is Visible                                                                            xpath=${CCIDE_Locators}[signals][signal_selcted]    timeout=5s
    Double Click Element                                                                                     ${CCIDE_Locators}[signals][signal_selcted]
    Wait Until Element Is Visible                                                                            xpath=${CCIDE_Locators}[signals][input_field_signal]    timeout=3s
    Input Text                                                                                               xpath=${CCIDE_Locators}[signals][input_field_signal]    text=${signal_name}

Clear Input Field
    [Arguments]                                                                                              ${input_xpath}
    ${value}=    Get Element Attribute                                                                       xpath=${input_xpath}    value
    ${backspaces count}=    Get Length                                                                       ${value}
    Run Keyword If    """${value}""" != ''    Repeat Keyword                                                 ${backspaces count + 1}    Press Key    xpath=${input_xpath}    \\08


Configure Parameter With Retry
    [Arguments]                                                                                              ${title}    ${id}    ${value}
    
    #Ensure element_xpath is always assigned
    ${title_is_empty}=    Evaluate                                                                           '${title}' == '' or '${title}' == '${EMPTY}'

    IF    ${title_is_empty}
        ${element_xpath}=    Dynamic XPath Change for Device Logic and Module    element_name=${id}
    ELSE
        ${element_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[logics][parameter_target_by_title_and_id]
        ...    replacing_value={title}    new_value=${title}
        ${element_xpath}=    Custom Dynamically Change the XPath
        ...    ${element_xpath}
        ...    replacing_value={id}    new_value=${id}
    END
    
    FOR    ${i}    IN RANGE    2
        Run Keyword And Ignore Error    Double Click Element                                                 xpath=${element_xpath}
        Sleep    2s
    END

    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[signals][input_field_signal]    timeout=3s
    Input Text                                                                                               xpath:${CCIDE_Locators}[signals][input_field_signal]    text=${value}

Add Signal To Logic
    [Arguments]                                                                                              ${logic_name}    ${signal_side}    ${signal_name}
    Add Signal name to Logic                                                                                 logic_name=${logic_name}    signal_side=${signal_side}    
    ...                                                                                                      signal_name=${signal_name}
    Signal Text Color                                                                                        original_text_color=rgba(0, 0, 0, 1)

Compilation Log Screenshot and Fail
    [Arguments]    ${message}
    Capture Page Screenshot
    Fail    ${message}    


Check 5 logic symbol program compilation with build context menu
    [Arguments]                                                                                              ${project_name}
    Compiling the project
    ...                                                                                                      type=xpath
    ...                                                                                                      locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    compile the project without any Warnings                                                                 

Check 5 logic symbol program compilation with rebuild context menu
    [Arguments]                                                                                              ${project_name}
    Compiling the project
    ...                                                                                                      type=xpath
    ...                                                                                                      locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]
    Check Console Output Finished                                                                            ${project_name}    
    
Without saving project click on build project from Program menu
    Compiling the project
    ...                                                                                                      type=xpath
    ...                                                                                                      locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    Check Console Output Finished                                                                            compilation_project_name=${compilation_project_name}
   
Compile the project by clicking on rebuild project option from hamburger menu
    Compiling the project
    ...                                                                                                      type=xpath
    ...                                                                                                      locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][rebuild_project]
    Check Console Output Finished                                                                            compilation_project_name=${compilation_project_name}

clean the project and start compilation by clicking on build project option from hamburger menu
    Compiling the project                                                                                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[build_output][console_output_clean_finished]
    ...                                                                                                      timeout=30s
    Compile the project by clicking on rebuild project option from hamburger menu

clean the project and start compilation by clicking on rebuild project option from hamburger menu
    Compiling the project                                                                                    type=xpath    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][clean_project]
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[build_output][console_output_clean_finished]
    ...                                                                                                      timeout=30s
    Compile the project by clicking on rebuild project option from hamburger menu

compile the project without any Warnings
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    ...                                                                                                      timeout=10s
    Click Element                                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    Wait Until Element Is Not Visible                                                                        xpath:${CCIDE_Locators}[build_output][console_output_build_with_warning]
    ...                                                                                                      timeout=30s

compile the project with Warnings or Errors
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    ...                                                                                                      timeout=10s
    Click Element                                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    
    Sleep                                                                                                    10s
    ${status}=                                                                                               Run Keyword And Return Status
    ...                                                                                                      Element Should Be Visible
    ...                                                                                                      xpath:${CCIDE_Locators}[build_output][console_output_build_with_warning]
    IF                                                                                                       ${status}==False
        Wait Until Element Is Visible                                                                        xpath:${CCIDE_Locators}[build_output][console_output_build_with_errors]
        ...                                                                                                  timeout=30s
    END

compile the project with Warnings
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    ...                                                                                                      timeout=10s
    Click Element                                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    
    Sleep                                                                                                    10s
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[build_output][console_output_build_with_warning]
        ...                                                                                                  timeout=30s
    
compile the project with Errors
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    ...                                                                                                      timeout=10s
    Click Element                                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[build_output][console_output_build_with_errors]
    ...                                                                                                      timeout=30s


compile the project
    [Arguments]                                                                                              ${project_name}
    Compiling the project                                                                                    type=xpath
    ...                                                                                                      locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]
    
    Check Console Output Finished                                                                            ${project_name}         

Verify LPZ Generated In Build Output
    [Documentation]    Waits for the build console to report completion and fails unless it reports a generated .lpz file
    ...                and a .lpz file was written to disk during the build.
    ...                Does not depend on the project name, which differs for imported solutions and reruns.
    [Arguments]    ${timeout}=10 min
    # Called right after the build starts; 2 min slack covers builds that finish before this keyword runs.
    ${since}=    Evaluate    time.time() - 120    modules=time
    Wait Until Element Is Visible    ${CCIDE_Locators}[build_output][console_output_id]    timeout=60s
    ${output}=    Wait Until Keyword Succeeds    ${timeout}    5s    Build Output Should Be Finished
    ${lower}=    Convert To Lower Case    ${output}
    Should Contain    ${lower}    .lpz    msg=Build finished but no .lpz file was generated. Build output: ${output}
    ${lpz_path}=    Wait Until Keyword Succeeds    30s    1s    Find LPZ Written Since    ${since}
    Log    Generated .lpz: ${lpz_path}
    Log    Build output: ${output}
    RETURN    ${output}

Find LPZ Written Since
    [Documentation]    Returns a .lpz written since ${since} (epoch seconds) under the solution folder, or anywhere under
    ...                the Solutions roots when no solution folder is given or it does not exist.
    [Arguments]    ${since}    ${solution_name}=${EMPTY}
    ${dialog_root}=    Get User Solutions Directory
    # VMs write imported/built solutions under Construct's own default folder, inside the (possibly redirected) Documents.
    ${construct_root}=    Get Construct Solutions Directory
    @{search_dirs}=    Create List
    FOR    ${root}    IN    ${dialog_root}    ${construct_root}
        ${root_exists}=    Run Keyword And Return Status    Directory Should Exist    ${root}
        IF    not ${root_exists}    CONTINUE
        ${search_dir}=    Set Variable    ${root}
        IF    $solution_name != ''
            ${solution_dir}=    Join Path    ${root}    ${solution_name}
            ${solution_dir_exists}=    Run Keyword And Return Status    Directory Should Exist    ${solution_dir}
            IF    ${solution_dir_exists}
                ${search_dir}=    Set Variable    ${solution_dir}
            END
        END
        Append To List    ${search_dirs}    ${search_dir}
    END
    Should Not Be Empty    ${search_dirs}    msg=No Solutions folder found (checked ${dialog_root} and ${construct_root}).
    # 2s slack absorbs filesystem timestamp granularity; Robot $vars can't be read inside a comprehension, so pass them in.
    @{lpz_files}=    Evaluate
    ...    (lambda dirs, t: [p for d in dirs for p in glob.glob(os.path.join(d, '**', '*.lpz'), recursive=True) if os.path.getmtime(p) >= t])($search_dirs, $since - 2)
    ...    modules=glob,os
    Should Not Be Empty    ${lpz_files}    msg=No .lpz file was written under ${search_dirs} during the build.
    RETURN    ${lpz_files}[0]

Build Output Should Be Finished
    ${output}=    SeleniumLibrary.Get Text    ${CCIDE_Locators}[build_output][console_output_id]
    ${lower}=    Convert To Lower Case    ${output}
    # Project build ends with "Build Project Finished"; toolbar Build All ends with "Build Finished" / "Build all projects finished".
    ${finished}=    Evaluate    re.search(r'build (project |all projects )?finished', $lower) is not None    modules=re
    Should Be True    ${finished}    msg=Build is still running.
    RETURN    ${output}

compile the project without Warning and Errors
    [Arguments]                                                                                              ${project_name}
    Wait Until Element Is Visible                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    ...                                                                                                      timeout=10s
    Click Element                                                                                            xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    
    ${progress_seen}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
    ...    timeout=15s
    IF    ${progress_seen}
        Wait Until Element Is Not Visible
        ...    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
        ...    timeout=180s
    END
    Check Console Output Finished                                                                            ${project_name}         


compile the project Using ShortcutKeys
    [Arguments]                                                                                              ${project_name}
    ${os_name}=                                                                                              Get Operating System Name
    ${progress_seen}=                                                                                         Set Variable    ${False}

    IF    '${os_name}'=='Darwin'
        ${status}    ${msg}=                                                                                 Run Keyword And Ignore Error
        ...                                                                                                  Run Process
        ...                                                                                                  osascript
        ...                                                                                                  -e
        ...                                                                                                  tell application "Crestron Construct" to activate
        ...                                                                                                  -e
        ...                                                                                                  tell application "System Events" to key code 111
        ...                                                                                                  stdout=PIPE
        ...                                                                                                  stderr=PIPE
        IF    '${status}'=='PASS'
            Sleep                                                                                            1s
            ${progress_seen}=    Run Keyword And Return Status
            ...    Wait Until Element Is Visible
            ...    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
            ...    timeout=8s
        END

        IF    not ${progress_seen}
            ${status}    ${msg}=                                                                             Run Keyword And Ignore Error
            ...                                                                                              Run Process
            ...                                                                                              osascript
            ...                                                                                              -e
            ...                                                                                              tell application "Crestron Construct" to activate
            ...                                                                                              -e
            ...                                                                                              tell application "System Events" to key code 111 using {fn down}
            ...                                                                                              stdout=PIPE
            ...                                                                                              stderr=PIPE
            IF    '${status}'=='PASS'
                Sleep                                                                                        1s
                ${progress_seen}=    Run Keyword And Return Status
                ...    Wait Until Element Is Visible
                ...    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
                ...    timeout=8s
            END
        END

        IF    not ${progress_seen}
            SeleniumLibrary.Press Keys                                                                       ${None}       F12
            Sleep                                                                                            1s
            ${progress_seen}=    Run Keyword And Return Status
            ...    Wait Until Element Is Visible
            ...    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
            ...    timeout=8s
        END
    ELSE
        SeleniumLibrary.Press Keys                                                                           ${None}       F12
        Sleep                                                                                                1s
        ${progress_seen}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible
        ...    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
        ...    timeout=15s
    END

    IF    not ${progress_seen}
        Log                                                                                                  Build progress was not detected after shortcut path; falling back to toolbar Build button.    console=yes
        Wait Until Element Is Visible                                                                        xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    timeout=10s
        Click Element                                                                                        xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
        ${progress_seen}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible
        ...    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
        ...    timeout=15s
    END

    IF    ${progress_seen}
        Wait Until Element Is Not Visible
        ...    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
        ...    timeout=180s
    END
    Check Console Output Finished                                                                            ${project_name}         


Compile Project Using Shortcut Keys
    [Documentation]    Reusable build validation: makes programming complete, compiles, validates output log and .lpz artifact.
    [Arguments]    ${project_name}
    compile the project Using ShortcutKeys                                                   ${project_name}
    Wait Until Element Is Visible                                                            xpath:${CCIDE_Locators}[build_output][console_output_output_file_location]    timeout=15s
    ${build_output_text}=                                                                    SeleniumLibrary.Get Text    xpath:${CCIDE_Locators}[build_output][console_output_output_file_location]
    Should Contain                                                                           ${build_output_text}    output/${project_name}.lpz

    ${os_name}=                                                                              Get Operating System Name
    IF    '${os_name}'=='Darwin'
        ${home_path}=                                                                        Get Environment Variable    HOME
        ${lpz_path}=                                                                         Catenate    ${home_path}/Documents/Crestron/Solutions/${project_name}/${project_name}/output/${project_name}.lpz
    ELSE
        ${lpz_path}=                                                                         Join Path    %{USERPROFILE}    Documents    Solutions    ${project_name}    ${project_name}    output    ${project_name}.lpz
    END
    File Should Exist                                                                        ${lpz_path}


Run Dump Untility And Validate in Windows
    [Arguments]                                                                              ${new_simpl_lpz_path}        ${legacy_lpz_path}    
    ...                                                                                      ${legacy_dump_file_path}     ${dump_file_path}

    # Use the repo-relative script path so this works on any checkout, not just machines with a manually
    # provisioned %USERPROFILE%\Downloads\Dump_Utility copy.
    ${stdout}    ${stderr}=    Execute Powershell Script   ${dump_folder_path}     filespath=${new_simpl_lpz_path}       filecpath=${legacy_lpz_path} 
    Log              ${stdout}            console=yes
    Log              ${stderr}            console=yes
    
    ${matched}=    Run Keyword And Return Status
    ...    Should Contain    ${stdout}    Files are identical.
        
    IF    not ${matched}
        Fail    Dump comparison failed. Script output: ${stdout}
    END

    # ${result_legacy}=    Run Process    ${dump_utility_path}    ${legacy_lpz_path}    stdout=PIPE    stderr=PIPE
    # Log           ${result_legacy.stdout}    console=yes
    # Log           ${result_legacy.stderr}    console=yes
    # Should Be Equal As Integers    ${result_legacy.rc}    0    msg=SimplDumpUtility.exe failed for ${legacy_lpz_path}
    Sleep                                                                                        1s
    File Should Exist                                                                          ${dump_file_path}

Establish A Connection to VM
    [Documentation]
 
    Open Connection                                                                              ${HOST}
    Login                                                                                        ${USERNAME}    ${PASSWORD}
    #Put File                                                                                     ${LEGACY_PATH}  ${REMOTE_PATH_OLD}
    #Put File                                                                                     ${PATH}         ${REMOTE_PATH_NEW}
    #Log                                                                                          ${output}    console=yes
    Close Connection

Execute PowerShell Script Via SSH
    Open Connection                                                                              ${HOST}
    Login                                                                                        ${USERNAME}    ${PASSWORD}

    ${output}                                                                                    Execute Command     C:\\DataShare\\Run.bat
    Log                                                                                          ${output}    console=yes
    Close Connection

 
Remote Connect And validate in MAC
    [Arguments]                                                                                  ${new_simpl_lpz_path}
    Sleep                                                                                        1s
    
    # Establish A Connection to VM
    # Execute PowerShell Script Via SSH

*** Settings ***
Resource                                                                                                   Resources/Keywords/CompilationLogic.robot


*** Variables ***
${TARGET_ELEMENT_ID}      //*[contains(text(), 'Programming')]
@{LOGIC_LIST_COMPILE}                        IL    INIT    MSEND    xsig    toggle    abuf


*** Test Cases ***

Compilations of logic symbols
    [Documentation]

    [Tags]                                                                                                                regression    compile    vm1    compile    run1    tag5

    [Teardown]                                                                                                            Close All Browsers
    #Step 1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                                         sol_name=CONSIM_2205
    ...                                                                                                                   proj_name=CONSIM_2205
    ...                                                                                                                   content_type=AV3
    ...                                                                                                                   programming_type=Audio_Distribution
    #Step 2 - Add Logic Symbols , interlock, analog init, xsig, multiple serial send and toggle with device xpanel
    Add the Logic using the speedKey                                                                           @{LOGIC_LIST_COMPILE}
  
    Add Device                                                                                                 TSW-1070    0
    
    Check All Logics Are Present                                                                                          @{logic_name_list}
    
    # Step 3 - Add signal names in all logic and device
    Add signal names in all logic and device

    # Step 4 - Check 5 logic symbol program compilation with build context menu
    Check 5 logic symbol program compilation with build context menu                                                    project_name=CONSIM_2205
    
    # Step 5 - Check 5 logic symbol program compilation with rebuild context menu 
    Open Context Menu                                                                                                   ${TARGET_ELEMENT_ID}
    Sleep                                                                                                               3s 
    Wait Until Element Is Visible                                                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    ...                                                                                                                 timeout=5s
    Sleep                                                                                                               3s
    Click Element                                                                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep                                                                                                               3s
    
    Check 5 logic symbol program compilation with rebuild context menu                                                  project_name=CONSIM_2205

    
    # Step 6 - Check 5 logic symbol program compilation with f12
    compile the project Using ShortcutKeys                                                                              project_name=CONSIM_2205

    #Check EULA File Exists in the system
    Check EULA File Exists

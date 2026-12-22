*** Settings ***
Resource                                                                                                                                                                Resources/Helper/Helpers.robot
Library                                                                                                                                                                 SeleniumLibrary


*** Keywords ***

# ==============================================================================
# MRU SCREEN MENU KEYWORDS
# ==============================================================================

Enable Application Menu On Mac If Required
    [Documentation]                                                                                                                                                     On Mac, the application menu is not visible on MRU until a solution is opened.
    ...                                                                                                                                                                 Workaround: click Create New Solution to trigger menu initialization,
    ...                                                                                                                                                                 then press back to return to MRU. Windows is unaffected.
    ...                                                                                                                                                                 Bug Reference: CONSIM-6380
    ${os_name}=                                                                                                                                                         Get Operating System Name
    IF    '${os_name}' == 'Darwin'                                                                  
        Log                                                                                                                                                             KNOWN BUG (CONSIM-6380): On Mac, application menu is not visible on MRU until a solution is opened. Applying workaround â€” clicking Create New Solution and navigating back.    level=WARN
        Wait Until Element Is Visible                                                                                                                                   xpath:${CCIDE_Locators}[solution_create][create_new_solution]    timeout=10s
        Click Element                                                                                                                                                   xpath:${CCIDE_Locators}[solution_create][create_new_solution]
        Sleep                                                                                                                                                           2s
        Wait Until Element Is Visible                                                                                                                                   xpath:${CCIDE_Locators}[solution_create][back]    timeout=10s
        Click Element                                                                                                                                                   xpath:${CCIDE_Locators}[solution_create][back]
        Sleep                                                                                                                                                           2s
    END                                                                    
                                                                    
Verify File Menu On MRU                                                                 
    [Documentation]                                                                                                                                                     Opens File menu on MRU screen and verifies visible items.
    ...                                                                                                                                                                 Save is disabled â€” no solution is open.
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][open]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][save]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][save_all]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][add][add_link]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][open_recent]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][exit]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][save_disabled]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Edit Menu On MRU                                                                                                                                     
    [Documentation]                                                                                                                                                     Opens Edit menu on MRU screen and verifies only Copy and Paste are visible,
    ...                                                                                                                                                                 both disabled â€” no solution open.
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][copy_disabled]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][copy_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][paste_disabled]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Build Menu Disabled On MRU                                                                   
    [Documentation]                                                                                                                                                     Verifies Build menu is disabled on MRU â€” does not click it.
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][build_disabled]
                                                                    
Verify View Menu On MRU                                                                 
    [Documentation]                                                                                                                                                     Opens View menu on MRU and verifies common items.
    ...                                                                                                                                                                 SIMPL-specific items (Devices, Programming, Signal Routing) should NOT be present.
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][solution_explorer]                                                                                                          timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][build_output]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][properties]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][show_logs]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][devices]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][programming]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][signal_routing]
    SeleniumLibrary.Press Keys                                                                                                                                          None                                                                                                                                                            ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Tools Menu On MRU                                                                    
    [Documentation]                                                                                                                                                     Opens Tools menu on MRU and verifies only Options is visible.
    ...                                                                                                                                                                 Join Manager and Open Theme Editor are UI-only â€” should NOT appear.
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][tools_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][options]    timeout=5s
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][join_manager]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][open_theme_editor]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Help Menu On MRU                                                                 
    [Documentation]                                                                                                                                                     Opens Help menu on MRU and verifies all items are visible.
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][help][help_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][help][view_help]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][help][check_for_updates]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][help][about]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
                                                                    
# ==============================================================================                                                                    
# SIMPL PROJECT CONTEXT MENU KEYWORDS                                                                   
# ==============================================================================                                                                    
                                                                    
Verify File Menu When Focus On SIMPL Project                                                                    
    [Documentation]                                                                                                                                                     Sets focus to SIMPL Program, opens File menu and verifies items.
    ...                                                                                                                                                                 Import and Export remain disabled in SIMPL context.
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]    timeout=10s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    Sleep                                                                                                                                                               2s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][open]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][save]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][save_all]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][add][add_link]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][open_recent]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][exit]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][import_project_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][export_project_disabled]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Edit Menu When Focus On SIMPL Project                                                                    
    [Documentation]                                                                                                                                                     Opens Edit menu in SIMPL context and verifies all items are visible and disabled.
    ...                                                                                                                                                                 No symbol selected â€” all items visible but greyed out.
    ...                                                                                                                                                                 SIMPL-specific items like Find Symbol should be present.
    ...                                                                                                                                                                 UI-only items should NOT be present.
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][edit_link]    timeout=3s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][undo_disabled]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][undo_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][redo_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][cut_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][copy_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][paste_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][find_next_symbol_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][paste_special_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][auto_incr_first_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][auto_incr_last_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][auto_decr_last_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][auto_decr_first_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][input_to_output_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][add_suffix_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][add_prefix_disabled]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Build Menu When Focus On SIMPL Project                                                                   
    [Documentation]                                                                                                                                                     Opens Build menu in SIMPL context and verifies all build options are visible.
    ...                                                                                                                                                                 Cancel Build should be disabled (no build in progress).
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][build][build_link]    timeout=3s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][build][build_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][build][build_the_solution]    timeout=3s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][build_the_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][rebuild_the_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][clean_the_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][clean_the_solution_all]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][build_current_project]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][rebuild_the_current_project]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][clean_current_project]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][clean_current_project_all]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][cancel_build_disable]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify View Menu When Focus On SIMPL Project                                                                    
    [Documentation]                                                                                                                                                     Opens View menu in SIMPL context and verifies SIMPL-specific items are visible.
    ...                                                                                                                                                                 Layer Manager and Block Manager are UI-only â€” should NOT appear.
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][view_link]    timeout=3s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][solution_explorer]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][build_output]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][properties]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][show_logs]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][devices]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][programming]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][signal_routing]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][menu_vertical]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][menu_horizontal]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_vertical]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][tile_horizontal][auto_tile_horizontal]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][layer_manager]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][block_manager]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Tools And Help Menu When Focus On SIMPL Project                                                                  
    [Documentation]                                                                                                                                                     Opens Tools and Help menus in SIMPL context.
    ...                                                                                                                                                                 Tools: Only Options visible â€” Join Manager and Open Theme Editor are UI-only.
    ...                                                                                                                                                                 Help: All items visible and enabled.
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][tools_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][options]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Tools][options]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][join_manager]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][open_theme_editor]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][help][help_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][help][view_help]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][help][check_for_updates]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][help][about]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
                                                                    
# ==============================================================================                                                                    
# UI PROJECT CONTEXT MENU KEYWORDS                                                                  
# ==============================================================================                                                                    
                                                                    
Verify File Menu When Focus On UI Project                                                                   
    [Documentation]                                                                                                                                                     Sets focus to UI Project, opens File menu and verifies items.
    ...                                                                                                                                                                 Import and Export remain disabled in UI context.
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[solution_explorer][details][UI_Project_title]    timeout=30s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[solution_explorer][details][UI_Project_title]
    Sleep                                                                                                                                                               2s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][file][file_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][file][file_hover][new_solution]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][open]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][save]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][save_all]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][add][add_link]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][open_recent]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][close_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][exit]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][import_project]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][file][file_hover][export_project]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Edit Menu When Focus On UI Project                                                                   
    [Documentation]                                                                                                                                                     Opens Edit menu in UI context and verifies all items are visible and disabled.
    ...                                                                                                                                                                 SIMPL-specific items (Find Symbol, Auto Increment etc.) should NOT be present.
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][edit_link]    timeout=3s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][undo_disabled]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][undo_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][redo_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][cut_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][copy_disabled]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Edit][paste_disabled]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][find_symbol_in_program]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][find_next_symbol_in_program]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][auto_incr_first]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][auto_incr_last]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][auto_decr_first]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][auto_decr_last]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][input_to_output]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][add_suffix]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Edit][add_prefix]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Build Menu When Focus On UI Project                                                                  
    [Documentation]                                                                                                                                                     Opens Build menu in UI context and verifies all build options are visible.
    ...                                                                                                                                                                 Same build options as SIMPL context â€” Build menu is shared.
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][build][build_link]    timeout=3s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][build][build_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][build][build_the_solution]    timeout=3s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][build_the_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][rebuild_the_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][clean_the_solution]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][clean_the_solution_all]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][build_current_project]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][rebuild_the_current_project]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][clean_current_project]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][clean_current_project_all]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][build][cancel_build_disable]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify View Menu When Focus On UI Project                                                                   
    [Documentation]                                                                                                                                                     Opens View menu in UI context and verifies UI-specific items are visible.
    ...                                                                                                                                                                 Layer Manager and Block Manager are UI-only â€” should be present.
    ...                                                                                                                                                                 SIMPL-specific items (Devices, Programming, Signal Routing) should NOT appear.
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][view_link]    timeout=3s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][solution_explorer]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][build_output]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][properties]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][show_logs]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][layer_manager]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][view][block_manager]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][devices]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][programming]
    Element Should Not Be Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][view][signal_routing]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
                                                                    
Verify Tools And Help Menu When Focus On UI Project                                                                 
    [Documentation]                                                                                                                                                     Opens Tools and Help menus in UI context.
    ...                                                                                                                                                                 Tools: Options, Join Manager, and Open Theme Editor should all be visible.
    ...                                                                                                                                                                 Help: All items visible and enabled.
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][tools_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][Tools][options]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Tools][options]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Tools][join_manager]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][Tools][open_theme_editor]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s
    Click Element                                                                                                                                                       xpath:${CCIDE_Locators}[menu][help][help_link]
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[menu][help][view_help]    timeout=5s
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][help][check_for_updates]
    Element Should Be Visible                                                                                                                                           xpath:${CCIDE_Locators}[menu][help][about]
    SeleniumLibrary.Press Keys                                                                                                                                          None    ESCAPE
    Sleep                                                                                                                                                               1s

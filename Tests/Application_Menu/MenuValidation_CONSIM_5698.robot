*** Settings ***
Resource                                                                                                                                                                Resources/Keywords/MenuValidation.robot
Resource                                                                                                                                                                Resources/Helper/Helpers.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                                                                                                       DIN-AP4
${SOLUTION_NAME}                                                                                                                                                        CONSIM_5698
${PROJECT_NAME}                                                                                                                                                         CONSIM_5698_Project
${programming_tag}                                                                                                                                                      Main
${UI_PROJECT_NAME}                                                                                                                                                      UI1
                                                                    
                                                                    
*** Test Cases ***                                                                  
Menu Validation On MRU And SIMPL And UI Context                                                                 
                                                                    
    [Documentation]                                                                                                                                                     CONSIM-5698: Validates application menus on MRU screen, SIMPL project context,
    ...                                                                                                                                                                 and UI project context. Verifies context-aware menu items and disabled states.
    [Tags]                                                                                                                                                              regression    application_menu    vm2    run1    tag4
    [Teardown]                                                                                                                                                          Close All Browsers
                                                                    
    # Step 1 - Launch app on MRU screen                                                                 
    Launch CCIDE Application                                                                    
    Enable Application Menu On Mac If Required                                                                  
                                                                    
    # Step 2 - Verify File menu on MRU                                 c:\Users\sathwik.cm\Downloads\CONSIM-5679.csv                                 
    Verify File Menu On MRU                                                                 
                                                                    
    # Step 3 - Verify Edit menu on MRU                                                                  
    Verify Edit Menu On MRU                                                                 
                                                                    
    # Step 4 - Verify Build menu disabled on MRU                                                                    
    Verify Build Menu Disabled On MRU                                                                   
                                                                    
    # Step 5 - Verify View menu on MRU                                                                  
    Verify View Menu On MRU                                                                 
                                                                    
    # Step 6 - Verify Tools menu on MRU                                                                 
    Verify Tools Menu On MRU                                                                    
                                                                    
    # Step 7 - Verify Help menu on MRU                                                                  
    Verify Help Menu On MRU                                                                 
                                                                    
    # Step 8 - Create solution with SIMPL + UI project                                                                  
    Custom Create SIMPLE Solution                                                                                                                                       ${SOLUTION_NAME}
    ...                                                                                                                                                                 ${PROJECT_NAME}
    ...                                                                                                                                                                 ${CONTROL_SYSTEM}
    ...                                                                                                                                                                 ${programming_tag}
    # Run Custom Add UI Project and ignore its internal 10s timeout Ã¢â‚¬â€ we wait with our own extended t                                                                   imeout below
    Run Keyword And Ignore Error                                                                                                                                        Custom Add UI Project    ${UI_PROJECT_NAME}
    Wait Until Element Is Visible                                                                                                                                       xpath:${CCIDE_Locators}[solution_explorer][details][UI_Project_title]    timeout=30s

    # Step 9 - Verify File menu in SIMPL context
    Verify File Menu When Focus On SIMPL Project

    # Step 10 - Verify Edit menu in SIMPL context
    Verify Edit Menu When Focus On SIMPL Project

    # Step 11 - Verify Build menu in SIMPL context
    Verify Build Menu When Focus On SIMPL Project

    # Step 12 - Verify View menu in SIMPL context
    Verify View Menu When Focus On SIMPL Project

    # Step 13 - Verify Tools and Help menus in SIMPL context
    Verify Tools And Help Menu When Focus On SIMPL Project

    # Step 14 - Verify File menu in UI context
    Verify File Menu When Focus On UI Project

    # Step 15 - Verify Edit menu in UI context
    Verify Edit Menu When Focus On UI Project

    # Step 16 - Verify Build menu in UI context
    Verify Build Menu When Focus On UI Project

    # Step 17 - Verify View menu in UI context
    Verify View Menu When Focus On UI Project

    # Step 18 - Verify Tools and Help menus in UI context
    Verify Tools And Help Menu When Focus On UI Project

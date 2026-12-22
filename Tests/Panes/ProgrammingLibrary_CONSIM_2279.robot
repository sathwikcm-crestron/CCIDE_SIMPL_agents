*** Settings ***
Resource                                                              Resources/Keywords/ProgrammingLibrary.robot


*** Variables ***
${CONTROL_SYSTEM}                                                     MC4
${SOLUTION_NAME}                                                      CONSIM_2279
${PROJECT_NAME}                                                       CONSIM_2279
${FOLDER}                                                             FOLDER_A
${LOGIC}                                                              Analog Buffer
${MODULE}                                                             12-button Numeric Keypad v1.1 (cm)
${MODULE_SEARCH}                                                      Adagio (AADS) 12
${MODULE_RESULT}                                                      Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
${PROGRAMMING_NODE}                                                   //div[@id='Programming' and contains(@class,'project-workspace-item')]


*** Test Cases ***
Programming Library Validation
    [Documentation]                                                       Programming library: adding Toggle to the Programming node and into a folder, All/Category views, Logic/Modules
    ...                                                                   radio, logic and module search in both views, dragging logic and module symbols into and out of a folder in the
    ...                                                                   Programming tree, and undocking, closing and reopening the library pane from the View menu.

    [Tags]                                                                regression    panes    vm2    run3    tag4

    [Teardown]                                                            Close All Browsers

    Launch CCIDE Application
    Custom Create SIMPLE Solution                                         sol_name=${SOLUTION_NAME}
    ...                                                                   proj_name=${PROJECT_NAME}
    ...                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                   programming_type=Audio_Distribution
    Open Logic View

    #Step 1 - Double click a logic symbol (Toggle) in the Programming library: it is added under the Programming node.
    Add Symbol From Library                                               Toggle    ${PROGRAMMING_NODE}
    Symbol Should Be Under Programming Node                               Toggle
    No Error Notification Should Be Shown

    #Step 2 - Double click Toggle after selecting a folder: it is added inside the folder, which is expanded and shows the symbol.
    Add Folder Using ALT+S                                                host_name=Programming
    Rename/Comment New Subsystems                                         name=${FOLDER}
    ${folder_node}=    Folder Node                                        ${FOLDER}
    Add Symbol From Library                                               Toggle    ${folder_node}
    Symbol Should Be In Folder                                            Toggle    ${FOLDER}
    No Error Notification Should Be Shown

    #Step 3 - All / Category views: logics are listed in full or grouped by category.
    Select Library Type                                                   Logic
    Select Library View                                                   All
    Library Should Show                                                   ${LOGIC}    Analog Compare
    Select Library View                                                   Category
    Library Should Show                                                   Memory    Analog Operations
    Library Should Not Show                                               ${LOGIC}

    #Step 4 - Toggle between Logic and Modules radio buttons.
    Select Library Type                                                   Modules
    Select Library View                                                   Category
    Library Should Show                                                   Adagio (AADS)    Crestron Device Drivers
    Select Library Type                                                   Logic
    Library Should Show                                                   Memory
    Library Should Not Show                                               Adagio (AADS)

    #Step 5 - Search for a logic, in the All and the Category views.
    FOR    ${view}    IN    All    Category
        Select Library View                                               ${view}
        Search Library                                                    Toggle
        Library Should Show                                               Toggle
        Library Should Not Show                                           ${LOGIC}
        Clear Library Search
    END

    #Step 6 - Search for a module, in the All and the Category views.
    Select Library Type                                                   Modules
    FOR    ${view}    IN    All    Category
        Select Library View                                               ${view}
        Search Library                                                    ${MODULE_SEARCH}
        Library Should Show                                               ${MODULE_RESULT}
        Clear Library Search
    END
    No Error Notification Should Be Shown

    #Step 7 - Drag logic and module symbols from the Programming node into the folder, then back to the Programming node.
    Add Symbol From Library                                               ${LOGIC}    ${PROGRAMMING_NODE}
    Add Symbol From Library                                               ${MODULE}    ${PROGRAMMING_NODE}    type=Modules
    Symbol Should Be Under Programming Node                               ${LOGIC}
    Symbol Should Be Under Programming Node                               ${MODULE}
    FOR    ${symbol}    IN    ${LOGIC}    ${MODULE}
        ${item}=    Tree Item                                             ${symbol}
        Drag Tree Item Onto Node                                          ${item}    ${folder_node}
        Symbol Should Be In Folder                                        ${symbol}    ${FOLDER}
    END
    FOR    ${symbol}    IN    ${LOGIC}    ${MODULE}
        ${item}=    Tree Item                                             ${symbol}
        Drag Tree Item Onto Node                                          ${item}    ${PROGRAMMING_NODE}
        Symbol Should Be Under Programming Node                           ${symbol}
        Symbol Should Not Be In Folder                                    ${symbol}    ${FOLDER}
    END
    No Error Notification Should Be Shown

    #Step 8 - Undock the Programming library from the default layout, close it, then reopen it from the View menu.
    Undock Programming Library
    Close Programming Library
    Open Programming Library From View Menu
    Select Library Type                                                   Logic
    Select Library View                                                   All
    Search Library                                                        Toggle
    Library Should Show                                                   Toggle

*** Settings ***

Resource                                                                                     Resources/Keywords/DragAndDropFolders.robot




*** Variables ***
@{logicLists}                                                                                JK Flip Flop    
...                                                                                          Interlock    
...                                                                                          Toggle
...                                                                                          Serial Send
...                                                                                          Analog Buffer
...                                                                                          Analog Preset
...                                                                                          Serial I/O





@{moduleLists}                                                                               AccuWater R116 (cm)    
...                                                                                          Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)    
...                                                                                          Adcom GTP-602 (cm)
...                                                                                          Animator v1.1 (cm)   






@{deviceLists}                                                                               TSW-1070    TSW-1070    TSW-1070    
@{controls}                                                                                  button    slider    toggle    textinput    signalgauge    widgetlist   
    

@{MODULE_NAMES}                                                                              12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                          12-button Numeric Keypad v1.1 (cm)
...                                                                                          1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)
...                                                                                          50 Button Sequencer v2 (cm)
...                                                                                          AAS Hardware Interface For Four Zones v1.3 (cm)


*** Test Cases ***

Drag And Drop Folders In Programming Tree

     [Tags]                                                                                   regression    programming    vm2    run2    tag4


    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project

    Custom Create SIMPLE Solution                                                            sol_name=DragNDrop
    ...                                                                                      proj_name=DragNDrop
    ...                                                                                      content_type=MC4
    ...                                                                                      programming_type=Audio_Distribution

   

    Sleep                                                                                    5s

    #Step 2 - Adding multiple logic symbols in folder (JK, IL, Toggle, SEND, ABUFFER, APRESET, STRINGIO).
    Adding multiple logic symbols in folder

    
    #Step 3 - Adding multiple modules symbols in folder (AccuWater R116, Adaigo, 12Button Numeric Keypad, Adcom GTP-602(cm), Animator v1.1(cm)).
    Adding multiple modules symbols in folder

    #Step 4 - Add folder target, and symbol PRESET
    Add folder target, and symbol PRESET
    

    # #Step 5 - Drag and drop on a symbol PRESET without pressing shift key
    Drag and drop on a symbol PRESET without pressing shift key
    
    #Step 6 - Drag and drop on a folder target without pressing shift key
    Drag and drop on a folder target without pressing shift key

    #Step 7 - Drag and drop a folder on programming node
    Drag and drop a folder on programming node

    #Step 8 - Try to drag and drop a folder on its child folder.
    Try to drag and drop a folder on its child folder

    #Step 9 - Create nesting of 10 folders, with name F1 to F10
    Create nesting of 10 folders, with name F1 to F10

    #Step 10 - Add random logic symbols to all folders
    Add random logic symbols to all folders

    #Step 11 - Drag and drop folder to 2nd level, on a folder and on a symbol
    Drag and drop folder to 2nd level, on a folder and on a symbol

    #Step 12 - Drag and drop folder to 5th level on a folder and on a folder
    Drag and drop folder to 5th level on a folder and on a folder

    #Step 13 - Drag and drop folder to 10th level on a folder and on a symbol
    Drag and drop folder to 10th level on a folder and on a symbol
   
    #Check EULA File Exists in the system
    Check EULA File Exists

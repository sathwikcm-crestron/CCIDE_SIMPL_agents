*** Settings ***
Resource                                                                                          Resources/Keywords/Solution.robot

*** Test Cases ***
Solution Project tree validation
    [Documentation]                                                                                   This test case will validate Solution Project validation

    [Tags]                                                                                            regression    programming    vm1    run3    tag2

    [Teardown]                                                                                        Close All Browsers

    #Step                                                                                             1- Create a new Construct program , select simpl program, Give control system, Program name details
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                     sol_name=solgsol
    ...                                                                                               proj_name=solgproj
    ...                                                                                               content_type=AV3
    ...                                                                                               programming_type=Audio_Distribution

    Close Solution

    #Step 2 - Check if SIMPL Program Option is available under Programmming Section
    Check if SIMPL Program Option is available under Programmming Section

    #Step 3 - Enter valid Solution Name Change Project Name
    Enter valid Solution Name Change Project Name

    #Step 4 - Click on any other project type and back to SIMPL Program
    Click on any other project type and back to SIMPL Program
    
    #Step 5 - Enter any other location
    Enter any other location

    #Step 6 - Enter valid control system or select one from combo
    Enter valid control system or select one from combo

    #Step 7 - Delete values entered in solution name or project name or location. 
    Delete values entered in solution name or project name or location. 

    #Step 8 - Click on UI Project, Zoom Room Control and then SIMPL Program
    Click on UI Project, Zoom Room Control and then SIMPL Program

    #Step 9 - Click on Back option and then on Create New Solution
    Click on Back option and then on Create New Solution

    #Step 10 -                                                                                        Close the solution and check in MRU for recently created SIMPL program
    Close the solution and check in MRU for recently created SIMPL program

    #Step 11 - Create another SIMPL Program with Put solution and project in the same location
    Create another SIMPL Program with Put solution and project in the same location

    #Step 12 - Verify Hardware Slots that are shown after expanding Hardware Slot
    ## TODO :
    # Verify Hardware Slots that are shown after expanding Hardware Slot

    #Step 13 - Check Programming Slot Logic can be added
    ## TODO :
    # Check Programming Slot Logic can be added

    #Step 14 - Add logic interlock, analog init, multiple serial send and xig
    Add logic interlock, analog init, multiple serial send and xig

    #Step 15 - Check signal edit for blank signal with single click of mouse
    # Check signal edit for blank signal with single click of mouse

    #Check EULA File Exists in the system
    Check EULA File Exists

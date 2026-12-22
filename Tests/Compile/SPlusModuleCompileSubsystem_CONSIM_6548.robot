*** Settings ***
Documentation    CONSIM-6548: SIMPL/SIMPL+ modules added by double click, drag & drop and speed key, moved into a
...              subsystem, routed to logic symbols, then an incomplete S+ module fails Clean+Build (F12) and the
...              corrected project builds an LPZ.
Resource    Resources/Keywords/SPlusCompile.robot


*** Variables ***
${CONTROL_SYSTEM}                    CP4
${SOLUTION_NAME}                     CONSIM_6548
${PROJECT_NAME}                      CONSIM_6548
${INCOMPLETE_SPLUS_MODULE}           Address Book Manager v1.0.0 (cm)
${DIGITAL_ROUTE_MODULE}              Adagio (AES) 12 Button Keypad Interface v2.3 (cm)
${ANALOG_ROUTE_MODULE}               Analog Increment with Variable Limits (cm)
${SERIAL_ROUTE_MODULE}               Generic CEC Display Control v1.3 (cm)


*** Test Cases ***
SPlus Module Compile With Subsystem And Logic Routing
    [Tags]    regression    compile    splus_compile    vm1    run1    tag6
    [Teardown]    Close All Browsers
    Reset SPC Routing State
    Launch CCIDE Application

    #Step 1 - Create a new SIMPL Project using CP4.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution

    #Step 2 - Verify both SIMPL and SIMPL+ filters are enabled in Programming Library.
    Verify SIMPL And SIMPL+ Module Filters Enabled

    #Step 3 - Add XM MLX-3 Interface, Adagio (AES) 12 Button Keypad and UFO-WPR-3ER AudioNet UI using Double Click.
    Add Modules    @{SPC_MODULES_GROUP_1}

    #Step 4 - Add Adagio (AMS-AIP) Theater v3.5, Adagio (AMS+AMS-AIP) v2.5 and Analog Increment with Variable Limits using Drag & Drop.
    Add SPC Modules Using Drag And Drop    @{SPC_MODULES_GROUP_2}

    #Step 5 - Add AppleHomeKit, Generic CEC Display Control, AudioMixer Parent Module Ethernet and AudioMixer Channel using Speed Key.
    Add SPC Modules Using Speed Key    @{SPC_MODULES_GROUP_3}

    #Step 6 - Verify all 10 modules are present in Programming Tree (no duplication or missing symbols).
    Verify SPC Symbols Present Once    @{SPC_MODULES}

    #Step 7 - Insert a Subsystem using Programming Tree context menu.
    ${subsystem_xpath}=    Insert SPC Subsystem

    #Step 8 - Move 5 modules into the newly created Subsystem.
    Move SPC Symbols Into Folder    ${subsystem_xpath}    @{SPC_MODULES}[0:5]
    Verify SPC Symbols Present Once    @{SPC_MODULES}

    #Step 9 - Open Detailed View for all modules and execute Ctrl+Shift+H.
    Generate SPC Signal Names    @{SPC_MODULES}

    #Step 10 - Verify signal status before routing: generated, unrouted signals are red.
    Verify SPC Signals Unrouted    @{SPC_MODULES}

    #Step 11 - Make all modules complete.
    Make SPC Symbols Complete    @{SPC_MODULES}

    #Step 12 - Add Memory Interlock logic symbol.
    #Step 13 - Add Serial Buffer logic symbol.
    #Step 14 - Add Analog to Digital logic symbol.
    FOR    ${logic}    IN    @{SPC_LOGICS}
        Add Logic using Double Click    ${logic}
        Verify SPC Symbols Present Once    ${logic}
    END

    #Step 15 - Create Digital, Analog and Serial routes between modules and logic symbols.
    Route Signal Using Copy and Paste    ${DIGITAL_ROUTE_MODULE}    O1L2    Memory Interlock    I1L1
    Route Signal Using Copy and Paste    ${ANALOG_ROUTE_MODULE}    O1L1    Analog To Digital    I1L1
    Route Signal Using Copy and Paste    ${SERIAL_ROUTE_MODULE}    O1L18    Serial Buffer    I1L2

    #Step 16 - Verify routed signals using Signal Routing (F2); both ends turn from red to black.
    Verify SPC Route    ${DIGITAL_ROUTE_MODULE}    O1L2    Memory Interlock    I1L1    Digital
    Verify SPC Route    ${ANALOG_ROUTE_MODULE}    O1L1    Analog To Digital    I1L1    Analog
    Verify SPC Route    ${SERIAL_ROUTE_MODULE}    O1L18    Serial Buffer    I1L2    Serial

    #Step 17 - Add an incomplete S+ module, Clean and Build using F12, verify the compiler error, complete the module and rebuild.
    Make SPC Symbols Complete    @{SPC_LOGICS}
    Add Modules    ${INCOMPLETE_SPLUS_MODULE}
    Verify SPC Symbol Incomplete    ${INCOMPLETE_SPLUS_MODULE}
    ${since}=    Prepare SPC Build
    Press SPC Build Shortcut
    ${output}=    Wait For SPC Build To Finish    Press SPC Build Shortcut
    Verify SPC Build Failed Without LPZ    ${since}    ${output}

    Make SPC Symbols Complete    ${INCOMPLETE_SPLUS_MODULE}
    ${since}=    Prepare SPC Build
    Press SPC Build Shortcut
    ${output}=    Wait For SPC Build To Finish    Press SPC Build Shortcut
    Verify SPC Build Succeeded    ${since}    ${output}

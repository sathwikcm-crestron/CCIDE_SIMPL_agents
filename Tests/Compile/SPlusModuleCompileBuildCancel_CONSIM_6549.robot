*** Settings ***
Documentation    CONSIM-6549: 10 modules routed to Ethernet, Cresnet, DM, BACnet and XiO Cloud devices; a toolbar Build
...              is cancelled from Build > Cancel Build and the following toolbar Build produces an LPZ.
Resource    Resources/Keywords/SPlusCompile.robot


*** Variables ***
${CONTROL_SYSTEM}                    CP4
${SOLUTION_NAME}                     CONSIM_6549
${PROJECT_NAME}                      CONSIM_6549
${DIGITAL_ROUTE_MODULE}              Adagio (AES) 12 Button Keypad Interface v2.3 (cm)
${ANALOG_ROUTE_MODULE}               Analog Increment with Variable Limits (cm)
${SERIAL_ROUTE_MODULE}               Generic CEC Display Control v1.3 (cm)


*** Test Cases ***
SPlus Module Compile With Devices And Build Cancel
    [Tags]    regression    compile    splus_compile    vm1    run3    tag4
    [Teardown]    Close All Browsers
    Reset SPC Routing State
    Launch CCIDE Application

    #Step 1 - Create a new SIMPL Project using CP4.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution

    #Step 2 - Add the 10 modules.
    Add Modules    @{SPC_MODULES}
    Verify SPC Symbols Present Once    @{SPC_MODULES}

    #Step 3 - Open Detailed View and execute Ctrl+Shift+H for all modules.
    Generate SPC Signal Names    @{SPC_MODULES}

    #Step 4 - Make all modules complete.
    Make SPC Symbols Complete    @{SPC_MODULES}

    #Step 5 - Add Ethernet devices: TST-1080, TSW-1070, Crestron One and XPanel 3.0 HTML5.
    Add Devices    @{SPC_ETHERNET_DEVICES}

    #Step 6 - Add Cresnet devices: C2N-CBD-E, AAE and C2N-SSC-2.
    Add Devices    @{SPC_CRESNET_DEVICES}

    #Step 7 - Add DM-MD16x16 with DMC-4K-C, DMC-4K-C-DSP, DM-TX-200-C-2G, DM-TX-201-C, DM-TX-4KZ-100-C-1G and DM-TX-4K-202-C.
    Add SPC DM Switcher With Cards And Endpoints    ${SPC_DM_SWITCHER}    ${SPC_DM_CARDS}    ${SPC_DM_ENDPOINTS}

    #Step 8 - Add BACnet v1.0 and C2I-REMOTE-BACNET-DEVICE v1.0.
    Add SPC BACnet Devices

    #Step 9 - Add Xio-Cloud-Room device.
    Add SPC XiO Cloud Room
    Generate SPC Signal Names    ${SPC_XIO_TREE_NAME}

    #Step 10 - Verify device and module signals before routing: unrouted signals are red.
    Verify SPC Signals Unrouted    @{SPC_MODULES}    @{SPC_ETHERNET_DEVICES}    @{SPC_CRESNET_DEVICES}
    Click On Save in ToolBar Menu

    #Step 11 - Create Digital route between modules and Ethernet devices.
    Route Signal Using Copy and Paste    ${DIGITAL_ROUTE_MODULE}    I1L1    TSW-1070    O1L1

    #Step 12 - Create Analog route between modules and Cresnet devices.
    Route Signal Using Copy and Paste    ${ANALOG_ROUTE_MODULE}    O1L1    C2N-SSC-2    I2L1

    #Step 13 - Create Serial route between modules and Ethernet devices.
    Route Signal Using Copy and Paste    ${SERIAL_ROUTE_MODULE}    O1L18    DMC-4K-C-DSP Advanced    I3L119

    #Step 14 - Create routes between modules and DM devices.
    Route Signal Using Copy and Paste    ${ANALOG_ROUTE_MODULE}    O1L1    DM-TX-200-C-2G    I2L3
   
    #Step 15 - Create routes between modules and BACnet and Xio-Cloud devices.
    Route Signal Using Copy and Paste    XiO Cloud Room    I1L2    C2I-REMOTE-BACNET-DEVICE v1.0    O1L1   
   
    #Step 16 - Verify routing using Signal Routing (F2) and validate signal colors.
    Verify SPC Route    ${DIGITAL_ROUTE_MODULE}    I1L1    TSW-1070    O1L1    Digital
    Verify SPC Route    ${ANALOG_ROUTE_MODULE}    O1L1    C2N-SSC-2    I2L1    Analog
    Verify SPC Route    ${SERIAL_ROUTE_MODULE}    O1L18    DMC-4K-C-DSP Advanced    I3L119    Serial
    Verify SPC Route    ${ANALOG_ROUTE_MODULE}    O1L1    DM-TX-200-C-2G    I2L3    Analog
    Verify SPC Route    XiO Cloud Room    I1L2    C2I-REMOTE-BACNET-DEVICE v1.0    O1L1    Digital

    #Step 17 - Start compilation using Toolbar Build and cancel it using Build > Cancel Build.
    Make All SPC Symbols Complete
    Start And Cancel SPC Build From Toolbar

    #Step 18 -Perform Toolbar Build again after cancellation.: LPZ generated, no errors in Compiler Output and 
    # Dev Console (warnings are accepted).
    Build SPC Project From Toolbar

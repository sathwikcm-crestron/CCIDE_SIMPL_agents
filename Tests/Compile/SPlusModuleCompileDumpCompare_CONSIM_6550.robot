*** Settings ***
Documentation    CONSIM-6550: devices, logic symbols and modules wired in Digital/Analog/Serial routing chains and built
...              from Solution Explorer. Steps 18-19 (SIMPL Windows project and Dump Utility comparison) are not automated.
Resource    Resources/Keywords/SPlusCompile.robot


*** Variables ***
${CONTROL_SYSTEM}                    CP4
${SOLUTION_NAME}                     CONSIM_6550
${PROJECT_NAME}                      CONSIM_6550
${DIGITAL_ROUTE_MODULE}              Adagio (AES) 12 Button Keypad Interface v2.3 (cm)
${ANALOG_ROUTE_MODULE}               Analog Increment with Variable Limits (cm)
${SERIAL_ROUTE_MODULE}               Generic CEC Display Control v1.3 (cm)


*** Test Cases ***
SPlus Module Compile Routing Chain And Dump Compare
    [Tags]    regression    compile    splus_compile    vm1    run4    tag5
    [Teardown]    Close All Browsers
    Reset SPC Routing State
    Launch CCIDE Application

    #Step 1 - Create a new SIMPL Project using CP4 in Construct SIMPL.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution

    #Step 2 - Add the 10 modules.
    Add Modules    @{SPC_MODULES}
    Verify SPC Symbols Present Once    @{SPC_MODULES}

    #Step 3 - Open Detailed View and execute Ctrl+Shift+H.
    Generate SPC Signal Names    @{SPC_MODULES}

    #Step 4 - Make all modules complete.
    Make SPC Symbols Complete    @{SPC_MODULES}

    #Step 5 - Add Ethernet devices: TST-1080, TSW-1070, Crestron One and XPanel 3.0 HTML5.
    Add Devices    @{SPC_ETHERNET_DEVICES}

    #Step 6 - Add Cresnet devices: C2N-CBD-E, AAE and C2N-SSC-2.
    Add Devices    @{SPC_CRESNET_DEVICES}

    #Step 7 - Add DM-MD16x16 with DMC cards and endpoints.
    Add SPC DM Switcher With Cards And Endpoints    ${SPC_DM_SWITCHER}    ${SPC_DM_CARDS}    ${SPC_DM_ENDPOINTS}

    #Step 8 - Add BACnet v1.0 and C2I-REMOTE-BACNET-DEVICE v1.0.
    Add SPC BACnet Devices

    #Step 9 - Add Xio-Cloud-Room device.
    Add SPC XiO Cloud Room

    #Step 10 - Add Memory Interlock logic symbol.
    #Step 11 - Add Serial Buffer logic symbol.
    #Step 12 - Add Analog to Digital logic symbol.
    FOR    ${logic}    IN    @{SPC_LOGICS}
        Add Logic using Double Click    ${logic}
        Verify SPC Symbols Present Once    ${logic}
    END

    #Step 13 - Verify signal status before routing: unrouted signals are red.
    Verify SPC Signals Unrouted    @{SPC_MODULES}
    # Logic symbols need signal names to be copied into the chain.
    Generate SPC Signal Names    ${SPC_LOGICS}[0]

    #Step 14 - Create Digital routing chain: TSW-1070 -> Memory Interlock -> module.
    Route Signal Using Copy and Paste    ${SPC_LOGICS}[0]    I1L1    TSW-1070    O1L1
    Route Signal Using Copy and Paste    ${DIGITAL_ROUTE_MODULE}    I1L1    ${SPC_LOGICS}[0]    O1L1

    #Step 15 - Create Analog routing chain: module -> Analog To Digital and C2N-SSC-2.
    Route Signal Using Copy and Paste    ${ANALOG_ROUTE_MODULE}    O1L1    ${SPC_LOGICS}[2]    I1L1
    Route Signal Using Copy and Paste    ${ANALOG_ROUTE_MODULE}    O1L1    C2N-SSC-2    I2L1

    #Step 16 - Create Serial routing chain: module -> Serial Buffer and DMC-4K-C-DSP Advanced, and verify Signal Routing (F2).
    Route Signal Using Copy and Paste    ${SERIAL_ROUTE_MODULE}    O1L18    ${SPC_LOGICS}[1]    I1L2
    Route Signal Using Copy and Paste    ${SERIAL_ROUTE_MODULE}    O1L18    DMC-4K-C-DSP Advanced    I3L119
    Verify SPC Route    ${SPC_LOGICS}[0]    I1L1    TSW-1070    O1L1    Digital
    Verify SPC Route    ${DIGITAL_ROUTE_MODULE}    I1L1    ${SPC_LOGICS}[0]    O1L1    Digital
    Verify SPC Route    ${ANALOG_ROUTE_MODULE}    O1L1    ${SPC_LOGICS}[2]    I1L1    Analog
    Verify SPC Route    ${ANALOG_ROUTE_MODULE}    O1L1    C2N-SSC-2    I2L1    Analog
    Verify SPC Route    ${SERIAL_ROUTE_MODULE}    O1L18    ${SPC_LOGICS}[1]    I1L2    Serial
    Verify SPC Route    ${SERIAL_ROUTE_MODULE}    O1L18    DMC-4K-C-DSP Advanced    I3L119    Serial

    #Step 17 - Build project using Solution Explorer > Build Project: LPZ generated, no errors.
    Make SPC Symbols Complete    @{SPC_LOGICS}
    Make All SPC Symbols Complete
    Build SPC Project From Solution Explorer

    #Step 18 - Recreate the identical project in SIMPL Windows (same modules, devices, logic symbols, signal names,
    # routing and IDs); SIMPL Windows project should be created and compilation succeeds.

    #Step 19 - Use SIMPL Windows LPZ and Construct SIMPL LPZ compare using Dump Utility.

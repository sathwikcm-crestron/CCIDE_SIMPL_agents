*** Settings ***
Documentation    CONSIM-6551: a Construct SIMPL project with the 10 modules and an Analog To Digital symbol is routed and
...              built; its LPZ is the baseline for comparing against the imported legacy SIMPL Windows project.
...              Steps 9-10 (legacy import and Dump Utility comparison) wait for the legacy project to be provided.
Resource    Resources/Keywords/SPlusCompile.robot


*** Variables ***
${CONTROL_SYSTEM}                    CP4
${SOLUTION_NAME}                     CONSIM_6551
${PROJECT_NAME}                      CONSIM_6551
${ANALOG_ROUTE_MODULE}               Analog Increment with Variable Limits (cm)
${DIGITAL_ROUTE_MODULE}              Adagio (AES) 12 Button Keypad Interface v2.3 (cm)


*** Test Cases ***
Legacy SPlus Module Project Import Compile And Dump Compare
    [Tags]    regression    compile    splus_compile    vm1    run2    tag3
    [Teardown]    Close All Browsers
    Reset SPC Routing State
    Launch CCIDE Application

    #Step 1 - Create a legacy SIMPL project.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution

    #Step 2 - Add the 10 modules.
    Add Modules    @{SPC_MODULES}
    Verify SPC Symbols Present Once    @{SPC_MODULES}

    #Step 3 - Add Analog to Digital logic symbol.
    Add Logic using Double Click    ${SPC_LOGICS}[2]
    Verify SPC Symbols Present Once    ${SPC_LOGICS}[2]

    #Step 4 - Verify signal status before routing: all unrouted signals display red.
    # Signals need names before their route status can be shown.
    Generate SPC Signal Names    @{SPC_MODULES}
    Verify SPC Signals Unrouted    @{SPC_MODULES}

    #Step 5 - Create Digital routing chain between logic symbols and modules.
    Route Signal Using Copy and Paste    ${DIGITAL_ROUTE_MODULE}    I1L1    ${SPC_LOGICS}[2]    O1L1

    #Step 6 - Create Analog routing chain between modules and logic symbols.
    Route Signal Using Copy and Paste    ${ANALOG_ROUTE_MODULE}    O1L1    ${SPC_LOGICS}[2]    I1L1

    #Step 7 - Create Serial routing chain and verify Signal Routing (F2): routed signals turn black at both ends.
    # No serial module input pin is known yet, so the serial route picks the first free module pins.
    Route SPC Signal    ${SPC_MODULES}    ${SPC_MODULES}    ${SPC_SERIAL}
    Verify SPC Route    ${DIGITAL_ROUTE_MODULE}    I1L1    ${SPC_LOGICS}[2]    O1L1    Digital
    Verify SPC Route    ${ANALOG_ROUTE_MODULE}    O1L1    ${SPC_LOGICS}[2]    I1L1    Analog
    Verify All SPC Routes

    #Step 8 - Build project using Solution Explorer > Build Project: LPZ generated, no errors.
    Make SPC Symbols Complete    @{SPC_MODULES}    ${SPC_LOGICS}[2]
    ${construct_lpz}=    Build SPC Project From Solution Explorer
    Log    Construct SIMPL LPZ for the Step 10 comparison: ${construct_lpz}    console=yes

    #Step 9 - Import legacy SIMPL project to Construct SIMPL.

    #Step 10 - Use SIMPL Windows LPZ and Construct SIMPL LPZ compare using Dump Utility.

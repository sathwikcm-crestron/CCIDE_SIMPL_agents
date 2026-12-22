*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_26
${PROJECT_NAME}                                                                              AGT_853_26
# Stand-in device (decision): "Analog Photo Sensor" is not in the SDK of 2.7552.39; the 1-port analog devices of the
# Third-Party library are 'Photocell (Analog Voltage)' and 'Generic analog input (Analog Input Control)'.
${PHOTO_SENSOR}                                                                              Photocell (Analog Voltage)
${ANALOG_INPUT}                                                                              Generic analog input (Analog Input Control)
# Tree name = '(Generic) <library name>'.
${PHOTO_SENSOR_ON_PORT}                                                                      (Generic) Photocell (Analog Voltage)
${PHOTO_PREFIX}                                                                              Photo_
# Excel "Slot-04 Versiport n" = CP4N 'Slot-04: I/O Ports' Port-0n.
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
${IO_PORTS_SYMBOL}                                                                           I/O Ports
# I/O Ports symbol joins of Versiport 1 (no di/an joins in the app, N-6): analog join MinChange1, digital output join i1.
${ANALOG_JOIN}                                                                               MinChange1
${DIGITAL_JOIN}                                                                              i1


*** Test Cases ***
Analog IO Module Signal Routing To Versiport Analog Join
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Solution open with CP4N processor; Slot-04 (Versiport) empty.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0

    # Setup - Open Device Library filtered to Third-Party Analog IO devices.
    Select Device Library Source                                                             ThirdParty

    #Step 2 - Locate a 1-Port Analog IO device (e.g., Analog Photo Sensor) in the Device Library.
    # (Listed = the Relay/IO entry with the hardware port icon; library entries are draggable.)
    Device Should Be Listed In Library                                                       ${PHOTO_SENSOR}    ThirdParty
    Device Should Be Listed In Library                                                       ${ANALOG_INPUT}    ThirdParty
    Library Device Should Show Hardware Port Icon                                            ${PHOTO_SENSOR}    ThirdParty

    #Step 3 - Drag and drop the device directly onto Versiport 1 in Slot-04.
    # (Red border = class 'cant-drop' on the target row.)
    ${io_port_1}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${PHOTO_SENSOR}    ${io_port_1}
    # By design (confirmed by user, 7 Dec): analog IO devices are not supported on CP4N I/O Ports (old code, to be disabled) - the drop is rejected.
    Target Border Should Be                                                                  ${io_port_1}    cant-drop
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    01

    #Step 4 - In the "Enter Default Logic Signal Prefix" dialog, enter Photo_ and click OK.
    # Known issue: analog IO devices are rejected on CP4N (the drop of step 3 opened no prefix dialog, nothing is added)
    Run Keyword And Continue On Failure                                                      Handle Default Logic Prefix Dialog    ${PHOTO_PREFIX}    button=OK
    Run Keyword And Continue On Failure                                                      Device Should Be On Port    ${IO_PORTS_SLOT}    01    ${PHOTO_SENSOR_ON_PORT}
    Run Keyword And Continue On Failure                                                      Programming Module Count Should Be    1

    #Step 5 - Open the Programming View and inspect the Versiport Slot-04 symbol.
    # Known issue: analog IO devices are rejected on CP4N (no device, so no signal on the symbol)
    # (The CP4N I/O Ports symbol has no [an_in] joins (N-6): Excel "Analog Input 1 [an_in1]" = analog join MinChange1 of
    # Versiport 1.)
    Open Slot Symbol Detail View                                                             ${IO_PORTS_SLOT}    ${IO_PORTS_SYMBOL}
    Run Keyword And Continue On Failure                                                      Join Should Show Signal    ${IO_PORTS_SYMBOL}    ${ANALOG_JOIN}    ${PHOTO_PREFIX}    match=starts

    #Step 6 - Inspect Digital Input 1 ([di1]) on the Slot-04 symbol.
    # Known issue: analog IO devices are rejected on CP4N (no device was added, so this check passes without proof)
    # (Excel "Digital Input 1 [di1]" = output join i1 of the I/O Ports symbol.)
    Run Keyword And Continue On Failure                                                      Join Should Be Empty    ${IO_PORTS_SYMBOL}    ${DIGITAL_JOIN}
    Close All Symbol Editors

    #Step 7 - Execute Project → Compile Solution.
    # (Make Complete is run on every module first, N-11; there is none when the analog device was rejected.)
    Compile And Verify Success                                                               ${PROJECT_NAME}

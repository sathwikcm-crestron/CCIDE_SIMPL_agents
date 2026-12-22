*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_30
${PROJECT_NAME}                                                                              AGT_853_30
# Stand-in devices (decision): Temperature Sensor and Door Sensor are not in the SDK of 2.7552.39.
${TEMPERATURE_SENSOR}                                                                        Generic analog input (Analog Input Control)
${DOOR_SENSOR}                                                                               Generic digital input (Digital Input Control)
# Tree name = '(Generic) <library name>'.
${DOOR_SENSOR_ON_PORT}                                                                       (Generic) Generic digital input (Digital Input Control)
# Module name.
${DIG_INPUT_MODULE}                                                                          dig_input_x1_v1.1 (cm)
${DOOR_PREFIX}                                                                               Door_
# Excel "Slot-04 Versiport 1" = CP4N 'Slot-04: I/O Ports' Port-01. Excel port mode property / value.
${IO_PORTS_SLOT}                                                                             Slot-04: I/O Ports
# Full address of the I/O Ports slot (default prefix = '<Full Address> <tree name>' on 2.7552.58).
${IO_PORTS_ADDRESS}                                                                          Slot-04
${PORT_MODE_PROPERTY}                                                                        Mode
${PORT_MODE_DIGITAL}                                                                         Digital Input
# A property every slot row shows in the Properties pane (General > Type, B4-12).
${SLOT_TYPE_PROPERTY}                                                                        Type


*** Test Cases ***
Versiport Mode Conflict Validation Digital Vs Analog
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Solution open with CP4N; Slot-04 available.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0
    Select Device Library Source                                                             ThirdParty
    Device Should Be Listed In Library                                                       ${TEMPERATURE_SENSOR}    ThirdParty
    Device Should Be Listed In Library                                                       ${DOOR_SENSOR}    ThirdParty

    # Setup - Configure Versiport 1 explicitly to Digital Input mode in port properties.
    # Known limitation – not possible: no Versiport mode property in this build (Properties of an empty I/O port are empty, B4-12).

    #Step 2 - Select Slot-04 → Versiport 1 and open its Property Grid. Ensure mode is set to Digital Input.
    Select Tree Row                                                                          ${IO_PORTS_SLOT}
    Property Grid Should Show Property                                                       ${SLOT_TYPE_PROPERTY}
    Select Port Row                                                                          ${IO_PORTS_SLOT}    01
    # By design (confirmed by user, 7 Dec): I/O ports have no Digital/Analog mode property (analog not supported on CP4N).
    Property Grid Should Not Show Property                                                   ${PORT_MODE_PROPERTY}

    #Step 3 - Drag an Analog IO device (Temperature Sensor) over Versiport 1.
    # Known limitation – not possible on CP4N (analog devices rejected): the analog device is rejected on every CP4N target, not because of a
    # port mode (N-4 / B4-7); the rejection the Excel expects (red border = class 'cant-drop') is checked.
    ${io_port_1}=                                                                            Get IO Relay Locator    empty_port_drop_target    parent=${IO_PORTS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${TEMPERATURE_SENSOR}    ${io_port_1}
    Target Border Should Be                                                                  ${io_port_1}    cant-drop

    #Step 4 - Release the mouse drop over Versiport 1.
    Drop Dragged Item
    Default Logic Prefix Dialog Should Not Be Shown
    Toast Should Not Be Shown
    Port Should Be Empty                                                                     ${IO_PORTS_SLOT}    01
    Port Device Count Should Be                                                              ${IO_PORTS_SLOT}    0
    Programming Module Count Should Be                                                       0

    #Step 5 - Drag a Digital IO device (Door Sensor) over Versiport 1 and drop it.
    # (Green border = class 'can-drop' on the target row.)
    Start Drag Of IO Relay Device Over Target                                                ${DOOR_SENSOR}    ${io_port_1}
    Target Border Should Be                                                                  ${io_port_1}    can-drop
    Drop Dragged Item
    # (2.7552.58: default prefix = '<Full Address> <tree name>', not the module name.)
    Default Logic Prefix Should Be                                                           ${IO_PORTS_ADDRESS}.Port-01 ${DOOR_SENSOR_ON_PORT}
    Handle Default Logic Prefix Dialog                                                       ${DOOR_PREFIX}    button=OK
    Device Should Be On Port                                                                 ${IO_PORTS_SLOT}    01    ${DOOR_SENSOR_ON_PORT}
    Programming Module Count Should Be                                                       1
    Module Count By Name Should Be                                                           ${DIG_INPUT_MODULE}    1

    #Step 6 - Compile Solution (F12).
    # (The dig_input module is already complete - Make Complete is skipped, B3-18; F12 with the toolbar Build as fallback,
    # N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}
    Build Output Should Show Module Count                                                    1

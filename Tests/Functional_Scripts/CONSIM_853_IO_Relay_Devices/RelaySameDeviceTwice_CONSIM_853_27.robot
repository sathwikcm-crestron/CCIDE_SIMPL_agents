*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_27
${PROJECT_NAME}                                                                              AGT_853_27
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
# Tree name = '(Generic) <library name>'.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
# Module name = default prefix in the dialog; the module join that gets the default-logic signal.
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${MODULE_JOIN}                                                                               Relay_State
# Default prefix + '_A<n>' (spaces become '_', B4-9).
${RELAY_1_SIGNAL}                                                                            Generic_Relay_Control_(x1)_(cm)_A1
${RELAY_2_SIGNAL}                                                                            Generic_Relay_Control_(x1)_(cm)_A2
# Excel "Slot-03 Relay n" = CP4N 'Slot-05: Relays' Port-0n.
${RELAYS_SLOT}                                                                               Slot-05: Relays
${RELAYS_SYMBOL}                                                                             Relays


*** Test Cases ***
Multiple Instances Of The Same Device
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Solution open with CP4N; Slot-03 has Relay 1 and Relay 2 free.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    02

    # Setup - Third-Party Device Library contains 1-Relay device (Fireplace).
    Select Device Library Source                                                             ThirdParty
    Device Should Be Listed In Library                                                       ${FIREPLACE}    ThirdParty

    #Step 2 - Drag the 1-Relay Fireplace device from the library and drop it onto Relay 1.
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${relay_1}
    Target Border Should Be                                                                  ${relay_1}    can-drop
    Drop Dragged Item
    Default Logic Prefix Should Be                                                           ${RELAY_X1_MODULE}

    #Step 3 - Click OK to accept the default prefix without modifying it.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1

    #Step 4 - Drag the same 1-Relay Fireplace device from the library and drop it onto Relay 2.
    ${relay_2}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=02
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${relay_2}
    Target Border Should Be                                                                  ${relay_2}    can-drop
    Drop Dragged Item
    Default Logic Prefix Should Be                                                           ${RELAY_X1_MODULE}

    #Step 5 - Click OK to accept the default prefix without modifying it.
    Handle Default Logic Prefix Dialog                                                       button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    02    ${FIREPLACE_ON_PORT}
    No Dialog Should Be Open
    Toast Should Not Be Shown
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    2

    #Step 6 - In the Programming Tree, inspect the generated SIMPL module instances and their output signals.
    # (The instances differ by their 'S-n' number; the signals get the indexes _A1 / _A2, B4-9.)
    Programming Module Count Should Be                                                       2
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    2
    Module Numbers Should Be Unique
    Open Device Module                                                                       ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${RELAY_1_SIGNAL}
    Open Device Module                                                                       ${RELAYS_SLOT}    02    ${FIREPLACE_ON_PORT}    ${RELAY_X1_MODULE}
    Join Should Show Signal                                                                  ${RELAY_X1_MODULE}    ${MODULE_JOIN}    ${RELAY_2_SIGNAL}
    Open Slot Symbol Detail View                                                             ${RELAYS_SLOT}    ${RELAYS_SYMBOL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A1    ${RELAY_1_SIGNAL}
    Join Should Show Signal                                                                  ${RELAYS_SYMBOL}    A2    ${RELAY_2_SIGNAL}
    Signal Join Count Should Be                                                              ${RELAYS_SYMBOL}    ${RELAY_1_SIGNAL}    1
    Signal Join Count Should Be                                                              ${RELAYS_SYMBOL}    ${RELAY_2_SIGNAL}    1

    #Step 7 - Execute Project → Compile Solution.
    # (The app builds incomplete symbols with errors only, so Make Complete is run on every module first; F12 with the
    # toolbar Build as fallback, N-11 / B2-12.)
    Compile And Verify Success                                                               ${PROJECT_NAME}
    Build Output Should Show Module Count                                                    2

*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_33
${PROJECT_NAME}                                                                              AGT_853_33
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
# Excel "Slot-03 Relay 1" = CP4N 'Slot-05: Relays' Port-01.
${RELAYS_SLOT}                                                                               Slot-05: Relays


*** Test Cases ***
Mid-Drag Cancellation Via Escape Key
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    # NOTE (plan 853_33): Esc during the drag is a Known issue (user, 7 Dec: manual check). The drag is a simulated HTML5
    # drag (draghover.js events); Esc only cancels a real OS drag, which the test tools cannot create (B4-15). Step 3 still
    # presses Esc and checks the Excel result (user, 9 Dec) - expected to fail.
    # Step 4: the drag is ended without a drop ("Cancel Drag" = dragleave + dragend) -> nothing added, no prefix
    # dialog, Relay 1 empty, no module.

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    # Setup - Solution open with CP4N; Slot-03 (Relay) empty.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    Programming Module Count Should Be                                                       0

    # Setup - Select a 1-Relay device in the Device Library.
    Select Device Library Source                                                             ThirdParty
    Device Should Be Listed In Library                                                       ${FIREPLACE}    ThirdParty

    #Step 2 - Click and hold a 1-Relay device from the library, dragging it over Slot-03 → Relay 1.
    # (Green border = class 'can-drop' on the target row.)
    ${relay_1}=                                                                              Get IO Relay Locator    empty_port_drop_target    parent=${RELAYS_SLOT}    port=01
    Start Drag Of IO Relay Device Over Target                                                ${FIREPLACE}    ${relay_1}
    Target Border Should Be                                                                  ${relay_1}    can-drop

    #Step 3 - While continuing to hold the mouse button, press the Esc key.
    # Known issue: Esc cannot cancel a simulated drag – manual check (the app has no Escape handler; Esc only cancels a
    # real OS drag, B4-15). Manual check: drag Fireplace over Relay 1 with the mouse, press Esc while holding, release ->
    # nothing is dropped, no prefix dialog, Relay 1 empty.
    SeleniumLibrary.Press Keys                                                               ${None}    ESCAPE
    Run Keyword And Continue On Failure                                                      Target Should Have No Border    ${relay_1}

    #Step 4 - Release the mouse button over Relay 1.
    # (Released without a drop: "Cancel Drag" ends the drag with dragleave + dragend.)
    Cancel Drag
    Target Should Have No Border                                                             ${relay_1}
    Default Logic Prefix Dialog Should Not Be Shown
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01

    #Step 5 - Inspect Relay 1 and the Programming Tree.
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    0
    No Dialog Should Be Open
    Programming Module Count Should Be                                                       0
    # (No undo entry was created either, B4-15.)
    Undo Should Be Disabled

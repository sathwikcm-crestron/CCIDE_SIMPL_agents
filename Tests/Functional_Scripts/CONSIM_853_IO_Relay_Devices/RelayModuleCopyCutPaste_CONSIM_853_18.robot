*** Settings ***
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/IORelayDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                                                                            CP4N
${SOLUTION_NAME}                                                                             AGT_853_18
${PROJECT_NAME}                                                                              AGT_853_18
${FIREPLACE}                                                                                 Fireplace (1 Maintained Relay)
# Tree name = '(Generic) <library name>'; module name = default prefix in the dialog.
${FIREPLACE_ON_PORT}                                                                         (Generic) Fireplace (1 Maintained Relay)
${RELAY_X1_MODULE}                                                                           Generic Relay Control (x1) (cm)
${FOLDER_NAME}                                                                               Relay_Folder
${FOLDER_ICON}                                                                               ./icons/folder.png
# Excel "Relay 1" = Port-01 of the CP4N 'Slot-05: Relays'.
${RELAYS_SLOT}                                                                               Slot-05: Relays
${PROGRAMMING_ROW}                                                                           Programming


*** Test Cases ***
Interaction Verify Copy Cut And Paste Work On A Relay Device Module But Not On The Device
    [Tags]                                                                                   functional    CONSIM-853

    [Teardown]                                                                               Close All Browsers

    #Step 1 - Launch Crestron Construct.
    Launch CCIDE Application

    #Step 2 - Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create.
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    Expand Hardware Tree

    #Step 3 - Under the Programming node, add a folder named `Relay_Folder` with Alt+S.
    # (Alt+S adds 'S-n : New Subsystem'; the name is set with the Properties Comment field, B3-6.)
    ${folder_id}=                                                                            Create Programming Folder Via Alt S    ${FOLDER_NAME}
    Hardware Row Icon Should Be                                                              ${folder_id}    ${FOLDER_ICON}
    Folder Child Count Should Be                                                             ${folder_id}    0

    #Step 4 - In the Device Library, select the Third-Party source, double-click Fireplace, and click OK in the prefix dialog.
    # (A double-click adds to the selected tree row, so the CP4N Relays slot is selected first.)
    Select Device Library Source                                                             ThirdParty
    Select Tree Row                                                                          ${RELAYS_SLOT}
    Add IO Relay Device Via Double Click                                                     ${FIREPLACE}    button=OK
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1
    ${module_id}=                                                                            Get Programming Module Id    ${RELAY_X1_MODULE}

    #Step 5 - Right-click the Fireplace device under Relay 1 (Copy, Cut and Paste)
    ${device_row}=                                                                           Get IO Relay Locator    device_on_port    parent=${RELAYS_SLOT}    port=01    device=${FIREPLACE_ON_PORT}
    Context Menu Item Should Be Disabled                                                     ${device_row}    Cut
    Context Menu Item Should Be Disabled                                                     ${device_row}    Paste
    # By design (confirmed by user, 7 Dec): Copy is enabled on a hardware device (needed for Duplicate Device Programming
    # and Paste Programming); Cut and Paste are not supported for hardware nodes.
    Context Menu Item Should Be Enabled                                                      ${device_row}    Copy

    #Step 6 - Close the menu, and open the Edit menu with the Fireplace device still selected
    Select Tree Row                                                                          Port-01: ${FIREPLACE_ON_PORT}
    Edit Menu Item State Should Be                                                           Cut    disabled
    Edit Menu Item State Should Be                                                           Paste    disabled
    # By design (confirmed by user, 7 Dec): Copy is enabled on a hardware device (needed for Duplicate Device Programming
    # and Paste Programming); Cut and Paste are not supported for hardware nodes.
    Edit Menu Item State Should Be                                                           Copy    enabled

    #Step 7 - Select the Fireplace module under Programming, and press the Copy key (Copy, Cut and Paste).
    # (Toolbar Copy; the Cmd+C key sent by the test tools has no effect, B3-5.)
    Select Tree Row                                                                          ${module_id}
    Click Toolbar Button                                                                     Copy
    Toolbar Button Should Be Enabled                                                         Paste

    #Step 8 - Select the `Relay_Folder` folder, and press the Paste key (Copy, Cut and Paste).
    Select Tree Row                                                                          ${folder_id}
    Click Toolbar Button                                                                     Paste
    ${copy_id}=                                                                              Last Folder Child Should Be    ${folder_id}    ${RELAY_X1_MODULE}
    Folder Child Count Should Be                                                             ${folder_id}    1
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    2

    #Step 9 - Expand the CP4N Relays slot.
    Device Should Be On Port                                                                 ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}
    Port Device Count Should Be                                                              ${RELAYS_SLOT}    1
    Occupied Port Count Should Be                                                            ${RELAYS_SLOT}    1

    #Step 10 - Select the copied module in `Relay_Folder`, and press the Cut key (Copy, Cut and Paste).
    # (Toolbar Cut, B3-5.)
    Select Tree Row                                                                          ${copy_id}
    Click Toolbar Button                                                                     Cut
    Module Should Show Cut State                                                             ${copy_id}

    #Step 11 - Select the Programming node, and press the Paste key (Copy, Cut and Paste).
    Select Tree Row                                                                          ${PROGRAMMING_ROW}
    Click Toolbar Button                                                                     Paste
    Folder Child Count Should Be                                                             ${folder_id}    0
    Root Module Count By Name Should Be                                                      ${RELAY_X1_MODULE}    2

    #Step 12 - Expand `Relay_Folder`.
    Folder Child Count Should Be                                                             ${folder_id}    0
    Tree Row Should Be Listed                                                                ${module_id}
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    2

    #Step 13 - Select the Fireplace device under Relay 1, and press the DELETE key.
    # (Module numbers are renumbered after a delete (B2-9), so the modules are counted, not named.)
    Delete Device On Port                                                                    ${RELAYS_SLOT}    01    ${FIREPLACE_ON_PORT}    method=key
    Port Should Be Empty                                                                     ${RELAYS_SLOT}    01
    Module Count By Name Should Be                                                           ${RELAY_X1_MODULE}    1
    Root Module Count By Name Should Be                                                      ${RELAY_X1_MODULE}    1
    Tree Row Should Be Listed                                                                ${folder_id}
    Programming Module Count Should Be                                                       2

*** Settings ***
Documentation     CONSIM-6516: Devices added with Shift + Double Click persist after save, application restart and reload.
Resource          Resources/Keywords/AddMultipleDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                 CP4
${SOLUTION_NAME}                  CONSIM_6516
${PROJECT_NAME}                   CONSIM_6516
${BULK_DEVICE}                    TSW-1070
${IR_DEVICE}                      DRC 4+4
# IR devices are shown as 'Port-01: Biamp DRC 4+4' in the Hardware tree.
${IR_TREE_NAME}                   Biamp DRC 4+4
# Ethernet, IR and Cresnet slot categories.
&{BULK_QUANTITIES}                ${BULK_DEVICE}=5    TST-1080=3    CEN-RFGW-EX (Cresnet)=4


*** Test Cases ***
Bulk Added Devices Persist After Save And Reload
    [Tags]    regression    panes    add_multiple_devices    vm1    run1    tag5
    [Teardown]    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with a SIMPL Project and open the Device Library pane.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution

    #Step 2 - Select a supported device (TSW-1070): it is highlighted.
    ${library_item}=    Get Library Device XPath    ${BULK_DEVICE}
    Click Element    ${library_item}
    Page Should Contain Element    xpath:${library_item}/ancestor-or-self::*[contains(@class,'k-selected')]
    ...    message=${BULK_DEVICE} is not highlighted in the Device Library.

    #Step 3 - Shift + Double Click, enter 5 and OK: devices are added, names unchanged, no toast.
    #Step 4 - Repeat for other slot categories (Ethernet, IR, Cresnet) and note counts and slot assignments.
    &{saved_ids}=    Create Dictionary
    FOR    ${device}    ${quantity}    IN    &{BULK_QUANTITIES}
        @{added}=    Add Multiple Devices From Library    ${device}    ${quantity}
        Verify No Toast Is Shown
        Set To Dictionary    ${saved_ids}    ${device}=${added}
    END
    # IR ports are collapsed by default, so expand the tree to count the IR devices.
    @{ir_added}=    Add Multiple Devices From Library    ${IR_DEVICE}    3    tree_name=${IR_TREE_NAME}
    ...    library=ThirdParty    expand=${True}
    Verify No Toast Is Shown
    Set To Dictionary    ${saved_ids}    ${IR_TREE_NAME}=${ir_added}
    Verify Devices Name And Comment    ${BULK_DEVICE}    @{saved_ids}[${BULK_DEVICE}]
    Log    Device ids before save: ${saved_ids}    console=yes

    #Step 5 - Save the project, close the application completely, reopen it and load the saved solution.
    Restart CCIDE And Reopen Solution    ${SOLUTION_NAME}

    #Step 6 - All devices are present with the same count per slot type; nothing missing, duplicated or extra.
    #Step 7 - Each device keeps its parent card, slot and ordering (identical tree ids).
    Expand Hardware Tree
    FOR    ${device}    ${expected_ids}    IN    &{saved_ids}
        @{reloaded}=    Get Hardware Device Ids    ${device}
        Lists Should Be Equal    ${reloaded}    ${expected_ids}    msg=${device} devices changed after reload.
    END
    Verify Device Ids Are Unique

    #Step 8 - Names are unchanged and Comment fields are empty after reload (CONSIM-6060).
    Verify Devices Name And Comment    ${BULK_DEVICE}    @{saved_ids}[${BULK_DEVICE}]

    #Step 9 - A persisted device is selectable and its properties load.
    ${device_id}=    Set Variable    ${saved_ids}[${BULK_DEVICE}][-1]
    Click Element    xpath://div[@id='${device_id}']
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][name]    timeout=10s
    ${name}=    Get Value    ${CCIDE_Locators}[properties][name]
    Should Be Equal    ${name}    ${BULK_DEVICE}    msg=Properties did not load for ${device_id}.

    #Step 10 - Route signals and compile the project with the persisted bulk-added devices.
    Route And Compile Bulk Added Devices    ${saved_ids}[${BULK_DEVICE}][0]

    #Step 11 - Add more devices with Shift + Double Click to the same slot types; persisted devices are unaffected.
    FOR    ${device}    IN    ${BULK_DEVICE}    CEN-RFGW-EX (Cresnet)
        @{added}=    Add Multiple Devices From Library    ${device}    2
        @{all}=    Get Hardware Device Ids    ${device}
        List Should Contain Sub List    ${all}    ${saved_ids}[${device}]
    END
    Verify Device Ids Are Unique

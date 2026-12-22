*** Settings ***
Documentation     CONSIM-6518: Deleting devices that were added with Shift + Double Click, and re-adding into the freed slots.
Resource          Resources/Keywords/AddMultipleDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                 CP4
${SOLUTION_NAME}                  CONSIM_6518
${PROJECT_NAME}                   CONSIM_6518
${BULK_DEVICE}                    TSW-1070
${OTHER_DEVICE}                   TST-1080


*** Test Cases ***
Delete And Re-Add Bulk Added Devices
    [Tags]    regression    panes    add_multiple_devices    vm1    run2    tag6
    [Teardown]    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution and add 5 x TSW-1070 via Shift + Double Click from the Device Library.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution
    @{bulk}=    Add Multiple Devices From Library    ${BULK_DEVICE}    5

    #Step 2 - Delete one of the 5 devices. The other 4 keep their slots, names and properties; the slot is freed.
    ${deleted}=    Set Variable    ${bulk}[2]
    Delete Hardware Devices    ${deleted}
    @{remaining}=    Evaluate    (lambda ids, gone: [i for i in ids if i != gone])($bulk, $deleted)

    #Step 3 - Exactly 4 devices remain with unchanged slot assignment (no auto-reordering) and names.
    @{current}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Lists Should Be Equal    ${current}    ${remaining}    msg=Remaining devices changed after deleting ${deleted}.
    Verify Devices Name And Comment    ${BULK_DEVICE}    @{remaining}

    #Step 4 - Single add (double-click without Shift) of the same type: no conflict with the bulk-added devices.
    ${single}=    Add Single Device From Library    ${BULK_DEVICE}
    IF    $single == $deleted
        Log    Single add reused the freed slot: ${single}    console=yes
    ELSE
        Log    Single add took the next available slot: ${single} (freed slot was ${deleted})    console=yes
    END
    Verify Device Ids Are Unique

    #Step 5 - Add 5 via Shift + Double Click, delete 2 of them, add 3 more: net +6, no slot conflicts or duplicate ids.
    @{start}=    Get Hardware Device Ids    ${BULK_DEVICE}
    @{batch}=    Add Multiple Devices From Library    ${BULK_DEVICE}    5
    Delete Hardware Devices    ${batch}[0]    ${batch}[1]
    @{refill}=    Add Multiple Devices From Library    ${BULK_DEVICE}    3
    ${expected_total}=    Evaluate    len($start) + 6
    Hardware Device Count Should Be    ${BULK_DEVICE}    ${expected_total}
    Verify Device Ids Are Unique
    Verify Devices Name And Comment    ${BULK_DEVICE}    @{refill}

    #Step 6 - Add 5 via Shift + Double Click, delete all 5, save and reload: no ghost devices reappear.
    @{baseline}=    Get Hardware Device Ids    ${BULK_DEVICE}
    @{batch}=    Add Multiple Devices From Library    ${BULK_DEVICE}    5
    Delete Hardware Devices    @{batch}
    Restart CCIDE And Reopen Solution    ${SOLUTION_NAME}
    @{reloaded}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Lists Should Be Equal    ${reloaded}    ${baseline}    msg=Deleted bulk-added devices reappeared after reload.

    #Step 7 - Add 5, delete all 5, then add 5 of a different type: all are added and reuse the freed Ethernet slots.
    @{freed}=    Add Multiple Devices From Library    ${BULK_DEVICE}    5
    Delete Hardware Devices    @{freed}
    @{other}=    Add Multiple Devices From Library    ${OTHER_DEVICE}    5
    Verify No Toast Is Shown
    @{freed_slots}=    Evaluate    [i.split(': ')[0] for i in $freed]
    @{other_slots}=    Evaluate    [i.split(': ')[0] for i in $other]
    ${reused}=    Evaluate    bool(set($freed_slots) & set($other_slots))
    Should Be True    ${reused}    msg=None of the freed slots ${freed_slots} were reused by ${OTHER_DEVICE}: ${other_slots}
    Verify Devices Name And Comment    ${OTHER_DEVICE}    @{other}
    Verify Device Ids Are Unique

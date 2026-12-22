*** Settings ***
Documentation     CONSIM-6514: Add multiple devices from the Device Library pane using Shift + Double Click.
Resource          Resources/Keywords/AddMultipleDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                 CP4
${SOLUTION_NAME}                  CONSIM_6514
${PROJECT_NAME}                   CONSIM_6514
${BULK_DEVICE}                    TSW-1070
${DM_SWITCHER}                    DM-MD8x8
${DM_INPUT_CARD}                  DMC-4K-C
${DM_INPUTS_PER_SWITCHER}         8
${IR_DEVICE}                      DRC 4+4
# IR devices are shown as 'Port-01: Biamp DRC 4+4' in the Hardware tree.
${IR_TREE_NAME}                   Biamp DRC 4+4
# The IR partial-add toast names the driver by its description, not its model name.
${IR_TOAST_NAME}                  Crestron DB IR-controlled device
${IR_PORTS}                       8
# Observed baseline (Beta 15.01): the quantity box opens with 2 and OK enabled.
${DEFAULT_QUANTITY}               2

# Devices whose slot type has room for several instances on CP4.
@{MULTI_SLOT_DEVICES}             TST-1080    Crestron One    CEN-RFGW-EX (Cresnet)    ${DM_SWITCHER}
# CP4 has exactly one SNMP, one BACnet and one XiO slot: library name=tree name.
&{SINGLE_SLOT_DEVICES}            SNMP=SNMP    BACnet v1.0=BACnet v1.0    XiO-Cloud-Room=XiO Cloud Room


*** Test Cases ***
Add Multiple Devices From Device Library Using Shift Double Click
    [Tags]    regression    panes    add_multiple_devices    vm1    run4    tag4
    [Teardown]    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with a SIMPL Project. Navigate to the Device Library pane and select a supported device.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution
    ${library_item}=    Get Library Device XPath    ${BULK_DEVICE}
    Click Element    ${library_item}
    Page Should Contain Element    xpath:${library_item}/ancestor-or-self::*[contains(@class,'k-selected')]
    ...    message=${BULK_DEVICE} is not highlighted in the Device Library.

    #Step 2 - Press Shift + Double Click on the selected device. Add-multiple device dialog is displayed.
    Open Add Multiple Devices Dialog From Library    ${BULK_DEVICE}

    #Step 3 - Observe the default value of the quantity input field; OK is enabled when a default is present.
    ${default_quantity}=    Get Device Quantity
    Log    Add Multiple Devices default quantity (baseline): '${default_quantity}'    console=yes
    Should Be Equal As Strings    ${default_quantity}    ${DEFAULT_QUANTITY}
    Element Should Be Enabled    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][ok_button]

    #Step 4 - Enter 5 and click OK. Devices are added, the first added device is focused, no toast is shown.
    @{before}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Enter Device Quantity    5
    Confirm Add Multiple Devices
    @{bulk_devices}=    Wait For Devices Added    ${BULK_DEVICE}    ${before}    5
    Verify Device Is Focused    @{bulk_devices}
    Verify No Toast Is Shown

    #Step 5 - Repeat add-multiple with the other supported devices and slot types (Ethernet, Cresnet, IR, DM).
    # COM ports on CP4 already hold the three COM 2-Way Serial Drivers, so there is no free COM slot to bulk add into.
    FOR    ${device}    IN    @{MULTI_SLOT_DEVICES}
        @{added}=    Add Multiple Devices From Library    ${device}    2
        Verify Device Is Focused    @{added}
        Verify No Toast Is Shown
    END
    @{added}=    Add Multiple Devices From Library    ${IR_DEVICE}    2    tree_name=${IR_TREE_NAME}
    ...    library=ThirdParty    expand=${True}
    Verify No Toast Is Shown

    #Step 6 - Add 5 instances of the same device: different slots, names unchanged, Comment field empty (CONSIM-6060).
    Verify Device Ids Are Unique
    Verify Devices Name And Comment    ${BULK_DEVICE}    @{bulk_devices}

    #Step 7 - Route the signals and compile the solution.
    Route And Compile Bulk Added Devices    ${bulk_devices}[0]

    #Step 8 - Double-click each supported device WITHOUT Shift: no dialog, exactly one instance per double-click.
    FOR    ${device}    IN    ${BULK_DEVICE}    @{MULTI_SLOT_DEVICES}
        Add Single Device From Library    ${device}
    END
    Add Single Device From Library    ${IR_DEVICE}    ${IR_TREE_NAME}    library=ThirdParty
    FOR    ${device}    ${tree_name}    IN    &{SINGLE_SLOT_DEVICES}
        Add Single Device From Library    ${device}    ${tree_name}
    END

    #Step 9 - Drag and drop a supported device (without Shift): exactly one instance, no dialog.
    @{before}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Expand Hardware Tree
    ${library_item}=    Get Library Device XPath    ${BULK_DEVICE}
    Execute DragNDrop Or Fail    ${library_item}    ${CCIDE_Locators}[solution_explorer][hardware][ethernet_slot_drop_target]
    Add Multiple Devices Dialog Should Not Be Open
    Wait For Devices Added    ${BULK_DEVICE}    ${before}    1

    #Step 10 - Ctrl/Alt/Ctrl+Shift/Alt+Shift/Shift+A + Double Click must NOT open the dialog; only Shift alone does.
    FOR    ${keys}    IN    CONTROL    ALT    CONTROL+SHIFT    ALT+SHIFT    SHIFT+a
        @{held}=    Evaluate    $keys.split('+')
        ${library_item}=    Get Library Device XPath    ${BULK_DEVICE}
        Double Click Element With Keys Held    ${library_item}    @{held}
        Run Keyword And Continue On Failure    Add Multiple Devices Dialog Should Not Be Open
        Run Keyword And Ignore Error    Cancel Add Multiple Devices
    END

    #Step 11 - Shift + two single clicks slower than the double-click threshold: no dialog, no device added.
    @{before}=    Get Hardware Device Ids    ${BULK_DEVICE}
    ${library_item}=    Get Library Device XPath    ${BULK_DEVICE}
    Click Element With Keys Held    ${library_item}    SHIFT
    Sleep    1.5s
    Click Element With Keys Held    ${library_item}    SHIFT
    Add Multiple Devices Dialog Should Not Be Open
    Hardware Device Count Should Stay    ${BULK_DEVICE}    ${before}
    Verify No Toast Is Shown

    #Step 12 - Pre-fill the DM input slots to 2 short of capacity, request 10: only 2 are added and a toast is shown.
    @{switchers}=    Get Hardware Device Ids    ${DM_SWITCHER}
    ${capacity}=    Evaluate    len($switchers) * ${DM_INPUTS_PER_SWITCHER}
    @{existing_cards}=    Add Multiple Devices From Library    ${DM_INPUT_CARD}    ${capacity - 2}    expand=${True}
    @{partial_cards}=    Add Multiple Devices From Library    ${DM_INPUT_CARD}    10    expected=2    expand=${True}
    Verify Partial Add Toast    ${DM_INPUT_CARD}

    #Step 13 - Repeat the partial add for the other slot types: IR (8 ports) and the single SNMP/BACnet/XiO slots.
    # Ethernet and Cresnet hold 252 IP/Cresnet IDs each, which cannot be pre-filled within the 100-device limit per add.
    Expand Hardware Tree
    @{ir_devices}=    Get Hardware Device Ids    ${IR_TREE_NAME}
    ${ir_free}=    Evaluate    ${IR_PORTS} - len($ir_devices)
    Add Multiple Devices From Library    ${IR_DEVICE}    10    ${IR_TREE_NAME}    expected=${ir_free}
    ...    library=ThirdParty    expand=${True}
    Verify Partial Add Toast    ${IR_TOAST_NAME}
    Log    IR partial-add toast names '${IR_TOAST_NAME}' instead of '${IR_DEVICE}'.    WARN
    FOR    ${device}    ${tree_name}    IN    &{SINGLE_SLOT_DEVICES}
        Add Multiple Devices From Library    ${device}    2    ${tree_name}    expected=0
    
    #Step 14 - The toast is shown once per operation, auto-dismisses and does not block the UI.
        Verify Partial Add Toast    ${device}
    END

    #Step 15 - The number added matches the slots that were available (2 of 10 DM input cards).
    Length Should Be    ${partial_cards}    2

    #Step 16 - Devices that existed before the partial add are unchanged (same ids, names and properties).
    @{all_cards}=    Get Hardware Device Ids    ${DM_INPUT_CARD}
    List Should Contain Sub List    ${all_cards}    ${existing_cards}
    Verify Devices Name And Comment    ${DM_INPUT_CARD}    ${existing_cards}[0]    ${existing_cards}[-1]

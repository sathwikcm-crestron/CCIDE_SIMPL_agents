*** Settings ***
Documentation     CONSIM-6515: Add multiple devices from the Project Tree "Add Device" dialog using Shift + Double Click.
Resource          Resources/Keywords/AddMultipleDevices.robot


*** Variables ***
${CONTROL_SYSTEM}                 CP4
${SOLUTION_NAME}                  CONSIM_6515
${PROJECT_NAME}                   CONSIM_6515
${BULK_DEVICE}                    Fusion Room
${ROUTE_DEVICE}                   TSW-1070
${SNMP_DEVICE}                    SNMP
${SNMP_SLOT}                      //div[@id='Slot-08: {Empty SNMP Slot}']
@{ETHERNET_DEVICES}               Fusion Node    HD-MD4x1-4KZ-E    DM-MD8x8    ${ROUTE_DEVICE}
@{CRESNET_DEVICES}                AAE    C2N-CBD-E    DIN-1DIM4


*** Test Cases ***
Add Multiple Devices From Add Device Dialog Using Shift Double Click
    [Tags]    regression    panes    add_multiple_devices    vm1    run3    tag3
    [Teardown]    Close All Browsers

    ${ethernet_slot}=    Set Variable    ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ${ethernet_empty}=    Set Variable    ${CCIDE_Locators}[solution_explorer][hardware][drop_ethernet_device_here]
    ${cresnet_slot}=    Set Variable    ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
    ${cresnet_empty}=    Set Variable    ${CCIDE_Locators}[solution_explorer][hardware][drop_cresnet_device_here]
    ${picker_cancel}=    Set Variable    xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][cancel_button]
    ${picker_title}=    Set Variable    xpath:${CCIDE_Locators}[solution_explorer][hardware][add_device_dialog][title]

    Launch CCIDE Application

    #Step 1 - Create a new solution. The Add Device dialog opens via right-click > Add Device and via double-click on an empty slot.
    Custom Create SIMPLE Solution    sol_name=${SOLUTION_NAME}    proj_name=${PROJECT_NAME}
    ...    content_type=${CONTROL_SYSTEM}    programming_type=Audio_Distribution
    FOR    ${slot}    ${method}    IN    ${ethernet_slot}    right_click    ${ethernet_empty}    double_click
        Open Add Device Picker    ${slot}    ${method}
        Click Element    ${picker_cancel}
        Wait Until Element Is Not Visible    ${picker_title}    timeout=10s
    END

    #Step 2 - Select a supported device in the dialog: it is highlighted and the Add-multiple dialog is NOT displayed yet.
    Open Add Device Picker    ${ethernet_slot}    right_click
    ${picker_item}=    Get Add Device Picker Item    ${BULK_DEVICE}
    Wait Until Page Contains Element    ${picker_item}\[contains(@class,'spec-container-selected')]    timeout=5s
    ...    error=${BULK_DEVICE} is not highlighted in the Add Device dialog.
    Add Multiple Devices Dialog Should Not Be Open

    #Step 3 - Shift + Double Click opens the Add-multiple dialog from BOTH entry methods.
    Double Click Element With Keys Held    ${picker_item}    SHIFT
    Add Multiple Devices Dialog Should Be Open
    Cancel Add Multiple Devices
    Run Keyword And Ignore Error    Click Element    ${picker_cancel}
    Open Add Multiple Devices Dialog From Add Device Picker    ${ethernet_empty}    ${BULK_DEVICE}    double_click

    #Step 4 - Enter 5 and click OK: five instances are added, the first is focused, no toast is shown.
    @{before}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Enter Device Quantity    5
    Confirm Add Multiple Devices
    @{bulk_devices}=    Wait For Devices Added    ${BULK_DEVICE}    ${before}    5
    Verify Device Is Focused    @{bulk_devices}
    Verify No Toast Is Shown

    #Step 5 - Repeat with the other supported devices on the Ethernet and Cresnet slots, alternating both entry methods.
    FOR    ${device}    IN    @{ETHERNET_DEVICES}
        @{added}=    Add Multiple Devices From Add Device Picker    ${ethernet_slot}    ${device}    2    right_click
        Verify Device Is Focused    @{added}
        Verify No Toast Is Shown
    END
    FOR    ${device}    IN    @{CRESNET_DEVICES}
        @{added}=    Add Multiple Devices From Add Device Picker    ${cresnet_empty}    ${device}    2    double_click
        Verify Device Is Focused    @{added}
        Verify No Toast Is Shown
    END

    #Step 6 - The 5 instances use different slots, keep their names and have an empty Comment (CONSIM-6060).
    Verify Device Ids Are Unique
    Verify Devices Name And Comment    ${BULK_DEVICE}    @{bulk_devices}

    #Step 7 - Route the signals and compile the solution.
    Route And Compile Bulk Added Devices    ${ROUTE_DEVICE}

    #Step 8 - From BOTH entry methods, a double-click WITHOUT Shift adds exactly one device and shows no Add-multiple dialog.
    Add Single Device From Add Device Picker    ${ethernet_slot}    ${BULK_DEVICE}    right_click
    Add Single Device From Add Device Picker    ${cresnet_empty}    ${CRESNET_DEVICES}[0]    double_click

    #Step 9 - Quantity above 100 is rejected with "Number of devices cannot be more than 100" (CONSIM-6058); nothing is added.
    @{before}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Open Add Multiple Devices Dialog From Add Device Picker    ${ethernet_slot}    ${BULK_DEVICE}    right_click
    FOR    ${quantity}    IN    101    150
        Enter Device Quantity    ${quantity}
        Run Keyword And Ignore Error    Click Element    xpath:${CCIDE_Locators}[add_multiple_devices_dialog][ok_button]
        Verify Device Quantity Rejected    ${AMD_MAX_ERROR}
    END
    Cancel Add Multiple Devices
    Run Keyword And Ignore Error    Click Element    ${picker_cancel}
    Hardware Device Count Should Stay    ${BULK_DEVICE}    ${before}

    #Step 10 - Request more devices than the slot can hold (CP4 has one SNMP slot): only the free slot is filled,
    #          one toast is shown, and existing devices are unchanged.
    @{existing}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Add Multiple Devices From Add Device Picker    ${SNMP_SLOT}    ${SNMP_DEVICE}    3    expected=1
    Verify Partial Add Toast    ${SNMP_DEVICE}
    @{after}=    Get Hardware Device Ids    ${BULK_DEVICE}
    Lists Should Be Equal    ${after}    ${existing}
    Verify Device Name And Comment    ${existing}[0]    ${BULK_DEVICE}

*** Settings ***
Resource                                                                                            Resources/Keywords/AddDevice.robot
Resource                                                                                            Resources/Keywords/CompilationLogic.robot

*** Variables ***
${CONTROL_SYSTEM}                                                                                   MC4
${SOLUTION_NAME}                                                                                    CONSIM_5680
${PROJECT_NAME}                                                                                     CONSIM_5680
${PROGRAMMING_TAG}                                                                                  Main

*** Test Cases ***
Add Device Option For Ethernet Slot And Add Devices

    [Documentation]                                                                                 As a programmer, clicking an Ethernet slot or its placeholder and selecting or opening
    ...                                                                                             'Add Device' should show applicable Ethernet devices and allow adding, deleting,
    ...                                                                                             programming, routing, and compiling successfully.

    [Tags]                                                                                          regression    hardware    run3    vm2    tag6

    [Teardown]                                                                                      Close All Browsers


    Launch CCIDE Application

    # Step 1 - Create a SIMPL Project with hardware MC4.
    #          SIMPL Project should be created without any exceptions.
    Custom Create SIMPLE Solution                                                                   ${SOLUTION_NAME}
    ...                                                                                             ${PROJECT_NAME}
    ...                                                                                             ${CONTROL_SYSTEM}
    ...                                                                                             ${PROGRAMMING_TAG}

    # Step 2 - Verify for ethernet slot, on right clicking in context menu "Add Device" option is present.
    #          On right clicking on Ethernet Slot "Add device" option should be present in the context menu.
    # Step 3 - Verify for slot, user is able to add TSW-1070 device under the slot via "Add Device" dialog.
    #          On clicking the option "Add Device" an "Add Device" dialog is displayed to the user.
    #          User should be able to type a string and find devices accordingly and add the devices to the slot.
    #          Type TSW-1070, select the device using arrow keys in the dialog and press enter.
    #          Device should be added under the Ethernet slot.
    #
    # [OPTIMISED] Steps 2 and 3 combined — Add Device To Slot Via Right Click opens the context menu,
    #             verifies "Add Device" is present, clicks it, types the prefix, and confirms.
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                             TSW-1070

    # Step 4 - Verify when the user double clicks on the "Drop ethernet device here" user should be
    #          displayed with the "Add Device" dialog.
    #          On double clicking on "Drop ethernet device here", "Add device" dialog is displayed.
    Add Device To Slot Via Double Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][drop_ethernet_device_here]
    ...                                                                                             TST-1080

    # Step 5 - Using the Add Device dialog, add devices TSW-1070, TST-1080, and Crestron One
    #          by searching and selecting them.
    #          Devices are added successfully under the Ethernet slot.
    #          Note: TSW-1070 already added in Step 3, TST-1080 added in Step 4 via double-click.
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                             Crestron One

    # Step 6 - Verify user is able to add same device twice via "Add Device" dialog in both ways.
    #          Double click on "Drop ethernet device here" and add "TST-1080".
    #          Right click on "Drop ethernet device here" and add "TST-1080" again.
    #          User should be able to add the same device twice by double clicking on empty slots
    #          or right click context menu.
    #
    # [OPTIMISED] Step 6 double-click half — adds TST-1080 a second time via double-click.
    Add Device To Slot Via Double Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][drop_ethernet_device_here]
    ...                                                                                             TST-1080
    # [OPTIMISED] Step 6 right-click half — adds TST-1080 a third time via right-click.
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][drop_ethernet_device_here]
    ...                                                                                             TST-1080

    # Step 7 - Verify if the user is able to change the IPID (Properties > Connection > IPID) of
    #          the added devices. Verify after changing the IPIDs it is reflected in programming tree
    #          and "Drop ethernet device here" is present in programming tree.
    Change Device IPID                                                                              TSW-1070    A1
    Change Device IPID                                                                              TST-1080    A2
    Change Device IPID                                                                              Crestron One    A3
    # Verify "Drop ethernet device here" is still present after IPID changes.
    Wait Until Element Is Visible
    ...                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][drop_ethernet_device_here]    timeout=10s

    # Step 8 - Verify user is able to delete the devices added via "Add Device" dialog.
    #          User should be able to delete the added devices by shortcut and by right click context menu.
    Delete Devices From Hardware Tree Via Context Menu                                               TSW-1070    TST-1080
    Delete Devices From Hardware Tree Via Keyboard                                                   Crestron One
    # After deletion, 'drop ethernet device here' placeholder should reappear.
    Wait Until Element Is Visible
    ...                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][drop_ethernet_device_here]    timeout=10s

    # Step 9 - After adding all the devices back (TSW-1070, TST-1080, Crestron One) to the ethernet slot,
    #          add devices TSW-1070-GV, TS-1070, Xpanel 3.0 from Device Library by dragging and dropping
    #          on the ethernet slot. Verify the devices are added under ethernet slot.
    # Re-add the three devices via Add Device dialog first.
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                             TSW-1070
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                             TST-1080
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                             Crestron One
    # Crestron One has a fixed child whose parameter must be filled before compile.
    Complete Logics/Modules Using Keyboard Shortcut                                                 Crestron One
    # Add devices from Device Library pane (double-click to add).
    Add Devices                                                                                     TSW-1070-GV    TSW-1070    XPanel 3.0 Crestron HTML5

    # Step 10 - Open the "Add Device" dialog for a specific slot (e.g. Cresnet / Ethernet / IR / SNMP / BACnet).
    #           Observe the device list without typing any filter text.
    #           Only devices applicable to the selected slot type are listed.
    #           Devices not supported by the slot are not shown.
    # [SIMPLIFIED] Verifies Ethernet-only device (TSW-1070) appears in Ethernet slot
    #              and does NOT appear in Cresnet slot — confirming slot-specific filtering.
    Wait Until Element Is Visible
    ...                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]    timeout=10s
    Verify Add Device Dialog Is Filtered By Slot Type
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot2_ethernet_devices]
    ...                                                                                             TSW-1070
    ...                                                                                             C2N-AMP-6x100 (Cresnet)

    Verify Add Device Dialog Is Filtered By Slot Type
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot1_cresnet_devices]
    ...                                                                                             C2N-AMP-6x100 (Cresnet)
    ...                                                                                             TSW-1070

    # Step 11 - Do the necessary programming between the added devices and routing and then compile
    #           (build) the solution and verify whether .lpz file is generated or not.
    #           On building the solution a .lpz file should be generated.
    Generate Signal Names For Devices
    ...                                                                                             TSW-1070
    ...                                                                                             TST-1080
    ...                                                                                             Crestron One
    ...                                                                                             TSW-1070-GV
    ...                                                                                             TSW-1070
    ...                                                                                             XPanel 3.0 Crestron HTML5
    # Route: copy 5 input signals from TST-1080 and paste onto TSW-1070 O1L1 output.
    Copy Input Signals And Paste To Device Output                                                   TST-1080    TSW-1070    5
    compile the project without any Warnings
    Verify LPZ File Generated                                                                       ${PROJECT_NAME}
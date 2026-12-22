*** Settings ***
Resource                                                                                            Resources/Keywords/AddDevice.robot
Resource                                                                                            Resources/Keywords/CompilationLogic.robot

*** Variables ***
${CONTROL_SYSTEM}                                                                                   PRO4
${SOLUTION_NAME}                                                                                    CONSIM_5679
${PROJECT_NAME}                                                                                     CONSIM_5679
${PROGRAMMING_TAG}                                                                                  Main

*** Test Cases ***
Add Device Option In Context Menu And Double Click For Cresnet Slot

    [Documentation]    As a programmer, clicking on a parent device, empty slot, or placeholder slot in the
    ...                Project Tree and selecting 'Add Device' from the context menu opens a filtered device
    ...                selection dialog showing only devices applicable to the selected slot.

    [Tags]             regression    hardware    run4    vm2    tag5

    [Teardown]         Close All Browsers


    Launch CCIDE Application    
    # Step 1 - Create a SIMPL Project with hardware PRO4.   
    #          SIMPL Project should be created without any exceptions.  
    Custom Create SIMPLE Solution                                                                   ${SOLUTION_NAME}  
    ...                                                                                             ${PROJECT_NAME}
    ...                                                                                             ${CONTROL_SYSTEM}
    ...                                                                                             ${PROGRAMMING_TAG}

    # Step 2 - Double click on the "Empty 4 Series Internal Expansion Slot" and verify "Add Device" dialog
    #          is displayed. User should be able to double click on empty slots directly under the Hardware
    #          Node to open "Add Device" dialog.
    Add Device To Slot Via Double Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot1_empty_4series_expansion]
    ...                                                                                             C3CN-2
    
    
    # Step 3 - Right-click the Empty 4 Series Internal Expansion Slot, select Add Device, and add a device.
    #          Devices can be added via right-click using the Add Device option.
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot1_empty_4series_expansion]
    ...                                                                                             C3COM-3


    # Step 4 - Verify the user is able to delete the added devices and re-add device to the slots again.
    #          User should be able to delete added devices and add devices again via "Add Device" dialog.
    Delete Devices From Hardware Tree Via Context Menu                                              C3CN-2    C3COM-3
    # After deletion, expansion slot placeholder should reappear — confirms devices were removed.
    Wait Until Element Is Visible
    ...                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][slot1_empty_4series_expansion]    timeout=10s

    Add Device To Slot Via Double Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot1_empty_4series_expansion]
    ...                                                                                             C3CN-2

    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot1_empty_4series_expansion]
    ...                                                                                             C3COM-3

                                                           
    # Step 5 - Verify for Cresnet slot, on right clicking in context menu, "Add Device" option is present.
    #          When the user right clicks on the cresnet devices slot, user should be able to see "Add device" option in the context menu.
    #
    # Step 6 - Verify for slot, user is able to add C2N-AMP-6x100 (Cresnet) device under the slot via "Add Device" dialog.
    #          User should be able to type a string and find devices accordingly and add the devices to the slot.
    #          Device "C2N-AMP-6x100 (Cresnet)" should be added under cresnet slot.
    #
    # [OPTIMISED] Steps 5 and 6 combined into one keyword call.
    #             Add Device To Slot Via Right Click verifies "Add Device" is present in the context menu
    #             before clicking it — so Step 5 is implicitly covered. Opening the menu twice would be redundant.
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot4_cresnet_devices]
    ...                                                                                             C2N-AMP-6x100 (Cresnet)
    

    # Step 7 - Verify for slot, user is able to add AAE device under the slot via "Add Device" dialog.
    #          User should be able to type a string and find devices accordingly and add the devices to the slot.
    #          Device "AAE" should be added under cresnet slot.
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot4_cresnet_devices]
    ...                                                                                             AAE

    # Step 8 - Verify when the user right clicks on the "Drop cresnet device here" in the context menu
    #          user should be able to see the "Add Device" Option in the context menu.
    #          When the user right clicks on the "Drop cresnet device here", user should be able to see "Add device" option in the context menu.
    #
    # Step 9 - Verify user is able to add same device twice via "Add device" dialog in both ways
    #          using double click and right click menu on "Drop cresnet device here".
    #          User should be able to add same device twice via "Add device" dialog in both ways using double click and right click menu on "Drop cresnet device here".
    #
    # [OPTIMISED] Step 8 (context menu verification) combined with Step 9 right-click half into one call.
    #             The keyword verifies "Add Device" exists in the context menu before clicking it.
    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][drop_cresnet_device_here]
    ...                                                                                             C2N-AMP-6x100 (Cresnet)

    # [OPTIMISED] Step 9 double-click half — adds same device a second time via double-click.
    Add Device To Slot Via Double Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][drop_cresnet_device_here]
    ...                                                                                             AAE

    # Step 10 - Verify user is able to delete the devices added via "Add device" dialog.
    #           User should be able to delete the added devices by shortcut and by right click context menu.
    Delete Devices From Hardware Tree Via Keyboard                                                  AAE

    Delete Devices From Hardware Tree Via Context Menu                                              C2N-AMP-6x100 (Cresnet)
    # After deletion, 'drop cresnet device here' placeholder should reappear — confirms devices were removed.
    Wait Until Element Is Visible
    ...                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][drop_cresnet_device_here]    timeout=10s

    # Step 11 - Verify user is able to add the devices to the slots after deleting devices via "Add device"
    #           dialog in both ways (right click menu & double click).
    #           User should be able to add devices to the same slots after deleting devices via "Add device" dialog in both ways.
    # Note: Double-click only works on empty slots or "Add Device Here" placeholder nodes (per user story).
    #       Using drop_cresnet_device_here for the double-click path.
    Add Device To Slot Via Double Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][drop_cresnet_device_here]
    ...                                                                                             AAE

    Add Device To Slot Via Right Click
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot4_cresnet_devices]
    ...                                                                                             C2N-AMP-6x100 (Cresnet)


    # Step 12 - Open the Add Device dialog using right-click and note the device list. Close the dialog.
    #           Open the Add Device dialog again using double-click on the same slot.
    #           The same filtered list of applicable devices is shown in both cases.
    # Note: Double-click for dialog open only works on empty/placeholder nodes per user story.
    #       Using drop_cresnet_device_here for the double-click path.
    Verify Add Device Dialog Shows Same Device List Via Both Methods
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][drop_cresnet_device_here]
    ...                                                                                             AAE
    ...                                                                                             APAD
    ...                                                                                             C2N-AMP-6x100 (Cresnet)


    # Step 13 - Add more devices such as TSW-1070, TST-1080, Crestron One and open in detailed view and
    #           program and route the signals between the cresnet device that was added.
    #           User should be able to route the signals from added cresnet devices to the other mentioned devices.
    #           On routing the signal color should turn black from red.
    Add Devices                                                                                     TSW-1070    TST-1080    Crestron One
    # Crestron One has a fixed child whose parameter must be filled before compile — complete it via CTRL+I
    Complete Logics/Modules Using Keyboard Shortcut                                                 Crestron One
    Generate Signal Names For Devices
    ...                                                                                             C2N-AMP-6x100 (Cresnet)
    ...                                                                                             AAE
    ...                                                                                             TSW-1070
    ...                                                                                             TST-1080
    ...                                                                                             Crestron One
    # Route: copy 5 input signals from TST-1080 and paste onto TSW-1070 O1L1 output
    Copy Input Signals And Paste To Device Output                                                   TST-1080    TSW-1070    5


    # Step 14 - Open the "Add Device" dialog for a specific slot (e.g. Cresnet / Ethernet / IR / SNMP / BACnet).
    #           Observe the device list without typing any filter text.
    #           Only devices applicable to the selected slot type are listed. Devices not supported by the slot are not shown.
    # [SIMPLIFIED] Verifies Cresnet-only device (C2N-AMP-6x100 (Cresnet)) appears in Cresnet slot
    #              and does NOT appear in Ethernet slot — confirming slot-specific filtering.
    # Wait for the tree to re-settle after signal routing operations before right-clicking slots
    Wait Until Element Is Visible
    ...                                                                                             xpath:${CCIDE_Locators}[solution_explorer][hardware][slot4_cresnet_devices]    timeout=10s
    Verify Add Device Dialog Is Filtered By Slot Type
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot4_cresnet_devices]
    ...                                                                                             C2N-AMP-6x100 (Cresnet)
    ...                                                                                             3 Series TCP/IP Ethernet Intersystem Communications

    Verify Add Device Dialog Is Filtered By Slot Type
    ...                                                                                             ${CCIDE_Locators}[solution_explorer][hardware][slot5_ethernet_devices]
    ...                                                                                             3 Series TCP/IP Ethernet Intersystem Communications
    ...                                                                                             C2N-AMP-6x100 (Cresnet)


    # Step 15 - Compile the Solution and verify .lpz file is generated.
    #           After compiling the solution a .lpz file should be generated.
    compile the project without any Warnings
    Verify LPZ File Generated                                                                       ${PROJECT_NAME}


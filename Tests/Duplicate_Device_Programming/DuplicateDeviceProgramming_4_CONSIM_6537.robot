*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot
Resource                                                                                     Resources/Keywords/CompilationLogic.robot
Resource                                                                                     Resources/Keywords/import.robot
Resource                                                                                     Resources/Keywords/Hardware.robot
Resource                                                                                     Resources/Keywords/ToolbarMenu.robot
Resource                                                                                     Resources/Keywords/SolutionSaveAs.robot


*** Variables ***

${CONTROL_SYSTEM}                                                                            CP4
${SOLUTION_NAME}                                                                             CONSIM_6537
${PROJECT_NAME}                                                                              CONSIM_6537

${DM_INPUT_BLADES_FOLDER}                                                                    Input Blades-01: DM128x128 Input Blades
${DM_INPUT_BLADE_EMPTY_SLOT}                                                                 Input Blade-01: {Empty DM Input Blade Cardslot for inputs 1-8}
${DM_OUTPUT_BLADES_FOLDER}                                                                   Output Blades-02: DM128x128 Output Blades
${DM_OUTPUT_BLADE_EMPTY_SLOT}                                                                Output Blade-01: {Empty DM Output Blade Cardslot for outputs 1-8}
${RF_GATEWAY_DEVICE}                                                                         CEN-HPRFGW (Ethernet)
# CEN-HPRFGW only accepts the '(RF)' variants ('(EX)' is infiNET EX); CSV "TST-302" is TSR-302 in the catalog.
@{RF_CHILD_DEVICES}                                                                          TST-600 (RF)    TST-602 (RF)    TST-902 (RF)    TSR-302 (RF)
${XIO_DEVICE}                                                                                DM-XIO-DIR-80
@{XIO_ENDPOINTS}                                                                             DM-NVX-352 (XIO Endpoint)    DM-NVX-35x (XIO Endpoint)
${NAX_DEVICE}                                                                                DM-NAX-8ZSA
@{NAX_FIXED_CHILDREN}                                                                        Zone 1    Zone 2    Player 1    TX Source 1    RX Zone 1
# Fixed folders opened to reach the children above: Players, Zones, NAX > TX/RX.
@{NAX_FIXED_FOLDERS}                                                                         Players    Zones    NAX    TX    RX
@{SERIAL_SETTING_FIELDS}                                                                     connectionBaudId    connectionDataBitsId    connectionStopBitsId
...                                                                                          connectionParityId    connectionSoftwareHandshakingId
# Defaults are 9600 / 8 / 1 / N / (None).
&{SERIAL_SOURCE_SETTINGS}                                                                    connectionBaudId=115200    connectionDataBitsId=7    connectionStopBitsId=2
...                                                                                          connectionParityId=E    connectionSoftwareHandshakingId=XON
&{SERIAL_TARGET_SETTINGS}                                                                    connectionBaudId=19200    connectionDataBitsId=8    connectionStopBitsId=1
...                                                                                          connectionParityId=O    connectionSoftwareHandshakingId=(None)


*** Test Cases ***
DuplicateDeviceProgramming_4_CONSIM_6537
    [Documentation]    Validates device extenders and Duplicate Device Programming across compatible and mixed hardware.

    [Tags]                                                                                   regression    simpl_win_import    vm2    run2    tag2
    [Teardown]                                                                               Close All Browsers

    #Step 1 - Create a new SIMPL project in Construct using CP4 hardware as appropriate for the device coverage.
    Launch CCIDE Application
    
    ${run_stamp}=                                                                            Get Current Date    result_format=%Y%m%d%H
    ${run_solution_name}=                                                                    Catenate    SEPARATOR=_    CON_6537    ${run_stamp}
    ${run_project_name}=                                                                     Set Variable    ${run_solution_name}
    ${solutions_root}=                                                                       Get User Solutions Directory
    ${original_solution_file}=                                                               Join Path    ${solutions_root}    ${run_solution_name}    ${run_solution_name}.csln
    Custom Create SIMPLE Solution                                                            sol_name=${run_project_name}
    ...                                                                                      proj_name=${run_project_name}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution
    ...                                                                                      solution_directory=${solutions_root}

    #Step 2 - Add DMNet chassis: add DM-MD128x128 with comment source. Add Input Blades DMB-4K-I-C 1-8 and attach 
    # DM-TX-200-C-2G under each blade. Add Output Blades DMB-4K-O-C 1-8 and attach DM-RMC-100-C under each blade.
    Add Devices    DM-MD128x128
    ${dm_source_id}=    Set DDP4 Device Comment    DM-MD128x128    1    DDP4_DMMD128_SOURCE
    ${dm_source_xpath}=    Set Variable    //div[@id='${dm_source_id}']
    ${dm_source_input_blade}=    Add DDP4 DM Blade With Endpoint    ${dm_source_xpath}    ${DM_INPUT_BLADES_FOLDER}
    ...    ${DM_INPUT_BLADE_EMPTY_SLOT}    DMB-4K-I-C (1-8)    DM-TX-200-C-2G (DMNet)
    ${dm_source_output_blade}=    Add DDP4 DM Blade With Endpoint    ${dm_source_xpath}    ${DM_OUTPUT_BLADES_FOLDER}
    ...    ${DM_OUTPUT_BLADE_EMPTY_SLOT}    DMB-4K-O-C (1-8)    DM-RMC-100-C (DMNet)

    #Step 3 - Add another DM-MD128x128 with comment target.
    Add Devices    DM-MD128x128
    ${dm_target_id}=    Set DDP4 Device Comment    DM-MD128x128    2    DDP4_DMMD128_TARGET
    Should Not Be Equal As Strings    ${dm_source_id}    ${dm_target_id}
    ${dm_target_xpath}=    Set Variable    //div[@id='${dm_target_id}']

    #Step 4 - Program the DMNet Source parent, blades, and nested children, then run DDP from Source to Target.
    ${dm_source_tx}=    Get DDP4 Child XPath    ${dm_source_input_blade}    DM-TX-200-C-2G
    ${dm_source_rmc}=    Get DDP4 Child XPath    ${dm_source_output_blade}    DM-RMC-100-C
    FOR    ${node_xpath}    IN    ${dm_source_xpath}    ${dm_source_input_blade}    ${dm_source_tx}
    ...    ${dm_source_output_blade}    ${dm_source_rmc}
        Generate DDP4 Signal Names    ${node_xpath}
    END
    ${dm_source_signals}=    Get DDP4 Signal Snapshot    ${dm_source_xpath}    DM-MD128x128
    ${dm_source_tx_signals}=    Get DDP4 Signal Snapshot    ${dm_source_tx}    DM-TX-200-C-2G
    ${dm_target_signals_before}=    Get DDP4 Signal Snapshot    ${dm_target_xpath}    DM-MD128x128
    Run DDP4 Duplicate Device Programming    ${dm_source_xpath}    ${dm_target_xpath}
    ${dm_target_input_blade}=    Verify DDP4 DM Blade Endpoint    ${dm_target_xpath}    ${DM_INPUT_BLADES_FOLDER}
    ...    DMB-4K-I-C    DM-TX-200-C-2G
    Verify DDP4 DM Blade Endpoint    ${dm_target_xpath}    ${DM_OUTPUT_BLADES_FOLDER}    DMB-4K-O-C    DM-RMC-100-C
    ${dm_target_signals_after}=    Get DDP4 Signal Snapshot    ${dm_target_xpath}    DM-MD128x128
    Should Be Equal    ${dm_target_signals_after}    ${dm_source_signals}
    Should Not Be Equal    ${dm_target_signals_after}    ${dm_target_signals_before}
    ${dm_target_tx}=    Get DDP4 Child XPath    ${dm_target_input_blade}    DM-TX-200-C-2G
    ${dm_target_tx_signals}=    Get DDP4 Signal Snapshot    ${dm_target_tx}    DM-TX-200-C-2G
    Should Be Equal    ${dm_target_tx_signals}    ${dm_source_tx_signals}

    #Step 5 - Add CEN-HPRFGW Source/Target. Under Source add RF child devices including TST-600, TST-602, TST-902, and TST-302.
    Add Devices    ${RF_GATEWAY_DEVICE}    ${RF_GATEWAY_DEVICE}
    ${rf_source_id}=    Set DDP4 Device Comment    ${RF_GATEWAY_DEVICE}    1    DDP4_HPRFGW_SOURCE
    ${rf_target_id}=    Set DDP4 Device Comment    ${RF_GATEWAY_DEVICE}    2    DDP4_HPRFGW_TARGET
    Should Not Be Equal As Strings    ${rf_source_id}    ${rf_target_id}
    ${rf_source_xpath}=    Set Variable    //div[@id='${rf_source_id}']
    ${rf_target_xpath}=    Set Variable    //div[@id='${rf_target_id}']
    Sleep    0.5s
    FOR    ${rf_child}    IN    @{RF_CHILD_DEVICES}
        Add DDP4 Child Device To First Empty Slot    ${rf_source_xpath}    ${rf_child}
    END

    #Step 6 - Program the CEN-HPRFGW Source and RF child devices with signal routing/join connections, then run DDP to 
    # CEN-HPRFGW Target.
    # Ctrl+Shift+H gives every device the same generated join names, which routes the shared signals together.
    Generate DDP4 Signal Names    ${rf_source_xpath}
    FOR    ${rf_child}    IN    @{RF_CHILD_DEVICES}
        ${rf_child_xpath}=    Get DDP4 Child XPath    ${rf_source_xpath}    ${rf_child}
        Generate DDP4 Signal Names    ${rf_child_xpath}
    END
    ${tst600_source_xpath}=    Get DDP4 Child XPath    ${rf_source_xpath}    TST-600 (RF)
    ${tst600_source_signals}=    Get DDP4 Signal Snapshot    ${tst600_source_xpath}    TST-600
    Run DDP4 Duplicate Device Programming    ${rf_source_xpath}    ${rf_target_xpath}
    FOR    ${rf_child}    IN    @{RF_CHILD_DEVICES}
        ${rf_target_child_xpath}=    Get DDP4 Child XPath    ${rf_target_xpath}    ${rf_child}
        Expand DDP4 Node Until Visible    ${rf_target_xpath}    ${rf_target_child_xpath}
    END
    ${tst600_target_xpath}=    Get DDP4 Child XPath    ${rf_target_xpath}    TST-600 (RF)
    ${tst600_target_signals}=    Get DDP4 Signal Snapshot    ${tst600_target_xpath}    TST-600
    Should Be Equal    ${tst600_target_signals}    ${tst600_source_signals}

    #Step 7 - Add DM-XIO-DIR-80 or DM-XIO-DIR-ENT Source/Target. Under Source, add transmitter and receiver endpoints 
    # such as DM-NVX-352 endpoints.
    Add Devices    ${XIO_DEVICE}    ${XIO_DEVICE}
    ${xio_source_id}=    Set DDP4 Device Comment    ${XIO_DEVICE}    1    DDP4_XIO_SOURCE
    ${xio_target_id}=    Set DDP4 Device Comment    ${XIO_DEVICE}    2    DDP4_XIO_TARGET
    ${xio_source_xpath}=    Set Variable    //div[@id='${xio_source_id}']
    ${xio_target_xpath}=    Set Variable    //div[@id='${xio_target_id}']
    FOR    ${endpoint}    IN    @{XIO_ENDPOINTS}
        Add DDP4 XIO Endpoint    ${xio_source_xpath}    ${endpoint}
    END

    #Step 8 - Program the XIO domain and a few endpoint detailed views, then run DDP to the XIO target.
    ${xio_source_domain}=    Expand DDP4 XIO Domain    ${xio_source_xpath}
    ${xio_target_domain}=    Expand DDP4 XIO Domain    ${xio_target_xpath}
    ${xio_source_transmitters}=    Get DDP4 Named Child XPath    ${xio_source_domain}    Transmitters
    ${xio_source_names}=    Get DDP4 Named Child XPath    ${xio_source_transmitters}    Names
    ${xio_source_endpoint}=    Get DDP4 XIO Endpoint XPath    ${xio_source_domain}    ${XIO_ENDPOINTS}[0]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${xio_source_names}    timeout=10s
    Wait For Project Explorer Element With Scroll Fallback    xpath:${xio_source_endpoint}    timeout=10s
    FOR    ${node_xpath}    IN    ${xio_source_domain}    ${xio_source_names}    ${xio_source_endpoint}
        Generate DDP4 Signal Names    ${node_xpath}
    END
    ${xio_endpoint_title}=    Evaluate    $XIO_ENDPOINTS[0].split(' (')[0]
    # Domain and Names detail views may have no joins; only the endpoint is required to expose signals.
    ${xio_source_domain_signals}=    Get DDP4 Signal Snapshot    ${xio_source_domain}    ${EMPTY}    allow_empty=${True}
    ${xio_source_names_signals}=    Get DDP4 Signal Snapshot    ${xio_source_names}    ${EMPTY}    allow_empty=${True}
    ${xio_source_endpoint_signals}=    Get DDP4 Signal Snapshot    ${xio_source_endpoint}    ${xio_endpoint_title}
    Run DDP4 Duplicate Device Programming    ${xio_source_domain}    ${xio_target_domain}
    Sleep    0.5s
    # DDP re-renders the target subtree collapsed, so re-expand the known path.
    ${xio_target_domain}=    Expand DDP4 XIO Domain    ${xio_target_xpath}
    ${xio_target_transmitters}=    Get DDP4 Named Child XPath    ${xio_target_domain}    Transmitters
    ${xio_target_names}=    Get DDP4 Named Child XPath    ${xio_target_transmitters}    Names
    Wait For Project Explorer Element With Scroll Fallback    xpath:${xio_target_names}    timeout=10s
    FOR    ${endpoint}    IN    @{XIO_ENDPOINTS}
        ${target_endpoint_xpath}=    Get DDP4 XIO Endpoint XPath    ${xio_target_domain}    ${endpoint}
        Wait For Project Explorer Element With Scroll Fallback    xpath:${target_endpoint_xpath}    timeout=10s
    END
    ${xio_target_endpoint}=    Get DDP4 XIO Endpoint XPath    ${xio_target_domain}    ${XIO_ENDPOINTS}[0]
    ${xio_target_domain_signals}=    Get DDP4 Signal Snapshot    ${xio_target_domain}    ${EMPTY}    allow_empty=${True}
    ${xio_target_names_signals}=    Get DDP4 Signal Snapshot    ${xio_target_names}    ${EMPTY}    allow_empty=${True}
    ${xio_target_endpoint_signals}=    Get DDP4 Signal Snapshot    ${xio_target_endpoint}    ${xio_endpoint_title}
    Should Be Equal    ${xio_target_domain_signals}    ${xio_source_domain_signals}    msg=XIO Domain programming was not duplicated.
    Should Be Equal    ${xio_target_names_signals}    ${xio_source_names_signals}    msg=Transmitters Names programming was not duplicated.
    Should Be Equal    ${xio_target_endpoint_signals}    ${xio_source_endpoint_signals}    msg=${xio_endpoint_title} endpoint programming was not duplicated.

    #Step 9 - Add DM NAX 8ZSA Source/Target and program several fixed child detailed views such as players, zones, TX/RX or 
    # equivalent available fixed children.
    Add Devices    ${NAX_DEVICE}    ${NAX_DEVICE}
    ${nax_source_id}=    Set DDP4 Device Comment    ${NAX_DEVICE}    1    DDP4_NAX_SOURCE
    ${nax_target_id}=    Set DDP4 Device Comment    ${NAX_DEVICE}    2    DDP4_NAX_TARGET
    ${nax_source_xpath}=    Set Variable    //div[@id='${nax_source_id}']
    ${nax_target_xpath}=    Set Variable    //div[@id='${nax_target_id}']
    Click On Save in ToolBar Menu
    Generate DDP4 Signal Names    ${nax_source_xpath}
    Expand DDP4 NAX Fixed Folders    ${nax_source_xpath}
    FOR    ${fixed_child}    IN    @{NAX_FIXED_CHILDREN}
        ${fixed_child_xpath}=    Get DDP4 Fixed Child XPath    ${nax_source_xpath}    ${fixed_child}
        Wait For Project Explorer Element With Scroll Fallback    xpath:${fixed_child_xpath}    timeout=10s
        Generate DDP4 Signal Names    ${fixed_child_xpath}
    END
    ${nax_source_zone}=    Get DDP4 Fixed Child XPath    ${nax_source_xpath}    ${NAX_FIXED_CHILDREN}[0]
    ${nax_source_zone_signals}=    Get DDP4 Signal Snapshot    ${nax_source_zone}    ${NAX_FIXED_CHILDREN}[0]

    #Step 10 - Run DDP from DM NAX 8ZSA Source to Target.
    ${nax_target_tree_before}=    Get DDP4 NAX Fixed Child Snapshot    ${nax_target_xpath}
    Run DDP4 Duplicate Device Programming    ${nax_source_xpath}    ${nax_target_xpath}
    ${nax_target_tree_after}=    Get DDP4 NAX Fixed Child Snapshot    ${nax_target_xpath}
    Should Be Equal    ${nax_target_tree_after}    ${nax_target_tree_before}
    ...    DDP removed or duplicated ${NAX_DEVICE} fixed children on the target.
    ${nax_target_zone}=    Get DDP4 Fixed Child XPath    ${nax_target_xpath}    ${NAX_FIXED_CHILDREN}[0]
    ${nax_target_zone_signals}=    Get DDP4 Signal Snapshot    ${nax_target_zone}    ${NAX_FIXED_CHILDREN}[0]
    Should Be Equal    ${nax_target_zone_signals}    ${nax_source_zone_signals}

    #Step 11 - Add or select two identical serial driver entries under AV3 COM ports. Mark one as Source and one as Target.
    # DDP is not supported between COM-01 and COM-02, so COM-02 is Source and COM-03 is Target.
    ${com_slot_xpath}=    Set Variable    (//div[contains(@id,'Slot-03: COM Port')])[1]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${com_slot_xpath}    timeout=10s
    Expand Tree Node By XPath    ${com_slot_xpath}
    ${serial_source_xpath}=    Get DDP4 Serial Driver XPath    ${com_slot_xpath}    COM-02
    ${serial_target_xpath}=    Get DDP4 Serial Driver XPath    ${com_slot_xpath}    COM-03
    Set DDP4 Node Comment    ${serial_source_xpath}    DDP4_SERIAL_SOURCE
    Set DDP4 Node Comment    ${serial_target_xpath}    DDP4_SERIAL_TARGET

    #Step 12 - In Source COM-02 serial driver Properties, set Baud Rate, Data bits, Stop bits, Parity, and SWHandshaking to
    # non-default values. Set different values on Target COM-03 serial driver.
    Set DDP4 Serial Settings    ${serial_source_xpath}    &{SERIAL_SOURCE_SETTINGS}
    Set DDP4 Serial Settings    ${serial_target_xpath}    &{SERIAL_TARGET_SETTINGS}
    ${serial_source_before}=    Get DDP4 Serial Settings    ${serial_source_xpath}
    ${serial_target_before}=    Get DDP4 Serial Settings    ${serial_target_xpath}
    Should Not Be Equal    ${serial_target_before}    ${serial_source_before}

    #Step 13 - Program at least one signal on the Source serial driver, then copy Source and run DDP on Target.
    Generate DDP4 Signal Names    ${serial_source_xpath}
    Click On Save in ToolBar Menu
    Run DDP4 Duplicate Device Programming    ${serial_source_xpath}    ${serial_target_xpath}

    #Step 14 - Compare Target serial driver Property Grid values against Source.
    ${serial_source_after}=    Get DDP4 Serial Settings    ${serial_source_xpath}
    ${serial_target_after}=    Get DDP4 Serial Settings    ${serial_target_xpath}
    Dictionaries Should Be Equal    ${serial_target_after}    ${serial_source_after}
    Dictionaries Should Be Equal    ${serial_source_after}    ${SERIAL_SOURCE_SETTINGS}

    #Step 15 - Build/compile the solution.
    Make DDP4 Hardware Complete    ${run_project_name}
    Click On Save in ToolBar Menu
    compile the project    ${run_project_name}
    ${lpz_path}=    Join Path    ${solutions_root}    ${run_solution_name}    ${run_project_name}    output    ${run_project_name}.lpz
    Wait Until Keyword Succeeds    30s    1s    File Should Exist    ${lpz_path}


*** Keywords ***
Set DDP4 Device Comment
    [Arguments]    ${device_name}    ${instance_index}    ${comment}
    ${device_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    # Some catalog names carry a suffix like ' (Ethernet)' that the tree id may omit.
    ${tree_name}=    Evaluate    $device_name.split(' (')[0]
    ${tree_name_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][hardware][device_node_by_name]
    ...    replacing_value={name}    new_value=${tree_name}
    ${device_xpath}=    Set Variable    (${device_xpath} | ${tree_name_xpath})[${instance_index}]
    # Committing the comment re-renders the tree row, so read the id first.
    Wait For Project Explorer Element With Scroll Fallback    xpath:${device_xpath}    timeout=10s
    ${device_id}=    Wait Until Keyword Succeeds    5x    1s
    ...    Get Element Attribute    xpath:${device_xpath}    id
    Set DDP4 Node Comment    ${device_xpath}    ${comment}
    RETURN    ${device_id}

Set DDP4 Node Comment
    [Arguments]    ${node_xpath}    ${comment}
    Select DDP4 Tree Node    ${node_xpath}
    ${comment_field}=    Set Variable    ${CCIDE_Locators}[property_grid_properites][general_prop][comment_prop]
    Wait Until Element Is Visible    ${comment_field}    timeout=10s
    Clear Element Text    ${comment_field}
    Input Text    ${comment_field}    ${comment}
    SeleniumLibrary.Press Keys    ${comment_field}    ENTER
    ${actual_comment}=    Wait Until Keyword Succeeds    5x    1s
    ...    Get Element Attribute    ${comment_field}    value
    Should Be Equal As Strings    ${actual_comment}    ${comment}

Select DDP4 Tree Node
    [Arguments]    ${node_xpath}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
    Wait Until Keyword Succeeds    10s    500ms    Scroll Element Into View    xpath:${node_xpath}
    Safe Click Element    xpath:${node_xpath}
    Sleep    500ms

Get DDP4 Child XPath
    [Arguments]    ${parent_xpath}    ${child_name}
    RETURN    (${parent_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and contains(@id,'${child_name}')])[1]

Get DDP4 Fixed Child XPath
    [Arguments]    ${parent_xpath}    ${ride_id}
    RETURN    (${parent_xpath}/ancestor::li[1]//div[@data-rideid='${ride_id}' and @data-ridetype='Simpl.Base.ProjectItem'])[1]

Get DDP4 XIO Endpoint XPath
    [Arguments]    ${parent_xpath}    ${endpoint_name}
    # Added endpoints are named without the catalog's ' (XIO Endpoint)' suffix; DDP-created ones keep the full catalog name.
    ${tree_name}=    Evaluate    $endpoint_name.split(' (')[0]
    RETURN    (${parent_xpath}/ancestor::li[1]//div[@data-rideid='${tree_name}' or @data-rideid='${endpoint_name}'])[1]

Get DDP4 Named Child XPath
    [Documentation]    Child row whose id is '<slot>: ${child_name}', e.g. 'Slot-01: XIO Domain' or 'Slot-11: Names'.
    [Arguments]    ${parent_xpath}    ${child_name}
    RETURN    (${parent_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and substring-after(@id,': ')='${child_name}'])[1]

Expand DDP4 XIO Domain
    [Documentation]    Expands Domains > XIO Domain > Transmitters/Receivers > Endpoints under ${xio_xpath}; returns the XIO Domain row.
    [Arguments]    ${xio_xpath}
    Expand Tree Node By XPath    ${xio_xpath}
    ${domains}=    Get DDP4 Named Child XPath    ${xio_xpath}    Domains
    Expand Tree Node By XPath    ${domains}
    ${domain}=    Get DDP4 Named Child XPath    ${domains}    XIO Domain
    Expand Tree Node By XPath    ${domain}
    FOR    ${direction}    IN    Transmitters    Receivers
        ${direction_xpath}=    Get DDP4 Named Child XPath    ${domain}    ${direction}
        Expand Tree Node By XPath    ${direction_xpath}
        ${endpoints}=    Get DDP4 Named Child XPath    ${direction_xpath}    Endpoints
        # An Endpoints folder with no endpoints yet shows as collapsed but never expands.
        Run Keyword And Ignore Error    Expand Tree Node By XPath    ${endpoints}    retries=2
    END
    RETURN    ${domain}

Expand DDP4 NAX Fixed Folders
    [Documentation]    Expands the NAX device and its fixed folders (Players, Zones, NAX > TX/RX), in that order.
    [Arguments]    ${nax_xpath}
    Expand Tree Node By XPath    ${nax_xpath}
    FOR    ${folder}    IN    @{NAX_FIXED_FOLDERS}
        ${folder_xpath}=    Get DDP4 Named Child XPath    ${nax_xpath}    ${folder}
        Wait For Project Explorer Element With Scroll Fallback    xpath:${folder_xpath}    timeout=10s
        # Some NAX nodes show a toggle but never expand (e.g. Player 1); the child waits catch a real gap.
        ${expanded}    ${error}=    Run Keyword And Ignore Error    Expand Tree Node By XPath    ${folder_xpath}
        IF    '${expanded}' == 'FAIL'    Log    ${folder} did not expand: ${error}    level=WARN
    END

Get DDP4 Serial Driver XPath
    [Arguments]    ${com_slot_xpath}    ${com_port}
    ${driver_xpath}=    Set Variable
    ...    (${com_slot_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and starts-with(@id,'${com_port}:') and contains(@id,'Serial Driver')])[1]
    Wait Until Element Is Visible    xpath:${driver_xpath}    timeout=10s
    ...    error=${com_port} has no serial driver under the control system COM Ports slot.
    RETURN    ${driver_xpath}

Expand DDP4 Node Until Visible
    [Documentation]    Expands the parent and then its collapsed descendants until the target row renders.
    [Arguments]    ${parent_xpath}    ${target_xpath}    ${max_expansions}=15
    Expand Tree Node By XPath    ${parent_xpath}
    ${collapsed_rows_xpath}=    Set Variable
    ...    ${parent_xpath}/ancestor::li[1]//li[@aria-expanded='false']/span[contains(@class,'k-treeview-item-content')]/span[contains(@class,'k-treeview-leaf')]/div[contains(@class,'project-workspace-item')]
    FOR    ${_}    IN RANGE    ${max_expansions}
        ${target_visible}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${target_xpath}
        IF    ${target_visible}    RETURN
        ${collapsed_count}=    Get Element Count    xpath:${collapsed_rows_xpath}
        IF    ${collapsed_count} == 0    BREAK
        Expand Tree Node By XPath    (${collapsed_rows_xpath})[1]
    END
    Wait For Project Explorer Element With Scroll Fallback    xpath:${target_xpath}    timeout=10s

Drop DDP4 Library Device On Slot
    [Arguments]    ${device_name}    ${slot_xpath}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${slot_xpath}    timeout=15s
    Scroll Element Into View    xpath:${slot_xpath}
    Search Device    ${device_name}
    ${source_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${device_name}
    # DragNDrop() evaluates raw XPath, so these must not carry the 'xpath:' prefix.
    ${drop_xpath}=    Set Variable    ${slot_xpath}//div[contains(@id,'Simpl.Base.ProjectItem')]
    ${drag_script}=    Get File    ${EXECDIR}/Resources/Utils/dragndrop.js
    Execute Javascript    ${drag_script}; return DragNDrop(arguments[0], arguments[1]);    ARGUMENTS    ${source_xpath}    ${drop_xpath}

Add DDP4 DM Blade With Endpoint
    [Arguments]    ${device_xpath}    ${blades_folder}    ${empty_blade_slot}    ${blade_name}    ${endpoint_name}
    Expand Tree Node By XPath    ${device_xpath}
    ${folder_xpath}=    Set Variable    (${device_xpath}/ancestor::li[1]//div[@id='${blades_folder}'])[1]
    Expand Tree Node By XPath    ${folder_xpath}
    ${empty_slot_xpath}=    Set Variable    (${folder_xpath}/ancestor::li[1]//div[@id='${empty_blade_slot}'])[1]
    Drop DDP4 Library Device On Slot    ${blade_name}    ${empty_slot_xpath}
    ${blade_fragment}=    Evaluate    $blade_name.split(' (')[0]
    ${blade_xpath}=    Get DDP4 Child XPath    ${folder_xpath}    ${blade_fragment}
    Wait Until Element Is Visible    xpath:${blade_xpath}    timeout=15s
    Expand Tree Node By XPath    ${blade_xpath}
    ${empty_endpoint_xpath}=    Set Variable    (${blade_xpath}/ancestor::li[1]//div[contains(@id,'{Empty')])[1]
    Select DDP4 Tree Node    ${empty_endpoint_xpath}
    Add Device Without Title Verification    ${endpoint_name}    0
    ${endpoint_fragment}=    Evaluate    $endpoint_name.split(' (')[0]
    ${endpoint_xpath}=    Get DDP4 Child XPath    ${blade_xpath}    ${endpoint_fragment}
    Wait Until Element Is Visible    xpath:${endpoint_xpath}    timeout=15s
    RETURN    ${blade_xpath}

Verify DDP4 DM Blade Endpoint
    [Arguments]    ${device_xpath}    ${blades_folder}    ${blade_fragment}    ${endpoint_fragment}
    Expand Tree Node By XPath    ${device_xpath}
    ${folder_xpath}=    Set Variable    (${device_xpath}/ancestor::li[1]//div[@id='${blades_folder}'])[1]
    Expand Tree Node By XPath    ${folder_xpath}
    ${blade_xpath}=    Get DDP4 Child XPath    ${folder_xpath}    ${blade_fragment}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${blade_xpath}    timeout=10s
    Expand Tree Node By XPath    ${blade_xpath}
    ${endpoint_xpath}=    Get DDP4 Child XPath    ${blade_xpath}    ${endpoint_fragment}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${endpoint_xpath}    timeout=10s
    RETURN    ${blade_xpath}

Add DDP4 Child Device To First Empty Slot
    [Arguments]    ${parent_xpath}    ${device_name}
    # RF gateways show a 'drop rf device here...' placeholder (not a drop target itself); select the gateway instead.
    ${empty_slot_xpath}=    Set Variable
    ...    (${parent_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item') and (contains(@id,'{Empty') or starts-with(@id,'drop rf device here'))])[1]
    Expand DDP4 Node Until Visible    ${parent_xpath}    ${empty_slot_xpath}
    ${slot_id}=    Get Element Attribute    xpath:${empty_slot_xpath}    id
    IF    $slot_id.startswith('drop rf device here')
        Select DDP4 Tree Node    ${parent_xpath}
    ELSE
        Select DDP4 Tree Node    ${empty_slot_xpath}
    END
    Add Device Without Title Verification    ${device_name}    0
    ${child_xpath}=    Get DDP4 Child XPath    ${parent_xpath}    ${device_name}
    Wait Until Element Is Visible    xpath:${child_xpath}    timeout=15s

Add DDP4 XIO Endpoint
    [Arguments]    ${xio_xpath}    ${endpoint_name}
    # Library double-click adds the endpoint under the selected XIO director.
    Select DDP4 Tree Node    ${xio_xpath}
    Add Device Without Title Verification    ${endpoint_name}    0
    ${endpoint_xpath}=    Get DDP4 XIO Endpoint XPath    ${xio_xpath}    ${endpoint_name}
    Expand DDP4 XIO Domain    ${xio_xpath}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${endpoint_xpath}    timeout=15s

Generate DDP4 Signal Names
    [Arguments]    ${node_xpath}
    Select DDP4 Tree Node    ${node_xpath}
    ${os_name}=    Get Operating System Name
    IF    '${os_name}' == 'Darwin'
        SeleniumLibrary.Press Keys    xpath:${node_xpath}    COMMAND+SHIFT+B
    ELSE
        SeleniumLibrary.Press Keys    xpath:${node_xpath}    CTRL+SHIFT+H
    END
    Sleep    500ms

Get DDP4 Signal Snapshot
    [Documentation]    Opens the node's detail view and returns the text of every rendered join, in pin order.
    ...                An empty ${symbol_title} matches whichever single symbol is open.
    [Arguments]    ${node_xpath}    ${symbol_title}    ${allow_empty}=${False}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    ${joins_xpath}=    Set Variable
    ...    //div[contains(@title,'${symbol_title}')]//ancestor::div[contains(@id,'DefaultSymbol')][1]//div[starts-with(@id,'join_div_')]
    ${has_joins}=    Run Keyword And Return Status    Wait Until Element Is Visible    xpath:(${joins_xpath})[1]    timeout=10s
    IF    not ${has_joins}
        Close Device Logic Module
        IF    ${allow_empty}
            Log    ${node_xpath} detail view has no joins.    level=WARN
            @{no_signals}=    Create List
            RETURN    ${no_signals}
        END
        Fail    ${symbol_title} detail view did not render any joins.
    END
    @{joins}=    Get WebElements    xpath:${joins_xpath}
    @{signal_names}=    Create List
    FOR    ${join}    IN    @{joins}
        ${signal_name}=    Get Text    ${join}
        Append To List    ${signal_names}    ${signal_name}
    END
    Close Device Logic Module
    RETURN    ${signal_names}

Run DDP4 Duplicate Device Programming
    [Arguments]    ${source_xpath}    ${target_xpath}
    # Ctrl+C can land on the toolbar/property grid after a Save, leaving DDP disabled; copy via the node's menu instead.
    Open Context Menu for xpath    xpath:${source_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]    timeout=10s
    ${copy_disabled}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][hardware][right_click][copy]
    IF    ${copy_disabled}    Log Screenshot and Fail    Copy is disabled in the context menu of ${source_xpath}.
    Safe Click Element    ${CCIDE_Locators}[solution_explorer][hardware][right_click][copy_enabled]
    Sleep    500ms
    Wait For Project Explorer Element With Scroll Fallback    xpath:${target_xpath}    timeout=10s
    Confirm Duplicate Device Programming    xpath:${target_xpath}
    # Partial mappings can skip the naming dialog.
    ${naming_shown}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][add_signal_prefix_checkbox]    timeout=5s
    IF    ${naming_shown}
        Click Element    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]
        Wait Until Element Is Not Visible    ${CCIDE_Locators}[device_duplicate_programming_dialog][naming_ok_button]    timeout=15s
    END
    Wait For Kendo Overlay To Clear    6s

Get DDP4 NAX Fixed Child Snapshot
    [Arguments]    ${nax_xpath}
    Expand DDP4 NAX Fixed Folders    ${nax_xpath}
    FOR    ${fixed_child}    IN    @{NAX_FIXED_CHILDREN}
        ${fixed_child_xpath}=    Get DDP4 Fixed Child XPath    ${nax_xpath}    ${fixed_child}
        Wait For Project Explorer Element With Scroll Fallback    xpath:${fixed_child_xpath}    timeout=10s
    END
    @{nodes}=    Get WebElements    xpath:${nax_xpath}/ancestor::li[1]//div[contains(@class,'project-workspace-item')]
    @{node_ids}=    Create List
    FOR    ${node}    IN    @{nodes}
        ${node_id}=    Get Element Attribute    ${node}    id
        Append To List    ${node_ids}    ${node_id}
    END
    Should Not Be Empty    ${node_ids}
    RETURN    ${node_ids}

Set DDP4 Serial Settings
    [Arguments]    ${driver_xpath}    &{settings}
    Select DDP4 Tree Node    ${driver_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[property_grid_properites][connection]    timeout=10s
    FOR    ${field_id}    ${value}    IN    &{settings}
        Wait Until Element Is Visible    id=${field_id}    timeout=10s
        Select From List By Label    id=${field_id}    ${value}
        Wait Until Keyword Succeeds    5s    500ms    List Selection Should Be    id=${field_id}    ${value}
    END

Get DDP4 Serial Settings
    [Arguments]    ${driver_xpath}
    Select DDP4 Tree Node    ${driver_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[property_grid_properites][connection]    timeout=10s
    ${settings}=    Create Dictionary
    FOR    ${field_id}    IN    @{SERIAL_SETTING_FIELDS}
        Wait Until Element Is Visible    id=${field_id}    timeout=10s
        ${value}=    Get Selected List Label    id=${field_id}
        Set To Dictionary    ${settings}    ${field_id}    ${value}
    END
    RETURN    ${settings}

Make DDP4 Hardware Complete
    [Arguments]    ${project_name}
    ${project_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][details][summary_details_project_name]
    ...    replacing_value={project_name}    new_value=${project_name}
    Wait For Project Explorer Element With Scroll Fallback    ${project_xpath}    timeout=10s
    Scroll Element Into View    ${project_xpath}
    Safe Click Element    ${project_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]    timeout=10s
    Open Context Menu    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_hardware]
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]
    Sleep    1s


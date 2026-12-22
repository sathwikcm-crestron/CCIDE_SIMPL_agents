*** Settings ***
Documentation    Shared keywords for the SIMPL+ module compile suites (CONSIM-6548, 6549, 6550, 6551).
Resource    Resources/Keywords/CompilationLogic.robot
Resource    Resources/Keywords/Cut.robot
Resource    Resources/Keywords/DeviceLibrary.robot
Resource    Resources/Keywords/import.robot


*** Variables ***
@{SPC_MODULES_GROUP_1}           XM (CEN-TRACK + C2N-TXM + Adagio) MLX-3 Interface v1.0 (cm)
...                              Adagio (AES) 12 Button Keypad Interface v2.3 (cm)
...                              UFO-WPR-3ER AudioNet UI v1.0.0 (cm)
@{SPC_MODULES_GROUP_2}           Adagio (AMS-AIP) Large TP Room GUI Interface With Theater v3.5 (cm)
...                              Adagio (AMS+AMS-AIP) Large TP Room GUI Interface v2.5 (cm)
...                              Analog Increment with Variable Limits (cm)
@{SPC_MODULES_GROUP_3}           AppleHomeKit v1.1 (cm)
...                              Generic CEC Display Control v1.3 (cm)
...                              Crestron Device Drivers AudioMixer Parent Module Ethernet v1.1 (cm)
...                              Crestron Device Drivers AudioMixer Channel v1.0 (cm)
@{SPC_MODULES}                   @{SPC_MODULES_GROUP_1}    @{SPC_MODULES_GROUP_2}    @{SPC_MODULES_GROUP_3}

@{SPC_LOGICS}                    Memory Interlock    Serial Buffer    Analog To Digital

@{SPC_ETHERNET_DEVICES}          TST-1080    TSW-1070    Crestron One    XPanel 3.0 Crestron HTML5
# CSV lists "C2N-CDB"; the catalog name is C2N-CBD-E.
@{SPC_CRESNET_DEVICES}           C2N-CBD-E    AAE    C2N-SSC-2
${SPC_DM_SWITCHER}               DM-MD16x16
# A DM input card carries one endpoint, so each listed card is used twice to host all four transmitters.
@{SPC_DM_CARDS}                  DMC-4K-C    DMC-4K-C-DSP    DMC-4K-C    DMC-4K-C-DSP
@{SPC_DM_ENDPOINTS}              DM-TX-200-C-2G (DM Endpoint)    DM-TX-201-C (DM Endpoint)
...                              DM-TX-4KZ-100-C-1G (DM Endpoint)    DM-TX-4K-202-C (DM Endpoint)
@{SPC_DM_ROUTE_TARGETS}          DM-TX-200-C-2G    DM-TX-201-C    DM-TX-4KZ-100-C-1G    DM-TX-4K-202-C    DM-MD16x16
${SPC_BACNET_CARD}               BACnet v1.0
${SPC_BACNET_REMOTE_DEVICE}      C2I-REMOTE-BACNET-DEVICE v1.0
${SPC_XIO_DEVICE}                XiO-Cloud-Room
# The tree shows the device as 'Slot-15: XiO Cloud Room' (data-rideid 'XiO Cloud Room'), not its catalog name.
${SPC_XIO_TREE_NAME}             XiO Cloud Room

@{SPC_DIGITAL}                   Digital
@{SPC_ANALOG}                    Analog
@{SPC_SERIAL}                    Serial
@{SPC_ANY_TYPE}                  Digital    Analog    Serial

${SPC_BLACK}                     rgba(0, 0, 0, 1)
${SPC_RED_PATTERN}               ^rgba?\\(2\\d\\d, \\d{1,2}, \\d{1,2}


*** Keywords ***
Reset SPC Routing State
    @{used_pins}=    Create List
    @{routes}=    Create List
    Set Suite Variable    ${SPC_USED_PINS}    ${used_pins}
    Set Suite Variable    ${SPC_ROUTES}    ${routes}

# ----------------------------------------------------------------------------------------------------------------------
# Programming library / tree
# ----------------------------------------------------------------------------------------------------------------------
Verify SIMPL And SIMPL+ Module Filters Enabled
    Click Element    xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][view][programming]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[menu][view][programming]
    Wait Until Element Is Visible    ${CCIDE_Locators}[programming][modules]    timeout=10s
    Click Element    ${CCIDE_Locators}[programming][modules]
    Wait Until Element Is Visible    ${CCIDE_Locators}[programming][simpl]    timeout=10s
    Element Should Be Visible    ${CCIDE_Locators}[programming][simpleplus]
    Page Should Not Contain Element    ${CCIDE_Locators}[programming][simpl_disabled]
    ...    message=SIMPL module filter is not enabled by default.
    Page Should Not Contain Element    ${CCIDE_Locators}[programming][simpleplus_disabled]
    ...    message=SIMPL+ module filter is not enabled by default.
    Reset View Layout

Add SPC Modules Using Drag And Drop
    [Arguments]    @{module_names}
    FOR    ${module_name}    IN    @{module_names}
        Search Module    ${module_name}
        ${source_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[programming][symbol_spec_text_by_name]
        ...    replacing_value={name}    new_value=${module_name}
        Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=10s
        Execute DragNDrop Or Fail    ${source_xpath}    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        Sleep    2s
    END
    Reset View Layout
    Verify SPC Symbols Present Once    @{module_names}

Add SPC Modules Using Speed Key
    [Arguments]    @{module_names}
    Toggle Programming
    FOR    ${module_name}    IN    @{module_names}
        ${node_xpath}=    Get SPC Tree Node XPath    ${module_name}
        # The first speed key typed after focusing Programming can be dropped, so retry a missing module once.
        FOR    ${attempt}    IN RANGE    2
            Add the Logic using the speedKey    ${module_name}
            ${added}=    Run Keyword And Return Status
            ...    Wait Until Page Contains Element    xpath:${node_xpath}    timeout=10s
            IF    ${added}    BREAK
            Log    Speed key for ${module_name} did not add the module; retrying.    level=WARN
        END
    END
    Verify SPC Symbols Present Once    @{module_names}

Get SPC Tree Node XPath
    [Arguments]    ${name}
    ${node_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[programming][logic_workspace_item]
    ...    replacing_value={name}    new_value=${name}
    RETURN    ${node_xpath}

Verify SPC Symbols Present Once
    [Arguments]    @{names}
    Toggle Programming
    FOR    ${name}    IN    @{names}
        ${node_xpath}=    Get SPC Tree Node XPath    ${name}
        Wait Until Page Contains Element    xpath:${node_xpath}    timeout=15s
        ...    error=${name} is missing from the Programming tree.
        ${count}=    Get Element Count    xpath:${node_xpath}
        Should Be Equal As Integers    ${count}    1    msg=${name} appears ${count} times in the Programming tree.
    END

Insert SPC Subsystem
    [Documentation]    Inserts a subsystem under Programming from its context menu and returns the new folder's xpath.
    Toggle Programming
    ${folders_xpath}=    Set Variable    //div[contains(@id,': New Subsystem')]
    ${before}=    Get Element Count    xpath:${folders_xpath}
    Open Context Menu for xpath    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]    timeout=10s
    Safe Click Element    ${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]
    Sleep    1s
    # Commits the inline name editor with the default name, if one opened.
    Run Keyword And Ignore Error    SeleniumLibrary.Press Keys    ${None}    ENTER
    Wait Until Keyword Succeeds    10s    500ms    SPC Element Count Should Exceed    ${folders_xpath}    ${before}
    RETURN    (${folders_xpath})[last()]

SPC Element Count Should Exceed
    [Arguments]    ${xpath}    ${count}
    ${actual}=    Get Element Count    xpath:${xpath}
    Should Be True    ${actual} > ${count}    msg=Expected more than ${count} elements for ${xpath}, found ${actual}.

Move SPC Symbols Into Folder
    [Arguments]    ${folder_xpath}    @{names}
    FOR    ${name}    IN    @{names}
        ${node_xpath}=    Get SPC Tree Node XPath    ${name}
        Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
        Cut Symbol Via Context Menu And Paste Into Folder    xpath:${node_xpath}    ${EMPTY}    xpath:${folder_xpath}
        Expand Tree Node By XPath    ${folder_xpath}
        Wait Until Page Contains Element    xpath:${folder_xpath}/ancestor::li[1]//div[contains(@id,': ${name}')]    timeout=10s
        ...    error=${name} was not moved into the subsystem.
        ${count}=    Get Element Count    xpath:${node_xpath}
        Should Be Equal As Integers    ${count}    1    msg=${name} appears ${count} times after the move.
    END

Verify SPC Symbol Incomplete
    [Arguments]    ${name}
    ${incomplete_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_incomplete]
    ...    replacing_value={logic_name}    new_value=${name}
    Wait Until Page Contains Element    ${incomplete_xpath}    timeout=10s    error=${name} is not marked incomplete.

Make SPC Symbols Complete
    [Arguments]    @{names}
    FOR    ${name}    IN    @{names}
        ${incomplete_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[solution_explorer][speed_key_div][symbol_incomplete]
        ...    replacing_value={logic_name}    new_value=${name}
        ${incomplete}=    Run Keyword And Return Status    Page Should Contain Element    ${incomplete_xpath}
        IF    ${incomplete}    Complete Logics/Modules    ${name}
        Page Should Not Contain Element    ${incomplete_xpath}    message=${name} is still incomplete.
    END

Make All SPC Symbols Complete
    [Documentation]    Runs Make Complete on every tree item still flagged Incomplete (devices included), so the build
    ...                is not rejected with "There are incomplete symbols in the program".
    Toggle Programming
    ${incomplete_xpath}=    Set Variable
    ...    //div[contains(@class,'project-workspace-item') and .//span[contains(@title,'Incomplete')]]
    &{attempts}=    Create Dictionary
    FOR    ${_}    IN RANGE    40
        ${count}=    Get Element Count    xpath:${incomplete_xpath}
        IF    ${count} == 0    RETURN
        ${status}    ${node_id}=    Run Keyword And Ignore Error
        ...    Get Element Attribute    xpath:(${incomplete_xpath})[1]    id
        # The tree re-renders after Make Complete, so a stale node is simply looked up again.
        IF    '${status}' == 'FAIL'
            Sleep    1s
            CONTINUE
        END
        ${tries}=    Evaluate    $attempts.get($node_id, 0) + 1
        Set To Dictionary    ${attempts}    ${node_id}=${tries}
        IF    ${tries} > 3
            Log Screenshot and Fail    Make Complete did not clear the Incomplete flag on '${node_id}'.
        END
        Log    Making '${node_id}' complete (attempt ${tries}).    console=yes
        Run Keyword And Ignore Error    SPC Run Make Complete    (${incomplete_xpath})[1]
        Sleep    2s
    END
    Log Screenshot and Fail    Symbols are still incomplete after 40 Make Complete attempts.

SPC Run Make Complete
    [Arguments]    ${node_xpath}
    Open Context Menu for xpath    ${node_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]    timeout=10s
    Safe Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][make_complete]

# ----------------------------------------------------------------------------------------------------------------------
# Hardware
# ----------------------------------------------------------------------------------------------------------------------
Add SPC DM Switcher With Cards And Endpoints
    [Arguments]    ${switcher}    ${cards}    ${endpoints}
    Add Device    ${switcher}    0
    ${switcher_xpath}=    Set Variable    //div[@data-rideid='${switcher}' and @data-ridetype='Simpl.Base.ProjectItem']
    Wait Until Element Is Visible    xpath:${switcher_xpath}    timeout=15s
    Expand Tree Node By XPath    ${switcher_xpath}
    FOR    ${index}    ${card}    IN ENUMERATE    @{cards}    start=1
        ${endpoint}=    Set Variable    ${endpoints}[${index - 1}]
        # The drop target must be the inner project item of the first still-empty input slot.
        ${slot_xpath}=    Set Variable
        ...    (${switcher_xpath}/ancestor::li[1]//div[@data-rideid='{Empty DM Input Card Expansion Slot}' and @data-ridetype='Simpl.Base.ProjectItem'])[1]
        Wait For Project Explorer Element With Scroll Fallback    xpath:${slot_xpath}    timeout=15s
        Search Device    ${card}
        ${card_source}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[devices][device_spec_by_name]
        ...    replacing_value={name}    new_value=${card}
        Execute DragNDrop Or Fail    ${card_source}    ${slot_xpath}
        ${card_xpath}=    Set Variable
        ...    (${switcher_xpath}/ancestor::li[1]//div[contains(@id,'Input ${index}:') and contains(@id,'${card}') and not(contains(@id,'{Empty'))])[1]
        Wait Until Element Is Visible    xpath:${card_xpath}    timeout=15s
        Expand Tree Node By XPath    ${card_xpath}
        ${advanced_xpath}=    Set Variable    (${card_xpath}/ancestor::li[1]//div[@data-rideid='${card} Advanced'])[1]
        Wait Until Element Is Visible    xpath:${advanced_xpath}    timeout=15s
        Expand Tree Node By XPath    ${advanced_xpath}
        # Newer builds render the empty endpoint slot with a blank label instead of '{Empty DM Endpoint Slot}'.
        ${endpoint_slot_xpath}=    Set Variable
        ...    (${advanced_xpath}/ancestor::li[1]//div[contains(@id,'{Empty') or (@data-ridetype='Simpl.Base.ProjectItem' and @data-rideid='')])[1]
        Wait Until Element Is Visible    xpath:${endpoint_slot_xpath}    timeout=15s
        Click Element    xpath:${endpoint_slot_xpath}
        Add Device Without Title Verification    ${endpoint}    0
        ${endpoint_short}=    Fetch From Left    ${endpoint}    ${SPACE}(
        Wait Until Element Is Visible    xpath:(${advanced_xpath}/ancestor::li[1]//div[contains(@id,'${endpoint_short}')])[1]    timeout=15s
        ...    error=${endpoint} was not added to ${card} on Input ${index}.
    END

Add SPC BACnet Devices
    Add Device    ${SPC_BACNET_CARD}    0
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][bacnet_1.0_device_slot]    timeout=15s
    Search Device    ${SPC_BACNET_REMOTE_DEVICE}
    ${remote_source}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${SPC_BACNET_REMOTE_DEVICE}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][hardware][bacnet_remote_device_drop_target]    timeout=15s
    Execute DragNDrop Or Fail    ${remote_source}    ${CCIDE_Locators}[solution_explorer][hardware][bacnet_remote_device_drop_target]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[solution_explorer][hardware][c2i_remote_bacnet_device]    timeout=15s

Add SPC XiO Cloud Room
    Add Device Without Title Verification    ${SPC_XIO_DEVICE}    0
    Wait Until Page Contains Element
    ...    xpath://div[@data-rideid='${SPC_XIO_TREE_NAME}' and @data-ridetype='Simpl.Base.ProjectItem']    timeout=15s
    ...    error=${SPC_XIO_DEVICE} was not added to the Hardware tree.

# ----------------------------------------------------------------------------------------------------------------------
# Symbol detail view / signals
# ----------------------------------------------------------------------------------------------------------------------
Get SPC Joins XPath
    [Documentation]    Join cells of the open symbol; ``direction`` I or O narrows to inputs or outputs.
    [Arguments]    ${name}    ${direction}=${EMPTY}
    RETURN    //div[contains(@title,'${name}')]//ancestor::div[contains(@id,'DefaultSymbol')][1]//div[starts-with(@id,'join_div_') and contains(@id,'_${direction}')]

Open SPC Symbol
    [Arguments]    ${name}
    Run Keyword And Ignore Error    Click Element    ${CCIDE_Locators}[tool_bar][tool_bar_close_all_symbol_button]
    ${node_xpath}=    Get SPC Tree Node XPath    ${name}
    ${joins_xpath}=    Get SPC Joins XPath    ${name}
    Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
    ${opened}=    Set Variable    ${False}
    FOR    ${attempt}    IN RANGE    1    4
        Safe Double Click Element    xpath:${node_xpath}
        ${opened}=    Run Keyword And Return Status    Wait Until Element Is Visible    xpath:(${joins_xpath})[1]    timeout=10s
        IF    ${opened}    BREAK
        Open Context Menu for xpath    ${node_xpath}
        Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]    timeout=10s
        Safe Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        ${opened}=    Run Keyword And Return Status    Wait Until Element Is Visible    xpath:(${joins_xpath})[1]    timeout=10s
        IF    ${opened}    BREAK
        Log    Attempt ${attempt}: detail view of ${name} has no rendered joins yet.    console=yes
    END
    Should Be True    ${opened}    msg=Detail view of ${name} did not open or shows no joins.
    Run Keyword And Ignore Error    Click Element    dom:${CCIDE_ShadowRoot}[maximize]
    Expand SPC Signal Groups    ${name}

Expand SPC Signal Groups
    [Documentation]    Collapsed groups only render their header row, so expand all before reading joins.
    [Arguments]    ${name}
    ${expand_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_expand_for_logic]
    ...    replacing_value={name}    new_value=${name}
    FOR    ${_}    IN RANGE    30
        ${count}=    Get Element Count    xpath:${expand_xpath}
        IF    ${count} == 0    BREAK
        ${clicked}=    Run Keyword And Return Status    Click Element    xpath:(${expand_xpath})[last()]
        IF    not ${clicked}    BREAK
        Sleep    300ms
    END

Select SPC Signal Tab
    [Documentation]    Devices split joins into Digital/Analog/Serial tabs; logic symbols and modules have none.
    [Arguments]    ${signal_type}
    ${tab_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_type_button]
    ...    replacing_value={type}    new_value=${signal_type.title()}
    ${has_tab}=    Run Keyword And Return Status    Element Should Be Visible    ${tab_xpath}
    IF    ${has_tab}
        Click Element    ${tab_xpath}
        Sleep    500ms
    END

Get SPC Join Type
    [Documentation]    Returns digital/analog/serial for a join element from its join-<type> class.
    [Arguments]    ${join}    ${side}
    ${classes}=    Execute Javascript
    ...    var el = arguments[0]; var parts = [String(el.className)];
    ...    var row = el.closest('[class*="join-"]'); if (row) { parts.push(String(row.className)); }
    ...    el.querySelectorAll('[class*="join-"]').forEach(function (c) { parts.push(String(c.className)); });
    ...    return parts.join(' ');
    ...    ARGUMENTS    ${join}
    ${match}=    Evaluate    re.search(r'join-(digital|analog|serial)', $classes)    modules=re
    IF    $match    RETURN    ${match.group(1)}
    # Device tabs use I<type>L<n> codes: 1=digital, 2=analog, 3=serial.
    ${fallback}=    Evaluate    {'1': 'digital', '2': 'analog', '3': 'serial'}.get($side[1:2], '')
    RETURN    ${fallback}

Find SPC Pin
    [Documentation]    Returns the side (e.g. O1L3) of the first unused ``direction`` join of ``signal_type`` on the
    ...                open symbol, or ${None}.
    [Arguments]    ${name}    ${direction}    ${signal_type}
    Select SPC Signal Tab    ${signal_type}
    ${type_lower}=    Convert To Lower Case    ${signal_type}
    ${joins_xpath}=    Get SPC Joins XPath    ${name}    ${direction}
    @{joins}=    Get WebElements    xpath:${joins_xpath}
    FOR    ${join}    IN    @{joins}
        ${join_id}=    Get Element Attribute    ${join}    id
        ${side}=    Evaluate    $join_id.rsplit('_', 1)[-1]
        IF    $name + '|' + $side in $SPC_USED_PINS    CONTINUE
        ${text}=    Get Text    ${join}
        IF    '[~' in $text    CONTINUE
        ${join_type}=    Get SPC Join Type    ${join}    ${side}
        IF    $join_type == $type_lower    RETURN    ${side}
    END
    RETURN    ${None}

Find SPC Named Join
    [Documentation]    Returns the side and type of the first ``direction`` join that has a signal name, or ${None} twice.
    [Arguments]    ${name}    ${direction}=${EMPTY}
    ${joins_xpath}=    Get SPC Joins XPath    ${name}    ${direction}
    @{joins}=    Get WebElements    xpath:${joins_xpath}
    FOR    ${join}    IN    @{joins}
        ${text}=    Get Text    ${join}
        ${text}=    Strip String    ${text}
        IF    $text == '' or '[~' in $text or $text.startswith('//')    CONTINUE
        ${join_id}=    Get Element Attribute    ${join}    id
        ${side}=    Evaluate    $join_id.rsplit('_', 1)[-1]
        ${join_type}=    Get SPC Join Type    ${join}    ${side}
        IF    $join_type == ''    CONTINUE
        RETURN    ${side}    ${join_type}
    END
    RETURN    ${None}    ${None}

Verify SPC Selected Signal Color
    [Documentation]    Checks the text colour of the currently selected join: black = routed, red = unrouted.
    [Arguments]    ${signal_type}    ${expected}    ${label}
    ${color}=    Get Color Of the Text    ${signal_type}
    IF    '${expected}' == 'black'
        Should Be Equal As Strings    ${color}    ${SPC_BLACK}    msg=${label} expected black (routed), got ${color}.
    ELSE
        Should Match Regexp    ${color}    ${SPC_RED_PATTERN}    msg=${label} expected red (unrouted), got ${color}.
    END

Generate SPC Signal Names
    [Documentation]    Opens each symbol's detail view, runs Ctrl+Shift+H and checks signal names were generated.
    [Arguments]    @{names}
    FOR    ${name}    IN    @{names}
        ${node_xpath}=    Get SPC Tree Node XPath    ${name}
        Wait For Project Explorer Element With Scroll Fallback    xpath:${node_xpath}    timeout=10s
        Scroll Element Into View    xpath:${node_xpath}
        Generate Names to Signal using Control Shift H    ${name}
        Open SPC Symbol    ${name}
        ${side}    ${join_type}=    Find SPC Named Join    ${name}
        Should Not Be Equal    ${side}    ${None}    msg=Ctrl+Shift+H did not generate signal names on ${name}.
        Close Device Logic Module
    END

Verify SPC Signals Unrouted
    [Documentation]    Checks the first named input and output join of each symbol is shown red (unrouted).
    [Arguments]    @{names}
    FOR    ${name}    IN    @{names}
        Open SPC Symbol    ${name}
        FOR    ${direction}    IN    I    O
            ${side}    ${join_type}=    Find SPC Named Join    ${name}    ${direction}
            IF    $side is None
                Log    ${name} has no named ${direction} join to check.    console=yes
                CONTINUE
            END
            Get Signal Text    ${name}    ${side}
            Verify SPC Selected Signal Color    ${join_type}    red    ${name} ${side}
        END
        Close Device Logic Module
    END

# ----------------------------------------------------------------------------------------------------------------------
# Routing
# ----------------------------------------------------------------------------------------------------------------------
Get SPC Source Signal Name
    [Arguments]    ${source}    ${source_side}    ${signal_type}
    ${signal_name}=    Get Signal Text    ${source}    ${source_side}
    ${signal_name}=    Strip String    ${signal_name}
    IF    $signal_name == '' or $signal_name.startswith('//')
        ${index}=    Get Length    ${SPC_ROUTES}
        ${signal_name}=    Set Variable    spc_${signal_type.lower()}_${index + 1}
        Add Signal name to Logic    ${source}    ${source_side}    ${signal_name}
    END
    RETURN    ${signal_name}

Route SPC Signal
    [Documentation]    Routes the first unused output of a source to the first unused input of the same type on a
    ...                target by giving the target input the source signal name. Candidates are tried in order;
    ...                returns the created route.
    [Arguments]    ${sources}    ${targets}    ${signal_types}
    FOR    ${signal_type}    IN    @{signal_types}
        FOR    ${source}    IN    @{sources}
            Open SPC Symbol    ${source}
            ${source_side}=    Find SPC Pin    ${source}    O    ${signal_type}
            IF    $source_side is None
                Close Device Logic Module
                CONTINUE
            END
            ${signal_name}=    Get SPC Source Signal Name    ${source}    ${source_side}    ${signal_type}
            Close Device Logic Module
            FOR    ${target}    IN    @{targets}
                IF    $target == $source    CONTINUE
                Open SPC Symbol    ${target}
                ${target_side}=    Find SPC Pin    ${target}    I    ${signal_type}
                IF    $target_side is None
                    Close Device Logic Module
                    CONTINUE
                END
                Add Signal name to Logic    ${target}    ${target_side}    ${signal_name}
                ${actual}=    Get Signal Text    ${target}    ${target_side}
                Should Be Equal As Strings    ${actual}    ${signal_name}
                Close Device Logic Module
                Append To List    ${SPC_USED_PINS}    ${source}|${source_side}    ${target}|${target_side}
                &{route}=    Create Dictionary    source=${source}    source_side=${source_side}    target=${target}
                ...    target_side=${target_side}    signal=${signal_name}    type=${signal_type}
                Append To List    ${SPC_ROUTES}    ${route}
                Log    Routed ${signal_type} '${signal_name}': ${source} ${source_side} -> ${target} ${target_side}    console=yes
                RETURN    ${route}
            END
        END
    END
    Fail    No free ${signal_types} output on ${sources} with a matching input on ${targets}.

SPC Signal Routing Pane Should List
    [Arguments]    ${signal_name}    @{symbol_names}
    ${pane_text}=    Execute Javascript
    ...    var pane = document.evaluate(arguments[0], document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
    ...    return pane ? pane.textContent : '';
    ...    ARGUMENTS    ${CCIDE_Locators}[signal_routing][pane_container]
    Should Contain    ${pane_text}    ${signal_name}    msg=Signal Routing pane does not show signal ${signal_name}.
    FOR    ${symbol_name}    IN    @{symbol_names}
        Should Contain    ${pane_text}    ${symbol_name}    msg=Signal Routing pane for ${signal_name} does not list ${symbol_name}.
    END

Verify SPC Route
    [Documentation]    Both route ends show the same signal in black and Signal Routing (F2) lists both endpoints.
    [Arguments]    ${source}    ${source_side}    ${target}    ${target_side}    ${signal_type}
    Open SPC Symbol    ${source}
    Select SPC Signal Tab    ${signal_type}
    ${signal_name}=    Get Signal Text    ${source}    ${source_side}
    Should Not Be Empty    ${signal_name}    msg=${source} ${source_side} has no signal name.
    Verify SPC Selected Signal Color    ${signal_type}    black    ${source} ${source_side}
    Open Signal Routing Pane With Shortcut
    Validate Signal Routing Pane Is Visible
    Wait Until Keyword Succeeds    15s    1s
    ...    SPC Signal Routing Pane Should List    ${signal_name}    ${source}    ${target}
    Close Device Logic Module
    Open SPC Symbol    ${target}
    Select SPC Signal Tab    ${signal_type}
    ${target_signal}=    Get Signal Text    ${target}    ${target_side}
    Should Be Equal As Strings    ${target_signal}    ${signal_name}
    Verify SPC Selected Signal Color    ${signal_type}    black    ${target} ${target_side}
    Close Device Logic Module

Verify All SPC Routes
    FOR    ${route}    IN    @{SPC_ROUTES}
        Verify SPC Route    ${route}[source]    ${route}[source_side]    ${route}[target]    ${route}[target_side]    ${route}[type]
    END

# ----------------------------------------------------------------------------------------------------------------------
# Build
# ----------------------------------------------------------------------------------------------------------------------
Get SPC Epoch
    ${now}=    Evaluate    time.time()    modules=time
    RETURN    ${now}

Prepare SPC Build
    [Documentation]    Saves the solution and drains the browser console so only build-time errors are checked.
    Click On Save in ToolBar Menu
    Sleep    2s
    Run Keyword And Ignore Error    Get Browser Console Log
    ${previous_output}=    Get SPC Build Output
    Set Suite Variable    ${SPC_PREVIOUS_BUILD_OUTPUT}    ${previous_output}
    ${since}=    Get SPC Epoch
    RETURN    ${since}

Press SPC Build Shortcut
    ${os_name}=    Get Operating System Name
    Click Element    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    IF    '${os_name}'=='Darwin'
        Run Process    osascript    -e    tell application "Crestron Construct" to activate
        ...    -e    tell application "System Events" to key code 111
    ELSE
        SeleniumLibrary.Press Keys    ${None}    F12
    END
    Wait Until Keyword Succeeds    30s    500ms    SPC Build Should Have Started

SPC Build Should Have Started
    ${running}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
    IF    ${running}    RETURN
    SPC Build Should Be Finished

Get SPC Build Output
    [Documentation]    Build Output renders one console-output-id element per line, so join all of them.
    ${output}=    Execute Javascript
    ...    var nodes = document.querySelectorAll('[id*="console-output-id"]');
    ...    return Array.from(nodes).map(function (n) { return n.textContent; }).join(String.fromCharCode(10));
    RETURN    ${output}

SPC Build Should Be Finished
    ${running}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
    Should Not Be True    ${running}    msg=Build is still running.
    ${output}=    Get SPC Build Output
    # Output left over from the previous build stays until the new build clears it.
    Should Not Be Equal    ${output}    ${SPC_PREVIOUS_BUILD_OUTPUT}    msg=Build Output still shows the previous build.
    # 'Clean project finished' alone must not count as a finished build.
    ${finished}=    Evaluate    re.search(r'build[^\\n]*finished|\\.lpz', $output.lower()) is not None    modules=re
    Should Be True    ${finished}    msg=Build has not reported completion yet.
    RETURN    ${output}

SPC Cancel Build Enabled
    [Documentation]    Opens the Build menu and returns whether Cancel Build is enabled; closes the menu when it is not.
    Click Element    xpath:${CCIDE_Locators}[menu][build][build_link]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][build][cancel_build]    timeout=5s
    ${disabled}=    Run Keyword And Return Status
    ...    Page Should Contain Element    xpath:${CCIDE_Locators}[menu][build][cancel_build_disable]
    IF    ${disabled}    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    RETURN    ${{not $disabled}}

Wait For SPC Build To Finish
    [Documentation]    Waits for the build; if it runs past ``timeout`` it is cancelled (Build > Cancel Build) and
    ...                restarted with ``restart_keyword``, up to ``retries`` times.
    [Arguments]    ${restart_keyword}=Start SPC Build From Toolbar    ${timeout}=10 min    ${retries}=1
    Wait Until Element Is Visible    ${CCIDE_Locators}[build_output][console_output_id]    timeout=60s
    FOR    ${attempt}    IN RANGE    ${retries} + 1
        ${finished}    ${output}=    Run Keyword And Ignore Error
        ...    Wait Until Keyword Succeeds    ${timeout}    5s    SPC Build Should Be Finished
        IF    '${finished}' == 'PASS'
            Log    Build output: ${output}
            RETURN    ${output}
        END
        # Cancel Build is disabled when no build is running, so there is nothing to stop.
        ${can_cancel}=    SPC Cancel Build Enabled
        IF    not ${can_cancel}
            ${output}=    Get SPC Build Output
            Log Screenshot and Fail    No build is running but Build Output does not report completion: ${output}
        END
        IF    ${attempt} == ${retries}    BREAK
        Log    Build still running after ${timeout}; cancelling and rebuilding (attempt ${attempt + 1}).    level=WARN
        Click Cancel SPC Build
        ${previous_output}=    Get SPC Build Output
        Set Suite Variable    ${SPC_PREVIOUS_BUILD_OUTPUT}    ${previous_output}
        Run Keyword    ${restart_keyword}
    END
    Log Screenshot and Fail    Build did not finish within ${timeout} after ${retries} rebuild(s).

Cancel SPC Build
    # Cancel Build is still disabled for a moment after the build starts, so poll it while the build is running.
    Wait Until Keyword Succeeds    30s    1s    SPC Cancel Build Should Be Enabled
    Click Cancel SPC Build

SPC Cancel Build Should Be Enabled
    ${running}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]
    IF    not ${running}
        ${output}=    Get SPC Build Output
        Fail    Build finished before Cancel Build became available. Build output: ${output}
    END
    ${can_cancel}=    SPC Cancel Build Enabled
    Should Be True    ${can_cancel}    msg=Cancel Build is disabled while a build is running.

Click Cancel SPC Build
    [Documentation]    Expects the Build menu to be open with Cancel Build enabled.
    Click Element    xpath:${CCIDE_Locators}[menu][build][cancel_build]
    Wait Until Element Is Not Visible    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]    timeout=120s
    ...    error=Build did not stop after Cancel Build.

Start SPC Build From Toolbar
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    timeout=10s
    Click Element    xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    Wait Until Keyword Succeeds    30s    500ms    SPC Build Should Have Started

Start SPC Build From Solution Explorer
    Compiling the project    type=xpath
    ...    locator=${CCIDE_Locators}[solution_explorer][details][project_hamburger_menu][build_project]

SPC LPZ Should Not Be Written
    [Arguments]    ${since}
    ${lpz_written}=    Run Keyword And Return Status    Find LPZ Written Since    ${since}
    Should Not Be True    ${lpz_written}    msg=An .lpz file was written although no successful build was expected.

Verify SPC Build Failed Without LPZ
    [Arguments]    ${since}    ${output}    ${expected_error}=incomplete symbols
    ${lower}=    Convert To Lower Case    ${output}
    Should Contain    ${lower}    build finished with errors    msg=Build was expected to fail. Build output: ${output}
    Should Contain    ${lower}    ${expected_error}    msg=Compiler message does not mention '${expected_error}'. Build output: ${output}
    SPC LPZ Should Not Be Written    ${since}

Verify SPC Build Succeeded
    [Documentation]    Fails on compiler errors (and warnings unless allowed), a missing .lpz, or Dev Console errors.
    [Arguments]    ${since}    ${output}    ${allow_warnings}=${True}
    ${lower}=    Convert To Lower Case    ${output}
    Should Not Contain    ${lower}    build finished with errors    msg=Build failed. Build output: ${output}
    Should Contain    ${lower}    .lpz    msg=Build output does not report an .lpz file. Build output: ${output}
    IF    not ${allow_warnings}
        Page Should Not Contain Element    xpath:${CCIDE_Locators}[build_output][console_output_build_with_warning]
        ...    message=Build reported warnings. Build output: ${output}
    END
    ${lpz_path}=    Wait Until Keyword Succeeds    30s    1s    Find LPZ Written Since    ${since}
    Verify No JavaScript Console Errors
    RETURN    ${lpz_path}

Build SPC Project From Solution Explorer
    ${since}=    Prepare SPC Build
    Start SPC Build From Solution Explorer
    ${output}=    Wait For SPC Build To Finish    Start SPC Build From Solution Explorer
    ${lpz_path}=    Verify SPC Build Succeeded    ${since}    ${output}
    RETURN    ${lpz_path}

Build SPC Project From Toolbar
    [Arguments]    ${allow_warnings}=${True}
    ${since}=    Prepare SPC Build
    Start SPC Build From Toolbar
    ${output}=    Wait For SPC Build To Finish    Start SPC Build From Toolbar
    ${lpz_path}=    Verify SPC Build Succeeded    ${since}    ${output}    ${allow_warnings}
    RETURN    ${lpz_path}

Start And Cancel SPC Build From Toolbar
    ${since}=    Prepare SPC Build
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    timeout=10s
    Click Element    xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[build_output][console_output_build_in_progress]    timeout=30s
    ...    error=Build did not start from the toolbar.
    Cancel SPC Build
    ${output}=    Get SPC Build Output
    ${lower}=    Convert To Lower Case    ${output}
    Should Contain    ${lower}    cancel    msg=Build Output does not report the cancellation. Build output: ${output}
    Should Not Contain    ${lower}    build project finished    msg=Build completed instead of being cancelled. Build output: ${output}
    SPC LPZ Should Not Be Written    ${since}
    # Application must stay responsive after the cancel.
    Wait Until Element Is Enabled    xpath:${CCIDE_Locators}[tool_bar][tool_bar_build_button]    timeout=10s
    Toggle Programming

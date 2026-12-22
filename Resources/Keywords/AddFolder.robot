*** Settings ***
Library                                                                                       Collections
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
${add_folder_sol_name}                                                                       addfoldsol
${add_folder_proj_name}                                                                      addfoldproj
${level}                                                                                     9
${logic_name}                                                                                Interlock
${tsw_1070}                                                                                  TSW-1070
${xpanel}                                                                                    Xpanel
${cresnet}                                                                                   Cresnet
${digital}                                                                                   0
${analog}                                                                                    123
${serial}                                                                                    ser
${folder_name}                                                                               TestFolder


*** Keywords ***

Get Folder XPath By Name
    [Arguments]    ${folder_name}
    [Documentation]    Resolves the configured programming-tree folder locator for a folder name.
    ${folder_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_name_in_tree]
    ...    replacing_value={folder_name}    new_value=${folder_name}
    RETURN    ${folder_xpath}

Click to Expand the Programming Tree

    Wait Until Element is visible                                                                xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][programming_toggle_right]            timeout=3s
    log                                                                                          waitiing                 console=yes

    Click Element                                                                                xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][programming_toggle_right]

    Wait Until Element is visible                                                                xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][programming_toggle_down]           timeout=3s


Select any existing subfolder in the Programming Tree
    ${status}                                                                                    Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible
    ...                                                                                          locator=xpath:${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_icon]
    IF                                                                                           ${status}==True
        Click Element                                                                                xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][programming][sub_folder][sub_folder_icon]
        Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]
        ...                                                                                          timeout=5s
    ELSE
        Log                                                                                          message=No Subfolder Exists        console=yes
    END


Add multiple folder parallel to each other using Alt + S
      ${status}                                                                                   Run Keyword And Return Status
    ...                                                                                          Element Should Be Visible
    ...                                                                                          locator=xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    IF                                                                                           ${status}==True
        Log                                                                                      executing js        console=yes
        # Execute Javascript                                                                       ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming].click();
        Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
        #Log                                                                                      after executing js        console=yes
        Sleep                                                                                    2s
        SeleniumLibrary.Press Keys                                                               ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]        ALT+s        ENTER
        Sleep                                                                                    0.2s
        SeleniumLibrary.Press Keys                                                               ${None}        ENTER
        Sleep                                                                                    1s
        Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_icon]        timeout=10s
        Sleep                                                                                    2s
    ELSE
        Log                                                                                      message=No Subfolder Exists
    END

    Take Screenshot
    Sleep                                                                                        2s

Add folder within folder (nesting folders) till level 10
    [Arguments]                                                                                  ${level}
    ${level}                                                                                     Convert To Integer        ${level}
    Log                                                                                          ${level}
    ${parent}                                                                                    Set Variable        S-1

    # Alt+S inserts the subsystem under the focused tree node. After the rename is
    # committed, focus can fall back to another node (seen on macOS), so focus the
    # parent explicitly before every insert.
    FOR                                                                                          ${i}      IN RANGE    1    ${level}
        ${parent_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...    replacing_value={name}    new_value=${parent} : New Subsystem
        Wait Until Element Is Visible                                                            xpath:${parent_xpath}    timeout=10s
        Click Element                                                                            xpath:${parent_xpath}
        Wait For Condition
        ...    return document.activeElement !== null && document.activeElement.id === "${parent} : New Subsystem";
        ...    timeout=5s
        SeleniumLibrary.Press Keys                                                               ${None}        ALT+s        ENTER
        Sleep                                                                                    0.2s
        SeleniumLibrary.Press Keys                                                               ${None}        ENTER
        ${child}                                                                                 Set Variable        ${parent}.1
        ${new_folder_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...    replacing_value={name}    new_value=${child} : New Subsystem
        Wait Until Element Is Visible                                                            xpath:${new_folder_xpath}    timeout=10s
        ${parent}                                                                                Set Variable        ${child}
    END
    Sleep                                                                                        1s
    # validation
    # ${count}                                                                                     Get Element Count        ${CCIDE_Locators}[solution_explorer][programming][programming_no_of_folders]
    # Log                                                                                          ${count}
    # Should Be Equal                                                                              ${count}                 ${level}

Type in Speedkey text box to provide desired symbol inside different levels of folder
    ${Base}                                                                                      Set Variable        S-1
    ${newval}                                                                                    Set Variable        ${Base}
    FOR                                                                                          ${i}        IN RANGE        1                           ${level}
        ${new_folder_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...    replacing_value={name}    new_value=${newval} : New Subsystem
        Wait Until Element Is Visible                                                                xpath:${new_folder_xpath}    timeout=10s
        Click Element                                                                                xpath:${new_folder_xpath}
        Wait Until Element Is Visible                                                                ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]        timeout=3s
        # Validation
        Wait Until Element Is Visible                                                                ${CCIDE_Locators}[speed_key][speed_key_message]        timeout=10s
        Click Element                                                                                xpath:${new_folder_xpath}
        ${newval}                                                                                    Set Variable                 ${newval}.1
    END

Press Enter to add desired symbol into current subfolder in Programming Tree
    ${Base}                                                                                      Set Variable      S-1
    ${newval}                                                                                    Set Variable        ${Base}
    FOR                                                                                          ${i}         IN RANGE           1                           ${level}
        ${new_folder_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...    replacing_value={name}    new_value=${newval} : New Subsystem
        Wait Until Element Is Visible                                                            xpath:${new_folder_xpath}    timeout=10s
        Click Element                                                                            xpath:${new_folder_xpath}
        # ${status}                                                                                  Run Keyword And Ignore Error        Should Be Equal           ${Base}            ${newval}
        # IF                                                                                         $status==False
        #                                                                                            ${newval}        Set Variable          ${newval}.1
        # END
        ${logicnew}                                                                                  Set Variable           ${newval}.2
        # Validation
        Wait Until Element Is Visible                                                                ${CCIDE_Locators}[speed_key][speed_key_message]         timeout=5s
        SeleniumLibrary.Press Keys                                                                   ${None}         IL                  ENTER
        Sleep                                                                                        2s
        ${logic_xpath}=    Custom Dynamically Change the XPath
        ...    ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_id_match]
        ...    replacing_value={name}    new_value=${logicnew} : ${logic_name}
        Wait Until Element Is Visible                                                                xpath:${logic_xpath}    timeout=5s
        ${newval}                                                                                    Set Variable                    ${newval}.1
    END

Add TSW-1070, Xpanel, Cresnet device
    Click Element                                                                                xpath:${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[menu][view][restore_default_layout]                timeout=5s
    Click Element                                                                                xpath:${CCIDE_Locators}[menu][view][restore_default_layout]
    Sleep                                                                                        2s
    # ${status}                                                                                  Run Keyword And Ignore Error
    Element Should Be Visible                                                                    dom:${CCIDE_ShadowRoot}[devices]
    # IF                                                                                         ${status}==True
    Click Element                                                                                dom:${CCIDE_ShadowRoot}[devices]
    # END
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][all]              timeout=5s
    Click Element                                                                                xpath:${CCIDE_Locators}[devices][all]
    # TSW1050
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][all_selcted]           timeout=5s
    Input Text                                                                                   xpath:${CCIDE_Locators}[devices][search_box]            text=${tsw_1070}
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][tsw1070_label]                         timeout=10s
    Double Click Element                                                                         locator=xpath:${CCIDE_Locators}[devices][tsw1070_label]
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][tsw1070device]             timeout=5s
    # XPanel
    Click Element                                                                                xpath:${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                   xpath:${CCIDE_Locators}[devices][search_box]              text=${xpanel}
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][xpanel_label]            timeout=10s
    Scroll Element Into View                                                                      xpath:${CCIDE_Locators}[devices][xpanel_label]   
    Double Click Element                                                                         locator=xpath:${CCIDE_Locators}[devices][xpanel_label]
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][xpanel_tree_node]           timeout=5s
    # Cresnet
    Click Element                                                                                xpath:${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                   ${CCIDE_Locators}[devices][search_box]          text=${cresnet}
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][cresnet_amp_label]           timeout=10s
    Double Click Element                                                                         locator=xpath:${CCIDE_Locators}[devices][cresnet_amp_label]
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][cresnet_in_tree]             timeout=5s


Check signal edit for blank signal with single click of mouse Device
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[devices][tsw1070device]
    ...                                                                                          timeout=3s
    Double Click Element                                                                         xpath:${CCIDE_Locators}[devices][tsw1070device] 
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[signals][signal_input_id]
    ...                                                                                          timeout=5s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_input_id]
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[signals][signal_selcted]
    ...                                                                                          timeout=5s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_selcted] 
    #                                                                                            Validaton whether the signal is active or not 
    Signal Edit BackgroudColor                                                                   background_color=rgba(235, 235, 235, 1)           type=digital
    SeleniumLibrary.Press Keys                                                                   ${None}        ${digital}        
    Sleep                                                                                        1s
    SeleniumLibrary.Press Keys                                                                   ${None}        ENTER
    Sleep                                                                                        2s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_input_id]
    Sleep                                                                                        2s
    Signal Edit Color                                                                            original_color=rgba(219, 26, 26, 0.98)
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[signals][signal_activate]    timeout=10s

Check signal edit for signal having existing name with single click of mouse Device
    ${signal_xpath}=    Dynamic XPath Change for Signals    device_logic_module_name=${tsw_1070}    signal_side=I1L2
    Click Element                                                                                xpath:${signal_xpath}
    Signal Edit BackgroudColor                                                                   background_color=rgba(235, 235, 235, 1)                 type=digital
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}        ${digital}
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}        ENTER
    Sleep                                                                                        3s
    Signal Edit Color                                                                            original_color=rgba(219, 26, 26, 0.98)
    ${active_cell_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_active_cell_by_device_side]
    ...    replacing_value={device_name}    new_value=${tsw_1070}
    ${active_cell_xpath}=    Custom Dynamically Change the XPath
    ...    ${active_cell_xpath}
    ...    replacing_value={signal_side}    new_value=I1L3
    Wait Until Element Is Visible                                                                xpath:${active_cell_xpath}    timeout=10s

Check signal edit with single click on digital join Device
   Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][signal_digital_button]           timeout=3s
   Click Element                                                                                 xpath:${CCIDE_Locators}[signals][signal_digital_button]
   Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][signal_input_id]           timeout=5s
   Click Element                                                                                 xpath:${CCIDE_Locators}[signals][signal_input_id]
   Wait Until Element Is Visible                                                                 xpath:${CCIDE_Locators}[signals][signal_selcted]         timeout=3s
   Click Element                                                                                 xpath:${CCIDE_Locators}[signals][signal_selcted] 
    #                                                                                            Validaton whether the signal is active or not 
    Sleep                                                                                        3s
    Signal Edit BackgroudColor                                                                   background_color=rgba(235, 235, 235, 1)          type=digital
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}        ${digital}
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}        ENTER
    Sleep                                                                                        2s
    Signal Edit Color                                                                            original_color=rgba(219, 26, 26, 0.98)


Check signal edit with single click on analog join Device
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[signals][signal_analog_button]          timeout=3s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_analog_button]
    Sleep                                                                                        3s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_input_id]
    # Validation to check the background color RED
    Signal Edit BackgroudColor                                                                   background_color=rgba(235, 235, 235, 1)          type=analog
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}         ${analog}
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}         ENTER
    Sleep                                                                                        2s
    Signal Edit Color                                                                            original_color=rgba(219, 26, 26, 0.98)

Check signal edit with single click on serial join Device
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[signals][signal_serial_button]               timeout=3s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_serial_button]
    Sleep                                                                                        3s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_input_id]
    # Validation to check the background color Grey
    Signal Edit BackgroudColor                                                                   background_color=rgba(235, 235, 235, 1)               type=serial
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}           ${serial}
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}         ENTER
    Sleep                                                                                        2s
    Signal Edit Color                                                                            original_color=rgba(219, 26, 26, 0.98)
    

Check signal edit with single click on ambigious join
    Check signal edit with single click on serial join Device

check signal edit on first signal
    Check signal edit with single click on digital join Device

check signal edit on last signal
    ${signal_11}=    Custom Dynamically Change the XPath
    ...              ${CCIDE_Locators}[signals][signal_by_num]
    ...              replacing_value={num}    new_value=11
    ${signal_20}=    Custom Dynamically Change the XPath
    ...              ${CCIDE_Locators}[signals][signal_by_num]
    ...              replacing_value={num}    new_value=20
    Execute JavaScript                                                                           window.document.evaluate("${signal_11}", document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue.scrollIntoView()
    Wait Until Element is visible                                                                xpath:${signal_11}                  timeout=10s
    Set Focus To Element                                                                         xpath:${signal_11}
    
    Click Element                                                                                xpath:${signal_20}
    Signal Edit BackgroudColor                                                                   background_color=rgba(235, 235, 235, 1)            type=digital
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}       0
    Sleep                                                                                        2s
    SeleniumLibrary.Press Keys                                                                   ${None}       ENTER
    Sleep                                                                                        2s
    # validating wether after hitting enter is it going to show selcted bgcolor and color
    Signal Edit BackgroudColor                                                                   background_color=rgba(235, 235, 235, 1)           type=digital
    Signal Edit Color                                                                            original_color=rgba(219, 26, 26, 0.98)

check signal edit after expanding device symbol
    ${plus_count}=                                                                               Get Element Count        ${CCIDE_Locators}[signals][signal_expand]
    ${status}                                                                                    Evaluate            ${plus_count}>0
    IF                                                                                            ${status}
        Wait Until Page Contains Element                                                         ${CCIDE_Locators}[signals][signal_expand]        timeout=10s
        Open Context Menu                                                                        ${CCIDE_Locators}[signals][signal_expand]
        Wait Until Element Is Visible                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][expand_all]        timeout=5s
        Click Element                                                                            ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][expand_all]
        Sleep                                                                                    2s
    END
    Element Should Be Visible                                                                    dom:${CCIDE_ShadowRoot}[maximize]
    Click Element                                                                                dom:${CCIDE_ShadowRoot}[maximize]
    Sleep                                                                                        1s
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[signals][signal_input_id]         timeout=5s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_input_id]
    Signal Edit BackgroudColor                                                                   background_color=rgba(235, 235, 235, 1)           type=digital
    Sleep                                                                                        1s
    SeleniumLibrary.Press Keys                                                                   ${None}        ${digital}
    Sleep                                                                                        1s
    SeleniumLibrary.Press Keys                                                                   ${None}        ENTER
    Sleep                                                                                        1s
    Signal Edit Color                                                                            original_color=rgba(219, 26, 26, 0.98)

check keyboard navigation till last element of device
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[signals][signal_analog_button]             timeout=3s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_analog_button]
    Sleep                                                                                        3s
    Wait Until Element Is Visible                                                                xpath:${CCIDE_Locators}[signals][signal_digital_button]          timeout=3s
    Click Element                                                                                xpath:${CCIDE_Locators}[signals][signal_digital_button]
    Sleep                                                                                        3s
    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][signal_selcted]
    ...                                                                                          timeout=3s
    Click Element                                                                                ${CCIDE_Locators}[signals][signal_selcted]
    FOR                                                                                          ${i}    IN RANGE    1    10
        ${i}=                                                                                    Convert To String           item=${i}
        Log                                                                                      ${i}
        ${xpath}=                                                                                Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_no]
        ...                                                                                      replacing_value={no}        new_value=${i}
        # validation
        Log                                                                                      ${xpath}
        Wait Until Element Is Visible                                                            ${xpath}
        ...                                                                                      timeout=6s
        SeleniumLibrary.Press Keys                                                               ${xpath}        ARROW_DOWN
        Sleep                                                                                    2s
    END
    @{list}=                                                                                     Create List        A    B    C    D    E    F
    FOR                                                                                          ${i}        IN        @{list}
        ${i}=                                                                                    Convert To String        item=${i}
        Log                                                                                      ${i}
        ${xpath}=                                                                                Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_no]
        ...                                                                                      replacing_value={no}        new_value=${i}
        Log                                                                                      ${xpath}
        Wait Until Element Is Visible                                                            ${xpath}
        ...                                                                                      timeout=6s
        SeleniumLibrary.Press Keys                                                               ${xpath}     ARROW_DOWN
        Sleep                                                                                    2s
    END
    FOR                                                                                          ${i}        IN RANGE        10    20    
        ${i}=                                                                                    Convert To String            item=${i}
        Log                                                                                      ${i}
        ${xpath}=                                                                                Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_no]
        ...                                                                                      replacing_value={no}        new_value=${i}
        # validation
        Log                                                                                      ${xpath}
        Wait Until Element Is Visible                                                            ${xpath}
        ...                                                                                      timeout=6s
        SeleniumLibrary.Press Keys                                                               ${xpath}        ARROW_DOWN
        Sleep                                                                                    2s
    END
    @{list2}=                                                                                    Create List        1A    1B    1C    1D        1E        1F
     FOR                                                                                         ${i}    IN    @{list2}
        ${i}=                                                                                    Convert To String    item=${i}
        Log                                                                                      ${i}
        ${xpath}=                                                                                Custom Dynamically Change the XPath
        ...                                                                                      ${CCIDE_Locators}[signals][signal_selcted_no]
        ...                                                                                      replacing_value={no}        new_value=${i}
        Log                                                                                      ${xpath}
        Wait Until Element Is Visible                                                            ${xpath}
        ...                                                                                      timeout=6s
        SeleniumLibrary.Press Keys                                                               ${xpath}        ARROW_DOWN
        Sleep                                                                                    2s
    END

    Wait Until Element Is Visible                                                                ${CCIDE_Locators}[signals][signal_selcted]    timeout=4s


    
Validate Inline Edit Is Active And Focused
    [Documentation]    Verifies that inline rename textbox (input) is active and focused â€” used after Insert Subsystem context menu.

    ${active_tag}=    Execute Javascript
    ...    return document.activeElement ? document.activeElement.tagName.toLowerCase() : '';
    Should Be Equal As Strings    ${active_tag}    input

    ${is_editable}=    Execute Javascript
    ...    const el = document.activeElement;
    ...    if (!el) return false;
    ...    return !el.readOnly && !el.disabled;
    Should Be True    ${is_editable}    Inline edit textbox should be editable and focused.


Validate Ctrl R Inline Edit Is Active
    [Documentation]    Verifies that the Kendo tree inline rename is active after Ctrl+R.
    ...    Ctrl+R rename uses a k-input element inside the tree node, not a bare <input>.
    ...    Checks either: active element is an input inside the k-treeview, OR a k-treeview-editor input is present in the DOM.
    ${active}=    Execute Javascript
    ...    const el = document.activeElement;
    ...    if (!el) return false;
    ...    const tag = el.tagName.toLowerCase();
    ...    if (tag === 'input') return true;
    ...    const inTree = el.closest('.k-treeview, [id="solution-explorer-pane"]');
    ...    return inTree !== null;
    Should Be True    ${active}    Ctrl+R inline rename should be active in the tree


Validate Inline Edit Is Closed
    [Documentation]    Verifies inline edit textbox is no longer the active element after commit/cancel.
    ${active_tag}=    Execute Javascript
    ...    return document.activeElement ? document.activeElement.tagName.toLowerCase() : '';
    Should Not Be Equal As Strings    ${active_tag}    input


Type Folder Name In Inline Edit And Commit
    [Arguments]    ${folder_name}
    [Documentation]    Types folder name into currently focused inline textbox and commits with Enter.
    SeleniumLibrary.Press Keys    ${None}    CTRL+a    BACKSPACE
    Sleep    0.2s
    SeleniumLibrary.Press Keys    ${None}    ${folder_name}
    Sleep    0.2s
    SeleniumLibrary.Press Keys    ${None}    ENTER
    Wait Until Keyword Succeeds    5s    0.2s    Validate Inline Edit Is Closed


Validate Folder Node Exists By Name
    [Arguments]    ${folder_name}
    [Documentation]    Validates newly created folder appears in Programming tree.
    Log    Waiting for folder node '${folder_name}' to appear in the tree    level=INFO
    ${folder_xpath}=    Get Folder XPath By Name    ${folder_name}
    Wait Until Element Is Visible    xpath:${folder_xpath}    timeout=10s
    Element Should Be Visible    xpath:${folder_xpath}


Validate Folder Is Child Of Folder
    [Arguments]    ${child_name}    ${parent_name}    ${timeout}=10s
    [Documentation]    Validates that ${child_name} is nested inside ${parent_name}'s tree node
    ...    (i.e. ${parent_name}'s own subtree contains ${child_name}), not merely that both exist
    ...    somewhere under a common ancestor. Scopes from ${parent_name}'s own immediate containing
    ...    <li> (ancestor::li[1]) and looks for ${child_name} as a descendant of THAT li only —
    ...    using an unscoped ancestor::li (any ancestor) from the child's side would incorrectly
    ...    pass for two sibling folders that merely share a common ancestor further up the tree
    ...    (e.g. both under Programming), which is not the same as one being nested under the other.
    ...    Used after a paste to confirm the pasted folder landed inside the intended target
    ...    rather than as an unrelated sibling.
    ...    ${child_name}  - name of the folder expected to be nested under ${parent_name}
    ...    ${parent_name} - name of the folder expected to host ${child_name}
    Log    Waiting for '${child_name}' to appear nested under '${parent_name}'    level=INFO
    ${parent_child_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_child_by_name]
    ...    replacing_value={parent_name}    new_value=${parent_name}
    ${parent_child_xpath}=    Custom Dynamically Change the XPath
    ...    ${parent_child_xpath}
    ...    replacing_value={child_name}    new_value=${child_name}
    Wait Until Element Is Visible
    ...    xpath:${parent_child_xpath}
    ...    timeout=${timeout}
    Element Should Be Visible
    ...    xpath:${parent_child_xpath}


Validate Folder Is Selected
    [Arguments]    ${folder_name}
    [Documentation]    Validates that the named folder's own tree row (not just any folder row) is
    ...    currently selected (has the k-selected class). Scoped to ${folder_name}'s own node so it
    ...    catches cases where a click failed to move selection onto the intended folder (e.g. the
    ...    node was off-screen or a preceding operation left a different node selected) — an
    ...    unscoped "some folder is selected" check would pass even when the wrong folder is still
    ...    selected.
    ...    ${folder_name} - name of the folder expected to be selected
    ${folder_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_selected_by_name]
    ...    replacing_value={folder_name}    new_value=${folder_name}
    Wait Until Element Is Visible
    ...    xpath:${folder_xpath}
    ...    timeout=5s    error=Folder '${folder_name}' should be selected but its row does not have the k-selected class


Build Nested Folder Hierarchy
    [Arguments]    ${root_host}    @{level_names}
    [Documentation]    Creates a chain of nested subfolders via Alt+S, each one host to the next
    ...    (${root_host}/${level_names}[0]/${level_names}[1]/...), renaming each via the Property
    ...    Grid Comment field and validating it appears in the tree. Shared by CONSIM-5834
    ...    (nested-folder rename/drag scenarios) and CONSIM-5843 (nested-folder cut/paste).
    ...    ${root_host}      - name of the existing folder/node the first level is created under
    ...    @{level_names}    - ordered list of names to give each nested level, e.g. L1, L2, L3
    ${host}=    Set Variable    ${root_host}
    FOR    ${level_name}    IN    @{level_names}
        Add Folder Using ALT+S    host_name=${host}
        Rename/Comment New Subsystems    name=${level_name}
        Validate Folder Node Exists By Name    ${level_name}
        ${host}=    Set Variable    ${level_name}
    END


Collapse Folder
    [Arguments]    ${folder_name}
    [Documentation]    Collapses the named folder node in the Programming tree if it is currently
    ...    expanded (toggle arrow pointing down). No-op if the folder has no children or is
    ...    already collapsed.
    ...    ${folder_name} - name of the folder node to collapse
    ${toggle_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_toggle_down]
    ...    replacing_value={host_name}    new_value=${folder_name}
    ${is_expanded}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${toggle_xpath}
    IF    ${is_expanded}
        Click Element    xpath:${toggle_xpath}
    END


Collapse Nested Folder Hierarchy
    [Arguments]    @{level_names}
    [Documentation]    Collapses each folder in @{level_names}, innermost first, so the tree
    ...    renders a shallower DOM before subsequent operations (e.g. cut/paste of a deep
    ...    hierarchy).
    ...    @{level_names} - ordered list of folder names from outermost/root to innermost
    @{reversed_names}=    Copy List    ${level_names}
    Reverse List    ${reversed_names}
    FOR    ${level_name}    IN    @{reversed_names}
        Collapse Folder    ${level_name}
    END


Expand Folder
    [Arguments]    ${folder_name}
    [Documentation]    Expands the named folder node in the Programming tree if it is currently
    ...    collapsed (toggle arrow pointing right). No-op if the folder has no children or is
    ...    already expanded.
    ...    ${folder_name} - name of the folder node to expand
    ${toggle_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_toggle_right]
    ...    replacing_value={host_name}    new_value=${folder_name}
    ${is_collapsed}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${toggle_xpath}
    IF    ${is_collapsed}
        Click Element    xpath:${toggle_xpath}
    END


Expand Nested Folder Hierarchy
    [Arguments]    @{level_names}
    [Documentation]    Expands each folder in @{level_names}, outermost first, so each level's
    ...    children are rendered in the DOM before expanding the next level down. Used after a
    ...    cut/paste of a collapsed nested hierarchy, since collapsed tree nodes do not render
    ...    their descendants in the DOM until expanded.
    ...    @{level_names} - ordered list of folder names from outermost/root to innermost
    FOR    ${level_name}    IN    @{level_names}
        Validate Folder Node Exists By Name    ${level_name}
        Expand Folder    ${level_name}
    END


Rename Via Property Grid And Validate
    [Arguments]    ${new_name}
    [Documentation]    Renames the currently selected folder via Property Grid Comment (no click needed â€” folder already selected),
    ...    validates the new name appears in tree and folder stays selected.
    ${expected_name}=    Set Variable If    '${new_name}' == ''    ${DEFAULT_FOLDER_NAME}    ${new_name}
    Rename Folder Via Property Grid Comment    ${new_name}
    Validate Folder Node Exists By Name    ${expected_name}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]    timeout=5s


Verify Property Grid Comment Is Editable
    [Arguments]    ${folder_name}
    [Documentation]    Clicks the named folder, waits for Property Grid to show, then verifies Comment field is enabled and editable.
    ${folder_xpath}=    Get Folder XPath By Name    ${folder_name}
    Click Element    xpath:${folder_xpath}
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[property_grid_properites][general_property]    timeout=5s
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[property_grid_properites][general_prop][comment]    timeout=5s
    Click Element    ${CCIDE_Locators}[properties][comment]
    Element Should Be Enabled    ${CCIDE_Locators}[properties][comment]


Rename Folder Via Property Grid Comment
    [Arguments]    ${new_name}
    [Documentation]    Renames folder via Property Grid Comment field. Pass ${EMPTY} to clear and apply default name.
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=5s
    Click Element                    ${CCIDE_Locators}[properties][comment]
    SeleniumLibrary.Press Keys       ${CCIDE_Locators}[properties][comment]    CTRL+a    BACKSPACE
    Sleep    0.2s
    IF    '${new_name}' != ''
        Input Text    ${CCIDE_Locators}[properties][comment]    ${new_name}
        Sleep    0.2s
    END
    SeleniumLibrary.Press Keys       ${CCIDE_Locators}[properties][comment]    ENTER
    Sleep    1s



Create subfolder without entering custom name
    [Documentation]    Inserts a subfolder via context menu, then presses Enter without typing any name (accepts default "New Subsystem" name).
    Open Context Menu                ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep    0.5s
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]    timeout=10s
    Click Element                    ${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]
    Sleep    0.5s
    # Press Enter without typing - accepts default "New Subsystem" name
    SeleniumLibrary.Press Keys       ${None}    RETURN
    Sleep    1s
    # Verify default folder name appears in Programming tree
    Validate Folder Node Exists By Name      ${DEFAULT_FOLDER_NAME}

Create Subfolder With Max Length Name
    ${max_name}=                     Evaluate    "${MAX_LENGTH_NAME}"[:255]
    # Uses existing keyword: clears inline edit, types name, commits with Enter
    Type Folder Name In Inline Edit And Commit    ${max_name}
    # Verify max length folder name appears in Programming tree
    Validate Folder Node Exists By Name    ${max_name}

Create subfolder using speedkey with custom name
    [Arguments]    ${speedkey}    ${expected_name}
    [Documentation]    Creates a subfolder using the provided speedkey, then validates the folder exists with the expected name.
    # SUB:<Name> creates folder directly without opening inline edit mode
    Wait Until Element Is Visible
    ...    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    SeleniumLibrary.Press Keys
    ...    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...    ${speedkey}
    SeleniumLibrary.Press Keys    ${None}    ENTER
    Sleep    3s
    # CCIDE uppercases the name: validate using the uppercase result
    Validate Folder Node Exists By Name    ${expected_name}

Create Subfolder And Commit Via Focus Loss
    [Arguments]    ${folder_name}    ${click_away_node}
    [Documentation]    Inserts a subfolder via context menu, types a name WITHOUT pressing Enter,
    ...    then clicks a different existing node to trigger commit via focus loss.
    ...    ${folder_name}     - name to type in inline edit
    ...    ${click_away_node} - name of an existing folder node to click to steal focus (e.g. Sub1)
    Open Context Menu    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Sleep    0.5s
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_explorer][programming][insert_subsystem]
    Sleep    0.5s
    SeleniumLibrary.Press Keys    ${None}    CTRL+a    BACKSPACE
    Sleep    0.2s
    SeleniumLibrary.Press Keys    ${None}    ${folder_name}
    Sleep    0.5s
    # Click a different existing node to trigger commit via focus loss
    ${click_away_xpath}=    Get Folder XPath By Name    ${click_away_node}
    Click Element    xpath:${click_away_xpath}
    Sleep    1s
    # Verify folder name was committed after focus loss
    Validate Folder Node Exists By Name    ${folder_name}


Rename Folder Via Ctrl R And Cancel With Escape
    [Arguments]    ${folder_locator}    ${temp_name}
    [Documentation]    Selects a folder by locator, presses Ctrl+R to enter inline rename mode,
    ...    types a temporary name, then presses Escape to cancel â€” verifying name reverts and folder stays selected.
    ...    ${folder_locator} - locator to click the folder (e.g. ${CCIDE_Locators}[solution_explorer][programming][sub_folder][generic_sub_folder_name])
    ...    ${temp_name}      - name to type before cancelling (e.g. NewRenamedFolder)
    Click Element    ${folder_locator}
    Sleep    0.5s
    Wait Until Element Is Visible
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]    timeout=5s
    SeleniumLibrary.Press Keys    ${None}    CTRL+R
    Sleep    1s
   # Validate Inline Edit Is Active And Focused
    SeleniumLibrary.Press Keys    ${None}    CTRL+a    BACKSPACE
    Sleep    0.2s
    SeleniumLibrary.Press Keys    ${None}    ${temp_name}
    Sleep    0.5s
    # Press Esc - rename cancelled, name reverts to original
    SeleniumLibrary.Press Keys    ${None}    ESCAPE
    Sleep    1s
    # Verify original folder locator still exists (name reverted)
    Wait Until Element Is Visible    ${folder_locator}    timeout=5s
    # Verify folder is still selected after Esc
    Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]


Add Logic Symbols To Folder Via Speedkeys And Validate Children
    [Arguments]    ${folder_name}    @{symbols}
    [Documentation]    Clicks the named folder before each speedkey to keep selection, sends each symbol + ENTER,
    ...    then validates the folder has children (toggle arrow visible = nested items exist).
    ...    ${folder_name} - name of the folder node (used in id-based XPath)
    ...    @{symbols}     - list of speedkey strings e.g. when  or  not  xsig  counter  timer
    ${folder_xpath}=    Get Folder XPath By Name    ${folder_name}
    ${folder_children_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_has_children_by_name]
    ...    replacing_value={folder_name}    new_value=${folder_name}
    FOR    ${symbol}    IN    @{symbols}
        Click Element    xpath:${folder_xpath}
        Wait Until Element Is Visible    ${CCIDE_Locators}[speed_key][speed_key_message]    timeout=5s
        SeleniumLibrary.Press Keys    ${None}    ${symbol}    ENTER
        Sleep    1s
    END
    # Validate folder has children: k-treeview-toggle with 'down' class = expanded with children
    ${folder_has_children}=    Run Keyword And Return Status
    ...    Element Should Be Visible
    ...    xpath:${folder_children_xpath}
    Should Be True    ${folder_has_children}    All symbols should be under the folder node: ${folder_name}


Insert Subsystem Via Context Menu
    [Documentation]    Opens context menu on Programming node and clicks Insert Subsystem. No hard-coded sleeps.
    ...    Retries the locate+right-click step since the Solution Explorer tree can re-render
    ...    shortly after a prior operation (e.g. closing an extender picker dialog), which
    ...    detaches the previously-located Programming node element from the DOM
    ...    (StaleElementReferenceException) between the visibility wait and the right-click.
    Log    Opening context menu on Programming node    level=INFO
    Wait Until Keyword Succeeds    10s    0.5s    Open Context Menu On Programming Node
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]    timeout=10s
    Log    Clicking Insert Subsystem from context menu    level=INFO
    Click Element                    ${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[solution_explorer][hardware][right_click][insert_subsystem]    timeout=5s
    Log    Context menu dismissed â€” waiting for inline edit to activate    level=INFO
    Wait Until Keyword Succeeds    10s    0.5s    Validate Inline Edit Is Active And Focused


Open Context Menu On Programming Node
    [Documentation]    Re-locates the Programming node fresh and opens its context menu. Kept as a
    ...    single retryable unit so a stale element reference (caused by the tree re-rendering
    ...    between the locate and the right-click) can be retried from scratch by the caller.
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]    timeout=10s
    Open Context Menu                ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]


Hide Solution Explorer And Rename Via Property Grid
    [Arguments]    ${new_name}
    [Documentation]    Hides the solution explorer pane via JS, renames the currently selected folder via Property Grid Comment,
    ...    verifies the pane did NOT auto-expand, then restores the pane.
    ...    ${new_name} - name to enter in the Property Grid Comment field
    Log    Hiding solution explorer pane    level=INFO
    Execute Javascript    document.getElementById('solution-explorer-pane').style.visibility='hidden'
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=5s
    Rename Folder Via Property Grid Comment    ${new_name}
    ${pane_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][solution_explorer_pane]
    Should Not Be True    ${pane_visible}    Tree should not auto-expand after Property Grid rename while collapsed
    Execute Javascript    document.getElementById('solution-explorer-pane').style.visibility=''
    Log    Solution explorer pane restored    level=INFO
    Validate Folder Node Exists By Name    ${new_name}


Copy And Paste Folder To Programming
    [Arguments]    ${folder_name}    ${new_name}
    [Documentation]    Copies the named folder via Edit menu and pastes it under the Programming node.
    ...    Validates the pasted folder exists then renames it to ${new_name}.
    ...    ${folder_name} - name of the folder to copy
    ...    ${new_name}   - name to give the pasted copy
    ${folder_xpath}=    Get Folder XPath By Name    ${folder_name}
    Click Element    xpath:${folder_xpath}
    Sleep    0.5s
    Click Element    xpath:${CCIDE_Locators}[menu][Edit][edit_link]
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[menu][Edit][copy_menu]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[menu][Edit][copy_menu]
    Sleep    0.5s
    Open Context Menu    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    Wait Until Element Is Visible    ${CCIDE_Locators}[menu][Edit][paste_menu]    timeout=5s
    Click Element    ${CCIDE_Locators}[menu][Edit][paste_menu]
    Sleep    1s
    Validate Folder Node Exists By Name    ${folder_name}
    Select Folder And Rename Via Property Grid    ${folder_name}    ${new_name}


Copy Comment From Folder And Apply To Target
    [Arguments]    ${source_name}    ${target_name}
    [Documentation]    Reads the Property Grid Comment value from source folder and applies it to target folder.
    ...    Returns the copied comment value.
    ...    ${source_name} - folder to read the comment from
    ...    ${target_name} - folder to apply the comment to
    ${source_xpath}=    Get Folder XPath By Name    ${source_name}
    ${target_xpath}=    Get Folder XPath By Name    ${target_name}
    Click Element    xpath:${source_xpath}
    Sleep    0.5s
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=5s
    ${copied_comment}=    Get Element Attribute    ${CCIDE_Locators}[properties][comment]    value
    Click Element    xpath:${target_xpath}
    Sleep    0.5s
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=5s
    Rename Folder Via Property Grid Comment    ${copied_comment}
    Validate Folder Node Exists By Name    ${copied_comment}
    RETURN    ${copied_comment}


Set Extended Comment And Verify
    [Arguments]    ${folder_name}    ${extended_comment}
    [Documentation]    Clicks the named folder, enters text in the Extended Comment property grid field,
    ...    commits with Enter, and verifies the field title reflects the entered text.
    ...    ${folder_name}       - folder node name to select
    ...    ${extended_comment} - text to enter in the Extended Comment field
    ${folder_xpath}=    Get Folder XPath By Name    ${folder_name}
    Click Element    xpath:${folder_xpath}
    Sleep    0.5s
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    timeout=5s
    Click Element    xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Clear Element Text    xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]
    Input Text    xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ${extended_comment}
    SeleniumLibrary.Press Keys    xpath:${CCIDE_Locators}[property_grid_properites][general_prop][extended_comment_prop]    ENTER
    Sleep    1s
    ${verify_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[property_grid_properites][general_prop][verify_extended_comment_prop]
    ...    replacing_value={name}    new_value=${extended_comment}
    Wait Until Element Is Visible    xpath:${verify_xpath}    timeout=5s


Select Folder And Rename Via Ctrl R
    [Arguments]    ${current_name}    ${new_name}
    [Documentation]    Clicks the named folder, presses Ctrl+R which moves focus to the Property Grid Comment field.
    ...    Types the new name in Comment and commits with Enter. Verifies the new name in the tree.
    ...    ${current_name} - current folder name to click
    ...    ${new_name}    - new name to enter in Property Grid Comment
    ${folder_xpath}=    Get Folder XPath By Name    ${current_name}
    Click Element    xpath:${folder_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]    timeout=5s
    SeleniumLibrary.Press Keys    xpath:${folder_xpath}    CTRL+R
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=5s
    Rename Folder Via Property Grid Comment    ${new_name}
    Validate Folder Node Exists By Name    ${new_name}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]    timeout=5s


Select Folder And Rename Via Property Grid
    [Arguments]    ${current_name}    ${new_name}
    [Documentation]    Clicks the named folder, waits for Property Grid Comment field, types new name and commits with Enter.
    ...    Verifies the new name appears in the tree and folder stays selected.
    ...    ${current_name} - current folder name to click
    ...    ${new_name}    - new name to enter in Property Grid Comment field
    ${folder_xpath}=    Get Folder XPath By Name    ${current_name}
    Click Element    xpath:${folder_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=5s
    Rename Folder Via Property Grid Comment    ${new_name}
    Validate Folder Node Exists By Name    ${new_name}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]    timeout=5s


Rename Folder Via Ctrl R And Verify Focus Stays
    [Arguments]    ${current_name}    ${new_name}
    [Documentation]    Clicks the named folder, presses Ctrl+R which moves focus to Property Grid Comment.
    ...    Types new name and commits. Does NOT validate folder node name (e.g. single space result may vary).
    ...    Verifies folder stays selected after commit.
    ...    ${current_name} - current folder name to click
    ...    ${new_name}    - name to type (e.g. ${SPACE})
    ${folder_xpath}=    Get Folder XPath By Name    ${current_name}
    Click Element    xpath:${folder_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]    timeout=5s
    SeleniumLibrary.Press Keys    xpath:${folder_xpath}    CTRL+R
    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=5s
    Rename Folder Via Property Grid Comment    ${new_name}
    Element Should Be Visible    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]


Delete Folder And Verify Hierarchy Removed
    [Arguments]    ${folder_name}    ${child_name}
    [Documentation]    Scrolls to, selects, and deletes a folder via context menu with confirmation.
    ...    Verifies both the parent folder and a child node are removed from the tree.
    ...    ${folder_name} - name of the folder to delete
    ...    ${child_name}  - name of a child node that should also be gone after deletion
    ${folder_xpath}=    Get Folder XPath By Name    ${folder_name}
    ${child_xpath}=    Get Folder XPath By Name    ${child_name}
    Scroll Element Into View    xpath:${folder_xpath}
    Click Element    xpath:${folder_xpath}
    Sleep    0.5s
    Open Context Menu    xpath:${folder_xpath}
    Sleep    0.5s
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]    timeout=5s
    Click Element    ${CCIDE_Locators}[solution_explorer][hardware][right_click][delete_enabled]
    Confirm Any Delete Dialog
    Sleep    2s
    ${parent_exists}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${folder_xpath}
    Should Not Be True    ${parent_exists}    Parent folder ${folder_name} should be deleted
    ${child_exists}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${child_xpath}
    Should Not Be True    ${child_exists}    Child folder ${child_name} should be deleted with parent hierarchy


Reopen Solution Via Recent Menu
    [Arguments]    ${solution_name}
    [Documentation]    Reopens a previously closed solution via the Quick Links MRU list on the home screen.
    ...    ${solution_name} - the solution name as it appears in the recent list (matches mru-file-{solution_name} id)
    Log    Reopening solution '${solution_name}' via Quick Links MRU    level=INFO
    Wait Until Element Is Visible    xpath:${CCIDE_Locators}[top_level][solution_quick_link_title]    timeout=10s
    ${recent_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[top_level][open_recent_solution_name]
    ...    replacing_value={solution_name}    new_value=${solution_name}
    Wait Until Element Is Visible    xpath:${recent_xpath}    timeout=10s
    Sleep    1s
    Click Element    xpath:${recent_xpath}
    Wait Until Element Is Visible
    ...    xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]
    ...    timeout=60s
    Log    âœ“ Solution '${solution_name}' reopened successfully    level=INFO


Verify Rename Is Blocked On Node
    [Arguments]    ${node_locator}
    [Documentation]    Clicks a restricted node (e.g. Hardware, Programming) and presses Ctrl+R.
    ...    Verifies that inline edit does NOT activate â€” confirming rename is blocked.
    ...    ${node_locator} - XPath/locator of the restricted node to test
    Log    Clicking restricted node and pressing Ctrl+R to test rename blocking    level=INFO
    Click Element    ${node_locator}
    Sleep    0.5s
    SeleniumLibrary.Press Keys    ${node_locator}    CTRL+R
    Sleep    1s
    ${active_tag}=    Execute Javascript
    ...    return document.activeElement ? document.activeElement.tagName.toLowerCase() : '';
    Should Not Be Equal As Strings    ${active_tag}    input
    ...    msg=Rename should be BLOCKED on this node but inline edit activated
    Log    âœ“ Rename is blocked â€” Ctrl+R did not activate inline edit on restricted node    level=INFO


Verify Multi Select Rename Is Blocked
    [Arguments]    ${folder_name}
    [Documentation]    Selects a folder, Ctrl+clicks it again to create a multi-selection,
    ...    then verifies Ctrl+R does not activate inline edit (rename blocked on multi-select).
    ...    ${folder_name} - name of the folder node to use for multi-selection
    ${folder_xpath}=    Get Folder XPath By Name    ${folder_name}
    Click Element    xpath:${folder_xpath}
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]    timeout=5s
    SeleniumLibrary.Press Keys    xpath:${folder_xpath}    CTRL+SPACE
    Sleep    0.5s
    Verify Rename Is Blocked On Node    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][sub_folder_selected]
    Log    STEP 21 PASS: Multi-select rename correctly blocked    level=INFO


Drag Folder To Programming Node
    [Arguments]    ${folder_name}    ${host_name}=${EMPTY}
    [Documentation]    Clicks the folder node to focus it, then drags it to the Programming node
    ...    using DragNDropColor from dragndropcolor.js (same pattern used in DragAndDropFolders.robot).
    ${source_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder]
    ...    replacing_value={host_name}    new_value=${folder_name}
    ${target_xpath}=    Set Variable    ${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    IF    '${host_name}' != ''
        ${open_ok}=    Run Keyword And Return Status    Toggle subfolders Open    name=${host_name}
        IF    ${open_ok}==False
            Log    Host '${host_name}' toggle-right not visible; host may already be expanded. Continuing drag-drop.    level=INFO
        END
    END

    Wait Until Element Is Visible    ${source_xpath}    timeout=10s
    Click Element    ${source_xpath}
    Sleep    0.5s
    Wait Until Element Is Visible    ${target_xpath}    timeout=10s

    ${js}=    Get File    ${EXECDIR}/Resources/Utils/dragndropcolor.js
    Execute Javascript    ${js}; return DragNDropColor("${source_xpath}", "${target_xpath}");
    Sleep    5s


Validate Folder Moved Out Of Host
    [Arguments]    ${folder_name}    ${host_name}
    [Documentation]    Ensures folder is no longer inside the original host subtree after drag-drop.
    ${host_folder_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[solution_explorer][programming][sub_folder][folder_under_host]
    ...    replacing_value={host_name}    new_value=${host_name}
    ${host_folder_xpath}=    Custom Dynamically Change the XPath
    ...    ${host_folder_xpath}
    ...    replacing_value={folder_name}    new_value=${folder_name}
    ${still_under_host}=    Run Keyword And Return Status    Element Should Be Visible    xpath:${host_folder_xpath}
    Should Not Be True    ${still_under_host}    Folder '${folder_name}' is still under '${host_name}' after drag-drop
    Validate Folder Node Exists By Name    ${folder_name}



*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot


*** Variables ***
@{LOGIC_LIST}                                                                                Logic Wave Pulse 
...                                                                                          Stepper
...                                                                                          Analog Scaler w/o Zero Pass
...                                                                                          Serial I/O 
...                                                                                          Intersystem Communications
...                                                                                          Analog Buffer
...                                                                                          Interlock 

&{LIST_1}                                                                                    name=Logic Wave Pulse                    signal_side=I1L1     signal_type=Digital    signal_name=ABC
&{LIST_2}                                                                                    name=Analog Scaler w/o Zero Pass         signal_side=O1L1     signal_type=Analog     signal_name=BCA    
&{LIST_3}                                                                                    name=Serial I/O                          signal_side=I1L1     signal_type=Serial     signal_name=KKK
&{LIST_4}                                                                                    name=Analog Buffer                       signal_side=I1L2     signal_type=any        signal_name=XYZ

@{LISTS}                                                                                     &{LIST_1}
...                                                                                          &{LIST_2}
...                                                                                          &{LIST_3}
...                                                                                          &{LIST_4}

&{LIST_5}                                                                                    name=Serial I/O                    signal_side=I1L3     signal_type=Digital    signal_name=NNN
&{LIST_6}                                                                                    name=Stepper                       signal_side=O1L2     signal_type=Analog     signal_name=HHH    
&{LIST_7}                                                                                    name=Interlock                     signal_side=I1L3     signal_type=Serial     signal_name=DDD
&{LIST_8}                                                                                    name=Analog Buffer                 signal_side=I1L2     signal_type=any        signal_name=PPP

@{LISTS_1}                                                                                   &{LIST_5}
...                                                                                          &{LIST_6}
...                                                                                          &{LIST_7}
...                                                                                          &{LIST_8}

@{DEVICE_LIST}                                                                               TSW-1070
...                                                                                          HZ2-KPCN
...                                                                                          SNMP

@{MODULE_LIST}                                                                               AccuWater R116 (cm)
...                                                                                          Adagio (ADMS) OSD Navigation v1.0 (cm)
...                                                                                          Alarm Clock v2.0 (cm)

${CONTROL_SYSTEM}                                                                            MC4
${SOLUTION_NAME}                                                                             CONSIM_4397
${PROJECT_NAME}                                                                              CONSIM_4397


** Test Cases ***
Edit Signal With Keyboard aAnd Mouse
    [Tags]                                                                                   regression    right_click_support    vm2    run2    tag4
    [Teardown]                                                                               Close All Browsers

    Launch CCIDE Application
    
    #Step 1 - Create a construct simpl program with MC4
    Custom Create SIMPLE Solution                                                            sol_name=${SOLUTION_NAME}
    ...                                                                                      proj_name=${PROJECT_NAME}
    ...                                                                                      content_type=${CONTROL_SYSTEM}
    ...                                                                                      programming_type=Audio_Distribution

    Sleep                                                                                    5s
    
    #Step 2 - Add following logic using drag and drop or double click, LOGIC WAVE PULSE, STEPPER, MXBZ, STRINGIO, XSIG, ABUFFER, IL, Following devices- TSW-1070, HZ2-KPCN, 
    # SNMP, Following Modules - AccuWater R116, Adaigo (ADMS) OSD Navigation v1.0(cm), Alarm Clock v2.0(cm)
    Add Device                                                                               TSW-1070        1
    
    #FOR                                                                                      ${logic_name}        IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                             @{LOGIC_LIST}
    #END

    #Step 3 - Check for all digital/analog/serial or ambiguous type of signal.
    FOR                                                                                      ${logic_name}        IN        @{LISTS}
        
        ${name}=    Set Variable                                                             ${logic_name['name']}
        ${signal_type}=   Set Variable                                                       ${logic_name['signal_type']}
        ${signal_side}=   Set Variable                                                       ${logic_name['signal_side']}
        
        ${logic_name_xpath}                                                                  Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${name}

        Double Click Element                                                                 ${logic_name_xpath}
        Sleep                                                                                3s
    
        Select Signal On A Logic                                                             ${name}        ${signal_side}
    
        ${bg_color}=                                                                         Get Color Of the Signal          ${signal_type}

        Validate Color Of signlas                                                            ${signal_type}                  ${bg_color}
        Sleep                                                                                3s
        Close Device Logic Module
    END

    
    #Step 4 - Click on a join line.
    #Step 5 - Start typing after selecting a join.
    #Step 6 - Click once on a join and begin typing.
    #Step 7 - Press Enter after editing a signal name.
    #Step 8 - Press Enter when no join is below.
    FOR                                                                                      ${logic_name}        IN        @{LISTS}
        ${name}=    Set Variable                                                             ${logic_name['name']}
        ${signal_type}=   Set Variable                                                       ${logic_name['signal_type']}
        ${signal_side}=   Set Variable                                                       ${logic_name['signal_side']}
        ${signal_name}=   Set Variable                                                       ${logic_name['signal_name']}
        
        ${logic_name_xpath}                                                                  Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${name}

        Double Click Element                                                                 ${logic_name_xpath}
        Sleep                                                                                3s
        Add Signal Name to Logic                                                             logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}   
        
        ${signal_name_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[signals][sianl_input_device_with_text]
        ...                                                                                  replacing_value={device_name}
        ...                                                                                  new_value=${name}

        ${signal_xpath}                                                                      Custom Dynamically Change the XPath
        ...                                                                                  ${signal_name_xpath}
        ...                                                                                  replacing_value={signal_side}
        ...                                                                                  new_value=${signal_side}
    
        ${text_xpath}                                                                        Custom Dynamically Change the XPath
        ...                                                                                  ${signal_xpath}
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${signal_name}

        Wait Until Element Is Visible                                                        ${text_xpath}        timeout=10s
        Sleep                                                                                3s
        Close Device Logic Module
    END
    
    #Step 9 - Expand a symbol with multiple joins.
    #Step 10 - Check signals can be navigated using up and down arrow
    #Step 11 - Check signals can be selected with Ctrl+A or few signals with ctrl or shift up and down arrow.
    FOR                                                                                      ${lg_name}        IN        @{LISTS_1}
        ${name}=    Set Variable                                                             ${lg_name['name']}
        ${signal_side}=   Set Variable                                                       ${lg_name['signal_side']}
        
        ${logic_name_xpath}                                                                  Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${name}
    
        Click Element                                                                        ${logic_name_xpath}
        Open Context Menu                                                                    ${logic_name_xpath}
        Sleep                                                                                3s 
        Wait Until Element Is Visible                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
        Sleep                                                                                3s
        Click Element                                                                        ${CCIDE_Locators}[solution_explorer][speed_key_div][context_menu][show_detail]
    
        Sleep                                                                                3s
        Insert Multiple Signal Fields Using Keyboard Shortcut                                ${name}        ${signal_side}        10
        Sleep                                                                                3s
        # The insert keyword closes the detail view; reopen it for the navigation checks.
        Double Click Element                                                                 ${logic_name_xpath}
        Sleep                                                                                3s
        Verify Arrow Key Navigation                                                          ${name}        ${signal_side}
        Verify Keyboard Multi Selection                                                      ${name}        ${signal_side}
        Close Device Logic Module
    END
    
    #Step 12 - Check signal editing is working after expansion.
    #Step 13 - Check signal editing is working with mouse double click.
    #Step 14 - Check signal editing session gets closed whey double clicked in or outside signal.
    FOR                                                                                      ${lg_name}        IN        @{LISTS_1}
        ${name}=    Set Variable                                                             ${lg_name['name']}
        ${signal_side}=   Set Variable                                                       ${lg_name['signal_side']}
        ${signal_name}=   Set Variable                                                       ${lg_name['signal_name']}
        
        ${logic_name_xpath}                                                                  Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${name}
    
        Double Click Element                                                                 ${logic_name_xpath}
        Sleep                                                                                3s
        Add Signal Name to Logic                                                             logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}   
        Sleep                                                                                3s
        Close Device Logic Module
    END
    
    #Step 14 - Check other shortcuts like ctrl+shift+b , ctrl+r , alt +6 and f4 are working when signals are edited as legacy simpl.
    FOR                                                                                      ${lg_name}        IN        @{LISTS_1}
        ${name}=    Set Variable                                                             ${lg_name['name']}
        ${signal_side}=   Set Variable                                                       ${lg_name['signal_side']}
        ${signal_name}=   Set Variable                                                       ${lg_name['signal_name']}
        
        ${logic_name_xpath}                                                                  Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[solution_explorer][hardware][generic_device_logic_name]
        ...                                                                                  replacing_value={name}
        ...                                                                                  new_value=${name}
    
        Click Element                                                                        ${logic_name_xpath}
        Sleep                                                                                3s
        ${os_name}=   Get Operating System Name
        IF    '${os_name}'=='Darwin'
            SeleniumLibrary.Press Keys                                                                       xpath:${logic_name_xpath}    COMMAND+SHIFT+B     ENTER
        ELSE
            SeleniumLibrary.Press Keys                                                                       xpath:${logic_name_xpath}    CTRL+SHIFT+B        ENTER
        END
        Sleep                                                                                3s
        Double Click Element                                                                 ${logic_name_xpath}
        Sleep                                                                                3s
        ${signal_name_xpath}                                                                 Custom Dynamically Change the XPath
        ...                                                                                  ${CCIDE_Locators}[signals][signal_input_device_1]
        ...                                                                                  replacing_value={device_name}
        ...                                                                                  new_value=${name}

        ${signal_xpath}                                                                      Custom Dynamically Change the XPath
        ...                                                                                  ${signal_name_xpath}
        ...                                                                                  replacing_value={signal_side}
        ...                                                                                  new_value=${signal_side}
        
        Click Element                                                                        xpath:${signal_xpath}
        Sleep                                                                                3s
        ${current_value}=                                                                    SeleniumLibrary.Get Text    xpath:${signal_xpath}/span
        Sleep                                                                                3s
        Add Comments to Device or Logic or Module using Shortcut key                         ${name}        ABC
    END


*** Keywords ***
Get Column Pin Sides
    [Documentation]    Returns the pin sides of ``symbol`` in the same column as ``signal_side`` (e.g. all I1L*), in display order.
    [Arguments]    ${symbol}    ${signal_side}
    ${prefix}=    Evaluate    re.match(r'[IO]\\d+L', $signal_side).group(0)    modules=re
    @{sides}=    Execute Javascript
    ...    var s = Array.from(document.querySelectorAll("div[title*='${symbol}']")).map(function(e){ return e.closest("div[id*='DefaultSymbol']"); }).find(function(x){ return x; });
    ...    var re = new RegExp('^${prefix}\[0-9A-F]+$'); var out = [];
    ...    if (s) Array.from(s.querySelectorAll("div[id*='join_div']")).forEach(function(p){ var side = p.id.split('_').pop(); if (re.test(side) && out.indexOf(side) < 0) out.push(side); });
    ...    return out;
    RETURN    @{sides}

Get Selected Pin Sides
    [Arguments]    ${symbol}
    @{sides}=    Execute Javascript
    ...    var s = Array.from(document.querySelectorAll("div[title*='${symbol}']")).map(function(e){ return e.closest("div[id*='DefaultSymbol']"); }).find(function(x){ return x; });
    ...    var out = []; if (s) Array.from(s.querySelectorAll("[class*='selected-']")).forEach(function(e){ var p = e.closest("div[id*='join_div']") || e; var side = (p.id || '').split('_').pop(); if (side && out.indexOf(side) < 0) out.push(side); });
    ...    return out;
    RETURN    @{sides}

Selected Pins Should Be
    [Arguments]    ${symbol}    @{expected}
    @{actual}=    Get Selected Pin Sides    ${symbol}
    Lists Should Be Equal    ${actual}    ${expected}    ignore_order=True    msg=${symbol}: selected pins ${actual}, expected ${expected}.

Press Navigation Key
    [Arguments]    ${key}    ${times}=1
    FOR    ${_}    IN RANGE    ${times}
        SeleniumLibrary.Press Keys    ${None}    ${key}
        Sleep    0.2s
    END
    Sleep    0.5s

Verify Arrow Key Navigation
    [Documentation]    Step 10: Down arrow walks from the first to the last pin of the column one pin at a time; Up arrow walks back.
    [Arguments]    ${symbol}    ${signal_side}
    @{sides}=    Get Column Pin Sides    ${symbol}    ${signal_side}
    ${count}=    Get Length    ${sides}
    Should Be True    ${count} >= 10    msg=${symbol}: expected the expanded column to have at least 10 pins, found ${sides}.
    Select Signal On A Logic    ${symbol}    ${sides}[0]
    Selected Pins Should Be    ${symbol}    ${sides}[0]
    FOR    ${index}    IN RANGE    1    ${count}
        Press Navigation Key    ARROW_DOWN
        Selected Pins Should Be    ${symbol}    ${sides}[${index}]
    END
    ${last_up}=    Evaluate    ${count} - 2
    FOR    ${index}    IN RANGE    ${last_up}    -1    -1
        Press Navigation Key    ARROW_UP
        Selected Pins Should Be    ${symbol}    ${sides}[${index}]
    END

Verify Keyboard Multi Selection
    [Documentation]    Step 11: Shift + Up/Down extends the selection pin by pin (Ctrl + arrows does not select); Ctrl+A selects every pin of the column.
    [Arguments]    ${symbol}    ${signal_side}
    @{sides}=    Get Column Pin Sides    ${symbol}    ${signal_side}
    ${os_name}=    Get Operating System Name
    ${ctrl}=    Set Variable If    '${os_name}' == 'Darwin'    COMMAND    CTRL
    # On macOS Cmd+Down does not move the focus; Cmd+Shift+Down does, without changing the selection.
    ${focus_down}=    Set Variable If    '${os_name}' == 'Darwin'    COMMAND+SHIFT+ARROW_DOWN    CTRL+ARROW_DOWN
    Select Signal On A Logic    ${symbol}    ${sides}[1]
    Press Navigation Key    SHIFT+ARROW_DOWN    4
    Selected Pins Should Be    ${symbol}    @{sides}[1:6]
    Press Navigation Key    SHIFT+ARROW_UP    2
    Selected Pins Should Be    ${symbol}    @{sides}[1:4]
    # Ctrl + arrows only move the focus; Ctrl+Space adds the focused pin, giving a non-contiguous selection.
    Select Signal On A Logic    ${symbol}    ${sides}[1]
    Press Navigation Key    ${focus_down}    2
    Selected Pins Should Be    ${symbol}    ${sides}[1]
    Press Navigation Key    ${ctrl}+SPACE
    Selected Pins Should Be    ${symbol}    ${sides}[1]    ${sides}[3]
    Press Navigation Key    ${focus_down}    2
    Press Navigation Key    ${ctrl}+SPACE
    Selected Pins Should Be    ${symbol}    ${sides}[1]    ${sides}[3]    ${sides}[5]
    Select Signal On A Logic    ${symbol}    ${sides}[0]
    IF    '${os_name}' == 'Darwin'
        Press Select All Shortcut ActionChain
        Sleep    0.5s
    ELSE
        Press Navigation Key    CTRL+a
    END
    @{selected}=    Get Selected Pin Sides    ${symbol}
    FOR    ${side}    IN    @{sides}
        List Should Contain Value    ${selected}    ${side}    msg=${symbol}: Ctrl+A did not select ${side}; selected ${selected}.
    END
    Select Signal On A Logic    ${symbol}    ${sides}[0]
    

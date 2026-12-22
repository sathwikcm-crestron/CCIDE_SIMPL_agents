*** Settings ***
Resource                                                                                                     Resources/Keywords/Solution.robot

*** Variables ***
${symbol_program_sol_name}                                                                                   symbsol
${symbol_program_proj_name}                                                                                  symbproj
${tsw_1070}                                                                                                  TSW-1070



*** Keywords ***

Create digital, analog and serial signal names on touch panel and corresponding logics
    # Adding TSW-1070
    # --- Reset Layout ---
    # Sleep                                                                                                    1s
    # Reset View Layout
    # Sleep                                                                                                    1s
    
    # --- Navigate to Programming â†’ Logic ---
    #Click Element                                                                                            ${CCIDE_Locators}[menu][view][view_link]
    Wait Until Element Is Visible                                                                            dom:${CCIDE_ShadowRoot}[devices]    10s
    # Wait Until Keyword Succeeds    5x    500ms
    # ...    Execute Javascript                                                                                 dom:${CCIDE_ShadowRoot}[devices].click();
    Click Element                                                                                            dom:${CCIDE_ShadowRoot}[devices]
    Sleep                                                                                                    2s
    
    #Element Should Be Visible                                                                                    dom:${CCIDE_ShadowRoot}[devices]
    #Click Element                                                                                                dom:${CCIDE_ShadowRoot}[devices]

    # --- Ensure Search UI Is Ready ---
    Wait Until Element Is Visible                                                                            ${CCIDE_Locators}[devices][all]    10s
    Click Element                                                                                            ${CCIDE_Locators}[devices][all]
    Sleep                                                                                                    1s
    Wait Until Element Is Visible                                                                            ${CCIDE_Locators}[devices][all_selcted]    5s
    
    # --- Search Symbol ---
    Clear Element Text                                                                                        ${CCIDE_Locators}[devices][search_box]
    Input Text                                                                                                ${CCIDE_Locators}[devices][search_box]    ${tsw_1070}

    ${symbol_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[devices][device_spec_by_name]
    ...    replacing_value={name}    new_value=${tsw_1070}
    Wait Until Element Is Visible                                                                             ${symbol_xpath}    10s
    Double Click Element                                                                                      ${symbol_xpath}
    
    ${dev_xpath}=    Dynamic XPath Change for Device Logic and Module    ${tsw_1070}
    Wait Until Element Is Visible                                                                             ${dev_xpath}    5s
    Double Click Element                                                                                      ${dev_xpath} 
    
    # validation
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][signal_digital_button]                                  timeout=4s
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][signal_analog_button]                                   timeout=4s
    Wait Until Element Is Visible                                                                             ${CCIDE_Locators}[signals][signal_serial_button]                                   timeout=4s



Enter 1,0 digital signal values on digital, analog and serial signal types
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_digital_button]
    Verify signal values on digital
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_analog_button]
    Verify signal values on analog
    Click Element                                                                                                 xpath:${CCIDE_Locators}[signals][signal_serial_button] 
    Verify signal values on serial



Enter spaces along with characters while creating signal names in digital, analog and serial
    # In tsw-1070 digital
     
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_digital_button]
    Create Signal Names                                                                                          signal_type=digital    signal_number=2    input=12
    
    # In tsw-1070 analog
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_analog_button]
   Create Signal Names                                                                                           signal_type=analog     signal_number=2     input=11


     # In tsw-1070 serial
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_serial_button]
    Create Signal Names                                                                                          signal_type=serial    signal_number=2     input=10

Enter illegal characters while during signal name creation at digital, analog and serial signal types
    # illegal character list (; : , ' \t \n \r \" )
    # in tsw-1070 digital 
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_digital_button] 
    Enter illegal Characters                                                                                     signal_type=digital    signal_number=3    input=;

     # in tsw-1070 analog 
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_analog_button] 
    Enter illegal Characters                                                                                     signal_type=analog    signal_number=3    input=:

    # in tsw-1070 analog 
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_serial_button] 
    Enter illegal Characters                                                                                     signal_type=serial    signal_number=3    input=;


Verify signal values on digital
    Validate 0 or 1 signals values                                                                               in_signal=I1L1
    ...                                                                                                          out_signal=O1L1
    ...                                                                                                          bg_color=rgba(235, 235, 235, 1)
    ...                                                                                                          color=rgba(219, 26, 26, 0.98)        
    ...                                                                                                          signal_type=digital
    ...                                                                                                          val=0
    Sleep                                                                                                        2s
    
    Validate 0 or 1 signals values                                                                               in_signal=I1L2
    ...                                                                                                          out_signal=O1L2
    ...                                                                                                          bg_color=rgba(235, 235, 235, 1)
    ...                                                                                                          color=rgba(219, 26, 26, 0.98)        
    ...                                                                                                          signal_type=digital
    ...                                                                                                          val=1
    # This should give a pop up
   Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[notification][unable_1_output]           timeout=5s



Verify signal values on analog
    Validate 0 or 1 signals values                                                                               in_signal=I2L1
    ...                                                                                                          out_signal=O2L1
    ...                                                                                                          bg_color=rgba(235, 235, 235, 1)
    ...                                                                                                          color=rgba(219, 26, 26, 0.98)        
    ...                                                                                                          signal_type=analog
    ...                                                                                                          val=0
    
    Sleep                                                                                                        2s
    Validate 0 or 1 signals values                                                                               in_signal=I2L1
    ...                                                                                                          out_signal=O2L1
    ...                                                                                                          bg_color=rgba(235, 235, 235, 1)
    ...                                                                                                          color=rgba(219, 26, 26, 0.98)        
    ...                                                                                                          signal_type=analog
    ...                                                                                                          val=1
    # This should give a pop up
   Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[notification][unable_1_output]           timeout=10s
  

Verify signal values on serial
    Validate 0 or 1 signals values                                                                               in_signal=I3L1
    ...                                                                                                          out_signal=O3L1
    ...                                                                                                          bg_color=rgba(235, 235, 235, 1)
    ...                                                                                                          color=rgba(219, 26, 26, 0.98)        
    ...                                                                                                          signal_type=serial
    ...                                                                                                          val=0
    
    Sleep                                                                                                        2s
    Validate 0 or 1 signals values                                                                               in_signal=I3L1
    ...                                                                                                          out_signal=O3L1
    ...                                                                                                          bg_color=rgba(235, 235, 235, 1)
    ...                                                                                                          color=rgba(219, 26, 26, 0.98)        
    ...                                                                                                          signal_type=serial
    ...                                                                                                          val=1
    # This should give a pop up
   Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[notification][unable_1_output]         timeout=5s
    

Validate 0 or 1 signals values
    [Arguments]                                                                                                  ${in_signal}
    ...                                                                                                          ${out_signal}             
    ...                                                                                                          ${bg_color}
    ...                                                                                                          ${color}
    ...                                                                                                          ${signal_type}
    ...                                                                                                          ${val}
    ${in_signal_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_div_by_side]
    ...    replacing_value={signal_side}    new_value=${in_signal}
    ${out_signal_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_div_by_side]
    ...    replacing_value={signal_side}    new_value=${out_signal}
    Wait Until Element Is Visible                                                                                ${in_signal_xpath}    timeout=5s
    Click Element                                                                                                ${in_signal_xpath}
    Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[signals][signal_selcted]         timeout=5s
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_selcted] 
    # Validating
    Signal Edit BackgroudColor                                                                                   background_color=${bg_color}            type=${signal_type}
    # Pressing the keys
    SeleniumLibrary.Press Keys                                                                                                   ${None}     ${val}
    Sleep                                                                                                        2s
    SeleniumLibrary.Press Keys                                                                                                   ${None}      ENTER
    Sleep                                                                                                        2s
    
    
    Wait Until Element Is Visible                                                                                ${out_signal_xpath}    timeout=5s
    Click Element                                                                                                ${out_signal_xpath}
    Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[signals][signal_selcted]            timeout=5s
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_selcted] 
    # Validating
    Signal Edit BackgroudColor                                                                                   background_color=${bg_color}              type=${signal_type}
    # Pressing the keys
    SeleniumLibrary.Press Keys                                                                                                   ${None}      ${val}
    Sleep                                                                                                        2s
    SeleniumLibrary.Press Keys                                                                                                   ${None}      ENTER

Create Signal Names
    [Arguments]                                                                                                  ${signal_type}        ${signal_number}        ${input}
    IF    '${signal_type}'=='digital'
        ${id}                                                                                                    Set Variable         I1L${signal_number}
    ELSE IF    '${signal_type}'=='analog'
        ${id}                                                                                                    Set Variable         I2L${signal_number}
    ELSE IF    '${signal_type}'=='serial'
        ${id}                                                                                                    Set Variable         I3L${signal_number}
    END
    ${signal_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_div_by_side]
    ...    replacing_value={signal_side}    new_value=${id}
    Wait Until Element Is Visible                                                                                ${signal_xpath}    timeout=3s
    Double Click Element                                                                                         ${signal_xpath}
    #Input Text                                                                                                   xpath://div[contains(@id,'${id}')]    ${input}
    SeleniumLibrary.Press Keys                                                                                   ${signal_xpath}    ${input}
    Sleep                                                                                                        2s
    ${status}=         Run keyword and return status     Element Should be visible                               xpath:${CCIDE_Locators}[signals][input_field_signal] 
    IF    ${status}==True
        SeleniumLibrary.Press Keys                                                                               xpath:${CCIDE_Locators}[signals][input_field_signal]    ENTER
    END
    Sleep                                                                                                        3s
    # Validation
    ${underscored_signal_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_with_underscore_by_type]
    ...    replacing_value={type}    new_value=2
    Wait Until Element Is Visible                                                                                ${underscored_signal_xpath}    timeout=3s

Enter illegal Characters
    [Arguments]                                                                                                  ${signal_type}
    ...                                                                                                          ${signal_number} 
    ...                                                                                                          ${input}
    IF    '${signal_type}'=='digital'
        ${id}                                                                                                    Set Variable         I1L${signal_number}
    ELSE IF    '${signal_type}'=='analog'
        ${id}                                                                                                    Set Variable         I2L${signal_number}
    ELSE IF    '${signal_type}'=='serial'
        ${id}                                                                                                    Set Variable         I3L${signal_number}
    END
    #${id}                                                                                                        Set Variable              div_signal_I${signal_number}L1
    ${signal_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_div_by_side]
    ...    replacing_value={signal_side}    new_value=${id}
    Wait Until Element Is Visible                                                                                ${signal_xpath}    timeout=3s
    Click Element                                                                                                ${signal_xpath}
    SeleniumLibrary.Press Keys                                                                                   ${signal_xpath}    ${input}
    Sleep                                                                                                        2s
    SeleniumLibrary.Press Keys                                                                                   ${signal_xpath}    ENTER
    Sleep                                                                                                        3s
    # Validation
    ${underscored_signal_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[signals][signal_with_underscore_by_type]
    ...    replacing_value={type}    new_value=3
    ${status}=    Run Keyword And Return Status    Element Should Be Visible    ${underscored_signal_xpath}
    IF    ${status}==True
        Log                                                                                                      Unserscore '_' is Visible
    END
    
    Double Click Element                                                                                         ${signal_xpath}
    ${status}=         Run keyword and return status     Element Should be visible                               xpath:${CCIDE_Locators}[signals][input_field_signal] 
    IF    ${status}==True
        SeleniumLibrary.Press Keys                                                                               xpath:${CCIDE_Locators}[signals][input_field_signal]    CTRL+a    BACKSPACE
    END
    

Edit signal without enter and switch to different detail view
    # Add Buffer logic to the program
    Add Logic using Double Click                                                                                 Buffer

    # Open Buffer detail view from programming tree
    Scroll Project Explorer Container
    ${buffer_tree_xpath}=                                                                                        Custom Dynamically Change the XPath
    ...                                                                                                          ${CCIDE_Locators}[programming][logic_workspace_item]
    ...                                                                                                          replacing_value={name}
    ...                                                                                                          new_value=Buffer
    Wait Until Element Is Visible                                                                                ${buffer_tree_xpath}    timeout=10s
    Scroll Element Into View                                                                                     ${buffer_tree_xpath}
    Double Click Element                                                                                         ${buffer_tree_xpath}
    ${buffer_detail_xpath}=                                                                                      Custom Dynamically Change the XPath
    ...                                                                                                          ${CCIDE_Locators}[Editors][symbol_detail_view]
    ...                                                                                                          replacing_value={logic_name}
    ...                                                                                                          new_value=Buffer
    Wait Until Element Is Visible                                                                                ${buffer_detail_xpath}    timeout=10s

    # Expand Hardware if collapsed, then open TSW-1070 detail view
    Scroll Project Explorer Container
    ${hw_collapsed}=                                                                                             Run Keyword And Return Status
    ...                                                                                                          Element Should Be Visible
    ...                                                                                                          xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
    IF    ${hw_collapsed}
        Click Element                                                                                            xpath:${CCIDE_Locators}[solution_explorer][speed_key_div][hardware_toggle_collapsed]
        Sleep                                                                                                    0.5s
    END
    ${tsw_tree_xpath}=    Custom Dynamically Change the XPath
    ...    ${CCIDE_Locators}[programming][device_workspace_item]
    ...    replacing_value={name}    new_value=TSW-1070
    Wait Until Element Is Visible                                                                                ${tsw_tree_xpath}    timeout=10s
    Scroll Element Into View                                                                                     ${tsw_tree_xpath}
    Double Click Element                                                                                         ${tsw_tree_xpath}
    ${tsw_detail_xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                          ${CCIDE_Locators}[Editors][symbol_detail_view]
    ...                                                                                                          replacing_value={logic_name}
    ...                                                                                                          new_value=TSW-1070
    Wait Until Element Is Visible                                                                                ${tsw_detail_xpath}    timeout=10s

    # Tile horizontally so both detail views are side-by-side
    Click Element                                                                                                xpath:${CCIDE_Locators}[tool_bar][tool_bar_tile_symbol_horizontal]
    Sleep                                                                                                        1s

    # TSW-1070 is active — click Digital tab, double-click I1L1, type DIGI without Enter
    Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[signals][signal_digital_button]    timeout=5s
    Click Element                                                                                                xpath:${CCIDE_Locators}[signals][signal_digital_button]
    ${tsw_signal_xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                          ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                          replacing_value={device_name}
    ...                                                                                                          new_value=TSW-1070
    ${tsw_i1l1_xpath}=                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                          ${tsw_signal_xpath}
    ...                                                                                                          replacing_value={signal_side}
    ...                                                                                                          new_value=I1L1
    Wait Until Element Is Visible                                                                                ${tsw_i1l1_xpath}    timeout=5s
    Double Click Element                                                                                         ${tsw_i1l1_xpath}
    Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[signals][input_field_signal]    timeout=5s
    SeleniumLibrary.Press Keys                                                                                   ${None}    DIGI
    Sleep                                                                                                        0.5s

    # Switch to Buffer detail view
    Click Element                                                                                                ${buffer_detail_xpath}
    Sleep                                                                                                        1s

    # Double-click O1L1 in Buffer and add signal name
    ${buf_signal_xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                          ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                          replacing_value={device_name}
    ...                                                                                                          new_value=Buffer
    ${buf_o1l1_xpath}=                                                                                           Custom Dynamically Change the XPath
    ...                                                                                                          ${buf_signal_xpath}
    ...                                                                                                          replacing_value={signal_side}
    ...                                                                                                          new_value=O1L1
    Wait Until Element Is Visible                                                                                ${buf_o1l1_xpath}    timeout=5s
    Double Click Element                                                                                         ${buf_o1l1_xpath}
    Wait Until Element Is Visible                                                                                xpath:${CCIDE_Locators}[signals][input_field_signal]    timeout=5s
    SeleniumLibrary.Press Keys                                                                                   ${None}    BUF_OUT
    Sleep                                                                                                        0.5s
    SeleniumLibrary.Press Keys                                                                                   ${None}    ENTER
    Sleep                                                                                                        0.5s

    # Verify focus (active-cell) is on Buffer, not on TSW-1070
    ${buf_active_xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                          ${CCIDE_Locators}[signals][signal_activate_for_device]
    ...                                                                                                          replacing_value={device_name}
    ...                                                                                                          new_value=Buffer
    ${tsw_active_xpath}=                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                          ${CCIDE_Locators}[signals][signal_activate_for_device]
    ...                                                                                                          replacing_value={device_name}
    ...                                                                                                          new_value=TSW-1070
    Wait Until Element Is Visible                                                                                ${buf_active_xpath}    timeout=5s
    ${tsw_has_focus}=                                                                                            Run Keyword And Return Status
    ...                                                                                                          Element Should Be Visible    ${tsw_active_xpath}
    Should Be Equal As Strings                                                                                   ${tsw_has_focus}    ${False}
    ...                                                                                                          msg=TSW-1070 still has active-cell after switching to Buffer detail view
    Log                                                                                                          Focus is on Buffer detail view    console=yes

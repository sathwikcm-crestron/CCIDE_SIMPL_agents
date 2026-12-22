*** Settings ***
Resource                                                                                         Resources/Keywords/DeleteSignalGlobally.robot





*** Variables ***
@{DEVICE_NAMES}                                                                                  TSW-1070
...                                                                                              XPanel
...                                                                                              C2N-AMP-6x100 (Cresnet)
...                                                                                              TSW-1060
...                                                                                              AM-100

&{DEVICE_INPUT_SIGNAL_1}                                                                          signal_type=Digital    signal_side=O1L1    signal_name=ONE
&{DEVICE_INPUT_SIGNAL_2}                                                                          signal_type=Digital    signal_side=O1L2    signal_name=ONEEE
&{DEVICE_INPUT_SIGNAL_3}                                                                          signal_type=Analog     signal_side=I2L1     signal_name=TWO
&{DEVICE_INPUT_SIGNAL_4}                                                                          signal_type=Analog     signal_side=I2L2     signal_name=TWOOO
&{DEVICE_INPUT_SIGNAL_5}                                                                          signal_type=Serial     signal_side=I3L2     signal_name=THREE
&{DEVICE_INPUT_SIGNAL_6}                                                                          signal_type=Serial     signal_side=I3L3     signal_name=ThREEEE

@{DEVICE_INPUT_LIST}                                                                              &{DEVICE_INPUT_SIGNAL_1}
...                                                                                               &{DEVICE_INPUT_SIGNAL_3}
...                                                                                               &{DEVICE_INPUT_SIGNAL_5}

@{DEVICE_INPUT_LIST1}                                                                             &{DEVICE_INPUT_SIGNAL_2}
...                                                                                               &{DEVICE_INPUT_SIGNAL_4}
...                                                                                               &{DEVICE_INPUT_SIGNAL_6}

@{LOGIC_LIST1}                                                                                   Analog Buffer 
...                                                                                              Memory Interlock
...                                                                                              Analog Initialize
...                                                                                              AND
...                                                                                              Analog Preset

&{SIGNAL_TYPE_1}                                                                                 name=Analog Initialize        signal_side=I1L1     signal_name=ONE      signal_type=Digital 
&{SIGNAL_TYPE_2}                                                                                 name=Analog Initialize        signal_side=O1L1    signal_name=TWO      signal_type=Analog
&{SIGNAL_TYPE_3}                                                                                 name=Memory Interlock         signal_side=I1L1     signal_name=ONE      signal_type=Digital

@{SIGNAL_TYPE_LIST}                                                                              &{SIGNAL_TYPE_1}
...                                                                                              &{SIGNAL_TYPE_2}
...                                                                                              &{SIGNAL_TYPE_3}

@{LOGIC_LIST2}                                                                                   Toggle 
...                                                                                              Serial I/O
...                                                                                              Analog Ramp

&{LOGIC_TYPE_1}                                                                                  name=Toggle         signal_side=I1L1    signal_name=ONEEE        signal_type=Digital 
&{LOGIC_TYPE_2}                                                                                  name=Serial I/O     signal_side=I1L2    signal_name=ONEEE        signal_type=Digital
&{LOGIC_TYPE_3}                                                                                  name=Serial I/O     signal_side=O1L1    signal_name=ThREEEE      signal_type=Serial
&{LOGIC_TYPE_4}                                                                                  name=Analog Ramp    signal_side=I1L2    signal_name=ONEEE        signal_type=Digital
&{LOGIC_TYPE_5}                                                                                  name=Analog Ramp    signal_side=O1L1    signal_name=TWOOO        signal_type=Analog

@{LOGIC_TYPE_LIST}                                                                               &{LOGIC_TYPE_1}
...                                                                                              &{LOGIC_TYPE_2}
...                                                                                              &{LOGIC_TYPE_3}
...                                                                                              &{LOGIC_TYPE_4}
...                                                                                              &{LOGIC_TYPE_5}                    

${CONTROL_SYSTEM}                                                                                 MC4
${SOLUTION_NAME}                                                                                  CONSIM_3298
${PROJECT_NAME}                                                                                   CONSIM_3298


*** Test Cases ***

Delete Any Device

    [Tags]                                                                                     regression    programming    vm1    run3    tag2


    [Teardown]                                                                                 Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system MC4

    Custom Create SIMPLE Solution                                                                sol_name=${SOLUTION_NAME}
    ...                                                                                          proj_name=${PROJECT_NAME}
    ...                                                                                          content_type=${CONTROL_SYSTEM}
    ...                                                                                          programming_type=Audio_Distribution

    
    #Step 2 - Add 5 different devices 1 device for each type, (Cresnet,Ethernet,COM Port.SNMP, Backnet) with double click or drag and drop
    Add Devices                                                                                  @{DEVICE_NAMES}


    #Step 3 - Add one appropriate logic symbol, which has same type of signals as device. Give signal name and do routing with device.
    #FOR                                                                                          ${logic_name}        IN        @{LOGIC_LIST1}
    Add Logic using Double Click                                                                 @{LOGIC_LIST1}
    #END

    Sleep                                                                                        5s
    
    Scroll Element Into View                                                                     ${CCIDE_Locators}[devices][tsw1070device]

    Double Click Element                                                                         ${CCIDE_Locators}[devices][tsw1070device]  
     
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        ${signal_type}=    Set Variable                                                           ${device['signal_type']}

        ${signal_side}=   Set Variable                                                           ${device['signal_side']}

        ${signal_name}=   Set Variable                                                           ${device['signal_name']}
        
        Add Signal Name to Device                                                                signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                                ${NONE}    ENTER  
    END

    Close Device Logic Module
    
    Sleep                                                                                        5s

    FOR    ${logic}    IN        @{SIGNAL_TYPE_LIST}

        ${name}=    Set Variable                                                                 ${logic['name']}
        ${signal_side}=   Set Variable                                                           ${logic['signal_side']}
        ${signal_name}=   Set Variable                                                           ${logic['signal_name']}
        ${signal_type}=   Set Variable                                                           ${logic['signal_type']}
        
        Scroll Project Explorer Container

        Scroll Element Into View                                                                 //div[contains(@id, "${name}")]

        Double Click Element                                                                     //div[contains(@id, "${name}")]

        Sleep                                                                                     5s
    
        Add Signal Name to Logic                                                                  logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}         
        #SeleniumLibrary.Press Keys                                                                                ${NONE}    ENTER
    
        Sleep                                                                                     5s
        
        ${color}                                                                                  Get Color Of the Text           type=${signal_type}
        
        #Should Be Equal As Strings                                                                ${color}     rgba(54, 59, 64, 0.98)
        Should Be Equal As Strings                                                                ${color}     rgba(0, 0, 0, 1) 

        Close Device Logic Module
        
        Sleep                                                                                     5s
    END

    #Step 4 - Right click on first device
    Click Element                                                                               ${CCIDE_Locators}[devices][tsw1070device]

    Open Context Menu                                                                           ${CCIDE_Locators}[devices][tsw1070device]

    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s

    #Step 5 - Click on delete option on context menu 
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][delete_menu_item]          timeout=10s

    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][delete_menu_item]
    
    #Step 6 - Check on confirmation popup
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]        timeout=10s
    
    #Step 7 - Click on cancel button.
    Element Should Be Visible                                                                   ${CCIDE_Locators}[signals][right_click][delete_signal_container][cancel_button]

    Sleep                                                                                       5s

    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][delete_signal_container][cancel_button]

    #Step 8 - Right click on children of targeted device.
    Click Element                                                                               ${CCIDE_Locators}[devices][tsw1070slot1]

    Open Context Menu                                                                           ${CCIDE_Locators}[devices][tsw1070slot1]

    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s

    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][delete_menu_item]          timeout=10s

    Element Should Be Visible                                                                   ${CCIDE_Locators}[signals][right_click][delete_menu_item_disbled]
    #Step 9 - Click on delete key on same symbol.
    
    Click Element                                                                              ${CCIDE_Locators}[devices][tsw1070device]

    Open Context Menu                                                                           ${CCIDE_Locators}[devices][tsw1070device]

    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][context_menu_container]        timeout=10s
    
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][delete_menu_item]          timeout=10s

    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][delete_menu_item]
    #Step 10 - Click on OK button.
    
    Wait Until Element Is Visible                                                               ${CCIDE_Locators}[signals][right_click][delete_signal_container][delete_confirm_signal]        timeout=10s
    
    Element Should Be Visible                                                                   ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]

    Sleep                                                                                       5s

    Click Element                                                                               ${CCIDE_Locators}[signals][right_click][delete_signal_container][yes_button]

    #Step 11 - Repeat same operation when device is open in detailed view
    Add Device                                                                                  TSW-1070        1

    Double Click Element                                                                        ${CCIDE_Locators}[devices][tsw1070device]

    delete device                                                                               TSW-1070

    #Step 12 - Repeat same operation when device is open in maximized view
    Add Device                                                                                  TSW-1070        1

    Double Click Element                                                                        ${CCIDE_Locators}[devices][tsw1070device]

    Sleep                                                                                       5s

    Click Element                                                                               dom:${CCIDE_ShadowRoot}[maximize]

    delete device                                                                               TSW-1070

    #Step 13 - Repeat steps for all devices.
    Add Device                                                                                  TSW-1070        1
    FOR                                                                                         ${device}        IN        @{DEVICE_NAMES}
        Scrll project Explorer Container Up

        Scroll Element Into View                                                                //div[contains(@id,'${device}')]
        
        Sleep                                                                                   5s

        Double Click Element                                                                    //div[contains(@id,'${device}')]
        
        Sleep                                                                                   5s

        delete device                                                                           ${device}
    END
    
    #Step 14 - Add logic, toggle, serial io and analog ramp. Add device TSW-1070, Make routing with all 3 logics with at least one signal of TSW-1070
    Add Device                                                                                  TSW-1070        1
    
    Scroll Element Into View                                                                     ${CCIDE_Locators}[devices][tsw1070device]

    Double Click Element                                                                         ${CCIDE_Locators}[devices][tsw1070device]  
     
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST1}
        ${signal_type}=    Set Variable                                                           ${device['signal_type']}

        ${signal_side}=   Set Variable                                                           ${device['signal_side']}

        ${signal_name}=   Set Variable                                                           ${device['signal_name']}
        
        Add Signal Name to Device                                                                signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                                ${NONE}    ENTER  
    END

    Close Device Logic Module
    
    Sleep                                                                                        5s

    #FOR                                                                                         ${logic_name}        IN        @{LOGIC_LIST2}
    Add Logic using Double Click                                                                 @{LOGIC_LIST2}
    #END
    
    FOR    ${sig}    IN            @{LOGIC_TYPE_LIST}

        ${name}=    Set Variable                                                                 ${sig['name']}
        ${signal_side}=   Set Variable                                                           ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                           ${sig['signal_name']}
        ${signal_type}=   Set Variable                                                           ${sig['signal_type']}
        
        Scroll Project Explorer Container

        Scroll Element Into View                                                                 //div[contains(@id, "${name}")]

        Double Click Element                                                                     //div[contains(@id, "${name}")]

        Sleep                                                                                     5s
    
        Add Signal Name to Logic                                                                  logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}         
        #SeleniumLibrary.Press Keys                                                                                ${NONE}    ENTER
    
        Sleep                                                                                     5s
        
        #Click Element                                                                             ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]

        ${color}                                                                                  Get Color Of the Text           type=${signal_type}
        #Should Be Equal As Strings                                                                ${color}     rgba(54, 59, 64, 0.98)
        Should Be Equal As Strings                                                                ${color}     rgba(0, 0, 0, 1) 

        Close Device Logic Module
        
        Sleep                                                                                     5s
    END
    #Step 15 - Delete TSW-1070

    delete device                                                                                 TSW-1070

    Click Element                                                                                 ${CCIDE_Locators}[tool_bar][tool_bar_save_all_button]
    
    #Check EULA File Exists in the system
    Check EULA File Exists                                                                        

*** Settings ***
Resource                                                                                         Resources/Helper/Helpers.robot





*** Variables ***
@{DEVICE_NAMES}                                                                                   XPanel
...                                                                                               TSW-1060

@{logicLists}                                                                                     Analog Buffer    
...                                                                                               Memory Interlock    
...                                                                                               Analog Initialize    

@{MODULE_NAMES}                                                                                   12-Button Keypad GUI Interface (AMS) Client (RSD) v1.2 (cm)
...                                                                                               12-button Numeric Keypad v1.1 (cm)
...                                                                                               1Beyond AutoTracker_IV-CAMA3_v1.0 (cm)

@{SIGNAL_LIST_1}                                                                                  Digital    
@{SIGNAL_LIST_2}                                                                                  Digital    Analog

&{DEVICE_INPUT_SIGNAL_1}                                                                          signal_type=Digital    signal_side=O1L1    signal_name=ONE
&{DEVICE_INPUT_SIGNAL_2}                                                                          signal_type=Digital    signal_side=O1L3    signal_name=ONEEE
&{DEVICE_INPUT_SIGNAL_3}                                                                          signal_type=Digital    signal_side=O1L5    signal_name=TWO
&{DEVICE_INPUT_SIGNAL_4}                                                                          signal_type=Analog     signal_side=O2L1    signal_name=TWOOO

@{DEVICE_INPUT_LIST}                                                                              &{DEVICE_INPUT_SIGNAL_1}
...                                                                                               &{DEVICE_INPUT_SIGNAL_2}

@{DEVICE_INPUT_LIST1}                                                                             &{DEVICE_INPUT_SIGNAL_3}
...                                                                                               &{DEVICE_INPUT_SIGNAL_4}

&{LOGIC_TYPE_1}                                                                                   name=Memory Interlock    signal_side=I1L1    signal_name=ONE 
&{LOGIC_TYPE_2}                                                                                   name=Memory Interlock    signal_side=I1L2    signal_name=ONEEE
&{LOGIC_TYPE_3}                                                                                   name=Memory Interlock    signal_side=I2L1    signal_name=TWO

@{LOGIC_TYPE_LIST}                                                                                &{LOGIC_TYPE_1}
...                                                                                               &{LOGIC_TYPE_2}
...                                                                                               &{LOGIC_TYPE_3}

*** Test Cases ***

Signal Color Validation

    [Tags]                                                                                        regression    programming    vm2    run1    tag1

    [Teardown]                                                                                    Close All Browsers

    Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with control system MC4

    Custom Create SIMPLE Solution                                                                 sol_name=CONSIM_3290
    ...                                                                                           proj_name=CONSIM_3290
    ...                                                                                           content_type=MC4
    ...                                                                                           programming_type=Audio_Distribution

    Sleep                                                                                         1s

    #Step 2 - Add device TSW-1070, check all joins.
    
    Add Device                                                                                    device_name=TSW-1070    num=0

    Scroll Element Into View                                                                      ${CCIDE_Locators}[devices][tsw1070device]

    Double Click Element                                                                          ${CCIDE_Locators}[devices][tsw1070device]                                                                      
    
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST}
        ${signal_type}=    Set Variable                                                           ${device['signal_type']}

        ${signal_side}=   Set Variable                                                            ${device['signal_side']}

        ${signal_name}=   Set Variable                                                            ${device['signal_name']}
        
        Add Signal Name to Device                                                                 signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                                ${NONE}    ENTER  
    END 
    Sleep                                                                                         1s
    
    Close Device Logic Module

    #Step 3 - Check with 5 different devices
    FOR    ${deviceName}    IN    @{DEVICE_NAMES}
        Add Device                                                                                device_name=${deviceName}    num=0

        Wait Until Element Is Visible                                                             xpath://span[text()='${deviceName}']        timeout=10s

         Scroll Element Into View                                                                 locator=xpath://div[contains(@id,'${deviceName}')]

         Double Click Element                                                                     locator=xpath://div[contains(@id,'${deviceName}')]  
    
         IF    '${deviceName}'=='C2N-AMP-6x100 (Cresnet)' or '${deviceName}'=='AM-100'
        
               ${bg_color}=                                                                       Get Color Of the Signal    Digital
               Validate Color Of signlas                                                          Digital     ${bg_color}
         ELSE
               Add Signal Name to Device                                                          signal_type=Digital    signal_side=I1L1    device_name=${deviceName}    signal_name=ABC
               Add Signal Name to Device                                                          signal_type=Analog     signal_side=I2L1    device_name=${deviceName}    signal_name=XYZ
               Add Signal Name to Device                                                          signal_type=Serial     signal_side=I3L1    device_name=${deviceName}    signal_name=PQR
        END

        Close Device Logic Module
    END

    #Step 4 - Check with 5 different logics
    Add Logic using Double Click                                                                  @{logicLists}

    FOR    ${logic}    IN    @{logicLists}
        
        Scroll Element Into View                                                                  //div[contains(@id,'${logic}')]
        Double Click Element                                                                      //div[contains(@id,'${logic}')]

        IF    '${logic}'=='Analog Preset' or '${logic}'=='Analog Initialize'
            Select Signal                                                                         ${logic}    I1L1    @{SIGNAL_LIST_2}
        ELSE
            Select Signal                                                                         ${logic}    I1L1    @{SIGNAL_LIST_1}
        END
       
        #Wait Until Element Is Visible                                                             //div[text()='${logic}']        timeout=10s
        Close Device Logic Module
    END

   #Step 5 - On TSW 1070 digital join/analog/serial joins , give multiple signal names

   Scroll Element Into View                                                                       ${CCIDE_Locators}[devices][tsw1070device]

    Double Click Element                                                                          ${CCIDE_Locators}[devices][tsw1070device]  
     
    FOR    ${device}    IN    @{DEVICE_INPUT_LIST1}
        ${signal_type}=    Set Variable                                                           ${device['signal_type']}

        ${signal_side}=   Set Variable                                                            ${device['signal_side']}

        ${signal_name}=   Set Variable                                                            ${device['signal_name']}
        
        Add Signal Name to Device                                                                 signal_type=${signal_type}    signal_side=${signal_side}    device_name=TSW-1070    signal_name=${signal_name}
        SeleniumLibrary.Press Keys                                                                ${NONE}    ENTER  
    END

    Close Device Logic Module
       
   #Step 6 - Whatever signal names are used with TSW-1070, use same with interlock logic
    Scroll Project Explorer Container
    Scroll Element Into View                                                                      ${CCIDE_Locators}[logics][memory_interlock]
    Double Click Element                                                                          ${CCIDE_Locators}[logics][memory_interlock]  
     
    FOR    ${sig}    IN            @{LOGIC_TYPE_LIST}
        ${name}=    Set Variable                                                                 ${sig['name']}
        ${signal_side}=   Set Variable                                                           ${sig['signal_side']}
        ${signal_name}=   Set Variable                                                           ${sig['signal_name']}
        
        Add Signal Name to Logic                                                                  logic_name=${name}    signal_side=${signal_side}    signal_name=${signal_name}                 
        Sleep                                                                                     1s
        ${color}                                                                                  Get Color Of the Text    Digital
        #Should Be Equal As Strings                                                                ${color}     rgba(54, 59, 64, 0.98)
        Should Be Equal As Strings                                                                ${color}     rgba(0, 0, 0, 1) 
        Sleep                                                                                     1s
    END

    Close Device Logic Module
        
    #Step 7 - Delete signal from TSW-1070 and verify on Interlock logic
    Scrll project Explorer Container Up
    Remove Signal Field from Device using Keyboard Shortcut                                       TSW-1070        O1L1        Digital
    Sleep                                                                                         1s
    Scroll Project Explorer Container
    Scroll Element Into View                                                                      ${CCIDE_Locators}[logics][memory_interlock]
    Double Click Element                                                                          ${CCIDE_Locators}[logics][memory_interlock]  
    Select Signal Field in a Logic or in a Module                                                 Interlock    I1L1
    Sleep                                                                                         1s
    ${color}                                                                                      Get Color Of the Text    Digital
    Should Be Equal As Strings                                                                    ${color}     rgba(219, 26, 26, 0.98)  
    Sleep                                                                                         1s
    Close Device Logic Module

   #Step 8 - Repeat same step multiple times.
    Scrll project Explorer Container Up
    Remove Signal Field from Device using Keyboard Shortcut                                       TSW-1070    O1L3    Digital
    Sleep                                                                                         1s
    Remove Signal Field from Device using Keyboard Shortcut                                       TSW-1070    O1L5    Digital
    Sleep                                                                                         1s
    
    Scroll Project Explorer Container
    Scroll Element Into View                                                                      ${CCIDE_Locators}[logics][memory_interlock]
    Double Click Element                                                                          ${CCIDE_Locators}[logics][memory_interlock]  
    Select Signal Field in a Logic or in a Module                                                 Interlock       I1L2
    Sleep                                                                                         1s
    ${color}                                                                                      Get Color Of the Text    Digital
    Should Be Equal As Strings                                                                    ${color}     rgba(219, 26, 26, 0.98)  
    Sleep                                                                                         1s
    
    Select Signal Field in a Logic or in a Module                                                 Interlock       I2L1
    Sleep                                                                                         1s
    ${color}                                                                                      Get Color Of the Text    Digital
    Should Be Equal As Strings                                                                    ${color}     rgba(219, 26, 26, 0.98)  
    Sleep                                                                                         5s
    Close Device Logic Module

   #Step 9 - Add analog buffer for ambiguous join
    Sleep                                                                                         1s
    Scroll Project Explorer Container
   
    Scroll Element Into View                                                                      ${CCIDE_Locators}[logics][analog_buffer]

    Double Click Element                                                                          ${CCIDE_Locators}[logics][analog_buffer]

   #Step 10 - Give existing analog or serial join to amabigious join
     
    Scroll Project Explorer Container
    Scroll Element Into View                                                                      //div[contains(@id, "Analog Buffer")]
    Double Click Element                                                                          //div[contains(@id, "Analog Buffer")]

    Sleep                                                                                         1s
    
    Add Signal Name to Logic                                                                      logic_name=Analog Buffer    signal_side=I1L2    signal_name=TWOOO             
    Sleep                                                                                         1s
    Select Signal Field in a Logic or in a Module                                                 Analog Buffer       O1L1
    Sleep                                                                                         1s
    Select Signal Field in a Logic or in a Module                                                 Analog Buffer       I1L2
    Sleep                                                                                         1s
    ${color}                                                                                      Get Color Of the Text    Analog
    # Should Be Equal As Strings                                                                    ${color}     rgba(54, 59, 64, 0.98)
    Should Be Equal As Strings                                                                    ${color}     rgba(0, 0, 0, 1) 
    Close Device Logic Module
    Sleep                                                                                         1s

   #Step 11 - Do Expansion of all types of join multiple times   
    Scroll Element Into View                                                                      ${CCIDE_Locators}[logics][analog_buffer]
    Double Click Element                                                                          ${CCIDE_Locators}[logics][analog_buffer]
    Select Signal On A Logic                                                                      Analog Buffer    I1L1
    ${bg_color}=                                                                                  Get Color Of the Signal    Digital                                                                  


    #Check EULA File Exists in the system
    Check EULA File Exists

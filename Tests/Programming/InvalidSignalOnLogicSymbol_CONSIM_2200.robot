*** Settings ***
Resource                                                                    Resources/Keywords/InvalidSignal.robot

*** Variables ***
&{LIST_1}                                                                       name=Logic Wave Pulse                    signal_side=I1L1     signal_type=Digital    signal_name=ABC
&{LIST_2}                                                                       name=Analog Scaler w/o Zero Pass         signal_side=O1L1     signal_type=Analog     signal_name=BCA    
&{LIST_3}                                                                       name=Serial I/O                          signal_side=I1L1     signal_type=Serial     signal_name=KKK
&{LIST_4}                                                                       name=Analog Buffer                       signal_side=I1L2     signal_type=any        signal_name=XYZ

@{LISTS}                                                                        &{LIST_1}
...                                                                             &{LIST_2}
...                                                                             &{LIST_3}
...                                                                             &{LIST_4}

*** Test Cases ***

Invalid signals on Logic Symbols valiations
  
    [Tags]                                                                      regression    programming    vm2    run1    tag4
    [Teardown]                                                                  Close All Browsers
    
    #Step 1 - Create a new solution and Simpl project 
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                               sol_name=Invalidsignal
    ...                                                                         proj_name=Invalidsignal
    ...                                                                         content_type=AV3
    ...                                                                         programming_type=Audio_Distribution

    #Step 2 - Check digital signal name with analog and serial signals
    Add a Device
    # Check digital signal name with analog and serial signals
    
    # #Step 3 - Check analog signal name with digital and serial signals
    Check analog signal name with digital and serial signals
    
    #Multiple Error Toast Message                                                digital
    #Sleep                                                                       3s     
    #Multiple Error Toast Message                                                serial
    #Sleep                                                                       3s     
    # #Step 4 - Check serial signal name with analog and digital signals
    Check serial signal name with analog and digital signals
    
    # Multiple Error Toast Message                                                analog
    # Sleep                                                                       3s        
    # Multiple Error Toast Message                                                serial
    # Sleep                                                                       3s        
    #Step 5 - Check invalid signal name by giving space
    Check invalid signal name by giving space

    #Step 6 - Create a new solution with SIMPL project
    Sleep                                                                       1s        
    Multiple Error Toast Message                                                digital
    Sleep                                                                       1s        
    Multiple Error Toast Message                                                analog
    Sleep                                                                       1s        
    Multiple Error Toast Message                                                serial
    
    Close Solution
    Custom Create SIMPLE Solution                                               sol_name=newInvalidsignal
    ...                                                                         proj_name=newInvalidsignal
    ...                                                                         content_type=AV3
    ...                                                                         programming_type=Audio_Distribution



    #Step 7 - Add few modules in simpl program by dragging
    Add few modules in simpl program by dragging

    #Step 8 - When signal is in edit mode press tab
    When signal is in edit mode press tab

    #Step 9 - keep clicking signal for logic or device
    keep clicking signal for logic or device

    #Step 10 - keep pressing enter in symbol
    keep pressing enter in symbol

    #Enhancement step - Check for all digital/analog/serial or ambiguous type of signal.
    Open Logic View
    
    FOR                                                                                      ${logic_name}        IN        @{LISTS}
        ${name}=    Set Variable                                                             ${logic_name['name']}
        
        Add Module or Logic				                                                     ${name}
        Verify Module or Logic				                                                 ${name}

        #Add Logic using Double Click                                                         text=${name}        name=${name}
    END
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

    #Check EULA File Exists in the system
    Check EULA File Exists

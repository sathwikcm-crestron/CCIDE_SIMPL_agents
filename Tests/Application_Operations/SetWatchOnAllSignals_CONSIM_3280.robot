*** Settings ***
Resource                                                              Resources/Keywords/SetWatchOnAllSignals.robot



*** Variables ***

@{DEVICE_LIST}                                                        TSW-1070
...                                                                   HZ2-KPCN

@{DEVICE_NAMES}                                                       TSW-1070
...                                                                   HZ2-KPCN Button/LED Functions

@{DEVICE_SLOTS}                                                       ${CCIDE_Locators}[devices][slot2_toggle]
...                                                                   ${CCIDE_Locators}[devices][slot1_toggle]

@{LOGIC_LIST}                                                         Serial Send
...                                                                   Analog Non-Volatile Ramp
...                                                                   Analog Initialize
...                                                                   Toggle
...                                                                   Analog Equate

@{MODULE_LIST}                                                        AccuWater R116 (cm)
...                                                                   Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)
...                                                                   12-button Numeric Keypad v1.1 (cm)
...                                                                   Adcom GTP-602 (cm)
...                                                                   Animator v1.1 (cm)


${CONTROL_SYSTEM}                                                      MC4                                                         
${SOLUTION_NAME}                                                       CONSIM_3280
${PROJECT_NAME}                                                        CONSIM_3280



*** Test Cases ***

Set Watch On All Signals

    [Tags]                                                             regression    application_operation    vm1    run4    tag1
    [Teardown]                                                         Close All Browsers


    Launch CCIDE Application

    Custom Create SIMPLE Solution                                         sol_name=${SOLUTION_NAME}
    ...                                                                   proj_name=${PROJECT_NAME}
    ...                                                                   content_type=${CONTROL_SYSTEM}
    ...                                                                   programming_type=Audio_Distribution
 
    # Step -2 Add  logics/devices/modules symbol
    # Step -3 Use Ctrl +Shift + B to add signal names to all symbols, Perform following actions on all symbols one by one. Apply Set watch to all needed signals
 
    Add Logic and Generate Signal Names                                     @{LOGIC_LIST}
    
    Add Modules And Generate Signal Names                                   @{MODULE_LIST}
    
    Add Devices And Generate Symbols                                        @{DEVICE_LIST}
    
    FOR                                                                     ${device_name}        IN        @{DEVICE_SLOTS}
        ${stat}=                                                            Run Keyword And Return Status
        ...                                                                 Element Should Be Visible
        ...                                                                 ${device_name}
        IF   ${stat}==True
            Click Element                                                   ${device_name}
        END
    END
    

    # step -4 Check Set watch to All on All digital signal of logic/device/module symbol with right click menu
    # step -5 Check Set watch to All on All analog signal of logic/device/module symbol with right click menu
    # step -6 Check Set watch to All on All serial signal of logic/device/module symbol with right click menu
    

    FOR    ${device_name}    IN    @{DEVICE_NAMES}
        Check Set watch to All on All signal of logic/device/module symbol with right click menu    name=${device_name}    signal_side=I1L1
    END

    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        Check Set watch to All on All signal of logic/device/module symbol with right click menu    name=${logic_name}    signal_side=I1L1
    END
    
    FOR    ${module_name}    IN    @{MODULE_LIST}
        Check Set watch to All on All signal of logic/device/module symbol with right click menu    name=${module_name}    signal_side=I1L1
    END
    
    # step -7 Check Dirty state when Set watch to All is applied on signal
    ${title}=        Get Title
    Should Contain                                                                                ${title}    *
    Log                                                                                           The window title is: ${title}
    
    # Step -8 Check Set watch all for symbols from right click menu in programming section

    Check Set watch all for symbols from right click menu in Programming/Hardware section    target_path=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming] 
    
    FOR    ${logic_name}    IN    @{LOGIC_LIST}
        Open Detaiil Symbol    name=${logic_name}

        Validate Set Watch on All Signals on Symbol

        Close Device Logic Module
    END


    # Step -9 Check Set watch all for symbols from right click menu in Hardware section
    # Step -10 Repeat same actions to all symbols

    ${hardware_path}=                                                      Custom Dynamically Change the XPath
    ...                                                                    identifier_value=${CCIDE_Locators}[solution_explorer][speed_key_div][hardware]
    ...                                                                    replacing_value={control_system-name}
    ...                                                                    new_value=${CONTROL_SYSTEM}


    Check Set watch all for symbols from right click menu in Programming/Hardware section    target_path=${hardware_path}


     FOR    ${device_name}    IN    @{DEVICE_NAMES}
        Open Detaiil Symbol    name=${device_name}

        Validate Set Watch on All Signals on Symbol

        Close Device Logic Module
    END

    # Step -11 Apply set watch all on 3 signals, rename them one by one (New Singal names) and verify

    Open Detaiil Symbol    name=Toggle

    Select Signal        Toggle     I1L1     Digital
     ${signal_name_xpath}                                                                                         Custom Dynamically Change the XPath
    ...                                                                                                           ${CCIDE_Locators}[signals][signal_input_device_1]
    ...                                                                                                           replacing_value={device_name}
    ...                                                                                                           new_value=Toggle

    ${signal_xpath}                                                                                               Custom Dynamically Change the XPath
    ...                                                                                                           ${signal_name_xpath}
    ...                                                                                                           replacing_value={signal_side}
    ...                                                                                                           new_value=I1L1

    Open Context Menu                           ${signal_xpath}

    Rename Signal Globally    rename_input=XYZ

    Validate Set Watch on All Signals on Symbol
    
    #Check EULA File Exists in the system
    Check EULA File Exists

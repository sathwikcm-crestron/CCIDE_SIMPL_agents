
*** Comments ***
Add Interlock, Analog Init, Discrete Serial send,XSIG,Stepper2
interock                                                                                                         div_signal_I1L3
init                                                                                                             div_signal_I1L1
descrete serial                                                                                                  div_signal_I1L1
xsig                                                                                                             div_signal_I1L2
steeper2                                                                                                         div_signal_O1L5

 

*** Settings ***
Resource                                                                                                         Resources/Keywords/ExpandSymbol.robot





*** Variables ***

&{logic3}                                                                                                        name=Multiple Discrete Serial Send           signal_side=Signal:1:Input
&{logic2}                                                                                                        name=Analog Initialize                       signal_side=Signal:1:Input
&{logic4}                                                                                                        name=Intersystem Communications              signal_side=Signal:2:Input
&{logic5}                                                                                                        name=Stepper with Progress & Reset           signal_side=Signal:5:Output
&{logic6}                                                                                                        name=Analog RAM                              signal_side=Signal:1:Input
&{logic1}                                                                                                        name=Interlock                               signal_side=Signal:3:Input
&{logic7}                                                                                                        name=Analog Preset                           signal_side=Signal:1:Output
&{logic8}                                                                                                        name=Analog RAM From Database                signal_side=Signal:1:Input
&{logic9}                                                                                                        name=Serial Buffer                           signal_side=Signal:2:Input
&{logic10}                                                                                                       name=AND                                     signal_side=Signal:1:Input


@{LOGIC_LIST_SIGNAL}                                                                                             &{logic1}
...                                                                                                              &{logic2}
...                                                                                                              &{logic3}
...                                                                                                              &{logic4}
...                                                                                                              &{logic5}



@{LOGIC_LIST}                                                                                                    Interlock
...                                                                                                              Analog Initialize
...                                                                                                              Multiple Discrete Serial Send
...                                                                                                              Intersystem Communications
...                                                                                                              Stepper with Progress & Reset
...                                                                                                              Analog RAM
...                                                                                                              Analog Preset
...                                                                                                              Analog RAM From Database
...                                                                                                              Serial Buffer
...                                                                                                              Analog Buffer
...                                                                                                              AND

${CONTROL_SYSTEM}                                                                                                MC4
${SOLUTION_NAME}                                                                                                 CONSIM_3286
${PROJECT_NAME}                                                                                                  CONSIM_3286




*** Test Cases ***


Expand Symbol Validation


    [Documentation]

    [Tags]                                                                                                          Regression    application_operation    vm1    run1    tag1
    #Step 1- Create a Solution

    [Teardown]                                                                                                      Close All Browsers

    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                                   sol_name=${SOLUTION_NAME}
    ...                                                                                                             proj_name=${PROJECT_NAME}
    ...                                                                                                             content_type=${CONTROL_SYSTEM}
    ...                                                                                                             programming_type=Audio_Distribution
    
    #Step 2- Add Interlock, Analog INIT, Discrete Serial Send, XSIG, Stepper2
    #FOR                                                                                                              ${logic_name}         IN        @{LOGIC_LIST}
    Add Logic using Double Click                                                                                     @{LOGIC_LIST}
    #END


    #Step 3-Check with right click menu Insert paramter /signal field for digital signal for interlock symbol
    FOR                                                                                                              ${logic}        IN        @{LOGIC_LIST_SIGNAL}
        ${name}=                                                                                                     Set Variable        ${logic['name']}

        ${signal_side}=                                                                                              Set Variable        ${logic['signal_side']}

        Check With right Click Menu Insert                                                                           ${name}             ${signal_side}

        Check With ALT+ Menu Insert                                                                                  ${name}             ${signal_side}

    END

    # Step 4- Check with 1000 join scenario in Stepper2
    Check with 1000 join scenario in Stepper2


    #Step 5- Add toggle and try to expand
    Add toggle and try to expand
    

    #Check EULA File Exists in the system
    Check EULA File Exists






                     
              


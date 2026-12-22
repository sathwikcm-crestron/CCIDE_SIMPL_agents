*** Settings ***
Resource                                                 Resources/Keywords/SymbolProgram.robot

*** Test Cases ***
Symbol Programming Validation
    [Documentation]             Digital, Analog and serial signal names are created without any errors in devices and logics. 

    [Tags]                      regression    programming    vm1    run2    tag1

    [Teardown]                  Close All Browsers
    Launch CCIDE Application

   Custom Create SIMPLE Solution                 sol_name=CONSIM_2277
    ...                                          proj_name=CONSIM_2277
    ...                                          content_type=AV3
    ...                                          programming_type=Audio_Distribution

    Create digital, analog and serial signal names on touch panel and corresponding logics

    Enter 1,0 digital signal values on digital, analog and serial signal types

    Enter spaces along with characters while creating signal names in digital, analog and serial

    Enter illegal characters while during signal name creation at digital, analog and serial signal types

    Edit signal without enter and switch to different detail view

    #Check EULA File Exists in the system
    Check EULA File Exists





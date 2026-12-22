*** Settings ***
Resource                                                                                     Resources/Helper/Helpers.robot

*** Variables ***

@{LIST}                                                                                    Intersystem Communications


${SOURCE_ELEMENT_ID}      //*[contains(text(), '16-button Box')]

${TARGET_ELEMENT_ID}      //*[@id='Port-01: ']//div

*** Test Cases ***

First Test
    [Tags]                                                                                       firsttest


    [Teardown]                                                                                   Close All Browsers

   Launch CCIDE Application

    #Step 1 - Create a new solution with SIMPL project with CP3 when Construct is installed with ALL Users mode

    Custom Create SIMPLE Solution                                                                sol_name=FirstTest
    ...                                                                                          proj_name=FirstTest
    ...                                                                                          content_type=MC4
    ...                                                                                          programming_type=Audio_Distribution
    
    Add Logic using Double Click                                                                 @{LIST}
    
    ${tst1080_device_xpath}=                                                                     Dynamic XPath Change for Device Logic and Module
    ...                                                                                          element_name=IP-ID-09: TST-1080
    Log         ${tst1080_device_xpath}        console=yes
    
    #Insert Multiple Signal Fields                                                                Intersystem Communications        I1L2       2
    #Insert Multiple Signal Fields                                                                Intersystem Communications        O1L2       2
    #Insert Multiple Signal Fields                                                                Intersystem Communications        I2L1       1002
    #Insert Multiple Signal Fields                                                                Intersystem Communications        O2L1       2

    Sleep                                                                                         1s
    
    Check EULA File Exists

*** Settings ***
Resource                                                                                                           Resources/Keywords/DeviceLibrary.robot

*** Test Cases ***

Device library pane
    [Documentation]                                                                                                    Compilation is carried out without saving project from hamburger menu.
    ...                                                                                                                Compilation is carried out from hamburger menu by clicking on rebuild project.
    ...                                                                                                                Compilation is carried out from hamburger menu after clean up by clicking on build project.
    ...                                                                                                                Compilation is carried out from hamburger menu after clean up by clicking on re-build project.
        
    [Tags]                                                                                                             regression    programming    vm2    run4    tag3
    [Teardown]                                                                                                         Close All Browsers
    
    #Step 1 - Create a new solution and Simpl project 
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                                      sol_name=devlibval
    ...                                                                                                                proj_name=devlibval
    ...                                                                                                                content_type=AV3
    ...                                                                                                                programming_type=Audio_Distribution

    Sleep                                                                                                              1s
    Reset View Layout
    Sleep                                                                                                              1s

    #Step 3 - Check Device Library is loaded with "Crestron and Third Party" Datas
    Check Device Library is loaded with "Crestron and Third Party" Datas
    
     #Step 3b enhancement - Check close/reopen pane, blue highlight and no JS console errors
    Check Close and Reopen Device Pane Via Menu And Close And Verify Blue Highlight And No Exceptions
    #Step 4 - Check the Devices library can be closed on the panes.
    # Wait Until Element Is Visible                                                                                    locator=dom:${CCIDE_ShadowRoot}[close_pane]                                                                                     timeout=4s

    #Execute Javascript                                                                                                 ${CCIDE_ShadowRoot}[close_pane].click()

    Wait Until Element Is Not Visible                                                                                  locator=dom:${CCIDE_Locators}[devices][third_library]                                                                           timeout=10s

    


    # ${status}=                                                                                                         Run Keyword And Return Status
    # ...                                                                                                                Element Should Be Visible
    # ...                                                                                                                //div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]//parent::div//parent::li[@aria-expanded='true']
    # IF                                                                                                                 ${status}==True
    #     Click Element                                                                                                  xpath://div[@id='Hardware: AV3']//preceding::span[contains(@class,('toggle'))]
    # END
    Check the Devices Library Will be Shown on the View Menu

    #Step 6 - Check able to tab and untab the Device manager panes
    #Step 7 - Check able to docking and undocking the Device manager panes
    #Step 8 - Check able to Pin and unpin The device manager panes.
    Check Able to Pin and Unpin The Device Manager Panes

    #Enhancement Step  - Close and reopen device pane via menu and shortcut key, verify blue highlight and no exceptions
    #Check Close and Reopen Device Pane Via Menu And Close And Verify Blue Highlight And No Exceptions


    #Step 9 - Check able to Resize the Device manager panes
    #Step 10 - Check able to Reposition the Device manager panes
    #Step 11 - Check after resize and reposition of the Device manager panes all the Device details are present
    #Step 12 - Check grouping can be shown be two options "All devices" and Category"
    Check Grouping Can Be Shown

    # #Step 13 - Check filtering of box with keyword type by user
    Check filtering of box with keyword type by user

    

    # #Step 14 - Create a new solution with SIMPL project
    Close Solution

    
    Custom Create SIMPLE Solution                                                                                      sol_name=devlibval2
    ...                                                                                                                proj_name=devlibval2
    ...                                                                                                                content_type=AV3
    ...                                                                                                                programming_type=Audio_Distribution
    
    Sleep                                                                                                              1s
    Reset View Layout
    Sleep                                                                                                              1s


    # #Step 15 - Add few modules in simpl program by dragging
    Add Device Modules


    # #Step 16 - Check signal edit for blank signal with single click of mouse
    Check signal edit for blank signal with single click of mouse Device


    #Step 17 - Check signal edit for signal having existing name with single click of mouse
    Check signal edit for signal having existing name with single click of mouse Device

    #Step 18 - Check signal edit with single click on digital join
    Check signal edit with single click on digital join Device

    #Step 19 - Check signal edit with single click on analog join
    Check signal edit with single click on analog join Device

    #Step 20 - Check signal edit with single click on serial join
    Check signal edit with single click on serial join Device

    #Step 21 - check signal edit on first signal
    check signal edit on first signal

    #Step 22 - check signal edit on last signal
    check signal edit on last signal

    #Step 23 - check keyboard navigation till last element of modules
    check keyboard navigation till last element of device

    # #Step 24 - Check multiple signals of different modules after construct restart

    #Check EULA File Exists in the system
    Check EULA File Exists

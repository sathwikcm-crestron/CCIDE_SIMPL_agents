*** Settings ***
Resource                                                                                                   Resources/Keywords/Solution.robot


*** Test Cases ***


Rename Sub Folder Validation
    [Documentation]                                                                                            Rename subfolder by editing the default values after selection in comment field under 
    ...                                                                                                        general properties window.
    ...                                                                                                        Rename subfolder by passing the value during sub folder creation after colon with speedkey.
    
    [Tags]                                                                                                     regression    programming    vm2    run4    tag6
    [Teardown]                                                                                                 Close All Browsers
    #Step                                                                                                      1- Create a Solution and a SIMPL Program
    Launch CCIDE Application

    Custom Create SIMPLE Solution                                                                              sol_name=renamesol
    ...                                                                                                        proj_name=renameproj
    ...                                                                                                        content_type=AV3
    ...                                                                                                        programming_type=Audio_Distribution
    
    #Step 2- Rename sub folder name by entering values in comment field under general properties window
    Rename sub folder name by entering values in comment field under general properties window                 text=1024

    Add Comment in Properites Section                                                                          text=Ã¤Â¸Â­Ã¦â€“â€¡

    Add Comment in Properites Section                                                                          text=Ã˜Â§Ã™Å½Ã™â€žÃ™â€™Ã˜Â¹Ã™Å½Ã˜Â±Ã™Å½Ã˜Â¨Ã™ÂÃ™Å Ã™Å½Ã™â€˜Ã˜Â©Ã™Â

    Add Comment in Properites Section                                                                          text=AB123@

    Add Comment Using Keborad SHortcut in Properites Section                                                   text=Edited Folder Name

    #Step 3- Use speed key by passing value after colon
    Use speed key by passing value after colon

    #Check EULA File Exists in the system
    Check EULA File Exists

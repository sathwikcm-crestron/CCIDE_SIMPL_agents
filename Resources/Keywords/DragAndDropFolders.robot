*** Settings ***
Resource                                               Resources/Helper/Helpers.robot



*** Variables ***


@{LOGIC_LIST}                                                                                JK Flip Flop    
...                                                                                          Interlock    
...                                                                                          Toggle
...                                                                                          Serial Send
...                                                                                          Analog Buffer
...                                                                                          Analog Preset
...                                                                                          Serial I/O



@{FOLDER_NAMES}                                                                              F1
...                                                                                          F2
...                                                                                          F3
...                                                                                          F4
...                                                                                          F5
...                                                                                          F6
...                                                                                          F7
...                                                                                          F8
...                                                                                          F9
...                                                                                          F10


@{MODULE_LIST}                                                                               AccuWater R116 (cm)    
# ...                                                                                          Adagio (AADS) 12 Button Keypad Interface v2.3 (cm)    
# ...                                                                                          Adcom GTP-602 (cm)
# ...                                                                                          Animator v1.1 (cm)   



&{FOLDER_NAME_WITH_LOGIC1}                                                                  folder_name=F1     logic_name=JK Flip Flop
&{FOLDER_NAME_WITH_LOGIC2}                                                                  folder_name=F2     logic_name=Interlock
&{FOLDER_NAME_WITH_LOGIC3}                                                                  folder_name=F3     logic_name=Toggle
&{FOLDER_NAME_WITH_LOGIC4}                                                                  folder_name=F4     logic_name=Serial Send
&{FOLDER_NAME_WITH_LOGIC5}                                                                  folder_name=F5     logic_name=Analog Buffer
&{FOLDER_NAME_WITH_LOGIC6}                                                                  folder_name=F6     logic_name=Analog Preset
&{FOLDER_NAME_WITH_LOGIC7}                                                                  folder_name=F7     logic_name=Serial I/O
&{FOLDER_NAME_WITH_LOGIC8}                                                                  folder_name=F8     logic_name=JK Flip Flop
&{FOLDER_NAME_WITH_LOGIC9}                                                                  folder_name=F9     logic_name=Toggle
&{FOLDER_NAME_WITH_LOGIC10}                                                                 folder_name=F10    logic_name=Interlock


@{FOLDER_NAME_WITH_LOGIC_LIST}                                                              &{FOLDER_NAME_WITH_LOGIC1} 
...                                                                                         &{FOLDER_NAME_WITH_LOGIC2}  
...                                                                                         &{FOLDER_NAME_WITH_LOGIC3} 
...                                                                                         &{FOLDER_NAME_WITH_LOGIC4}                                      
...                                                                                         &{FOLDER_NAME_WITH_LOGIC5} 
...                                                                                         &{FOLDER_NAME_WITH_LOGIC6} 
...                                                                                         &{FOLDER_NAME_WITH_LOGIC7} 
...                                                                                         &{FOLDER_NAME_WITH_LOGIC8} 
...                                                                                         &{FOLDER_NAME_WITH_LOGIC9} 
...                                                                                         &{FOLDER_NAME_WITH_LOGIC10} 




*** Keywords ***

Adding multiple logic symbols in folder

    Add Folder Using ALT+S    host_name=Programming
    
    Click Element    //div[contains(@id,'S-1 : New Subsystem')]

    # FOR                                                                   ${logic_name}        IN        @{LOGIC_LIST}
        
    #     Add Logic using Drag and Drop On Target                                    text=${logic_name}        target_xpath=//div[contains(@id,'S-1 : New Subsystem')]
    # END

    Toggle Subfolders    name=S-1 : New Subsystem
    







Adding multiple modules symbols in folder


    Add Folder Using ALT+S    host_name=Programming
    

    # Add Modules on Target    @{MODULE_LIST}    target_xpath=//div[contains(@id,'S-2 : New Subsystem')]

    Toggle Subfolders    name=S-2 : New Subsystem




Add folder target, and symbol PRESET


    Add Folder Using ALT+S    host_name=Programming

    Click Element    //div[contains(@id,'S-3 : New Subsystem')]

    Wait Until Element Is Visible    ${CCIDE_Locators}[properties][comment]    timeout=10s

    Click Element    ${CCIDE_Locators}[properties][comment]

    Clear Element Text    ${CCIDE_Locators}[properties][comment]

    Input Text    locator=${CCIDE_Locators}[properties][comment]    text=Target

    SeleniumLibrary.Press Keys    ${CCIDE_Locators}[properties][comment]    ENTER   

     ${xpath}                                                                                   Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=Target 

    Wait Until Element Is Visible    ${xpath}    timeout=10s


    Add Logic using Drag and Drop On Target    Analog Preset    target_xpath=${CCIDE_Locators}[solution_explorer][speed_key_div][speed_key_programming]

    





Drag and drop on a symbol PRESET without pressing shift key


    
    
    ${source_xpath}                                                                                    Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=Analog Preset   


    ${target_xpath}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=S-1 : New Subsystem  

    Wait Until Element Is Visible    ${source_xpath}    timeout=10s

    # ${text}=    SeleniumLibrary.Get Text    ${logic_xpath}
    # ${parts}=    Split String    ${text}    :

    # ${s1}=    Strip String    ${parts[0]}

    # ${new_subsystem_value}=    Set Variable      ${s1}  
    # ${res_subsystem}=    Catenate    ${new_subsystem_value}     :    New Subsystem

    # ${matches}=    Get Regexp Matches    string=${s1}    pattern=\d+(?:\.\d+)?
    # ${last}=    Get From List    ${matches}    -1
    # ${int_last}=    Convert To Integer    ${last}

    #  ${text}=    Set Variable    ${host_name}
    #     ${parts}=    Split String    ${text}    :
    #     ${s1}=    Convert To String    ${parts}[0]
    #     ${trimmed}=    Remove String    ${s1}    ${SPACE}
    #     Log    ${trimmed}    console=yes
    #     ${sep}=    Evaluate    ':' if ':' in '''${trimmed}''' else '-'
    #     ${parts}=    Split String    ${trimmed}    ${sep}
    #     ${len}=    Get Length    ${parts}
    #     IF    ${len}>1
    #         ${number_part}=    Strip String    ${parts}[1]
    #         Log    ${number_part}    console=yes
    #         ${number_part_int}=    Convert To Integer    ${number_part}
    #         ${subparts}=    Split String    ${number_part}    .
    #         Log    ${subparts}    console=yes
    #         ${last}=    Get From List    ${subparts}    -1
    #         ${int}=    Convert To Integer    ${last}
    #         Log    Final Integer: ${int}    console=yes
    #     END



    # ${new_logic_value}=    Set Variable     ${s1}.${int_last}

    # ${logic_subsystem}=    Catenate    ${new_subsystem_value}     :    Analog Preset
    


    
    ${js}                                                                                                         Get File                        ${EXECDIR}/Resources/Utils/dragndropcolor.js
    ${source}=     Set Variable                 "${source_xpath}"
    ${target}=    Set Variable                  "${target_xpath}"
    Execute Javascript                           ${js}; return DragNDropColor(${source},${target});

    Sleep    5s

    # ${new_subsystem_path}                                                                            Custom Dynamically Change the XPath
    #    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
    #    ...                                                                                           replacing_value={host_name}
    #    ...                                                                                           new_value=${res_subsystem}    


    # ${new_logic_path}                                                                                Custom Dynamically Change the XPath
    #    ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
    #    ...                                                                                           replacing_value={host_name}
    #    ...                                                                                           new_value=${logic_subsystem}   


    # Wait Until Element Is Visible    locator=${new_subsystem_path}    timeout=10s

    # Wait Until Element Is Visible    locator=${new_logic_path}    timeout=10s



Drag and drop on a folder target without pressing shift key

    ${source_xpath}                                                                                    Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=S-1 : New Subsystem   


    ${target_xpath}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=Target  

    Wait Until Element Is Visible    ${source_xpath}    timeout=10s
    

    ${js}                                                                                                         Get File                        ${EXECDIR}/Resources/Utils/dragndropcolor.js
    ${source}=     Set Variable                 "${source_xpath}"
    ${target}=    Set Variable                  "${target_xpath}"
    Execute Javascript                           ${js}; return DragNDropColor(${source},${target});
    Sleep    10s





Drag and drop a folder on programming node


    ${source_xpath}                                                                                    Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=Programming  


    ${target_xpath}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=Target 

    ${js}                                       Get File                        ${EXECDIR}/Resources/Utils/dragndropcolor.js
    ${source}=     Set Variable                 "${source_xpath}"
    ${target}=    Set Variable                  "${target_xpath}"
    Execute Javascript                           ${js}; return DragNDropColor(${source},${target});
    Sleep    10s

    Toggle Subfolders    name=Target
    



Try to drag and drop a folder on its child folder

    
    Add Folder Using ALT+S    host_name=Programming




     ${source_xpath}                                                                                 Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=S-3 : New Subsystem  


    ${target_xpath}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=Target 

    ${js}                                       Get File                        ${EXECDIR}/Resources/Utils/dragndropcolor.js
    ${source}=     Set Variable                 "${source_xpath}"
    ${target}=    Set Variable                  "${target_xpath}"
    Execute Javascript                           ${js}; return DragNDropColor(${source},${target});


    Sleep    10s


    ${target_xpath_2}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=S-2.1 : New Subsystem 

    ${js}                                       Get File                        ${EXECDIR}/Resources/Utils/dragndropcolor.js
    ${source}=     Set Variable                 "${target_xpath}"
    ${target}=    Set Variable                  "${target_xpath_2}"
    Execute Javascript                           ${js}; return DragNDropColor(${source},${target});
    Sleep    10s

    Toggle Subfolders    name=Target


Create nesting of 10 folders, with name F1 to F10

    ${host_name}=    Set Variable    Programming
    FOR    ${folder_name}    IN    @{FOLDER_NAMES}
        Add Folder Using ALT+S    host_name=${host_name}

        ${host_name}=    Set Variable    ${folder_name}

        Sleep    5s

        Rename/Comment New Subsystems    name=${folder_name}
    END

    Toggle Subfolders    name=F1


Add random logic symbols to all folders


    FOR    ${folders}    IN    @{FOLDER_NAME_WITH_LOGIC_LIST}

        ${folder_name}=    Set Variable    ${folders['folder_name']}
        ${logic_name}=     Set Variable    ${folders['logic_name']}


        ${host_xpath}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=${folder_name} 


       Wait Until Element Is Visible    locator=${host_xpath}    timeout=10s

       Scroll Element Into View    ${host_xpath}

       Click Element    ${host_xpath}

       Add Logic using Drag and Drop On Target    ${logic_name}    target_xpath=${host_xpath}

        Sleep    5s
    END


    Toggle Subfolders    name=F1
    


Drag and drop folder to 2nd level, on a folder and on a symbol
    
    Add Folder Using ALT+S    host_name=Programming

    ${source_xpath}                                                                                  Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=S-4 : New Subsystem  

    ${target_xpath}                                                                                  Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=F2 


   Toggle subfolders Open    name=F1

#    Sleep    5s

    ${js}                                       Get File                        ${EXECDIR}/Resources/Utils/dragndropcolor.js
    ${source}=     Set Variable                 "${source_xpath}"
    ${target}=    Set Variable                  "${target_xpath}"
    Execute Javascript                           ${js}; return DragNDropColor(${source},${target});
    Sleep    5s

    Toggle Subfolders    name=F1




Drag and drop folder to 5th level on a folder and on a folder

    Add Folder Using ALT+S    host_name=Programming

    ${source_xpath}                                                                                 Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=S-4 : New Subsystem  


    ${target_xpath}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=F5 

   Toggle subfolders Open    name=F1

    ${js}                                       Get File                        ${EXECDIR}/Resources/Utils/dragndropcolor.js
    ${source}=     Set Variable                 "${source_xpath}"
    ${target}=    Set Variable                  "${target_xpath}"
    Execute Javascript                           ${js}; return DragNDropColor(${source},${target});
    Sleep    5s
    Toggle Subfolders    name=F1


Drag and drop folder to 10th level on a folder and on a symbol

    
    Add Folder Using ALT+S    host_name=Programming

    ${source_xpath}                                                                                 Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=S-4 : New Subsystem  


    ${target_xpath}                                                                                Custom Dynamically Change the XPath
       ...                                                                                           ${CCIDE_Locators}[solution_explorer][programming][sub_folder][dynamic_subfolder] 
       ...                                                                                           replacing_value={host_name}
       ...                                                                                           new_value=F10 

   Toggle subfolders Open    name=F1

    ${js}                                       Get File                        ${EXECDIR}/Resources/Utils/dragndropcolor.js
    ${source}=     Set Variable                 "${source_xpath}"
    ${target}=    Set Variable                  "${target_xpath}"
    Execute Javascript                           ${js}; return DragNDropColor(${source},${target});
    Sleep    5s

    Toggle Subfolders    name=F1
    












    
    





     


    


    

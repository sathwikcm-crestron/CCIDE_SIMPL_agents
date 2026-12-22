*** Settings ***
Library                                                                                                       SeleniumLibrary
Library                                                                                                       OperatingSystem
Library                                                                                                       Collections
Library                                                                                                       Process
Library                                                                                                       platform
Library                                                                                                       Screenshot
Library                                                                                                       DateTime  
Library                                                                                                       String
Library                                                                                                       Resources/Utils/type_utils.py
Library                                                                                                       Resources/Utils/keyboard_shortcuts.py
Library                                                                                                       Resources/Utils/driver_health.py
Library                                                                                                       Resources/Utils/mac_compat.py
Variables                                                                                                     Data/xpath.yaml
Variables                                                                                                     Data/path.yaml
Variables                                                                                                     Data/shadowRoot.yaml

Resource                                                                                                     ../Keywords/SymbolExpansion.robot

*** Variables ***

${platform} =                                                                                                 Evaluate sys.platform | sys

${SPLASH_WINDOW_TITLE}                                                                                        CRESTRON CONSTRUCT

${LAUNCH_TIMEOUT}         30 s
${POLL_INTERVAL}          300 ms
${SPLASH_TOKEN}           splash    # change if your splash is identifiable by a different token/substr

${MAC_LAUNCH_ATTEMPTS}           3
${MAC_APP_INIT_SECONDS}          60
${MAC_APP_INIT_LOG_INTERVAL}     10
${MAC_READY_TIMEOUT_SECONDS}     180
# Matches the main app and its Electron helper processes.
${MAC_APP_BUNDLE_PATTERN}        Crestron Construct.app/

*** Keywords ***

Launch CCIDE Application
    Enable Mac Compatibility
    ${os_name}=                                                                                               Get Operating System Name
    IF    '${os_name}'=='Darwin'
       Custom Launch CCIDE Application For MAC
    ELSE
         Custom Launch CCIDE Application For Windows
    END

Custom Launch CCIDE Application For Windows
    Wait Until Keyword Succeeds                          3x         8s          Custom Launch CCIDE Application



Wait For Any Window
    [Documentation]    Wait until at least one browser window is present.
    Wait Until Keyword Succeeds    ${LAUNCH_TIMEOUT}    ${POLL_INTERVAL}    Browser Window Handles Should Exist


Switch To Latest Browser Window
    [Documentation]    Switch to the newest available window handle after app startup.
    Wait Until Keyword Succeeds    15s    500ms    Browser Window Handles Should Exist
    ${handles}=    Get Window Handles
    ${latest_handle}=    Get From List    ${handles}    -1
    Switch Window    locator=${latest_handle}
    Sleep    500ms


Browser Window Handles Should Exist
    ${handles}=    Get Window Handles
    ${count}=    Get Length    ${handles}
    Should Be True    ${count} > 0


Get Dynamic Free Debug Port
    [Documentation]    Reserve an available local TCP port for Electron remote debugging.
    ${sock}=    Evaluate    __import__('socket').socket(__import__('socket').AF_INET, __import__('socket').SOCK_STREAM)
    ${bind_addr}=    Evaluate    ('127.0.0.1', 0)
    Call Method    ${sock}    bind    ${bind_addr}
    ${sock_name}=    Call Method    ${sock}    getsockname
    ${free_port}=    Set Variable    ${sock_name}[1]
    Call Method    ${sock}    close
    RETURN    ${free_port}


Ensure No CCIDE Instance Running
    [Documentation]    Fails fast if a Crestron Construct instance survives cleanup; a second instance hangs solution creation.
    FOR    ${attempt}    IN RANGE    10
        ${result}=    Run Process    tasklist    /FI    IMAGENAME eq Crestron Construct.exe    /NH    stdout=PIPE    stderr=PIPE
        ${running}=    Evaluate    'crestron construct.exe' in $result.stdout.lower()
        IF    not ${running}    RETURN
        ${kill}=    Run Process    taskkill    /F    /T    /IM    Crestron Construct.exe    stdout=PIPE    stderr=PIPE
        Sleep    1s
    END
    Fail    Crestron Construct.exe is still running after cleanup (started as administrator or by another user?). Close it on the VM and rerun. tasklist: ${result.stdout} taskkill: ${kill.stdout} ${kill.stderr}

Resolve Windows Chromedriver Path
    [Documentation]    Resolve Windows chromedriver path without invoking Selenium Manager browser selection.
    ${configured_driver}=    Set Variable    ${CCIDE}[paths][chrome_driver_path]
    ${configured_exists}=    Run Keyword And Return Status    OperatingSystem.File Should Exist    ${configured_driver}
    IF    ${configured_exists}
        RETURN    ${configured_driver}
    END
    Log    Configured chromedriver not found at '${configured_driver}'. Falling back to PATH lookup (where chromedriver).    console=True

    ${where_result}=    Run Process    where    chromedriver    stdout=PIPE    stderr=PIPE
    ${where_output}=    Set Variable    ${where_result.stdout}
    ${has_path}=    Run Keyword And Return Status    Should Not Be Empty    ${where_output}
    IF    ${has_path}
        @{lines}=    Split String    ${where_output}    \n
        ${first_driver}=    Get From List    ${lines}    0
        RETURN    ${first_driver}
    END

    RETURN    chromedriver


Create Webdriver Session For Windows
    [Arguments]    ${options}
    [Documentation]    Create Chrome session using explicit chromedriver path to keep Electron binary binding stable.
    ${driver_path}=    Resolve Windows Chromedriver Path
    Log    Windows chromedriver path selected: ${driver_path}    console=True
    ${chrome_service}=    Evaluate
    ...    sys.modules['selenium.webdriver.chrome.service'].Service(executable_path=r'''${driver_path}''')
    ...    sys
    Create WebDriver    Chrome    service=${chrome_service}    options=${options}
    Make Webdriver Fail Fast


Create And Attach Windows Webdriver
    [Arguments]    ${options}
    [Documentation]    Create a fresh driver session and attach to the latest CCIDE window handle.
    Run Keyword And Ignore Error    Close Browsers And Own Chromedrivers
    Create Webdriver Session For Windows    ${options}
    Wait For Any Window
    Switch To Latest Browser Window


Wait For Open Existing Solution On Windows
    [Documentation]    Stabilize startup by refreshing to latest window handle until Open Existing Solution is visible.
    FOR    ${idx}    IN RANGE    20
        Webdriver Session Should Be Alive
        Run Keyword And Ignore Error    Switch To Latest Browser Window
        ${eula_visible}=    Run Keyword And Return Status
        ...    Element Should Be Visible
        ...    xpath:${CCIDE_Locators}[solution_create][end_user_license]
        IF    ${eula_visible}
            Scroll and Accept EULA
        END
        ${ready}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible
        ...    ${CCIDE_Locators}[solution_create][open_existing_solution]
        ...    timeout=2s
        IF    ${ready}
            RETURN
        END
        Sleep    1s
    END

    Run Keyword And Ignore Error    Switch To Latest Browser Window
    Wait Until Page Contains Element    id=OpenExistingSolution    timeout=10s


Webdriver Session Should Be Alive
    ${alive}=    Webdriver Session Is Alive
    IF    not ${alive}
        Fail    CCIDE webdriver session died during startup (chromedriver or Crestron Construct exited); relaunching.
    END


Custom Launch CCIDE Application
    [Documentation]                                                                                           This will help open the CCIDE application using exe path ${CCIDE}[paths][application_path]
    Run Keyword And Ignore Error                                                                              Clean Up Crestron Process
    Ensure No CCIDE Instance Running
    
    ${options}=                                                                                               Evaluate        sys.modules['selenium.webdriver'].ChromeOptions()    sys
    # Existing static port approach (kept for reference):
    # Call Method                                                                                               ${options}        add_argument    --remote-debugging-port\=7070
    ${dynamic_debug_port}=                                                                                    Get Dynamic Free Debug Port
    Set Suite Variable                                                                                        ${CCIDE_DEBUG_PORT}    ${dynamic_debug_port}
    Log                                                                                                       Using dynamic CCIDE debug port: ${CCIDE_DEBUG_PORT}    console=True
    Call Method                                                                                               ${options}        add_argument    --remote-debugging-port\=${CCIDE_DEBUG_PORT}
    Call Method                                                                                               ${options}        add_argument    --no-sandbox
    Call Method                                                                                               ${options}        add_argument    disable-gpu
    ${app_path}                                                                                               Catenate    SEPARATOR=\   %{USERPROFILE}        ${CCIDE}[paths][application_path]
    ${app_exists}=                                                                                             Run Keyword And Return Status    OperatingSystem.File Should Exist    ${app_path}
    IF                                                                                                         not ${app_exists}
        Fail                                                                                                   CCIDE executable not found at '${app_path}'. Update Data/path.yaml -> CCIDE.paths.application_path for this VM.
    END
    ${options.binary_location}=                                                                               Set Variable         ${app_path}
    Wait Until Keyword Succeeds                                                                               2x    5s    Create And Attach Windows Webdriver    ${options}
    Wait For Open Existing Solution On Windows
    Sleep                                                                                                     2s
    General Multiple Error Toast Message
    
    
Custom Launch CCIDE Application For MAC
    Launch CCIDE Application For MAC


Launch CCIDE Application For MAC
    [Documentation]    Launches CCIDE on macOS and relaunches when the app or driver session dies during startup.
    FOR    ${attempt}    IN RANGE    1    ${MAC_LAUNCH_ATTEMPTS} + 1
        Log    macOS CCIDE launch attempt ${attempt}/${MAC_LAUNCH_ATTEMPTS}    console=True
        ${launch_epoch}=    Evaluate    time.time()    time
        ${launched}=    Try Launch CCIDE Application For MAC    ${attempt}
        IF    ${launched}    RETURN
        Save CCIDE Crash Report For MAC    ${attempt}    ${launch_epoch}
    END
    Fail    Crestron Construct did not reach the startup page in ${MAC_LAUNCH_ATTEMPTS} launch attempts. See launch warnings, ccide_app_attempt*.log and ccide_crash_attempt*.ips in ${OUTPUT DIR}.


Try Launch CCIDE Application For MAC
    [Documentation]    Returns ${TRUE} when the startup page is ready, ${FALSE} when the app or driver session dies.
    [Arguments]    ${attempt}
    Run Keyword And Ignore Error    Clean Up Crestron Process
    Wait Until CCIDE Processes Exit On MAC

    ${app_log}=    Set Variable    ${OUTPUT DIR}${/}ccide_app_attempt${attempt}.log
    ${started}    ${message}=    Run Keyword And Ignore Error    Ensure CCIDE App Running For MAC    ${app_log}
    IF    '${started}'=='FAIL'
        Log    CCIDE DevTools endpoint did not come up: ${message}    level=WARN
        RETURN    ${FALSE}
    END
    ${initialized}=    Wait For CCIDE Initialization On MAC
    IF    not ${initialized}    RETURN    ${FALSE}

    ${options}=    Evaluate
    ...    sys.modules['selenium.webdriver'].ChromeOptions()
    ...    sys, selenium.webdriver
    Call Method    ${options}    add_argument    --no-sandbox
    Call Method    ${options}    add_argument    --disable-dev-shm-usage
    Call Method    ${options}    add_argument    --disable-gpu
    ${debug_address}=    Set Variable    127.0.0.1:${CCIDE}[ports][remote_debugger_port]
    Call Method    ${options}    add_experimental_option    debuggerAddress    ${debug_address}

    ${attached}    ${message}=    Run Keyword And Ignore Error
    ...    Wait Until Keyword Succeeds    30s    1s    Create Attached Webdriver For MAC    ${options}
    IF    '${attached}'=='FAIL'
        Log    WebDriver attach failed: ${message}    level=WARN
        RETURN    ${FALSE}
    END
    Log    ChromeDriver session created successfully on attempt ${attempt}    console=True
    Make Webdriver Fail Fast

    ${responsive}=    Run Keyword And Return Status
    ...    Wait Until Keyword Succeeds    15s    1s    Browser Window Handles Should Exist
    IF    not ${responsive}
        Log    WebDriver session is not responsive after attach.    level=WARN
        RETURN    ${FALSE}
    END
    ${switched}=    Run Keyword And Return Status    Switch To Latest Browser Window
    IF    not ${switched}    RETURN    ${FALSE}

    Run Keyword And Ignore Error    Handle Save Dialog On Launch For MAC
    ${eula_visible}=    Run Keyword And Return Status
    ...    Element Should Be Visible    xpath:${CCIDE_Locators}[solution_create][end_user_license]
    IF    ${eula_visible}
        Run Keyword And Ignore Error    Scroll and Accept EULA
    END

    ${ready}=    Wait For Open Existing Solution Or App Exit On MAC
    RETURN    ${ready}


Wait For CCIDE Initialization On MAC
    [Documentation]    Waits for app start-up while checking every interval that the process has not crashed.
    ${elapsed}=    Set Variable    ${0}
    WHILE    ${elapsed} < ${MAC_APP_INIT_SECONDS}
        Sleep    ${MAC_APP_INIT_LOG_INTERVAL}s
        ${elapsed}=    Evaluate    ${elapsed} + ${MAC_APP_INIT_LOG_INTERVAL}
        ${alive}=    CCIDE Process Is Running On MAC
        IF    not ${alive}
            Log    Crestron Construct exited ${elapsed}s after launch.    level=WARN
            RETURN    ${FALSE}
        END
        Log    App initializing... ${elapsed}/${MAC_APP_INIT_SECONDS} seconds elapsed    console=True
    END
    ${endpoint_ok}=    Run Keyword And Return Status    CCIDE Devtools Endpoint Should Be Reachable
    IF    not ${endpoint_ok}
        Log    CCIDE DevTools endpoint unreachable after initialization wait.    level=WARN
    END
    RETURN    ${endpoint_ok}


Wait For Open Existing Solution Or App Exit On MAC
    [Documentation]    Fails fast (returns ${FALSE}) when the app process or driver session dies instead of polling a dead session.
    ${deadline}=    Evaluate    time.monotonic() + ${MAC_READY_TIMEOUT_SECONDS}    time
    WHILE    True
        ${alive}=    CCIDE Process Is Running On MAC
        IF    not ${alive}
            Log    Crestron Construct exited before the startup page was ready.    level=WARN
            RETURN    ${FALSE}
        END
        ${session_ok}=    Run Keyword And Return Status    Browser Window Handles Should Exist
        IF    not ${session_ok}
            Log    WebDriver session stopped responding before the startup page was ready.    level=WARN
            RETURN    ${FALSE}
        END
        ${ready}=    Run Keyword And Return Status    Wait For Open Existing Solution On MAC
        IF    ${ready}    RETURN    ${TRUE}
        ${now}=    Evaluate    time.monotonic()    time
        IF    ${now} >= ${deadline}    BREAK
    END
    Log    Startup page not ready within ${MAC_READY_TIMEOUT_SECONDS}s.    level=WARN
    RETURN    ${FALSE}


CCIDE Process Is Running On MAC
    ${result}=    Run Process    pgrep    -f    ${CCIDE}[paths][mac_application_path]    stdout=PIPE    stderr=PIPE
    ${running}=    Evaluate    bool($result.stdout.strip())
    RETURN    ${running}


Wait Until CCIDE Processes Exit On MAC
    [Documentation]    Prevents relaunching while a previous Construct instance or its debug port is still alive.
    ${stopped}=    Run Keyword And Return Status
    ...    Wait Until Keyword Succeeds    15s    500ms    CCIDE Processes Should Be Stopped On MAC
    IF    not ${stopped}
        Log    Previous Construct processes still alive; force killing.    level=WARN
        Run Process    pkill    -9    -f    ${MAC_APP_BUNDLE_PATTERN}    stdout=PIPE    stderr=PIPE
        Wait Until Keyword Succeeds    10s    500ms    CCIDE Processes Should Be Stopped On MAC
    END


CCIDE Processes Should Be Stopped On MAC
    ${procs}=    Run Process    pgrep    -f    ${MAC_APP_BUNDLE_PATTERN}    stdout=PIPE    stderr=PIPE
    Should Be Empty    ${procs.stdout.strip()}    Crestron Construct processes still running: ${procs.stdout}
    ${port}=    Run Process    lsof    -ti:${CCIDE}[ports][remote_debugger_port]    stdout=PIPE    stderr=PIPE
    Should Be Empty    ${port.stdout.strip()}    Debug port ${CCIDE}[ports][remote_debugger_port] is still in use.


Save CCIDE Crash Report For MAC
    [Documentation]    Copies the crash report written during this launch attempt into the Robot output folder.
    [Arguments]    ${attempt}    ${since_epoch}
    ${pattern}=    Evaluate    os.path.expanduser('~/Library/Logs/DiagnosticReports/Crestron Construct*.ips')    os
    # ReportCrash writes the .ips a few seconds after the crash.
    FOR    ${_}    IN RANGE    5
        ${reports}=    Evaluate    sorted(glob.glob($pattern), key=os.path.getmtime)    glob, os
        IF    $reports
            ${latest}=    Set Variable    ${reports}[-1]
            ${mtime}=    Evaluate    os.path.getmtime($latest)    os
            IF    ${mtime} >= ${since_epoch}
                ${target}=    Set Variable    ${OUTPUT DIR}${/}ccide_crash_attempt${attempt}.ips
                Copy File    ${latest}    ${target}
                Log    Crestron Construct crash report saved: ${target}    level=WARN
                RETURN
            END
        END
        Sleep    2s
    END
    Log    No new Crestron Construct crash report found for launch attempt ${attempt}.    console=True


Handle Save Dialog On Launch For MAC
    [Documentation]    Best-effort handler for optional launch-time Save/Save As dialogs on macOS.
    ${save_button_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    xpath:${CCIDE_Locators}[save_changes][save_solution]
    ...    timeout=2s
    IF    ${save_button_visible}
        Click Element    xpath:${CCIDE_Locators}[save_changes][save_solution]
        Run Keyword And Ignore Error
        ...    Wait Until Element Is Not Visible
        ...    xpath:${CCIDE_Locators}[save_changes][save_solution]
        ...    timeout=8s
        RETURN
    END

    # Native dialog path: scope clicks to Crestron Construct only (no global keystrokes).
    Run Keyword And Ignore Error    Run Process
    ...    osascript
    ...    -e
    ...    tell application "System Events"
    ...    -e
    ...    tell process "Crestron Construct"
    ...    -e
    ...    try
    ...    -e
    ...    click button "Save" of window 1
    ...    -e
    ...    end try
    ...    -e
    ...    end tell
    ...    -e
    ...    end tell
    ...    stdout=PIPE
    ...    stderr=PIPE


Wait For Open Existing Solution On MAC
    Run Keyword And Ignore Error    Handle Save Dialog On Launch For MAC
    ${status}=    Run Keyword And Return Status
    ...    Wait Until Page Contains Element
    ...    id=OpenExistingSolution
    ...    timeout=8s
    IF    ${status}
        RETURN
    END
    Run Keyword And Ignore Error    Switch To Latest Browser Window
    Run Keyword And Ignore Error    Handle Save Dialog On Launch For MAC
    Wait Until Page Contains Element
    ...    id=OpenExistingSolution
    ...    timeout=8s


Wait For SIMPL Program Title
    [Arguments]    ${timeout}=10s
    ${exact_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible
    ...    ${CCIDE_Locators}[solution_explorer][details][SIMPL_Program_title]
    ...    timeout=${timeout}
    IF    ${exact_visible}
        RETURN
    END
    Run Keyword And Ignore Error    Switch To Latest Browser Window
    Wait Until Element Is Visible
    ...    xpath://div[contains(@title,'SIMPL Program')]
    ...    timeout=${timeout}


Ensure Chromedriver Is Running For MAC
    ${port_busy_result}=    Run Process    lsof    -ti:9515    stdout=PIPE    stderr=PIPE
    ${port_stdout}=    Set Variable    ${port_busy_result.stdout}
    ${port_has_listener}=    Run Keyword And Return Status    Should Not Be Empty    ${port_stdout}
    IF    not ${port_has_listener}
        ${driver_path}=    Resolve MAC Chromedriver Path
        Run Keyword And Ignore Error    Terminate Process    chromedriver    kill=True
        Start Process
        ...    ${driver_path}
        ...    --port
        ...    9515
        ...    alias=chromedriver
        ...    stdout=NONE
        ...    stderr=NONE
    END
    Wait Until Keyword Succeeds    20s    500ms    Chromedriver Port Should Be Ready


Resolve MAC Chromedriver Path
    ${usr_local_exists}=    Run Keyword And Return Status    OperatingSystem.File Should Exist    /usr/local/bin/chromedriver
    IF    ${usr_local_exists}
        RETURN    /usr/local/bin/chromedriver
    END
    ${homebrew_exists}=    Run Keyword And Return Status    OperatingSystem.File Should Exist    /opt/homebrew/bin/chromedriver
    IF    ${homebrew_exists}
        RETURN    /opt/homebrew/bin/chromedriver
    END
    ${configured_driver}=    Set Variable    ${CCIDE}[paths][mac_chrome_driver_path]
    ${configured_exists}=    Run Keyword And Return Status    OperatingSystem.File Should Exist    ${configured_driver}
    IF    ${configured_exists}
        RETURN    ${configured_driver}
    END
    RETURN    chromedriver


Chromedriver Port Should Be Ready
    ${ready_result}=    Run Process    lsof    -ti:9515    stdout=PIPE    stderr=PIPE
    ${pid_text}=    Set Variable    ${ready_result.stdout}
    Should Not Be Empty    ${pid_text}


Create Remote Webdriver For MAC
    [Arguments]    ${options}
    ${driver_path}=    Resolve MAC Chromedriver Path
    Log    Create Remote Webdriver For MAC using driver path: ${driver_path}    console=True
    Create WebDriver
    ...    Remote
    ...    command_executor=http://localhost:9515
    ...    options=${options}


Create Webdriver Session For MAC
    [Arguments]    ${options}
    ${status}    ${message}=    Run Keyword And Ignore Error
    ...    Create Remote Webdriver For MAC
    ...    ${options}
    IF    '${status}'=='PASS'
        RETURN
    END

    Log    Remote webdriver init failed on macOS. Falling back to attach mode. Error: ${message}    console=True
    Ensure CCIDE App Running For MAC
    ${attach_options}=    Evaluate
    ...    sys.modules['selenium.webdriver'].ChromeOptions()
    ...    sys, selenium.webdriver
    ${debug_address}=    Set Variable    127.0.0.1:${CCIDE}[ports][remote_debugger_port]
    Call Method    ${attach_options}    add_experimental_option    debuggerAddress    ${debug_address}
    Create WebDriver
    ...    Chrome
    ...    options=${attach_options}


Create Attached Webdriver For MAC
    [Arguments]    ${options}
    ${driver_path}=    Resolve MAC Chromedriver Path
    Log    Create Attached Webdriver For MAC resolved driver path: ${driver_path}    console=True
    ${driver_exists}=    Run Keyword And Return Status    OperatingSystem.File Should Exist    ${driver_path}
    IF    ${driver_exists}
        Run Process    chmod    +x    ${driver_path}    stdout=PIPE    stderr=PIPE
        ${status}    ${message}=    Run Keyword And Ignore Error
        ...    Create Attached Webdriver With Service For MAC
        ...    ${options}
        ...    ${driver_path}
        IF    '${status}'=='PASS'
            RETURN
        END
        Log    Mac attach via explicit chromedriver path failed. Falling back to Selenium-managed driver. Error: ${message}    console=True
    END

    Create WebDriver
    ...    Chrome
    ...    options=${options}


Create Attached Webdriver With Service For MAC
    [Arguments]    ${options}    ${driver_path}
    ${chrome_service}=    Evaluate
    ...    sys.modules['selenium.webdriver.chrome.service'].Service(executable_path=r'''${driver_path}''')
    ...    sys
    Create WebDriver
    ...    Chrome
    ...    service=${chrome_service}
    ...    options=${options}


Ensure CCIDE App Running For MAC
    [Arguments]    ${log_file}=DEVNULL
    ${app_path}=    Set Variable    ${CCIDE}[paths][mac_application_path]
    ${app_proc}=    Run Process    pgrep    -f    ${app_path}    stdout=PIPE    stderr=PIPE
    ${stdout_val}=    Set Variable    ${app_proc.stdout}
    ${is_running}=    Run Keyword And Return Status    Should Not Be Empty    ${stdout_val}
    ${should_start}=    Set Variable    ${FALSE}
    IF    not ${is_running}
        ${should_start}=    Set Variable    ${TRUE}
    ELSE
        ${endpoint_ok}=    Run Keyword And Return Status    CCIDE Devtools Endpoint Should Be Reachable
        IF    not ${endpoint_ok}
            Log    CCIDE is running but DevTools endpoint is not reachable. Restarting with debug port.    console=True
            Stop CCIDE Host Process    save_before_close=False
            Wait Until CCIDE Processes Exit On MAC
            ${should_start}=    Set Variable    ${TRUE}
        END
    END

    IF    ${should_start}
        ${launch_args}=    Create List    --remote-debugging-port\=${CCIDE}[ports][remote_debugger_port]
        # --single-threaded avoids the macOS V8 SIGBUS crash at launch; pass -v MAC_CCIDE_JS_FLAGS: to disable
        ${js_flags}=    Get Variable Value    \${MAC_CCIDE_JS_FLAGS}    --single-threaded
        IF    len($js_flags) > 0
            Append To List    ${launch_args}    --js-flags\=${js_flags}
            Log    macOS V8 flags: ${js_flags}    console=True
        END
        Start Process
        ...    ${app_path}
        ...    @{launch_args}
        ...    alias=ccide_app
        ...    stdout=${log_file}
        ...    stderr=STDOUT
    END
    Wait Until Keyword Succeeds    25s    500ms    CCIDE Debug Port Should Be Ready
    Wait Until Keyword Succeeds    25s    1s    CCIDE Devtools Endpoint Should Be Reachable


CCIDE Debug Port Should Be Ready
    ${debug_port_result}=    Run Process
    ...    lsof
    ...    -ti:${CCIDE}[ports][remote_debugger_port]
    ...    stdout=PIPE
    ...    stderr=PIPE
    ${pid_text}=    Set Variable    ${debug_port_result.stdout}
    Should Not Be Empty    ${pid_text}


CCIDE Devtools Endpoint Should Be Reachable
    ${endpoint}=    Set Variable    http://127.0.0.1:${CCIDE}[ports][remote_debugger_port]/json/version
    ${curl_result}=    Run Process    curl    -s    ${endpoint}    stdout=PIPE    stderr=PIPE
    ${body}=    Set Variable    ${curl_result.stdout}
    Should Not Be Empty    ${body}
    Should Contain    ${body}    webSocketDebuggerUrl

Scroll and Accept EULA 
    Wait Until Element Is Visible    ${CCIDE_Locators}[solution_create][license_agreement_scroll]    timeout=10s
    ${eula_text}=    Get WebElement    ${CCIDE_Locators}[solution_create][license_agreement_scroll]
    Execute Javascript    arguments[0].scrollTop = arguments[0].scrollHeight;
    ...    ARGUMENTS    ${eula_text}
    Wait Until Element Is Enabled    ${CCIDE_Locators}[solution_create][accept_button]    timeout=10s
    Click Element    ${CCIDE_Locators}[solution_create][accept_button]
    Wait Until Element Is Not Visible    ${CCIDE_Locators}[solution_create][end_user_license]    timeout=10s

# Part 2: How Does the Application Actually Open?

> This is the most important thing to understand before writing any test. Every single test starts by opening Crestron Construct. Here's exactly how that happens.

---

## The One-Liner

> When you run a test, Robot Framework uses **Selenium + ChromeDriver** to launch `Crestron Construct.exe` with a special debug port (7070), then controls the app's UI like a web browser.

---

## Step 0: What Happens When You Type the Command

```powershell
python -m robot Tests\SomeTest.robot
```

Robot Framework reads the test file. The very first thing most tests do:

```robot
*** Test Cases ***
My Test
    Launch CCIDE Application    ← This kicks off EVERYTHING
```

That keyword lives in `Resources/Helper/Helpers.robot` — the central hub file.

---

## Step 1: OS Detection

```robot
Launch CCIDE Application
    ${os_name}=    Get Operating System Name
    IF    '${os_name}'=='Darwin'
       Custom Launch CCIDE Application For MAC
    ELSE
       Custom Launch CCIDE Application       ← Windows path
    END
```

`Darwin` = macOS (that's the kernel name Apple uses). Your machines use Windows, so let's follow that path.

---

## Step 2: Setting Up Chrome Options

```robot
Custom Launch CCIDE Application
    ${options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys
    Call Method    ${options}    add_argument    --remote-debugging-port\=7070
    Call Method    ${options}    add_argument    --no-sandbox
    Call Method    ${options}    add_argument    disable-gpu
```

This creates a **ChromeOptions** object — think of it as a settings bag. Three arguments are added:

| Argument | Why it's needed |
|----------|----------------|
| `--remote-debugging-port=7070` | **THE KEY** — Opens a debug backdoor on port 7070 so ChromeDriver can connect |
| `--no-sandbox` | Disables Chrome's security sandbox (needed for automation) |
| `disable-gpu` | Prevents GPU-related crashes during headless/automated runs |

### Why port 7070?

Crestron Construct is an **Electron app** — it uses Chromium (the engine behind Chrome) to render its UI. By telling it to open port 7070 for debugging, we give ChromeDriver a way to send commands to the app.

```mermaid
sequenceDiagram
    participant RF as Robot Framework
    participant CD as ChromeDriver
    participant P as Port 7070
    participant CC as Crestron Construct

    RF->>CD: "Launch app with these options"
    CD->>CC: Start Crestron Construct.exe<br/>with --remote-debugging-port=7070
    CC->>P: "I'm listening on port 7070"
    CD->>P: Connect via Chrome DevTools Protocol
    P->>CC: Commands flow through
    Note over CD,CC: Now ChromeDriver can<br/>control the app's UI!
```

---

## Step 3: Building the App Path

```robot
    ${app_path}    Catenate    SEPARATOR=\    %{USERPROFILE}    ${CCIDE}[paths][application_path]
```

This builds the full path to the executable. Let's break it down:

| Part | Value | Example |
|------|-------|---------|
| `%{USERPROFILE}` | Windows environment variable | `C:\Users\qeadmin` |
| `${CCIDE}[paths][application_path]` | From `path.yaml` | `\AppData\Local\Programs\Crestron Construct\Crestron Construct.exe` |
| **Combined** | Full path | `C:\Users\qeadmin\AppData\Local\Programs\Crestron Construct\Crestron Construct.exe` |

`Catenate SEPARATOR=\` joins them with a backslash.

### Where is `${CCIDE}` defined?

In `Data/path.yaml`:

```yaml
CCIDE:
  paths:
    application_path:  \AppData\Local\Programs\Crestron Construct\Crestron Construct.exe
  ports:
    remote_debugger_port: 7070
```

When `Helpers.robot` says `Variables    Data/path.yaml`, all YAML keys become Robot variables. So `${CCIDE}[paths][application_path]` reads the nested YAML value.

---

## Step 4: Tell ChromeDriver WHERE the App Is

```robot
    ${options.binary_location}=    Set Variable    ${app_path}
```

This is crucial. Normally, ChromeDriver launches Google Chrome. But we're telling it: **"Don't open Chrome. Open THIS instead"** — and we point it to `Crestron Construct.exe`.

---

## Step 5: Create the WebDriver (LAUNCH!)

```robot
    Create WebDriver    Chrome    options=${options}
```

**This is the line that actually opens the application.**

What happens under the hood:

```mermaid
flowchart TD
    A["Create WebDriver called"] 
    --> B["SeleniumLibrary starts ChromeDriver"]
    --> C["ChromeDriver reads options:<br/>binary = Crestron Construct.exe<br/>port = 7070"]
    --> D["ChromeDriver launches<br/>Crestron Construct.exe"]
    --> E["App window appears on screen"]
    --> F["ChromeDriver connects to port 7070"]
    --> G["✅ Selenium can now control the app"]
```

> **No URL is used!** Unlike web testing where you do `Go To    https://google.com`, here we launch a desktop app directly. The `binary_location` setting replaces the URL concept.

---

## Step 6: Wait for the App to Load

```robot
    Sleep    10s    reason=Waiting for APP to open
```

The app takes a few seconds to initialize. This is a simple hard wait.

---

## Step 7: Switch to the Main Window

```robot
    ${window_handles}=    Get Window Handles
    Switch Window          locator=${window_handles}[0]
```

Electron apps can have multiple windows (splash screen, main window, etc.). This grabs all window handles and switches to the first one — the main window.

```mermaid
flowchart LR
    A["App opens"] --> B["May have multiple windows:<br/>- Splash screen<br/>- Main window<br/>- DevTools"]
    B --> C["Get Window Handles<br/>returns a list"]
    C --> D["Switch to [0]<br/>(first = main window)"]
```

---

## Step 8: Handle EULA (First-Run Only)

```robot
    ${status}=    Run Keyword And Return Status
    ...    Element Should Be Visible
    ...    xpath:${CCIDE_Locators}[solution_create][end_user_license]
    IF    ${status}==True
        Scroll and Accept EULA
    END
```

On first launch after install, Crestron Construct shows a license agreement. The script:
1. Checks if the EULA dialog is visible
2. If yes → scrolls to the bottom and clicks "Accept"
3. If no → skips (app was already accepted before)

---

## Step 9: Wait for the Home Screen

```robot
    Wait Until Page Contains Element    id=OpenExistingSolution    timeout=100
```

This waits until the home screen fully loads — specifically until the "Open Existing Solution" button appears. `timeout=100` means wait up to 100 seconds.

---

## Step 10: Dismiss Any Error Popups

```robot
    General Multiple Error Toast Message
```

Sometimes the app shows error toasts on startup (network errors, license warnings, etc.). This keyword finds and closes all of them so they don't interfere with the test.

---

## The Complete Launch Flow

```mermaid
sequenceDiagram
    participant T as Test File
    participant H as Helpers.robot
    participant SL as SeleniumLibrary
    participant CD as ChromeDriver
    participant CC as Crestron Construct

    T->>H: Launch CCIDE Application
    H->>H: Check OS → Windows
    H->>SL: Create ChromeOptions<br/>port=7070, no-sandbox, disable-gpu
    H->>SL: Set binary_location =<br/>Crestron Construct.exe
    SL->>CD: Create WebDriver
    CD->>CC: Launch app with debug port
    Note over CC: App starts loading...
    H->>H: Sleep 10s
    H->>SL: Get Window Handles
    SL-->>H: [window_0, ...]
    H->>SL: Switch to window_0
    H->>H: Check for EULA?
    alt EULA visible
        H->>SL: Scroll & click Accept
    end
    H->>SL: Wait for "Open Existing Solution"
    SL-->>H: Element found ✅
    H->>H: Dismiss error toasts
    Note over T: App is ready!
```

---

## Quick Reference — Key Files Involved

| File | Role in launch |
|------|---------------|
| `Resources/Helper/Helpers.robot` | Contains `Launch CCIDE Application` keyword |
| `Data/path.yaml` | Stores the app path (`${CCIDE}[paths][application_path]`) |
| `Data/xpath.yaml` | Has locators for EULA dialog and home screen buttons |
| `Driver/chromedriver.exe` | The bridge between Selenium and the Electron app |

---

## Common Questions

### Q: Where does ChromeDriver need to be?
The code does **NOT** explicitly set a chromedriver path. When `Create WebDriver    Chrome` runs, Selenium looks for `chromedriver.exe` in your system **PATH** — that's the list of folders Windows searches when you type a command.

You had to put it in `C:\Program Files\Python313\Scripts\chromedriver.exe` because that folder is already in your PATH (Python adds it during install). Any folder in PATH would work.

The `chrome_driver_path` in `path.yaml` (`C:\OMNI_SIMPLE\CCIDE_SIMPL\Driver\chromedriver.exe`) is **not actually used** by the launch code — it's a leftover/reference from an older setup. The `Driver/` folder in the project is also currently empty.

### Q: What's the difference between path.yaml and xpath.yaml?

| File | What it stores | Example |
|------|---------------|---------|
| `path.yaml` | **Where things are** on the filesystem — app paths, driver paths, port numbers | `application_path: \AppData\Local\Programs\Crestron Construct\Crestron Construct.exe` |
| `xpath.yaml` | **Where things are** inside the app's UI — button locations, menu selectors, panel IDs | `create_new_solution: //*[@id='CreateNewSolution']` |

Think of it this way:
- `path.yaml` = addresses of **files on your computer** (small file, ~10 lines)
- `xpath.yaml` = addresses of **buttons/menus in the app** (huge file, 500+ lines)

### Q: What is the `Driver/` folder for?
The `Driver/` folder is currently **empty** (just has SVN metadata). It was originally meant to hold `chromedriver.exe` so the project was self-contained. But in practice:
- On Windows, chromedriver is placed somewhere in the system PATH (like Python's Scripts folder)
- On Mac, it's at the path hardcoded in `path.yaml`
- The `Driver/` folder is essentially unused right now

### Q: Why not just use `Open Browser` like normal Selenium?
Because Crestron Construct is not a website. It's a desktop app. `Open Browser` goes to a URL. Instead, we use `Create WebDriver` with `binary_location` pointing to the `.exe`.

### Q: What if port 7070 is already in use?
The test will fail with a connection error. This happens when a previous test crashed and left Crestron Construct running. Fix: kill all `Crestron Construct` processes in Task Manager.

### Q: Why Sleep 10s? Isn't that wasteful?
Yes — it's not ideal. A better approach would be `Wait Until Keyword Succeeds` with a condition. But the current code uses Sleep for simplicity. It works because 10 seconds is usually enough for the app to start.

### Q: Where is ChromeDriver?
In the `Driver/` folder at the project root. The version must be compatible with the Chromium version inside Crestron Construct.

---

> **Next:** We'll look at how a Solution gets created after launch, or continue with the learning plan.  
> Say "next" when ready!

---

*Last updated: 2026-06-10*

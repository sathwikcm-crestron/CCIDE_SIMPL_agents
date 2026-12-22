# 06 – Run history and test status (M5 and M3)

All results live in `/Users/admin/Jenkins_M5_Work/test/results/<N>` on M5 (and Jenkins → M5_Robot_Trigger #N → Build Artifacts).
Dashboard has runs uploaded since #11. Older analysis: `../M5_Jenkins_Copilot_Handoff.md` (Oct), `../TestingResult/`.

## 1. Runs

| Run | Date | Code | Build (apphost / UI / prog) | Tests | Pass / Fail | Time | Notes |
|---|---|---|---|---|---|---|---|
| M5_Robot_Trigger #6 | 28 Oct | old local copy | 2.2000.0003 | 131 of 149 run | 95 / 36 | – | Jenkins disconnect, 18 not run; crash flag ON |
| #7 | 17 Nov | old local | RC | 4 (app menu) | 1 / 3 | 16 min | Root-owned AppStorage (fixed) |
| #8 | 17–18 Nov | old local | 2.2100.5 / 1.5100.0006 / 1.1900.0021 | 149 | 93 / 56 | 18 h | 0 crashes; analysis `#8 vs #6` below. Slim reports: `~/Desktop/M5_Run8_Regression_17Nov_Reports.zip` |
| #9 | 19–20 Nov | old local | 2.2100.5 | 149 | 89 / 60 | | |
| #10 | 25 Nov | r94694 + our Mac changes (`CCIDE_SIMPL_latest`) | 2.2100.5 | 4 | 3 / 1 | | 5698 "Project already exists" (leftover folder) |
| #11 | 25 Nov | + random solution folder | 2.2100.5 | 4 | 4 / 0 | | First automatic dashboard upload |
| #12 | 25 Nov | random folder removed, Solutions cleared by job | 2.2100.5 | 4 | 4 / 0 | | "Cleared 777 old solution items" |
| **#13** | 25–27 Nov | r94694 + Mac changes | **2.2100.8 / 1.5100.0014 / 1.1900.0031** | 161 | **106 / 55** | 35.0 h | 0 crashes |
| #14 | 27 Nov | r94752 merged (no path.yaml, no repo chromedriver, RPA removed) | 2.2100.8 | 9 (`application_menuORgui_extenders`) | 6 / 1, stopped after 7 | | chromedriver from `/usr/local/bin` OK; 4611 failed |
| **#15** | 27–29 Nov | **r94754** (includes arowth r94750–r94753 mac_compat) | 2.2100.8 | 161 | **98 / 63** | 38.5 h | 19 new fails → mac_compat (fixed r94769/r94770) |
| M3 manual | 25–26 Nov | `~/Omni_Execution` SVN code (no crash flag) | same Continuous | 162 | 104 / 58 | 29.8 h | 10 crash-type failures |

Setup jobs: M5_Clone #28 (17 Nov), #29 (19 Nov), #30 (failed: agent disconnect), #31 (cancelled: slow download), #32–#34 (no download), #35 (25 Nov, 2.2100.8), #36 (aborted: slow re-download).

Next: full run on r94770 (mac_compat fixed) – expected to recover most of the 19.

## 2. Comparisons

### #8 vs #6 (17 Nov)
- Pass→Pass 84, Fail→Fail 33, Fail→Pass 3, Pass→Fail 11, NotRun→Pass 6, NotRun→Fail 12.
- 23 new failures explained in `05_Problems_and_Fixes.md` §C (UI changes in new build, HZ2 compile product bug LGCMCVT018, 15LA6R IR tree, leftovers, timing).

### M5 #13 vs M3 manual (25 Nov, same build)
- Fail on both: 44. M5-only: 11 (4611/4613 `Type Text`; stale/timing). M3-only: 14 (10 crashes: 6× "did not reach startup page", 3× page crash, 1× invalid session).
- M5 ~27 % slower per test (median, 92 tests passed on both) – crash flag or hardware, unproven.
- Comparison dashboard: `~/Desktop/M5_vs_M3_Continuous_25Nov/M5_vs_M3_dashboard.html` (Compare page, Run1=M3, Run2=M5).

### #15 vs #13 (same build)
- Fail both: 44 (table §3). New fail: 19 (table §4). Fixed: 11 (3982, 3276, 3285, 4852, 5836, 4613, 4569, 2202, 3984, 4397, 6528).

## 3. Long-standing failures (failed in both #13 and #15)

| # | Test (folder/file) | Type | M3 25 Nov | Error (short) |
|---|---|---|---|---|
| 1 | Application_Operations/CloseDetail_CONSIM_4851 | Element not found / not visible | FAIL | Element '//ul[contains(@class,'k-context-menu')]' still visible after 10 seconds. |
| 2 | Application_Operations/CommentOutSymbol_CONSIM_3282 | Click intercepted | FAIL | Keyword 'Toggle Comment Via Project Tree' failed after retrying 3 times. The last error was: ElementClickInter |
| 3 | Application_Operations/CutPaste_JoinBehavior_CONSIM_5835 | Other | FAIL | Blank signal row must not expose a valid paste action |
| 4 | Application_Operations/CutPaste_MultiJoinRules_CONSIM_5837 | Click intercepted | FAIL | ElementClickInterceptedException: Message: element click intercepted: Element <button class="telerik-blazor k- |
| 5 | Application_Operations/InsertSlashtoSIgnal_CONSIM_3530 | Other | FAIL | some thing is wrong xpath://div[contains(@id,'console-output-id') and contains(.,'{project_name}.lpz')] is not |
| 6 | Application_Operations/MakeSymbolComplete_CONSIM_3275 | Element not found / not visible | FAIL | Element '//div[contains(@id,'Crestron One')]//div//span[contains(@title,'Incomplete')]' still visible after 10 |
| 7 | Application_Operations/PasteSpecialExpansionOfSymbols_CONSIM_5287 | Stale element (timing) | FAIL | StaleElementReferenceException: Message: stale element reference: element is not attached to the page document |
| 8 | Application_Operations/PasteSpecialForSignalsAndParameters_CONSIM_5288 | Value / colour mismatch | FAIL | Keyword 'Cannot Route Notification Count Should Be' failed after retrying for 10 seconds. The last error was:  |
| 9 | Application_Operations/PasteSpecialSymbols_CONSIM_5285 | Stale element (timing) | FAIL | StaleElementReferenceException: Message: stale element reference: element is not attached to the page document |
| 10 | Common_Application_Behavior/RightClickMenuDisabledItems_1_CONSIM_4389 | Element not found / not visible | FAIL | Element 'xpath://div[text()= 'Copy']//ancestor::li[contains(@class, 'k-disabled')]' not visible after 10 secon |
| 11 | Compile/SPlusModuleCompileBuildCancel_CONSIM_6549 | Element not found / not visible | FAIL | Element '//ul[contains(@class,'k-context-menu')]' not visible after 10 seconds. |
| 12 | Compile/SPlusModuleCompileDumpCompare_CONSIM_6550 | Element not found / not visible | FAIL | Element '//ul[contains(@class,'k-context-menu')]' not visible after 10 seconds. |
| 13 | Duplicate_Device_Programming/DuplicateDeviceProgramming_2_CONSIM_6535 | Session / app | PASS | ElementNotInteractableException: Message: element not interactable (Session info: chrome=110.0.5481.192) Stack |
| 14 | Duplicate_Device_Programming/DuplicateDeviceProgramming_3_CONSIM_6536 | Click intercepted | FAIL | ElementClickInterceptedException: Message: element click intercepted: Element <button data-contractgouping="co |
| 15 | Duplicate_Device_Programming/DuplicateDeviceProgramming_4_CONSIM_6537 | Element not found / not visible | PASS | Element '//ul[contains(@class,'k-context-menu')]' not visible after 10 seconds. |
| 16 | Duplicate_Device_Programming/DuplicateDeviceProgramming_6_CONSIM_6539 | Element not found / not visible | FAIL | Element '//ul[contains(@class,'k-context-menu')]' not visible after 10 seconds. |
| 17 | GUI_Extenders/SupportOfExternalCHDFiles_CONSIM_4611 | Element not found / not visible | PASS | Element '//div[contains(@id,'p2')]' not visible after 10 seconds. |
| 18 | GUI_Extenders/UIProjectLinkingToUserInterfaceHardware_Part_2_CONSIM_4609 | Click intercepted | PASS | ElementClickInterceptedException: Message: element click intercepted: Element <button data-contractgouping="co |
| 19 | Hardware/ATCAudioNetPart1_CONSIM_5277 | Element not found / not visible | FAIL | Element '//*[contains(@id,'Comment Out')]' not visible after 10 seconds. |
| 20 | Hardware/ATCAudioNet_CONSIM_5276 | Stale element (timing) | FAIL | StaleElementReferenceException: Message: stale element reference: element is not attached to the page document |
| 21 | Hardware/AddDMAndConfigureDMCIAndNAX_CONSIM_5274 | Session / app | FAIL | ElementNotInteractableException: Message: element not interactable (Session info: chrome=110.0.5481.192) Stack |
| 22 | Hardware/AddDMAndConfigureDMEndpoints_CONSIM_5271 | Click intercepted | FAIL | ElementClickInterceptedException: Message: element click intercepted: Element <div style="width:100%; user-sel |
| 23 | Hardware/AddDMAndConfigureDMNetBladesAndCPU3_CONSIM_5272 | Session / app | FAIL | ElementNotInteractableException: Message: element not interactable (Session info: chrome=110.0.5481.192) Stack |
| 24 | Hardware/AddDMAndConfigureHDBT_CONSIM_5273 | Stale element (timing) | FAIL | StaleElementReferenceException: Message: stale element reference: element is not attached to the page document |
| 25 | Hardware/AddDMAndConfigureNVXXioEndpoints_CONSIM_5275 | Element not found / not visible | FAIL | Element '//*[contains(@id,'Comment Out')]' not visible after 10 seconds. |
| 26 | Hardware/AddDMAndConfigureStandalone_CONSIM_5270 | Element not found / not visible | FAIL | Element '//*[@id='Copy']' not visible after 10 seconds. |
| 27 | Hardware/AddDeviceExtenders_CONSIM_4853 | Element not found / not visible | PASS | Element 'xpath://div[contains(@class,'project-workspace-item') and contains(@id,'Ethernet Offline Manager.')]' |
| 28 | Hardware/AddDevice_CONSIM_5679 | Element not found / not visible | FAIL | Element '//div[contains(@id,'Crestron One')]//div//span[contains(@title,'Incomplete')]' still visible after 10 |
| 29 | Hardware/AddDevice_CONSIM_5680 | Element not found / not visible | FAIL | Element '//div[contains(@id,'Crestron One')]//div//span[contains(@title,'Incomplete')]' still visible after 10 |
| 30 | Hardware/MultipleCategoryAndManufacturerOfIR_CONSIM_4620 | Value / colour mismatch | FAIL | 0 != 9 |
| 31 | Panes/AddMultipleDevicesDialogBehavior_CONSIM_6517 | Value / colour mismatch | FAIL | Expected 3 'TSW-1070' devices but found 23: ['IP-ID-03: TSW-1070', 'IP-ID-04: TSW-1070', 'IP-ID-05: TSW-1070', |
| 32 | Panes/AddMultipleDevicesFromAddDeviceDialog_CONSIM_6515 | Value / colour mismatch | FAIL | Expected 5 'Fusion Room' devices but found 1: ['IP-ID-03: Fusion Room']: 1 != 5 |
| 33 | Panes/AddMultipleDevicesFromLibrary_CONSIM_6514 | Value / colour mismatch | FAIL | Expected 5 'TSW-1070' devices but found 25: ['IP-ID-03: TSW-1070', 'IP-ID-04: TSW-1070', 'IP-ID-05: TSW-1070', |
| 34 | Panes/AddMultipleDevicesPersistence_CONSIM_6516 | Value / colour mismatch | FAIL | Expected 5 'TSW-1070' devices but found 25: ['IP-ID-03: TSW-1070', 'IP-ID-04: TSW-1070', 'IP-ID-05: TSW-1070', |
| 35 | Panes/DeleteBulkAddedDevices_CONSIM_6518 | Value / colour mismatch | FAIL | Expected 5 'TSW-1070' devices but found 25: ['IP-ID-03: TSW-1070', 'IP-ID-04: TSW-1070', 'IP-ID-05: TSW-1070', |
| 36 | Panes/SupportSignalRoutingPanePart2_CONSIM_4855 | Element not found / not visible | FAIL | Element '//ul[contains(@class,'k-context-menu')]' not visible after 10 seconds. |
| 37 | Panes/SupportSignalRoutingPanePart3_CONSIM_4856 | Element not found / not visible | FAIL | Element 'id=signal-routing-search-grid' not visible after 10 seconds. |
| 38 | Panes/VariousSlotsInHarware_2_CONSIM_4380 | Element not found / not visible | FAIL | Element with locator 'id=configurationTypeId' not found. |
| 39 | Programming/GlobalRename_CONSIM_3294 | Value / colour mismatch | FAIL | TSW-1070/O1L2/Digital shows 'DEV_DIG', expected 'DEV_DIG_R'.: DEV_DIG != DEV_DIG_R |
| 40 | SIMPL_Non_Functional_Requirments/100RandomDevices_CONSIM_5281 | Other | FAIL | some thing is wrong xpath://div[contains(@id,'console-output-id') and contains(.,'{project_name}.lpz')] is not |
| 41 | SIMPL_Non_Functional_Requirments/40Devices50Logics10Modules_CONSIM_5284 | Stale element (timing) | FAIL | StaleElementReferenceException: Message: stale element reference: element is not attached to the page document |
| 42 | SaveAs/SaveAsWithUILinks_CONSIM_6532 | Click intercepted | FAIL | ElementClickInterceptedException: Message: element click intercepted: Element <button class="bt...ontractJoin" |
| 43 | Simple_Windows_Import/ImportTC_5_CONSIM_6529 | Click intercepted | FAIL | Keyword 'Toggle Comment Via Project Tree' failed after retrying 3 times. The last error was: ElementClickInter |
| 44 | Simple_Windows_Import/ImportTC_6_CONSIM_6530 | Compile / build | FAIL | Customer project import problems: ['busteniR1: Build did not generate an .lpz file (finished with errors (last |

Types: {'Element not found / not visible': 17, 'Click intercepted': 7, 'Other': 3, 'Stale element (timing)': 5, 'Value / colour mismatch': 8, 'Session / app': 3, 'Compile / build': 1}

Patterns in these 44:
- `//ul[contains(@class,'k-context-menu')]` not visible (4851, 6549, 6550, 6537, 6539, 4855) – right-click menu timing/behaviour on Mac (mac_compat closes/waits for menus – recheck after r94770).
- "Comment Out" / "Uncomment Device" menu text (5275, 5277, 6529, 3282) – UI change.
- `Incomplete` marker still visible (3275, 5679, 5680) – device not completed in new build.
- Add Multiple Devices counts (6514–6518) – leftovers or product behaviour; check.
- `{project_name}` placeholder never filled (3530, 5281) – locator bug in xpath.yaml.
- `id=configurationTypeId` (4380) – Properties Type is now plain text.
- 6530 – a customer project build did not produce `.lpz` (product).

## 4. New failures in #15 (passed in #13) – mac_compat

| # | Test | Error | Category |
|---|---|---|---|
| 1 | 3977 Copy Signal From Input To Output | Stale element | A – proven (off=pass, on=fail) |
| 2 | 2281 Drag and Drop Logic | Stale element | A – proven |
| 3 | 5839 Multi Device Multi Select Cut Paste | Stale element | A |
| 4 | 6533 Duplicate Device Programming 1 | Stale element | A |
| 5 | 4385 BACNet And SNMP Property Grid | Stale element | A |
| 6 | 3289 Search and Replace | Stale element | A |
| 7 | 3297 Drag And Drop Module | Stale element | A |
| 8 | 3292 Drag And Drop Folders | Stale element | A |
| 9 | 5834 Subfolder Rename | Stale element | A |
| 10 | 5283 100 Random Modules | Stale element | A |
| 11 | 2278 Folder validation | Stale element (also failed on M3) | A |
| 12 | 4315 Copy Paste Signals And Parameters | Locator 'None' | B |
| 13 | 2200 Invalid signals on Logic Symbols | Not interactable | B |
| 14 | 5828 Inline Error Validation Dialogs | Inline error not shown | **proven** (field not cleared) |
| 15 | 5829 Inline Error Validation Numeric | Dialog not opened | **proven** (speed-key box cleared) |
| 16 | 2195 Solution Project tree validation | "Solution Name is required" not shown | B |
| 17 | 3280 Set Watch On All Signals | Click intercepted (context menu) | C |
| 18 | 4607 SIMPL Plus Modules | Subsystem not visible | C |
| 19 | 6526 Import TC 2 | Text colour mismatch | C |

A = stale element (same pattern), B = clear/typing steps, C = check separately.
Package sent to arowth: `~/Desktop/M5_Run15_NewFailures.zip` (filtered log/report/output + last 5 screenshots per test + on/off proof logs + README).
A/B evidence logs: Copilot session folder `files/mac_compat_evidence/`.

## 5. Test notes
- 5828 / 5829 (written by the user): pass without mac_compat; failed only because of A14.
- 4611 / 4613: Mac branch uses `SeleniumLibrary.Input Text` (r94754). 4613 passes; 4611 second import still failing in #15 (likely mac_compat).
- `CONSIM_3984` solution name is used by 2 tests – may clash within one run.
- Import tests (65xx) need `~/Documents/Crestron/Crestron Construct/Solutions` clean of earlier imports (`…_archive-N`).

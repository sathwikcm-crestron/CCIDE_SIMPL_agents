# CONSIM_853 – shared live facts (build 2.7552.39)

## Application Overview

**Walked live 4 Dec 2026 on Construct 2.7552.39 (apphost 2.7552.0039, Programming Plugin 1.7552.0039, UI editor 1.5001.0045, Intel/Rosetta). Launch flag `--js-flags=--single-threaded`. Solutions AGT_853_11 (scratch, then a fresh copy), AGT_853_01, AGT_853_02 and AGT_853_12, all CP4N. SIMPL SDK 500.009.000.** Plans 01/02/11/12 refer to these facts as **N-x**. They **replace S-A, S-1, S-3, S-4, S-5 and S-P** of the old batch (build 2.7076.59). Old facts S-2, S-6, S-7, S-9 and S-12 were **not** re-checked.

## N-0 App start / new solution
| Item | Result | Locator |
|---|---|---|
| EULA on first start | "End User License Agreement" window. `#eula-accept-button` has class `eula-accept-disabled` until `#eula-accept-text` (PRE) is scrolled to the end | existing `Scroll and Accept EULA` (ApplicationLaunchSelenium) |
| Panes after the first new solution | **Devices and Programming panes were missing** from the layout. Only Solution Explorer, Layer Manager, Properties and Block Manager were shown. View › Devices did nothing. **View › Restore Default Layout** brought back the tab group Layer Manager / Devices / Programming. This did not happen with later solutions | `menu.view` › Restore Default Layout (text) |
| Name already used | Alert "Solution already exists … overwrite it? OK CANCEL" (`.k-alert`) | existing `solution_already_exists_pop_up` |
| New SIMPL form | `#solution-name`, `#project-name`, `#simpl-sdk-version-list` (500.009.000), `#control-system-list` (type CP4N → `li[role=option]`), `#program-id-list` (free text accepted), `button.create-button` | existing `Custom Create SIMPLE Solution` |
| Hardware tree after create | Collapsed: only `Hardware: CP4N` and `Programming` are rendered. A device added by double-click does **not** expand Slot-04/05 | `Expand Hardware Tree` (AddMultipleDevices.robot) works (`#solution-explorer-pane li[aria-expanded=false]`) |

## N-1 Device Library – Third-Party (Part 1)
- Source radios: `//input[contains(@value,'ThirdParty')]` / `…'Crestron'` (existing `devices.third_library` / `devices.crestron`). Third-Party shows Cloud (disabled) / SDK / User / Local, Group By Type / Manufacturer, and **Control Method multiselect chips `Ir`, `Relay`, `Io`** (`#Devices .k-chip[aria-label='Relay']`; remove with `.k-chip-remove-action`). **The chip choice stays set** when you switch source and when you create a new solution in the same session.
- Tree = Type › Manufacturer › Control Method › device. Leaf: `div.template-cell > img.device-icon[src='./icons/hardware_port.svg'] + span[id='DeviceSpec: <n>'][draggable=True]`. The `<n>` is a **dynamic index** and must not be used. Folders stay collapsed after filtering. Use existing `Get Library Device XPath  <name>  ThirdParty` (search box + `Expand Device Library Tree` + `devices.device_spec_by_name_xpath_literal`). This was verified live. `devices.device_spec_by_name` also works.
- **The library tree re-renders and collapses** after tree changes (undo, adds). Before each drag, filter and expand again (Get Library Device XPath already does this).

| Excel device | In build? | Exact library name (Type › Mfr › Method) | Icon |
|---|---|---|---|
| Fireplace (1 Maintained Relay) | **YES** | `Fireplace (1 Maintained Relay)` (Fireplace › (Generic) › Relay). Also `Fireplace (2 Maintained Relays)`, `Fireplace (2 Pulsed Relays)` | hardware_port.svg |
| Garage Door (1 Momentary Relay) | **NO** (0 hits for "Garage") | stand-in: `Generic relay-controlled device (One LOW-Voltage Relay)` (Generic › (Generic) › Relay) | hardware_port.svg |
| Motorized Screen (2 Relays) | **NO** (by name) | stand-in: `Relay-Controlled Screen (2 LOW-voltage relays (up, down))` (Screen › (Generic) › Relay) or `Fireplace (2 Maintained Relays)` | hardware_port.svg |
| Door Sensor (digital IO) | **NO** (0 hits for "Door") | stand-in: `Generic digital input (Digital Input Control)` (Generic › (Generic) › Io) | hardware_port.svg |
| Motion Detector | **YES** (4 variants) | `Motion Detector (Dry Contact (Closes on motion))`, `… (Opens on motion))`, `Motion Detector (Normally Closed Contact Closure)`, `… (Normally Open Contact Closure)` (Motion Detector › (Generic) › Io) | hardware_port.svg |
| Temperature Sensor (analog IO) | **NO** (0 hits for "Temperature") | nearest: `Generic analog input (Analog Input Control)` or `Photocell (Analog Voltage)`. **Neither can be added to CP4N** (see N-4) | hardware_port.svg |

- Relay/Io type folders (13): AC Power Controller, Blinds, Drapes, Fireplace, Generic, Lift, Logic, Motion Detector, Occupancy Sensor, Photocell, Screen, Shades, Single-room lighting.
- **Crestron source:** none of the stand-ins are listed (0 rows each). Toggling Crestron/Third-Party 3× was stable (40 grid rows / 13 type folders every time).
- **Icon:** every Relay/IO device uses `./icons/hardware_port.svg` (library **and** tree). This is **not** `default_device.svg`, which is used by CEN-IO-RY-104 / Crestron devices.

## N-2 "Enter Default Logic Signal Prefix" dialog
| Item | Result | Locator (XPath) |
|---|---|---|
| When | Every Relay/Io device: on library **double-click** and on a **valid drop**. Not shown for rejected drops or for a no-slot toast. CEN-IO-RY-104 shows no dialog | – |
| Dialog | `div.k-window.k-dialog.prompt-dlg[role=dialog]`. Title has a warning icon + text " Enter Default Logic Signal Prefix". Text: "Please enter a prefix for signals created during programming of the default logic" | `io_relay.default_prefix_dialog` / `_title` – **correct** |
| Input | `#prompt-dlg-input`. The default is the module name: Fireplace / generic 1-relay → `Generic Relay Control (x1) (cm)`, 2-relay screen → `Generic Relay Control (x2) (cm)`, Motion Detector → `Motion Detector v1.1.1 (cm)`, digital input → `dig_input_x1_v1.1 (cm)` | `io_relay.default_prefix_dialog_input` – correct |
| OK / CANCEL | `button.prompt-dlg-primary-button` / `…secondary-button` with `div[data-rideid=ok|cancel]` | `io_relay.default_prefix_dialog_ok` / `_cancel` – correct |
| Empty text | Inline `label.label-error` "Text cannot be empty". Input wrapper gets `textbox-error`. OK gets `disabled`, `aria-disabled=true` and `k-disabled` | `io_relay.default_prefix_dialog_error`, `_ok_disabled` – correct |
| 'Lounge FP' | Accepted, no error. Signals become `Lounge_FP_A3`, `Lounge_FP_A4` (space → `_`) | – |
| 'Lounge#FP' | **Accepted**, no error. Signal `Lounge#FP_A1` | – |
| **CANCEL** | **The device and module are still added** (`S-1 …` module, port occupied). Only the default-logic signals are skipped | – |

## N-3 Where devices land (CP4N)
| Item | Result |
|---|---|
| Slots | Slot-01 Cresnet, Slot-02 Ethernet, Slot-03 COM Ports, **Slot-04 I/O Ports (8)**, **Slot-05 Relays (8)**, Slot-06 IR, Slot-07 System Monitor, 08 SNMP, 09 BACnet, 10 USB-HID, 15 XiO |
| **Empty port id** | **`Port-0N: `** (trailing space) under Slot-04, Slot-05 **and** CEN-IO-RY-104. **No longer `Port-0N: Relay` / `Port-0N: DIO-Port`**. The ids repeat in every slot/card, so always scope to the parent (`//div[@id='Slot-05: Relays']/ancestor::li[1]//div[@id='Port-04: ']`) |
| Occupied port id | `Port-0N: (Generic) <library name>`, e.g. `Port-01: (Generic) Fireplace (1 Maintained Relay)`. Inner div `data-rideid='(Generic) Fireplace (1 Maintained Relay)'`. Text starts with `*!* ` + `span[title='Incomplete']`. Icon `hardware_port.svg` |
| 2-relay device | `Port-04: (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))` + next port **`Port-05: BLOCKED`** (img `./icons/blocked.svg`). A double-click skips a single free gap (Port-02 free, Port-03 used → Port-04+05) |
| Double-click target | **The selected tree node decides.** With the CEN-IO-RY-104 row selected (it is selected right after it is added), Fireplace went to the **card** Port-01. With `Hardware: CP4N` or `Slot-05: Relays` selected → first free CP4N relay. With a CP4N relay device selected → next CP4N port. When CP4N is full it moves on to the card |
| Drop on Relays slot node | Goes to the first free relay port |
| CEN-IO-RY-104 | Crestron source → `IP-ID-A5: CEN-IO-RY-104` under Slot-02 (auto-expanded) with `Port-01..04: `. Icon default_device.svg. Locator `io_relay.card_row_by_name` works |
| IO devices | Motion Detector / digital input → `Slot-04` `Port-01: (Generic) Motion Detector (Dry Contact (Closes on motion))`, next one Port-02 |

## N-4 Analog IO on CP4N
`Generic analog input (Analog Input Control)` and `Photocell (Analog Voltage)`: a double-click shows **no prefix dialog**, only the toast **"Unable to add device: AI-Port. Program has no available locations of type: Fixed"**. The drag border is `cant-drop` on the I/O Ports slot, on its ports and on every other target. So the **CP4N I/O Ports do not take analog-input devices**, and Excel "Temperature Sensor → Versiport" cannot happen on CP4N.

## N-5 Programming node
| Item | Result | Locator |
|---|---|---|
| Module row | `S-<n> : <module>`, e.g. `S-1 : Generic Relay Control (x1) (cm)`, `S-1 : Generic Relay Control (x2) (cm)`, `S-2 : Motion Detector v1.1.1 (cm)`, `S-2 : dig_input_x1_v1.1 (cm)`. Icon `crestron_simpl_module.svg` | `//div[contains(@class,'project-workspace-item') and @id='S-1 : Generic Relay Control (x1) (cm)']` |
| Incomplete sign | `*!* ` + `span[title='Incomplete']` on the module and the device row. Relay and Motion modules are incomplete; dig_input is complete. Programming node: `[ ! ]` `span[title='Has Incomplete Descendants']` | `//div[@id='{row_id}']//span[@title='Incomplete']` |
| Count | `io_relay.programming_children` is correct, but the **Programming node must be expanded** first (children are not rendered). Note: `//div[@id='Programming']` matches **2** elements (tree row + the Programming toolwindow pane), so to click it use `//div[@id='Programming' and contains(@class,'project-workspace-item')]` | – |
| Device ↔ module | Double-clicking the device row opens the **module** symbol (`S-n : …`). Relay module joins: Relay_Momentary, Relay_State, Relay_Close, Relay_Open, Relay_Toggle (x2: Relay_1_/Relay_2_ … + Interlock). The default logic only fills **Relay_State** = `<prefix>_A<n>`. Motion: `{{dig_input_1}}` = `<prefix>_i<n>`. dig_input: `dig_input_1` = `_i<n>`, `{{pu-disable}}` = `_pu-disable<k>` |
| Delete device | The module is removed too (count −1) | – |

## N-6 Slot symbols (double-click `…/div[@data-ridetype='Simpl.Base.ProjectItem']` of the slot row)
- **Relays** (`aria-label='Slot-05 : Relays'`, title-panel `Relays`): inputs **A1..A8** (`data-rideid='signal_A{n}'`, id `join_div_<sym>_I1L{n}`), outputs A1_F..A8_F. The module signal **does appear on the join**, e.g. A1 = `Generic_Relay_Control_(x1)_(cm)_A1`. `io_relay.symbol_title/symbol_join/symbol_programmed_joins` are correct.
- **BUG candidate B-A (join ≠ port):** the `_A<n>` index follows the **order the relay devices were added**, not the port. AGT_853_01: the device on Port-03 (added first) drives **A1**, Port-01 → A2, Port-04/05 → A3/A4. AGT_853_11 (old): after one CANCEL, the Port-02 device drove A1. It is correct only when devices are added to ports in order 1,2,3…
- **I/O Ports** (`Slot-04 : I/O Ports`): inputs o1..o8, pu-disable1..8, MinChange1..8 (analog). Outputs **i1..i8** (ids `join_div_<sym>_O1L61..68`). Signals appear: i1 = `Motion_Detector_v1.1.1_(cm)_i1`, i2 = `dig_input_x1_v1.1_(cm)_i2` (class `route-status-error-cell`), pu-disable1 = `dig_input…_pu-disable1` (this device is on Port-02 → same index pattern as B-A). There are no di/an joins. **The joins are virtualised**: scroll the symbol (`div[id^='DefaultSymbol']`.scrollTop) to render i1..i8.
- CEN-IO-RY-104 symbol `Slot-02.IP-ID-A5 : CEN-IO-RY-104`: A1..A4 hold the card devices' signals.
- Symbols stack. Close them with the existing `tool_bar.tool_bar_close_all_symbol_button`.

## N-7 Drag border (simulated drag, draghover.js events)
The functions copied from `Resources/Utils/draghover.js` were injected and called (DragHoverStart → wait 0.7 s → read `@class` → DragHoverMoveTo/Drop/Cancel). **This works.** The class is set asynchronously on the target's inner `div[@data-ridetype='Simpl.Base.ProjectItem']` and removed on dragleave/dragend. A simulated **drop on a valid target adds the device and opens the prefix dialog**. A drop on an invalid target adds nothing, with no message.

| Dragged | Empty relay port | Relays slot | Occupied relay / BLOCKED / 2-relay row | I/O port / I/O slot | Root `//div[@data-rideid='<proj> SIMPL Program']` | Processor | Ethernet | COM | IR slot |
|---|---|---|---|---|---|---|---|---|---|
| Fireplace (1 Maintained Relay) | can-drop | can-drop | cant-drop | cant-drop | **no class** (stays `summary-container`) | cant-drop | cant-drop | cant-drop | cant-drop |
| 2-relay screen / Fireplace (2…) | can-drop | can-drop | – | cant-drop | – | cant-drop | cant-drop | cant-drop | – |
| Motion Detector / digital input | cant-drop | cant-drop | – | **can-drop** | – | cant-drop | cant-drop | cant-drop | – |
| analog input | cant-drop | cant-drop | – | **cant-drop** | – | cant-drop | cant-drop | cant-drop | – |
| Fireplace over a **full** Relays slot | – | can-drop (drop then → toast) | – | – | – | – | – | – | – |

Drop target XPath (`io_relay.row_drop_target`) = `//div[contains(@class,'project-workspace-item') and @id='{row_id}']/div[@data-ridetype='Simpl.Base.ProjectItem']` – correct. The "border on the dragged name" from Excel does not exist: the border is on the target row.

## N-8 No-slot toast
- Relays (CP4N full, with or without CEN-IO-RY-104 full too; 1-relay and 2-relay device): **"Unable to add Relay, no available addresses under Relays"**. It is a closable toast `div.k-notification.k-notification-closable` (role=alert). Close it with `signals.cancel_popup`. Locator `//div[@id='rootAppDiv']//div[contains(@class,'k-notification-closable')]//span[contains(text(),'no available addresses under Relays')]`.
- Analog: "Unable to add device: AI-Port. Program has no available locations of type: Fixed".
- The Excel text "No available IO slots are available for this device" never appears.

## N-9 Undo / Redo
- Toolbar `tool_bar_undo_button` / `tool_bar_redo_button` work, but **only when the Solution Explorer tree has focus**: click a tree row first. With a symbol pane last focused, the buttons belong to that editor (Undo became disabled).
- **One device add = 2 undo steps** (1st = default-logic signals, 2nd = the device + module).
- Meta+Z / Ctrl+Z sent by Playwright did nothing (native menu accelerators). Use the toolbar.

## N-10 Delete
- Select the device row, press **Delete** → dialog "Delete Device" / "Delete Device: Port-08: (Generic) Fireplace (1 Maintained Relay)?" YES / CANCEL. Existing `delete_device_dialog.title_1` (`text()='Delete Device'`) and `//div[@data-rideid='ok' and normalize-space(text())='YES']/ancestor::button[1]` work.
- Right-click menu on a relay device: Add Device (dis), Insert Device Extender (dis), Cut (dis), Copy, Paste (dis), Paste Programming (dis), Duplicate Device Programming (dis), Edit Comment, Search And Replace, Show Detail, Comment Out Device, **Make Complete (dis)**, Delete (`//*[@id='Delete']` = existing `solution_explorer.hardware.right_click.delete_enabled`).
- After delete the port becomes `Port-0N: ` and the module is removed.

## N-11 Compile
- Toolbar Build with the new modules → **"Project '<p>' Build Finished with Errors: There are incomplete symbols in the program. Please make sure all symbols are complete before compiling."** (all inside one `div#console-output-id`; the existing `build_output.console_output_build_with_errors` matches).
- After right-click › **Make Complete** (`//*[@id='Make Complete']`, existing `solution_explorer.programming.make_complete`) on every `S-n` module → "NOTICE (LGCMCVT100) Compile was successful. … SimplModules: 3 … output file location …/<p>.lpz … Build Finished". `io_relay.build_success` is correct. A build also saves the solution.

## N-12 Drafted io_relay assets – wrong on this build
| Item | Wrong | Correct value |
|---|---|---|
| `io_relay.port_row` / `port_drop_target` / `occupied_ports` callers | callers pass `port_type=Relay` / `DIO-Port` | empty ports are `Port-0N: ` → pass `port_type=` (empty). Better: new key `empty_port_row` `//div[@id='{parent}']/ancestor::li[1]//div[contains(@class,'project-workspace-item') and @id='Port-{port}: ']` |
| `io_relay.occupied_ports` | counts `Port-0N: BLOCKED` as occupied | OK for "no empty port". For device counts add `and not(contains(@id,': BLOCKED'))` |
| `io_relay.device_on_port` | `{device}` must include the manufacturer | `{device}` = `(Generic) Fireplace (1 Maintained Relay)` |
| `io_relay.hardware_row_default_icon` | `default_device.svg` | `./icons/hardware_port.svg` (new key `hardware_row_port_icon`). Blocked port: `./icons/blocked.svg` |
| `io_relay.library_io_relay_device` / `library_default_device_icon` | `default_device.svg` → 0 matches | `[preceding-sibling::img[@src='./icons/hardware_port.svg']]` |
| `io_relay.no_slot_toast` text / `${IO_RELAY_NO_SLOT_TEXT}` | "No available IO slots are available for this device" | `Unable to add Relay, no available addresses under Relays` |
| `IORelayDevices.robot` `Get IO Relay Library Device XPath`, `Device Should Be Listed In Library (default_icon=True)`, `Library Device Should Show Default Icon`, `Hardware Device Should Show Default Icon` | look for default_device.svg | use hardware_port.svg (rename "…Default Icon" → "…Hardware Port Icon") |
| `Port Should Be Empty` / `Occupied Port Count Should Be` default `port_type=Relay` | default value wrong | default `port_type=${EMPTY}` |
| `Handle Default Logic Prefix Dialog` | locators OK. Note: CANCEL still adds the device | document it |
| `Undo Via Toolbar` / `Redo Via Toolbar` | no focus step; one click is not a full undo | click a tree row first; click 2× per device add |
| `Compile And Verify Success` | fails for relay/IO modules (incomplete) | run `Make Complete` on every module first (new keyword `Make All Modules Complete`) |
| `draghover.js` | OK – works as written (async class, read in a separate call) | – |
| `Select Device Library Source` / `Ensure Devices Panel Visible` | OK, but the Devices pane can be missing on the first solution | fallback View › Restore Default Layout |

## Added by batch 2 (live 4 Dec 2026, same build; AGT_853_03 … AGT_853_10, CP4N; facts **B2-x**)
| # | Fact | Evidence / locator |
|---|---|---|
| B2-1 | **Refines B-A (bug candidate, join ≠ port):** the default logic writes `<prefix>_A<n>` into the **first empty join** of the target symbol, not the join of the device's port; `n` = that join's index. If the relay symbol has **no empty join**, there is **no prefix dialog** and the module gets no signal. A 2-relay device with only one empty join gets only Relay_1_State | AGT_853_07: A1=`Manual_Sig` typed → Fireplace on Port-01 got `…_A2`; Fireplace on Port-08 got `…_A3`. AGT_853_10: Fireplace on card Port-04 → card **A1**. AGT_853_04: screen on Port-07/08 (A7 orphan) → Relay_1_State=`…_A8`, Relay_2_State empty; screen on Port-02/03 when A1..A8 all held signals → no dialog, no signals |
| B2-2 | **Delete leaves the device's signal on the slot/card join** (orphan, cell class `route-status-error-cell`). So the join of a deleted device is not empty, and the next add on that port gets a different join (B2-1). Compile then warns `WARNING (LGCMCVT102) Signal "<x>" has no driving source.` | AGT_853_03 A3=`Shared__A3` after delete; AGT_853_04 A1/A2/A3/A7; AGT_853_07 compile warning for `…_A3`; AGT_853_10 card A2 |
| B2-3 | **Add Multiple (Shift+double-click):** dialog "Add Multiple Devices" / "Number of devices:" (`#prompt-dlg-input`, default 2). With the CEN-IO-RY-104 row selected the devices fill free card ports, then overflow to the CP4N Relays. All N devices are added first, then **only one** prefix dialog appears for the whole batch. Only the **last** device gets a signal, on the first empty join of the **selected card** – even when that device landed on the CP4N | AGT_853_09: 3× generic relay → card P2..P4, one dialog, card Port-04 device → card A2; 2× Fireplace (card full) → CP4N P1/P2, one dialog, signal `…_A3` on **card** A3, CP4N modules empty |
| B2-3a | Playwright: `locator.dblclick({modifiers:['Shift']})` did **not** open Add Multiple; `keyboard.down('Shift')` + dblclick did. Robot `Double Click Element With Keys Held … SHIFT` (modifier_click.py) still to be confirmed | – |
| B2-4 | Drop on a **BLOCKED** port: border `cant-drop`; the drop shows toast **"Unable to add Relay to Relays, target address is not available."** (closable `k-notification`), nothing added. Corrects N-7 "invalid drop → no message" for this target | AGT_853_03 |
| B2-5 | **2-relay device over a single free port** (next port used, or the last port, or a slot/card with no adjacent pair): border is **`can-drop` (green)**; the drop is refused with the no-slot toast, nothing added (bug candidate vs Excel "red border") | AGT_853_03 Port-03, AGT_853_04 Port-08 and Port-01, Relays slot node; AGT_853_10 card Port-02 |
| B2-6 | **CEN-IO-RY-104:** digital input over card port or card node = `cant-drop`, drop: nothing, no toast. Occupied card port = `cant-drop`. **Full card node** = `cant-drop` for a 1-relay device, but the drop still shows toast **"Unable to add Relay, no available addresses under CEN-IO-RY-104"**. Fireplace dropped on the card node ×3 fills free card ports in order. Card symbol title-panel `@title` = `CEN-IO-RY-104` (A1..A4 + A1_F..A4_F) | AGT_853_10 |
| B2-7 | Toasts stay until closed and **survive File › New Solution**. Close all (`.k-notification-close-action`) before checking for a new toast | AGT_853_06 (leftover toast after the Ethernet drop) |
| B2-8 | Undo details: OK add = 2 steps (Undo 1 clears module Relay_State + slot join; Undo 2 removes device+module). **Cancelled add = 1 step.** Delete = 1 step (restores device, module, signals). Redo 1 restores device+module **without** `*!*`; Redo 2 restores the signals (same names) and `*!*`. A rejected drop creates **no** undo entry (Redo stays enabled). Toolbar Save does not clear the history; undoing past the save adds `*` to the title, redoing back removes it. Undo disabled = button class `k-disabled` | AGT_853_05 / 06 (8 adds: 16 undo + 16 redo clicks) |
| B2-9 | **Never hard-code `S-n`:** numbers of undone adds are not reused (after undoing S-1/S-2 the next adds were S-3..S-10); after deleting a middle device the later modules were renumbered (S-3 → S-2) | AGT_853_06, AGT_853_03 |
| B2-10 | Correction to N-10: right-click on a **selected** relay device showed **Make Complete ⌘I enabled**, plus Set Watch / Clear Watch on all signals on Device and View Help F1. Delete via the menu shows the same "Delete Device" dialog as the key | AGT_853_04 |
| B2-11 | Typing on a join: click `div[data-rideid='signal_A1']` → focus moves to `input#join_inputField_<sym>_I1L1`; type + Enter sets the signal (cell `route-status-error-cell`). A typed signal is **not replaced** by a later device add (B2-1) | AGT_853_07 |
| B2-12 | Build: F12 sent by Playwright did nothing (Build menu: "Build the Solution F12", "Rebuild the Solution Shift+F12", "Build Current Project ⌘B" …). Toolbar `button.uieditor_toolbarbutton_build` (= `tool_bar.tool_bar_build_button`) works. Make Complete on a module also removes `*!*` from its device row. Output has no "0 Errors" line; warnings `LGCMCVT102`, notices `LGCMCVT103`, then "Compile was successful." | AGT_853_07, AGT_853_08 |
| B2-13 | Same prefix ≠ shared signal: two Fireplaces with prefix `Shared_` get `Shared__A3` and `Shared__A4` (prefix + `_A<n>`, so a trailing `_` gives `__`). The default prefix has to be retyped in every dialog | AGT_853_03, 04 |
| B2-14 | Device ↔ tree timing: the device row exists when the prefix dialog shows (Add Multiple: all rows present at dialog time); after OK the row was found in ~0.15 s | AGT_853_09/10 |
| B2-15 | File menu: New Solution… ⌘N, Open… ⌘O, Save ⌘S, Save All, Add, Open Recent, Import Project, Export Project, Close Solution, Exit – **no Save As** (project Save As is in the project hamburger menu, existing `Click on save as hamberger menu`; not walked). Toolbar Save (`.toolbar-save`) removes the `*` from the title | AGT_853_05 |
| B2-16 | I/O Ports symbol: 56 joins (o1..o8, pu-disable1..8, MinChange1..8, each with `_F`, plus i1..i8). Fireplace over I/O Port-01 = `cant-drop`, drop: nothing, no toast, symbol stays empty. Digital input on I/O Port-01 → i1=`dig_input_x1_v1.1_(cm)_i1`, pu-disable1=`…_pu-disable1` | AGT_853_07, 08 |
| B2-17 | Fireplace dropped on the **Ethernet** slot: `cant-drop`, nothing added, no toast, no undo entry | AGT_853_06 |

## Added by batch 3 (live 4 Dec 2026, same build; AGT_853_13 … AGT_853_21, CP4N; facts **B3-x**)
| # | Fact | Evidence / locator |
|---|---|---|
| B3-1 | **Correction to N-7 last row:** Fireplace over the **full** `Slot-05: Relays` header = **`cant-drop`** (not can-drop). The drop still shows toast "Unable to add Relay, no available addresses under Relays", nothing added. A CEN-IO-RY-104 card node **with free ports** = `can-drop` (drop fills the first free card port) | AGT_853_13 step 9/10, AGT_853_17 step 16, AGT_853_14 step 12 |
| B3-2 | **No-slot toast text depends on the selected tree row** (double-click, CP4N relays full, no card): `Slot-05: Relays` selected → "Unable to add Relay, no available addresses under Relays"; a device row or `Hardware: CP4N` selected → **"Unable to add device: Relay. Program has no available locations of type: Fixed"**. No dialog in either case | AGT_853_13, AGT_853_17 |
| B3-3 | Multi-row drag hover: `DragHoverMoveTo` moves the class – only one row holds `can-drop`/`cant-drop` at a time. Digital input: Relays header `cant-drop` → Ethernet `cant-drop` → I/O header `can-drop`; drop on the I/O header → first free I/O port. Fireplace: used relay port / I/O header / Ethernet all `cant-drop`. Ethernet row id `Slot-02: Ethernet Devices`, COM `Slot-03: COM Ports` | AGT_853_13, AGT_853_17 |
| B3-4 | Prefix validation re-checked: only empty or whitespace-only text is rejected ("Text cannot be empty", OK `aria-disabled=true`). Accepted: `Lounge FP`, `Lounge#FP`, `9Lounge`, `Lounge-FP`, `Lounge.FP`, `Lounge@FP`. The app always adds `_A<n>`: `Lounge_FP_9` → `Lounge_FP_9_A1`, `LoungeFP` → `LoungeFP_A2`, `Lounge_FP_` → `Lounge_FP__A1` | AGT_853_16, AGT_853_15 |
| B3-5 | Keys sent by Playwright do not reach the app for Cmd/Ctrl+C, Cmd/Ctrl+V, Ctrl/Meta+Shift+V, F2 (native accelerators; Edit menu shows ⌘C, ⌘X, ⌘V, Shift+⌘V). Toolbar `tool_bar_copy_button` / `tool_bar_cut_button` / `tool_bar_paste_button` / `tool_bar_paste_special_button` work. Robot: toolbar or `keyboard_shortcuts.py` (osascript) | AGT_853_18, 19, 20 |
| B3-6 | Alt+S with the Programming row selected → `S-n : New Subsystem` (img `./icons/folder.png`, `data-rideid='SUBSYSTEM'`) and a focused `input.inline-edit-textbox`. Playwright typing did not rename it; the folder menu has **no Rename**. Rename works via Properties Comment `#configurationCommentId` (existing `Rename Folder Via Property Grid Comment`) → `S-1 : Relay_Folder` | AGT_853_18 |
| B3-7 | Copy/Cut/Paste state: **relay device row** – Copy enabled, Cut and Paste disabled (context menu, Edit menu, toolbar). **Module row** – Cut and Copy enabled. Paste of a module into a folder → `S-1.1 : …` (child). Cut module → inner div class `cut-state-symbol-element` (dashed). Plain paste keeps the same signal names. Paste on Programming appends the module last | AGT_853_18 |
| B3-8 | Paste Special dialog (toolbar): Number Of Copies `#numberOfCopiesTextBox` default **1**, Increment Signal Names checked, numeric component **First** checked by default, Inputs/Outputs/Parameters/Symbol Comment checked. With `Zone1_FP__A1`: Last → `Zone1_FP__A2`, `_A3`; First → `Zone2_FP__A1`, `Zone3_FP__A1`. Slot join A1 unchanged | AGT_853_19 |
| B3-9 | Paste Programming: dialog title **"Copy Programming"** ("Are you sure you want to overwrite all signals and/or parameters on symbol: <target> With those from symbol: <source>", OK/CANCEL; existing `copy_programming_dialog.*`). It changes the module only – the slot join of the target keeps its old signal. **Enabled on a dig_input module with a relay module on the clipboard** (offers a cross-type overwrite). The clipboard **survives File › New Solution** | AGT_853_20 |
| B3-10 | Duplicate Device Programming (CEN-IO-RY-104 → CEN-IO-RY-104): disabled on CEN-IO-DIGIN-104. **Empty target → no YES/NO, the naming dialog opens directly** (`#addSignalPrefixCheckbox` …, `#duplicate-device-OkButton`). Populated target → generic YES/NO "The selected Target device already has programming and/or children devices … deletion of existing programming and child devices", **no device list**. Result in both cases: **only the card joins A1/A2 are copied; third-party relay child devices and modules are neither duplicated nor removed** (bug candidate) | AGT_853_21 |
| B3-11 | File › New Solution with unsaved changes → **DOM** dialog " Close Solution" / "Save changes to the following items?" (solution, project `*`, Program `*`) with CANCEL / DON'T SAVE / SAVE (not a native dialog) | all batch-3 solutions |
| B3-12 | **Bug candidate (I/O, extends B2-1/B2-2):** delete digital input on I/O Port-08 → undo → redo → cancelled add + undo → OK add: I/O `i8`/`pu-disable8` keep the old signals, the new module gets `dig_input_1`=`dig_input_x1_v1.1_(cm)_o1_F`, `{{pu-disable}}`=`…_o1` (first empty joins = outputs). Build then **fails**: `ERROR: Signal "dig_input_x1_v1.1_(cm)_i8" must be specifically declared as Digital, Analog, or Serial …` + `FATAL (LGCMCVT140) Error creating signal table for main program …` | AGT_853_17 |
| B3-13 | Delete Device dialog: 2 of 7 YES clicks **closed the dialog but the device stayed** (both right after another tree action). Retry deleted it. Robot: wait ~1 s after the dialog appears, check the port is `Port-0N: `, retry once | AGT_853_17 |
| B3-14 | Prefix dialog appears 0.5–0.9 s after a library double-click. While it opens, a Playwright `fill` on `#device_search_box` landed in `#prompt-dlg-input` (dialog focus trap). Always wait for `#prompt-dlg-input` before typing anywhere else. Typed prefix: wait ~0.3 s / verify the input value before OK | AGT_853_14 |
| B3-15 | Timings (Playwright `Date.now()`, Intel/Rosetta): Crestron/Third-Party switch 0.42–0.69 s; card double-click → row 0.85 s; symbol open 1.2–1.7 s; drop → prefix dialog 0.75 s, OK → row 0.57–0.71 s; double-click → OK → dialog closed 1.08–1.55 s; Delete YES → empty port 0.61–0.74 s; Undo/Redo 0.51–0.55 s; Make Complete ~0.4 s; Build (9–16 modules) 1.66–1.81 s. All ≤ 5 s | AGT_853_13, 14, 17 |
| B3-16 | Console error (no visible effect): `Unobserved Task Exception … ArgumentOutOfRangeException … confirmationType at …Symbol.EditorFragment.ShowConfirmWithTitle` – logged around Paste Programming, Duplicate Device Programming and symbol open/close | AGT_853_20, 21 |
| B3-17 | Unconfirmed: after a cancelled add + Undo, the next drop with prefix `Perf_` (fill + immediate OK) produced `Generic_Relay_Control_(x1)_(cm)_A1`. Not reproduced in other flows (`Stress_`, `Lounge_FP_`, `Zone1_FP_`, `FP_A_` worked) | AGT_853_17 step 7 |
| B3-18 | Make Complete is **disabled** on a `dig_input_x1_v1.1 (cm)` module (already complete) – `Make All Modules Complete` must skip disabled items. With a relay device row selected (CP4N Port-08 device, card Port-03 device), a digital-input double-click still goes to the next free `Slot-04: I/O Ports` port | AGT_853_13, 14, 17 |

## Decisions for writing the tests (defaults, user not available – 4 Dec 01:xx)
| Topic | Decision |
|---|---|
| Missing devices | Use stand-ins: Garage Door → `Generic relay-controlled device (One LOW-Voltage Relay)`; Motorized Screen → `Relay-Controlled Screen (2 LOW-voltage relays (up, down))`; Door Sensor → `Generic digital input (Digital Input Control)`. Fireplace, Motion Detector = real. Put names in test `*** Variables ***` so they can be swapped later |
| App vs Excel **behaviour** (e.g. CANCEL still adds device) | Check the Excel expected result → test fails there = finding (possible product bug) in the report |
| Message **text** / icon / slot & port **names** | Use what the app shows (toast "Unable to add Relay, no available addresses under Relays", `hardware_port.svg`, Slot-05 Relays, Slot-04 I/O Ports, `Port-0N: `) |
| Analog IO steps (CP4N rejects analog) | Keep the step comment + `# Not possible on CP4N (analog devices rejected)`; no check |
| Performance ("no lag") | Each timed action must finish ≤ 5 s |
| Compile | Make Complete every module first (as the app requires), then expect "Compile was successful." |

## Added by batch 4 (live 4 Dec 2026, same build; AGT_853_22 … AGT_853_34, CP4N (+CP4/PRO4 for 26); facts **B4-x**)
| # | Fact | Evidence / locator |
|---|---|---|
| B4-0 | New SIMPL form: CREATE stays `k-disabled` until **Program ID Tag** (`#program-id-list`) has a value. "Solution already exists" alert seen when a name is reused (AGT_853_26 CP4 → PRO4) | all batch-4 solutions |
| B4-1 | **Options:** Tools › Options (⌘,) dialog `user-options-dlg` (opens 0.9 s): Environment/General, Programming Plugin › **Program Editing** (`data-rideid='SimplPluginProgram'`), User Interface Plugin, Build, Ch5 Version Manager. Panel "Prefix/Suffix Setup": Prefix `1(Option-Shift+1)`..`5`, Suffix `1(Option+1)`..`5`; buttons Restore Defaults / Cancel / Save (Save closes in 0.3 s). Values are a **user setting** (kept across solutions). All `io_relay.options_*` locators correct. Values were empty before batch 4 and were cleared again | AGT_853_22 |
| B4-2 | Alt+1..5 / Alt+Shift+1..5 (Playwright) on a selected join with a generated signal work: `Lamp__A1` → `Lamp__A1_S1…_S5`, `P1_…`. **Alt+6 / Alt+Shift+6 keys open no prompt**; Edit › "Add Suffix with Prompt ⌥6" / "Add Prefix with Prompt ⌥Shift+6" open "Enter new signal suffix" / "Enter new signal prefix" (`#prompt-dlg-input`, OK `k-disabled` until text). Renaming changes **only the slot join** – the module `Relay_State` keeps `Lamp__A1` | AGT_853_22 |
| B4-3 | The Relays symbol opens with **A1 already selected** (`selected-cell active-cell`). Module symbol title-panel `@title` = module name **without** `S-n :` (e.g. `Generic Relay Control (x1) (cm)`) | AGT_853_22 |
| B4-4 | **Auto increment/decrement** (Edit menu: Auto Increment Last F4, First Shift+F4, Auto Decrement Last ⌘F11, First Shift+F11; F4/Shift+F4/Meta+F11 keys from Playwright do nothing). The last numeric component of a generated signal is `_A<n>`: `Rm5_Lt5__A1` → IncLast `Rm5_Lt5__A2` → IncFirst `Rm6_Lt5__A2` → DecLast `Rm6_Lt5__A1` → DecFirst `Rm5_Lt5__A1`. Multi-row (A6–A8, base = join above): IncLast `…__A2/__A3/__A4`, IncFirst `Rm6/7/8_Lt5__A1`, **DecLast `Rm5_Lt5__A0` ×3 (floors at 0, identical names)**, DecFirst `Rm4/3/2_Lt5__A1`. **After every Edit-menu action focus jumps to the tree row `Slot-05: Relays` and all Edit items are disabled** (highlight stays; JS focus() does not help) → click the join(s) again before the next action | AGT_853_23 |
| B4-5 | **Save/close/reopen:** toolbar Save clears `*` in ~0.5 s, no status/toast message. File › Close Solution (saved) → no prompt, start dialog "Solutions Quick Links" with MRU row `mru-file-<name>` (existing `open_recent_solution_name`) on top. Click → reopened in 2.7 s, no dialog/toast; Programming expanded, Hardware collapsed, previously open symbols re-open; devices, BLOCKED ports, signals, `*!*` and modules kept; compile OK. App relaunch not walked (Robot: Close All Browsers + Launch CCIDE Application) | AGT_853_24 |
| B4-6 | Third-party **Occupancy Sensor › Crestron › Io**: GLS models, e.g. `GLS-ODT-C-NS (GLS Occupancy Sensor)`; port id `Port-01: Crestron GLS-ODT-C-NS (GLS Occupancy Sensor)` (manufacturer **Crestron**, not `(Generic)`), module `dig_input_dry_contact_x1 (cm)` (complete) | AGT_853_25 |
| B4-7 | Analog input devices are also rejected on **CP4** and **PRO4** (same "AI-Port … type: Fixed" toast; PRO4 `Slot-07: PRO4 I/O Ports` Port-01 = `cant-drop`). PRO4 slots: Slot-01..03 internal expansion, 04 Cresnet, 05 Ethernet, 06 COM, 07 PRO4 I/O Ports, 08 Relays, 09 IR … | AGT_853_26 |
| B4-8 | **Bug candidate:** delete a digital input → port empty, module gone, but I/O `i1`/`pu-disable1` keep `Door__i1`/`Door__pu-disable1`; the next IO device on Port-01 gets i2/pu-disable2; build **fails** (`ERROR: Signal "Door__i1" must be specifically declared …` + `FATAL (LGCMCVT140)`) – simplest repro of B3-12 | AGT_853_25 |
| B4-9 | Same device twice, default prefix: `S-1`/`S-2 : Generic Relay Control (x1) (cm)`, A1/A2 = `Generic_Relay_Control_(x1)_(cm)_A1`/`_A2`, no warning, compile OK. Drop targets need the hardware tree fully expanded | AGT_853_27 |
| B4-10 | **CEN-CI3-3 on CP4N:** `IP-ID-03: CEN-CI3-3` (dynamic IP-ID) with `Slot-01..03: {Empty CEN-CI3-3 Expansion Slot}`; select an empty cage slot + double-click C3RY-8 / C3RY-16 → `Slot-01: C3RY-8` (Port-01..08: ), `Slot-02: C3RY-16` (Port-01..16: , 2-digit). Relay devices: `can-drop`; 2-relay on C3RY-8 Port-02 → `Port-03: BLOCKED`, on C3RY-16 Port-15 → `Port-16: BLOCKED`. Double-click with `Slot-01: C3RY-8` selected → C3RY-8 Port-04; with the C3RY-16 device selected → C3RY-8 Port-05 (first free cage port, not CP4N) | AGT_853_28 |
| B4-11 | **Full I/O toasts** (no dialog, ~0.35 s): `Slot-04: I/O Ports` selected → "Unable to add Versatile-Port, no available addresses under I/O Ports" (digital input) / "Unable to add DigIn-Port, no available addresses under I/O Ports" (Motion Detector); device row or `Hardware: CP4N` → "Unable to add device: Versatile-Port. Program has no available locations of type: IO" | AGT_853_29 |
| B4-12 | **No Versiport mode property:** empty I/O port → Properties empty; `Slot-04` → General (Type, Name, Description, Comment, Extended Comment); digital-input device → General (+Manufacturer, Device Type, Filename), Connection (Full Address, Connected To), I/O Ports › Port 01..08. Context menus have no mode item | AGT_853_30 |
| B4-13 | **Bug candidate:** delete `IP-ID-A5: CEN-IO-RY-104` with a 2-relay child → dialog "Delete Device" / "…CEN-IO-RY-104?" / "This will remove the following children devices:" / child id; YES removes card, child, module (0.6 s). **Toolbar Undo (1 click) restores card + child (`*!*`) + card joins, but not the module** (Programming empty; build "SimplModules: 0", Scr__A1/A2 "no driving source") | AGT_853_31 |
| B4-14 | **Delete module from Programming:** Delete key on `S-1 : …` → dialog "Delete Symbol" / "Delete Symbol: S-1 : Generic Relay Control (x1) (cm)?" YES/CANCEL, **no hardware-link warning**. Device stays on Port-01 (no `*!*`, double-click opens nothing), slot A1 keeps orphan; build OK with LGCMCVT102 warning, SimplModules 0 (bug candidate: dangling device) | AGT_853_32 |
| B4-15 | **Esc during drag:** Escape key (page and dispatched on the target) leaves `can-drop` unchanged – no app handler; only `DragHoverCancel` (dragleave + dragend) clears it; nothing added, no undo entry. A real Playwright mouse drag produced **no HTML5 drag events** (no class, nothing added) → native drag/Esc not automatable | AGT_853_33 |
| B4-16 | **Mixed undo/redo** (add relay, add DI, delete relay, drop 2-relay): **9 undo clicks** to a clean tree, 9 redo back (extra no-op steps). Programming tree out of sync: 1st pass, undo of the delete restored the Fireplace **without its module**; after redo the dig_input module was missing; 2nd pass ended with **two modules numbered `S-2`** (`S-2 : Generic Relay Control (x2) (cm)`, `S-2 : dig_input_x1_v1.1 (cm)`). Build OK (SimplModules 2, warning `FP__A1`). Bug candidates | AGT_853_34 |
| B4-17 | Timings batch 4: Options open 0.9 s / save 0.3 s; symbol open 1.34 s; Edit-menu inc/dec 1.1 s; double-click → OK 1.18–1.79 s; toolbar Save 0.54 s; MRU reopen 2.65 s; Delete YES 0.6–1.06 s; Undo 0.73–1.4 s; builds 1.22–1.87 s. All ≤ 5 s | all |
| B4-18 | Settings after batch 4: Options prefix/suffix cleared (verified empty), Control Method chips Ir/Relay/Io unchanged, library source set back to Crestron | – |

## Test Scenarios

## User decisions (6 Dec)
| Fact | Decision |
|---|---|
| No drag border on the Solution Explorer project root | **Not a bug** – the root never highlights for any device. Tests/plans must not expect a red border there (affects 02 step 12, 12 step 5) |
| Same prefix on two devices (`Shared__A3` / `Shared__A4`) | **Correct** – each device gets its own incremented signal (CONSIM-8110). Never expect a shared signal (03, 15 updated, 7 Dec) |
| CANCEL in the prefix dialog | **Correct** – CANCEL only skips the signal prefix; device + module are still added; one Undo removes that add (05, 06, 17 updated, 7 Dec) |
| One add = 2 Undo/Redo steps | **By design for now** – Undo not fully delivered (dev, 7 Dec). Tests expect the 2-step behaviour (05, 06, 15, 17) |
| Prefix with space / special chars | **By design** – accepted; invalid characters become `_` (user, 7 Dec). Test 16 updated |
| Copy on a relay/IO device | **By design** – only Copy enabled (DDP / Paste Programming); Cut/Paste disabled on hardware nodes (user, 7 Dec). Test 18 updated |
| Paste Programming on modules | **By design** – no gating (enabled on IO modules too); changes only the module, not the slot join (user, 7 Dec). Test 20 updated |
| `*!*` on new relay/IO modules | **By design** until Make Complete (user, 7 Dec). Tests 07, 08, 14 updated by healer |
| Analog IO on CP4N / Versiport mode | **By design** – analog not supported (old code, to be disabled); no mode property (user, 7 Dec). Tests 26, 30 updated by healer |
| Delete module directly from Programming | **By design** – no warning; device + slot join signal stay (user, 7 Dec). Test 32 updated by healer |
| Esc during drag | **Not automatable** – manual check; Esc should cancel the drag (user, 7 Dec). Test 33 keeps the drag-cancel-without-drop part |

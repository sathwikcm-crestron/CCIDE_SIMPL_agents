# CONSIM_853_03 – Verify delete removes Relay devices, modules and signals but keeps shared signals

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_03 (CP4N, SDK 500.009.000).** Shared facts: `specs/CONSIM_853_shared.md` (N-x, batch 2 = B2-x). Stand-in MOTORIZED_SCREEN used (N-1). Control Method chips Ir/Relay/Io present, not touched.
Assert rule (Decisions): behaviour differences → the test checks the **Excel** result and is expected to FAIL there (wrap in `Run Keyword And Continue On Failure` so later steps still run); text/names → app values; Excel self-contradictions (Excel error) → assert the app-consistent value.

| Field | Value |
|---|---|
| Title | Verify delete removes Relay devices, modules and signals but keeps shared signals |
| Control system | CP4N |
| Solution | AGT_853_03 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayDeleteKeepsSharedSignals_CONSIM_853_03.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; MOTORIZED_SCREEN (stand-in)=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))`; PREFIX=`Shared_`; tree name = `(Generic) <name>`; modules `Generic Relay Control (x1) (cm)` / `(x2) (cm)` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, new CP4N program | Opens | OK (Devices pane present) | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 3 | Third-Party | Fireplace, Screen listed | Fireplace + stand-in listed (N-1) | Yes | `devices.device_spec_by_name_xpath_literal` | Get Library Device XPath … ThirdParty |
| 4 | Drag Screen → Relay 1 | Prefix dialog, default prefix | Hover on `Slot-05 › Port-01: ` = `can-drop`; drop opens dialog, default `Generic Relay Control (x2) (cm)` | Yes | `io_relay.port_drop_target` parent=`Slot-05: Relays` port=01 port_type=`` | Drop IO Relay Device On Target |
| 5 | OK | Screen on Relay 1 + 2 | `Port-01: (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))` + `Port-02: BLOCKED`; `S-1 : Generic Relay Control (x2) (cm)`; Relays A1/A2 = `Generic_Relay_Control_(x2)_(cm)_A1/_A2` | Yes | `io_relay.device_on_port`, NEW `io_relay.blocked_port` | NEW Device Should Occupy Ports |
| 6 | Double-click Fireplace, prefix `Shared_`, OK | Relay 3, signals start with `Shared_` | Screen row is selected after the drop → Fireplace to next free CP4N port **Port-03** ✓. Default prefix must be overwritten. Module Relay_State = **`Shared__A3`** (prefix + `_A3`) ✓ starts with `Shared_` | Yes | `io_relay.default_prefix_dialog_input` | Add IO Relay Device Via Double Click prefix=Shared_ |
| 7 | Same again | Relay 4, **same** `Shared_` signal names | Port-04 ✓; signal **`Shared__A4`** – a different signal; the app never shares a signal | Yes – Excel check FAILS (finding M-shared) | `io_relay.symbol_join` | Join Signal Should Match (R3 module = R4 module) |
| 8 | Expand Programming | 3 modules | `S-1 (x2)`, `S-2 (x1)`, `S-3 (x1)`, all `*!*` ✓ | Yes | `io_relay.programming_children` (expand first, N-5) | Programming Module Count Should Be 3 |
| 9 | Open module of Fireplace Relay 3 | same `Shared_` signal as Relay 4 module | Double-click device row opens module: Relay_State=`Shared__A3` (R4: `Shared__A4`) | Yes – Excel check FAILS (M-shared) | device row `io_relay.row_drop_target` row_id=`Port-03: (Generic) Fireplace (1 Maintained Relay)` (scope to Slot-05); module join = `io_relay.symbol_join` symbol=`Generic Relay Control (x1) (cm)` join=`Relay_State` | NEW Open Device Module, Get Join Signal Text |
| 10 | Select Fireplace Relay 3, DELETE | device + module removed, Relay 3 empty | Dialog "Delete Device: Port-03: (Generic) Fireplace (1 Maintained Relay)?" → YES. `Port-03: ` ✓; modules **S-1, S-2** (R4 module renumbered S-3 → S-2, B2-9) | Yes | delete_device_dialog.* | Delete Hardware Device method=key |
| 11 | Open Relays symbol | Relay 3 join empty, Relay 4 has its signal | **A3 still `Shared__A3`** (class `route-status-error-cell`, orphan, B2-2); A4=`Shared__A4` ✓ | Yes – A3 check FAILS (possible bug B2-2) | `io_relay.symbol_join` symbol=Relays join=A3/A4 | Open Slot Symbol Detail View, Join Should Be Empty, Join Should Show Signal |
| 12 | Open module of Fireplace Relay 4 | `Shared_` signal still there | `Relay_State=Shared__A4` ✓ | Yes | as step 9 | Open Device Module, Join Should Show Signal |
| 13 | Expand Programming | only the Relay 4 Fireplace module | **2 modules**: screen (x2) + Fireplace (x1). Excel forgot the screen (Excel error) | Yes – assert 2 | programming_children | Programming Module Count Should Be 2 |
| 14 | Drag Fireplace → Relay 2, OK | Fireplace on Relay 2; Relay 1, 3 empty | Relay 2 = `Port-02: BLOCKED` (screen, Excel error). Hover **`cant-drop`**; drop → toast **"Unable to add Relay to Relays, target address is not available."**, no dialog, nothing added (B2-4) | Yes – assert app (negative) | `io_relay.blocked_port` + `/div[@data-ridetype='Simpl.Base.ProjectItem']` | Start Drag…, Target Border Should Be cant-drop, Drop Dragged Item, No Slot Toast Should Be Shown text=`target address is not available`, Close All Toasts |
| 15 | Fireplace → Relay 5–8, OK each | 5–8 used, only 1 and 3 free | Each hover `can-drop`, dialog each time, Port-05..08 filled. Free: only Port-03 (Port-01/02 = screen) | Yes | port_drop_target port=05..08 | FOR Drop IO Relay Device On Target |
| 16 | Move Screen over Relay 3 | **red** border (Relay 4 used) | **`can-drop` (green)** on `Port-03: ` (Port-04 used); same on the Relays slot node (B2-5) | Yes – Excel check FAILS (possible bug B2-5) | port_drop_target port=03 | Start Drag Of IO Relay Device Over Target, Target Border Should Be cant-drop |
| 17 | Release on Relay 3 | nothing added; Relay 1 and 3 empty | No dialog; toast **"Unable to add Relay, no available addresses under Relays"**; nothing added ✓. Relay 1 holds the screen (Excel error) | Yes | `io_relay.no_slot_toast` | Drop Dragged Item, No Slot Toast Should Be Shown, Port Should Be Empty 03 |

## New locators
- `io_relay.blocked_port`: `//div[@id='{parent}']/ancestor::li[1]//div[contains(@class,'project-workspace-item') and @id='Port-{port}: BLOCKED']` (+ `/div[@data-ridetype='Simpl.Base.ProjectItem']` as drop target)
- `io_relay.join_error_cell`: `//div[contains(@class,'title-panel') and @title='{symbol}']/ancestor::div[starts-with(@id,'DefaultSymbol')][1]//div[@data-rideid='signal_{join}' and contains(@class,'route-status-error-cell')]`
- Module join: existing `io_relay.symbol_join` with {symbol}=`Generic Relay Control (x1) (cm)`, {join}=`Relay_State` – verified; open only one module at a time.
- Toast text `target address is not available` → `io_relay.no_slot_toast` {text}.

## New keywords
- Open Device Module (close all symbols, double-click the device row, wait for module title).
- Device Should Occupy Ports (device row on N + `Port-0N+1: BLOCKED`).
- Close All Toasts (click every `.k-notification-close-action`; toasts stay until closed, B2-7).

## Mismatches / possible bugs
- M-dev: Motorized Screen = stand-in.
- **M-shared:** the same prefix gives `Shared__A3` / `Shared__A4`, never one shared signal → steps 7/9 fail by design of the app. Ask whether "shared signal" should be created manually (typed on both modules).
- **B2-2 (possible bug):** delete leaves the device's signal on the Relays join (A3). Step 11 fails.
- **B2-5 (possible bug):** green border for a 2-relay device over a single free port; refused only on drop.
- Excel errors: steps 13/14/17 ignore that the screen occupies Relay 1+2.
- B2-9: S-n renumbering – never hard-code S-n.

**Verdict:** Automatable **Yes** (expected to FAIL at steps 7, 9, 11, 16 = findings; steps 13/14/17 use app-consistent values) | all 17 steps verified live | existing coverage: none | effort M

## Test Scenarios

# CONSIM_853_01 – Verify double-click and card drops use the first free relay port across cards

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_01 (CP4N, SDK 500.009.000).** Shared facts: `specs/CONSIM_853_shared.md` (N-x). The old blocker B1 is gone. Fireplace (1 Maintained Relay) exists. **Garage Door and Motorized Screen do not exist**, so stand-ins were used (N-1).

| Field | Value |
|---|---|
| Title | Verify double-click and card drops use the first free relay port across cards |
| Control system | CP4N |
| Solution | AGT_853_01 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayFirstFreePortAcrossCards_CONSIM_853_01.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; GARAGE_DOOR (stand-in)=`Generic relay-controlled device (One LOW-Voltage Relay)`; MOTORIZED_SCREEN (stand-in)=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))`; tree name = `(Generic) <name>` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, new CP4N program | Opens | OK. The EULA showed on the first start of the new build. On the very first solution the Devices/Programming panes were missing until View › Restore Default Layout (N-0) | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree |
| 3 | Crestron › double-click CEN-IO-RY-104 | Under Ethernet, Relay 1–4 | OK: `IP-ID-A5: CEN-IO-RY-104` under Slot-02, auto-expanded and **selected**, children `Port-01..04: ` (empty, trailing space). No prefix dialog | Yes | `io_relay.card_row_by_name` {card}=CEN-IO-RY-104; ports `io_relay.port_row` parent=`IP-ID-A5: CEN-IO-RY-104` port_type=`` | Get Library Device XPath (Crestron), Safe Double Click Element, Port Should Be Empty (fix default) |
| 4 | Third-Party | Fireplace, Garage Door… listed | Fireplace (1 Maintained Relay) listed (Fireplace › (Generic) › Relay). **Garage Door / Motorized Screen: 0 hits** → stand-ins | Yes (with stand-ins) | `devices.device_spec_by_name_xpath_literal` | Get Library Device XPath  …  ThirdParty |
| 5 | Double-click Fireplace | Prefix dialog, default prefix | Dialog shown; default `Generic Relay Control (x1) (cm)` | Yes | `io_relay.default_prefix_dialog_title` / `_input` | Handle Default Logic Prefix Dialog (assert value not empty) |
| 6 | OK | Fireplace on CP4N Relay 1 | **FAIL as written: it went to CEN-IO-RY-104 Port-01** because the card row was still selected (N-3). Live check: if `Slot-05: Relays` (or `Hardware: CP4N`) is clicked first → CP4N `Port-01: (Generic) Fireplace (1 Maintained Relay)` | Yes, with an added "click Slot-05 row" step | `io_relay.device_on_port` parent=`Slot-05: Relays` port=01 device=`(Generic) Fireplace (1 Maintained Relay)` | Safe Click Element on `io_relay.row_drop_target` row_id=`Slot-05: Relays`; Device Should Be On Port |
| 7 | Drag Garage Door → Relay 3 | Prefix dialog | Stand-in hovered over `Port-03: ` = `can-drop`. The simulated drop opened the dialog | Yes | `io_relay.port_drop_target` parent=`Slot-05: Relays` port=03 port_type=`` | Drop IO Relay Device On Target (draghover.js) |
| 8 | OK | Relay 3 used, Relay 2 empty | OK: `Port-03: (Generic) Generic relay-controlled device (One LOW-Voltage Relay)`, `Port-02: ` | Yes | device_on_port / port_row | Device Should Be On Port, Port Should Be Empty |
| 9 | Drag Fireplace → Relays slot node | Prefix dialog | `Slot-05: Relays` inner div = `can-drop`; dialog shown | Yes | `io_relay.row_drop_target` row_id=`Slot-05: Relays` | Drop IO Relay Device On Target |
| 10 | OK | Lands on Relay 2 (first free) | Lands on the **first free** CP4N port (in this run Port-01 was free → Port-01) | Yes | device_on_port port=02 | Device Should Be On Port |
| 11 | Double-click Motorized Screen (2 relays) | skips the gap, takes a contiguous pair | Stand-in with P1 used, P2 free, P3 used → **`Port-04: (Generic) Relay-Controlled Screen …` + `Port-05: BLOCKED`** (blocked.svg). The single gap is skipped ✓. With the Excel sequence (P1–P3 used) it would be P4+P5, not "Relay 3 and 4" (M1) | Yes | device_on_port + NEW `io_relay.blocked_port` | NEW Device Should Occupy Ports (device row + BLOCKED row) |
| 12 | Fireplace ×5 + OK | Relay 4–8 of CP4N | Fills free CP4N ports in order (here P2, P6, P7, P8), **then continues on the card** (card P2) | Yes (expected ports must be recalculated) | device_on_port | FOR loop: Add IO Relay Device Via Double Click |
| 13–14 | Fireplace ×1, ×3 | Card Relay 1–4 | Card ports filled in order (P2, P3, P4; P1 had the step-6 Fireplace) | Yes | parent=`IP-ID-A5: CEN-IO-RY-104` | same |
| 15 | All 12 relay ports full | none empty | CP4N 8 rows (incl. `Port-05: BLOCKED`) + card 4 rows occupied | Yes | `io_relay.occupied_ports` port_type=`` (BLOCKED counts) | Occupied Port Count Should Be (fix default) |
| 16 | Fireplace again | "No available IO slots are available for this device" | **Toast "Unable to add Relay, no available addresses under Relays"** (closable `k-notification`), no dialog | Yes | `io_relay.no_slot_toast` {text}=`no available addresses under Relays` | No Slot Toast Should Be Shown (fix text) |
| 17 | Garage Door again | same message | Same toast (stand-in, and the 2-relay screen too) | Yes | same | same |

## New locators
- `io_relay.empty_port_row`: `//div[@id='{parent}']/ancestor::li[1]//div[contains(@class,'project-workspace-item') and @id='Port-{port}: ']`
- `io_relay.blocked_port`: `//div[@id='{parent}']/ancestor::li[1]//div[contains(@class,'project-workspace-item') and @id='Port-{port}: BLOCKED']`

## New keywords
- Select Tree Row (click `io_relay.row_drop_target`) so the double-click target is deterministic – IORelayDevices.robot.
- Device Should Occupy Ports (device row on port N + `BLOCKED` on N+1).
- Fix the existing: `${IO_RELAY_NO_SLOT_TEXT}`, the `port_type` defaults (see N-12).

## Mismatches / questions
- M-dev: Garage Door and Motorized Screen are not in the SDK. Are the stand-ins OK?
- M-sel (new): a double-click adds to the **selected** node (card) instead of "first free CP4N relay". By design?
- M1 (kept): steps 10–12 contradict the app. After step 10, P1–P3 are used, so the 2-relay device takes P4+P5, and 5 Fireplaces fill P6–P8 + card P1–P2. The plan must recalculate the expected ports.
- M2: no-slot text differs (N-8).
- M3: "Relay N" in Excel = `Port-0N` in the app.
- B-A (bug candidate): the relay join index follows add order, not port (N-6). Out of scope here, but report it.

**Verdict:** Automatable **Partial** | doable with stand-in devices, an extra "select Slot-05" step and corrected port/toast expectations; Excel steps 6/11/12/16 differ from the app | existing coverage: none | effort M

## Test Scenarios

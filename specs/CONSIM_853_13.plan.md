# CONSIM_853_13 – Negative: Occupied port guards, full card drop rejection and system error prompts (Slots 03 & 04)

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_13 (CP4N).** Replaces the 2.7076 plan. Shared facts: `specs/CONSIM_853_shared.md` (N-3, N-7, N-8, N-11, B2-4, B2-17, **B3-1, B3-2, B3-3** new). Assert rule as in 853_03 (behaviour → Excel, wrap in `Run Keyword And Continue On Failure`; texts/names/icons → app). Performance decision: each timed action ≤ 5 s.

| Field | Value |
|---|---|
| Title | Negative – Occupied port guards, full card drop rejection and system error prompts (Slots 03 & 04) |
| Control system | CP4N |
| Solution | AGT_853_13 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayOccupiedPortGuards_CONSIM_853_13.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)` (stand-in); DOOR_SENSOR=`Generic digital input (Digital Input Control)` (stand-in). Excel "Slot-03 Relay n" = app `Slot-05: Relays` › `Port-0n: `; "Versiports / Slot-04" = `Slot-04: I/O Ports` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1 | Launch, CP4N, Third-Party | opens | OK; Devices pane present; chips Ir/Relay/Io set | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution, Expand Hardware Tree, Select Device Library Source ThirdParty |
| 2 | Drag GARAGE_DOOR → Relays Port-01, OK | under Relay 1 | border `can-drop`; dialog 1.37 s after drop, default `Generic Relay Control (x1) (cm)`; row `Port-01: (Generic) Generic relay-controlled device (One LOW-Voltage Relay)` + `S-1 : Generic Relay Control (x1) (cm)` ✓ | Yes | `io_relay.empty_port_row` parent=`Slot-05: Relays` port=01 + `/div[@data-ridetype='Simpl.Base.ProjectItem']` | Get Library Device XPath, Drop IO Relay Device On Target, Handle Default Logic Prefix Dialog |
| 3 | FIREPLACE hover over occupied Port-01 | red border | `cant-drop` ✓ | Yes | NEW `io_relay.occupied_port_drop_target` parent=`Slot-05: Relays` port=01 | Drag Hover Start + read class (draghover.js) |
| 4 | Release | rejected, no Replace dialog, Port-01 keeps Garage | nothing added, `div.k-window[role=dialog]` count 0, no toast, Port-01 unchanged, 1 module ✓ | Yes | NEW `io_relay.open_dialog` | Drag Hover Drop, Module Count Should Be 1 |
| 5 | Double-click FIREPLACE ×6, OK each | Relays 2–7 | Port-02..07 = `(Generic) Fireplace (1 Maintained Relay)`, S-2..S-7; each double-click → dialog → OK closed in 1.08–1.30 s ✓ | Yes | `io_relay.device_on_port` | FOR loop + Handle Default Logic Prefix Dialog; timing ≤ 5 s |
| 6 | GARAGE_DOOR over Port-08 | green | `can-drop` ✓ | Yes | empty_port_row port=08 | Drag Hover Start |
| 7 | Drop, OK | Port-08, all 8 used | ✓ `Port-08: (Generic) Generic relay-controlled …`, 8 modules | Yes | device_on_port | Drag Hover Drop, Handle Default Logic Prefix Dialog |
| 8 | Icons Relays 1–8 | Default Device icon | all 8 rows `img[@src='./icons/hardware_port.svg']` (app icon, Decision) ✓ | Yes | `io_relay.hardware_row_port_icon` (N-12) | Hardware Device Should Show Hardware Port Icon |
| 9 | FIREPLACE over full `Slot-05: Relays` header | red | **`cant-drop`** ✓ (corrects N-7 last row, see B3-1) | Yes | `io_relay.row_drop_target` row_id=`Slot-05: Relays` | Drag Hover Start |
| 10 | Release on header | rejected, no Replace dialog | nothing added, no dialog ✓; **toast "Unable to add Relay, no available addresses under Relays"** appears (not mentioned in Excel) | Yes | `io_relay.open_dialog`; toast NEW `io_relay.toast_with_text` | Drag Hover Drop, Close All Notifications (Cut.robot) |
| 11 | Double-click FIREPLACE (9th) | dialog "No available IO slots are available for this device" | no dialog, no device. **Toast text depends on the selected tree row (B3-2):** device row (selected after step 7) or `Hardware: CP4N` → "Unable to add device: Relay. Program has no available locations of type: Fixed"; `Slot-05: Relays` selected → "Unable to add Relay, no available addresses under Relays". Robot: click `Slot-05: Relays` first, then expect the Relays text (Decision: app text) | Yes | `io_relay.toast_with_text` | Select Tree Row, Toast Should Show |
| 12 | OK / dismiss | closes, tree unchanged | toast closes via `.k-notification-close-action` (`signals.cancel_popup`), 8 modules ✓ | Yes | `signals.cancel_popup` | Close All Notifications |
| 13 | DOOR_SENSOR slowly across Relays header → Ethernet → I/O header | red, red, green | `Slot-05: Relays`=`cant-drop` → `Slot-02: Ethernet Devices`=`cant-drop` → `Slot-04: I/O Ports`=`can-drop`; only one row holds the class at a time ✓ (B3-3) | Yes | row_drop_target row_id=each header | Drag Hover Start, Drag Hover Move To (NEW wrapper `Drag Hover Across Rows`) |
| 14 | Drop on I/O header, OK | Versiport 1 | dialog default `dig_input_x1_v1.1 (cm)`; `Slot-04` › `Port-01: (Generic) Generic digital input (Digital Input Control)` + `S-9 : dig_input_x1_v1.1 (cm)` ✓ | Yes | device_on_port parent=`Slot-04: I/O Ports` | Drag Hover Drop, Handle Default Logic Prefix Dialog |
| 15 | FIREPLACE across Port-08 (used) → I/O header → Ethernet | red ×3 | `cant-drop` ×3 ✓ | Yes | occupied_port_drop_target port=08; row_drop_target | Drag Hover Across Rows |
| 16 | Release on Ethernet | nothing added | no dialog, no toast, 9 modules ✓ | Yes | – | Drag Hover Drop, Module Count Should Be 9 |
| 17 | Count modules | 9 (8 relay + 1 IO), no phantom | 9 ✓ (`S-1..S-8 : Generic Relay Control (x1) (cm)`, `S-9 : dig_input_x1_v1.1 (cm)`); relay modules `*!*`, dig_input complete | Yes | `io_relay.programming_children` (expand Programming first) | Module Count Should Be |
| 18 | Compile (F12) | 0 errors | F12 not usable → toolbar Build. Make Complete on S-1..S-8 (S-9: Make Complete disabled = already complete) → "NOTICE (LGCMCVT100) Compile was successful.", "SimplModules: 9", build 1.8 s ✓ | Yes | `tool_bar.tool_bar_build_button`, `io_relay.build_success` | Make All Modules Complete, Compile And Verify Success |

## New locators (Data/xpath.yaml, `io_relay`)
- `occupied_port_drop_target`: `//div[@id='{parent}']/ancestor::li[1]//div[contains(@class,'project-workspace-item') and starts-with(@id,'Port-{port}: (Generic)')]/div[@data-ridetype='Simpl.Base.ProjectItem']`
- `open_dialog`: `//div[contains(@class,'k-window') and @role='dialog']` (count 0 = no Replace dialog)
- `toast_with_text`: `//div[contains(@class,'k-notification')]//span[contains(normalize-space(.),'{text}')]`
- Slot headers use existing `row_drop_target` with row_id `Slot-05: Relays`, `Slot-04: I/O Ports`, `Slot-02: Ethernet Devices`, `Slot-03: COM Ports`.
- Variables: `${TOAST_NO_RELAY_ADDR}`=`Unable to add Relay, no available addresses under Relays`, `${TOAST_NO_FIXED_RELAY}`=`Unable to add device: Relay. Program has no available locations of type: Fixed`.

## New keywords
- `Drag Hover Across Rows` (source xpath, list of row xpaths → list of border classes; ends with Drop or Cancel).
- `Module Count Should Be` (expand Programming, count `S-` rows).
- `Toast Should Show` / reuse `Close All Notifications` (Cut.robot).
- `Make All Modules Complete` (shared, skip disabled Make Complete).

## Mismatches / possible bugs
- Step 10: drop on full header shows a toast although the border was red (`cant-drop`) – harmless extra message.
- Step 11: Excel dialog text does not exist; app shows a closable toast whose text **changes with the selected tree row** (B3-2) – inconsistent messages (UX bug candidate).
- Slot names differ (Excel Slot-03/Versiports vs app Slot-05 Relays/Slot-04 I/O Ports); icon is `hardware_port.svg`, not Default Device.
- F12 / Ctrl keys not deliverable by Playwright; toolbar Build works. Make Complete needed before compile (Decision).

**Verdict:** Automatable **Yes** | all 18 steps verified live, all Excel behaviours hold (texts per app) – expected PASS | existing coverage: none (occupied-port parts overlap 853_03/04) | effort M

## Test Scenarios

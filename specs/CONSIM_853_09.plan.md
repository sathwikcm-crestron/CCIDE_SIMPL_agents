# CONSIM_853_09 – Interaction: Verify Add Multiple places Relay devices on the CEN-IO-RY-104 with one prefix dialog each

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_09 (CP4N).** Shared facts: `specs/CONSIM_853_shared.md` (N-3 card, B2-3 Add Multiple, B2-1). Stand-in GARAGE_DOOR (N-1). Assert rule as in 853_03. Performance decision: timed action ≤ 5 s.

| Field | Value |
|---|---|
| Title | Interaction – Verify Add Multiple places Relay devices on the CEN-IO-RY-104 with one prefix dialog each |
| Control system | CP4N |
| Solution | AGT_853_09 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/AddMultipleRelayOnCenIoRy104_CONSIM_853_09.robot |
| Test data | CARD=`CEN-IO-RY-104` (row `IP-ID-A5: CEN-IO-RY-104`); FIREPLACE=`Fireplace (1 Maintained Relay)`; GARAGE_DOOR=`Generic relay-controlled device (One LOW-Voltage Relay)` |

## Steps
| # | Step | Expected | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| 1–2 | Launch, CP4N | Opens | OK | Yes | existing | Launch CCIDE Application, Custom Create SIMPLE Solution |
| 3 | Crestron › double-click CEN-IO-RY-104 | under Ethernet, Relay 1–4 | `Slot-02 › IP-ID-A5: CEN-IO-RY-104` with `Port-01..04: `, row selected, no prefix dialog ✓ | Yes | `io_relay.card_row_by_name` card=CEN-IO-RY-104; `io_relay.port_row` parent=`IP-ID-A5: CEN-IO-RY-104` port_type=`` | Get Library Device XPath … Crestron, Safe Double Click Element, Expand Hardware Tree |
| 4 | Third-Party | listed | OK (stand-in) | Yes | – | Get Library Device XPath … ThirdParty |
| 5 | Drag Fireplace → card Relay 1 | Prefix dialog | card `Port-01: ` = `can-drop`; dialog default `Generic Relay Control (x1) (cm)` ✓ | Yes | port_drop_target parent=`IP-ID-A5: CEN-IO-RY-104` port=01 | Drop IO Relay Device On Target |
| 6 | OK, time until shown | ≤ 1 s | `Port-01: (Generic) Fireplace (1 Maintained Relay)` found 0.14 s after OK (Playwright). Use the ≤ 5 s decision | Yes | device_on_port parent=card | Get Time before/after + Should Be True ≤ 5 |
| 7 | Open card symbol | A1 shows Fireplace signal | Double-click card row → symbol title `CEN-IO-RY-104`, joins A1..A4 (+_F); A1=`Generic_Relay_Control_(x1)_(cm)_A1` ✓ | Yes | `io_relay.symbol_title` symbol=`CEN-IO-RY-104`; symbol_join | Open Slot Symbol Detail View row_id=`IP-ID-A5: CEN-IO-RY-104` symbol_title=CEN-IO-RY-104 |
| 8 | Select card node | highlighted | Click card row → it is the only `.k-selected` row ✓ | Yes | row_drop_target row_id=`IP-ID-A5: CEN-IO-RY-104`; selected = `…/ancestor::div[contains(@class,'k-selected')]` | Select Tree Row |
| 9 | Shift+double-click Garage Door | Add Multiple dialog | "Add Multiple Devices" / "Number of devices:" `#prompt-dlg-input` default **2**. Note: Playwright `dblclick({modifiers:['Shift']})` did nothing; holding Shift (`keyboard.down`) + dblclick worked | Yes | `add_multiple_devices_dialog.*` (existing) | Open Add Multiple Devices Dialog From Library library=ThirdParty (modifier_click.py – verify in Robot) |
| 10 | Enter 3, OK | prefix dialog for the first device | **All 3 devices are added first**, then **one** prefix dialog appears | Yes | add_multiple_devices_dialog.quantity_input / ok_button; default_prefix_dialog | Enter Device Quantity, Confirm Add Multiple Devices |
| 11 | OK in each of 3 dialogs | Garage Door on card Relay 2, 3, 4 | **Only 1 dialog** (Excel: 3) → FAIL. Devices on card `Port-02/03/04: (Generic) Generic relay-controlled device (One LOW-Voltage Relay)` ✓, modules S-2..S-4 | Yes – dialog count FAILS (B2-3) | device_on_port parent=card port=02..04 | NEW Prefix Dialog Count Should Be (loop: handle while dialog visible, count) |
| 12 | Open card symbol | Relay 4 join holds Garage Door signal | **A4 empty**; A2=`Generic_Relay_Control_(x1)_(cm)_A2` (driven by the card Port-04 device); A3 empty; Port-02/03 modules have no signals | Yes – A4 check FAILS (B2-3/B2-1) | symbol_join symbol=CEN-IO-RY-104 join=A4 | Join Should Show Signal (fails) |
| 13 | Select card, Shift+double-click Fireplace, 2, OK | prefix dialog for the first device | Card full → both go to CP4N; then **one** prefix dialog | Yes | as 9–10 | Open Add Multiple Devices Dialog From Library, Enter Device Quantity 2 |
| 14 | OK in each of 2 dialogs | Fireplace on CP4N Relay 1 and 2 | Only 1 dialog (FAIL as 11). `Slot-05 › Port-01/02: (Generic) Fireplace (1 Maintained Relay)` ✓. **Their modules have no Relay_State; the one signal went to the card join A3** (`…_A3`); CP4N Relays A1..A8 empty | Yes (device placement ✓; dialog count FAILS) | device_on_port parent=`Slot-05: Relays` port=01/02 | Device Should Be On Port; Join Should Be Empty Relays A1 (documents B2-3) |

## New locators
- `io_relay.selected_tree_row`: `//div[contains(@class,'project-workspace-item') and @id='{row_id}']/ancestor::*[contains(@class,'k-selected')][1]` (`.k-selected` is on the tree item wrapper – Playwright read `#solution-explorer-pane .k-selected` innerText = row id).
- Card symbol title = `CEN-IO-RY-104` (`io_relay.symbol_title`).

## New keywords
- Prefix Dialog Count Should Be / Handle All Default Logic Prefix Dialogs (answer while visible, return count).
- Select Tree Row (853_01).

## Mismatches / possible bugs
- **B2-3 (possible bug):** Add Multiple shows **one** prefix dialog per batch (Excel: one per device); only the last-added device gets a signal, on the first empty join of the **selected** card, even if that device is on the CP4N.
- B2-1: card Port-04 device drives card A2.
- M12: "within 1 second" → ≤ 5 s decision (measured ~0.15 s).
- Shift+double-click must hold Shift as a key (existing modifier_click.py does this; confirm in the Robot run).

**Verdict:** Automatable **Yes** (expected FAIL at 11/12/14 = B2-3 findings; placement steps pass) | all 14 steps verified live | existing coverage: Add Multiple dialog itself = CONSIM_6514/6516/6517/6518 (Panes) | effort M

## Test Scenarios

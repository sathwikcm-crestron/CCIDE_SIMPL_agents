# CONSIM_853_31 – Deletion of parent expansion card with child devices attached and undo restoration

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_31 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-3, N-9, N-10, B2-8, **B4-13** new.

| Field | Value |
|---|---|
| Title | Deletion of Parent Expansion Card with Child Devices Attached & Undo Restoration |
| Control system | CP4N + CEN-IO-RY-104 |
| Solution | AGT_853_31 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/DeleteCenIoRy104WithChildUndo_CONSIM_853_31.robot |
| Test data | SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))` (stand-in 2-relay device), prefix `Scr_` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_31 | – | OK | Yes | existing | – |
| S1 | Setup: Crestron source, double-click CEN-IO-RY-104 | card added | `IP-ID-A5: CEN-IO-RY-104` (Port-01..04: ) | Yes | `io_relay.card_row_by_name` | Add Single Device From Library |
| S2 | Setup: Third-Party, drag SCREEN onto card Port-01 | Relays 1–2 | `can-drop`; `Port-01: (Generic) Relay-Controlled Screen …` + `Port-02: BLOCKED`, `S-1 : Generic Relay Control (x2) (cm)`; card A1/A2 = `Scr__A1`/`Scr__A2` | Yes | empty_port_row parent=`IP-ID-A5: CEN-IO-RY-104` | Drop IO Relay Device On Target |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | Right-click card › Delete | card + child removed | menu has Delete (enabled), Insert Device Extender enabled. Dialog **"Delete Device" / "Delete Device: IP-ID-A5: CEN-IO-RY-104?" / "This will remove the following children devices:" / "Port-01: (Generic) Relay-Controlled Screen (2 LOW-voltage relays (up, down))"** YES/CANCEL; YES → card + child gone (0.62 s), Slot-02 shows "drop ethernet device here..." ✓ | Yes | `solution_explorer.hardware.right_click.delete_enabled`; NEW `delete_device_dialog.children_text` `//div[@role='dialog']//*[contains(normalize-space(.),'This will remove the following children devices')]` | Delete Hardware Device (wait 1 s, retry once – B3-13) |
| 3 | Programming | module removed | Programming has no children ✓ | Yes | programming_children | Programming Module Count Should Be 0 |
| 4 | Undo (Ctrl/Cmd+Z) | card + child restored | toolbar Undo (tree focused) **1 click**, 0.73 s → `IP-ID-A5: CEN-IO-RY-104`, child `Port-01: …Screen… *!*`, `Port-02: BLOCKED`; card symbol A1/A2 = `Scr__A1`/`Scr__A2` ✓ | Yes | tool_bar_undo_button | Undo Via Toolbar (click tree row first) |
| 5 | Programming: module + signals restored | restored | **Not restored:** Programming node expanded but empty after Undo; a 2nd Undo did not bring it back (it undid something else; redone). Double-click on the child opened a symbol `Generic Relay Control (x2) (cm)` with `Relay_1_State=Scr__A1`, `Relay_2_State=Scr__A2`, but … | Yes (check fails = finding) | programming_children | Programming Module Count Should Be 1 (Run Keyword And Continue On Failure) |
| 6 | Compile | 0 errors | Make Complete on the child device row (enabled) → Build: "WARNING (LGCMCVT102) Signal "Scr__A1" has no driving source." (+A2), "Compile was successful.", **"SimplModules: 0"** ✗ – the module is really missing | Yes | build output | Compile And Verify Success + check `SimplModules: 1` (NEW optional check) |

## New locators
- `delete_device_dialog.children_text` (above).
- Optional: `build_output.simpl_modules_count` `//div[@id='console-output-id']//*[contains(normalize-space(.),'SimplModules:')]`.

## New keywords
- `Build Output Should Show Module Count    ${n}` (optional, to catch SimplModules: 0).

## Mismatches / possible bugs
- **Bug candidate (B4-13):** Undo of "delete card with child device" restores the card, the child and the card signals, but **not the child's SIMPL module** (Programming empty, build: SimplModules 0, signals without driving source). Note: the build was taken after an extra undo/redo pair during exploration; the empty Programming tree was already seen right after the single Undo.
- Excel Ctrl/Cmd+Z → toolbar Undo (keys not deliverable, N-9).

**Verdict:** Automatable **Yes** | all steps doable; expected FAIL at steps 5–6 = product bug | covered: none | effort M

## Test Scenarios

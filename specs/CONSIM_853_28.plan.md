# CONSIM_853_28 – C3RY-8 and C3RY-16 modular card placement and allocation

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_28 (CP4N + CEN-CI3-3).** Replaces the 2.7076 plan (blocker gone). Shared facts: N-3, N-7, N-11, B2-9, **B4-10** new.

| Field | Value |
|---|---|
| Title | C3RY-8 and C3RY-16 Modular Card Placement and Allocation |
| Control system | CP4N + CEN-CI3-3 card cage (Ethernet) |
| Solution | AGT_853_28 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/C3RYCardRelayAllocation_CONSIM_853_28.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`; SCREEN=`Relay-Controlled Screen (2 LOW-voltage relays (up, down))` (stand-in Motorized Screen); prefixes `C8_FP_`, `C8_Scr_`, `C16_Scr_`, `C8_FP2_` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_28 | – | OK | Yes | existing | Launch, Custom Create SIMPLE Solution |
| S1 | Setup: Crestron source, double-click CEN-CI3-3 (Hardware: CP4N selected) | – | `IP-ID-03: CEN-CI3-3` under Slot-02 with `Slot-01..03: {Empty CEN-CI3-3 Expansion Slot}` (old build: IP-ID-05) | Yes | `#Devices span[id^='DeviceSpec: ']` via search; card row `//div[contains(@class,'project-workspace-item') and @id='IP-ID-03: CEN-CI3-3']` (better `starts-with(@id,'IP-ID-') and contains(@id,': CEN-CI3-3')`) | Select Device Library Source Crestron, Add Single Device From Library |
| S2 | Setup: select `Slot-01: {Empty CEN-CI3-3 Expansion Slot}`, double-click C3RY-8 | card slot 1 | `Slot-01: C3RY-8` with `Port-01..08: ` | Yes | NEW `io_relay.cage_slot_row` `//div[contains(@class,'project-workspace-item') and @id='Slot-0{n}: {name}']` | Select Tree Row + double-click |
| S3 | Setup: select `Slot-02: {Empty …}`, double-click C3RY-16 | card slot 2 | `Slot-02: C3RY-16` with `Port-01..16: ` (2-digit ids, empty = `Port-NN: `; old `Port-NN: Relay` is gone) | Yes | same | same |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | Drag FIREPLACE onto C3RY-8 Relay 1 | green, module | Third-Party; `can-drop`; dialog default `Generic Relay Control (x1) (cm)`; `Port-01: (Generic) Fireplace (1 Maintained Relay)`, `S-1` ✓ | Yes | empty_port_row parent=`Slot-01: C3RY-8` port=01 | Drop IO Relay Device On Target |
| 3 | Drag SCREEN onto C3RY-8 Relay 2 | spans 2–3 | `can-drop`; `Port-02: (Generic) Relay-Controlled Screen …` + `Port-03: BLOCKED`, `S-2 : …(x2)` ✓ | Yes | port=02; BLOCKED row | same, Port Should Be Blocked (NEW or via id) |
| 4 | Drag SCREEN onto C3RY-16 Relay 15 | spans 15–16 | `can-drop`; `Port-15: …Screen…` + `Port-16: BLOCKED`, `S-3` ✓ | Yes | parent=`Slot-02: C3RY-16` port=15 | same |
| 5 | Double-click 1-relay device | C3RY-8 Relay 4 | With `Slot-01: C3RY-8` selected → **C3RY-8 Port-04** ✓ (`S-4`). Also checked: with the C3RY-16 Port-15 device selected (state right after step 4) the next Fireplace went to **C3RY-8 Port-05** (first free port in the cage, not CP4N Slot-05) – undone with 2 toolbar Undo clicks | Yes | device_on_port parent=`Slot-01: C3RY-8` port=04 | Select Tree Row `Slot-01: C3RY-8` (robust), Add IO Relay Device Via Double Click |
| 6 | Compile | 0 errors | Make Complete S-1..S-4 → Build 1.87 s → "Compile was successful.", "SimplModules: 4" ✓ | Yes | build_success | Make All Modules Complete, Compile And Verify Success |

## New locators (Data/xpath.yaml, `io_relay`)
- `cage_slot_row`: `//div[contains(@class,'project-workspace-item') and @id='Slot-0{n}: {name}']` (name = `{Empty CEN-CI3-3 Expansion Slot}` / `C3RY-8` / `C3RY-16`). Note: `Slot-01:` ids repeat (CP4N slots) – scope under the cage: `//div[contains(@id,': CEN-CI3-3')]/ancestor::li[1]//div[…]`.
- Ports: reuse `empty_port_row` / `device_on_port` with parent=`Slot-01: C3RY-8` / `Slot-02: C3RY-16` and 2-digit `port`.

## New keywords
- `Add Crestron Card To Cage Slot    ${card}    ${slot_n}` (select empty cage slot row + double-click library entry).

## Mismatches / possible bugs
- Excel "Relay n" = app `Port-NN: `; stand-in screen (Decision).
- IP-ID is assigned dynamically (03 here) – never hard-code it.

**Verdict:** Automatable **Yes** | all steps verified on CP4N + CEN-CI3-3, expected PASS | covered: none | effort M

## Test Scenarios

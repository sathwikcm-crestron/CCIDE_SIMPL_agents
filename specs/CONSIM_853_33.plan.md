# CONSIM_853_33 – Mid-drag cancellation via Escape key

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_33 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-7, B2-8, **B4-15** new.

| Field | Value |
|---|---|
| Title | Mid-Drag Cancellation via Escape Key (Esc) |
| Control system | CP4N |
| Solution | AGT_853_33 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayDragEscapeCancel_CONSIM_853_33.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_33, Third-Party, expand tree | – | OK | Yes | existing | – |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | Hold FIREPLACE over Relays Port-01 | green border | simulated `DragHoverStart` → `can-drop` ✓ | Yes (simulated) | empty_port_row parent=`Slot-05: Relays` port=01 + `/div` | Start Drag Of IO Relay Device Over Target, Target Border Should Be |
| 3 | Press Esc while holding | drag aborts | Escape via keyboard **and** a dispatched `keydown Escape` on the target: class stays `can-drop` – the app has no Escape handler; Esc cancel is done by the browser's native drag session, which synthetic events cannot create | **No** | – | – |
| 4 | Release over Relay 1 | nothing dropped, border clears | Proxy `DragHoverCancel` (dragleave + dragend, no drop): class cleared (`""`), no dialog ✓. (A synthetic *drop* after Esc would still add the device, because Esc did nothing.) | Proxy only | – | Cancel Drag |
| 5 | Relay 1 / Programming | empty, no dialog, no module | Port-01 empty, Programming empty, Undo stays disabled (no undo entry) ✓ | Yes | empty_port_row, programming_children, `tool_bar_undo_button` class `k-disabled` | Port Should Be Empty, Programming Module Count Should Be 0, Undo Should Be Disabled |

Also tried: a real Playwright mouse drag (mouse down → move → Esc → up) – **no HTML5 drag events at all** in this Electron (no class, nothing added), so a native drag cannot be driven from the test tools; Selenium ActionChains has the same limitation (reason draghover.js exists).

## New locators / keywords
- None (existing `Cancel Drag` = DragHoverCancel).

## Mismatches / possible bugs
- None in the product observed; the Esc behaviour itself is not testable by automation.

**Verdict:** Automatable **No** (not meaningfully) | Esc only acts on a native OS drag session; the proxy (cancel without drop) is already covered by the cancel checks in 853_06/13 and would not prove Esc handling | covered: partly (Cancel Drag in 853 batch-1/3 tests) | effort – (S if the user wants the proxy test)

## Test Scenarios

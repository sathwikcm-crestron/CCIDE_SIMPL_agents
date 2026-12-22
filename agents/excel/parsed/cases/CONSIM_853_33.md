# CONSIM_853_33 – Mid-Drag Cancellation via Escape Key (Esc)

- Setup: Select a 1-Relay device in the Device Library.
- Pre-requisite: Solution open with CP4N; Slot-03 (Relay) empty.
- Purpose: Verify that pressing the Esc key during an active drag-and-drop operation cancels the placement cleanly, clears green drop borders, and creates no modules.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Click and hold a 1-Relay device from the library, dragging it over Slot-03 → Relay 1. | Relay 1 port displays active green drop target border. |
| 3 | While continuing to hold the mouse button, press the Esc key. | Drag operation aborts immediately; cursor reverts to standard pointer. |
| 4 | Release the mouse button over Relay 1. | Nothing is dropped. Green border clears immediately. |
| 5 | Inspect Relay 1 and the Programming Tree. | Relay 1 remains empty. No prefix dialog appears; no SIMPL module is generated. |

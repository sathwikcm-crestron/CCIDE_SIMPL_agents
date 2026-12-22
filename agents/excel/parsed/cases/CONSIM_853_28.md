# CONSIM_853_28 – C3RY-8 and C3RY-16 Modular Card Placement and Allocation

- Setup: Add C3RY-8 (8 relays) into Card Slot 1; add C3RY-16 (16 relays) into Card Slot 2.
- Pre-requisite: Crestron Construct open with a modular control system or card cage supporting 3-Series control cards.
- Purpose: Verify third-party relay device placement, port allocation, and compilation on modular 3-Series relay expansion cards (C3RY-8 and C3RY-16).

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | From the Device Library (Third-Party), drag a 1-Relay device (Fireplace) onto C3RY-8 → Relay 1. | Port highlights green; device drops and creates SIMPL module in Programming. |
| 3 | Drag a 2-Relay device (Motorized Screen) onto C3RY-8 → Relay 2. | Device spans Relay 2 and Relay 3 successfully. |
| 4 | Drag a 2-Relay device (Motorized Screen) onto C3RY-16 → Relay 15. | Device spans Relay 15 and Relay 16 on the 16-port card successfully. |
| 5 | Double-click a 1-Relay device in the library. | Device automatically assigns to the next free port (Relay 4 on C3RY-8). |
| 6 | Compile Solution (F12). | Program compiles cleanly with 0 Errors. |

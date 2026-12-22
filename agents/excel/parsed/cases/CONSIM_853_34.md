# CONSIM_853_34 – Deep Mixed-Action Undo/Redo Stacking

- Setup: Clean CP4N solution.
- Pre-requisite: Solution open with CP4N; Slot-03 and Slot-04 available.
- Purpose: Verify that a multi-step sequence of mixed actions (Add Relay, Add IO, Delete Relay, Add 2-Relay) maintains full synchronization across hardware trees, logic modules, and signal routings through multiple sequential Undos and Redos.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Perform Action 1: Add 1-Relay device to Relay 1. | Device added to Relay 1; Module 1 created. |
| 3 | Perform Action 2: Add Digital IO device to Versiport 1. | Device added to Versiport 1; Module 2 created. |
| 4 | Perform Action 3: Delete 1-Relay device from Relay 1. | Relay 1 freed; Module 1 removed. |
| 5 | Perform Action 4: Add 2-Relay device to Relay 2–3. | Device added to Relay 2–3; Module 3 created. |
| 6 | Press Ctrl+Z / Cmd+Z 4 times sequentially (Undo x4). | System steps backward through each operation in reverse order. After 4 undos, solution returns to clean state (Relay 1, 2, 3 and Versiport 1 are empty; all modules removed). |
| 7 | Press Ctrl+Y / Cmd+Shift+Z 4 times sequentially (Redo x4). | System steps forward through each operation. After 4 redos, Relay 1 is empty, Versiport 1 has Digital IO, and Relay 2–3 has 2-Relay device. |
| 8 | Compile Solution (F12). | Solution compiles cleanly with 0 Errors. |

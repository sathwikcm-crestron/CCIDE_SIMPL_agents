# CONSIM_853_32 – Direct Module Deletion from Programming Node

- Setup: Expand Programming Tree to view the generated module for the Relay 1 device.
- Pre-requisite: Solution open with CP4N; 1-Relay device added to Relay 1 with generated module in Programming.
- Purpose: Verify system integrity when a user deletes an auto-generated SIMPL module directly from the Programming tree rather than deleting the device from the Hardware tree.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | In the Programming Tree, select the generated SIMPL module and press Delete. | System either displays a warning indicating the module is linked to a hardware device or deletes the module and unlinks the hardware port. |
| 3 | Confirm deletion if a confirmation dialog appears. | Module is removed from Programming. |
| 4 | Inspect Slot-03 → Relay 1 in the Hardware Tree. | Relay 1 reflects unlinked/empty status; no corrupted dangling pointer or crash occurs (per CONSIM-7941). |
| 5 | Compile Solution (F12). | Program compiles cleanly with 0 Errors (no missing symbol reference errors). |

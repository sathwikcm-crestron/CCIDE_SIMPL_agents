# CONSIM_853_31 – Deletion of Parent Expansion Card with Child Devices Attached & Undo Restoration

- Setup: Add a 2-relay device to CEN-IO-RY-104 Relays 1–2. Confirm SIMPL module exists in Programming.
- Pre-requisite: Solution open with CP4N and an added CEN-IO-RY-104 card.
- Purpose: Verify that deleting a parent expansion card (CEN-IO-RY-104) automatically cleans up all child relay devices, SIMPL modules, and routed signals, and that Undo (Ctrl+Z / Cmd+Z) restores the card and all child bindings cleanly.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | In the Hardware Tree, right-click the parent CEN-IO-RY-104 card and select Delete. | Card and all child relay devices are removed from Hardware Tree. |
| 3 | Open the Programming Tree and inspect Logic Symbols. | The SIMPL module associated with the child relay device is completely removed. |
| 4 | Press Ctrl+Z (Windows) or Cmd+Z (macOS) to perform Undo. | The CEN-IO-RY-104 card is restored to the Hardware Tree along with its assigned 2-relay child device. |
| 5 | Inspect the Programming Tree. | The SIMPL module and its routed relay signals are fully restored. |
| 6 | Compile Solution (F12). | Program compiles cleanly with 0 Errors. |

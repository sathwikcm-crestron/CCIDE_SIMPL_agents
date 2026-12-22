# CONSIM_853_05 – Interaction - Verify undo and redo restore a device together with its module

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that the existing Project Tree undo and redo treat a Relay device and its module as one action, keep every signal name the same, and that Cancel in the prefix dialog adds nothing.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Motorized Screen and the other Relay and IO devices are listed. |
| 4 | Double-click Fireplace. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 5 | Click OK. | Fireplace appears under Relay 1, and a Fireplace module appears under Programming. |
| 6 | Save the program as `IORelay_Test` | The title bar shows `IORelay_Test` with no unsaved mark. |
| 7 | Open the Fireplace module, and write down every signal name it shows | The module shows its signal names, and the list is written down. |
| 8 | Press the Undo key (Project Tree undo/redo). | Project Tree undo/redo removes Fireplace and its module together. |
| 9 | Press the Redo key (Project Tree undo/redo). | Fireplace is back under Relay 1 with its module. |
| 10 | Open the Fireplace module, and compare each signal name with the written list | Every signal name matches the written list exactly, with none missing. |
| 11 | Drag Motorized Screen and drop it on Relay 2, and click OK in the prefix dialog. | Motorized Screen appears under Relay 2 and Relay 3 with its module. |
| 12 | Select Motorized Screen, and press the DELETE key. | Motorized Screen and its module are removed, and Relay 2 and 3 are empty. |
| 13 | Expand the Programming node. | Only the Fireplace module is listed under Programming. |
| 14 | Press the Undo key (Project Tree undo/redo). | Motorized Screen is back under Relay 2 and Relay 3 with its module. |
| 15 | Drag Garage Door and drop it on Relay 4. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 16 | Click Cancel. | No Garage Door is added, and Relay 4 stays empty. |
| 17 | Expand the Programming node. | The Programming node lists exactly 2 modules: Fireplace and Motorized Screen. |

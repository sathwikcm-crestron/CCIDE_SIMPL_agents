# CONSIM_853_06 – Negative - Verify rejected or cancelled adds create no module and no undo entry

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that a rejected drop and a cancelled prefix dialog leave no device, module or undo entry, and that 8 adds undo and redo in full.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Garage Door and the other Relay and IO devices are listed. |
| 4 | Drag Fireplace and release it on the Ethernet node. | No device is added, and Programming shows no module. |
| 5 | Double-click Fireplace, and click OK in the prefix dialog. | Fireplace appears under Relay 1 with one module under Programming. |
| 6 | Drag Garage Door and drop it on Relay 2. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 7 | Click Cancel. | No Garage Door is added, and no Garage Door module appears. |
| 8 | Press the Undo key once. | The Fireplace on Relay 1 and its module are removed. |
| 9 | Double-click Fireplace eight times, and click OK in each prefix dialog. | Relay 1 to Relay 8 each show one Fireplace with its module. |
| 10 | Press the Undo key eight times. | All 8 Fireplace devices and their modules are removed. |
| 11 | Press the Redo key eight times. | All 8 Fireplace devices and their modules are back. |
| 12 | Select the Fireplace under Relay 8, and press the DELETE key. | Fireplace and its module are removed, and Relay 8 is empty. |
| 13 | Press the Undo key. | Fireplace is back under Relay 8 with its module. |
| 14 | Press the Redo key. | Relay 8 is empty again, and its module is removed. |

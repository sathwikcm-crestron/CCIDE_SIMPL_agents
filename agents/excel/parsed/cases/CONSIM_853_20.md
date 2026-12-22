# CONSIM_853_20 – Interaction - Verify Paste Programming copies between Relay modules and is blocked on an IO module

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that Paste Programming copies signals from one Fireplace module to another after the Overwrite prompt, and is disabled on a Door Sensor module.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Door Sensor and the other Relay and IO devices are listed. |
| 4 | Double-click Fireplace, type `FP_A_` as the prefix, and click OK. | Fireplace appears under Relay 1 with signals starting `FP_A_`. |
| 5 | Double-click Fireplace, type `FP_B_` as the prefix, and click OK. | Fireplace appears under Relay 2 with signals starting `FP_B_`. |
| 6 | Double-click Door Sensor, and click OK in the prefix dialog. | Door Sensor appears under Versiport 1 with its module. |
| 7 | Select the `FP_A_` Fireplace module, and press Ctrl+C (Cmd+C on macOS). | The `FP_A_` module is copied to the clipboard. |
| 8 | Right-click the Door Sensor module (Paste Programming). | The Paste Programming option is disabled for the Door Sensor module. |
| 9 | Right-click the `FP_B_` Fireplace module, and choose Paste Programming. | An Overwrite? prompt asks to replace the existing programming. |
| 10 | Click Yes in the Overwrite? prompt (Paste Programming). | The `FP_B_` module now shows the same `FP_A_` signals. |
| 11 | Open the CP4N Relays slot symbol in the detail view. | Relay 1 and Relay 2 joins both show `FP_A_` signals. |
| 12 | Right-click the Door Sensor module again, and look at Paste Programming. | Paste Programming is still disabled, and the Door Sensor signals are unchanged. |

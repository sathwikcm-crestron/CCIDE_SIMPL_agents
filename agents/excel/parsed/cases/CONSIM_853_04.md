# CONSIM_853_04 – Negative - Verify multi-relay limits and that delete leaves no stray signals

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that a 2-relay device is refused with one free port and accepted with exactly two, and that deletes keep shared signals.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Motorized Screen and the other Relay and IO devices are listed. |
| 4 | Double-click Fireplace seven times, type `Shared_` as the prefix, and click OK each time. | Relay 1 to Relay 7 each show one Fireplace. |
| 5 | Drag Motorized Screen over Relay 8. | A red border shows, because only one relay port is free. |
| 6 | Release the mouse on Relay 8. | No device is added, and Relay 8 stays empty. |
| 7 | Select the Fireplace under Relay 7, and press the DELETE key. | Fireplace is removed, and Relay 7 is empty. |
| 8 | Drag Motorized Screen over Relay 7. | A green border shows, because Relay 7 and Relay 8 are free. |
| 9 | Release the mouse on Relay 7, and click OK in the prefix dialog. | Motorized Screen appears under both Relay 7 and Relay 8. |
| 10 | Select the Fireplace under Relay 1, and press the DELETE key. | Fireplace is removed, and Relay 1 is empty. |
| 11 | Select the Fireplace under Relay 2, and press the DELETE key. | Fireplace is removed, and Relay 2 is empty. |
| 12 | Open the module of the Fireplace on Relay 3. | The `Shared_` signal is still on the Relay 3 module. |
| 13 | Right-click the Fireplace under Relay 3, and choose Delete. | Relay 3 is empty, and its module is removed, the same as with the DELETE key. |
| 14 | Expand the Programming node. | The Programming node lists 3 Fireplace modules and 1 Motorized Screen module. |
| 15 | Try three other drop orders: drop Motorized Screen on Relay 1, on Relay 2, and on the Relays slot node, and note anything unexpected | Only drops that leave two free ports next to each other add a Motorized Screen. |

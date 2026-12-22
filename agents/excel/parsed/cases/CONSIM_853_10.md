# CONSIM_853_10 – Negative - Verify the CEN-IO-RY-104 refuses IO devices and refuses drops when full

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that the CEN-IO-RY-104 refuses a Digital IO device, routes a signal to its highest relay join, adds that device within 1 second, and refuses drops once full.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, with the Crestron source selected, double-click CEN-IO-RY-104. | CEN-IO-RY-104 appears under the Ethernet node with Relay 1 to Relay 4. |
| 4 | In the Device Library, select the Third-Party source. | Fireplace, Door Sensor and the other Relay and IO devices are listed. |
| 5 | Drag Door Sensor over Relay 1 of the CEN-IO-RY-104 | A red border shows over Relay 1 of the CEN-IO-RY-104. |
| 6 | Release the mouse on Relay 1. | No device is added, and Relay 1 stays empty. |
| 7 | Open the CEN-IO-RY-104 symbol in the detail view | The symbol shows all 4 relay joins, and none shows a signal. |
| 8 | Drag Fireplace and drop it on Relay 4 of the CEN-IO-RY-104. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 9 | Click OK, and time how long until Fireplace shows. | Fireplace appears under Relay 4 within 1 second. |
| 10 | Open the CEN-IO-RY-104 symbol in the detail view | The Relay 4 join holds the Fireplace module signal, and the symbol still shows 4 joins. |
| 11 | Drag Fireplace onto the CEN-IO-RY-104 node three times, and click OK in each prefix dialog. | Relay 1, 2 and 3 of the CEN-IO-RY-104 each show one Fireplace. |
| 12 | Drag Garage Door over the CEN-IO-RY-104 node. | A red border shows over the full CEN-IO-RY-104 node. |
| 13 | Release the mouse on the CEN-IO-RY-104 node | No device is added, and the card still shows 4 Fireplace devices. |
| 14 | Select the Fireplace under Relay 2 of the CEN-IO-RY-104, and press the DELETE key. | Fireplace is removed, and only Relay 2 is free. |
| 15 | Drag Motorized Screen over Relay 2 of the CEN-IO-RY-104. | A red border shows, because Relay 3 is already used. |
| 16 | Release the mouse on Relay 2 of the CEN-IO-RY-104 | No device is added, and Relay 2 stays empty. |

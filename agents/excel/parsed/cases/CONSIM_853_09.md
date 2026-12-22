# CONSIM_853_09 – Interaction - Verify Add Multiple places Relay devices on the CEN-IO-RY-104 with one prefix dialog each

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that the existing Add Multiple feature fills the CEN-IO-RY-104 relay ports, shows one prefix dialog per device, and moves extra devices to the CP4N.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, with the Crestron source selected, double-click CEN-IO-RY-104. | CEN-IO-RY-104 appears under the Ethernet node with Relay 1 to Relay 4. |
| 4 | In the Device Library, select the Third-Party source. | Fireplace, Garage Door and the other Relay and IO devices are listed. |
| 5 | Drag Fireplace and drop it on Relay 1 of the CEN-IO-RY-104. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 6 | Click OK, and time how long until Fireplace shows in the tree | Fireplace appears under Relay 1 of the CEN-IO-RY-104 within 1 second. |
| 7 | Open the CEN-IO-RY-104 symbol in the detail view. | The Relay 1 join shows the Fireplace module signal. |
| 8 | Select the CEN-IO-RY-104 node in the Project Tree. | The CEN-IO-RY-104 node is highlighted as selected. |
| 9 | Hold Shift and double-click Garage Door (Add Multiple (Shift+Double-Click)). | The Add Multiple dialog asks for the number of devices. |
| 10 | Enter 3, and click OK. | The Enter Default Logic Signal Prefix dialog opens for the first device. |
| 11 | Click OK in each of the 3 prefix dialogs. | Garage Door appears under Relay 2, 3 and 4 of the CEN-IO-RY-104. |
| 12 | Open the CEN-IO-RY-104 symbol in the detail view. | The Relay 4 join is shown and holds a Garage Door module signal. |
| 13 | Select the CEN-IO-RY-104 node, hold Shift and double-click Fireplace, enter 2, and click OK (Add Multiple (Shift+Double-Click)). | The Enter Default Logic Signal Prefix dialog opens for the first device. |
| 14 | Click OK in each of the 2 prefix dialogs. | Fireplace appears under Relay 1 and Relay 2 of the CP4N Relays slot. |

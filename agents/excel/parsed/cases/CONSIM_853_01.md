# CONSIM_853_01 – Verify double-click and card drops use the first free relay port across cards

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that Relay devices fill the first free relay port, move to the next card when one is full, and show the same no-slot message as other devices.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, with the Crestron source selected, double-click CEN-IO-RY-104. | CEN-IO-RY-104 appears under the Ethernet node with Relay 1 to Relay 4. |
| 4 | In the Device Library, select the Third-Party source. | Fireplace, Garage Door and the other Relay and IO devices are listed. |
| 5 | Double-click Fireplace (1 Maintained Relay). | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 6 | Click OK. | Fireplace appears under Relay 1 of the CP4N Relays slot. |
| 7 | Drag Garage Door (1 Momentary Relay) and drop it on Relay 3 of the CP4N Relays slot. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 8 | Click OK. | Garage Door appears under Relay 3, and Relay 2 stays empty. |
| 9 | Drag Fireplace and drop it on the CP4N Relays slot node, not on a port. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 10 | Click OK. | The new Fireplace appears under Relay 2, the first free relay port. |
| 11 | With Relay 1 Free and Relay 2 Occupied, double-click Motorized Screen (2-Relay device). | System automatically skips the single gap at Relay 1 and assigns Motorized Screen to the first available contiguous pair (Relay 3 and Relay 4). |
| 12 | Double-click Fireplace five times, and click OK in each prefix dialog. | Relay 4 to Relay 8 of the CP4N each show one Fireplace. |
| 13 | Double-click Fireplace, and click OK in the prefix dialog. | The new Fireplace appears under Relay 1 of the CEN-IO-RY-104. |
| 14 | Double-click Fireplace three times, and click OK in each prefix dialog. | Relay 2 to Relay 4 of the CEN-IO-RY-104 each show one Fireplace. |
| 15 | Click the Hardware node and look at all relay ports. | All 12 relay ports show one device each, and none is empty. |
| 16 | Double-click Fireplace once more (Add Devices — double-click and no-slot message). | The Add Devices message "No available IO slots are available for this device" is shown. |
| 17 | Double-click Garage Door (Add Devices — double-click and no-slot message) | The same message "No available IO slots are available for this device" is shown for Garage Door. |

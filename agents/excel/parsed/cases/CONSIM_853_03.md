# CONSIM_853_03 – Verify delete removes Relay devices, modules and signals but keeps shared signals

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that the existing Delete actions remove a Relay device with its module and signals, free every port of a multi-relay device, keep a shared signal on other modules, and refuse a 2-relay device when only ports that are not next to each other are free.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Motorized Screen and the other Relay and IO devices are listed. |
| 4 | Drag Motorized Screen and drop it on Relay 1. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 5 | Click OK. | Motorized Screen appears under both Relay 1 and Relay 2. |
| 6 | Double-click Fireplace, type `Shared_` as the prefix, and click OK. | Fireplace appears under Relay 3 with signals that start with `Shared_`. |
| 7 | Double-click Fireplace, type `Shared_` as the prefix, and click OK. | Fireplace appears under Relay 4 with the same `Shared_` signal names. |
| 8 | Expand the Programming node. | The Programming node lists 3 modules: one Motorized Screen and two Fireplace. |
| 9 | Open the module of the Fireplace on Relay 3. | The module shows the same `Shared_` signal as the Relay 4 module. |
| 10 | Select the Fireplace under Relay 3, and press the DELETE key (existing Delete device feature). | Fireplace and its module are removed, and Relay 3 is empty. |
| 11 | Open the CP4N Relays slot symbol in the detail view | The Relay 3 join shows no signal, and Relay 4 still shows its signal. |
| 12 | Open the module of the Fireplace on Relay 4. | The `Shared_` signal is still on the Relay 4 module. |
| 13 | Expand the Programming node. | Only the Fireplace module for Relay 4 is listed. |
| 14 | Drag Fireplace and drop it on Relay 2, and click OK in the prefix dialog | Fireplace appears under Relay 2, and Relay 1 and Relay 3 stay empty. |
| 15 | Drag Fireplace onto Relay 5, 6, 7 and 8 one at a time, and click OK in each prefix dialog | Relay 5 to Relay 8 each show one Fireplace, and only Relay 1 and Relay 3 are free. |
| 16 | Move the mouse over Relay 3 | A red border shows, because Relay 4 is already used. |
| 17 | Release the mouse on Relay 3 | No device is added, and Relay 1 and Relay 3 stay empty. |

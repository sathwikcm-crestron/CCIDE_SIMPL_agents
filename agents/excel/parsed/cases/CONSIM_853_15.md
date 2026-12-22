# CONSIM_853_15 – Interaction - Verify the signal prefix names signals and survives undo and redo

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that the typed or default prefix starts every generated signal name, and that the existing undo and redo keep that prefix.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Garage Door and the other Relay and IO devices are listed. |
| 4 | Double-click Fireplace. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 5 | Replace the prefix with `Lounge_FP_`. | The prefix box shows `Lounge_FP_` with no error message. |
| 6 | Click OK. | Fireplace appears under Relay 1 of the CP4N Relays slot. |
| 7 | Open the Fireplace module under Programming. | Every generated signal name starts with `Lounge_FP_`. |
| 8 | Press the Undo key (Project Tree undo/redo). | Project Tree undo/redo removes Fireplace, its module and the `Lounge_FP_` signals. |
| 9 | Press the Redo key (Project Tree undo/redo). | Fireplace is back with signals that start with `Lounge_FP_`. |
| 10 | Double-click Garage Door. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 11 | Click OK without changing the prefix. | Garage Door signals start with the default prefix shown in the dialog. |
| 12 | Drag another instance of the Fireplace device and drop it onto Relay 2. Click OK to accept the default prefix. | Fireplace appears under Relay 2. The second module is instantiated under Programming with an automatically disambiguated symbol and signal instance without colliding with Relay 1. |
| 13 | Double-click Fireplace, and replace the prefix with `Lounge_FP_`. | The prefix box shows `Lounge_FP_` with no error message. |
| 14 | Click OK. | Fireplace appears under Relay 3 of the CP4N Relays slot. |
| 15 | Open the Fireplace module for Relay 3. | It uses the same `Lounge_FP_` signal as the Relay 1 module, with no prompt. |

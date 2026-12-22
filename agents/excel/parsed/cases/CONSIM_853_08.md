# CONSIM_853_08 – Negative - Verify rejected drops route no signals and full relay ports compile

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that a rejected drop puts no signal on a card symbol, and that a program with all 8 relay ports used compiles.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Door Sensor and the other Relay and IO devices are listed. |
| 4 | Drag Fireplace and release it on Versiport 1. | No device is added, and Versiport 1 stays empty. |
| 5 | Open the CP4N Versiports slot symbol in the detail view. | No join on the Versiports symbol shows a signal. |
| 6 | Double-click Fireplace, and click OK in the prefix dialog. | Fireplace appears under Relay 1 of the CP4N Relays slot. |
| 7 | Expand the Programming node. | The Fireplace module shows no incomplete sign. |
| 8 | Look in the Programming node for a logic symbol named Fireplace. | No Fireplace logic symbol is listed, only its module. |
| 9 | Double-click Fireplace seven times, and click OK in each prefix dialog. | Relay 2 to Relay 8 each show one Fireplace. |
| 10 | Open the CP4N Relays slot symbol in the detail view. | Relay 1 and Relay 8 joins each show a Fireplace module signal. |
| 11 | Press F12 to compile the program. | The program compiles successfully with 0 Errors (warnings related to unlinked reference joins do not fail the build). |
| 12 | Open each Fireplace module, and compare its signal to the Relays symbol joins. | Each module signal matches exactly one relay join from Relay 1 to 8. |

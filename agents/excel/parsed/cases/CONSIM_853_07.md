# CONSIM_853_07 – Verify module signals route to card symbol joins and the program compiles

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that added devices route their module signals to the card symbol joins, replace a typed signal on that join, and compile with the existing compiler.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | Open the CP4N Relays slot symbol in the detail view | The Relays symbol shows all 8 relay joins, Relay 1 to Relay 8, with no signals. |
| 4 | Type `Manual_Sig` on the Relay 1 join, and press Enter. | The Relay 1 join shows the signal `Manual_Sig`. |
| 5 | In the Device Library, select the Third-Party source. | Fireplace, Door Sensor and the other Relay and IO devices are listed. |
| 6 | Double-click Fireplace, and click OK in the prefix dialog. | Fireplace appears under Relay 1 of the CP4N Relays slot. |
| 7 | Open the CP4N Relays slot symbol in the detail view. | The Relay 1 join shows the Fireplace module signal instead of `Manual_Sig`. |
| 8 | Expand the Programming node and look for a Fireplace symbol. | Only the Fireplace module is listed, with no separate Fireplace symbol. |
| 9 | Drag Door Sensor and drop it on Versiport 1, and click OK in the prefix dialog. | Door Sensor appears under Versiport 1 of the CP4N. |
| 10 | Open the CP4N Versiports slot symbol in the detail view. | Digital input 1 shows the Door Sensor module signal.Inspect Analog Input 1 [an_in1]; verify the analog device's signal routes to [an_in1] while digital pins remain unassigned |
| 11 | Drag Fireplace and drop it on Relay 8. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 12 | Click OK. | Fireplace appears under Relay 8 of the CP4N Relays slot. |
| 13 | Open the CP4N Relays slot symbol in the detail view | The Relay 8 join holds the new Fireplace module signal, and the symbol still shows 8 joins. |
| 14 | Expand the Programming node. | The Programming node lists 3 modules with no incomplete sign. |
| 15 | Save the program. | The program saves, and the title bar shows no unsaved mark. |
| 16 | Press F12 to compile the program (Compile SIMPL modules). | The program compiles successfully with 0 Errors (warnings related to unlinked reference joins do not fail the build). |
| 17 | Select the Fireplace under Relay 8, and press the DELETE key. | Fireplace and its module are removed, and Relay 8 is empty. |
| 18 | Press F12 to compile the program again (Compile SIMPL modules). | The compile finishes again with no errors in the compile output. |

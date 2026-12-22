# CONSIM_853_21 – Interaction - Verify Duplicate Device Programming copies Relay devices between CEN-IO-RY-104 cards

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that Duplicate Device Programming copies Relay devices and modules to an empty and to a populated CEN-IO-RY-104, keeps the source unchanged, and is disabled for a CEN-IO-DIGIN-104.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | With the Crestron source selected, double-click CEN-IO-RY-104 three times and CEN-IO-DIGIN-104 once. | Three CEN-IO-RY-104 (A, B, C) and one CEN-IO-DIGIN-104 appear under Ethernet. |
| 4 | Select the Third-Party source, drag Fireplace onto Relay 1 of A, and click OK in the prefix dialog. | Fireplace appears under Relay 1 of A with its module. |
| 5 | Drag Garage Door onto Relay 2 of A, and click OK in the prefix dialog. | Garage Door appears under Relay 2 of A with its module. |
| 6 | Drag Motorized Screen onto Relay 3 of C, and click OK in the prefix dialog. | Motorized Screen appears under Relay 3 and 4 of C. |
| 7 | Select A, and press Ctrl+C (Cmd+C on macOS). | A is copied to the clipboard. |
| 8 | Right-click the CEN-IO-DIGIN-104. | Duplicate Device Programming is disabled for the CEN-IO-DIGIN-104. |
| 9 | Right-click B, and choose Duplicate Device Programming. | The signal naming options dialog opens for the pasted programming. |
| 10 | Click OK in the signal naming dialog (Duplicate Device Programming). | B shows Fireplace on Relay 1 and Garage Door on Relay 2. |
| 11 | Expand the Programming node. | Two new modules for B appear next to the two modules for A. |
| 12 | Right-click C, and choose Duplicate Device Programming. | A warning lists Motorized Screen as a child device that will be removed. |
| 13 | Click Proceed in the warning. | The signal naming options dialog opens for the pasted programming. |
| 14 | Click OK in the signal naming dialog (Duplicate Device Programming). | C shows Fireplace on Relay 1 and Garage Door on Relay 2, and no Motorized Screen. |
| 15 | Expand the Programming node (QF-033). | No Motorized Screen module is listed for C. |
| 16 | Open the C symbol in the detail view (QF-033). | Relay 3 and Relay 4 joins on C show no signals. |
| 17 | Expand A (Duplicate Device Programming source). | A still shows Fireplace on Relay 1 and Garage Door on Relay 2. |
| 18 | Open the A symbol in the detail view (Duplicate Device Programming source). | Relay 1 and Relay 2 joins on A keep their original signals. |

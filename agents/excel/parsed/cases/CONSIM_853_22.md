# CONSIM_853_22 – Interaction - Verify all prefix and suffix keys work on a generated Relay signal

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that each of the 12 prefix and suffix keys changes the name of a signal generated for a Relay device.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In Options, SIMPL Plugin, Program Editing, Signal Prefix/Suffix Setup, enter the 5 suffix and 5 prefix values from Test Data, and click OK. | The Options dialog closes with the 10 values saved. |
| 4 | In the Device Library, select the Third-Party source, double-click Fireplace, type `Lamp_` as the prefix, and click OK. | Fireplace appears under Relay 1 with signals starting `Lamp_`. |
| 5 | Open the CP4N Relays slot symbol in the detail view. | The Relay 1 join shows a signal that starts with `Lamp_`. |
| 6 | Select the signal on the Relay 1 join. | The Relay 1 join signal is highlighted as selected. |
| 7 | Press Alt+1 for suffix slot 1 (Signal prefix and suffix keys (Alt+1 to Alt+6, Alt+Shift+1 to Alt+Shift+6)). | The signal name now ends with `_S1`. |
| 8 | Press Alt+2 (suffix slot 2). | The signal name now ends with `_S1_S2`. |
| 9 | Press Alt+3 (suffix slot 3). | The signal name now ends with `_S1_S2_S3`. |
| 10 | Press Alt+4 (suffix slot 4). | The signal name now ends with `_S1_S2_S3_S4`. |
| 11 | Press Alt+5 (suffix slot 5). | The signal name now ends with `_S1_S2_S3_S4_S5`. |
| 12 | Press Alt+6, type `_S6` in the Add Suffix prompt, and click OK. | The signal name now ends with `_S5_S6`. |
| 13 | Press Alt+Shift+1 (prefix slot 1). | The signal name now starts with `P1_Lamp_`. |
| 14 | Press Alt+Shift+2 (prefix slot 2). | The signal name now starts with `P2_P1_Lamp_`. |
| 15 | Press Alt+Shift+3 (prefix slot 3). | The signal name now starts with `P3_P2_P1_Lamp_`. |
| 16 | Press Alt+Shift+4 (prefix slot 4). | The signal name now starts with `P4_P3_P2_P1_Lamp_`. |
| 17 | Press Alt+Shift+5 (prefix slot 5). | The signal name now starts with `P5_P4_P3_P2_P1_Lamp_`. |
| 18 | Press Alt+Shift+6, type `P6_` in the Add Prefix prompt, and click OK. | The signal name now starts with `P6_P5_P4_P3_P2_P1_Lamp_`. |

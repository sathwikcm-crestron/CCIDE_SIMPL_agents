# CONSIM_853_23 – Interaction - Verify auto increment and decrement use a generated Relay signal

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that Auto Increment First, Auto Increment Last, Auto Decrement First and Auto Decrement Last build new signals from a Relay device signal, on one join and on several joins selected with Shift+Down.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source, double-click Fireplace, type `Rm5_Lt5_` as the prefix, and click OK. | Fireplace appears under Relay 1 with signals starting `Rm5_Lt5_`. |
| 4 | Open the CP4N Relays slot symbol in the detail view. | The Relay 1 join shows a signal that starts with `Rm5_Lt5_`. |
| 5 | Select the empty Relay 2 join directly below Relay 1 (QF-034). | Only the Relay 2 join is highlighted as selected. |
| 6 | Press F4 for Auto Increment Last (Auto increment and decrement) (QF-034). | Auto increment and decrement puts a signal starting `Rm5_Lt6_` on Relay 2. |
| 7 | Select the empty Relay 3 join directly below Relay 2 (QF-035). | Only the Relay 3 join is highlighted as selected. |
| 8 | Press Shift+F4 for Auto Increment First (Auto increment and decrement) (QF-035). | Auto increment and decrement puts a signal starting `Rm6_Lt6_` on Relay 3, built from Relay 2. |
| 9 | Select the empty Relay 4 join directly below Relay 3 (QF-035). | Only the Relay 4 join is highlighted as selected. |
| 10 | Press F11, or Option+F11 on macOS, for Auto Decrement Last (Auto increment and decrement) (QF-035). | Auto increment and decrement puts a signal starting `Rm6_Lt5_` on Relay 4, built from Relay 3. |
| 11 | Select the empty Relay 5 join directly below Relay 4 (QF-035). | Only the Relay 5 join is highlighted as selected. |
| 12 | Press Shift+F11 for Auto Decrement First (Auto increment and decrement) (QF-035). | Auto increment and decrement puts a signal starting `Rm5_Lt5_` on Relay 5, built from Relay 4. |
| 13 | Select the empty Relay 6 join directly below Relay 5 (QF-034). | Only the Relay 6 join is highlighted as selected. |
| 14 | Press Shift+Down twice (QF-034). | Relay 6, Relay 7 and Relay 8 joins are all selected. |
| 15 | Press F4 (Auto increment and decrement) (QF-034). | Relay 6, 7 and 8 show signals starting `Rm5_Lt6_`, `Rm5_Lt7_` and `Rm5_Lt8_`, built from Relay 5. |
| 16 | Press Shift+F4 with Relay 6 to 8 still selected (Auto increment and decrement) (QF-034). | Relay 6, 7 and 8 now show signals starting `Rm6_Lt5_`, `Rm7_Lt5_` and `Rm8_Lt5_`. |
| 17 | Press F11, or Option+F11 on macOS, with Relay 6 to 8 still selected (Auto increment and decrement) (QF-034). | Relay 6, 7 and 8 now show signals starting `Rm5_Lt4_`, `Rm5_Lt3_` and `Rm5_Lt2_`. |
| 18 | Press Shift+F11 with Relay 6 to 8 still selected (Auto increment and decrement) (QF-034). | Relay 6, 7 and 8 now show signals starting `Rm4_Lt5_`, `Rm3_Lt5_` and `Rm2_Lt5_`. |

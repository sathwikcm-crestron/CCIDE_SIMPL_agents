# CONSIM_853_11 – Verify the Third-Party list shows Relay and IO devices with the Default Device icon

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that the existing Device Library source filter lists the Relay and IO devices only under Third-Party, and each type adds with the Default Device icon.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Crestron source (Device Library Third-Party filter). | Crestron devices are listed, and Fireplace is not listed. |
| 4 | Select the Third-Party source (Device Library Third-Party filter). | All six Relay and IO devices from the test data are listed. |
| 5 | Look at the icon of each of the six devices in the list. | Each of the six devices shows the Default Device icon. |
| 6 | Drag Fireplace and drop it on Relay 1. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 7 | Click OK. | Fireplace appears under Relay 1 with the Default Device icon. |
| 8 | Double-click Motion Detector. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 9 | Click OK. | Motion Detector appears under Versiport 1 with the Default Device icon. |
| 10 | Double-click Temperature Sensor. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 11 | Click OK. | Temperature Sensor appears under Versiport 2 with the Default Device icon. |
| 12 | Drag Motorized Screen and drop it on Relay 2, and click OK in the prefix dialog. | Motorized Screen appears under Relay 2 and Relay 3. |
| 13 | Look at the icons under Relay 2 and Relay 3. | Both ports show the Default Device icon for Motorized Screen. |
| 14 | Select the Crestron source again (Device Library Third-Party filter). | The six Relay and IO devices are no longer listed. |

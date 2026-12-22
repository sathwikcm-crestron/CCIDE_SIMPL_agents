# CONSIM_853_16 – Negative - Verify the signal prefix refuses spaces and special characters

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that a prefix with a space or a special character shows an inline error and disables OK, and that letters, digits and underscores are accepted.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Garage Door and the other Relay and IO devices are listed. |
| 4 | Double-click Fireplace. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 5 | Replace the prefix with `Lounge FP`. | An inline error shows below the box, and OK is disabled. |
| 6 | Replace the prefix with `Lounge#FP`. | An inline error shows below the box, and OK is disabled. |
| 7 | Replace the prefix with `Lounge_FP_9`. | The inline error goes away, and OK is enabled. |
| 8 | Click OK. | Fireplace appears under Relay 1 of the CP4N Relays slot. |
| 9 | Open the Fireplace module under Programming. | Every generated signal name starts with `Lounge_FP_9`. |
| 10 | Double-click Garage Door. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 11 | Replace the prefix with `LoungeFP`. | No error shows, and OK is enabled. |
| 12 | Click OK. | Garage Door appears under Relay 2 with signals starting `LoungeFP`. |

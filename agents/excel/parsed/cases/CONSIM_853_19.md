# CONSIM_853_19 – Interaction - Verify Paste Special makes incremented copies of a Relay device module

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that Paste Special on the module added with a Relay device makes copies with incremented signal names and leaves the relay join unchanged.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Door Sensor and the other Relay and IO devices are listed. |
| 4 | Double-click Fireplace. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 5 | Replace the prefix with `Zone1_FP_`, and click OK. | Fireplace appears under Relay 1 with signals that start with `Zone1_FP_`. |
| 6 | Open the Fireplace module under Programming. | The module signals start with `Zone1_FP_`. |
| 7 | Select the Fireplace module, and press Ctrl+C (Cmd+C on macOS). | The module is copied to the clipboard. |
| 8 | Select the Programming node. | The Programming node is highlighted as selected. |
| 9 | Press Ctrl+Shift+V to open Paste Special. | The Paste Special dialog opens with Number of Copies at the top. |
| 10 | Enter 2 copies, choose Increment Last Numeric Component, and keep Increment Signal Names checked (Paste Special). | The dialog shows 2 copies and Increment Last selected. |
| 11 | Click OK in the Paste Special dialog. | Two module copies appear, with signals starting `Zone2_FP_` and `Zone3_FP_`. |
| 12 | Open the CP4N Relays slot symbol in the detail view. | The Relay 1 join still shows the original `Zone1_FP_` signal. |

# CONSIM_853_18 – Interaction - Verify copy, cut and paste work on a Relay device module but not on the device

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that Copy, Cut and Paste act on the module added with a Relay device, and that Copy, Cut and Paste are all disabled for the Relay device itself.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | Under the Programming node, add a folder named `Relay_Folder` with Alt+S. | The folder `Relay_Folder` appears under the Programming node. |
| 4 | In the Device Library, select the Third-Party source, double-click Fireplace, and click OK in the prefix dialog. | Fireplace appears under Relay 1, and its module appears under Programming. |
| 5 | Right-click the Fireplace device under Relay 1 (Copy, Cut and Paste) | Copy, Cut and Paste are all disabled in the menu for the device. |
| 6 | Close the menu, and open the Edit menu with the Fireplace device still selected | The Edit menu Copy, Cut and Paste options are all disabled for the device. |
| 7 | Select the Fireplace module under Programming, and press the Copy key (Copy, Cut and Paste). | The module is copied, and the Paste option becomes enabled. |
| 8 | Select the `Relay_Folder` folder, and press the Paste key (Copy, Cut and Paste). | A copy of the Fireplace module appears as the last item in `Relay_Folder`. |
| 9 | Expand the CP4N Relays slot. | Relay 1 still shows one Fireplace, and no new device was added. |
| 10 | Select the copied module in `Relay_Folder`, and press the Cut key (Copy, Cut and Paste). | The copied module shows a dashed border to mark the cut. |
| 11 | Select the Programming node, and press the Paste key (Copy, Cut and Paste). | The cut module moves out of `Relay_Folder` to the Programming node. |
| 12 | Expand `Relay_Folder`. | `Relay_Folder` is empty, and the original module is still listed. |
| 13 | Select the Fireplace device under Relay 1, and press the DELETE key. | Fireplace and its original module are removed, and the pasted copy stays. |

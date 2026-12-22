# CONSIM_853_17 – Performance & UI Responsiveness — Single & Multi-Relay/IO Operations Under Empty and 16-Device Full Load

- Setup: Launch Crestron Construct.
Create a new Construct SIMPL program selecting the CP4N 4-Series control system; fill in all required project fields and click Create.
- Pre-requisite: Crestron Construct is installed and launches without errors.
The target SDK contains third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor (Digital IO), Temperature Sensor (Analog IO), and Motion Detector.
- Purpose: Verify that Crestron Construct remains completely responsive (no UI freezing, hang, or memory leak) across the full lifecycle of Relay and IO devices—including drag borders, custom signal prefixing, card-level auto-allocation, full-capacity rejection, 2-relay port spanning, and undo/redo—both on an empty solution and under maximum 16-device onboard capacity (Stress16Devices).

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | In the Device Library, select the Third-Party source filter. | Third-party Relay and IO devices (Fireplace, Garage Door, Motorized Screen, Door Sensor, Temperature Sensor) are listed with Default Device icons. |
| 3 | Drag Fireplace over Slot-03 → Relay 1 and hold without releasing. | A green border highlights Relay 1. |
| 4 | Move the dragged cursor over the Ethernet node and COM slot without releasing. | A red border displays over both Ethernet and COM nodes (invalid targets). |
| 5 | Release the mouse on the Ethernet node. | Drop is cancelled. No device is added, and the hardware tree remains unchanged. |
| 6 | Double-click Fireplace (1 Maintained Relay). In the "Enter Default Logic Signal Prefix" dialog, click Cancel. | Dialog closes immediately. No device is added to Relay 1; no module is generated in Programming. |
| 7 | Drag Fireplace and drop it onto Relay 1. In the prefix dialog, replace the default prefix with Perf_ and click OK. | Fireplace appears under Relay 1 smoothly without UI freezing. Its SIMPL module is created with signals prefixed with Perf_. |
| 8 | Press Ctrl+Z (Windows) or Cmd+Z (macOS) to trigger Undo. | Fireplace and its generated module are removed together in a single undo step. Relay 1 is empty. |
| 9 | Double-click Fireplace and accept the default prefix dialog. | Fireplace is added to Relay 1 smoothly without UI freezing; module is instantiated. |
| 10 | Drag Garage Door from the library and drop it onto the CP4N Relays slot header node (not on an individual port). Click OK in the prefix dialog. | System automatically selects the first available port; Garage Door is assigned to Relay 2 without UI lag. |
| 11 | Double-click Fireplace 5 times in succession, clicking OK in each prefix dialog to populate Relays 3 through 7. | Relays 3, 4, 5, 6, and 7 each populate with a Fireplace device smoothly without UI degradation. |
| 12 | Double-click Fireplace to allocate Relay 8 (the 8th relay port). In the prefix dialog, replace the prefix with Stress_ and click OK. | Fireplace appears under Relay 8 without UI latency. Opening the Relay 8 module confirms all signals begin with Stress_. All 8 Relay ports are now occupied. |
| 13 | Double-click Door Sensor 8 times in succession, clicking OK in each prefix dialog. | Versiports 1 through 8 under Slot-04 each populate with a Door Sensor device. The solution now holds exactly 16 devices (8 Relays + 8 Versiports). |
| 14 | Drag Garage Door over Relay 4 (occupied port). | A red border displays over Relay 4. Releasing the mouse rejects the drop; Relay 4 retains its existing device. |
| 15 | Drag Temperature Sensor over the full Versiports slot header node. | A red border displays over the Versiports header. Releasing the mouse rejects the drop. |
| 16 | Drag Garage Door over the CP4N COM slot and Relays slot header node. | A red border displays over both full/invalid slot nodes. Drops are rejected. |
| 17 | Double-click Fireplace in the Device Library (attempting to add a 17th device when all 16 ports are full). | Device is not added. An exact error dialog appears: "No available IO slots are available for this device". |
| 18 | Click OK to dismiss the dialog. | Dialog closes cleanly; project tree remains stable at 16 devices without UI freezing. |
| 19 | In the Hardware Tree, select Door Sensor under Versiport 8 and press the DELETE key. | Door Sensor and its SIMPL module are removed immediately; Versiport 8 becomes empty. |
| 20 | Press Ctrl+Z / Cmd+Z (Undo). | Door Sensor and its SIMPL module are restored under Versiport 8 with all signals intact. |
| 21 | Press Ctrl+Y / Cmd+Shift+Z (Redo). | Door Sensor and its module are removed again; Versiport 8 is empty. |
| 22 | Double-click Door Sensor. In the prefix dialog, click Cancel. | Dialog closes; no device is added, and Versiport 8 remains empty. |
| 23 | Double-click Door Sensor and click OK in the prefix dialog. | Door Sensor populates Versiport 8 without UI lag, returning system to 16 devices. |
| 24 | In the Hardware Tree under Slot-03, select Fireplace under Relay 1 and press DELETE. Then select Garage Door under Relay 2 and press DELETE. | Both devices and their respective modules are removed. Relay 1 and Relay 2 are now both empty and contiguous. Relays 3–8 remain occupied. |
| 25 | In the Device Library, locate the 2-Relay device (Motorized Screen). Drag and drop it onto Relay 1. Click OK in the prefix dialog. | Motorized Screen appears spanning both Relay 1 and Relay 2 without UI freezing. Exactly one multi-channel SIMPL module is created in Programming. |
| 26 | Right-click Motorized Screen under Relay 1 and select Delete. | Motorized Screen and its module are removed completely. Both Relay 1 and Relay 2 are freed simultaneously. |
| 27 | Double-click Fireplace twice, clicking OK in each dialog. | Relays 1 and 2 are re-populated with single-relay devices smoothly without UI latency. |
| 28 | Compile Solution (F12). | Program compiles cleanly with 0 Errors across all 16 loaded devices and their routed logic symbols. |

# CONSIM_853_12 – Negative — Library Source Isolation, Invalid Node Drag Borders, and Cross-Slot Type Rejections (IO $\leftrightarrow$ Relay)

- Setup: Launch Crestron Construct.
Create a new Construct SIMPL program selecting the CP4N 4-Series control system; click Create.
- Pre-requisite: Crestron Construct is installed and launches without errors.
Target SDK build contains third-party Relay and IO devices: Fireplace, Garage Door, Motorized Screen, Door Sensor, Temperature Sensor, and Motion Detector.
- Purpose: Verify that:
a.Third-party Relay and IO devices only appear under the Third-Party library source and never leak into the Crestron source.
b. Red drag borders and drop-prevention display over invalid hardware/system nodes (Ethernet, Processor Root, COM slot).
c. Strict hardware typing is enforced: Relay devices are rejected on Versiport slots, and Digital/Analog IO devices are rejected on Relay slots.
d. Double-clicking an IO device correctly assigns it to a Versiport and never consumes a Relay port.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | In the Device Library, select the Crestron source filter. Inspect the device catalog. | No third-party Relay or IO devices (Fireplace, Door Sensor, etc.) are listed under Crestron. |
| 3 | Select the Third-Party source filter. Inspect the catalog. | All six third-party Relay and IO devices are listed with Default Device icons. |
| 4 | Rapidly toggle between Crestron and Third-Party sources 3 times. | Third-Party list consistently renders all six devices each time without UI lag, missing entries, or catalog corruption. |
| 5 | Drag Fireplace (1-Relay) from the library over the project root node without releasing. | A red border displays over the project root node. |
| 6 | Move the dragged cursor over the CP4N processor node. | A red border displays over the processor node. |
| 7 | Move the dragged cursor over the CP4N COM slot. | A red border displays over the COM slot. |
| 8 | Move the dragged cursor over the Ethernet node and release the mouse. | A red border displays over Ethernet. Drop is cancelled; no device is added, and Programming lists 0 modules. |
| 9 | Drag Fireplace (1-Relay) over Slot-04 → Versiport 1 and release the mouse. | Red border displays on hover; drop is rejected. No device is added, and Versiport 1 remains empty. |
| 10 | Drag Door Sensor (Digital IO) over Slot-03 → Relay 1 and release the mouse. | Drop is rejected. No device is added, and Relay 1 remains empty. |
| 11 | Drag Temperature Sensor (Analog IO) over Slot-03 → Relay 1 and release the mouse. | Drop is rejected. No device is added, and Relay 1 remains empty. |
| 12 | Double-click Door Sensor (Digital IO) in the Device Library. Click OK in the prefix dialog. | Door Sensor appears under Versiport 1 of Slot-04. Relay 1 remains empty (no relay port consumed). Exactly 1 module appears in Programming. |

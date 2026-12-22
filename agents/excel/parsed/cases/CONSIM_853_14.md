# CONSIM_853_14 – Performance & System Integrity — Multi-Card Expansion (CEN-IO-RY-104), Symbol Routing, Default Icons, and 16-Device Solution Compilation

- Setup: Launch Crestron Construct.
Create a new Construct SIMPL program selecting the CP4N 4-Series control system; fill in all required fields and click Create.
- Pre-requisite: Crestron Construct is installed and launches without errors.
The target SDK contains third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor (Digital IO), Temperature Sensor (Analog IO), and Motion Detector.
The Crestron Device Library contains the CEN-IO-RY-104 Ethernet Relay interface.
- Purpose: Verify that Crestron Construct maintains UI responsiveness and data integrity when third-party Relay and IO devices are distributed across both internal processor slots (Slot-03 & Slot-04) and external Ethernet expansion cards (CEN-IO-RY-104). Confirms that the Default Device icon renders reliably, Device Library filters toggle cleanly, all card symbol detail joins correctly bind generated module signals, and the full 16-device multi-card solution compiles with 0 Errors.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | In the Device Library, select the Crestron source filter and locate CEN-IO-RY-104. Double-click to add it. | CEN-IO-RY-104 appears under the Ethernet node in the Hardware Tree with Relay 1 through Relay 4 available. |
| 3 | In the Hardware Tree, right-click Slot-03 (Relays) on CP4N and open its Symbol Detail View. | Relays symbol displays all 8 relay joins (Relay 1 to Relay 8) completely empty with no signal names attached. |
| 4 | Right-click the CEN-IO-RY-104 card in the tree and open its Symbol Detail View. | Expansion card symbol displays all 4 relay joins (Relay 1 to Relay 4) with no signal names attached. |
| 5 | In the Device Library, switch the filter to Third-Party. | Third-party Relay and IO devices (Fireplace, Garage Door, Motorized Screen, Door Sensor, Temperature Sensor) are listed. |
| 6 | Drag Fireplace (1 Maintained Relay) and drop it onto CEN-IO-RY-104 → Relay 1. Accept default prefix. | Fireplace appears under Relay 1 of CEN-IO-RY-104 without UI freezing, displaying the Default Device icon. |
| 7 | Open the CEN-IO-RY-104 symbol in detail view. | Symbol displays 4 joins; Relay 1 join explicitly holds the routed Fireplace module signal. Relays 2–4 remain empty. |
| 8 | From the library, double-click Door Sensor (Digital IO), then double-click Temperature Sensor (Analog IO), clicking OK in each prefix dialog. | Door Sensor populates Versiport 1 and Temperature Sensor populates Versiport 2 under CP4N Slot-04 without UI freezing. Both display the Default Device icon. |
| 9 | Drag Motorized Screen (2 Relays) and drop it onto CP4N Slot-03 → Relay 1. Accept default prefix. | Motorized Screen assigns smoothly across CP4N Relay 1 and Relay 2. Exactly one multi-channel module is instantiated in Programming. |
| 10 | Drag Fireplace and drop it onto CEN-IO-RY-104 → Relay 4. Accept default prefix. | Fireplace appears under Relay 4 of CEN-IO-RY-104. Opening the symbol confirms Relay 4 join holds the new module signal while Relays 2 and 3 remain unassigned. |
| 11 | On the CP4N processor: double-click Fireplace 6 times in succession, clicking OK in each prefix dialog. | CP4N Relays 3 through 8 are populated. All 8 CP4N onboard relay ports are now occupied (Relays 1–2 by Motorized Screen, Relays 3–8 by Fireplace). |
| 12 | Drag Garage Door from library and drop it onto the CEN-IO-RY-104 parent node twice, accepting default prefixes. | Garage Door populates the remaining free ports (Relay 2 and Relay 3). All 4 relay ports on CEN-IO-RY-104 are now occupied. (Total: 12 relay devices across 2 physical cards). |
| 13 | Double-click Door Sensor once to populate Versiport 3 (15 devices currently loaded). | Door Sensor appears under Versiport 3. Total project device count reaches 15. |
| 14 | Double-click Door Sensor to allocate Versiport 4 (the 16th device across the multi-card solution). Click OK in prefix dialog. | The 16th device appears under Versiport 4 immediately without UI lag, hang, or application lockup. |
| 15 | In the Device Library, switch the source filter to Crestron. | Crestron catalog devices display without UI latency. |
| 16 | Switch the Device Library source filter back to Third-Party. | Third-party device roster re-renders immediately with all six Relay and IO devices available. |
| 17 | Expand the entire Hardware Tree (CP4N Slot-03, CP4N Slot-04, and Ethernet → CEN-IO-RY-104). | All 16 devices across all cards consistently render with the Default Device icon (no missing, placeholder, or corrupted icon assets). |
| 18 | Open the CEN-IO-RY-104 Symbol Detail View. | All 4 relay joins (Relay 1 through Relay 4) display valid routed module signals from the assigned devices. |
| 19 | Open the CP4N Slot-03 (Relays) Symbol Detail View. | All 8 relay joins (Relay 1 through Relay 8) display valid routed module signals. Multi-relay joins 1 & 2 correctly reflect the Motorized Screen signals. |
| 20 | Open the CP4N Slot-04 (Versiports) Symbol Detail View. | Digital input joins ([di1], [di3], [di4]) show Door Sensor signals; Analog input join ([an_in2]) shows the Temperature Sensor analog signal. |
| 21 | In the Programming Tree, inspect all generated SIMPL modules. | Exactly 16 distinct SIMPL modules exist with valid routed signals and no incomplete/error badges. |
| 22 | Execute Project → Compile Solution (or press F12). | Solution compiler executes across all 16 multi-card devices and finishes cleanly with 0 Errors. |

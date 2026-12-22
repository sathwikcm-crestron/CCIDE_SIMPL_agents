# CONSIM_853_02 – Verify drag borders and drop rules for Relay, Digital IO and Analog IO devices

- Setup: 1. Launch Crestron Construct. 2. Create a new Construct SIMPL program, choose the CP4N 4-Series control system, fill in all required fields, and click Create.
- Pre-requisite: Crestron Construct is installed and opens without errors. The SDK in the build has the third-party Relay and IO devices: Fireplace (1 Maintained Relay), Garage Door (1 Momentary Relay), Motorized Screen (2 Relays), Door Sensor, Motion Detector and Temperature Sensor.
- Purpose: Verify that each device type gets a green border on its own slot kind and a red border on occupied ports, the root, the processor and the Ethernet node, the same as other devices.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Create a new Construct SIMPL program with the CP4N control system, fill in all required fields, and click Create. | A new SIMPL program with the CP4N opens with no errors. |
| 3 | In the Device Library, select the Third-Party source. | Fireplace, Door Sensor and the other Relay and IO devices are listed. |
| 4 | Drag Fireplace over Relay 1 of the CP4N Relays slot, and do not release the mouse. | The Fireplace name shows a green border over Relay 1. |
| 5 | Release the mouse on Relay 1, and click OK in the prefix dialog. | Fireplace appears under Relay 1 of the CP4N Relays slot. |
| 6 | Drag Door Sensor over Versiport 1, and do not release the mouse. | The Door Sensor name shows a green border over Versiport 1. |
| 7 | Release the mouse on Versiport 1, and click OK in the prefix dialog. | Door Sensor appears under Versiport 1 of the CP4N Versiports slot. |
| 8 | Drag Temperature Sensor and drop it on Versiport 2. | The Enter Default Logic Signal Prefix dialog opens with a default prefix. |
| 9 | Click OK. | Temperature Sensor appears under Versiport 2 of the CP4N Versiports slot. |
| 10 | Drag Garage Door over Relay 1, which holds Fireplace. | The Garage Door name shows a red border over Relay 1. Red border is displayed. When released, drop is rejected. |
| 11 | Release the mouse on Relay 1. | No device is added, and Relay 1 retains Fireplace. |
| 12 | Drag Garage Door over the project root node. | The Garage Door name shows a red border over the root node. |
| 13 | Drag Garage Door over the CP4N processor node. | The Garage Door name shows a red border over the processor node. |
| 14 | Release the mouse on the CP4N processor node. | No device is added, and the tree shows 3 added devices. |
| 15 | Expand the Programming node. | The Programming node lists 3 modules, one for each added device. |
| 16 | Drag Garage Door over the Ethernet node (Add Devices — drag border and drop rules) | The Garage Door name shows a red border over the Ethernet node. |
| 17 | Release the mouse on the Ethernet node (Add Devices — drag border and drop rules) | No device is added, and the Ethernet node is unchanged. |

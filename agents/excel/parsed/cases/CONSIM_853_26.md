# CONSIM_853_26 – Analog IO Module Signal Routing to Versiport Analog Join

- Setup: Open Device Library filtered to Third-Party Analog IO devices.
- Pre-requisite: Solution open with CP4N processor; Slot-04 (Versiport) empty.
- Purpose: Verify that when an Analog IO third-party device is assigned to a Versiport, its generated module output is explicitly routed to the Versiport’s Analog join ([an_in]) and NOT to a digital join.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Locate a 1-Port Analog IO device (e.g., Analog Photo Sensor) in the Device Library. | Device is listed and draggable. |
| 3 | Drag and drop the device directly onto Versiport 1 in Slot-04. | Port highlights green on hover. Drop completes, and prefix prompt appears. |
| 4 | In the "Enter Default Logic Signal Prefix" dialog, enter Photo_ and click OK. | Device is assigned to Versiport 1; SIMPL module is instantiated in Programming. |
| 5 | Open the Programming View and inspect the Versiport Slot-04 symbol. | Slot-04 symbol displays the routed signal Photo_Sensor_Value (or configured analog signal) directly connected to Analog Input 1 ([an_in1]). |
| 6 | Inspect Digital Input 1 ([di1]) on the Slot-04 symbol. | Digital Input 1 remains completely empty (no misrouted analog signals connected to digital pins). |
| 7 | Execute Project → Compile Solution. | Solution compiles cleanly with 0 Errors. |

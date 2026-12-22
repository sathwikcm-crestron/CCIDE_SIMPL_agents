# CONSIM_853_25 – Full Deletion Lifecycle for Digital and Analog IO Devices

- Setup: Add a Digital IO device (Door Sensor) to Versiport 1 (prefix Door_). Add an Analog IO device (0-10V Light Sensor) to Versiport 2 (prefix Light_). Verify both modules exist in Programming.
- Pre-requisite: Solution open with CP4N; Slot-04 (Versiport) available.
- Purpose: Verify that deleting Digital IO and Analog IO devices from Versiports completely cleans up the associated SIMPL modules, clears digital and analog joins, frees the physical Versiports, and allows immediate port reuse.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | In Hardware Tree, navigate to Slot-04 → Versiport 1, right-click the Door Sensor device, and select Delete (or press Delete). | Device is removed from Versiport 1. Versiport 1 reverts to empty/available state. |
| 3 | In Hardware Tree, navigate to Slot-04 → Versiport 2, right-click the 0-10V Light Sensor device, and select Delete. | Device is removed from Versiport 2. Versiport 2 reverts to empty/available state. |
| 4 | Open the Programming Tree and inspect the module logic folders. | Both the Digital IO and Analog IO auto-generated SIMPL modules are completely removed from Programming. |
| 5 | Open the Slot-04 Symbol detail view in the Logic/Programming view. | Digital join [di1] and Analog join [an_in2] are completely cleared of routed signal names. |
| 6 | From the Device Library, drag a new Digital IO device (Occupancy Sensor) onto Versiport 1. | Device drops successfully with green border feedback; default prefix dialog appears and accepts placement. |
| 7 | From the Device Library, drag a new Analog IO device (Temperature Sensor) onto Versiport 2. | Device drops successfully onto the previously freed Versiport 2. |
| 8 | Execute Project → Compile Solution. | Program compiles cleanly with 0 Errors. |

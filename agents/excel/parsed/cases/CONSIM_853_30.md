# CONSIM_853_30 – Versiport Mode Conflict Validation (Digital vs. Analog)

- Setup: Configure Versiport 1 explicitly to Digital Input mode in port properties.
- Pre-requisite: Solution open with CP4N; Slot-04 available.
- Purpose: Verify that dropping an Analog IO device onto a Versiport explicitly configured in Digital Input mode is blocked or prompts an appropriate mode-change validation.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Select Slot-04 → Versiport 1 and open its Property Grid. Ensure mode is set to Digital Input. | Port mode is confirmed as Digital Input. |
| 3 | Drag an Analog IO device (Temperature Sensor) over Versiport 1. | Port shows invalid drop feedback (red border / drop blocked cursor) or prompts user that port must be reconfigured to Analog. |
| 4 | Release the mouse drop over Versiport 1. | Drop is rejected or mode-change prompt is displayed. Versiport does not enter an invalid mixed state. |
| 5 | Drag a Digital IO device (Door Sensor) over Versiport 1 and drop it. | Drop succeeds with green border highlight; prefix dialog appears. |
| 6 | Compile Solution (F12). | Program compiles cleanly with 0 Errors. |

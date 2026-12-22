# CONSIM_853_29 – Double-Click IO Device When All Versiports Are Fully Occupied

- Setup: Add devices to Versiports 1 through 8 so no free Versiports remain.
- Pre-requisite: Solution open with CP4N; Slot-04 (Versiport) contains 8 Versiports.
- Purpose: Verify that double-clicking a third-party Digital or Analog IO device when all Versiports are occupied displays the required error notification and does not corrupt the project.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | In the Hardware Tree, verify all 8 ports under Slot-04 (Versiports 1–8) are occupied. | All 8 ports display assigned devices. |
| 3 | In the Device Library, double-click an IO device (e.g., Door Sensor or Temperature Sensor). | Device is not added. An error dialog displays: "No available IO slots are available for this device". |
| 4 | Click OK to dismiss the dialog. | Dialog closes cleanly; hardware tree and programming symbols remain unchanged. |
| 5 | Compile Solution (F12). | Program compiles cleanly with 0 Errors. |

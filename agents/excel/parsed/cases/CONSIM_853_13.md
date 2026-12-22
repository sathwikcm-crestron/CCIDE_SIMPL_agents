# CONSIM_853_13 – Negative — Occupied Port Guards, Full Card Drop Rejection, and System Error Prompts (Slots 03 & 04)

- Setup: Launch Crestron Construct.
Create a new Construct SIMPL program selecting the CP4N 4-Series control system; click Create. Device Library open with Third-Party filter selected.
- Pre-requisite: Crestron Construct is installed and opens without errors.
Target SDK build contains third-party Relay and IO devices (Fireplace, Garage Door, Door Sensor).
- Purpose: Verify that:
a. Dropping onto an occupied relay port shows a red border and is rejected without overwriting or showing a Replace prompt.
b. Filling a card to capacity (Relays 1–8) maintains Default Device icons across all ports.
c. Dropping a device onto a full card header node shows a red border and is rejected.
d. Double-clicking a device when all matching ports are occupied triggers the exact system error: "No available IO slots are available for this device".
e. Multi-slot drag hovering dynamically transitions borders between red (full/invalid) and green (free slots).
f. Rejected drops leave zero phantom SIMPL modules in Programming, and the program compiles cleanly.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Drag Garage Door (1 Momentary Relay) onto Slot-03 → Relay 1. Click OK in the prefix dialog. | Garage Door appears under Relay 1 of Slot-03. |
| 3 | Drag Fireplace over Relay 1 (occupied port) and hold without releasing. | A red border displays over Relay 1. |
| 4 | Release the mouse over Relay 1. | Drop is rejected. No device is added, no Replace Device dialog opens, and Relay 1 retains Garage Door. |
| 5 | Double-click Fireplace 6 times in succession, clicking OK in each prefix dialog. | Relays 2 through 7 each populate with Fireplace. Relay 8 remains the sole free relay port. |
| 6 | Drag Garage Door over Relay 8 (the last free port) and hold without releasing. | A green border displays over Relay 8. |
| 7 | Release the mouse on Relay 8 and click OK in the prefix dialog. | Garage Door appears under Relay 8. All 8 Relay ports (Relays 1–8) are now occupied. |
| 8 | Inspect the icons across Relays 1 through 8 in the Hardware Tree. | All 8 ports display the Default Device icon consistently without blanks or missing assets. |
| 9 | Drag Fireplace over the CP4N Relays slot header node (full card drop). | A red border displays over the full Relays slot header. |
| 10 | Release the mouse on the CP4N Relays slot header node. | Drop is rejected. No device is added, and no Replace Device dialog opens. |
| 11 | In the Device Library, double-click Fireplace (attempting to add a 9th relay device). | Device is not added. An exact system error dialog appears: "No available IO slots are available for this device". |
| 12 | Click OK to dismiss the dialog. | Dialog closes cleanly; hardware tree remains unchanged. |
| 13 | Drag Door Sensor slowly across the Relays slot header, the Ethernet node, and the Versiports slot header without releasing. | Cursor border displays red over Relays and Ethernet, and transitions to green over the Versiports slot (which has free ports). |
| 14 | Release the mouse on the Versiports slot header. Click OK in the prefix dialog. | Door Sensor appears under Versiport 1 of Slot-04. |
| 15 | Drag Fireplace slowly across Relay 8, the Versiports slot, and the Ethernet node without releasing. | A red border displays over each of the three targets (Relay 8 is occupied; Versiport is incompatible; Ethernet is invalid). |
| 16 | Release the mouse on the Ethernet node. | Drop is cancelled. No device is added. |
| 17 | Expand the Programming tree node and count the generated modules. | Exactly 9 modules are listed (8 Relay modules + 1 Versiport module). No incomplete or phantom modules exist from any rejected drops. |
| 18 | Compile Solution (F12). | Program compiles cleanly with 0 Errors. |

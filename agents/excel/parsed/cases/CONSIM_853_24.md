# CONSIM_853_24 – Project Persistence & Serialization Lifecycle Across Application Relaunch

- Setup: Open a solution with CP4N. Slot-03 (Relays) has one 1-relay device (Fireplace) on Relay 1 and one 2-relay device (Screen) on Relay 2–3. Slot-04 (Versiports) has one Digital IO device on Versiport 1 and one Analog IO device on Versiport 2. Custom prefix WestWing_ applied to all devices.
- Pre-requisite: Crestron Construct installed; 4-Series processor (e.g., CP4N) target selected.
- Purpose: Verify that all added relay/IO devices, port bindings, custom signal prefixes, auto-generated SIMPL modules, and signal routings are cleanly serialized, saved, deserialized on relaunch, and compile with 0 errors.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | In Crestron Construct, click File → Save Solution (or press Ctrl+S / Cmd+S). | Status bar displays confirmation that the solution saved successfully. |
| 3 | Click File → Close Solution. | Solution closes completely; application returns to the Start Page / Home screen. |
| 4 | Exit/close the Crestron Construct application completely. Verify via Task Manager/Activity Monitor that the process has terminated. | Construct process terminates cleanly without hanging or crash dump logs. |
| 5 | Relaunch Crestron Construct and open the previously saved solution from the Recent Projects list. | Solution opens without XML/SMW deserialization warnings, missing module dialogs, or schema error prompts. |
| 6 | In the Hardware Tree, expand Processor → Slot-03 (Relay) and Slot-04 (IO). | All devices appear under their designated ports (Relay 1, Relay 2–3, Versiport 1, Versiport 2) with custom prefix WestWing_ preserved. |
| 7 | In the Programming Tree, expand the Logic Symbols and verify the generated SIMPL modules. | All generated SIMPL modules remain present and correctly bound to their corresponding hardware joins. |
| 8 | Execute Project → Compile Solution (or press F12). | Program compiles cleanly with 0 Errors. |

# CONSIM_853_27 – Multiple Instances of the Same Device

- Setup: Third-Party Device Library contains 1-Relay device (Fireplace).
- Pre-requisite: Solution open with CP4N; Slot-03 has Relay 1 and Relay 2 free.
- Purpose: Verify that adding multiple identical devices using default settings automatically instantiates distinct SIMPL modules with unique signal/symbol names, preventing duplicate definition compiler errors.

| # | Step | Expected |
|---|---|---|
| 1 | Launch Crestron Construct. | Crestron Construct opens with no errors. |
| 2 | Drag the 1-Relay Fireplace device from the library and drop it onto Relay 1. | Drop succeeds; prefix dialog displays default prefix. |
| 3 | Click OK to accept the default prefix without modifying it. | Device is added to Relay 1; SIMPL module is instantiated under Programming. |
| 4 | Drag the same 1-Relay Fireplace device from the library and drop it onto Relay 2. | Drop succeeds; prefix dialog appears. |
| 5 | Click OK to accept the default prefix without modifying it. | Device is added to Relay 2 without collision warnings. |
| 6 | In the Programming Tree, inspect the generated SIMPL module instances and their output signals. | Two distinct module instances exist. Signal names and symbol instance names are automatically disambiguated (e.g., unique instance identifiers or indexed signal names). |
| 7 | Execute Project → Compile Solution. | Program compiles cleanly with 0 Errors (no duplicate symbol or duplicate signal definition errors). |

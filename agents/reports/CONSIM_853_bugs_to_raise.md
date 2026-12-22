# CONSIM-853 IO/Relay – new bugs to raise

Found by the automation run and reproduced manually by QE on 7 Dec 2026 (build 2.7552.39), re-checked by the automation re-run on **2.7552.58** (8 Dec) – **final status below**. None of these are in the CONSIM-853 bug list (open + closed) given on 6 Dec.

| Field | Value |
|---|---|
| Builds | Found on 2.7552.39 (apphost 2.7552.0039, prog 1.7552.0039, UI 1.5001.0045) · re-checked on **2.7552.58** (apphost 2.7552.0058, prog 1.7552.0058, UI 1.5100.0029-NOT-FOR-PUBLIC-RELEASE) |
| Platform | macOS, Mac M5 (.39 = Intel build under Rosetta, .58 = native arm64) |
| Control system | CP4N |
| Story | CONSIM-853 (IO and Relay devices) |
| Automation | `Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/` |

## ✅ RAISE these (still failing on 2.7552.58)
| # | Title | Tests failing on .58 |
|---|---|---|
| 2 | Multi-relay device shows green "can drop" border on a port with only one free port | 03, 04, 10 |
| 3 | Add Multiple of relay devices shows one prefix dialog; other devices get no signal | 09 |
| 4 | Undo/Redo after mixed add/delete leaves Programming out of sync (duplicate S-number) and can crash the build | 17, 34 |
| 5 | **New bug (2.7552.58):** digital IO device signals not routed to the I/O Ports joins (`[~UNUSED3~]`) | 07, 14, 17, 25 |

## ❌ DO NOT raise (passed on 2.7552.58)
| # | Title | Why |
|---|---|---|
| 1 | Relay device signal routed to the first empty join instead of its port join | Checks pass on .58 in 07, 09, 10, 14 – looks fixed. Details kept at the end for reference only |

## Known Jira bugs – status on 2.7552.58 (for info)
| Jira | Status on .58 |
|---|---|
| CONSIM-8123 DDP on CEN-IO-RY-104 | Still failing (test 21) |
| CONSIM-8111 Undo after card delete loses modules | **Looks fixed** (test 31 passes) – can be verified/closed |
| CONSIM-8124 orphaned signals after delete | Relays: **looks fixed** (03, 04). I/O: cannot be checked – hidden by bug 5 |

> On 2.7552.58 the default prefix text is `<Full Address> <tree name>` (e.g. `Slot-05.Port-01 (Generic) Fireplace (1 Maintained Relay)`). Steps below say "keep the default text", so they work on both builds.

### Common setup (used by every bug)
1. Open Crestron Construct.
2. Start page → **Create New Solution** → **SIMPL Program**.
3. Enter a solution name, set **Control System = CP4N**, click **Create**, wait until the program opens.
4. **Solution Explorer** → expand **Hardware: CP4N**. Relevant rows:
   - `Slot-02: Ethernet Devices` (cards like CEN-IO-RY-104 go here)
   - `Slot-04: I/O Ports` (Port-01…08)
   - `Slot-05: Relays` (Port-01…08)
   - **Programming** node (auto-generated modules)
5. **Devices** pane (right): source **Crestron** / **Third-Party**, search box on top.
6. Open a slot/card symbol: **double-click** its row (e.g. `Slot-05: Relays` → joins A1…A8; CEN-IO-RY-104 → joins A1…A4).
7. After every relay/IO add the dialog **Enter Default Logic Signal Prefix** opens (OK / CANCEL).

---

## Bug 2 – [IO and Relay] Multi-relay device shows green "can drop" border on a relay port where only one port is free; drop is then refused

> ⚠️ Re-check on the **latest feature PR build** before raising.

**Summary**
While dragging a 2-relay device over a relay port where the next port is used (or does not exist), the port shows the **green** drop border. On release nothing is added and a toast appears. The border should be **red**, like for every other invalid drop target, so the user knows before releasing.

**Steps – CP4N Relays slot** – reproduced by QE
1. Common setup; expand `Slot-05: Relays`.
2. Devices pane → **Third-Party** → search `Fireplace`.
3. Click the `Slot-05: Relays` row; double-click **Fireplace (1 Maintained Relay)** → **OK**. Repeat until **7** Fireplaces are added (Port-01…07). Only **Port-08** is free.
4. Search `Relay-Controlled Screen`.
5. Press and hold **Relay-Controlled Screen (2 LOW-voltage relays (up, down))**, drag it over **Port-08**, **do not release**.
6. Look at the Port-08 row border. (For comparison move over Port-03 → red dotted border.)
7. Move back to Port-08 and release.

| Expected | Actual |
|---|---|
| Step 6: **red dotted** border (screen needs 2 adjacent ports) | **Green dashed** border ("can drop") |
| Step 7: nothing added | Nothing added + toast "Unable to add Relay, no available addresses under Relays" |

**Steps – CEN-IO-RY-104 variant** – seen in automation
1. Common setup; add **CEN-IO-RY-104** (Crestron source, double-click).
2. Drop **Fireplace** on card Port-01, Port-03 and Port-04 (OK each). Only **Port-02** is free; Port-03 next to it is used.
3. Drag **Relay-Controlled Screen** over card **Port-02**, hold, look at the border, release.

| Expected | Actual |
|---|---|
| Red border, drop refused | Green border; on release refused with toast "target address is not available" |

---

## Bug 3 – [IO and Relay] Add Multiple (Shift+double-click) of relay devices shows only one signal-prefix dialog and leaves the other devices without signals

**Summary**
Adding several relay devices at once with **Add Multiple** places all devices correctly, but only **one** "Enter Default Logic Signal Prefix" dialog appears and only **one** device gets its signal. The other devices have no programming.

**Steps – part 1 (devices on the card)** – reproduced by QE (screenshot)
1. Common setup.
2. Devices pane → **Crestron** → search `CEN-IO-RY-104` → double-click (card under `Slot-02`, Port-01…04 empty).
3. **Third-Party** → search `Fireplace` → drag **Fireplace (1 Maintained Relay)** onto card **Port-01** → **OK**.
4. In Solution Explorer click the card row `IP-ID-xx: CEN-IO-RY-104` once (selected).
5. Search `Generic relay-controlled`.
6. Hold **Shift** and double-click **Generic relay-controlled device (One LOW-Voltage Relay)**.
7. **Add Multiple Devices** dialog → Number of devices = **3** → **OK**.
8. Count the prefix dialogs; click **OK** on each.
9. Check card Port-02, 03, 04, then double-click the card row to open its symbol.

| Expected | Actual |
|---|---|
| **3** prefix dialogs (one per device) | **1** prefix dialog |
| Devices on card Port-02, 03, 04 | ✅ Devices on Port-02, 03, 04 |
| Card symbol: A1 = Fireplace; **A2, A3, A4** each show a signal | A1 = Fireplace, A2 = one signal, **A3 and A4 empty** |

**Steps – part 2 (overflow to CP4N Relays)** – reproduced by QE (screenshot)
1. New CP4N solution; add **CEN-IO-RY-104**.
2. Fill all 4 card ports one by one: drag **Fireplace** onto card Port-01, 02, 03, 04 (**OK** each). Card is full.
3. Check `Slot-05: Relays` Port-01…08 are empty.
4. Click the card row once (selected).
5. Hold **Shift** and double-click **Fireplace (1 Maintained Relay)** → number **2** → **OK**.
6. Count the prefix dialogs (OK each); open the `Slot-05: Relays` symbol.

| Expected | Actual |
|---|---|
| **2** prefix dialogs | **1** prefix dialog |
| Devices on `Slot-05: Relays` Port-01 and Port-02 | ✅ Port-01 and Port-02 |
| Relays symbol **A1 and A2** show the Fireplace signals | A1 shows a signal, **A2 empty** |

---

## Bug 4 – [IO and Relay] Undo/Redo after mixed add/delete leaves the Programming tree out of sync (duplicate symbol number S-n) and can crash compile

**Summary**
After a mix of add/delete actions, Undo all and then Redo all restores the hardware correctly, but one generated module is missing from the Programming tree while its symbol still exists (opens as **S-2**, the same number as another module). The build then crashes, even after Make Complete.

**Steps** – reproduced by QE (screenshots)
1. Common setup; expand `Slot-04: I/O Ports`, `Slot-05: Relays` and **Programming** (empty).
2. **Action 1:** Devices pane → **Third-Party** → search `Fireplace`; click `Slot-05: Relays`; double-click **Fireplace (1 Maintained Relay)**, prefix `FP_` → **OK** (Relays Port-01; Programming 1 module).
3. **Action 2:** search `Generic digital input`; click `Slot-04: I/O Ports`; double-click **Generic digital input (Digital Input Control)**, prefix `Door_` → **OK** (I/O Port-01; Programming 2 modules).
4. **Action 3:** click `Port-01: (Generic) Fireplace (1 Maintained Relay)` under Relays → **Delete** → **YES** (Port-01 empty; Programming 1 module). *(Signal `FP__A1` stays on Relays A1 in red – known CONSIM-8124.)*
5. **Action 4:** search `Relay-Controlled Screen`; drag **Relay-Controlled Screen (2 LOW-voltage relays (up, down))** onto Relays **Port-02**, prefix `Scr_` → **OK** (Port-02 screen, Port-03 BLOCKED; Programming 2 modules: digital input + screen).
6. Note the state: Relays Port-01 empty, Port-02 screen, Port-03 BLOCKED, I/O Port-01 digital input, **2 modules**.
7. Click a tree row; click toolbar **Undo** until it is greyed out (~9 clicks). Check: all ports empty, no modules. ✅
8. Click toolbar **Redo** until it is greyed out (~9 clicks).
9. Compare with step 6; expand **Programming**.
10. Right-click each module → **Make Complete**; click toolbar **Build**; read **Build Output**.

| Expected | Actual |
|---|---|
| Step 9: hardware as in step 6 | ✅ Same |
| Step 9: Programming shows **2 modules** (digital input + screen) with unique numbers | Only `S-2 : Generic Relay Control (x2) (cm)` in the tree; the `dig_input_x1_v1.1 (cm)` symbol still opens in detail view as **S-2** (duplicate number) but is **missing from the tree** |
| Step 10: "Compile was successful" | Build crashes: `[CompilationProgramProvider.PropagateModuleInfosToEmbeddedModules][KeyNotFoundException][The given key '28' was not present in the dictionary.]` then `Unhandled exception during program compilation: Index was outside the bounds of the array.` |

**Result on 2.7552.58 (automation test 34, same steps, 3 runs):** Undo needs 9 clicks, but **Redo greys out after 8**; the deleted Fireplace and its module come back on Relays Port-01; Programming shows **3 modules** with a **duplicate `S-2`** (`S-2 : dig_input_x1_v1.1 (cm)` and `S-2 : Generic Relay Control (x2) (cm)`), expected 2. Build succeeded this time (`SimplModules: 3`).

**Second example (automation test 17, 2.7552.58) – build crash:** fill all 8 relays + 8 I/O ports; delete the digital input on I/O Port-08 → Undo → Redo; add a digital input with CANCEL → Undo; add it with OK; delete relays Port-01 and 02; drop the 2-relay screen on Port-01 and delete it; add two Fireplaces; Make Complete all → Build. Two modules get the same number **S-19** (`dig_input_x1_v1.1 (cm)` and `Generic Relay Control (x1) (cm)`), build crashes with `KeyNotFoundException` (keys '23'/'24') in `PropagateModuleInfosToEmbeddedModules`. *(QE to decide: add here or raise separately.)*

**Related (different scenario):** CONSIM-8111 – Undo after deleting a CEN-IO-RY-104 card does not restore the modules.

---

## Bug 5 – New bug (2.7552.58) – [IO and Relay] Digital IO device default logic signal is not routed to the I/O Ports joins (`[~UNUSED3~]`)

**Summary**
On 2.7552.58, adding a digital IO device (Generic digital input, Motion Detector) to the CP4N I/O Ports creates the device and its module, but the default logic signal is **not written to the I/O Ports join** (`i1` stays empty). The module joins show a placeholder signal ending in `_[~UNUSED3~]`. On 2.7552.39 the signal was routed to `i1` correctly (regression).

**Steps**
1. Common setup; expand `Slot-04: I/O Ports`.
2. Devices pane → **Third-Party** → search `Generic digital input`.
3. Click the `Slot-04: I/O Ports` row once.
4. Double-click **Generic digital input (Digital Input Control)** → keep the default prefix → **OK**.
5. Check: `Port-01` shows the device; Programming shows `dig_input_x1_v1.1 (cm)`.
6. Double-click `Slot-04: I/O Ports` to open its symbol; look at join **i1** (right side, scroll if needed).
7. Double-click the `dig_input_x1_v1.1 (cm)` module; look at its joins `dig_input_1` and `{{pu-disable}}`.
8. Optional: repeat with **Motion Detector (Dry Contact (Closes on motion))**.

| Expected | Actual (2.7552.58) |
|---|---|
| I/O Ports join **i1** = `Slot-04.Port-01_(Generic)_Generic_digital_input_(Digital_Input_Control)_i1` | **i1 empty** |
| Module joins use that same signal | `dig_input_1` and `{{pu-disable}}` both show `Slot-04.Port-0N_(Generic)_…_[~UNUSED3~]` |
| Same as on 2.7552.39 (worked) | Regression in 2.7552.58 |

**Impact:** digital input devices have no working connection to the hardware port; any logic using them gets no input.

---

## Notes to check later (not raised yet)
| Note | Detail |
|---|---|
| Prefix dialog stops appearing | After several double-clicks on Fireplace the prefix dialog stopped coming (QE, 7 Dec). Count the adds when it stops; may relate to CONSIM-8122 / CONSIM-8124 |
| Double underscore in signal names | Prefix `Door_` gives `Door__i1` – the app always adds `_<join>` after the prefix. Should it skip the extra `_` when the prefix already ends with `_`? |
| Bug 1 | Looks fixed on .58 – optional manual re-check on the CP4N Relays slot |
| Test 33 (Esc during drag) | Manual check only: drag Fireplace over Relay 1 with the mouse, press Esc while holding, release → nothing dropped, no prefix dialog |

---

## Bug 1 (DO NOT RAISE – looks fixed on 2.7552.58, reference only) – [IO and Relay] Default logic signal of a relay device is routed to the first empty card/slot join instead of the join of its port

**Summary**
When a third-party relay device is placed on a specific relay port, its default logic signal is written to the **first empty join** of the card/slot symbol, not to the join that matches the port (Port-0N ↔ join AN). The hardware tree and the program disagree, so the wrong physical relay would switch on the controller.

**Steps – variant A (CEN-IO-RY-104 card)** – reproduced by QE
1. Common setup.
2. Devices pane → **Crestron** → search `CEN-IO-RY-104` → double-click it.
3. Check: `IP-ID-xx: CEN-IO-RY-104` appears under `Slot-02: Ethernet Devices`; expand it → Port-01…04, all empty.
4. Devices pane → **Third-Party** → search `Fireplace`.
5. Drag **Fireplace (1 Maintained Relay)** and drop it on the card's **Port-04** (Ports 01–03 stay empty).
6. In **Enter Default Logic Signal Prefix** keep the default text → **OK**.
7. Check: Port-04 shows `(Generic) Fireplace (1 Maintained Relay)`.
8. Double-click the card row `IP-ID-xx: CEN-IO-RY-104` to open its symbol.

| Expected | Actual |
|---|---|
| Fireplace signal on join **A4** (Port-04); A1–A3 empty | (2.7552.39) Signal on join **A1**; **A4 empty**. On 2.7552.58 the signal is on A4 (fixed) |

**Steps – variant B (CP4N Relays slot)** – seen in automation, not yet re-checked manually
1. Common setup.
2. Double-click `Slot-05: Relays` → Relays symbol opens.
3. Click join **A1**, type `Manual_Sig`, press **Enter**.
4. Click the `Slot-05: Relays` row; Devices pane → **Third-Party** → double-click **Fireplace (1 Maintained Relay)** → **OK** (device lands on **Port-01**).
5. Open the Relays symbol again.
6. Drag **Fireplace** onto **Port-08** → **OK**; open the Relays symbol again.

| Expected | Actual |
|---|---|
| Step 5: Port-01 Fireplace signal on **A1** (replaces `Manual_Sig`) | A1 keeps `Manual_Sig`; Fireplace signal on **A2** |
| Step 6: Port-08 Fireplace signal on **A8** | Signal on **A3** (next empty join) |

**Impact:** program logic drives a different relay than the one the device is wired to.

---


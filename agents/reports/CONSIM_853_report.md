# CONSIM-853 IO/Relay – automation report

Build: Construct 2.7552.39 (apphost 2.7552.0039, programming 1.7552.0039, UI 1.5001.0045) · CP4N · Mac M5 · code base CCIDE_SIMPL_latest r94770 (sandbox copy).

Bug summary used: open + closed bugs for CONSIM-853 given by the user on 6 Dec 2026.

Result legend: **PASS** · **FAIL – CONSIM-xxxx** (known Jira bug) · **FAIL – no Jira bug (Nx)** (possible new bug, steps to reproduce below) · **FAIL – Test/Excel** (test or Excel must change, not a product bug).

**Final run: build 2.7552.58** (PR apphost 2.7552.0058 + programming 1.7552.0058, UI 1.5100.0029 continuous), native arm64, 8 Dec 2026. 25 tests re-run (failed/changed); 9 tests passed on 2.7552.39 and were not re-run (marked). Run with `robot -i CONSIM-853 Tests` (tags: `functional`, `CONSIM-853`).

Result labels: **CONSIM-xxxx** = known Jira bug · **Need to raise a bug n** = found earlier, see `CONSIM_853_bugs_to_raise.md` · **New bug** = found in this run on 2.7552.58 · **Known limitation** = by design / not automatable.

| ID | File (Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/) | Result | Explanation | Time | Runs |
|---|---|---|---|---|---|
| 853_01 | RelayFirstFreePortAcrossCards_CONSIM_853_01.robot | PASS |  | 9m22s | 2 |
| 853_02 | RelayIODragBordersAndDropRules_CONSIM_853_02.robot | PASS | Root border by design (user 6 Dec). | 6m33s | 1 |
| 853_03 | RelayDeleteKeepsSharedSignals_CONSIM_853_03.robot | FAIL – Need to raise a bug 2 | Step 16: green `can-drop` border on a port too small for the 2-relay screen. CONSIM-8124 check (step 11) now passes – looks fixed for relays on .58. | 7m59s | 1 |
| 853_04 | MultiRelayLimitsDelete_CONSIM_853_04.robot | FAIL – Need to raise a bug 2 | Step 5: green border on Relay 8 for the 2-relay screen. CONSIM-8124 check (step 7) now passes. | 8m58s | 1 |
| 853_05 | RelayUndoRedoWithModule_CONSIM_853_05.robot | PASS | CANCEL / 2-step undo by design. | 6m34s | 1 |
| 853_06 | RelayRejectedAddNoUndo_CONSIM_853_06.robot | PASS | CANCEL / 2-step undo by design. | 9m22s | 1 |
| 853_07 | RelayModuleSignalRoutingCompile_CONSIM_853_07.robot | FAIL – New bug (I/O signals) | Step 10: I/O join `i1` empty, module joins `…_[~UNUSED3~]` (New bug on .58). Bug 1 checks (A1/A8) now pass. Both compiles pass. | 8m19s | 2 |
| 853_08 | RelayRejectedDropNoSignals_CONSIM_853_08.robot | PASS | `*!*` on new modules by design. | 9m20s | 1 |
| 853_09 | AddMultipleRelayOnCenIoRy104_CONSIM_853_09.robot | FAIL – Need to raise a bug 3 | Add Multiple shows 1 prefix dialog for 3 devices / for 2 devices. Bug 1 check (card A4) now passes. | 6m17s | 1 |
| 853_10 | CenIoRy104RejectsIOAndFull_CONSIM_853_10.robot | FAIL – Need to raise a bug 2 | Step 15: green border on card Port-02 for the 2-relay screen. Bug 1 check (card A4) now passes. | 7m16s | 1 |
| 853_11 | ThirdPartyRelayIODefaultIcon_CONSIM_853_11.robot | PASS (2.7552.39, not re-run) |  | 10m28s | 1 |
| 853_12 | RelayIOSourceIsolationNegative_CONSIM_853_12.robot | PASS | Root border by design. | 10m24s | 1 |
| 853_13 | RelayOccupiedPortGuards_CONSIM_853_13.robot | PASS (2.7552.39, not re-run) |  | 12m28s | 3 |
| 853_14 | MultiCardRelayIO16DeviceCompile_CONSIM_853_14.robot | FAIL – New bug (I/O signals) | Step 20: I/O joins `i1`–`i3` empty (New bug). Bug 1 checks pass; compile with 14 modules passes; all actions ≤ 5 s. | 12m00s | 1 |
| 853_15 | RelayPrefixUndoRedo_CONSIM_853_15.robot | PASS | Unique signals / 2-step undo by design. | 6m50s | 1 |
| 853_16 | RelayPrefixValidation_CONSIM_853_16.robot | PASS | Prefix special chars → `_` by design. | 6m00s | 1 |
| 853_17 | RelayIOPerformance16Devices_CONSIM_853_17.robot | FAIL – New bug (I/O signals) · Need to raise a bug 4 | Step 20: I/O join `i8` empty after Undo (New bug). Step 28: build crash `KeyNotFoundException` (keys 23/24), duplicate module `S-19` (bug 4). All timed actions ≤ 5 s. | 15m35s | 2 |
| 853_18 | RelayModuleCopyCutPaste_CONSIM_853_18.robot | PASS | Copy on device by design. | 5m43s | 1 |
| 853_19 | RelayModulePasteSpecial_CONSIM_853_19.robot | PASS (2.7552.39, not re-run) |  | 8m54s | 2 |
| 853_20 | RelayModulePasteProgramming_CONSIM_853_20.robot | PASS | Paste Programming by design. | 6m23s | 1 |
| 853_21 | DuplicateDeviceProgrammingRelay_CONSIM_853_21.robot | FAIL – CONSIM-8123 | Duplicate Device Programming does not copy the relay devices/modules to cards B/C; warning lists no devices. | 7m37s | 1 |
| 853_22 | RelaySignalPrefixSuffixKeys_CONSIM_853_22.robot | PASS (2.7552.39, not re-run) |  | 9m05s | 3 |
| 853_23 | RelaySignalAutoIncrement_CONSIM_853_23.robot | PASS (2.7552.39, not re-run) |  | 8m15s | 1 |
| 853_24 | RelayIOPersistenceRelaunch_CONSIM_853_24.robot | PASS (2.7552.39, not re-run) |  | 16m01s | 1 |
| 853_25 | IODeviceDeleteLifecycle_CONSIM_853_25.robot | FAIL – New bug (I/O signals) | I/O joins `i1` / `pu-disable1` stay empty after adding the occupancy sensor (New bug). Build passes. CONSIM-8124 for I/O cannot be checked on this build (no signal is written). | 6m19s | 1 |
| 853_26 | AnalogIOVersiportRouting_CONSIM_853_26.robot | PASS – Known limitation | Analog IO rejected on CP4N (by design). | 5m22s | 1 |
| 853_27 | RelaySameDeviceTwice_CONSIM_853_27.robot | PASS (2.7552.39, not re-run) |  | 8m46s | 1 |
| 853_28 | C3RYCardRelayAllocation_CONSIM_853_28.robot | PASS (2.7552.39, not re-run) |  | 9m28s | 1 |
| 853_29 | IODeviceNoFreeVersiport_CONSIM_853_29.robot | PASS (2.7552.39, not re-run) |  | 10m52s | 1 |
| 853_30 | VersiportModeConflict_CONSIM_853_30.robot | PASS | No Versiport mode / analog rejected (by design). | 5m36s | 1 |
| 853_31 | DeleteCenIoRy104WithChildUndo_CONSIM_853_31.robot | PASS | CONSIM-8111 checks pass – Undo restores card, child device and module; build `SimplModules: 1`. Looks fixed on .58. | 5m41s | 1 |
| 853_32 | RelayModuleDirectDelete_CONSIM_853_32.robot | PASS | Module delete: no warning, device + signal stay (by design). | 5m21s | 1 |
| 853_33 | RelayDragEscapeCancel_CONSIM_853_33.robot | PASS – Known limitation | Esc during drag is a manual check; automated part (drag ended, nothing added) passes. | 4m24s | 1 |
| 853_34 | RelayIOMixedUndoRedo_CONSIM_853_34.robot | FAIL – Need to raise a bug 4 | After Undo×9 / Redo: Redo stops after 8, deleted Fireplace comes back; 3 modules with duplicate `S-2` (expected 2). Build succeeded this time (no crash). | 7m25s | 3 |

**Final status (8 Dec, 2.7552.58): 24 PASS · 10 FAIL · 0 script failures.**

| Result | Count | Tests |
|---|---|---|
| ✅ PASS (re-run on .58) | 15 | 01, 02, 05, 06, 08, 12, 15, 16, 18, 20, 26, 30, 31, 32, 33 |
| ✅ PASS (on .39, not re-run) | 9 | 11, 13, 19, 22, 23, 24, 27, 28, 29 |
| ❌ FAIL – automation/script issue | 0 | – |
| ❌ FAIL – product bug | 10 | 03, 04, 07, 09, 10, 14, 17, 21, 25, 34 |

| Bug | Status on 2.7552.58 | Tests failing |
|---|---|---|
| CONSIM-8123 (DDP on CEN-IO-RY-104) | Still failing | 21 |
| CONSIM-8124 (orphaned signals after delete) | Relays: looks fixed (03, 04 pass that check). I/O: cannot be checked (New bug hides it) | – |
| CONSIM-8111 (Undo after card delete loses modules) | **Looks fixed** – 31 passes | – |
| Need to raise a bug 1 (signal on first empty join) | **Looks fixed** – do not raise | – |
| Need to raise a bug 2 (green border on too-small port) | Still failing | 03, 04, 10 |
| Need to raise a bug 3 (Add Multiple single dialog) | Still failing | 09 |
| Need to raise a bug 4 (Undo/Redo out of sync, duplicate S-n, build crash) | Still failing | 17, 34 |
| **New bug 5** (I/O signals not routed, `[~UNUSED3~]`) | New on .58 | 07, 14, 17, 25 |

## Review log (user decisions)
| Date | Item | Decision | Tests changed |
|---|---|---|---|
| 6 Dec | No drag border on project root | Not a bug (root never highlights) | 02, 12 → expected to PASS |
| 7 Dec | Same prefix gives `Shared__A3` / `Shared__A4` | Correct: each device gets its own incremented signal (CONSIM-8110) | 03 step 7/9, 15 step 15 |
| 7 Dec | N3 variant A (card Port-04 → signal on A1) | **Real bug – not in Jira, NEEDS TO BE RAISED** (checked by user 7 Dec; variant B still to check) | none – tests keep the check |
| 7 Dec | N4 green border for 2-relay device on 1 free port | **Real bug – not in Jira. NEEDS TO BE RAISED after re-check on the latest feature PR build** | none – tests keep the check |
| 7 Dec | **Observation (user, manual):** after several double-clicks on Fireplace the prefix dialog stopped appearing | **To retry later.** Possibly CONSIM-8122 (no prefix prompt) – not seen in automation runs | – |
| 7 Dec | N6 Add Multiple ×3 on card: 1 prefix dialog, A3/A4 empty | **Real bug – reproduced by user (screenshot). Not in Jira – NEEDS TO BE RAISED.** Part 2 (overflow to CP4N Relays, ×2): also reproduced by user – 1 dialog, Port-02 device has no signal (A2 empty); same bug, add as 2nd example. The "signal written to the card symbol" seen in automation did NOT reproduce manually | none – test keeps the check |
| 7 Dec | N7 prefix accepts space / `#` / `@` / leading digit | By design – invalid characters are replaced by `_` (user) | 16 steps 5–6 → PASS expected |
| 7 Dec | N8 Copy enabled on relay device | By design – Copy needed for DDP / Paste Programming; Cut/Paste not supported on hardware nodes (user) | 18 steps 5–6 → PASS expected |
| 7 Dec | N9 Paste Programming on IO module; slot join unchanged | By design – no gating for modules; Paste Programming changes only the module (user) | 20 steps 8/11/12 → PASS expected |
| 7 Dec | N10 reproduced by user (screenshot): after Redo the dig_input module is missing from the Programming tree but its detail view exists as S-2 (same number as screen S-2); compile blocked | **Real bug – not in Jira. NEEDS TO BE RAISED** (user 7 Dec). 2nd screenshot: build still crashes after Make Complete (`KeyNotFoundException` key '28', `PropagateModuleInfosToEmbeddedModules`) | none – test keeps the check |
| 7 Dec | Action 3 of N10: deleted Fireplace leaves `FP__A1` (red) on Relays A1 | Known bug CONSIM-8124 | – |
| 7 Dec | **Note (user):** prefix `Door_` gives `Door__i1` (double `_`) | **To check later** – app always adds `_<join>` after the prefix (same as `Shared__A3`) | – |
| 7 Dec | `*!*` incomplete sign on new relay/IO modules | By design until Make Complete (user) – CONSIM-7942 not applicable | 07 step 14, 08 step 7, 14 step 21 (healer) |
| 7 Dec | Analog IO rejected on CP4N; no Versiport mode | By design – analog support is old code, to be disabled (user) | 26, 30 (healer) |
| 7 Dec | Delete module from Programming | By design – no warning, device + slot signal stay (user) | 32 (healer) |
| 7 Dec | Esc during drag (33) | Not automatable → manual check; Esc should cancel the drag (user) | 33 Esc check removed, rest kept (healer) |
| 7 Dec | One add needs 2 Undo/Redo steps | By design – Undo not fully delivered (confirmed by dev) | 05 step 8, 06 steps 10–11, 15 step 8, 17 step 8 |
| 7 Dec | CANCEL in prefix dialog still adds device + module | Correct: CANCEL only skips the signal prefix, not the device | 05 steps 16–17, 06 steps 7–8, 17 steps 6/22 |

## Steps to reproduce – failures with no Jira bug

### Before you start (same for all)
1. Open Construct 2.7552.39 → **Create New Solution** → **SIMPL Program** → control system **CP4N** → **Create**.
2. Where things are:
   - **Device Library** (Devices pane): source buttons **Crestron** / **Third-Party**, search box on top.
   - **Solution Explorer → Hardware: CP4N**: `Slot-02: Ethernet Devices`, `Slot-04: I/O Ports` (Port-01…08), `Slot-05: Relays` (Port-01…08).
   - **Open a slot/card symbol**: double-click the slot row (e.g. `Slot-05: Relays`) or the card row → joins **A1…A8** (card: A1…A4).
   - **Prefix dialog**: "Enter Default Logic Signal Prefix" (OK / CANCEL) opens after every relay/IO add.
   - **Drag border** while holding a device over a tree row: **green dashed** = can drop, **red dotted** = can't drop.
3. Devices used (Third-Party, search by name):
   - **Fireplace (1 Maintained Relay)**
   - **Generic relay-controlled device (One LOW-Voltage Relay)** (stand-in for Garage Door)
   - **Relay-Controlled Screen (2 LOW-voltage relays (up, down))** (stand-in for Motorized Screen)
   - **Generic digital input (Digital Input Control)** (stand-in for Door Sensor)

---

### N1 – removed
CANCEL in the prefix dialog keeps the device and its module (only the signal prefix is skipped) – **correct by design** (confirmed by user, 7 Dec). Tests 05, 06, 17 updated.

### N2 – removed
One device add needs 2 Undo/Redo steps – **by design for now**, Undo is not fully delivered (confirmed by dev, 7 Dec). Tests 05, 06, 15, 17 updated.

### N3 – Device signal goes to the first empty join, not its own port (tests 07, 09, 10, 14) – ✅ confirmed by user 7 Dec · **NEW BUG – NEEDS TO BE RAISED**
**Variant A – CP4N relays**
1. Double-click `Slot-05: Relays` → Relays symbol opens.
2. Click join **A1**, type `Manual_Sig`, press Enter.
3. Click `Slot-05: Relays`, double-click **Fireplace** → **OK** (lands on Port-01).
4. Double-click `Slot-05: Relays` again and look at A1 / A2.

| Expected | Actual |
|---|---|
| A1 (Port-01) shows the Fireplace signal | A1 keeps `Manual_Sig`, the Fireplace signal is on **A2** |

**Variant B – card**
1. Device Library → **Crestron** → search `CEN-IO-RY-104` → double-click (card appears under `Slot-02: Ethernet Devices` with Port-01…04).
2. Third-Party → drag **Fireplace** and drop it on the card's **Port-04** → **OK**.
3. Double-click the card row (`IP-ID-xx: CEN-IO-RY-104`) to open its symbol.

| Expected | Actual |
|---|---|
| Signal on card join **A4** | Signal on card join **A1**, A4 empty |

### N4 – Green border for a 2-relay device on a port that is too small (tests 03, 04, 10) – ✅ confirmed by user 7 Dec · **NEW BUG – raise after re-check on latest feature PR build**
1. Click `Slot-05: Relays`, double-click **Fireplace** 7 times (OK each) → Port-01…07 used, only Port-08 free.
2. Drag **Relay-Controlled Screen (2 LOW-voltage relays)** from the library and **hold** it over `Port-08` (don't release).
3. Look at the border on the Port-08 row.
4. Release the mouse.

| Expected | Actual |
|---|---|
| Red dotted border (the screen needs 2 ports) | **Green** dashed border; after release nothing is added and a "Unable to add …" toast shows |

### N5 – removed
No border on the project root while dragging is **not a bug**: the Solution Explorer root never highlights for any device (confirmed by user, 6 Dec). Tests 02 and 12 move to Test/Excel.

### N6 – Add Multiple shows only one prefix dialog (test 09) – ✅ confirmed by user 7 Dec · **NEW BUG – NEEDS TO BE RAISED**
1. Crestron source → double-click **CEN-IO-RY-104** (card under `Slot-02`).
2. Third-Party → drag **Fireplace** onto the card's **Port-01** → **OK**.
3. Click the card row to select it.
4. Hold **Shift** and double-click **Generic relay-controlled device** → "Add Multiple Devices" → number **3** → **OK**.
5. Count the prefix dialogs, then open the card symbol (double-click the card row).

| Expected | Actual |
|---|---|
| 3 prefix dialogs (one per device); card A2, A3, A4 each show a signal | **1** prefix dialog; devices are on Port-02…04 but only one gets a signal, **A4 empty** |

### N7 – removed
Prefix accepts space and special characters; the app replaces them with `_` – **by design** (confirmed by user, 7 Dec). Test 16 updated.

### N8 – removed
Only Copy is enabled on a hardware device (needed for DDP and Paste Programming); Cut/Paste are not supported for hardware nodes – **by design** (confirmed by user, 7 Dec). Test 18 updated.

### N9 – removed
Paste Programming is enabled on any module (no gating) and changes only the module, not the device/slot join – **by design** (confirmed by user, 7 Dec). Test 20 updated.

### N10 – Undo/Redo loses a module and the build crashes (test 34) – ✅ reproduced by user 7 Dec · **NEW BUG – NEEDS TO BE RAISED**
1. Click `Slot-05: Relays`, double-click **Fireplace**, prefix `FP_` → OK (Port-01).
2. Click `Slot-04: I/O Ports`, double-click **Generic digital input**, prefix `Door_` → OK (I/O Port-01).
3. Select the Fireplace on Port-01 → Delete key → **YES**.
4. Drag **Relay-Controlled Screen** onto Relays **Port-02**, prefix `Scr_` → OK.
5. Click a tree row, then click toolbar **Undo** until it is greyed out (~9 clicks).
6. Click toolbar **Redo** until it is greyed out (~9 clicks).
7. Expand **Programming** and count the modules.
8. Right-click each module → **Make Complete**, then click toolbar **Build**.

| Expected | Actual |
|---|---|
| 2 modules (digital input + screen); build OK | Digital input module **missing**; Build output: `KeyNotFoundException: The given key '22' was not present in the dictionary` (`PropagateModuleInfosToEmbeddedModules`), then "Index was outside the bounds of the array". Related to CONSIM-8111 |

## Jira bugs vs tests
| Jira | Status | Seen in tests |
|---|---|---|
| CONSIM-8124 orphaned join signals after delete | Open | 03, 04, 17, 25 |
| CONSIM-8123 DDP on CEN-IO-RY-104 | Open | 21 |
| CONSIM-8111 Undo after card delete loses modules | Open (Ready for Test) | 31 – **still fails** |
| CONSIM-7942 incomplete sign on generic IO | Open | not applicable – `*!*` on CP4N relay modules is by design (user 7 Dec) |
| CONSIM-8110 unique signal names | Open | design reference: incremented signal per device is correct (03, 15 tests updated, 7 Dec) |
| CONSIM-8120, 8122, 7994, 8109 | Open | not hit by any test (prefix prompt appeared on 2.7552) |
| CONSIM-7941 (closed) | Closed | design reference for 32 (test updated 7 Dec) |
| CONSIM-7863, 3511 (closed) | Closed | confirmed fixed (04, 17 / 11, 12 pass these steps) |
| CONSIM-4711 (closed) | Closed | not covered |

## Diff vs CCIDE_SIMPL_latest (sandbox only)
| File | Change |
|---|---|
| Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/*_CONSIM_853_NN.robot | 34 new tests |
| Resources/Keywords/IORelayDevices.robot | New shared keyword file |
| Resources/Utils/draghover.js | New: start a drag, read border, then drop or cancel |
| Data/xpath.yaml | New section `io_relay` (87 keys) appended; nothing existing changed |

Patch: `CONSIM_853_vs_latest.patch` (kept locally, not in the repo)

Sandbox tooling changed (not real code): agents/fixtures/construct.ts, agents/tools/run_robot.sh, agents/PROJECT_CONVENTIONS.md, specs/.

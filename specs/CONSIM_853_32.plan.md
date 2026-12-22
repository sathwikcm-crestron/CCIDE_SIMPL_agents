# CONSIM_853_32 – Direct module deletion from the Programming node

## Application Overview

**Re-walked live 4 Dec 2026 on Construct 2.7552.39, solution AGT_853_32 (CP4N).** Replaces the 2.7076 plan. Shared facts: N-5, N-10, N-11, B2-2, **B4-14** new.

| Field | Value |
|---|---|
| Title | Direct Module Deletion from Programming Node |
| Control system | CP4N |
| Solution | AGT_853_32 |
| Proposed file | Tests/Functional_Scripts/CONSIM_853_IO_Relay_Devices/RelayModuleDirectDelete_CONSIM_853_32.robot |
| Test data | FIREPLACE=`Fireplace (1 Maintained Relay)`, prefix `FP_` |

## Steps
| # | Step | Expected (Excel) | Observed in app | Robot-doable | Locator | Keyword reuse/new |
|---|---|---|---|---|---|---|
| S0 | Launch, create CP4N AGT_853_32, Third-Party; double-click FIREPLACE `FP_`; expand Programming | Relay 1 + module | `Port-01: (Generic) Fireplace (1 Maintained Relay)`, `S-1 : Generic Relay Control (x1) (cm)`, A1 `FP__A1` | Yes | device_on_port; programming row | Add IO Relay Device Via Double Click, Expand Hardware Tree |
| 1 | Launch | opens | – | Yes | – | – |
| 2 | Select module, Delete | warning about linked hardware **or** delete + unlink port | Delete key works on the module row → dialog **"Delete Symbol" / "Delete Symbol: S-1 : Generic Relay Control (x1) (cm)?"** YES/CANCEL – generic, **no hardware-link warning**. (Module context menu: Insert Subsystem ⌥S, Cut, Copy, Paste(dis), Paste Programming(dis), Duplicate Device Programming(dis), Edit Comment, Search And Replace, Show Detail, Comment Out Symbol, Make Complete, Delete) | Yes | NEW `io_relay.programming_module_row` `//div[contains(@class,'project-workspace-item') and @id='{module}']`; NEW `delete_symbol_dialog_text` `//div[@role='dialog']//*[contains(normalize-space(.),'Delete Symbol: {module}')]` | NEW Delete Programming Module (click row, Press Keys DELETE, YES) |
| 3 | Confirm | module removed | YES → module gone (1.06 s), Programming empty ✓ | Yes | delete dialog YES (`//div[@data-rideid='ok' and normalize-space(text())='YES']/ancestor::button[1]`) | Programming Module Count Should Be 0 |
| 4 | Relay 1 status | unlinked / empty, no crash | **Device stays on `Port-01`** (`*!*` gone, double-click opens nothing); Relays A1 keeps `FP__A1` (`route-status-error-cell`); no crash ✗ for "unlinked/empty" | Yes (check = finding) | device_on_port / empty_port_row | Port Should Be Empty (Run Keyword And Continue On Failure) |
| 5 | Compile | 0 errors, no missing symbol | Build 1.40 s → "WARNING (LGCMCVT102) Signal "FP__A1" has no driving source.", "Compile was successful.", "SimplModules: 0", "Program Warnings: 1" ✓ (0 errors) | Yes | build_success | Compile And Verify Success |

## New locators
- `io_relay.programming_module_row`, `io_relay.delete_symbol_dialog_text` (above).

## New keywords
- `Delete Programming Module    ${module}` (select, DELETE key, wait dialog ~1 s, YES, verify row gone).

## Mismatches / possible bugs
- **Bug candidate (B4-14):** a generated module can be deleted without any warning; the hardware device stays on the port without programming (dangling device, orphan slot signal). Excel accepts warning *or* unlink – the app does neither. Compile still succeeds (warning only).

**Verdict:** Automatable **Yes** | all steps doable; expected FAIL at step 4 (and step 2 only if "no warning" is judged a failure) = product issue | covered: none | effort S

## Test Scenarios

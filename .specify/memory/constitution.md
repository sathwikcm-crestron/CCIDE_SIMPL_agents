<!--
Sync Impact Report
Version change: 1.1.0 -> 1.2.0 (MINOR: materially expanded guidance on existing principles, no removals/renames)
Modified principles:
  - III. Keep Selectors and Configuration Centralized -> added requirement to prefer exact-id locators (e.g. generic_device_logic_id_match) over contains()-based locators for tree nodes whose ids contain spaces/colons, and to reuse the generic Expand Tree Node By XPath keyword instead of one-off expand scripts
  - IV. Stabilize Dynamic Electron UI State -> added requirement to accept/handle transient confirmation dialogs (e.g. Overwrite Signals?) via existing dedicated keywords rather than blind sleeps or ignoring them
  - V. Tests Must Express Intent and Isolate State -> added requirement that a test asserting a UI action is rejected/blocked MUST verify the absence of the resulting artifact in the DOM (e.g. item not added under the target), not merely that a disabled control or blocked context-menu item was shown
Added sections: none
Removed sections: none
Follow-up TODOs: none
-->
# OMNI_SIMPLE Automation Constitution

## Core Principles

### I. Preserve the Existing Automation Architecture
The repository uses Robot Framework keyword-driven and data-driven automation for the Crestron Construct Electron IDE. Tests belong under `Tests/`, reusable domain behavior under `Resources/Keywords/`, shared infrastructure in `Resources/Helper/Helpers.robot`, low-level adapters in `Resources/Utils/`, and test configuration in `Data/`. Do not introduce a parallel framework or Page Object layer unless a plan proves the current boundaries cannot support the change.

### II. Reuse Before Extending
Before adding a keyword, utility, locator, or workflow, search the repository and inspect existing consumers. Extend or reuse the owning abstraction when possible. New keywords must have one clear domain responsibility and must not duplicate behavior already provided by `Helpers.robot` or a feature keyword library.

### III. Keep Selectors and Configuration Centralized
New UI locators belong in `Data/xpath.yaml`; Shadow DOM queries belong in `Data/shadowRoot.yaml`; paths and environment configuration belong in the appropriate `Data/` files. Tests should use `${CCIDE_Locators}` and dynamic locator helpers rather than embedding brittle XPath. Prefer stable `data-*` attributes and exact identifiers over broad `contains(@id, ...)` selectors. Locators and the keywords built on them MUST be parameterized (e.g. `{slot}`, `{name}`) rather than hardcoded to one instance (one slot, one device, one control system); a keyword that accepts an argument but silently falls back to a fixed locator for every call is a defect, not a convenience. When a tree node's `id` contains spaces, colons, or other characters that make `contains()` matches ambiguous against sibling nodes (e.g. `S-1 : TC1_Programming_Folder_Comment`, `S-2 : Modules`), use an exact-id locator (e.g. `generic_device_logic_id_match`) instead of a `contains()`-based one. Expanding a collapsed tree node (folder, subsystem, or nested container) MUST reuse the existing generic `Expand Tree Node By XPath` keyword rather than a one-off click/toggle sequence duplicated per test.

### IV. Stabilize Dynamic Electron UI State
CCIDE is an Electron application with Telerik/Blazor trees and Shadow DOM components. Prefer state-based waits, bounded retries, and post-action assertions over arbitrary sleeps. Reacquire elements after tree or dialog re-renders. Platform-specific behavior for Windows and macOS must be explicit and tested on the relevant path. Solution Explorer project rows and hardware/programming sub-groups can render collapsed after import or navigation, hiding their nested content entirely from the DOM (not just visually); keywords and tests MUST explicitly check for and expand a collapsed row/sub-group before asserting on anything beneath it, and this expand behavior MUST generalize to any node the scenario references. When a paste, drag-drop, or overwrite-capable action can trigger a transient confirmation dialog (e.g. "Overwrite Signals?", "Confirm Overwrite"), tests MUST accept or dismiss it through the existing dedicated keyword (e.g. `Handle Overwrite Signals Dialog`) rather than a blind `Sleep`, an unhandled assumption the dialog never appears, or a duplicated ad hoc dialog-handling block. When a locator's failure reason is not obvious from the error message, capture and inspect the live DOM (e.g. `Execute Javascript` dumping `outerHTML` of the relevant container to a file) rather than guessing at replacement XPath.

### V. Tests Must Express Intent and Isolate State
Test cases should read as executable specifications and delegate UI mechanics to reusable keywords. Follow the established naming convention `<Feature>_<Scenario>_CONSIM_<ticket>.robot`, provide appropriate tags and teardown, avoid order dependence, and use unique solution/project data where required. Do not allow generated artifacts or stale application state to determine test outcomes. When a scenario asserts that an action (add, paste, or drag-and-drop) is rejected or blocked, the test MUST verify the absence of the resulting artifact in the DOM (e.g. the dragged symbol or module is not added under the target node) in addition to, or instead of, checking that a disabled control or blocked context-menu item was merely displayed; a disabled affordance alone does not prove the underlying operation was actually prevented.

### VI. Validate at the Narrowest Useful Scope
After a change, run the cheapest focused validation first: Robot dry run for syntax and keyword resolution, then the affected test or suite when the environment supports it. Use recorded `output.xml`, screenshots, and logs to diagnose platform failures. Do not claim a UI fix from a dry run alone.

## Technology and Platform Constraints

- Selenium is the default engine for CCIDE Electron flows. Playwright paths are permitted only where an existing test and resource already establish the boundary or a migration plan explicitly covers it.
- Robot Framework and the repository's configured Python environment are authoritative for suite execution.
- Windows and macOS branches must preserve equivalent behavior; native Windows automation must remain separate from browser automation.
- Do not modify unrelated tests, generated reports, binary test data, or user changes while implementing a feature.

## Spec-Driven Workflow

For a new feature, substantial refactor, or cross-cutting stability change:

1. `/speckit-specify` defines the behavior and acceptance criteria without prematurely choosing implementation details.
2. `/speckit-clarify` resolves platform, teardown, data, and compatibility ambiguities.
3. `/speckit-plan` binds the work to existing Robot keywords, YAML locators, Python utilities, and platform paths.
4. `/speckit-tasks` orders locator, keyword, test, cleanup, and validation work.
5. `/speckit-analyze` checks consistency and coverage before implementation.
6. `/speckit-implement` makes the smallest changes that satisfy the tasks.
7. `/speckit-checklist` reviews locator centralization, reuse, naming, teardown, waits, and assertions.
8. `/speckit-converge` checks the implementation against the artifacts and records remaining work.

Feature artifacts belong under `specs/<feature-slug>/` and should remain reviewable alongside code changes.

## Governance

This constitution supplements `Agent/AGENT.md`, which remains the repository's detailed architecture handbook. When guidance conflicts, preserve the narrower existing repository convention and document the exception in the plan. Amendments require an explicit rationale, affected artifacts, migration impact, and focused validation. Every completed feature must leave its specification, plan, tasks, and validation evidence internally consistent.

**Version**: 1.2.0 | **Ratified**: 2026-09-08 | **Last Amended**: 2026-09-22

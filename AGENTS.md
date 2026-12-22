# AGENTS.md – CCIDE SIMPL automation sandbox (Playwright agents → Robot Framework)

**Team:** **Maverick** (lead, `.github/agents/maverick.agent.md` – the main chat agent) · **planner** · **generator** · **healer** (`.github/agents/`).

This folder is a **sandbox copy** of the SVN code `CCIDE_SIMPL` (exported from `/Users/admin/Omni_Codebase/CCIDE_SIMPL_latest`, r94770, **no SVN link**).
Goal: turn manual functional test cases (Excel) into automated **Robot Framework** tests, using the Playwright test agents only to **explore the live app**.

## Hard rules
- Work only inside this folder. Never change `/Users/admin/Omni_Codebase/CCIDE_SIMPL_latest`, `/Users/admin/Omni_Codebase/CCIDE_SIMPL` or `/Users/admin/Omni_Execution/CCID_SIMPL`. Never run `svn commit`. Never touch Jenkins.
- Deliverables are `.robot` files in our existing style – **not** Playwright `.spec.ts` files. Playwright specs in `agents/explore/` are only scratch/proof.
- Never run the full suite. Max 2 tests per run, via `agents/tools/run_robot.sh`.
- Solutions created by agents/tests must be named `AGT_<CONSIM id>` (the runner deletes only `AGT_*`).
- Every ⛔ is a hard stop: wait for the user, never pick defaults for a ⛔ decision.
- Only one Construct instance at a time: close Playwright sessions (`browser_close`) before running Robot, and vice versa.
- Do not edit the installed app (`appsettings.json` etc.). If `ShowApplicationMenu` / `IsHeadlessRunEnabled` are not true, tell the user.
- Never print or store secrets. Ask the user when app behaviour is unclear – do not guess.
- Replies: short, tables/bullets.

## Read first (in this order)
1. `docs/knowledge/README.md`, then all of `docs/knowledge/` (especially `02_Framework_How_It_Works.md`, `04_Mac_Machine_Setup.md`, `05_Problems_and_Fixes.md` incl. section F, `06_Run_History_and_Test_Status.md`).
2. `docs/notes/` (how the app opens, folder structure, lessons from CONSIM 5828, xpath audit).
3. `agents/PROJECT_CONVENTIONS.md` (how our tests must look) – verify it against real files and fix it if wrong.
4. Code: `Resources/Keywords/ApplicationLaunchSelenium.robot`, `Resources/Keywords/CreateProjectSelenium.robot`, `Resources/Helper/Helpers.robot`, `Data/xpath.yaml`, `Data/shadowRoot.yaml`, `Resources/Utils/mac_compat.py`, and 10+ files in `Tests/`.

## The app
- Crestron Construct = Electron 23 (Chrome 110). Mac build may be native arm64 (PR) in `~/Applications` or Intel/universal in `/Applications`.
- UI is served from `http://localhost:8001/` inside the app. **Never `browser_navigate` anywhere** – it breaks the app. Use clicks/keys only.
- Start page ready = element `#OpenExistingSolution`.
- Panes use Infragistics dock manager (`igc-*`) with **shadow DOM**. Playwright pierces shadow DOM automatically; our Robot code cannot with XPath → those elements need a `dom:` JS path in `Data/shadowRoot.yaml` (`${CCIDE_ShadowRoot}`).
- Native macOS dialogs (save/close prompts) are not in the DOM – Robot handles them with osascript helpers.

## Tools in this sandbox
| Need | Use |
|---|---|
| Explore live app with agents | `seed.spec.ts` (launches Construct in Playwright **Electron mode** via `agents/fixtures/construct.ts`) + MCP server `playwright-test` (`.vscode/mcp.json`) |
| Check agent tools work | `node agents/tools/check-agent-tools.js` (Construct closed) |
| Read Excel test cases | put files in `agents/excel/`, run `agents/.venv-tools/bin/python agents/tools/read_excel.py` → `agents/excel/parsed/*.md|json` |
| Run 1–2 Robot tests | `agents/tools/run_robot.sh <id> [<id>]` (finds the app, path override, clears `AGT_*`, results in `agents/robot-results/`) ; `CRASH_FLAG=off` to launch without `--js-flags=--single-threaded` |
| Robot env | `/Users/admin/Downloads/CCIDE/.venv-rf6` (Python 3.11, RF 6.0.1, Selenium 4.9.1, SeleniumLibrary 6.2.0); ChromeDriver 110 at `/usr/local/bin/chromedriver` |

Why Electron mode: attaching Playwright to a running app over CDP fails ("Browser context management is not supported"). The fixture launches the app itself and hooks the agent tools into the Electron context (uses a Playwright internal – re-check after upgrading `@playwright/test`, currently 1.65.2).

## Workflow (stop at ⛔ for user review)
```mermaid
flowchart TD
    IN[User: Excel + bug summary<br/>build installed] --> M0[Maverick: setup check, parse Excel,<br/>save bug summary]
    M0 --> P[planner: functional plans per case<br/>+ exploratory charters in the last batch]
    P --> R1{⛔ user reviews plans + charters}
    R1 --> G[generator: Robot tests]
    G --> H[healer: run, fix, classify fails]
    H --> X[planner: run approved charters]
    X --> R2{⛔ user reviews mismatches + findings}
    R2 --> B[Maverick: ask latest open/closed bugs]
    B --> REP[Maverick: final report + diff]
```

| # | Step | Who | Output |
|---|---|---|---|
| 0 | **Learn** (first time / after big changes) – read the files above; check `agents/PROJECT_CONVENTIONS.md` against real tests. ⛔ | Maverick | conventions + open questions |
| 1 | **Intake** – user gives the Excel and a **bug summary** of the story (open + closed bugs, plain text; no Jira MCP yet). Check build version, flags, Construct closed, agent tools (`check-agent-tools.js`), that the story's devices/features exist. Parse Excel, confirm columns ID / title / steps / expected, one file per case `agents/excel/parsed/cases/CONSIM_<story>_<NN>.md`. Save the bug summary as `agents/jira/CONSIM_<story>_bugs.md`. Fix the story folder name `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/` and the tags `functional    CONSIM-<story>` (only these 2) – run a whole story with `robot -i CONSIM-<story> Tests`. ⛔ if anything is unclear | Maverick | case files, bug file |
| 2 | **Plan** – functional plans per case in batches (one Construct session per batch); mismatches linked to a Jira bug or "no Jira bug". In the **last batch**, the same session also writes the **exploratory charters** (max 5, 1 h total, from the user story, customer workflows, Excel gaps, open-bug areas) | planner | `specs/CONSIM_<story>_<NN>.plan.md`, `_shared.md`, `_exploratory.plan.md` |
| 3 | ⛔ **Review 1** – Maverick shows one table: id \| title \| Automatable \| reason \| existing coverage \| effort \| mismatches (Jira/no bug), plus the charters. User approves cases + charters and decides app-vs-Excel questions | user | approved list |
| 4 | **Generate** – Robot tests for approved cases, our style, `# Expected to fail: CONSIM-xxxx / no Jira bug` on mismatch checks | generator | `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/*.robot`, keywords, locators |
| 5 | **Heal** – run with `run_robot.sh` (max 2), fix script problems (max 3 runs), classify product fails (Jira ID or repro steps) | healer | PASS/FAIL per test |
| 6 | **Explore** – run the approved charters (1 h) | planner | `specs/CONSIM_<story>_exploratory.findings.md` |
| 7 | ⛔ **Review 2** – user reviews mismatches + exploratory findings; decides which findings become new tests (→ steps 4–5) or stay manual | user | decisions |
| 8 | **Bug summary** – Maverick asks the user for the **current** open and closed bugs of the story | Maverick | updated bug file |
| 9 | **Report** – `agents/reports/CONSIM_<story>_report.md`: first table id \| file \| Result (`PASS` / `FAIL – CONSIM-xxxx` / `FAIL – no Jira bug (Nx)` / `FAIL – Test/Excel`) \| explanation \| time \| runs; steps to reproduce for every "no Jira bug"; Jira bugs vs tests; exploratory findings; diff vs `CCIDE_SIMPL_latest` (`.patch`). Do not copy anything into the real code | Maverick | report + patch |

Notes: Playwright specs are never deliverables. Re-running `npx playwright init-agents` would recreate the default `playwright-test-*` agents – do not; ours replace them.

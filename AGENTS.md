# AGENTS.md – CCIDE SIMPL automation sandbox (Playwright agents → Robot Framework)

**Team:** **Maverick** (lead, `.github/agents/maverick.agent.md` – the main chat agent) · **planner** · **generator** · **healer** (`.github/agents/`).

This folder is a **sandbox copy** of the SVN code `CCIDE_SIMPL` (r94770, **no SVN link**). It works on **Windows and macOS**.

| | macOS | Windows |
|---|---|---|
| Real code (SVN) – read only | `/Users/admin/Omni_Codebase/CCIDE_SIMPL_latest`, `/Users/admin/Omni_Codebase/CCIDE_SIMPL` | `..\CCIDE_SIMPL` |
| Other folders – do not touch | `/Users/admin/Omni_Execution/CCID_SIMPL` | `..\CCIDE_SIMPL1` (user's playground) |
| Python command | `python3` | `python` |

These folders exist only on some machines. If they are missing, skip them; nothing here needs them except the diff in the final report.

Commands below are written with `python`; on macOS type `python3`. The tools switch to `.venv` by themselves.
Goal: turn manual functional test cases (Excel) into automated **Robot Framework** tests, using the Playwright test agents only to **explore the live app**.

## Hard rules
- **Setup first:** no planning, writing or running before `python agents/tools/setup.py` says `READY` (see Machine setup).
- Work only inside this folder. Never change the real code or the other folders in the table above. Never run `svn commit`. Never touch Jenkins.
- Deliverables are `.robot` files in our existing style – **not** Playwright `.spec.ts` files. Playwright specs in `agents/explore/` are only scratch/proof.
- Never run the full suite. Max 2 tests per run, via `agents/tools/run_robot.py`.
- Solutions created by agents/tests must be named `AGT_<CONSIM id>` (the runner deletes only `AGT_*`).
- Every ⛔ is a hard stop: wait for the user, never pick defaults for a ⛔ decision.
- Only one Construct instance at a time: close Playwright sessions (`browser_close`, then `python agents/tools/setup.py --close`) before running Robot, and vice versa.
- Closing Construct can lose unsaved work: if the user may have it open, ask before `--close` or a setup that must change settings.
- Do not edit the installed app. Only exception (user, 22 Dec 2026): `setup.py` sets `ShowApplicationMenu` and `IsHeadlessRunEnabled` to true, with Construct closed.
- Never print or store secrets. Ask the user when app behaviour is unclear – do not guess.
- **Show progress:** `agents/PROGRESS.md` is the live status the user keeps open. `run_robot.py` writes it during Robot runs; planner and generator update it after every case (planner also every few steps): phase, case x of y, step x of y, last update time. Give a time left only when an earlier run gives a basis for it.
- Replies: short, tables/bullets.

## Machine setup (step 0 of every session, before any work)
Run `python agents/tools/setup.py`. It finds the OS, checks every point and fixes what it can. Any `MISSING` left → show it to the user and stop.

| Check | Fixed automatically? |
|---|---|
| OS (Windows / macOS) | – |
| `.venv` in this folder, made on this OS with **Python 3.11** (Robot 6.0.1 breaks on 3.12+) | Yes – installs Python 3.11 (winget / brew) and creates `.venv` |
| Python packages (`agents/requirements.txt`) | Yes |
| Node.js | No – user installs it |
| Playwright + its MCP server (`node_modules`) | Yes – `npm ci` |
| `playwright-test` in `.vscode/mcp.json` | No – restore from git |
| Construct installed + version | No – user installs the build |
| ChromeDriver matches Construct's Chrome (110) | Yes – into `.venv` |
| `ShowApplicationMenu`, `IsHeadlessRunEnabled` = true (reset by every Construct install) | Yes – closes Construct first |
| Construct closed | No – ask the user, then `setup.py --close` |

| Option | Use |
|---|---|
| `--check` | Only look, change nothing |
| `--live` | Also open Construct once and prove the Playwright tools work: first time on a machine, after a new build, or when the tools fail |
| `--close` | Close every Construct process |

**Housekeeping (automatic):** every setup run (not `--check` or `--close`) keeps the **last 5** Robot runs in `agents/robot-results/` and deletes the older ones, and deletes `.playwright-mcp/` files older than 1 day. Neither goes to git. Need an older run as proof → copy it out of `agents/robot-results/` first.

Setup cannot check these – ask the user: `playwright-test` is started in VS Code (Configure Tools), Construct was opened once by hand (licence accepted), screen stays unlocked during runs.

## Read first (in this order)
1. `docs/knowledge/README.md`, then all of `docs/knowledge/` (especially `02_Framework_How_It_Works.md`, `04_Mac_Machine_Setup.md`, `05_Problems_and_Fixes.md` incl. section F, `06_Run_History_and_Test_Status.md`).
2. `docs/notes/` (how the app opens, folder structure, lessons from CONSIM 5828, xpath audit).
3. `agents/PROJECT_CONVENTIONS.md` (how our tests must look) – verify it against real files and fix it if wrong.
4. Code: `Resources/Keywords/ApplicationLaunchSelenium.robot`, `Resources/Keywords/CreateProjectSelenium.robot`, `Resources/Helper/Helpers.robot`, `Data/xpath.yaml`, `Data/shadowRoot.yaml`, `Resources/Utils/mac_compat.py`, and 10+ files in `Tests/`.

## The app
- Crestron Construct = Electron 23 (Chrome 110). Windows: `%LOCALAPPDATA%\Programs\Crestron Construct`. Mac build may be native arm64 (PR) in `~/Applications` or Intel/universal in `/Applications`.
- UI is served from `http://localhost:8001/` inside the app. **Never `browser_navigate` anywhere** – it breaks the app. Use clicks/keys only.
- Start page ready = element `#OpenExistingSolution`.
- Panes use Infragistics dock manager (`igc-*`) with **shadow DOM**. Playwright pierces shadow DOM automatically; our Robot code cannot with XPath → those elements need a `dom:` JS path in `Data/shadowRoot.yaml` (`${CCIDE_ShadowRoot}`).
- Native macOS dialogs (save/close prompts) are not in the DOM – Robot handles them with osascript helpers.
- Windows: Playwright starts Construct through a `cmd.exe` that exits at once and then loses it. `agents/fixtures/construct.ts` tracks the real process and closes it with the session; without that Construct stays open and shows `EPIPE: broken pipe`.

## Tools in this sandbox
| Need | Use |
|---|---|
| Explore live app with agents | `seed.spec.ts` (launches Construct in Playwright **Electron mode** via `agents/fixtures/construct.ts`) + MCP server `playwright-test` (`.vscode/mcp.json`) |
| Prepare / check the machine | `python agents/tools/setup.py` (see Machine setup) |
| Check agent tools work | `python agents/tools/setup.py --live` (Construct closed) |
| Read Excel/CSV test cases | put files in `agents/excel/`, run `python agents/tools/read_excel.py [file or folder]` → `agents/excel/parsed/*.md|json` |
| Run 1–2 Robot tests | `python agents/tools/run_robot.py <id> [<id>]` (finds the app, clears `AGT_*`, results in `agents/robot-results/`); syntax check only: add `-- --dryrun`. macOS: `run_robot.sh` still works; `CRASH_FLAG=off` launches without `--js-flags=--single-threaded` |
| Count regression tags | `python agents/tools/tag_counts.py` |
| Robot env | `.venv` in this folder (Python 3.11, RF 6.0.1, Selenium 4.9.1, SeleniumLibrary 6.2.0); ChromeDriver 110 |

Why Electron mode: attaching Playwright to a running app over CDP fails ("Browser context management is not supported"). The fixture launches the app itself and hooks the agent tools into the Electron context (uses a Playwright internal – re-check after upgrading `@playwright/test`, currently 1.65.2).

## Two kinds of work
| | User story (functional) | **Regression** |
|---|---|---|
| Input | 1 Excel with all cases + bug summary | **1 Excel = 1 test case**; no bug summary needed at the start |
| ID | `<story>_<NN>` | `<id>` = the regression test's CONSIM number |
| Case file | `agents/excel/parsed/cases/CONSIM_<story>_<NN>.md` | `agents/excel/parsed/cases/CONSIM_<id>.md` |
| Plan | `specs/CONSIM_<story>_<NN>.plan.md` | `specs/CONSIM_<id>.plan.md` |
| Test | `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/` | `Tests/<Area>/<ShortName>_CONSIM_<id>.robot` (Maverick proposes the area, user confirms at Review 1) |
| Tags | `functional    CONSIM-<story>` | `regression` only; the rest is decided at the end (below) |
| Exploratory charters + run (step 6) | Yes | **No** |
| Review 1, generate, heal, Review 2 (mismatches), bug summary, report | Yes | Yes (`CONSIM_<id>` instead of `CONSIM_<story>` in file names) |

**Regression tags – last step, after the results:** run `python agents/tools/tag_counts.py`, show the user the table and the emptiest `vm / run / tagN` slot, and propose the full line `regression    <area>    vm#    run#    tag#`. ⛔ User decides → write the tags → run the script again and update the numbers in `agents/PROJECT_CONVENTIONS.md`.

## Workflow (stop at ⛔ for user review)
The steps are written for a user story; for regression apply the table above.
```mermaid
flowchart TD
    S[setup.py says READY] --> IN[User: Excel + bug summary<br/>build installed] --> M0[Maverick: parse Excel,<br/>save bug summary]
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
| 0 | **Machine setup** – `python agents/tools/setup.py` until `READY` | Maverick | ready machine |
| 0b | **Learn** (first time / after big changes) – read the files above; check `agents/PROJECT_CONVENTIONS.md` against real tests. ⛔ | Maverick | conventions + open questions |
| 1 | **Intake** – user gives the Excel and a **bug summary** of the story (open + closed bugs, plain text; no Jira MCP yet). Note the build version printed by setup and check that the story's devices/features exist. Parse Excel, confirm columns ID / title / steps / expected, one file per case `agents/excel/parsed/cases/CONSIM_<story>_<NN>.md`. Save the bug summary as `agents/jira/CONSIM_<story>_bugs.md`. Fix the story folder name `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/` and the tags `functional    CONSIM-<story>` (only these 2) – run a whole story with `robot -i CONSIM-<story> Tests`. ⛔ if anything is unclear | Maverick | case files, bug file |
| 2 | **Plan** – functional plans per case in batches (one Construct session per batch); mismatches linked to a Jira bug or "no Jira bug". In the **last batch**, the same session also writes the **exploratory charters** (max 5, 1 h total, from the user story, customer workflows, Excel gaps, open-bug areas) | planner | `specs/CONSIM_<story>_<NN>.plan.md`, `_shared.md`, `_exploratory.plan.md` |
| 3 | ⛔ **Review 1** – Maverick shows one table: id \| title \| Automatable \| reason \| existing coverage \| effort \| mismatches (Jira/no bug), plus the charters. User approves cases + charters and decides app-vs-Excel questions | user | approved list |
| 4 | **Generate** – Robot tests for approved cases, our style, `# Expected to fail: CONSIM-xxxx / no Jira bug` on mismatch checks | generator | `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/*.robot`, keywords, locators |
| 5 | **Heal** – run with `run_robot.py` (max 2), fix script problems (max 3 runs), classify product fails (Jira ID or repro steps) | healer | PASS/FAIL per test |
| 6 | **Explore** – run the approved charters (1 h) | planner | `specs/CONSIM_<story>_exploratory.findings.md` |
| 7 | ⛔ **Review 2** – user reviews mismatches + exploratory findings; decides which findings become new tests (→ steps 4–5) or stay manual | user | decisions |
| 8 | **Bug summary** – Maverick asks the user for the **current** open and closed bugs of the story | Maverick | updated bug file |
| 9 | **Report** – `agents/reports/CONSIM_<story>_report.md`: first table id \| file \| Result (`PASS` / `FAIL – CONSIM-xxxx` / `FAIL – no Jira bug (Nx)` / `FAIL – Test/Excel`) \| explanation \| time \| runs; steps to reproduce for every "no Jira bug"; Jira bugs vs tests; exploratory findings; diff vs the real code (`.patch`). Do not copy anything into the real code | Maverick | report + patch |

Notes: Playwright specs are never deliverables. Re-running `npx playwright init-agents` would recreate the default `playwright-test-*` agents – do not; ours replace them.

# START HERE

AI agents turn manual test cases (Excel/CSV) into **Robot Framework** tests for Crestron Construct. Works on Windows and macOS.

## 0. New laptop (one time)
| # | Do this | Windows | macOS |
|---|---|---|---|
| 1 | Install Git, VS Code, Node.js LTS | git-scm.com, code.visualstudio.com, nodejs.org | same |
| 2 | Install **Python 3.11** (not newer: Robot 6.0.1 breaks on 3.12+) | python.org, tick "Add to PATH" | `brew install python@3.11` |
| 3 | Install Crestron Construct, open it once, accept the licence, close it | your test build | your test build |
| 4 | Get access to the repo, then clone it | `git clone git@github.com:sathwikcm-crestron/CCIDE_SIMPL_agents.git` | same |
| 5 | Open the folder in VS Code, sign in to GitHub Copilot, install the recommended extensions | popup, or Extensions → `@recommended` | same |
| 6 | Run the setup in the VS Code terminal until it says `READY` | `python agents/tools/setup.py --live` | `python3 agents/tools/setup.py --live` |

- Step 6 creates `.venv`, installs all packages, Playwright and ChromeDriver, and sets the two Construct settings. The first time takes several minutes. `--live` opens Construct once.
- `MISSING` on a line → that line says what to do. Then run it again.
- You do **not** need SVN, the real code folder or Jenkins to write and run tests here.

## 1. Before every session
| Check | How |
|---|---|
| Construct saved and closed | the agents start it themselves |
| Machine ready | Terminal: `python agents/tools/setup.py` (macOS: `python3`) → `READY`. Maverick also runs this first |
| `playwright-test` running | `Ctrl/Cmd+Shift+P` → `MCP: List Servers` → `playwright-test` → Start Server (it is the tool the agents use to click in Construct) |
| Excel/CSV files | copy into `agents/excel/`; regression files are named `CONSIM-<id>` with the columns `Action` and `Expected Result` |
| Bug summary (user story only) | open + closed bugs of the story (plain text, like Jira titles + 2-line description + status) |
| Chat agent | pick **Maverick** in the Copilot Chat agent picker |

## 2. Prompt to paste into Copilot Chat (agent: Maverick)
```text
Story CONSIM-<story>. Follow AGENTS.md exactly. Work only in this sandbox.
Excel: agents/excel/<file>.xlsx
Bug summary (open + closed):
<paste here>
Start with the machine setup, then step 1 (Intake), and stop at every ⛔.
```

Regression (1 file = 1 test; a folder with several files also works):
```text
Regression test CONSIM-<id>. Follow AGENTS.md exactly. Work only in this sandbox.
Excel: agents/excel/<file or folder>
Feature area: <for example Symbol Detail Editing>
Start with the machine setup, then step 1 (Intake), and stop at every ⛔.
```

Flow: setup → Intake → planner (functional plans + exploratory charters) → ⛔ review → generator → healer → planner explores → ⛔ review → Maverick asks for the latest bugs → report. Details: `AGENTS.md` → Workflow.

**See what is going on:** keep `agents/PROGRESS.md` open (right-click → Open Preview). It shows the case, the step, the last update time and, from the second run of a test, the time left.

## 3. Folder map
| Path | What |
|---|---|
| `AGENTS.md` | Rules, app facts, tools, workflow (auto-read by Copilot) |
| `docs/knowledge/`, `docs/notes/` | Everything learned so far (problems, fixes, framework, Mac setup) |
| `agents/PROJECT_CONVENTIONS.md` | How our Robot tests must look |
| `.github/agents/` | **Maverick** (lead) + planner, generator (writes Robot), healer (runs/fixes Robot) |
| `seed.spec.ts`, `agents/fixtures/construct.ts` | Launch Construct in Playwright Electron mode for the agents |
| `agents/tools/` | `setup.py` (prepare the machine), `read_excel.py`, `run_robot.py`, `tag_counts.py`, `check-agent-tools.js` |
| `specs/` | Plans, shared facts, exploratory charters + findings |
| `agents/jira/` | Bug summary per story (`CONSIM_<story>_bugs.md`) |
| `agents/reports/` | Final report + patch per story |
| `agents/explore/` | Scratch Playwright specs (not deliverables) |
| `agents/robot-results/` | Robot run outputs (stay on your laptop, not in git) |
| `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/` | All scripts generated for a user story (e.g. `CONSIM_853_IO_Relay_Devices`); tags only `functional    CONSIM-<story>` → run one story: `robot -i CONSIM-853 Tests` |
| `Tests/`, `Resources/`, `Data/` | Copy of the real code (r94770) |

## 4. Compare with the real code later (only if you have it)
macOS: `diff -ru /Users/admin/Omni_Codebase/CCIDE_SIMPL_latest/Tests Tests` (same for `Resources`, `Data`).
Windows: VS Code → compare with `..\CCIDE_SIMPL` (read only).

# CCIDE SIMPL Agents

AI agents that turn manual test cases (Excel/CSV) into automated **Robot Framework** tests for **Crestron Construct**.
Works on **Windows and macOS**, inside VS Code with GitHub Copilot.

**New here? Start with [START_HERE.md](START_HERE.md).**

## How it works

```mermaid
flowchart LR
    A[Excel / CSV<br/>test cases] --> B[planner<br/>walks the live app]
    B --> C{{You review<br/>the plans}}
    C --> D[generator<br/>writes Robot tests]
    D --> E[healer<br/>runs and fixes]
    E --> F{{You review<br/>the failures}}
    F --> G[Report]
```

| Agent | Job |
|---|---|
| **Maverick** | Lead: prepares the machine, runs the flow, stops for your review |
| **planner** | Tries every step in Construct and writes a plan |
| **generator** | Writes the `.robot` test from the approved plan |
| **healer** | Runs the test, fixes script problems, separates out product bugs |

Playwright is used only to explore the app. The result is always a Robot Framework test.

## Requirements

| Need | Note |
|---|---|
| Windows or macOS | |
| Git, VS Code with GitHub Copilot, Node.js LTS | |
| Python **3.11** | Robot Framework 6.0.1 breaks on 3.12 and newer |
| Crestron Construct | Installed and opened once by hand (licence accepted) |

The setup script installs everything else.

## Quick start

```sh
git clone https://github.com/sathwikcm-crestron/CCIDE_SIMPL_agents.git
cd CCIDE_SIMPL_agents
python agents/tools/setup.py --live     # macOS: python3
```

1. Close Construct, then run the setup until it says `READY`. A line marked `MISSING` tells you what to do.
2. Put your test cases in `agents/excel/`.
3. In Copilot Chat, pick the agent **Maverick** and paste a prompt from [START_HERE.md](START_HERE.md).
4. Keep `agents/PROGRESS.md` open to follow the work.

## Two kinds of work

| | User story | Regression |
|---|---|---|
| Input | One Excel with all cases + bug summary | One file per test, named `CONSIM-<id>` |
| Output | `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/` | `Tests/<Area>/<ShortName>_CONSIM_<id>.robot` |
| Exploratory testing | Yes | No |

## Commands

On macOS use `python3`. The tools use `.venv` by themselves, so you don't need to activate it.

| Command | What it does |
|---|---|
| `python agents/tools/setup.py` | Checks the machine and fixes what it can |
| `python agents/tools/setup.py --check` | Only checks, changes nothing |
| `python agents/tools/setup.py --close` | Closes Construct (save your work first) |
| `python agents/tools/read_excel.py [file or folder]` | Reads the test cases |
| `python agents/tools/run_robot.py <id> [<id>]` | Runs 1 or 2 tests |
| `python agents/tools/run_robot.py <id> -- --dryrun` | Checks the syntax without starting Construct |
| `python agents/tools/tag_counts.py` | Counts the regression tests per machine tag |

## Folders

| Path | What is inside |
|---|---|
| `.github/agents/` | The four agents |
| `agents/tools/` | Setup, runner and Excel reader |
| `agents/excel/` | Your test cases |
| `agents/reports/` | Final reports |
| `specs/` | Test plans |
| `Tests/` | Robot tests |
| `Resources/` | Shared Robot keywords and Python helpers |
| `Data/` | Locators and test data |
| `docs/` | Background knowledge: framework, known problems and fixes |

## Rules

- This repo is a working copy. Finished tests are moved to the real code base by hand.
- Run at most 2 tests at a time, never the full suite.
- Only one Construct window at a time. A test run closes and restarts the app.
- Never commit passwords, tokens or run results.

The full rules are in [AGENTS.md](AGENTS.md), the test style is in [agents/PROJECT_CONVENTIONS.md](agents/PROJECT_CONVENTIONS.md).

## Common problems

| You see | Do this |
|---|---|
| `NOT READY` | Fix the lines marked `MISSING`, run the setup again |
| `Construct is already running` | Save your work, then `setup.py --close` |
| The agents have no Playwright tools | `Ctrl/Cmd+Shift+P` → `MCP: List Servers` → `playwright-test` → Start Server |
| RobotCode says `.venv` has no Robot Framework | Wait until the setup has finished, then press **Retry** |

# START HERE

## 1. Before you start
| Check | How |
|---|---|
| Open this folder in VS Code | File → Open Folder → `/Users/admin/Omni_Codebase/CCIDE_SIMPL_agents` |
| Construct installed, both settings true | `ShowApplicationMenu` and `IsHeadlessRunEnabled` (see `docs/knowledge/04_Mac_Machine_Setup.md`) |
| Construct closed | the agents start it themselves |
| Agent tools work | Terminal: `node agents/tools/check-agent-tools.js` → `OK: agent tools see the Crestron Construct start page` |
| MCP server running | Chat → Configure Tools → `playwright-test` enabled (from `.vscode/mcp.json`) |
| Excel files | copy into `agents/excel/` |
| Bug summary | open + closed bugs of the story (plain text, like Jira titles + 2-line description + status) |
| Chat agent | pick **Maverick** in the Copilot Chat agent picker |

## 2. Prompt to paste into Copilot Chat (agent: Maverick)
```text
Story CONSIM-<story>. Follow AGENTS.md exactly. Work only in this sandbox.
Excel: agents/excel/<file>.xlsx
Bug summary (open + closed):
<paste here>
Start with step 1 (Intake) and stop at every ⛔.
```

Flow: Intake → planner (functional plans + exploratory charters) → ⛔ review → generator → healer → planner explores → ⛔ review → Maverick asks for the latest bugs → report. Details: `AGENTS.md` → Workflow.

## 3. Folder map
| Path | What |
|---|---|
| `AGENTS.md` | Rules, app facts, tools, workflow (auto-read by Copilot) |
| `docs/knowledge/`, `docs/notes/` | Everything learned so far (problems, fixes, framework, Mac setup) |
| `agents/PROJECT_CONVENTIONS.md` | How our Robot tests must look |
| `.github/agents/` | **Maverick** (lead) + planner, generator (writes Robot), healer (runs/fixes Robot) |
| `seed.spec.ts`, `agents/fixtures/construct.ts` | Launch Construct in Playwright Electron mode for the agents |
| `agents/tools/` | `read_excel.py`, `run_robot.sh`, `check-agent-tools.js` |
| `specs/` | Plans, shared facts, exploratory charters + findings |
| `agents/jira/` | Bug summary per story (`CONSIM_<story>_bugs.md`) |
| `agents/reports/` | Final report + patch per story |
| `agents/explore/` | Scratch Playwright specs (not deliverables) |
| `agents/robot-results/` | Robot run outputs |
| `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/` | All scripts generated for a user story (e.g. `CONSIM_853_IO_Relay_Devices`); tags only `functional    CONSIM-<story>` → run one story: `robot -i CONSIM-853 Tests` |
| `Tests/`, `Resources/`, `Data/` | Copy of the real code (r94770) |

## 4. Compare with the real code later
`diff -ru /Users/admin/Omni_Codebase/CCIDE_SIMPL_latest/Tests Tests` (same for `Resources`, `Data`).

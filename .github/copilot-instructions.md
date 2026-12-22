# Copilot instructions
Follow `AGENTS.md` in the repo root (team, rules, app facts, tools, workflow) and `agents/PROJECT_CONVENTIONS.md` (test style).
Team: **Maverick** (lead) · planner · generator (writes Robot) · healer (runs/fixes Robot) – `.github/agents/`.
First step of every session: `python agents/tools/setup.py` (Windows + macOS) must say `READY`.
Key rules: sandbox only, no svn commit, Robot Framework is the deliverable, max 2 tests per run via `agents/tools/run_robot.py`, never `browser_navigate` in the Construct app, every ⛔ is a hard stop for the user, ask for the latest bug summary before the final report, short answers in tables.
User-story scripts go to `Tests/Functional_Scripts/CONSIM_<story>_<Feature_Name>/` with exactly 2 tags: `functional    CONSIM-<story>`.

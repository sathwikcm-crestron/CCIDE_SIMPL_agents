# 09 – Working rules and user preferences

Agreed with the user (sathwik.cm) during Oct–Nov 2026. Any assistant/chat working in this workspace must follow them.

## 1. Safety
- **Never modify this workspace** (`/Users/admin/Omni_Execution/CCID_SIMPL`) or `/Users/admin/Omni_Codebase/CCIDE_SIMPL` without explicit approval. Use `CCIDE_SIMPL_latest` or `/tmp` copies for experiments. A Jenkins checkout into this folder would erase local work.
- Before **any** Jenkins trigger, SVN commit, job config change, or code change: give a short bullet plan (what is removed / kept / changed) and wait for "go". When the user says "DO NOT CHANGE / just answer" – only answer.
- Don't trigger runs when the Mac is needed for manual testing; ask first. Don't start a second run while one is going (they kill each other's chromedriver).
- Back up Jenkins job/view configs before editing (session folder or `Notes/Knowledge/jenkins-jobs/`).
- Don't delete Jenkins jobs; remove them from views instead.
- Never write or paste secrets (SMB password, agent secret, dashboard password, SVN password). Passwords are typed by the user in secure prompts only.

## 2. Evidence
- Prove a cause before claiming it: A/B runs (feature on/off on same Mac/build), logs, screenshots, `output.xml`.
- Say clearly what is proven vs likely vs unknown.
- Don't patch teammate-owned code (e.g. `mac_compat.py`); send them evidence + suggested fix.
- Compare against the latest SVN (`svn cat -r HEAD`), not files from Downloads.
- A dry run is not a UI fix; confirm with a real run.

## 3. Communication style
- Few simple words; tables, bullets, mermaid diagrams; no long paragraphs.
- When unsure how the app/domain behaves, ask the user a targeted question.
- Questions to the user go through a form, but the steps/context must be shown in normal chat first.

## 4. Regression test writing (user preference)
- Step 1 is one common launch/setup step.
- Each test has 15–17 steps; fewer than 7 tests per feature.
- Keep plans short; no big coverage matrices.
- Follow `.specify/memory/constitution.md` (keyword reuse, central locators in `Data/xpath.yaml`, state-based waits, one test per file `<Feature>_<Scenario>_CONSIM_<ticket>.robot`).

## 5. Things the user decided
| Decision | Date |
|---|---|
| M5 jobs self-contained (no extra local scripts except copy_build.py / LiveProgress.py) | 17 Nov |
| Crash flag ON by default in code | 19 Nov |
| Dashboard on Jenkins controller, only output.xml uploaded | 19 Nov |
| Fresh SVN checkout to a new folder (`CCIDE_SIMPL_latest`), not over the workspace | 24 Nov |
| Clear old solutions before runs (no random folders) | 25 Nov |
| Chromedriver installed per Mac, not committed | 27 Nov |
| Remove all RPA usage; use Selenium/Robot keywords | 27 Nov |
| Commit r94754 | 27 Nov |
| `CLEAN_DEST=true` default like old jobs | 30 Nov |
| Old M5 jobs hidden from MAC_M5 view, not deleted | 30 Nov |
| Move M5 to standard `~/Omni_Execution/CCID_SIMPL` + SVN in job after code stable (copy Notes out first) | planned |
| PR build support (apphost+prog from PR, UI from Continuous) | later |

## 6. Open items (30 Nov)
- Full M5 run on r94770 to confirm mac_compat fix (user triggers M5_Robot_Trigger).
- 4611 second import; 3280, 4607, 6526 to check.
- M3/M4 old jobs: add root-ownership fix + Solutions cleanup (talk to Aravinda); M4: `umount ~/OmniMount`, agent online, check chromedriver.
- Rotate exposed secrets (SMB password in old job configs, M5 agent secret).
- Report product bugs: HZ2 compile LGCMCVT018; 6530 Unsupported notification / no .lpz.
- PR build support in M5_Clone.

"""Run 1-2 Robot tests from this sandbox against the installed Crestron Construct (Windows or macOS).

Usage:  python agents/tools/run_robot.py <CONSIM id> [<CONSIM id>] [-- extra robot options]
  e.g.  python agents/tools/run_robot.py 4618
        python agents/tools/run_robot.py 4618 -- --dryrun        (syntax check only, Construct is not started)
On macOS use python3 (agents/tools/run_robot.sh does the same).
Environment:  CONSTRUCT_APP=<path to the app>   CRASH_FLAG=off (macOS: launch without --js-flags=--single-threaded)
"""
import os
import re
import shutil
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

import construct_app as app_tools
from construct_app import MAC, ROOT, VENV_BIN, VENV_PYTHON, WINDOWS

sys.path.insert(0, str(ROOT / "Resources" / "Utils"))
import user_folders  # noqa: E402


def clear_agent_solutions():
    """Remove only the agents' own solutions (AGT_*)."""
    documents = Path.home() / "Documents"
    roots = {
        documents / "Solutions" if WINDOWS else documents / "Crestron" / "Solutions",
        Path(user_folders.get_construct_solutions_directory()),
    }
    for root in roots:
        for folder in root.glob("AGT_*"):
            shutil.rmtree(folder)
            print(f"Cleared {folder}")


def mac_path_override(app, out):
    """PR builds install to ~/Applications; Data/path.yaml stays identical to the real code."""
    text = (ROOT / "Data" / "path.yaml").read_text(encoding="utf-8")
    text = re.sub(r"^(\s*mac_application_path:).*$", lambda m: f"{m.group(1)} {app}", text, flags=re.M)
    override = out / "path_local.yaml"
    override.write_text(text, encoding="utf-8")
    return ["-V", str(override)]


def keep_awake():
    if WINDOWS:
        import ctypes
        ctypes.windll.kernel32.SetThreadExecutionState(0x80000003)  # continuous + system + display
    return ["/usr/bin/caffeinate", "-i"] if MAC else []


def main():
    args = sys.argv[1:]
    split = args.index("--") if "--" in args else len(args)
    ids, extra = args[:split], args[split + 1:]
    if not ids:
        sys.exit(__doc__)
    if len(ids) > 2:
        sys.exit("Max 2 tests per run (never the full suite).")
    if not VENV_PYTHON.exists():
        sys.exit("No .venv found. Run first: python agents/tools/setup.py")

    out = ROOT / "agents" / "robot-results" / f"{'_'.join(ids)}-{datetime.now():%Y%m%d-%H%M%S}"
    options = ["--pythonpath", ".", "--outputdir", str(out)]
    if "--dryrun" not in extra:
        app = app_tools.find_app()
        if not app:
            sys.exit("Crestron Construct not found.")
        if WINDOWS and app != app_tools.DEFAULT_APPS[0]:
            sys.exit(f"On Windows the Robot code only starts {app_tools.DEFAULT_APPS[0]}")
        # The Windows launch keyword force-closes every Construct, so stop here before unsaved work is lost.
        if app_tools.running_processes():
            sys.exit("Construct is already running (maybe an agent session). Save, then: python agents/tools/setup.py --close")
        print(f"App: {app} ({app_tools.app_version(app)})")
        for file, name in app_tools.flag_files(app).items():
            if app_tools.read_flag(file, name) is not True:
                sys.exit(f"{name} is not true in {file}. Run: python agents/tools/setup.py")
        clear_agent_solutions()
        out.mkdir(parents=True)
        if MAC:
            options += mac_path_override(app, out)
            if os.environ.get("CRASH_FLAG") == "off":
                options += ["--variable", "MAC_CCIDE_JS_FLAGS:"]
    out.mkdir(parents=True, exist_ok=True)
    for test_id in ids:
        options += ["--suite", f"*CONSIM {test_id}"]

    if "--dryrun" not in extra:
        options += ["--listener", str(Path(__file__).with_name("step_progress.py"))]
        print("Live progress: agents/PROGRESS.md")
    env = dict(os.environ, PYTHONIOENCODING="utf-8", PATH=os.pathsep.join([str(VENV_BIN), os.environ["PATH"]]))
    command = [*keep_awake(), str(VENV_PYTHON), "-m", "robot", *options, *extra, "Tests"]
    start = time.time()
    sys.stdout.reconfigure(errors="replace")
    with open(out / "console.txt", "w", encoding="utf-8") as log, subprocess.Popen(
        command, cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace"
    ) as process:
        for line in process.stdout:
            print(line, end="", flush=True)
            log.write(line)
    # Robot 6.0.1 writes these files when a keyword uses stdout=PIPE or NONE.
    for name in ("PIPE", "NONE"):
        (ROOT / name).unlink(missing_ok=True)
    print(f"rc={process.returncode}  time={time.time() - start:.0f}s  results={out}")
    sys.exit(process.returncode)


if __name__ == "__main__":
    main()

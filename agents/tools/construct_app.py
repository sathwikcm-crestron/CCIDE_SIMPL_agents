"""Shared Windows/macOS helpers for the agent tools. Standard library only: setup.py uses it before .venv exists."""
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
WINDOWS = sys.platform == "win32"
MAC = sys.platform == "darwin"
RESULTS = ROOT / "agents" / "robot-results"
SCRATCH = ROOT / ".playwright-mcp"
KEEP_RUNS = 5
KEEP_SCRATCH_HOURS = 24
VENV = ROOT / ".venv"
VENV_BIN = VENV / ("Scripts" if WINDOWS else "bin")
VENV_PYTHON = VENV_BIN / ("python.exe" if WINDOWS else "python3")

if WINDOWS:
    DEFAULT_APPS = [Path.home() / "AppData/Local/Programs/Crestron Construct/Crestron Construct.exe"]
else:
    _MAC_APP = "Applications/Crestron Construct.app/Contents/MacOS/Crestron Construct"
    DEFAULT_APPS = [Path.home() / _MAC_APP, Path("/") / _MAC_APP]


def use_venv():
    """Restart the calling script with the .venv Python, so 'python agents/tools/x.py' works without activating it."""
    if Path(sys.prefix).resolve() == VENV.resolve():
        return
    if not VENV_PYTHON.exists():
        sys.exit("No .venv found. Run first: python agents/tools/setup.py")
    sys.exit(subprocess.call([str(VENV_PYTHON), *sys.argv]))


def clean_up():
    """Keep the newest KEEP_RUNS Robot runs and the last day of Playwright scratch files. Returns what was removed."""
    runs = [d for d in RESULTS.glob("*") if d.is_dir() and re.search(r"-\d{8}-\d{6}$", d.name)]
    old_runs = sorted(runs, key=lambda d: d.name[-15:], reverse=True)[KEEP_RUNS:]
    for run in old_runs:
        # The prefix lets Windows delete paths longer than 260 characters.
        folder = f"\\\\?\\{run}" if WINDOWS else str(run)
        # OneDrive marks folders read-only, which blocks deleting them.
        for path, _, _ in os.walk(folder):
            os.chmod(path, 0o700)
        shutil.rmtree(folder)
    limit = time.time() - KEEP_SCRATCH_HOURS * 3600
    old_scratch = [f for f in SCRATCH.glob("*") if f.is_file() and f.stat().st_mtime < limit]
    for file in old_scratch:
        file.unlink()
    return len(old_runs), len(old_scratch)


def find_app():
    override = os.environ.get("CONSTRUCT_APP")
    for path in ([Path(override)] if override else DEFAULT_APPS):
        if path.is_file():
            return path
    return None


def bin_dir(app):
    return app.parent / "resources" / "bin" if WINDOWS else app.parent.parent / "Resources" / "bin"


def flag_files(app):
    """The two settings the automation needs, as {file: setting name}."""
    folder = bin_dir(app)
    return {
        folder / "appsettings.json": "ShowApplicationMenu",
        folder / "wwwroot" / "appsettings.json": "IsHeadlessRunEnabled",
    }


def read_flag(file, name):
    match = re.search(rf'"{name}"\s*:\s*"?(true|false)"?', file.read_text(encoding="utf-8-sig"), re.IGNORECASE)
    return match.group(1).lower() == "true" if match else None


def enable_flag(file, name):
    """Set the flag to true and keep its JSON type ("false" -> "true", false -> true)."""
    old = file.read_bytes()
    new = re.sub(rb'("' + name.encode() + rb'"\s*:\s*"?)false', rb"\1true", old, flags=re.IGNORECASE)
    try:
        file.write_bytes(new)
    except PermissionError:
        if WINDOWS:
            raise
        # Allowed without a password by docs/knowledge/mac-setup/ccide-construct-install.
        subprocess.run(["sudo", "-n", "/usr/bin/tee", str(file)], input=new, stdout=subprocess.DEVNULL, check=True)
    return read_flag(file, name) is True


def app_version(app):
    if WINDOWS:
        return _powershell(f"(Get-Item -LiteralPath '{app}').VersionInfo.FileVersion").strip()
    plist = app.parent.parent / "Info.plist"
    command = ["/usr/libexec/PlistBuddy", "-c", "Print CFBundleShortVersionString", str(plist)]
    return subprocess.run(command, capture_output=True, text=True).stdout.strip()


def _powershell(command):
    result = subprocess.run(["powershell", "-NoProfile", "-Command", command], capture_output=True, text=True)
    if result.returncode:
        raise RuntimeError(f"PowerShell failed: {result.stderr.strip()}")
    return result.stdout


def running_processes():
    """{pid: parent pid} of every process started from the Construct install folder."""
    if WINDOWS:
        output = _powershell(
            "ConvertTo-Json -Compress @(Get-CimInstance Win32_Process | "
            "Where-Object { $_.ExecutablePath -like '*\\Crestron Construct\\*' } | "
            "Select-Object ProcessId, ParentProcessId)"
        )
        return {p["ProcessId"]: p["ParentProcessId"] for p in json.loads(output or "[]")}
    # comm = executable only, so a shell whose command line mentions the app path does not match.
    output = subprocess.run(["ps", "-axo", "pid=,ppid=,comm="], capture_output=True, text=True, check=True).stdout
    rows = (line.split(None, 2) for line in output.splitlines() if "Crestron Construct.app/" in line)
    return {int(pid): int(ppid) for pid, ppid, _ in rows}


def close_app(grace_seconds=10):
    """Ask Construct to close, then stop what is left by process id. Returns True when nothing is running."""
    def stop(pids, force):
        for pid in pids:
            if WINDOWS:
                subprocess.run(["taskkill", "/PID", str(pid), *(["/T", "/F"] if force else [])], capture_output=True)
                continue
            try:
                os.kill(pid, signal.SIGKILL if force else signal.SIGTERM)
            except ProcessLookupError:
                pass

    def wait_closed(seconds):
        deadline = time.time() + seconds
        while time.time() < deadline:
            if not running_processes():
                return True
            time.sleep(1)
        return not running_processes()

    found = running_processes()
    if not found:
        return True
    stop([pid for pid, parent in found.items() if parent not in found], force=False)
    if wait_closed(grace_seconds):
        return True
    stop(running_processes(), force=True)
    return wait_closed(10)

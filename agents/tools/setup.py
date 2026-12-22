"""Prepare this machine (Windows or macOS) for the agent workflow: check everything, fix what is missing.

Usage:  python agents/tools/setup.py            check + fix (closes Construct only if its settings must change)
        python agents/tools/setup.py --check    check only, change nothing
        python agents/tools/setup.py --live     check + fix, then prove the Playwright agent tools reach Construct
        python agents/tools/setup.py --close    only close every Construct process
On macOS use python3. Exit code 0 = ready, 1 = something still needs you.
"""
import hashlib
import io
import json
import mmap
import os
import platform
import re
import shutil
import subprocess
import sys
import urllib.request
import zipfile

import construct_app as app_tools
from construct_app import MAC, ROOT, VENV, VENV_BIN, VENV_PYTHON, WINDOWS

REQUIREMENTS = [ROOT / "requirements.txt", ROOT / "agents" / "requirements.txt"]
IMPORTS = "import robot, selenium, SeleniumLibrary, pyautogui, yaml, pandas, openpyxl, tabulate"
DRIVER_VERSION = "110.0.5481.77"
CHECK_ONLY = "--check" in sys.argv
results = []


def report(name, status, detail=""):
    results.append(status)
    print(f"[{status:<7}] {name}: {detail}", flush=True)


def run(command, **kwargs):
    return subprocess.run([str(c) for c in command], cwd=ROOT, capture_output=True, text=True, **kwargs)


def last_lines(result, count=4):
    return " | ".join((result.stdout + result.stderr).strip().splitlines()[-count:])


def fix_or_report(name, problem, fix):
    """Run fix() unless --check. fix() returns (ok, detail)."""
    if CHECK_ONLY:
        return report(name, "MISSING", problem)
    print(f"[ ...   ] {name}: {problem} - fixing", flush=True)
    ok, detail = fix()
    report(name, "FIXED" if ok else "MISSING", detail)


# ---- Python ----
# Robot Framework 6.0.1 cannot evaluate "$variable" expressions on Python 3.12+, so .venv must be 3.11 (as on the Mac).
def is_python_311(python):
    try:
        return run([python, "-c", "import sys, venv; print(sys.version_info[:2])"]).stdout.strip() == "(3, 11)"
    except OSError:
        return False


def find_python_311():
    if WINDOWS:
        local = os.path.join(os.environ["LOCALAPPDATA"], "Programs", "Python", "Python311", "python.exe")
        candidates = [local, r"C:\Program Files\Python311\python.exe", r"C:\Python311\python.exe"]
    else:
        candidates = ["/opt/homebrew/bin/python3.11", "/usr/local/bin/python3.11",
                      "/Library/Frameworks/Python.framework/Versions/3.11/bin/python3.11"]
    candidates += [shutil.which("python3.11"), getattr(sys, "_base_executable", None), sys.executable]
    return next((c for c in candidates if c and is_python_311(c)), None)


def install_python_311():
    if WINDOWS and shutil.which("winget"):
        run(["winget", "install", "--id", "Python.Python.3.11", "--exact", "--scope", "user", "--silent",
             "--source", "winget", "--accept-package-agreements", "--accept-source-agreements"])
    elif MAC and shutil.which("brew"):
        run(["brew", "install", "python@3.11"])
    return find_python_311()


def venv_works():
    return VENV_PYTHON.exists() and is_python_311(VENV_PYTHON) and run([VENV_PYTHON, "-m", "pip", "--version"]).returncode == 0


def check_venv():
    if venv_works():
        return report(".venv", "OK", f"Python 3.11, {VENV_PYTHON}")

    def create():
        base = find_python_311() or install_python_311()
        if not base:
            return False, "install Python 3.11 from https://www.python.org/downloads/release/python-3119/, then run setup again"
        result = run([base, "-m", "venv", "--clear", VENV])
        return (True, f"Python 3.11, {VENV_PYTHON}") if venv_works() else (False, last_lines(result))

    # A .venv copied from the other OS or made with another Python is rebuilt too.
    fix_or_report(".venv", "not usable here (other OS or not Python 3.11)" if VENV.exists() else "not found", create)


def check_packages():
    if not venv_works():
        return report("Python packages", "MISSING", ".venv is needed first")
    stamp = VENV / "agents-requirements.sha256"
    wanted = hashlib.sha256(b"".join(f.read_bytes().replace(b"\r\n", b"\n") for f in REQUIREMENTS)).hexdigest()

    def usable():
        return run([VENV_PYTHON, "-c", IMPORTS]).returncode == 0

    if stamp.exists() and stamp.read_text() == wanted and usable():
        return report("Python packages", "OK", "agents/requirements.txt installed")

    def install():
        result = run([VENV_PYTHON, "-m", "pip", "install", "--disable-pip-version-check", "-r", REQUIREMENTS[1]])
        if result.returncode or not usable():
            return False, last_lines(result) + " " + last_lines(run([VENV_PYTHON, "-c", IMPORTS]), 1)
        stamp.write_text(wanted)
        return True, "agents/requirements.txt installed"

    fix_or_report("Python packages", "missing or outdated", install)


# ---- Playwright + MCP ----
def check_playwright():
    node, npm = shutil.which("node"), shutil.which("npm")
    if not node or not npm:
        return report("Node.js", "MISSING", "install Node.js LTS from https://nodejs.org, then run setup again")
    report("Node.js", "OK", run([node, "--version"]).stdout.strip())

    package = ROOT / "node_modules" / "@playwright" / "test" / "package.json"
    wanted = json.loads((ROOT / "package-lock.json").read_text(encoding="utf-8"))["packages"]["node_modules/@playwright/test"]["version"]

    def installed():
        return package.exists() and json.loads(package.read_text(encoding="utf-8"))["version"] == wanted

    def install():
        result = run([npm, "ci", "--no-audit", "--no-fund"])
        return installed(), f"@playwright/test {wanted}" if installed() else last_lines(result)

    if installed():
        report("Playwright + MCP server", "OK", f"@playwright/test {wanted}")
    else:
        fix_or_report("Playwright + MCP server", "node_modules missing or wrong version", install)

    config = ROOT / ".vscode" / "mcp.json"
    if config.exists() and "playwright-test" in json.loads(config.read_text(encoding="utf-8")).get("servers", {}):
        report("MCP config", "OK", ".vscode/mcp.json has playwright-test")
    else:
        report("MCP config", "MISSING", "playwright-test is not in .vscode/mcp.json - restore it from git")


# ---- Construct ----
def chrome_major(app):
    binary = app if WINDOWS else app.parent.parent / "Frameworks/Electron Framework.framework/Electron Framework"
    with open(binary, "rb") as file, mmap.mmap(file.fileno(), 0, access=mmap.ACCESS_READ) as data:
        match = re.search(rb"Chrome/(\d+)\.\d+\.\d+\.\d+", data)
        return match.group(1).decode() if match else "unknown"


def chromedriver_path():
    """The driver the Robot code will pick, in the same order (run_robot.py puts .venv first on PATH)."""
    paths = re.findall(r"^\s*(mac_)?chrome_driver_path:\s*(.+?)\s*$", (ROOT / "Data/path.yaml").read_text(encoding="utf-8"), re.M)
    configured = [value for prefix, value in paths if bool(prefix) == MAC]
    fixed = configured if WINDOWS else ["/usr/local/bin/chromedriver", "/opt/homebrew/bin/chromedriver", *configured]
    for path in fixed:
        if os.path.isfile(path):
            return path
    return shutil.which("chromedriver", path=os.pathsep.join([str(VENV_BIN), os.environ["PATH"]]))


def check_chromedriver(app):
    major = chrome_major(app)

    def driver_ok():
        path = chromedriver_path()
        version = run([path, "--version"]).stdout.strip() if path else ""
        return f"ChromeDriver {major}." in version, f"{version[:30]} at {path}" if path else "not found"

    ok, detail = driver_ok()
    if ok:
        return report("ChromeDriver", "OK", detail)
    if major != DRIVER_VERSION.split(".")[0]:
        return report("ChromeDriver", "MISSING", f"Construct uses Chrome {major}, found: {detail}. Ask the team which driver to use")

    def install():
        kind = "win32" if WINDOWS else "mac_arm64" if platform.machine() == "arm64" else "mac64"
        url = f"https://chromedriver.storage.googleapis.com/{DRIVER_VERSION}/chromedriver_{kind}.zip"
        name = "chromedriver.exe" if WINDOWS else "chromedriver"
        with urllib.request.urlopen(url, timeout=60) as response:
            content = zipfile.ZipFile(io.BytesIO(response.read())).read(name)
        target = VENV_BIN / name
        target.write_bytes(content)
        target.chmod(0o755)
        return driver_ok()

    fix_or_report("ChromeDriver", f"need {major}, found: {detail}", install)


def check_flags(app):
    flags = app_tools.flag_files(app)
    off = {file: name for file, name in flags.items() if app_tools.read_flag(file, name) is not True}
    if not off:
        return report("Construct settings", "OK", " and ".join(flags.values()) + " are true")

    def enable():
        if not app_tools.close_app():
            return False, "Construct could not be closed, settings not changed"
        failed = [name for file, name in off.items() if not app_tools.enable_flag(file, name)]
        return not failed, f"could not set {failed}" if failed else " and ".join(off.values()) + " set to true"

    fix_or_report("Construct settings", " and ".join(off.values()) + " not true", enable)


def check_construct():
    app = app_tools.find_app()
    if not app:
        return report("Construct", "MISSING", "not installed (or set CONSTRUCT_APP to its path)")
    report("Construct", "OK", f"{app_tools.app_version(app)} at {app}")
    check_chromedriver(app)
    check_flags(app)
    if app_tools.running_processes():
        report("Construct closed", "MISSING", "it is open - save your work, then run setup.py --close")
    else:
        report("Construct closed", "OK", "not running")


def check_old_files():
    if CHECK_ONLY:
        return
    try:
        runs, scratch = app_tools.clean_up()
    except OSError as error:
        return report("Old files", "OK", f"some could not be deleted, next setup tries again ({error})")
    report("Old files", "OK", f"removed {runs} old runs and {scratch} scratch files, kept the last {app_tools.KEEP_RUNS} runs")


def live_check():
    if "MISSING" in results:
        return report("Live check", "MISSING", "skipped, fix the points above first")
    result = run([shutil.which("node"), "agents/tools/check-agent-tools.js"])
    report("Live check", "OK" if result.returncode == 0 else "MISSING", last_lines(result, 12))


def main():
    if not (WINDOWS or MAC):
        sys.exit(f"Unsupported OS: {platform.system()}")
    if "--close" in sys.argv:
        sys.exit(0 if app_tools.close_app() else "Construct is still running")
    report("OS", "OK", f"{'Windows' if WINDOWS else 'macOS'} {platform.release()} ({platform.machine()})")
    check_venv()
    check_packages()
    check_playwright()
    check_construct()
    check_old_files()
    if "--live" in sys.argv:
        live_check()
    missing = results.count("MISSING")
    print(f"\n{'READY' if not missing else f'NOT READY - {missing} point(s) marked MISSING'}")
    sys.exit(1 if missing else 0)


if __name__ == "__main__":
    main()

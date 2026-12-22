import os
import subprocess
import sys

import urllib3
from robot.api import logger
from robot.libraries.BuiltIn import BuiltIn


def _selenium_library():
    return BuiltIn().get_library_instance("SeleniumLibrary")


def webdriver_session_is_alive():
    """Return True when the current chromedriver process and CCIDE window still answer."""
    try:
        driver = _selenium_library().driver
    except Exception:
        return False
    service = getattr(driver, "service", None)
    # A refused port means chromedriver itself is gone; avoid urllib3's slow retry loop.
    if service is not None and not service.is_connectable():
        return False
    try:
        return len(driver.window_handles) > 0
    except Exception:
        return False


def make_webdriver_fail_fast():
    """Stop urllib3 retrying refused connections, so calls on a dead chromedriver fail at once instead of after ~30s."""
    # Uses Selenium internals that change between versions, so it is best effort and must never break a launch.
    try:
        executor = _selenium_library().driver.command_executor
        config = getattr(executor, "_client_config", None)
        timeout = config.timeout if config is not None else executor.get_timeout()
        executor._conn = urllib3.PoolManager(timeout=timeout, retries=False)
        # Windows tries ::1 then 127.0.0.1 for 'localhost', each with SYN retries, before reporting a refused port.
        if config is not None:
            config.remote_server_addr = config.remote_server_addr.replace("//localhost:", "//127.0.0.1:")
        elif hasattr(executor, "_url"):
            executor._url = executor._url.replace("//localhost:", "//127.0.0.1:")
    except Exception as error:
        logger.warn(f"Could not make the WebDriver fail fast, continuing without it: {error}")


def _system32(exe):
    # The test process's PATH can lack System32, so Windows tools are called by full path.
    return os.path.join(os.environ.get("SystemRoot", r"C:\Windows"), "System32", exe)


def _kill_pid(pid):
    if sys.platform.startswith("win"):
        subprocess.run([_system32("taskkill.exe"), "/F", "/T", "/PID", str(pid)], capture_output=True)
    else:
        subprocess.run(["kill", "-9", str(pid)], capture_output=True)


def _orphaned_chromedriver_pids():
    """Chromedriver processes whose launching process is gone; live drivers of other runs or Jenkins jobs are left alone."""
    if sys.platform.startswith("win"):
        script = (
            "Get-CimInstance Win32_Process -Filter \"Name='chromedriver.exe'\" | "
            "Where-Object { -not (Get-Process -Id $_.ParentProcessId -ErrorAction SilentlyContinue) } | "
            "ForEach-Object { $_.ProcessId }"
        )
        powershell = _system32(os.path.join("WindowsPowerShell", "v1.0", "powershell.exe"))
        out = subprocess.run([powershell, "-NoProfile", "-Command", script], capture_output=True, text=True).stdout
        return [int(pid) for pid in out.split() if pid.isdigit()]
    out = subprocess.run(["ps", "-axo", "pid=,ppid=,comm="], capture_output=True, text=True).stdout
    pids = []
    for line in out.splitlines():
        parts = line.split(None, 2)
        # macOS re-parents orphans to launchd (pid 1).
        if len(parts) == 3 and os.path.basename(parts[2]) == "chromedriver" and parts[1] == "1":
            pids.append(int(parts[0]))
    return pids


def close_browsers_and_own_chromedrivers():
    """Closes this run's browser sessions and kills only the chromedrivers this run started, plus orphaned ones."""
    library = _selenium_library()
    try:
        processes = [getattr(getattr(d, "service", None), "process", None) for d in library._drivers.drivers]
    except Exception:
        processes = []
    try:
        library.close_all_browsers()
    except Exception as error:
        logger.info(f"Close All Browsers failed: {error}")
    for process in processes:
        if process is not None and process.poll() is None:
            logger.info(f"Stopping chromedriver pid {process.pid} left by this run.")
            _kill_pid(process.pid)
    for pid in _safe_orphaned_chromedriver_pids():
        logger.info(f"Stopping orphaned chromedriver pid {pid}.")
        _kill_pid(pid)


def _safe_orphaned_chromedriver_pids():
    try:
        return _orphaned_chromedriver_pids()
    except Exception as error:
        logger.warn(f"Could not look for orphaned chromedriver processes: {error}")
        return []

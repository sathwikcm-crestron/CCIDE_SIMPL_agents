"""Close native Windows dialogs via window messages, so no interactive/unlocked desktop is required."""
import ctypes
import os
import sys
import time

# Importable on macOS too, so suites load there; the keyword itself is Windows-only.
if sys.platform == "win32":
    from ctypes import wintypes

    _user32 = ctypes.WinDLL("user32", use_last_error=True)
    _kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    _EnumWindowsProc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)

_WM_COMMAND = 0x0111
_IDCANCEL = 2
_PROCESS_QUERY_LIMITED_INFORMATION = 0x1000
_DIALOG_CLASS = "#32770"


def _process_name(pid):
    handle = _kernel32.OpenProcess(_PROCESS_QUERY_LIMITED_INFORMATION, False, pid)
    if not handle:
        return ""
    try:
        size = wintypes.DWORD(1024)
        buf = ctypes.create_unicode_buffer(size.value)
        if _kernel32.QueryFullProcessImageNameW(handle, 0, buf, ctypes.byref(size)):
            return os.path.basename(buf.value)
        return ""
    finally:
        _kernel32.CloseHandle(handle)


def _find_dialogs(process_name):
    found = []

    def callback(hwnd, _):
        if not _user32.IsWindowVisible(hwnd):
            return True
        cls = ctypes.create_unicode_buffer(256)
        _user32.GetClassNameW(hwnd, cls, 256)
        if cls.value != _DIALOG_CLASS:
            return True
        pid = wintypes.DWORD()
        _user32.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
        if _process_name(pid.value).lower() == process_name.lower():
            found.append(hwnd)
        return True

    _user32.EnumWindows(_EnumWindowsProc(callback), 0)
    return found


def cancel_native_dialog(process_name="Crestron Construct.exe", timeout=10):
    """Waits for a native dialog owned by ``process_name`` and cancels it; fails if none appears or it stays open."""
    if sys.platform != "win32":
        raise AssertionError("Cancel Native Dialog is only supported on Windows.")
    timeout = float(timeout)
    deadline = time.time() + timeout
    dialogs = []
    while time.time() < deadline:
        dialogs = _find_dialogs(process_name)
        if dialogs:
            break
        time.sleep(0.25)
    if not dialogs:
        raise AssertionError(f"No native dialog owned by '{process_name}' appeared within {timeout}s.")

    for hwnd in dialogs:
        _user32.PostMessageW(hwnd, _WM_COMMAND, _IDCANCEL, 0)

    close_deadline = time.time() + 5
    while time.time() < close_deadline:
        if not any(_user32.IsWindow(h) and _user32.IsWindowVisible(h) for h in dialogs):
            return
        time.sleep(0.25)
    raise AssertionError(f"Native dialog owned by '{process_name}' did not close after cancel.")

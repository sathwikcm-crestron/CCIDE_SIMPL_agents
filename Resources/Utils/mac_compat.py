"""macOS adapters for SeleniumLibrary's Press Keys and Open Context Menu, so the Windows-written suites behave the same on a Mac.

* chromedriver on macOS does not deliver Command+letter chords to the app, so they are sent as real keystrokes via osascript
  (the same way the Copy/Paste shortcut keywords already work).
* ``CTRL+a`` (select all) is written Windows-style in many scripts; on macOS it becomes select-all for the target.
* A right-click menu left open by an earlier step is not closed by the next right-click on macOS, so it is closed first.
"""
import os
import platform
import subprocess
import time

from robot.api import logger
from robot.libraries.BuiltIn import BuiltIn
from selenium.webdriver.common.action_chains import ActionChains
from selenium.webdriver.common.by import By

_MODIFIERS = {"COMMAND": "command down", "SHIFT": "shift down", "ALT": "option down", "OPTION": "option down"}
_OPEN_MENUS_JS = (
    "return Array.from(document.querySelectorAll('ul.k-context-menu'))"
    ".filter(function (e) { return e.offsetParent !== null; }).length;"
)
_TOOLBAR_XPATH = "//header[contains(@class,'toolbar')]//div[contains(@role,'toolbar')]"
# Keystrokes go to the frontmost app; another window (e.g. Terminal) can be in front, so Construct is raised first.
ACTIVATE_CONSTRUCT = (
    'tell application "System Events" to set frontmost of first process whose name is "Crestron Construct" to true\n'
    'delay 0.2\n'
)


def _is_macos():
    return platform.system() == "Darwin"


def _menu_fix_enabled():
    # OMNI_MAC_COMPAT=1 lets the context-menu handling be exercised on Windows as well.
    return _is_macos() or os.environ.get("OMNI_MAC_COMPAT") == "1"


def _osascript_chord(letter, modifiers):
    using = ", ".join(_MODIFIERS[m] for m in modifiers)
    script = ACTIVATE_CONSTRUCT + f'tell application "System Events" to keystroke "{letter.lower()}" using {{{using}}}'
    subprocess.run(["osascript", "-e", script], check=True)


def _split_chord(key):
    """Returns (modifiers, letter) for a modifier+letter chord such as COMMAND+SHIFT+d, else None."""
    if not isinstance(key, str) or "+" not in key:
        return None
    *mods, last = key.split("+")
    mods = [m.upper() for m in mods]
    if len(last) != 1 or not last.isalpha() or not mods:
        return None
    if mods == ["CTRL"] or mods == ["CONTROL"]:
        # Windows-style select all; other Ctrl chords are left alone.
        return (["COMMAND"], last) if last.lower() == "a" else None
    if "COMMAND" in mods and set(mods) <= set(_MODIFIERS):
        return mods, last
    return None


def _is_select_all_then_delete(keys):
    for key, following in zip(keys, keys[1:]):
        chord = _split_chord(key)
        if chord and chord[1].lower() == "a" and str(following).upper() in ("BACKSPACE", "DELETE"):
            return True
    return False


def enable_mac_compatibility():
    """Installs the macOS adapters on the running SeleniumLibrary; does nothing on other platforms."""
    if not _menu_fix_enabled():
        return
    library = BuiltIn().get_library_instance("SeleniumLibrary")
    if getattr(library, "_omni_mac_compat", False):
        return
    original_press_keys = library.keywords["press_keys"]
    original_open_context_menu = library.keywords["open_context_menu"]

    def press_keys(locator=None, *keys):
        if not _is_macos() or _is_select_all_then_delete(keys) or not any(_split_chord(key) for key in keys):
            # Scripts written for macOS rely on Input Text clearing the field; really emptying it first re-renders the editor (stale element).
            return original_press_keys(locator, *keys)
        # Only the first key goes to the locator (Press Keys clicks it); later keys go to the focused element,
        # since a shortcut can re-render the target (e.g. Cmd+Shift+B regenerates the tree).
        target = locator
        for key in keys:
            _press_one_key(target, key)
            target = None

    def _press_one_key(target, key):
        chord = _split_chord(key)
        if chord is None:
            original_press_keys(target, key)
            return
        mods, letter = chord
        element = library.find_element(target) if target else library.driver.switch_to.active_element
        if mods == ["COMMAND"] and letter.lower() == "a" and element.tag_name.lower() in ("input", "textarea"):
            library.driver.execute_script("arguments[0].focus(); arguments[0].select();", element)
            return
        if target:
            library.driver.execute_script("arguments[0].focus();", element)
        try:
            _osascript_chord(letter, mods)
        except subprocess.CalledProcessError as error:
            # Without Accessibility permission for the launching process (e.g. an SSH session) macOS refuses keystrokes.
            logger.warn(f"osascript could not send {key} ({error}); falling back to Selenium key events.")
            original_press_keys(target, key)

    def open_context_menu(locator):
        _close_open_context_menus(library)
        result = original_open_context_menu(locator)
        _wait_for_context_menu_settled(library)
        return result

    library.keywords["press_keys"] = press_keys
    library.keywords["open_context_menu"] = open_context_menu
    library._omni_mac_compat = True
    logger.info("macOS compatibility adapters enabled for Press Keys and Open Context Menu.")


def _close_open_context_menus(library):
    driver = library.driver
    for _ in range(3):
        if not driver.execute_script(_OPEN_MENUS_JS):
            return
        # A real click on the empty right end of the toolbar closes the Kendo menu without triggering anything.
        toolbar = driver.find_element(By.XPATH, _TOOLBAR_XPATH)
        ActionChains(driver).move_to_element_with_offset(toolbar, toolbar.size["width"] // 2 - 20, 0).click().perform()
        BuiltIn().sleep("0.3s")
    logger.warn("A context menu was still open after trying to close it before the next right-click.")


def _wait_for_context_menu_settled(library, timeout=3.0):
    """Waits until the menu's first item is the element hit at its own centre, i.e. the opening animation is over."""
    js = (
        "var menus = Array.from(document.querySelectorAll('ul.k-context-menu')).filter(function (e) { return e.offsetParent !== null; });"
        "if (!menus.length) return false;"
        "var item = menus[menus.length - 1].querySelector('a.k-menu-link'); if (!item) return false;"
        "var r = item.getBoundingClientRect(); var hit = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2);"
        "return hit !== null && item.contains(hit);"
    )
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if library.driver.execute_script(js):
            return
        time.sleep(0.1)

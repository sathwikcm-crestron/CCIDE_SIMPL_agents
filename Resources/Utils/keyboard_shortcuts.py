from __future__ import annotations

import platform
import subprocess
from typing import Optional

from robot.api.deco import keyword
from robot.libraries.BuiltIn import BuiltIn
from selenium.webdriver.common.action_chains import ActionChains
from selenium.webdriver.common.keys import Keys


def _driver():
    selenium_lib = BuiltIn().get_library_instance("SeleniumLibrary")
    return selenium_lib.driver


def _modifier():
    return Keys.COMMAND if platform.system() == "Darwin" else Keys.CONTROL


def _is_macos() -> bool:
    return platform.system() == "Darwin"


# Keystrokes go to the frontmost app; another window (e.g. Terminal) can be in front, so Construct is raised first.
ACTIVATE_CONSTRUCT = (
    'tell application "System Events" to set frontmost of first process whose name is "Crestron Construct" to true\n'
    'delay 0.2\n'
)


def _focus_if_locator(locator: Optional[str]) -> None:
    if locator:
        selenium_lib = BuiltIn().get_library_instance("SeleniumLibrary")
        selenium_lib.click_element(locator)


def _target_element(locator: Optional[str]):
    selenium_lib = BuiltIn().get_library_instance("SeleniumLibrary")
    if locator:
        return selenium_lib.find_element(locator)
    return _driver().switch_to.active_element


def _chord(key: str, locator: Optional[str] = None, use_shift: bool = False) -> None:
    driver = _driver()
    _focus_if_locator(locator)
    target = _target_element(locator)

    # First try native key chord on the focused/target element.
    # This is often more reliable than pure ActionChains on macOS.
    if use_shift:
        target.send_keys(_modifier(), Keys.SHIFT, key.lower())
        return
    target.send_keys(_modifier(), key.lower())


def _chord_fallback_actionchains(key: str, locator: Optional[str] = None, use_shift: bool = False) -> None:
    driver = _driver()
    _focus_if_locator(locator)
    target = _target_element(locator)

    actions = ActionChains(driver)
    actions.move_to_element(target).click(target)
    actions.key_down(_modifier())
    if use_shift:
        actions.key_down(Keys.SHIFT)

    actions.send_keys(key.lower())

    if use_shift:
        actions.key_up(Keys.SHIFT)
    actions.key_up(_modifier())
    actions.perform()


def _run_macos_keystroke(key: str, use_shift: bool = False) -> None:
    if use_shift:
        script = (
            'tell application "System Events" to keystroke "'
            + key.lower()
            + '" using {command down, shift down}'
        )
    else:
        script = (
            'tell application "System Events" to keystroke "'
            + key.lower()
            + '" using command down'
        )
    subprocess.run(["osascript", "-e", ACTIVATE_CONSTRUCT + script], check=True)


def _press_shortcut(key: str, locator: Optional[str] = None, use_shift: bool = False) -> None:
    _focus_if_locator(locator)

    if _is_macos():
        try:
            _run_macos_keystroke(key, use_shift=use_shift)
            return
        except Exception:
            # Fall back to Selenium-based approaches when OS keystroke injection is unavailable.
            pass

    try:
        _chord(key, locator=locator, use_shift=use_shift)
    except Exception:
        _chord_fallback_actionchains(key, locator=locator, use_shift=use_shift)


@keyword("Press Copy Shortcut ActionChain")
def press_copy_shortcut_actionchain(locator: Optional[str] = None) -> None:
    _press_shortcut("c", locator=locator)


@keyword("Press Paste Shortcut ActionChain")
def press_paste_shortcut_actionchain(locator: Optional[str] = None) -> None:
    _press_shortcut("v", locator=locator)


@keyword("Press Paste Special Shortcut ActionChain")
def press_paste_special_shortcut_actionchain(locator: Optional[str] = None) -> None:
    _press_shortcut("v", locator=locator, use_shift=True)


@keyword("Press Cut Shortcut ActionChain")
def press_cut_shortcut_actionchain(locator: Optional[str] = None) -> None:
    _press_shortcut("x", locator=locator)



@keyword("Press Save Shortcut ActionChain")
def press_save_shortcut_actionchain(locator: Optional[str] = None) -> None:
    _press_shortcut("s", locator=locator)

@keyword("Press Select All Shortcut ActionChain")
def press_select_all_shortcut_actionchain(locator: Optional[str] = None) -> None:
    _press_shortcut("a", locator=locator)


@keyword("Press Configure Shortcut ActionChain")
def press_configure_shortcut_actionchain(locator: Optional[str] = None) -> None:
    _press_shortcut("b", locator=locator, use_shift=True)


def _press_fkey(key: str, locator: Optional[str] = None, use_shift: bool = False, use_meta: bool = False) -> None:
    """Press F-keys with optional shift/meta(Command) modifier, handling macOS differences."""
    driver = _driver()
    _focus_if_locator(locator)
    target = _target_element(locator)

    # macOS-only: F2/F4/F11 can be ignored when sent as synthetic JS events.
    # Try native key injection first for these specific shortcut paths.
    if _is_macos() and key.lower() in ("f2", "f4", "f11"):
        try:
            key_codes = {"f2": "120", "f4": "118", "f11": "103"}
            key_code = key_codes.get(key.lower(), "120")
            modifiers = []
            if use_shift:
                modifiers.append("shift down")
            if use_meta:
                modifiers.append("command down")
            if modifiers:
                mod_str = ", ".join(modifiers)
                script = f'tell application "System Events" to key code {key_code} using {{{mod_str}}}'
            else:
                script = f'tell application "System Events" to key code {key_code}'
            subprocess.run(["osascript", "-e", script], check=True)
            return
        except Exception:
            # Fall through to existing macOS/browser fallbacks
            pass

    # macOS-only: for F11 specifically, use Chromium native key dispatch as a robust fallback.
    # This bypasses DOM KeyboardEvent limitations and can work when System Events is unavailable.
    if _is_macos() and key.lower() == "f11":
        try:
            # CDP modifier bits: Alt=1, Ctrl=2, Meta/Command=4, Shift=8
            modifiers = 0
            if use_shift:
                modifiers |= 8
            if use_meta:
                modifiers |= 4
            driver.execute_cdp_cmd(
                "Input.dispatchKeyEvent",
                {
                    "type": "rawKeyDown",
                    "key": "F11",
                    "code": "F11",
                    "windowsVirtualKeyCode": 122,
                    "nativeVirtualKeyCode": 122,
                    "modifiers": modifiers,
                },
            )
            driver.execute_cdp_cmd(
                "Input.dispatchKeyEvent",
                {
                    "type": "keyUp",
                    "key": "F11",
                    "code": "F11",
                    "windowsVirtualKeyCode": 122,
                    "nativeVirtualKeyCode": 122,
                    "modifiers": modifiers,
                },
            )
            return
        except Exception:
            # Fall through to remaining JS/ActionChains fallbacks
            pass

    # On macOS, prefer JavaScript event dispatch for browser-based apps (Electron/CEF)
    # This is more reliable than osascript for web-based applications
    if _is_macos():
        # Try JavaScript first for browser-based apps like Electron/CEF
        fkey_codes_js = {
            "f2": 113,
            "f4": 115,
            "f11": 122
        }
        key_code_js = fkey_codes_js.get(key.lower(), 113)
        
        try:
            shift_modifier = "true" if use_shift else "false"
            meta_modifier = "true" if use_meta else "false"
            # Focus the active element first, then dispatch to it
            driver.execute_script(f"""
                const activeEl = document.activeElement || document.body;
                activeEl.focus();
                
                const keydownEvent = new KeyboardEvent('keydown', {{
                    key: '{key.upper()}',
                    code: '{key.upper()}',
                    keyCode: {key_code_js},
                    which: {key_code_js},
                    shiftKey: {shift_modifier},
                    metaKey: {meta_modifier},
                    bubbles: true,
                    cancelable: true
                }});
                const keyupEvent = new KeyboardEvent('keyup', {{
                    key: '{key.upper()}',
                    code: '{key.upper()}',
                    keyCode: {key_code_js},
                    which: {key_code_js},
                    shiftKey: {shift_modifier},
                    metaKey: {meta_modifier},
                    bubbles: true,
                    cancelable: true
                }});
                
                activeEl.dispatchEvent(keydownEvent);
                activeEl.dispatchEvent(keyupEvent);
            """)
            return
        except Exception:
            # Fall back to osascript if JavaScript fails
            pass
        
        # Fallback: Try osascript (works for native Mac apps, not Electron)
        try:
            fkey_codes = {
                "f2": "120",
                "f4": "118",
                "f11": "103"
            }
            key_code = fkey_codes.get(key.lower(), "120")
            
            modifiers = []
            if use_shift:
                modifiers.append("shift down")
            if use_meta:
                modifiers.append("command down")
            if modifiers:
                mod_str = ", ".join(modifiers)
                script = f'tell application "System Events" to key code {key_code} using {{{mod_str}}}'
            else:
                script = f'tell application "System Events" to key code {key_code}'
            
            subprocess.run(["osascript", "-e", script], check=True)
            return
        except Exception as e:
            # Fall through to final JavaScript/ActionChains approach
            pass
    
    # On Windows/Linux, prefer native key delivery first.
    # JS KeyboardEvent dispatch can succeed technically but not trigger app commands.
    if not _is_macos():
        actions = ActionChains(driver)
        actions.move_to_element(target).click(target)

        if use_shift:
            actions.key_down(Keys.SHIFT)
        if use_meta:
            actions.key_down(Keys.META)

        if key.lower() == "f2":
            actions.send_keys(Keys.F2)
        elif key.lower() == "f4":
            actions.send_keys(Keys.F4)
        elif key.lower() == "f11":
            actions.send_keys(Keys.F11)

        if use_meta:
            actions.key_up(Keys.META)
        if use_shift:
            actions.key_up(Keys.SHIFT)

        actions.perform()
        return

    # Map F-key to key codes for JavaScript dispatch (macOS fallback path)
    fkey_codes = {
        "f2": 113,
        "f4": 115,
        "f11": 122
    }
    key_code = fkey_codes.get(key.lower(), 113)

    try:
        shift_modifier = "true" if use_shift else "false"
        meta_modifier = "true" if use_meta else "false"
        driver.execute_script(f"""
            const activeEl = document.activeElement || document.body;
            activeEl.focus();

            const keydownEvent = new KeyboardEvent('keydown', {{
                key: '{key.upper()}',
                code: '{key.upper()}',
                keyCode: {key_code},
                which: {key_code},
                shiftKey: {shift_modifier},
                metaKey: {meta_modifier},
                bubbles: true,
                cancelable: true
            }});
            const keyupEvent = new KeyboardEvent('keyup', {{
                key: '{key.upper()}',
                code: '{key.upper()}',
                keyCode: {key_code},
                which: {key_code},
                shiftKey: {shift_modifier},
                metaKey: {meta_modifier},
                bubbles: true,
                cancelable: true
            }});

            activeEl.dispatchEvent(keydownEvent);
            activeEl.dispatchEvent(keyupEvent);
        """)
        return
    except Exception:
        pass

    # Final fallback for Windows/Linux - use ActionChains
    actions = ActionChains(driver)
    actions.move_to_element(target).click(target)
    
    if use_shift:
        actions.key_down(Keys.SHIFT)
    if use_meta:
        actions.key_down(Keys.META)
    
    # Send the F-key
    if key.lower() == "f2":
        actions.send_keys(Keys.F2)
    elif key.lower() == "f4":
        actions.send_keys(Keys.F4)
    elif key.lower() == "f11":
        actions.send_keys(Keys.F11)
    
    if use_meta:
        actions.key_up(Keys.META)
    if use_shift:
        actions.key_up(Keys.SHIFT)
    
    actions.perform()


def _get_macos_fkey_code(fkey_name: str) -> str:
    """Get the macOS key code for F-keys."""
    # macOS key codes for F-keys
    fkey_codes = {
        "F2": "120",    # F2 key code
        "F4": "118",    # F4 key code
        "F11": "103",   # F11 key code
    }
    return fkey_codes.get(fkey_name, "120")


@keyword("Press Auto Increment First Shortcut")
def press_auto_increment_first_shortcut(locator: Optional[str] = None) -> None:
    """Press SHIFT+F4 for auto increment first digit."""
    _press_fkey("f4", locator=locator, use_shift=True)


@keyword("Press Auto Increment Last Shortcut")
def press_auto_increment_last_shortcut(locator: Optional[str] = None) -> None:
    """Press F4 for auto increment last digit."""
    _press_fkey("f4", locator=locator, use_shift=False)


@keyword("Press F2 Key")
def press_f2_key(locator: Optional[str] = None) -> None:
    """Press F2 key to open Signal Routing Pane."""
    _press_fkey("f2", locator=locator, use_shift=False)


@keyword("Press Auto Decrement First Shortcut")
def press_auto_decrement_first_shortcut(locator: Optional[str] = None) -> None:
    """Press F11 for auto decrement first digit with compatibility fallbacks."""
    try:
        _press_fkey("f11", locator=locator, use_shift=False)
    except Exception:
        _press_fkey("f11", locator=locator, use_shift=True)


@keyword("Press Auto Decrement Last Shortcut")
def press_auto_decrement_last_shortcut(locator: Optional[str] = None) -> None:
    """Press SHIFT+F11 for auto decrement last digit with compatibility fallbacks."""
    try:
        _press_fkey("f11", locator=locator, use_shift=True)
    except Exception:
        _press_fkey("f11", locator=locator, use_meta=True)

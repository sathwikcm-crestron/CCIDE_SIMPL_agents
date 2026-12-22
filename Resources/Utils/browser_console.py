"""
Custom library to provide browser console logging functionality.
Wraps the Browser library's get_console_log method.
"""
from robot.libraries.BuiltIn import BuiltIn


def get_browser_console_log():
    """Get browser console logs from the current browser driver.
    
    Returns a list of console log entries, each with 'level' and 'message' keys.
    Falls back to an empty list if console logs are not available.
    
    Example:
        ${logs}=    Get Browser Console Log
        FOR    ${entry}    IN    @{logs}
            Log    ${entry}[level]: ${entry}[message]
        END
    """
    try:
        # Try to use the Browser library if available
        browser = BuiltIn().get_library_instance("Browser")
        if hasattr(browser, "get_console_log"):
            return browser.get_console_log()
    except Exception:
        pass
    
    try:
        # Try to extract console logs from Selenium driver
        selenium = BuiltIn().get_library_instance("SeleniumLibrary")
        driver = selenium.driver
        
        # For Chrome/Chromium browsers
        if hasattr(driver, "get_log"):
            logs = driver.get_log("browser")
            # Convert Selenium log format to expected format
            return [{"level": log.get("level", "INFO"), "message": log.get("message", "")} for log in logs]
    except Exception:
        pass
    
    # Return empty list if console logs are not available
    return []


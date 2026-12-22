import ctypes
import os
import sys

CSIDL_PERSONAL = 5


def get_documents_directory():
    """Return the user's real Documents folder; on Windows it may be redirected (e.g. to OneDrive), unlike ~/Documents."""
    if sys.platform == "win32":
        buffer = ctypes.create_unicode_buffer(260)
        if ctypes.windll.shell32.SHGetFolderPathW(None, CSIDL_PERSONAL, None, 0, buffer) == 0 and buffer.value:
            return buffer.value
    return os.path.join(os.path.expanduser("~"), "Documents")


def get_construct_solutions_directory():
    """Return Construct's default Solutions folder, where imported legacy solutions are written."""
    return os.path.join(get_documents_directory(), "Crestron", "Crestron Construct", "Solutions")

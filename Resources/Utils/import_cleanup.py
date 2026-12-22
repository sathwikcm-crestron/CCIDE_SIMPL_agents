import os
import re
import shutil
import stat

from robot.api import logger

import user_folders


def _solution_roots():
    return (
        user_folders.get_construct_solutions_directory(),
        os.path.join(os.path.expanduser("~"), "Documents", "Crestron", "Crestron Construct", "Solutions"),
        os.path.join(os.path.expanduser("~"), "Documents", "Solutions"),
    )


def _clear_readonly_and_retry(func, path, _exc_info):
    # Construct marks some solution folders (e.g. 'repository') read-only, which Windows refuses to delete.
    os.chmod(path, stat.S_IWRITE)
    func(path)


def remove_imported_solution_folders_from_disk(*archive_names):
    """Delete solution folders created by importing ``archive_names``, including Construct's ``-N`` duplicates."""
    removed = []
    for root in dict.fromkeys(_solution_roots()):
        if not os.path.isdir(root):
            continue
        for folder in os.listdir(root):
            path = os.path.join(root, folder)
            if not os.path.isdir(path):
                continue
            # Construct may name the solution after the .smw, which uses spaces where the ZIP uses underscores.
            normalized = folder.replace(" ", "_")
            if any(re.fullmatch(re.escape(name.replace(" ", "_")) + r"(-\d+)?", normalized) for name in archive_names):
                shutil.rmtree(path, onerror=_clear_readonly_and_retry)
                removed.append(path)
    logger.info("Removed imported solution folders: %s" % (removed or "none"))
    return removed

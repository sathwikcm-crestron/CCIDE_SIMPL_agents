import os
import sys
import glob
import subprocess

DROP_BUILD_ORDER = [
    "apphost",
    "programming",
    "ui"
]

DROP_BUILD_ROOT = r"C:\Omni_builds\drop-win"
INSTALLER_PREFIX = "crestron_construct"


def find_installer(folder):
    pattern = os.path.join(folder, f"{INSTALLER_PREFIX}*.exe")
    files = glob.glob(pattern)

    if not files:
        return None

    return files[0]


def install_build(component, installer):
    print(f"\nInstalling [{component}]")
    print(f"Installer: {installer}")

    # Replace /S with the correct silent switch if needed
    cmd = [installer, "/S"]

    try:
        process = subprocess.run(
            cmd,
            check=False
        )

        if process.returncode == 0:
            print(f"[PASS] {component} installed successfully")
            return True

        print(
            f"[FAIL] {component} installation failed "
            f"(Exit Code={process.returncode})"
        )

        return False

    except Exception as ex:
        print(f"[FAIL] {component}: {str(ex)}")
        return False


def main():

    if not os.path.exists(DROP_BUILD_ROOT):
        print(f"Drop build folder not found: {DROP_BUILD_ROOT}")
        sys.exit(1)

    installed_count = 0

    for component in DROP_BUILD_ORDER:

        folder = os.path.join(DROP_BUILD_ROOT, component)

        if not os.path.isdir(folder):
            print(f"[SKIP] Folder not found: {folder}")
            continue

        installer = find_installer(folder)

        if installer is None:
            print(f"[FAIL] No installer found in {folder}")
            sys.exit(1)

        if not install_build(component, installer):
            sys.exit(1)

        installed_count += 1

    if installed_count == 0:
        print("No installers found.")
        sys.exit(1)

    print("\nAll drop builds installed successfully.")
    sys.exit(0)


if __name__ == "__main__":
    main()
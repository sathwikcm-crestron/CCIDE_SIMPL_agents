import platform
import argparse
import time
import glob
import os
import math
import sys
import shutil
import concurrent.futures
from pathlib import Path
from typing import Tuple


WINDOWS = "Windows"
MAC = "Darwin"
BASE_BUILD_PATH = "\\\\crestdata2.crestron.com\\Codestore\\SWTools\\Alpha\\Omni"
WINDOW_APP = "crestron_construct_application.exe"
MAC_APP = "crestron_construct_application.pkg"
OMNI_BUILD_WIN = "C:\\omni_builds"


def get_dest_path(current_system):
    if current_system == WINDOWS:
         if os.path.exists(OMNI_BUILD_WIN) and os.path.isdir(OMNI_BUILD_WIN):
            print(f"Directory exists: {OMNI_BUILD_WIN}")
            shutil.rmtree(OMNI_BUILD_WIN)
            print(f"Directory deleted: {OMNI_BUILD_WIN}")
         else:
            print(f"Directory does not exist: {OMNI_BUILD_WIN}")
         os.makedirs(OMNI_BUILD_WIN, exist_ok=True)
         dest_path = rf"{OMNI_BUILD_WIN}\{WINDOW_APP}"
    elif current_system == MAC:
        dest_path = rf"/Users/crestron/Desktop/{MAC_APP}"
    else:
        print("Incorrect OS")
        dest_path = None
    return dest_path


def copy_large_file(src, dst):
    '''
    Copy a large file showing progress with parallel copying support for macOS.
    '''
    print(f"copying {src} --> {dst}")
    if os.path.exists(src) is False:
        print(f"ERROR: file does not exist:{src}")
        sys.exit(1)

    # Start the timer and get the size.
    start = time.time()
    size = os.stat(src).st_size
    print('{} bytes'.format(size))

    # On macOS, use ditto or rsync for optimal I/O performance
    current_system = platform.system()
    if current_system == MAC:
        import subprocess
        try:
            # Try ditto first (optimized for large files)
            result = subprocess.run(
                ["ditto", src, dst],
                capture_output=True,
                text=True,
                check=True,
                timeout=900  # 15 minute timeout
            )
            elapsed = time.time() - start
            print('copied "{}" --> "{}" in {:,.1f}s (ditto)'.format(src, dst, elapsed))
            return
        except (subprocess.CalledProcessError, FileNotFoundError, subprocess.TimeoutExpired):
            pass  # Fall through to parallel copy
    
    # Adjust the chunk size to the input size (use at least 8MB for better performance)
    divisor = 1000  # 1%
    chunk_size = max(8 * 1024 * 1024, math.ceil(size / divisor))
    while chunk_size == 0 and divisor > 0:
        divisor /= 10
        chunk_size = size / divisor
    
    # For very large files (>500MB), use parallel copying
    if size > 500 * 1024 * 1024 and current_system == MAC:
        try:
            _copy_parallel_large_file(src, dst, size, chunk_size, start)
            return
        except Exception as e:
            print(f"Parallel copy failed, falling back to sequential: {e}")
    
    print('chunk size is {}'.format(chunk_size))

    # Copy sequentially
    try:
        with open(src, 'rb') as ifp:
            with open(dst, 'wb') as ofp:
                copied = 0  # bytes
                chunk = ifp.read(chunk_size)
                print_count = 0
                while chunk:
                    # Write and calculate how much has been written so far.
                    ofp.write(chunk)
                    copied += len(chunk)
                    per = 100. * float(copied) / float(size)

                    # Calculate the estimated time remaining.
                    elapsed = time.time() - start  # elapsed so far
                    avg_time_per_byte = elapsed / float(copied)
                    remaining = size - copied
                    est = remaining * avg_time_per_byte
                    est1 = size * avg_time_per_byte
                    eststr = 'rem={:>.1f}s, tot={:>.1f}s'.format(est, est1)

                    # Write out the status.
                    if print_count%50 == 0:  # Print every 50 chunks
                        print('{:>6.1f}%  {}  {} --> {} '.format(per, eststr, src, dst))
                    print_count += 1
                    # Read in the next chunk.
                    chunk = ifp.read(chunk_size)

    except IOError as obj:
        print('\nERROR: {}'.format(obj))
        sys.exit(1)

    elapsed = time.time() - start
    print('copied "{}" --> "{}" in {:,.1f}s'.format(src, dst, elapsed))


def _copy_parallel_large_file(src: str, dst: str, size: int, chunk_size: int, start_time: float) -> None:
    """Parallel chunked copy for large files using multiple threads (macOS)."""
    import subprocess
    
    # Try rsync for parallel copying (faster than sequential)
    try:
        result = subprocess.run(
            ["rsync", "-av", "--partial-dir=.rsync-tmp", str(src), str(dst)],
            capture_output=True,
            text=True,
            check=True,
            timeout=900  # 15 minute timeout
        )
        elapsed = time.time() - start_time
        print('copied "{}" --> "{}" in {:,.1f}s (rsync parallel)'.format(src, dst, elapsed))
        return
    except (subprocess.CalledProcessError, FileNotFoundError, subprocess.TimeoutExpired):
        pass  # Fall through to threaded copy
    
    # Threaded parallel copy as fallback
    num_threads = min(8, max(2, (size // (100 * 1024 * 1024))))  # 1 thread per 100MB, max 8
    chunk_count = (size + chunk_size - 1) // chunk_size
    chunks_per_thread = max(1, (chunk_count + num_threads - 1) // num_threads)
    
    def copy_chunk(thread_id: int, start_offset: int, end_offset: int) -> Tuple[int, int, str]:
        """Copy a chunk of the file."""
        try:
            with open(src, "rb") as rf:
                rf.seek(start_offset)
                with open(dst, "r+b") as wf:
                    wf.seek(start_offset)
                    remaining = end_offset - start_offset
                    copied_thread = 0
                    while remaining > 0:
                        to_read = min(chunk_size, remaining)
                        chunk = rf.read(to_read)
                        if not chunk:
                            break
                        wf.write(chunk)
                        copied_thread += len(chunk)
                        remaining -= len(chunk)
                    return thread_id, copied_thread, ""
        except Exception as e:
            return thread_id, 0, str(e)
    
    # Pre-allocate destination file
    with open(dst, "wb") as f:
        f.seek(size - 1)
        f.write(b'\0')
    
    # Copy chunks in parallel
    total_copied = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=num_threads) as executor:
        futures = []
        for thread_id in range(num_threads):
            start_offset = thread_id * chunks_per_thread * chunk_size
            end_offset = min((thread_id + 1) * chunks_per_thread * chunk_size, size)
            if start_offset < size:
                futures.append(executor.submit(copy_chunk, thread_id, start_offset, end_offset))
        
        for future in concurrent.futures.as_completed(futures):
            thread_id, copied, error = future.result()
            if error:
                raise Exception(f"Error in thread {thread_id}: {error}")
            total_copied += copied
            if total_copied % (chunk_size * 50) == 0:
                per = 100.0 * total_copied / float(size)
                elapsed = time.time() - start_time
                remaining = max(0, size - total_copied)
                if elapsed > 0:
                    rate = total_copied / elapsed / (1024 * 1024)  # MB/s
                    eta = remaining / (rate * 1024 * 1024) if rate > 0 else 0
                    print('{:>6.1f}%  @ {:.1f}MB/s, ETA {:.1f}s'.format(per, rate, eta))
    
    elapsed = time.time() - start_time
    print('copied "{}" --> "{}" in {:,.1f}s (parallel threads)'.format(src, dst, elapsed))


def main():
    args = parser.parse_args()
    current_system = platform.system()
    build_type = args.build_type
    dest_path = get_dest_path(current_system)

    if os.path.exists(dest_path):
        print("Removing existing app file")
        os.remove(dest_path)
        time.sleep(5)
    else:
        print("File doesn't exist.")

    if args.build_path and args.build_path != "None":
        build_path = args.build_path
    else:
        build_path = os.path.join(BASE_BUILD_PATH, build_type)
    if current_system == MAC:
        build_path = fr"/Users/crestron/Omni_Execution/{build_type}/OmniMount"
    print(f"Build Path is ::=> {build_path}")

    if args.build_file and args.build_file != "None":
        build_file = args.build_file
        source_file = os.path.join(build_path, build_file)
    else:
        if current_system == WINDOWS:
            list_of_files = glob.glob(build_path +'\\*.exe')
        elif current_system == MAC:
            list_of_files = glob.glob(build_path +'/*.pkg')
        else:
            print("Incorrect OS to get app")
        source_file = max(list_of_files, key=os.path.getctime)

    print(f"Source File Path ::=> {source_file}")
    print(f"Destination File Path ::=> {dest_path}")

    copy_large_file(source_file, dest_path)

    try:
        if os.path.exists("build_details.txt"):
            print("Build file exist")
            os.remove("build_details.txt")
        else:
            print("Build file does not exist, no need to remove")
    except FileNotFoundError as e:
        print("Build File not found")
    file1 = open("build_details.txt","w")
    file1.writelines(os.path.basename(source_file))
    file1.close()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='FW Image Arguments')
    parser.add_argument("--build_type", action="store", required=True, choices=['RC','PR','Continuous'], help="RC, Continuous, PR etc..")
    parser.add_argument("--build_path", action="store", help="e.g. PATH=/Crestdata2/codestore/SWTools/.../RC ")
    parser.add_argument("--build_file", action="store", help="e.g. Crestron Construct 1.0800.0060.exe or Crestron Construct 1.0800.0060.pkg ")
    main()



#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Crestron Construct multi-artifact downloader (Option A: component subfolders)

Features
--------
- Supports Windows (.exe) and macOS (.pkg) automatically.
- Components: apphost, ui, programming (choose any combination or --all).
- Works with RC/PR/Continuous streams OR a Custom path (UNC/local/file://).
- Robust path handling: spaces, -, _, &, .Net, and percent-encoded URIs (%20) OK.
- Robust filename matching via regex (with/without -NOT-FOR-PUBLIC-RELEASE, ui/ui_editor, programming/programming_editor, -/_ separators).
- Parallel copy with retries and concise progress logs (CI-friendly).
- Option A layout: per-component subfolders under destination.
- Writes build_details.txt with component:relative_path per artifact.
"""
import argparse
import concurrent.futures
import math
import platform
import re
import shutil
import sys
import time
from pathlib import Path
from typing import Dict, List, Optional, Tuple
from urllib.parse import urlparse, unquote

WINDOWS = "Windows"
MAC = "Darwin"

# Defaults from environment
BASE_BUILD_PATH = r"\\crestdata2.crestron.com\Codestore\SWTools\Alpha\Omni"
OMNI_BUILD_WIN = r"C:\omni_builds"

# Components and target subfolders (Option A)
COMPONENTS = ("apphost", "ui", "programming")
COMPONENT_SUBDIR = {"apphost": "apphost", "ui": "ui", "programming": "programming"}

# ---------- Path helpers ----------

def _path_from_uri(uri: str, current_system: str) -> Path:
    """Convert file:// or smb:// URIs to a local filesystem Path."""
    parsed = urlparse(uri)
    if parsed.scheme not in ("file", "smb"):
        raise ValueError(f"Unsupported URI scheme: {parsed.scheme}")
    netloc = parsed.netloc
    path = unquote(parsed.path or "")
    if current_system == WINDOWS:
        if netloc:
            norm = path.lstrip("/").replace("/", "\\")
            return Path(f"\\\\{netloc}\\{norm}")
        else:
            p = path.lstrip("/")
            return Path(p.replace("/", "\\"))
    else:
        # macOS / POSIX
        if netloc:
            return Path(f"/{netloc}{path}")
        else:
            return Path(path)

def resolve_base_build_path(build_type: str, current_system: str, override_path: Optional[str]) -> Path:
    """
    If override_path is given, use it (supports UNC/file:// with % decoding).
    If not:
      - For Custom -> error (must supply --build_path)
      - For RC/PR/Continuous -> use your OS defaults
    """
    if override_path and override_path != "None":
        raw = override_path.strip().rstrip("\\/")
        if raw.lower().startswith(("file://", "smb://")):
            return _path_from_uri(raw, current_system)
        decoded = unquote(raw)
        return Path(decoded)

    if build_type == "Custom":
        raise SystemExit("When --build_type=Custom you must provide --build_path pointing to the folder that contains your builds.")

    base = Path(BASE_BUILD_PATH) / build_type
    if current_system == MAC:
        return Path.home() / "Omni_Execution" / build_type / "OmniMount"
    return base

def get_default_dest_dir(current_system: str) -> Path:
    if current_system == WINDOWS:
        return Path(OMNI_BUILD_WIN)
    elif current_system == MAC:
        return Path.home() / "Desktop"
    else:
        raise SystemExit("Unsupported OS for this script.")

def ensure_dest_dir(dest_dir: Path, clean_dest: bool) -> None:
    if dest_dir.exists() and clean_dest:
        shutil.rmtree(dest_dir, ignore_errors=True)
        time.sleep(1.0)
    dest_dir.mkdir(parents=True, exist_ok=True)

# ---------- Discovery logic (robust regex) ----------

def get_ext_for_os(current_system: str) -> str:
    return "exe" if current_system == WINDOWS else "pkg"

def compile_regexes(current_system: str) -> Dict[str, re.Pattern]:
    """
    Build case-insensitive regexes that:
      - tolerate '-' or '_' as separators
      - accept optional 'editor' token for ui/programming
      - accept optional -NOT-FOR-PUBLIC-RELEASE
      - accept typical version fragments (digits and dots)
    """
    ext = get_ext_for_os(current_system)
    sep = r"[_-]"
    cc_prefix = rf"crestron{sep}?construct"
    ver = r"(?:\d+(?:\.\d+)*)"      # e.g., 1.4501.0037
    nfpr = rf"(?:{sep}?NOT-FOR-PUBLIC-RELEASE)?"

    ui_pat  = rf"^{cc_prefix}{sep}?ui(?:{sep}?editor)?{sep}?{ver}?{nfpr}\." + re.escape(ext) + r"$"
    prog_pat= rf"^{cc_prefix}{sep}?programming(?:{sep}?editor)?{sep}?{ver}?{nfpr}\." + re.escape(ext) + r"$"
    app_pat = rf"^{cc_prefix}(?:{sep}?{ver})?{nfpr}\." + re.escape(ext) + r"$"

    return {"ui": re.compile(ui_pat, re.IGNORECASE),
            "programming": re.compile(prog_pat, re.IGNORECASE),
            "apphost": re.compile(app_pat, re.IGNORECASE)}

def list_files(build_dir: Path, ext: str) -> List[Path]:
    if not build_dir.exists():
        raise SystemExit(f"Build directory not found: {build_dir}")
    return [p for p in build_dir.iterdir() if p.is_file() and p.suffix.lower() == f".{ext}"]

def pick_newest(files: List[Path]) -> Optional[Path]:
    if not files:
        return None
    return max(files, key=lambda p: p.stat().st_ctime)

def resolve_source_for_component(component: str,
                                 build_dir: Path,
                                 explicit_file: Optional[str],
                                 current_system: str) -> Path:
    if explicit_file and explicit_file != "None":
        p = (build_dir / explicit_file).resolve()
        if not p.exists():
            raise FileNotFoundError(f"Explicit file for {component} not found: {p}")
        return p

    ext = get_ext_for_os(current_system)
    regexes = compile_regexes(current_system)
    rx = regexes[component]

    candidates = list_files(build_dir, ext)

    if component == "apphost":
        # Exclude any file that looks like UI/Programming
        filtered = []
        for f in candidates:
            name = f.name.lower()
            if "ui_editor" in name or "programming_editor" in name:
                continue
            if re.search(r"(^|[_\-\s])ui([_\-\s]|$)", name) or re.search(r"(^|[_\-\s])programming([_\-\s]|$)", name):
                continue
            filtered.append(f)
        candidates = filtered

    matches = [p for p in candidates if rx.match(p.name)]
    newest = pick_newest(matches)
    if not newest:
        raise FileNotFoundError(f"No {component} build found in: {build_dir}")
    return newest.resolve()

# ---------- Copy & retries ----------

def copy_with_progress(src: Path, dst: Path, quiet: bool = False, chunk_divisor: int = 1000) -> Tuple[bool, str]:
    try:
        if not src.exists():
            return False, f"ERROR: source not found: {src}"
        size = src.stat().st_size
        t0 = time.time()
        dst.parent.mkdir(parents=True, exist_ok=True)
        chunk_size = max(1, math.ceil(size / float(chunk_divisor)))
        copied = 0
        with src.open("rb") as rf, dst.open("wb") as wf:
            while True:
                chunk = rf.read(chunk_size)
                if not chunk:
                    break
                wf.write(chunk)
                copied += len(chunk)
                if not quiet and size > 0 and copied % (chunk_size * 100) == 0:
                    per = 100.0 * copied / float(size)
                    elapsed = time.time() - t0
                    avg = elapsed / copied if copied else 0
                    remaining = max(0, size - copied)
                    eta = remaining * avg
                    print(f"{src.name}: {per:5.1f}%  rem={eta:,.1f}s")

        if dst.stat().st_size != size:
            return False, f"ERROR: size mismatch after copy: {src} -> {dst}"
        return True, f"Copied {src.name} -> {dst} in {time.time() - t0:,.1f}s"
    except Exception as e:
        return False, f"ERROR copying {src} -> {dst}: {e}"

def copy_with_retries(src: Path, dst: Path, retries: int, quiet: bool) -> Tuple[bool, str]:
    attempt = 0
    delay = 1.5
    while attempt <= retries:
        ok, msg = copy_with_progress(src, dst, quiet=quiet)
        if ok:
            return ok, msg
        attempt += 1
        if attempt <= retries:
            if not quiet:
                print(f"{msg}\nRetrying in {delay:.1f}s (attempt {attempt}/{retries})...")
            time.sleep(delay)
            delay = min(delay * 2, 30)
    return False, msg

# ---------- Manifest ----------

def write_build_details(details_path: Path, entries: List[Tuple[str, str]]) -> None:
    """entries: list of (component, relative_path_str)"""
    try:
        details_path.unlink(missing_ok=True)
    except Exception:
        pass
    details_path.parent.mkdir(parents=True, exist_ok=True)
    with details_path.open("w", encoding="utf-8") as f:
        for comp, rel in entries:
            f.write(f"{comp}:{rel}\n")

# ---------- CLI ----------

def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(description="Download one or more Construct builds (robust Option A).")
    p.add_argument(
        "--build_type",
        required=True,
        choices=["RC", "PR", "Continuous", "Custom"],
        help="Build stream. Use 'Custom' when you provide --build_path."
    )
    p.add_argument(
        "--build_path",
        help="Override build directory (UNC/local/file://). Handles spaces, -, _, & automatically. REQUIRED when --build_type=Custom."
    )
    p.add_argument("--dest_dir", help="Destination directory (default OS-specific).")
    p.add_argument("--components", nargs="+", choices=list(COMPONENTS),
                   help="One or more components: apphost ui programming")
    p.add_argument("--all", action="store_true", help="Download all three components.")
    p.add_argument("--apphost_file", help="Exact file name for apphost.")
    p.add_argument("--ui_file", help="Exact file name for UI editor.")
    p.add_argument("--programming_file", help="Exact file name for Programming editor.")
    p.add_argument("--clean_dest", action="store_true", help="Delete destination directory before copying.")
    p.add_argument("--retries", type=int, default=3, help="Retries per file on failure.")
    p.add_argument("--quiet", action="store_true", help="Reduce console output for CI.")
    return p.parse_args()

def main():
    args = parse_args()
    current_system = platform.system()
    if current_system not in (WINDOWS, MAC):
        raise SystemExit("Unsupported OS.")

    # Which components?
    components = list(COMPONENTS) if args.all else (args.components or ["apphost"])

    build_dir = resolve_base_build_path(args.build_type, current_system, args.build_path)
    dest_root = Path(args.dest_dir) if args.dest_dir else get_default_dest_dir(current_system)
    ensure_dest_dir(dest_root, clean_dest=args.clean_dest)

    explicit_map: Dict[str, Optional[str]] = {
        "apphost": args.apphost_file,
        "ui": args.ui_file,
        "programming": args.programming_file
    }

    # Resolve sources
    tasks: List[Tuple[str, Path, Path]] = []
    for comp in components:
        src = resolve_source_for_component(comp, build_dir, explicit_map.get(comp), current_system)
        subdir = dest_root / COMPONENT_SUBDIR[comp]
        dst = subdir / src.name  # keep original filename (preserves version & markers)
        tasks.append((comp, src, dst))

    if not args.quiet:
        print(f"Build dir: {build_dir}")
        print(f"Destination root: {dest_root}")
        print("Planned copies:")
        for comp, src, dst in tasks:
            print(f"  - {comp}: {src.name} -> {dst}")

    # Parallel copy
    results: List[Tuple[str, bool, str, Path, Path]] = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=min(4, len(tasks) or 1)) as ex:
        futmap = {ex.submit(copy_with_retries, src, dst, args.retries, args.quiet): (comp, src, dst)
                  for comp, src, dst in tasks}
        for fut in concurrent.futures.as_completed(futmap):
            comp, src, dst = futmap[fut]
            ok, msg = fut.result()
            results.append((comp, ok, msg, src, dst))
            print(msg)

    # Fail if any failed
    failed = [r for r in results if not r[1]]
    if failed:
        for comp, ok, msg, src, dst in failed:
            print(f"[FAIL] {comp}: {src.name} -> {dst} :: {msg}", file=sys.stderr)
        raise SystemExit(1)

    # Write manifest with relative paths from dest_root
    details_entries: List[Tuple[str, str]] = []
    for comp, ok, msg, src, dst in results:
        rel = str(dst.relative_to(dest_root))
        details_entries.append((comp, rel))
    write_build_details(dest_root / "build_details.txt", details_entries)

    if not args.quiet:
        print("All requested artifacts downloaded successfully.")
        print(f"build_details.txt -> {dest_root / 'build_details.txt'}")

if __name__ == "__main__":
    main()
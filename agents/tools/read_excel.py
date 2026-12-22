"""Dump every sheet of the manual test-case Excel/CSV files to Markdown + JSON for the agents.

Usage:  python agents/tools/read_excel.py [file or folder ...]        (macOS: python3)
        (no arguments = every .xlsx/.xlsm/.xls/.csv directly in agents/excel/)
Output: agents/excel/parsed/<file>__<sheet>.md and .json, plus an overview printed to the console.
        Regression files named CONSIM-<id> with Action + Expected Result columns also give parsed/cases/CONSIM_<id>.md.
"""
import json
import re
import sys
from pathlib import Path

from construct_app import use_venv

use_venv()
import pandas as pd  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
EXCEL_DIR = ROOT / "excel"
OUT_DIR = EXCEL_DIR / "parsed"
TYPES = {".xlsx", ".xlsm", ".xls", ".csv"}


def slug(text: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]+", "_", str(text)).strip("_") or "sheet"


def test_files(folder: Path) -> list:
    return sorted(p for p in folder.iterdir() if p.suffix.lower() in TYPES and not p.name.startswith("~$"))


def write_regression_case(file: Path, frame) -> None:
    match = re.fullmatch(r"CONSIM[-_ ]?(\d+)", file.stem.strip(), re.IGNORECASE)
    if not match or not {"Action", "Expected Result"} <= set(frame.columns):
        return
    cell = lambda text: re.sub(r"\s*\n\s*", " ", text.strip()).replace("|", "\\|")
    rows = [f"| {n} | {cell(a)} | {cell(e)} |" for n, (a, e) in enumerate(zip(frame["Action"], frame["Expected Result"]), 1)]
    case = OUT_DIR / "cases" / f"CONSIM_{match[1]}.md"
    case.parent.mkdir(exist_ok=True)
    case.write_text("\n".join([f"# CONSIM_{match[1]}", "", "| # | Step | Expected |", "|---|---|---|", *rows, ""]), encoding="utf-8")
    print(f"  -> {case.relative_to(ROOT.parent)} ({len(rows)} steps)")


def main() -> None:
    given = [Path(a) for a in sys.argv[1:]] or [EXCEL_DIR]
    files = [f for path in given for f in (test_files(path) if path.is_dir() else [path])]
    if not files:
        sys.exit(f"No Excel files given and none found in {EXCEL_DIR}")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for file in files:
        if file.suffix.lower() == ".csv":
            sheets = {"csv": pd.read_csv(file, dtype=str, encoding="utf-8-sig")}
        else:
            sheets = pd.read_excel(file, sheet_name=None, dtype=str)
        for name, frame in sheets.items():
            frame = frame.dropna(how="all").dropna(axis=1, how="all").fillna("")
            # Merged cells in manual test sheets often leave the test ID only on the first row of a case.
            base = OUT_DIR / f"{slug(file.stem)}__{slug(name)}"
            base.with_suffix(".json").write_text(
                json.dumps(frame.to_dict(orient="records"), indent=2, ensure_ascii=False), encoding="utf-8"
            )
            base.with_suffix(".md").write_text(
                f"# {file.name} / {name}\n\nRows: {len(frame)}\n\n" + frame.to_markdown(index=False), encoding="utf-8"
            )
            print(f"{file.name} | sheet '{name}' | rows {len(frame)} | columns {list(frame.columns)}")
            write_regression_case(file, frame)
    print(f"Written to {OUT_DIR}")


if __name__ == "__main__":
    main()

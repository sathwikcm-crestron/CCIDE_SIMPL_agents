"""Dump every sheet of the manual test-case Excel files to Markdown + JSON for the agents.

Usage:  agents/.venv-tools/bin/python agents/tools/read_excel.py [file.xlsx ...]
        (no arguments = every .xlsx/.xlsm/.xls in agents/excel/)
Output: agents/excel/parsed/<file>__<sheet>.md and .json, plus an overview printed to the console.
"""
import json
import re
import sys
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
EXCEL_DIR = ROOT / "excel"
OUT_DIR = EXCEL_DIR / "parsed"


def slug(text: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]+", "_", str(text)).strip("_") or "sheet"


def main() -> None:
    files = [Path(a) for a in sys.argv[1:]] or sorted(
        p for p in EXCEL_DIR.iterdir() if p.suffix.lower() in {".xlsx", ".xlsm", ".xls"} and not p.name.startswith("~$")
    )
    if not files:
        sys.exit(f"No Excel files given and none found in {EXCEL_DIR}")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for file in files:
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
    print(f"Written to {OUT_DIR}")


if __name__ == "__main__":
    main()

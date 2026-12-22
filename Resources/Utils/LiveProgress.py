import argparse
import hashlib
import html
import json
import os
import re
from collections import Counter
from datetime import datetime
from pathlib import Path

from robot.api import logger
from robot.libraries.BuiltIn import BuiltIn


def render_status(destination, rows, phase):
    counts = Counter(row["status"] for row in rows)
    completed = sum(counts[status] for status in ("PASS", "FAIL", "SKIP"))
    summary = (
        f"TOTAL={len(rows)} COMPLETED={completed} PASS={counts['PASS']} "
        f"FAIL={counts['FAIL']} SKIP={counts['SKIP']} "
        f"RUNNING={counts['RUNNING']} NOT_RUN={counts['DEFERRED']} "
        f"ERROR={counts['ERROR']}"
    )
    lines = [
        f"# {html.escape(phase)}", "", summary, "",
        f"Updated: {datetime.now().astimezone().isoformat(timespec='seconds')}", "",
        "| # | Status | Test |", "| --- | --- | --- |",
    ]
    for index, row in enumerate(rows, start=1):
        name = html.escape(row["longname"]).replace("|", "&#124;").replace("\n", " ")
        lines.append(f"| {index} | {row['status']} | {name} |")
    destination = Path(destination)
    destination.parent.mkdir(parents=True, exist_ok=True)
    temporary = destination.with_name(f".{destination.name}.{os.getpid()}.tmp")
    temporary.write_text("\n".join(lines) + "\n", encoding="utf-8")
    temporary.replace(destination)
    return summary


def log_progress(destination, rows, summary, phase, label="Robot Run", test=None):
    completed = sum(row["status"] in ("PASS", "FAIL", "SKIP") for row in rows)
    percentage = completed * 100 / len(rows) if rows else 0
    lines = [
        "", "=" * 78,
        f"[CCIDE PROGRESS] {phase} | {label}",
        f"Completed: {completed}/{len(rows)} ({percentage:.0f}%)",
        summary,
    ]
    if test:
        lines.append(f"Test: {test}")
    lines.extend([f"Progress file: {destination}", "=" * 78, ""])
    logger.console("\n".join(lines))


class LiveProgress:
    ROBOT_LISTENER_API_VERSION = 3

    def __init__(self):
        self.destination = Path(os.environ.get("LIVE_STATUS_FILE", "liveProgress.md"))
        self.plan = os.environ.get("LIVE_STATUS_PLAN")
        self.rows = []
        self.label = os.environ.get("LIVE_STATUS_LABEL", "Robot Run")
        self.original_names = {}
        self.generated_names = []
        self.planned_names = None

    def start_suite(self, data, result):
        if data.parent is None:
            if self.plan:
                self.rows = json.loads(Path(self.plan).read_text(encoding="utf-8"))
                self.planned_names = [row["longname"] for row in self.rows]
            summary = render_status(self.destination, self.rows, f"{self.label}: Running")
            log_progress(self.destination, self.rows, summary, "RUN STARTED", self.label)

    def _record(self, result, status):
        for row in self.rows:
            if row["longname"] == result.longname:
                row["status"] = status
                break
        else:
            self.rows.append({"longname": result.longname, "status": status})
        return render_status(self.destination, self.rows, f"{self.label}: Running")

    def start_test(self, data, result):
        token = os.environ.get("JENKINS_NAME_TOKEN")
        if token:
            builtin = BuiltIn()
            suite = data.parent.longname
            if suite not in self.original_names:
                self.original_names[suite] = {
                    name: builtin.get_variable_value(name)
                    for name in ("${SOLUTION_NAME}", "${PROJECT_NAME}")
                }
            names = {}
            for variable, original in self.original_names[suite].items():
                if isinstance(original, str) and re.fullmatch(r"[A-Za-z][A-Za-z0-9_]{0,39}", original):
                    identity = json.dumps([token, data.longname, original])
                    suffix = hashlib.sha256(identity.encode()).hexdigest()[:11]
                    value = f"{original[:4]}_{suffix}"
                    builtin.set_suite_variable(variable, value)
                    names[variable] = value
            self.generated_names.append({"longname": data.longname, "variables": names})
            names_file = os.environ.get("JENKINS_NAMES_FILE")
            if names_file:
                Path(names_file).write_text(json.dumps(self.generated_names, indent=2) + "\n", encoding="utf-8")
        summary = self._record(result, "RUNNING")
        if os.environ.get("LIVE_STATUS_FINAL_PHASE"):
            log_progress(self.destination, self.rows, summary, "TEST STARTED", self.label, result.longname)

    def end_test(self, data, result):
        summary = self._record(result, result.status)
        log_progress(self.destination, self.rows, summary, f"TEST {result.status}", self.label, result.longname)

    def close(self):
        phase = os.environ.get("LIVE_STATUS_FINAL_PHASE") or ("Between Cases" if self.plan else "Run Complete")
        if phase == "Run Complete":
            actual = [row["longname"] for row in self.rows]
            complete = bool(self.rows) and all(row["status"] in ("PASS", "FAIL", "SKIP") for row in self.rows)
            complete = complete and len(actual) == len(set(actual))
            if self.planned_names is not None:
                complete = complete and actual == self.planned_names
            if not complete:
                phase = "Interrupted or Incomplete"
        summary = render_status(self.destination, self.rows, f"{self.label}: {phase}")
        announcement = "TEST EVENTS COMPLETE; AWAITING RESULT VALIDATION" if phase == "Run Complete" and os.environ.get("LIVE_STATUS_FINAL_PHASE") else phase
        log_progress(self.destination, self.rows, summary, announcement, self.label)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Render a batch plan as live Markdown status.")
    parser.add_argument("plan", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("phase")
    arguments = parser.parse_args()
    plan_rows = json.loads(arguments.plan.read_text(encoding="utf-8"))
    summary = render_status(arguments.destination, plan_rows, arguments.phase)
    phase = f"FINAL RESULT: {arguments.phase}" if arguments.phase == "Run Complete" else arguments.phase
    log_progress(arguments.destination, plan_rows, summary, phase, os.environ.get("LIVE_STATUS_LABEL", "Robot Run"))
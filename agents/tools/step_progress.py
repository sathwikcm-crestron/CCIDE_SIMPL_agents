"""Robot listener used by run_robot.py: shows which '#Step N - ...' of the test is running and how long is left.

Writes agents/PROGRESS.md (keep it open in VS Code) and one console line per step. The time left comes from the
last complete run of the same test, so the first run shows only the step and the elapsed time.
"""
import bisect
import json
import os
import re
import sys
import time
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PROGRESS = ROOT / "agents" / "PROGRESS.md"
RESULTS = ROOT / "agents" / "robot-results"
STEP = re.compile(r"^\s*#\s*Step\s+(\d+)\s*[-:–]\s*(.+?)\s*$", re.IGNORECASE)


def minutes(seconds):
    return f"{int(seconds) // 60}m {int(seconds) % 60:02d}s"


class step_progress:
    ROBOT_LISTENER_API_VERSION = 2

    def __init__(self):
        self.out = Path(os.environ["STEP_PROGRESS_OUT"])
        self.source = None
        self.written = 0

    def start_test(self, name, attrs):
        self.name, self.source = name, os.path.normcase(attrs["source"])
        lines = Path(attrs["source"]).read_text(encoding="utf-8-sig").splitlines()
        # Keywords defined in the same file come after the test and must not move the step forward.
        self.end = next((n for n, line in enumerate(lines, 1) if n > attrs["lineno"] and line.startswith("***")), len(lines) + 1)
        found = [(n, match) for n, line in enumerate(lines[:self.end - 1], 1) if (match := STEP.match(line))]
        self.lines = [number for number, _ in found]
        self.steps = [f"Step {match[1]} - {match[2]}" for _, match in found]
        self.current, self.durations, self.keyword = -1, {}, ""
        self.started = self.step_started = time.time()
        self.previous = self._previous_run()
        self._write("RUNNING", force=True)

    def _file(self, folder):
        return folder / f"step_times_{Path(self.source).stem}.json"

    def _previous_run(self):
        for folder in sorted(RESULTS.iterdir(), key=lambda f: f.name[-15:], reverse=True):
            if folder != self.out and self._file(folder).exists():
                times = json.loads(self._file(folder).read_text(encoding="utf-8"))
                if list(times) == self.steps:
                    return times
        return None

    def start_keyword(self, name, attrs):
        if self.source is None:
            return
        self.keyword = attrs["kwname"] or self.keyword
        if attrs["source"] and os.path.normcase(attrs["source"]) == self.source and attrs["lineno"] < self.end and attrs["type"] != "TEARDOWN":
            step = bisect.bisect_right(self.lines, attrs["lineno"]) - 1
            if step > self.current:
                self._finish_step()
                self.current, self.step_started = step, time.time()
                self._write("RUNNING", force=True)
                print(f"\n>> [{step + 1}/{len(self.steps)}] {self.steps[step]}  ({self._times()})", file=sys.__stdout__, flush=True)
        self._write("RUNNING")

    def end_test(self, name, attrs):
        self._finish_step()
        if attrs["status"] == "PASS" and self.steps:
            self._file(self.out).write_text(json.dumps(self.durations, indent=1, ensure_ascii=False), encoding="utf-8")
        self._write(attrs["status"], force=True, message=attrs["message"])
        self.source = None

    def _finish_step(self):
        if self.current >= 0:
            self.durations[self.steps[self.current]] = round(time.time() - self.step_started, 1)

    def _times(self):
        elapsed = f"elapsed {minutes(time.time() - self.started)}"
        if not self.previous:
            return f"{elapsed}, time left unknown on the first run"
        now = max(self.current, 0)
        left = sum(self.previous[step] for step in self.steps[now:]) - (time.time() - self.step_started)
        return f"{elapsed}, about {minutes(max(left, 0))} left"

    def _write(self, status, force=False, message=""):
        if not force and time.time() - self.written < 3:
            return
        self.written = time.time()
        rows = []
        for index, step in enumerate(self.steps):
            mark = "✅" if index < self.current or status == "PASS" else "⬜"
            if index == self.current and status != "PASS":
                mark = "▶️" if status == "RUNNING" else "❌"
            took = minutes(self.durations[step]) if step in self.durations else ""
            rows.append(f"| {mark} | {step.replace('|', '/')[:140]} | {took} |")
        text = [
            f"# {status}: {self.name}", "",
            f"**Step {self.current + 1} of {len(self.steps)}** · {self._times() if status == 'RUNNING' else 'took ' + minutes(time.time() - self.started)}", "",
            f"Last update {datetime.now():%H:%M:%S} · doing: {self.keyword}" if status == "RUNNING" else f"Finished {datetime.now():%H:%M:%S}",
            *(["", f"**Error:** {message[:500]}"] if message else []),
            "", "| | Step | Time |", "|---|---|---|", *rows, "",
        ]
        try:
            PROGRESS.write_text("\n".join(text), encoding="utf-8")
        except OSError:
            pass  # OneDrive or the editor may lock the file for a moment; the next update writes it.

"""Count the regression tests per machine tag (vm / run / tagN) and suggest the emptiest slot for a new test.

Usage:  python agents/tools/tag_counts.py
"""
import re
from collections import Counter
from pathlib import Path

TESTS = Path(__file__).resolve().parents[2] / "Tests"
GROUPS = {"vm": ["vm1", "vm2"], "run": ["run1", "run2", "run3", "run4"], "tag": [f"tag{n}" for n in range(1, 7)]}


def main():
    counts, pairs, untagged, total = Counter(), Counter(), [], 0
    for file in sorted(TESTS.rglob("*.robot")):
        match = re.search(r"\[Tags\](.*)", file.read_text(encoding="utf-8-sig", errors="replace"))
        tags = set(match.group(1).split()) if match else set()
        if "regression" not in tags:
            continue
        total += 1
        counts.update(tags)
        pairs.update((vm, run) for vm in GROUPS["vm"] for run in GROUPS["run"] if {vm, run} <= tags)
        if any(not tags & set(names) for names in GROUPS.values()):
            untagged.append(file.name)

    print(f"Regression tests: {total}\n\n| | {' | '.join(GROUPS['run'])} | Total |\n|---|---|---|---|---|---|")
    for vm in GROUPS["vm"]:
        print(f"| {vm} | {' | '.join(str(pairs[vm, run]) for run in GROUPS['run'])} | {counts[vm]} |")
    print(f"| Total | {' | '.join(str(counts[run]) for run in GROUPS['run'])} | |")
    print("\n" + ", ".join(f"{tag}: {counts[tag]}" for tag in GROUPS["tag"]))
    vm, run = min(((vm, run) for vm in GROUPS["vm"] for run in GROUPS["run"]), key=lambda pair: pairs[pair])
    print(f"\nEmptiest slot: {vm}    {run}    {min(GROUPS['tag'], key=lambda tag: counts[tag])}")
    if untagged:
        print("Still without vm/run/tag: " + ", ".join(untagged))


if __name__ == "__main__":
    main()

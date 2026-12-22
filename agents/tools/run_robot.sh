#!/bin/bash
# macOS shortcut for run_robot.py (same arguments and environment variables, see there).
exec python3 "$(dirname "$0")/run_robot.py" "$@"

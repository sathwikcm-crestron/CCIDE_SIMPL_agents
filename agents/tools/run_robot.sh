#!/bin/bash
# Run 1–2 Robot tests from this sandbox against the installed Crestron Construct.
# Usage:  agents/tools/run_robot.sh <CONSIM id> [<CONSIM id>] [-- extra robot options]
#   e.g.  agents/tools/run_robot.sh 4618
#         CRASH_FLAG=off agents/tools/run_robot.sh 4618      (launch without --js-flags=--single-threaded)
#         CONSTRUCT_APP="/Applications/Crestron Construct.app/Contents/MacOS/Crestron Construct" agents/tools/run_robot.sh 4618
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 2
ROOT="$PWD"
PY=/Users/admin/Downloads/CCIDE/.venv-rf6/bin/python3   # Python 3.11, RF 6.0.1, Selenium 4.9.1, SeleniumLibrary 6.2.0

ids=(); extra=()
while [ $# -gt 0 ]; do
  if [ "$1" = "--" ]; then shift; extra=("$@"); break; fi
  ids+=("$1"); shift
done
[ ${#ids[@]} -ge 1 ] || { echo "Usage: $0 <CONSIM id> [<CONSIM id>] [-- robot options]"; exit 2; }
[ ${#ids[@]} -le 2 ] || { echo "Max 2 tests per run (never the full suite)."; exit 2; }

# ---- App location (PR builds may install to ~/Applications) ----
APP="${CONSTRUCT_APP:-}"
for c in "$HOME/Applications/Crestron Construct.app/Contents/MacOS/Crestron Construct" \
         "/Applications/Crestron Construct.app/Contents/MacOS/Crestron Construct"; do
  [ -z "$APP" ] && [ -x "$c" ] && APP="$c"
done
[ -x "$APP" ] || { echo "Crestron Construct not found."; exit 2; }
if pgrep -f "Crestron Construct.app/Contents/MacOS/Crestron Construct" >/dev/null; then
  echo "Construct is already running (maybe a Playwright agent session). Close it first."; exit 2
fi
BIN="$(dirname "$APP")/../Resources/bin"
echo "App: $APP ($(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$(dirname "$APP")/../Info.plist"))"
grep -q '"ShowApplicationMenu": *"true"' "$BIN/appsettings.json" || echo "[WARN] ShowApplicationMenu is not true in $BIN/appsettings.json"
grep -q '"IsHeadlessRunEnabled": *true' "$BIN/wwwroot/appsettings.json" || echo "[WARN] IsHeadlessRunEnabled is not true in $BIN/wwwroot/appsettings.json"

# ---- Path override (Data/path.yaml stays identical to the real code) ----
OUT="$ROOT/agents/robot-results/$(IFS=_; echo "${ids[*]}")-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
sed "s#^\( *mac_application_path:\).*#\1 $APP#" Data/path.yaml > "$OUT/path_local.yaml"

# ---- Remove only the agents' own solutions (AGT_*) ----
SOL="$HOME/Documents/Crestron/Solutions"
[ -d "$SOL" ] && find "$SOL" -mindepth 1 -maxdepth 1 -name 'AGT_*' -exec rm -rf {} + && echo "Cleared old AGT_* solutions"

args=(--pythonpath . -V "$OUT/path_local.yaml" --outputdir "$OUT")
[ "${CRASH_FLAG:-on}" = off ] && args+=(--variable "MAC_CCIDE_JS_FLAGS:")
for id in "${ids[@]}"; do args+=(--suite "*CONSIM ${id}"); done
start=$(date +%s)
/usr/bin/caffeinate -i "$PY" -m robot "${args[@]}" ${extra[@]+"${extra[@]}"} Tests 2>&1 | tee "$OUT/console.txt"
rc=${PIPESTATUS[0]}
echo "rc=$rc  time=$(( $(date +%s) - start ))s  results=$OUT"
exit $rc

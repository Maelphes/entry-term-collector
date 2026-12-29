#!/bin/bash
# Runs all test pages in a headless Chromium-based browser and prints PASS/FAIL per page.
# Usage:  tests/run.sh [page ...]          e.g.  tests/run.sh core-test opts
# Browser: set BROWSER=/path/to/chrome-or-edge, otherwise common names are tried.
# Needs python3 (for a local web server) and network access to id.nlm.nih.gov (except core-test and sugg-core).
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PORT="${PORT:-8765}"
PAGES=("$@"); [ ${#PAGES[@]} -eq 0 ] && PAGES=(core-test fixes sugg-core opts treebtn ui-test sugg-ui)

BROWSER="${BROWSER:-}"
if [ -z "$BROWSER" ]; then
  for b in google-chrome chromium chromium-browser microsoft-edge msedge; do
    command -v "$b" >/dev/null 2>&1 && BROWSER="$b" && break
  done
fi
[ -z "$BROWSER" ] && { echo "No browser found. Set BROWSER=/path/to/chrome-or-edge." >&2; exit 2; }

python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$ROOT" >/dev/null 2>&1 &
SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT
sleep 1

status=0
for p in "${PAGES[@]}"; do
  echo "== $p"
  # The pages work with timers and real network calls; a large virtual-time budget avoids timing races.
  out=$(timeout 600 "$BROWSER" --headless=new --disable-gpu --virtual-time-budget=900000 --dump-dom "http://127.0.0.1:$PORT/tests/$p.html" 2>/dev/null \
        | sed -n '/<pre id="out">/,/<\/pre>/p' | sed 's/&gt;/>/g;s/&lt;/</g;s/&quot;/"/g;s/&amp;/\&/g')
  echo "$out" | grep -E "DONE|FAIL|EXC" || { echo "no result (page did not finish)"; status=1; }
  echo "$out" | grep -qE "FAIL|EXC|fails=[1-9]" && status=1
done
[ $status -eq 0 ] && echo "ALL PASSED" || echo "SOME TESTS FAILED"
exit $status

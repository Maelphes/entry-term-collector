# Tests

Browser-based regression tests for the Entry Term Collector. Each page loads `../index.html`, runs its checks and writes the result into a `<pre id="out">` element: `DONE fails=0` followed by one `PASS`/`FAIL` line per check.

| Page | What it checks | Network |
|---|---|---|
| `core-test.html` | Query building, input parsing, tree building, term assembly, list and CSV formatting (including formula neutralisation) | partly |
| `fixes.html` | Regression checks: paging beyond 1,000 rows, English-only labels, `[OBSOLETE]` content excluded | yes |
| `sugg-core.html` | Suggestion logic: ranking, local refinement from the cache, request-saving rules | yes |
| `opts.html` | List options sit in step 3, comma terms are off by default, toggling sends no request | yes |
| `treebtn.html` | Per-tree "Select all / Deselect all" buttons | yes |
| `ui-test.html` | End to end: find a heading, show the tree, retrieve terms, table and export | yes |
| `sugg-ui.html` | Suggestions while typing in the page: minimum length, debounce, caching, switch-off | yes |

## Running

Automatically, with any Chromium-based browser (Chrome, Chromium, Edge) and Python 3:

```
tests/run.sh                 # all pages
tests/run.sh core-test opts  # selected pages
BROWSER="/path/to/msedge" tests/run.sh
```

The script starts a local web server on port 8765 (`PORT=...` to change), runs each page headless and prints the result. It exits with a non-zero status if a check fails.

By hand: from the repository root run `python3 -m http.server 8765`, then open `http://127.0.0.1:8765/tests/core-test.html` (and so on) in a browser. The page shows its result when it is finished.

## Notes

- **Live service.** Most tests query the public MeSH RDF service at `id.nlm.nih.gov` and send a modest number of requests (a full run is a few hundred, well below NLM's limit of 500 per minute, because the app itself paces its requests). Please do not run them in a tight loop.
- **MeSH changes.** `core-test.html` compares the Asthma entry terms and the children of Asthma with the current MeSH content, so it can fail after a MeSH update (NLM publishes changes to the current graph ahead of the yearly release) without any change in the code. If that happens, check the heading on the MeSH Browser and update the expected values. The other pages check properties (counts above a threshold, behaviour of the options) and are much less sensitive.
- **Timing.** The pages mix timers and real network calls. The runner uses a large virtual-time budget; if a test fails once and passes on a rerun, that is a timing race, not a bug. A repeated failure is worth investigating.

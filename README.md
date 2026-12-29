# Entry Term Collector

**Collect the free-text synonyms of a MeSH heading, or of its whole tree, in your browser.**

Enter a MeSH heading (or its Unique ID, e.g. `D001249`). The tool shows every place where the heading sits in the MeSH tree, then lets you choose:

* the **heading only**, or
* the heading and **all narrower headings** below it (the "exploded" tree), optionally leaving out single branches.

It returns the **Entry Terms**, the free-text synonyms that MeSH lists for each heading. They are useful as text words in a systematic-review search. The whole tool is a single HTML file; there is nothing to install and no server involved.

## How to use it

1. Open `index.html` in a modern browser (or the hosted page, once published).
2. Type a heading name or Unique ID and click *Find heading*. You can also paste what you have: a MeSH Browser or `id.nlm.nih.gov` link, a Unique ID with a label (`D001249 Asthma`), an NCBI MeSH number (`68001249`), or the MeSH syntax of a search strategy. The syntax is reduced to the heading name:

   | Source | Examples |
   |---|---|
   | PubMed | `"Asthma"[Mesh]`, `Asthma[MeSH Terms]`, `"Asthma"[Mesh:NoExp]`, `"Asthma/drug therapy"[Mesh]` |
   | Ovid | `exp Asthma/`, `exp *Asthma/`, `Asthma/dt`, `asthma.sh.` |
   | Cochrane | `[mh Asthma]`, `[mh ^"Asthma"/dt]`, `MeSH descriptor: [Asthma] explode all trees` |
   | EBSCO | `MH "Asthma+"`, `(MM "Asthma")` |

   Only one heading at a time: a string with several headings (`... OR ...`) is refused with a message. Subheadings (qualifiers) are dropped, because Entry Terms belong to the heading. Tree numbers (`C08.127.446`) are not looked up.
   If the text is an Entry Term (e.g. "Heart Attack") or only part of a name, you get a short list to pick from. While you type, headings are also suggested (see [Suggestions while typing](#suggestions-while-typing)).
3. Check the tree(s). Choose *exploded tree* or *only the heading*. Untick branches you do not want, or use *Select all* / *Deselect all* above each tree. A heading that also appears in another tree stays selected through that tree.
4. Click *Get Entry Terms*. Everything is retrieved once.
5. Shape the list with the options above the result: heading names, lexical variants, terms with commas (off by default, so the list is comma-free), sorting. They only filter what was already retrieved, so they send no further requests. Then copy the list, or download it as `.txt` or as a `.csv` that shows which heading each term came from. The list can be one term per line, or `"quoted" terms joined with OR`.

## How it works

The page talks directly to the public MeSH RDF service of the NLM (`id.nlm.nih.gov/mesh`), which allows cross-origin requests from the browser.

1. **Find the heading:** `lookup/descriptor` (exact, then Entry Term, then "contains").
2. **Tree numbers and narrower headings:** one SPARQL query returns the ancestors of the heading and every heading whose tree number starts with `<tree number>.`. This is the same definition of "explode" that PubMed uses.
3. **Entry Terms:** SPARQL queries, 100 headings per request, collect the term labels of all concepts of each heading, plus lexical variants.
4. Terms are de-duplicated case-insensitively. All results are cached for the session.

For the tested headings (Asthma, Lung Diseases, Obstructive, Diabetes Mellitus, Type 2, Hepatitis) the exploded result is identical to what the E-utilities route (`esearch` with `[TN]` truncation, then `esummary` `DS_MeshTerms`) returns.

## Suggestions while typing

From 4 characters on, and after you pause for half a second, the tool suggests headings that have a word starting with what you typed ("osteo" suggests Osteoarthritis, Osteoblasts, Mandibular Osteotomy, …). Pick one with the mouse, or with the arrow keys and Enter, to go straight to its tree. Suggestions cover main headings only; Entry Terms are searched when you press *Find heading*. They can be switched off with the checkbox under the input field.

They are designed to need very few requests:

* nothing is sent below 4 characters, for Unique IDs and links, for pasted text, or while the browser tab is hidden
* one request after you pause; typing on cancels the pending or running request
* up to 50 matches per request. If that list is complete, longer single-word input ("arthr" → "arthro") is filtered from memory, and retyped or deleted text reuses earlier answers
* a picked suggestion already carries its Unique ID, so loading it takes only the two tree queries, and *Find heading* on a name already seen skips the exact-name lookup
* one attempt only, no retries: if the service does not answer, no suggestions are shown

The MeSH service matches at the start of a word, ignores case, and needs whole words in the right order for several words. It does not correct typos ("osteoartritis" finds nothing).

## Etiquette

NLM's [Acceptable Use Policy](https://hhs.github.io/meshrdf/acceptable-use-policy) for the SPARQL endpoint allows at most **500 requests per minute per IP address**; above that, service is refused for 30 seconds. The endpoint also returns **at most 1,000 rows per request**.

* Requests are sent one at a time with a pause of 400 ms, so at most 150 per minute, which is 30 % of the limit. Many people behind one shared IP address (a university network) share that limit.
* Answers of 1,000 rows or more are fetched page by page (`limit`/`offset`, with `ORDER BY`), so large branches are not cut off silently.
* On HTTP 429 or 503 the tool waits at least 31 seconds, honours `Retry-After`, and retries with back-off for other temporary errors (5xx, time-outs). Headings whose requests kept failing are reported, not silently dropped (*Retry failed*).
* Entry Terms are fetched for up to 70 headings per request; everything is cached for the session.

## Limitations

* Main headings (descriptors) only. Qualifiers (`Q…`) and Supplementary Concept Records (`C…`) are not supported.
* Entry Terms come from the current MeSH release served by the NLM; the service may lag behind the yearly update, or differ from other NLM services in spelling corrections.
* Withdrawn content (labels starting with `[OBSOLETE]`) is left out, and only English labels are used (some headings carry translated labels).
* Very large branches (thousands of headings) need many requests; the plan line shows the estimate before you start.

## Privacy

The heading you type, and with suggestions switched on the partial text after 4 characters and a pause, is sent only to the NLM MeSH service. Nothing is stored except your light/dark choice. No analytics.

## Security

* The page is one HTML file with no third-party scripts, libraries or fonts.
* A Content Security Policy (a `<meta>` tag at the top of the file) allows the page to connect only to `id.nlm.nih.gov`. Code that got into the page by mistake or attack could therefore not send your input to another server. Inline scripts are allowed because the tool is a single file, so the policy limits where data can go; it does not prevent injected code from running.
* Every value that goes into a SPARQL query (Unique IDs, tree numbers, term IDs) is checked against a strict pattern first; the heading name you type is only sent as an encoded URL parameter. Links are built with URL-encoded values.
* In the CSV download, a cell that starts with `=`, `+`, `-` or `@` gets a leading `'`, so a spreadsheet program shows it as text instead of running it as a formula.
* Protect your GitHub account with two-factor authentication if you host your own copy.

## Tests

Browser-based tests are in [`tests/`](tests/); run them with `tests/run.sh` (see [`tests/README.md`](tests/README.md)). They query the live MeSH service.

## Credits

* Idea and method: Helge Knüttel's shell script [`fetch_mesh_entry_terms`](https://github.com/knh11545/cli4es/blob/main/bin/fetch_mesh_entry_terms). That script uses NCBI Entrez Direct; this tool uses the MeSH RDF service instead and contains no code from the script (the repository has no licence).
* Source of the idea: Knüttel, Helge; Hausner, Elke; Kapp, Claudia (2024) Automating search term identification with MeSH entry terms via API. In: EAHIL 2024 Conference, June 11-14, 2024, Riga, Latvia. doi: [10.5283/epub.74635](https://doi.org/10.5283/epub.74635)
* Theme icons: Lucide (ISC) and Feather (MIT), see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md). The logo is original.

## Disclaimer

Independent tool, not affiliated with or endorsed by the U.S. National Library of Medicine. MeSH is produced by the NLM.

## License

[MIT](LICENSE)

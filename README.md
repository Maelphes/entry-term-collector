# Entry Term Collector

**Collect the free-text synonyms of a MeSH heading, or of its whole tree, in your browser.**

Enter a MeSH heading (or its Unique ID, e.g. `D001249`). The tool shows every place where the heading sits in the MeSH tree, then lets you choose:

* the **heading only**, or
* the heading and **all narrower headings** below it (the "exploded" tree), optionally leaving out single branches.

It returns the **Entry Terms**, the free-text synonyms that MeSH lists for each heading. They are useful as text words in a systematic-review search. The whole tool is a single HTML file; there is nothing to install and no server involved.

## How to use it

1. Open `index.html` in a modern browser (or the hosted page, once published).
2. Type a heading name or Unique ID and click *Find heading*. If the text is an Entry Term (e.g. "Heart Attack") or only part of a name, you get a short list to pick from.
3. Check the tree(s). Choose *exploded tree* or *only the heading*. Untick branches you do not want.
4. Choose options (heading names, lexical variants, terms with commas, sorting) and click *Get Entry Terms*.
5. Copy the list, or download it as `.txt` or as a `.csv` that shows which heading each term came from. The list can be one term per line, or `"quoted" terms joined with OR`.

## How it works

The page talks directly to the public MeSH RDF service of the NLM (`id.nlm.nih.gov/mesh`), which allows cross-origin requests from the browser.

1. **Find the heading:** `lookup/descriptor` (exact, then Entry Term, then "contains").
2. **Tree numbers and narrower headings:** one SPARQL query returns the ancestors of the heading and every heading whose tree number starts with `<tree number>.`. This is the same definition of "explode" that PubMed uses.
3. **Entry Terms:** SPARQL queries, 100 headings per request, collect the term labels of all concepts of each heading, plus lexical variants.
4. Terms are de-duplicated case-insensitively. All results are cached for the session.

For the tested headings (Asthma, Lung Diseases, Obstructive, Diabetes Mellitus, Type 2, Hepatitis) the exploded result is identical to what the E-utilities route (`esearch` with `[TN]` truncation, then `esummary` `DS_MeshTerms`) returns.

## Etiquette

Requests are sent one at a time with a pause, retried with back-off on HTTP 429/5xx or time-outs, and never run in parallel. Headings whose requests fail are reported, not silently dropped (*Retry failed*).

## Limitations

* Main headings (descriptors) only. Qualifiers (`Q…`) and Supplementary Concept Records (`C…`) are not supported.
* Entry Terms come from the current MeSH release served by the NLM; the service may lag behind the yearly update.
* Very large branches (thousands of headings) need many requests; the plan line shows the estimate before you start.

## Privacy

The heading you type is sent only to the NLM MeSH service. Nothing is stored except your light/dark choice. No analytics.

## Security

* The page is one HTML file with no third-party scripts, libraries or fonts.
* A Content Security Policy (a `<meta>` tag at the top of the file) allows the page to connect only to `id.nlm.nih.gov`. Code that got into the page by mistake or attack could therefore not send your input to another server. Inline scripts are allowed because the tool is a single file, so the policy limits where data can go; it does not prevent injected code from running.
* Every value that goes into a SPARQL query (Unique IDs, tree numbers, term IDs) is checked against a strict pattern first; the heading name you type is only sent as an encoded URL parameter. Links are built with URL-encoded values.
* In the CSV download, a cell that starts with `=`, `+`, `-` or `@` gets a leading `'`, so a spreadsheet program shows it as text instead of running it as a formula.
* Protect your GitHub account with two-factor authentication if you host your own copy.

## Credits

* Idea and method: Helge Knüttel's shell script [`fetch_mesh_entry_terms`](https://github.com/knh11545/cli4es/blob/main/bin/fetch_mesh_entry_terms). That script uses NCBI Entrez Direct; this tool uses the MeSH RDF service instead and contains no code from the script (the repository has no licence).
* Source of the idea: Knüttel, Helge; Hausner, Elke; Kapp, Claudia (2024) Automating search term identification with MeSH entry terms via API. In: EAHIL 2024 Conference, June 11-14, 2024, Riga, Latvia. doi: [10.5283/epub.74635](https://doi.org/10.5283/epub.74635)
* Theme icons: Lucide (ISC) and Feather (MIT), see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md). The logo is original.

## Disclaimer

Independent tool, not affiliated with or endorsed by the U.S. National Library of Medicine. MeSH is produced by the NLM.

## License

[MIT](LICENSE)

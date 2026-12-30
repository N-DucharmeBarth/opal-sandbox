# Brief: gate R's own peak memory for the R-only benchmark cases

User decision 2026-12-23, after PR 383 (`notes.md` here; `measure-setup-memory.R`). A small PR for the measuring code only; no change under `R/`.

**Problem.** `peak_rss_bytes` of cases that run R code only (`benchmark_is_r_side()`) has two levels for the same code (`io_yft_setup`: about 160 and 220 MB), depending on when R collects garbage. In the same-runner timing A/B the limit is 10%, so a pull request can fail by chance.

**Change.**
1. Measure a new metric for these cases, `peak_heap_bytes`: the largest R heap during the measured runs (`gc(reset = TRUE)` just before, the "max used" columns of `gc()` right after, cells times their size, so that it is not rounded to 0.1 MB).
2. Timing A/B (`dev/run-benchmark-ab.R`, same runner): for these cases gate `peak_heap_bytes` with the usual tolerance; report `peak_rss_bytes`, not gated. For cases that build tapes or fit, nothing changes: native memory only shows in RSS.
3. Committed baseline (memory job): it has no row of the new metric, and a missing one fails. Report the new metric there without gating it until the next baseline refresh, and say so in the summary. The RSS check against the baseline (+20%) stays.
4. Help text of the summary, `.github/CONTRIBUTING.md` where it describes the memory gates, and the tests of the benchmark helpers.

**Show that it works** (numbers in the PR text):
* `io_yft_setup` and the other R-only cases, `dev` against `dev`, with different amounts of small objects allocated before the run: spread of the heap measure and of RSS.
* `dev` 8e71f5f1 against its merge with e52c3cc4 (PR 383): passes on the new metric.
* **It still catches a real increase**: a throwaway build of opal that holds 60 MB more during `opal_setup()` fails, at every setting tried. Also one that allocates more but frees it at once: say what the gate sees. Do not push that build.
* Time added to the job: none to speak of.

Fork `N-DucharmeBarth/opal`, branch `peak-memory-gate` from `upstream/dev` (8e71f5f1 or later). Never write to upstream, open no PR. Affected tests, then the suite once in parallel parts. PR text in this folder on your sandbox branch (`pr-draft.md`: first line `# <title>`, blank line, body with the headings of the repository's template; no issue to close; "Test and CI code only"; attribution lines). One final message to the parent: head, the numbers above, counts, open points.

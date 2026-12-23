# Fail an R-only benchmark case on memory only when RSS and R heap both rise

## What this changes

Test and CI code only; nothing under `R/`. No issue to close.

The timing A/B gates `peak_rss_bytes` at 10%. For a case that runs R code only, peak RSS takes two levels for the same code (`io_yft_setup`: about 160 and 220 MB on CI), depending on where R's collections fall, so a pull request can fail by chance.

* In the timing A/B, these eight cases now also record `peak_heap_bytes`: the R heap the measured runs reach **above what was in use before them** (the "max used" cells of `gc()` after them, less the cells in use at `gc(reset = TRUE)` just before, times their size; the two kinds of cell have their own maxima, which are added).
* **The A/B fails such a case on memory only when both peak RSS and the peak heap rise more than the tolerance, each by 5 MiB or more.** When only one does, both are reported, not gated, and a warning names it and says by how much. A missing value on either side stops the run. The `performance-accepted` label still waives a failure.
* Cases that build tapes or fit are unchanged (gated on RSS), and so are the memory job and the committed baseline (`bench`'s allocation profiler inflates the heap there).
* Summary text, `.github/CONTRIBUTING.md` and tests.

Why both: each measure alone moves with the timing of collections for unchanged code; an increase held by `opal_setup()` raised both in every build tried; #383's shift raised RSS only (+18.4% on CI; here its R heap is within 0.2% of `dev`'s).

On pull requests only `io_yft_setup` and `opaka_setup` of these cases run in the A/B; all eight run in the full profile.

### Measurements

Local, four cores, R 4.6.2, MiB. `base` is `dev` 8e71f5f1.

**How often unchanged code would exceed the limit.** Two sources, both `dev` against itself:

* *Padding:* 0, 1, 2, 4 or 8 thousand small vectors allocated before the case, which only moves R's collections; the 20 ordered pairs of these five settings, one measured run each (the harness's `benchmark_child()` called directly).
* *Rounds:* the `dev` rounds of the A/B runs (15 to 49 a case), resampled as the script compares them (median of five rounds a side, seven for `io_yft_setup`).

| case | padding pairs over (of 20): heap only / RSS only / both | rounds resampled: heap only / RSS only / both |
| --- | --- | --- |
| `io_yft_data` | 0 / 0 / 0 | 0% / 0% / **16%** |
| `io_yft_config` | 0 / 4 / 0 | 0% / 0% / 0% |
| `io_yft_legacy` | 0 / 6 / 0 | 0% / 0% / 0% |
| `io_yft_setup` | 3 / 3 / 0 | 0% / 0% / 0% |
| `io_yft_build` | 0 / 4 / 0 | 0% / 2% / 0% |
| `opaka_legacy` | 0 / 4 / 0 | 0% / 0% / 0% |
| `opaka_setup` | 0 / 0 / 0 | 0% / 0% / 0% |
| `opaka_build` | 0 / 0 / 0 | 0% / 0% / 0% |

So under padding RSS alone would fail 21 of 160 pairs, the heap alone 3, and the rule none.

* **`io_yft_data` is not protected.** Its two measures jump together: all 15 rounds read either RSS 65 with heap 130, or RSS 117 with heap 200. The 16% is for a third of rounds reading high, as in the 15 pooled; it was 1 of 10 in one run and 4 of 5 in another. It runs only in the full profile; a failure there should be read against `rounds.csv`. The run of `dev` against `dev` at this head shows it: the medians were RSS 117 and heap 200 as base, 66 and 130 as head. It passed; with the sides reversed it would have failed.
* With `R_GC_MEM_GROW=0` as well, `opaka_setup` reads lower in both measures at one setting of five, so 4 of its 20 pairs would fail the rule. CI does not set it.

**Through `dev/run-benchmark-ab.R`** (five rounds, seven for `io_yft_setup`): `dev` against `dev` and `dev` against its merge with e52c3cc4 (#383), eight cases, pass.

**What is caught.** Throwaway builds changed inside `opal_setup()` (not pushed):

| build | case | heap, base → head | RSS, base → head | rule |
| --- | --- | --- | --- | --- |
| holds 20 MiB | `io_yft_setup` | 202 → 244 (+20.9%) | 135 → 182 (+34%) | fails |
| holds 20 MiB | `opaka_setup` | 180 → 198 (**+10.03%**) | 98 → 127 (+30%) | fails, barely |
| holds 40 MiB | `io_yft_setup` | 202 → 253 (+25.3%) | 136 → 187 (+38%) | fails |
| holds 40 MiB | `opaka_setup` | 180 → 199 (**+10.7%**) | 98 → 118 (+20%) | fails, barely |
| holds 60 MiB | `io_yft_setup` | 202 → 316 (+56.8%) | 136 → 297 (+119%) | fails |
| holds 60 MiB | `opaka_setup` | 180 → 229 (+27.5%) | 98 → 148 (+51%) | fails |
| allocates 60 MiB and drops it | `io_yft_setup` | 202 → 252 (+24.8%) | 136 → 224 (+65%) | fails |
| allocates 60 MiB and drops it | `opaka_setup` | 180 → 229 (+27.4%) | 99 → 147 (+49%) | fails |

The 20 and 60 MiB and dropped rows were measured before the rule, which reads the same two measures; `dev` against `dev` and the 40 MiB build were run again at the head of this PR.

**Not caught, or not reliably:**

* The heap does not read the bytes held: an added 20 or 40 MiB shows as about 19 MiB on `opaka_setup`, and clears the limit there by under 1 point. An increase much under 20 MiB would pass.
* Native memory that does not move the R heap no longer fails the A/B for an R-only case; the memory job's RSS against the baseline (+20%) still sees it.
* Memory outside the measured run (building inputs, warm-up) is not covered by the A/B.

**Time added:** one `gc()` per run of an R-only case (about 0.3 s in a 380 MB heap), under 10 s per job.

## Numerical impact

None: no change under `R/`.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run; the whole test suite at the head, in three parallel parts: 114 files, 15544 passed, 0 failed, 29 skipped)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented (A/B results gain a metric; the memory job and the committed baseline are unchanged)
- [x] Roxygen documentation regenerated if signatures changed (none)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HEpZGJ8tePwmxdBqf

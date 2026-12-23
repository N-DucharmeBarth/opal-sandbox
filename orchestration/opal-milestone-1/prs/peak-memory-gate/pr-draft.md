# Gate the R heap, not peak RSS, for the R-only benchmark cases

## What this changes

Test and CI code only; nothing under `R/`. No issue to close.

The timing A/B gates `peak_rss_bytes` at 10%. For a case that runs R code only, peak RSS takes two levels for the same code (`io_yft_setup`: about 160 and 220 MB on CI), depending on where R's last collections fall, so a pull request can fail by chance.

* In the timing A/B only, these eight cases now also record `peak_heap_bytes`: the R heap the measured runs reach **above what was in use before them** (the "max used" cells of `gc()` after them, less the cells in use at `gc(reset = TRUE)` just before, times their size; the two kinds of cell have their own maxima, which are added). A rise below 5 MiB passes.
* The A/B gates it at the usual tolerance. It reports these cases' `peak_rss_bytes` without gating it, with a warning above the tolerance. Cases that build tapes or fit are unchanged.
* The memory job and the committed baseline are unchanged: `bench`'s allocation profiler inflates the heap there.
* Summary text, `.github/CONTRIBUTING.md` and tests.

On pull requests only `io_yft_setup` and `opaka_setup` of these cases run in the A/B; all eight run in the full profile.

### Measurements

Local, four cores, R 4.6.2, MiB. `base` is `dev` 8e71f5f1.

**Padding.** `dev` against itself, with 0, 1, 2, 4 or 8 thousand small vectors (up to about 7 MB) allocated before the case, which only moves R's collections. This table calls the harness's `benchmark_child()` directly with one measured run; all other numbers below come from `dev/run-benchmark-ab.R`, whose values differ (three measured runs for most cases).

| case | R heap above the floor | spread | peak RSS over idle | spread |
| --- | --- | --- | --- | --- |
| `io_yft_data` | 185–187 | 1% | 122–127 | 4% |
| `io_yft_config` | 190–207 | **9%** | 151–172 | 14% |
| `io_yft_legacy` | 189–206 | **9%** | 140–178 | 27% |
| `io_yft_setup` | 191–214 | **12%** | 151–172 | 14% |
| `io_yft_build` | 24 | 0% | 157–190 | 20% |
| `opaka_legacy` | 74 | 0% | 65–79 | 21% |
| `opaka_setup` | 157–159 | 1% | 91–97 | 7% |
| `opaka_build` | 5 | 0% | 96–101 | 5% |

With `R_GC_MEM_GROW=0` as well, `io_yft_setup` reads 172–173 and `opaka_setup` 125–159 (**27%**).

**Across rounds.** Through the A/B script, every case's heap is the same in every round to 0.2 MiB except `io_yft_data`, whose runs read either 130 or 200 (**54%**; its RSS reads 65 or 117). The medians agreed here, but three high rounds on one side only would fail it by chance.

**Proposed limits (not implemented; the PR gates all eight at 10%).** 15% for `io_yft_config`, `io_yft_legacy` and `io_yft_setup`; every build below would still fail `io_yft_setup` at 15%. Report `io_yft_data`'s heap without gating it: no limit covers two levels 54% apart. Keep 10% for the others.

**`dev` against `dev`, and against its merge with e52c3cc4** (#383), eight cases, five rounds (seven for `io_yft_setup`): both pass. Heap ratios are 0.999–1.001.

**What is caught**, next to what the RSS gate (10%, 5 MiB) would catch on the same runs. Throwaway builds changed inside `opal_setup()` (not pushed):

| build | case | heap, base → head | heap gate | RSS, base → head | RSS gate |
| --- | --- | --- | --- | --- | --- |
| holds 20 MiB | `io_yft_setup` | 202 → 244 (+20.9%) | fails | 135 → 182 (+34%) | fails |
| holds 20 MiB | `opaka_setup` | 180 → 198 (**+10.03%**) | fails, barely | 98 → 127 (+30%) | fails |
| holds 40 MiB | `io_yft_setup` | 202 → 253 (+25.3%) | fails | 136 → 187 (+38%) | fails |
| holds 40 MiB | `opaka_setup` | 180 → 199 (**+10.7%**) | fails, barely | 98 → 118 (+20%) | fails |
| holds 60 MiB | `io_yft_setup` | 202 → 316 (+56.8%) | fails | 136 → 297 (+119%) | fails |
| holds 60 MiB | `opaka_setup` | 180 → 229 (+27.5%) | fails | 98 → 148 (+51%) | fails |
| allocates 60 MiB and drops it | `io_yft_setup` | 202 → 252 (+24.8%) | fails | 136 → 224 (+65%) | fails |
| allocates 60 MiB and drops it | `opaka_setup` | 180 → 229 (+27.4%) | fails | 99 → 147 (+49%) | fails |

**Not caught, or not reliably:**

* On these builds RSS failed by a wider margin than the heap. The case for the heap is chance failures: on CI, RSS took two levels about 37% apart on unchanged code. Here the A/B runs did not show that on the two setup cases. Under padding the heap is clearly steadier than RSS on `opaka_setup` (1% against 7%), but hardly on `io_yft_setup` (12% against 14%).
* The heap does not read the bytes held: an added 20 or 40 MiB shows as about 19 MiB on `opaka_setup`, so an increase there much under 20 MiB would pass.
* Memory outside the measured run (building inputs, warm-up) is no longer covered by the A/B.
* Native memory in an R-only case is checked only by the memory job's RSS against the baseline (+20%).

**Time added:** one `gc()` per run of an R-only case (about 0.3 s in a 380 MB heap), under 10 s per job.

## Numerical impact

None: no change under `R/`.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run; the three affected test files: 472 passed, 0 failed, 1 skipped; the whole suite passed on the first commit)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented (A/B results gain a metric; the memory job and the committed baseline are unchanged)
- [x] Roxygen documentation regenerated if signatures changed (none)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HEpZGJ8tePwmxdBqf

# Gate the R heap, not peak RSS, for the R-only benchmark cases

## What this changes

Test and CI code only; nothing under `R/`. No issue to close.

The timing A/B gates `peak_rss_bytes` at 10%. For a case that runs R code only, peak RSS takes two levels for the same code (`io_yft_setup`: about 160 and 220 MB on CI), depending on where R's last collections fall, so a pull request can fail by chance.

* These eight cases now also record `peak_heap_bytes`: the largest R heap during the measured runs (`gc(reset = TRUE)` just before, the "max used" cells of `gc()` right after, times their size).
* The same-runner A/B gates it at the usual tolerance and reports their `peak_rss_bytes` without gating it. Cases that build tapes or fit are unchanged.
* The committed baseline has no such row, so the memory job records it without gating until the next baseline refresh, and the summary says so. From then on it gates at the tolerance. The RSS check against the baseline (+20%) is unchanged.
* Summary text, `.github/CONTRIBUTING.md` and tests.

### Measurements

Local, four cores, R 4.6.2, MiB. `base` is `dev` 8e71f5f1.

**`dev` against itself**, with 0, 1, 2, 4 or 8 thousand small vectors (up to about 7 MB) allocated before the case, which only moves R's collections:

| case | R heap | peak RSS over idle |
| --- | --- | --- |
| `io_yft_data` | 409–414 | 122–128 |
| `io_yft_config` | 418–438 | 151–172 |
| `io_yft_legacy` | 418–438 | 140–174 |
| `io_yft_setup` | 418–438 | 151–172 |
| `io_yft_build` | 257–264 | 152–172 |
| `opaka_legacy` | 300–306 | 66–79 |
| `opaka_setup` | 388–394 | 91–98 |
| `opaka_build` | 237–243 | 95–101 |

The heap spreads by at most 4.8%, RSS by up to 25%.

**`dev` against its merge with e52c3cc4** (#383), `dev/run-benchmark-ab.R` on the eight cases, five rounds (seven for `io_yft_setup`): passes. Every heap ratio is 1.000–1.001, and each revision's heap is the same in every round to 0.1 MiB.

**It still catches an increase.** Throwaway builds with 60 MiB added inside `opal_setup()` (not pushed), through the same script:

| build | case | heap, base → head | result |
| --- | --- | --- | --- |
| holds 60 MiB | `io_yft_setup` | 428 → 543 (+26.7%) | fails |
| holds 60 MiB | `opaka_setup` | 412 → 461 (+12.0%) | fails |
| allocates 60 MiB and drops it | `io_yft_setup` | 428 → 478 (+11.7%) | fails |
| allocates 60 MiB and drops it | `opaka_setup` | 412 → 461 (+12.0%) | fails |

With the allocations before the case varied as above (also with `R_GC_MEM_GROW=0` for `io_yft_setup`):

* **Held:** above the limit at every setting (`io_yft_setup` +16% to +27%, `opaka_setup` +15% to +16%).
* **Dropped:** the gate counts it as heap until R collects it. `opaka_setup` reads the same as held. `io_yft_setup` reads less than held: +11% to +13% at seven settings, and nothing at one (438 against 438), where it passes.

**Time added:** one `gc()` per run of an R-only case (0.3 s in a 380 MB heap), under 10 s per job.

### Limits

* The gate is coarser in absolute terms: 10% of the setup cases' heap is about 41 MiB, against 10–14 MiB of their RSS. A 60 MiB increase clears it by only 2 points on `opaka_setup`.
* Native memory in an R-only case is no longer gated in the A/B, only by the baseline's RSS check.
* After a baseline refresh, `peak_heap_bytes` is compared across runners at 10%. That has not been measured.

## Numerical impact

None: no change under `R/`.

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally (not run; the test suite ran in three parallel parts: 114 files, 15559 passed, 0 failed, 29 skipped)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented (benchmark results gain a metric; the committed baseline is unchanged)
- [x] Roxygen documentation regenerated if signatures changed (none)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2HEpZGJ8tePwmxdBqf

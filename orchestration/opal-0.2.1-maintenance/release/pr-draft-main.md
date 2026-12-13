opal 0.2.1: maintenance release

## What this changes

Bug-fix release on top of 0.2.0 (`main` = v0.2.0 + docs #229-#231). The
scientific model contract stays `opal_model_contract_v6`: **fits saved with
0.2.0 read unchanged.** The branch is `main` plus the seven merged fix PRs
below, cherry-picked from `dev` with `git cherry-pick -m 1 -x`, and the
release commits (`aa35cc0`: version 0.2.1 and NEWS; then review fixes: README to
0.2.1, NEWS details, the article's jitter count, NEWS wording, and `4cdf64b`:
the #221 NEWS entry qualified after Copilot's review). Milestone: "0.2.1 maintenance".

## Included PRs and issues

| PR | Issues | What |
|---|---|---|
| #260 | #232 | Random-effect objects: a fresh runtime's check-time evaluation no longer leaves the inner optimisation at that point's random effects |
| #266 | #222, #224 | Cessation growth: default `log_SD1`/`log_SD2` from the curve at `A1`/`A2`; error when `A2 <= A1` or `L2 <= L1` |
| #269 | #221 | `plot_composition()` / `opal_osa()` show pooled `minbin`/`maxbin` end bins with their pooled boundaries |
| #271 | #267 | Failed start evaluation of a random-effect model is reported and retried once |
| #272 | #226, #265 | `opal_compare()` / `opal_phase_records()` with a numeric `elapsed`; `makeadfun_args` restrictions |
| #275 | #220, #225, #227 | `render-rmarkdown.yaml` renders all documents on an unusable diff base; quickstart-fit generator and `opakapaka-fit-review` article robustness |
| #276 | #261 | Refits and `opal_attach_fit()` on a fitted random-effect object start the inner optimisation at the configured random effects |

Behaviour changes to know about: default `log_SD1`/`log_SD2` for cessation
growth with SD-linear variability (#222); reports, plots and the MCMC start of
an unfitted random-effect object are at the configured random effects (#232);
`plot_composition(scale = "auto")` uses densities when pooled end bins make a
row's bin widths differ (#221);
`makeadfun_args` restrictions (#265), which also apply when an object is read,
saved or updated: an unfitted object saved by 0.2.0 with `intern = TRUE` (or
`integrate`, `profile`, `ADreport` set) no longer reads (recover with
`readRDS()`, drop the entry, rebuild with `opal_obj()`).

## NEWS

```
# opal 0.2.1

- 2026/12/13: Maintenance release (bug fixes) on top of 0.2.0. There is no
  change to the scientific model contract: it stays
  `opal_model_contract_v6`, and fits saved with 0.2.0 read unchanged. The
  fixes below are from the "0.2.1 maintenance" milestone. Two of them change
  numbers or results in the cases described: the default `log_SD1` and
  `log_SD2` for cessation growth with SD-linear variability (#222), and the
  reports, plots and MCMC start of an unfitted random-effect object (#232).

## Bug fixes

- `opal_fit()` no longer fails with "`obj` does not reproduce
  `opt$objective`" on a random-effect model whose start is far from the
  optimum. A fresh runtime's check-time evaluation at the start no longer
  leaves the Laplace inner optimisation starting from that point's random
  effects, so re-evaluating a fit no longer depends on the runtime's
  evaluation history. A non-finite objective with random effects at attach is
  now reported as a likely inner-optimisation failure (#232; see Behaviour
  changes).
- `opal_fit()` on an already-fitted object with random effects (a refit,
  e.g. `opal_fit(x, start = )` or `opal_multistart()` around a fit) and
  `opal_attach_fit()` on one no longer start the Laplace inner optimisations
  from the old fit's random effects, which could make the inner optimisation
  fail far from them and lose the new fit. They start from the configured
  random effects, as a first fit does; without `phases`, a refit gives the
  same result as fitting the unfitted object from the same start. With
  `phases`, the phases before the last still hold the random effects at the
  stored fit's values (#261).
- `opal_build()` (and everything that builds the runtime of an unfitted
  object) now reports a failed start evaluation of a random-effect model as
  such: the error names the random effects and gives the inner optimiser's
  message, or says that taping the random-effect Hessian failed (usually a
  lack of memory, with remedies), instead of only "Initial objective or
  gradient is not finite". A failed start evaluation is retried once, after a
  garbage collection, from the configured random effects; a retry that
  succeeds is reported in a message. Rebuilds of stored fits and refits do
  not run the start check (#267).
- `get_parameters()` with `growth_model = "cessation"` and
  `growth_sd_model = "sd"` now sets the default `log_SD1` and `log_SD2` to the
  SDs implied by `log_CV1` and `log_CV2` at the starting cessation curve's
  lengths at `A1` and `A2`, the reference lengths the model uses. Before,
  they used the unused `log_L1` and `log_L2`. On the bundled parameter sets,
  the default SD at `A2` falls by about 40%, and with `growth_age_offset = 0`
  the default SD at `A1` rises by 10-24%. Because `get_map()` fixes
  `log_SD1` and `log_SD2` by default, fits that use the default SDs change.
  Models that set these parameters themselves, and saved fits, are
  unchanged. An unbuilt object saved without parameters takes the new
  defaults when it is built (#222).
- `get_parameters()` with `growth_model = "cessation"` now stops with an
  informative error when `A2 <= A1` or `L2 <= L1`, instead of returning a
  non-finite `log_rmax` start (#224).
- `plot_composition()` and the `opal_osa()` residual table now show
  composition end bins that pool native tails with `minbin`/`maxbin` with
  their pooled boundaries, out to the ends of the native grid. Before, they
  used the unpooled bin edges, so midpoints, bin extents and densities of
  those bins were wrong. Fits and likelihoods are unchanged (#221).
- `opal_compare()` and `opal_phase_records()` no longer error on a fit whose
  `diagnostics$optimisation$elapsed` is a plain number (hand-built fits
  attached with `opal_attach_fit()`): a number counts as the total elapsed
  time, other shapes read as `NA` (#226).

## Behaviour changes

- For an unfitted random-effect object, reports, diagnostics, plots and the
  MCMC joint-sampling start are now at the configured random effects rather
  than at their inner optimum for the starting values (#232).
- `plot_composition()` with `scale = "auto"` now uses densities when pooled
  end bins make a row's bin widths differ (#221).
- `opal_obj()` and `opal_fit()` reject `intern = TRUE`, `ADreport = TRUE` and
  non-`NULL` `integrate` or `profile` in `makeadfun_args` (also under
  abbreviated names; the defaults stay accepted) with an error saying opal
  does not support them (#265). The check also runs when an object is read,
  saved or updated, so an unfitted object saved with one of these values now
  errors; no fit with them can exist from 0.2.0 (it stopped at fitting).
- The default `log_SD1` and `log_SD2` for cessation growth with SD-linear
  variability change as described under Bug fixes (#222).

## Documentation and CI

- `render-rmarkdown.yaml` renders all eligible documents (`README.Rmd` and
  `vignettes/*.qmd`), and says why in the log, when the comparison base
  cannot be resolved (e.g. after a force-push) or equals the pushed commit;
  before, changed documents were skipped silently (#220).
- `data-raw/generate-opaka-quickstart-fit.R` validates the new quickstart fit
  before replacing the bundled one (#225).
- The `opakapaka-fit-review` article no longer assumes that the multistart
  finds two minima that both pass `opal_check()` (#227). The `phased-estimation`
  article starts its random-effect fit from the fixed-effect estimates (#267).
```

## Verification

- Full test suite (inside `R CMD check`): FAIL 0, WARN 32, SKIP 16, PASS 4950 (R 4.6.2; simulation self-tests skipped, they run in CI).
- `R CMD check --no-manual --ignore-vignettes` on the built tarball: 0 errors, 0 warnings, 2 NOTEs (hidden file `.renvignore`; `head`/`tail` without a visible global function definition), both already on `upstream/main`.
- Articles `phased-estimation` and `opakapaka-fit-review` render; the vignettes are not built in the check. `README.md` is rendered from `README.Rmd` with `rmarkdown::render()`, as the render workflow does (no further diff).
- `git diff upstream/main...release-0.2.1 --stat`: 30 files: the seven PRs' files (26) plus `DESCRIPTION`, `NEWS.md`, `README.Rmd`, `README.md`.
- The 26 PR files are identical to `upstream/dev` (f322e38) except one line: `vignettes/opakapaka-fit-review.qmd` differs in the jitter count (generated from the starts object; release only).
- Dry-run merge of `release-0.2.1` into `upstream/dev`: one conflict, in `vignettes/opakapaka-fit-review.qmd` (the same hunk, edited by #275 on both sides and again here); resolved with main's version (`git checkout --theirs`). `DESCRIPTION`, `NEWS.md`, `README.Rmd` and `README.md` merge cleanly.

## Follow-up steps

1. Merge with a merge commit when CI is green.
2. Tag `v0.2.1` on the merge commit and create the GitHub release from
   `release-notes.md`.
3. Merge `main` into `dev` (fork branch `main-into-dev-0.2.1`, PR into `dev`).

## Numerical impact

- [ ] No change to model output
- [x] Changes model output: the default `log_SD1`/`log_SD2` for cessation growth
  with SD-linear variability (#222) and the configured-random-effects start of
  unfitted random-effect objects (#232) change results in the cases described
  above. No bundled preset, golden reference or stored fit changes; the
  scientific model contract stays v6.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check --no-manual --ignore-vignettes`: 0 errors, 0 warnings, 2 NOTEs already on `main`)
- [x] Regression / golden-output tests unchanged (no bundled preset or reference changes), new tests for each fix
- [x] Backward compatibility considered and documented in NEWS (Behaviour changes)
- [x] Roxygen documentation regenerated (no `man/` change beyond the PRs')

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JCC64RvWvCwhH8Yjq

# #244 verbs: worker notes

Branch `244-verbs` on the fork (N-DucharmeBarth/opal), from upstream `dev`
3efc6f8. Head, verification and open questions: end of this file.

## Files

New (owned by #244):
* `R/opal-verbs.R`: helpers, `timing()`, `recruitment()`, `spawning()`,
  `weights.opal_config()`, `priors()`, `parameter_values()`, `setting()`,
  `initial_state()`, `partition()`, `move()`, `process_error()`.
* `R/opal-verbs-form.R`: `form()` and `.opal_form_defaults()` (the hook for
  #246's data-derived starts).
* `R/opal-verbs-vary.R`: `vary()`, `blocks()`, `seasons()`, `devs()`,
  `mirror()`, `partitions()`, `print.opal_by()`.
* `R/opal-config-summary.R`: `summary.opal_config()` and its print method.
* `tests/testthat/test-opal-verbs.R`.
* Generated: `man/*.Rd` for the above, `NAMESPACE`.

Small edits to shared files (for #242's merge):
* `dev/CONFIG-SPEC.md`: §6.2 (whole section rewritten: rows each verb
  writes, the new verbs `form()`, `parameter_values()`, `setting()`,
  `summary()`, row placement) and §9.3 (whole section: texts as
  implemented, new ids). Nothing in §8.
* `R/config-parameters.R`, `R/config-likelihood.R`: one roxygen paragraph
  each, pointing at the verbs instead of "planned verbs".
* `_pkgdown.yml`: `summary.opal_config` under Configuration and a new
  "Configuration verbs" section.
* `R/opal-config.R`: not edited.

## Decisions (defaults, sent to the orchestrator as the early message)

1. Parameter-values verb: `parameter_values()`. Signatures of `priors()` and
   `parameter_values()` keep the spec's positional order; `quantity` and
   `group` are appended.
2. `form()` selectivity defaults: init 0 in slots 1-6 (double normal 5-6 at
   -9, SS3's -999 convention); estimated logistic 1-2, double normal 1-4,
   double Richards 1, 2, 4, 5. 0.2.0's `get_map()` fixes every `par_sel`
   slot, so these follow the lead's scope comment, not `get_map()`.
3. `form("selectivity_length", form = "fixed")`: no parameter name exists
   in §5.12 for fixed selectivity at length; the verb writes the version
   and a `verb_form_values` message. `selectivity_age` "fixed" writes
   `selectivity_at_age` rows when `n_age` is set.
4. `timing("catch", steps = NULL)` keeps the data's split rows (sets their
   fraction; one split row per pulse, share x pulse share).
5. `vary()` names: blocks `<base>_<first year>`, seasons `<base>_s<k>`,
   partitions `<base>_<group>`; per-step `version_map` rows for blocks and
   seasons; unused versions are removed with their rows.
6. Deviations: one per version and step, no slot dimension;
   `<quantity>_deviation_sd` init 0.2.
7. `spawning()` for a new pool writes its stock-recruit version and map row.
8. `setting()`: read-only `preset`, `dt`, `first_year`, `last_year`,
   `year_start_month`, `min_age`, `n_age`, `length_bin_*`, `weight_bin_*`.
9. Growth forms in `form()`: shared rows kept; 0.2.0's
   `get_parameters()` starts where derivable (richards_b 1; cessation L0 =
   L1, rmax = (L2 - L1)/(A2 - A1), k_cessation 1 per step, t50 the age
   midpoint with `n_age`; SD = CV x L1/L2 except under cessation).
10. Row placement rule (§6.2) so direct edits reproduce verbs exactly.

## Open questions (for the PR text / lead)

* Q1 `selectivity_at_length` (fixed length selectivity) parameter name.
* Q2 `form()` estimate slots vs 0.2.0's `get_map()` (all fixed).
* Q3 Verb names (DESIGN.md §11): `timing()` and `form()` are generic
  words; `partitions()`/`partition()` and the `partitions` table;
  `seasons()` and the `seasons` data table; `setting()` vs the `settings`
  table. Alternatives in the PR text.
* Q4 DESIGN.md §5.7 lists the verbs without `form()`,
  `parameter_values()`, `setting()` and `summary()` (end-of-wave proposal).
* Q5 `move()` keys movement rates by `group` (area moved from) and `index`
  (area moved to); stage 11b may want a `to` column.

## Verification (2026-12-13)

* Fork branch `244-verbs`, head d81c6cf, base upstream `dev` 3efc6f8.
* `tests/testthat/test-opal-verbs.R`: 137 expectations pass.
* `R CMD check --no-manual --ignore-vignettes` (R 4.6.2, this container):
  Status 2 NOTEs, both pre-existing (`.renvignore`; `head`/`tail` without
  `utils` import in the composition-scheme files). Tests FAIL 0, PASS 9133.
* On-CRAN-skipped files rerun with `NOT_CRAN=true` against the checked
  install: golden Opakapaka, fit-start jitter, Hessian, multistart, Newton
  polish, opal object, selectivity helpers: FAIL 0.
* Examples of every new Rd run (also in the check); pkgdown reference index
  covers every exported topic (checked by script; `pkgdown::check_pkgdown()`
  needs the quarto R package, not installed here). No vignette touched.
* roxygen2 8.1.1 (as DESCRIPTION).

## Pre-PR review fixes (review on claude/opal-milestone-1-244-review, bb88b8a)

Commit 2ee7308 on d81c6cf (one commit). Each fix has a test; the new test
file run against d81c6cf fails in every new test except the S4
blocks/partitions coverage test (pure coverage: blocks and partitions were
correct, only untested):

* S1 `timing()` catch: split rows collapsed per (year, month, season, step),
  shares summed, then expanded by the new pulses (two calls = one call;
  key unique).
* S2 `form()`: a shared, active other selectivity component is not
  switched off; the target gets its own version (named after it, else
  `<target>_none`), form "none", in its `version_map` rows, with
  `verb_form_shared` (`.opal_switch_off()`).
* S3 deviation SD estimated only for `effect = "random"` (`devs()` and
  `process_error()`); spec rows aligned.
* S4 full `identical()` tests: `devs()` (fixed with years, random),
  `process_error()`, `blocks()`, `partitions()` (with parameter rows), double
  Richards, growth cessation (t50 with `n_age`) and SD forms,
  `initial_state(deviations = TRUE)`, `timing("index", steps = )`.
  Surviving-mutant table rerun (9 mutants, script in the session
  scratchpad): all 9 killed (partitions step, partitions copy, deviations
  random, SD init, double Richards slots, initial bias adjustment, t50, SD
  reference length, index steps).
* S5 `setting()`: a read-only setting without a row may be set once;
  remedies reworded (`n_age` "written by biology() (from #246)", `min_age`
  "follows dt", weight grid "legacy preset (opal_from_legacy(), from
  #242)").
* N1 `move()` writes the rate into every movement version in use (no stray
  "base"). N2 dispersion rows after the last `composition_dispersion` row.
  N3 `blocks()`/`seasons()`/`partitions()` refuse a target with several or
  shared versions (`verb_value`) and name versions after the target. N4
  `summary()`: `n_estimated` (fixed effects) and `n_random`. N5 sentence in
  `?initial_state`. N6 `spawning()` writes a new pool's timing row
  (fraction 1); help says `recruitment()` is needed. N7 messages and help
  name `biology()` "from #246". N8 `form()` with an unchanged form: message
  `verb_form_reset` (new §9.3 id), documented as the way back to defaults.
* DQ5 sentence in `?weights.opal_config` (theta fixed at 1 as 0.2.0;
  `parameter_values(..., estimate = TRUE)`). DQ6 sentence in `?move`
  (index is the position among the areas; reordering changes meaning).
  DQ2, DQ6 layout: follow-ups, not here. DQ1/DQ7 go to the user with the PR.
* Verification at 2ee7308: `test-opal-verbs.R` all pass (30 tests);
  `R CMD check --no-manual --ignore-vignettes`: Status 2 NOTEs (the same
  pre-existing ones), tests OK.

## Lead decisions applied (2026-12-14)

* `vary()` patterns renamed `by_blocks()`, `by_seasons()`, `by_devs()`,
  `by_mirror()`, `by_partitions()` (code, Rd, examples, tests, CONFIG-SPEC
  §5.6/§6.2/§9.3, pr-draft); no aliases.
* `selectivity_at_length` added (§5.12, registry in R/config-parameters.R,
  engine NA, runs from stage 5); `form(..., "fixed")` on the length component
  writes one row per model length bin; identical()-to-direct-edit test.
* Fork head after this commit: see the commit "Verbs: by_*() patterns and
  selectivity_at_length". R CMD check: same 2 pre-existing NOTEs, tests OK.

## Copilot review of PR #282 (on 87abef3)

Each comment reproduced on 87abef3 before fixing; each fix has a test in
`test-opal-verbs.R` ("Copilot review of PR #282" section) that fails on
87abef3. None rejected.

* 4909420395 (form() on a mirrored version leaves the other fleet with two
  active components): reproduced (ps mirrors ll's age version; form(age,
  ps, logistic) left ll's length component logistic). Fixed: `form()` now
  switches off the other selectivity component for every fleet that uses a
  changed version (the target first, then the fleets sharing it), each
  through `.opal_switch_off()` (own "none" version where that component is
  itself shared). Docs and CONFIG-SPEC §6.2 updated.
* 4909420438 (double normal slots 5-6 start at -9 outside the registry's
  -7 lower bound): reproduced. Fixed: double normal slots 5-6 get bounds
  -10 to 7 (start inside); estimated slots keep -7 to 7. Direct-edit
  expectation, docs and §6.2 updated.
* 4909420456 (form() with the current form keeps form-specific growth
  rows): reproduced (growth_richards_b 2 with a prior survived a richards
  reset). Fixed: growth and growth-variability forms rewrite every
  form-specific row (shared rows kept); the reset message is issued only
  for quantities whose rows are reset (selectivity, catchability, growth,
  growth variability). Docs and §6.2 say which rows reset.
* 4909420484 (input lookup ignores version): reproduced (seasonal
  growth-variability versions with CV1 0.1 and 0.2 both got SD1 from 0.1).
  Fixed: inputs of the same quantity come from the version's own rows;
  growth inputs of a growth-variability version come from the growth
  version of the same name, else the only growth version in use
  (`.opal_matching_version()`); with none, the start is not derived and
  `verb_form_values` names it. The cessation check uses that growth
  version only.
* 4909420526 (partition() name collisions): reproduced (areas north_east,
  north with morphs small, east_small both give north_east_small). Fixed:
  `partition()` stops with `verb_value` naming the colliding name before
  writing anything.

Commit 1027fe3 on 87abef3. Test file passes (all new tests fail on 87abef3);
R CMD check --no-manual --ignore-vignettes: same 2 pre-existing NOTEs,
tests OK (run before a doc-only follow-up in the same commit: one
sentence in ?partition and the CONFIG-SPEC verb_value condition).

## Review of the Copilot fixes (review-copilot-fix.md, sandbox review2 26d2a7b)

Commit cf7ae9d on 1027fe3, pushed ONLY to fork branch
`tmp-244-review2-fixes` (244-verbs stays at 1027fe3 until its review).
New tests fail on 1027fe3 (S1, S2, N1, N2 tests and three changed
expectations: an untouched "none" age version now keeps its origin); the
N3 seasonal pairing test passes there (it covers behaviour already fixed).

* S1 `vary(by_mirror())` on selectivity applies the one-active-component
  rule (both orders tested, with a direct-edit `identical()` for one).
* S2 same-form growth reset: form rows without a derivable default are
  kept (e.g. a user `growth_t50` without `n_age`); the message lists reset
  and kept rows.
* S3 CONFIG-SPEC §9.5 `stage_selectivity_form`: selectivity form "fixed"
  on the length component (`selectivity_at_length` rows), stage 5.
  **For #243:** setup must reject these rows with this stage message (the
  registry row has `engine = NA`; the adapter must not drop it silently).
* N1 `form()` sets a version shared through a mirror once per call (no
  second reset message).
* N2 `verb_form_reset` only when rows are reset (none for
  `von_bertalanffy`/`cv` or vector forms); §9.3 condition and texts aligned.
* N3 the three surviving mutants (same-name branch of
  `.opal_matching_version()`, global cessation check, reset message for
  every quantity) are killed by the new tests (script in the session
  scratchpad, `mutants2.py`).
* N4 pr-draft refreshed (form() bullet with slot bounds, fixed forms and
  reset scope; by_mirror rule; partition() error; setting() once-set rule;
  summary random effects; spec §5.12/§9.5; verification counts).
* N5 comment on `.opal_selectivity_forms` (only the double normal sets
  `lower`).
* DQ1 `?form`: to change one fleet of a mirror, end the mirror first.
* DQ2 one helper `.opal_stage1a_one_component()` holds the rule (form() and
  vary()); `.opal_switch_off()` now leaves versions already "none"
  unchanged.
* Verification: `test-opal-verbs.R` 41 tests, 210 expectations, 0
  failures; R CMD check --no-manual --ignore-vignettes: same 2
  pre-existing NOTEs, tests OK.

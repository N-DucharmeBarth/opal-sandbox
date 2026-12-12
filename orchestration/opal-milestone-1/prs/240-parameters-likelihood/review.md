# #240 parameters and likelihood tables: pre-PR review

Branch `240-parameters-likelihood` (fork) at `fcbedff`, base `upstream/dev`
`64f8e09` (one commit). Reviewer session_01DnfY2GJdyvsnueJbiFGW2v, 2026-12-12.
R 4.6.2 in this container (`shared/setup/install-r-opal.sh`).

**Summary: 0 blocking, 2 should-fix, 7 nits, 5 design questions.**

The diff adds only new files and three lines plus docs in `R/opal-config.R`.
No engine file changed (`R/model.R`, `dynamics.R`, `likelihoods.R`,
`priors.R`, `parameters.R`, `lambdas.R` and the bundled data are untouched),
so the 0.2.0 fit path is unchanged. Both should-fix findings are about tests
that cannot detect wrong units or bounds in the registry.

## Should-fix

### S1. Registry bounds and time scaling are not tested against their source (verified)

`R/config-parameters.R:20-80` (`.opal_parameter_spec`). The representability
test converts engine values to table units and back with the same registry
row. That round trip is self-consistent, so it passes whatever the scale or
bounds are. Only six entries have a test of absolute value (M, growth_k,
initial_f, ref ages 1/2, t50), and only catchability's bounds are compared
with 0.2.0's numbers. Each of these one-line perturbations passes
`test-config-parameters.R` with 0 failures (each run in its own worktree):

| Perturbation | Result |
|---|---|
| `B0` engine upper 22 -> 23 | 0 failures |
| `sigma_r` engine lower log(0.1) -> log(0.2) | 0 failures |
| `initial_f` engine upper log(3) -> log(5) | 0 failures |
| `growth_rmax` scale `rate` -> none | 0 failures |
| `growth_k_cessation` scale `rate` -> `age` | 0 failures |
| `growth_age_offset` scale `age` -> none | 0 failures |
| (controls) M scale removed; t50 scale removed; theta transform none; student par2 unscaled; add_to_comp 1e-10 | 5, 1, 1, 1, 1 failures |

Failure scenario: a later edit to a bound or a scale changes what setup
(#243) and the adapter (#242) give the engine, for example `growth_rmax` per
year being read as per step at dt 0.25 (a fourfold change in the rate), and
no test fails. The notes say 0.2.0's `get_bounds()` values round-trip for
dt 1, 1/2, 1/4, 1/3 and 1/12. That check is not in the test file.

Fix:
1. Add a test that builds an `obj` for one bundled model (`opal_baseline` has
   most blocks) and compares, per engine name, `get_bounds(obj)` with the
   registry's `engine_lower`/`engine_upper`.
2. Add one absolute-value test for every row with `scale != "none"`
   (`growth_rmax`, `growth_k_cessation`, `growth_age_offset` are missing),
   written from spec §5.12's table, not from the registry.

### S2. Lognormal prior on an untransformed parameter, table to engine: untested (verified)

`R/config-parameters.R:147`. Changing `log(par1 * factor)` to
`log(par1) * factor` passes the suite. The only lognormal-on-untransformed
test is the inverse (`.opal_prior_from_engine` on `natural_mortality`, a
data field that never carries a prior). Failure scenario: a lognormal prior
on `growth_t50` at dt 0.25 is moved by a factor of 4 on the log scale, and
nothing catches it. Fix: for each prior type that the code accepts
(normal, student, lognormal, beta), test to_engine and from_engine on one
parameter of each scale (`none`, `age`; plus `rate` where the type
allows), with `expect_identical()` on known values.

## Nits

* **N1. The likelihood representability check is circular and partial.**
  `helper-config-parameters.R:185-215` writes `lambdas$cpue` into the rows,
  and the test compares them with `lambdas$cpue`. Fields that 0.2.0 models
  set are not covered: `lf_minbin`/`lf_maxbin` (io_yft per fleet; spec §8.3
  maps them to `min_size`/`max_size` as bin numbers), `lf_addtocomp`
  (opakapaka 1e-10; the helper writes it but nothing asserts it), `lf_tails`,
  `wf_var_adjust` (opal_baseline). The columns exist, so this is about the
  test's claim, not the schema. The PR text states the coverage accurately.
  The `wf_*` adapter rows are already gap A11 (#242).
* **N2. Priors take a scalar type only.** `.opal_prior_to_engine()` and
  `_from_engine()` fail with "the condition has length > 1" for a vector
  `prior` (verified). Setup will call them for each row group. Say so in the
  comment, or check `length(prior) == 1`.
* **N3. Prior parameters are documented for normal and lognormal only.**
  `?opal_config_parameters` and spec §5.9 do not say that `student` is
  location, scale and 3 df, or that `beta` is mean and precision (0.2.0's
  `dbeta2(mu, phi)`). Users cannot set them without reading `priors.R`.
* **N4. Spec §6.2 `weights()` does not include the new key.** The table is
  keyed by (`component`, `target`, `group`) now, but the verb signature and
  the "for (`component`, `target`)" text have no `group`
  (`dev/CONFIG-SPEC.md:869`).
* **N5. `index_extra_sd` starts on its lower bound.** Its default `init` 0
  is the table lower bound 0 and becomes `-Inf` on the engine scale. A user
  who sets `estimate = TRUE` without changing `init` starts at `-Inf`. This
  is #243's check (setup: non-finite engine start for an estimated
  element); one line in spec §5.9 would make it explicit.
* **N6. `.opal_parameter_rows()` recycles bounds silently.**
  `.opal_parameter_rows()` (`R/config-parameters.R:177`) uses
  `rep_len(lower, n)`, so a `lower` of the wrong length is recycled without
  a message. The function is internal and its callers are correct today.
* **N7. The test asserts map levels only when the lengths match.** The
  `if (length(rebuilt) == length(model$map[[field]]))` branch in the map
  check skips the level assertion for any field whose row count differs
  from the map's length (the recycled catchability case). Assert the
  skipped case explicitly, or drop the condition.

## Design questions (not blocking)

* **DQ1. Index observation terms keyed by catchability version.**
  `index_creep`, `index_extra_sd` and `index_hyperstability` have quantity
  `catchability` and a `version` key. With
  `vary("catchability", "llcpue", by = seasons())` they multiply per version
  too (the io_yft test writes 4 x 3 fixed rows). They describe the index
  series (the observation model), not q. Should they be unversioned with
  `target = index`, as the dispersion rows use `target = fleet`?
* **DQ2. Inert dispersion rows.** `length_comp_theta`/`weight_comp_theta`
  rows are written for every composition fleet but do nothing under the
  default multinomial. Gap A4 planned for `weights(distribution = ...)` to
  add and remove them. This branch makes them always present, so A4 shrinks
  to nothing, but the rows are visible and have no effect (principle 1).
  Pick one rule and update A4 and spec §6.2.
* **DQ3. Bias adjustment default now belongs to #240.** All 1 per step,
  matching the engine default (`dynamics.R:233`). Gap A16 assigns the
  default to #246: update the gap report and the #246 brief.
* **DQ4. `index_creep` unit.** The unit is "per row of the index, in time
  order" (0.2.0), so its meaning changes with the index's row frequency
  (quarterly vs annual). A fishery-term unit would be per year. Spec §5.12
  keeps 0.2.0's unit; consider a stage note.
* **DQ5. Configurations built on `dev` 64f8e09.** They lack
  `likelihood$group` and fail `opal_config(cfg)` validation. #239 is not
  released, so this is acceptable; there is no NEWS line for it.

## Checked and clean

* Tests: `test-config-parameters.R` and `test-opal-config.R` 0 failures.
  The new tests cannot run with the change reverted (the functions do not
  exist). No leaks: no `options()`, environment variables, RNG, files or
  `setwd()`.
* `devtools::document()` leaves no diff. Both new Rd examples run.
  `_pkgdown.yml` lists both topics. `check_pkgdown()` was not run here (the
  `quarto` R package is not in this library); the worker reports it clean.
* Registry against 0.2.0 by reading: engine bounds match `get_bounds()`
  (`R/parameters.R:142-152`) line by line. Prior conversions match
  `evaluate_priors()`: lognormal is `dlnorm(meanlog = par1)`, so the table
  median maps to `log(median * factor)`; student is `dt2(mu, sigma)`,
  location-scale; beta is `dbeta2(mu, phi)`, unscaled only. A lognormal
  prior on a log-transformed parameter becomes a normal prior on the log
  scale with the SD unchanged, which is correct.
* Units per §5.12: every registry row's transform and scale agrees with the
  §5.12 table (rate: `initial_f`, `growth_k`, `growth_rmax`,
  `growth_k_cessation`, M; age: `t50`, `growth_age_offset`, A1, A2).
  Deviations `<quantity>_deviation(_sd)` follow §5.12's last rows.
* Defaults: the `index_extra_sd` default of 0 maps to `-Inf`, as 0.2.0's
  default. Bias adjustment 1 is the engine default. Recruitment deviations
  number one per calendar step (io_yft_obs: 256, 0.2.0's `n_year`). Indices
  and composition fleets are in the same order in `parameters` and
  `likelihood`. A one-step calendar and data with no indices or
  compositions give 2 parameter rows and 4 likelihood rows.
* Spec changes: §5.9 log-parameter bounds 0/Inf matches the code
  (`exp(-Inf)`). §5.10 `group` matches the schema and the docs. The §8.3
  map-level rule is verified: `io_yft_map$par_sel` and opakapaka's `par_sel`
  levels are numeric order, not first-appearance order (first-appearance
  would reorder them); `opal_baseline` is the same both ways.
* `opal_config()` gains one line, so it does not touch #241's lines.
* Gap report claims about this area: A4 (see DQ2), A11 (still open, helper
  ignores `wf_*`, see N1), A14 (the docs say `phases` replaces the column;
  the message is #243's), A16 (see DQ3). U4 (`origin`) and U7 (rename) are
  pending and are not reported.

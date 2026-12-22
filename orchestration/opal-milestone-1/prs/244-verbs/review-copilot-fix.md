# #244 verbs: review of the Copilot fixes (1027fe3) and of PR 282 as it stands

Fork branch `244-verbs` at 1027fe3, base upstream `dev` 3efc6f8 (merge base
checked). Commits since the pre-PR review (`review.md`, at d81c6cf):
2ee7308 (pre-PR review fixes), 87abef3 (lead decisions: `by_*()` patterns,
`selectivity_at_length`), 1027fe3 (five Copilot comments). Records read:
`CLAUDE.md`, `opal-patches/ORCHESTRATION.md` (incl. §3a and the reviewer
prompt), the brief, issue draft 12, the scope comment, `gap-routing.md`,
STATUS #244 lines, worker notes and pr-draft (sandbox
`claude/opal-milestone-1-244-verbs` @ 716c138), CONFIG-SPEC §5.12, §6.2,
§9.3, §9.5 and DESIGN.md §2, 5-8, 11 at 1027fe3.

Environment: R 4.6.2 from `shared/setup/install-r-opal.sh` (one rerun after
a parallel-make race in systemfonts), opal loaded with `pkgload::load_all()`
from worktrees of 1027fe3, 87abef3 and 2ee7308.

**Counts: 0 blocking, 3 should-fix, 5 nits, 2 design questions.**

## A. The five Copilot comments

Each was reproduced on 87abef3 by running the 1027fe3 test file against
87abef3's code: all five new tests fail there (plus the form() direct-edit
test, whose expectation now carries the new bounds); at 1027fe3 the file
passes (36 tests, 191 expectations, 0 failures).

| # | Comment | Fix at 1027fe3 | Verdict |
|---|---|---|---|
| 1 | form() on a mirrored age version leaves the other fleet with both components | `form()` calls `.opal_switch_off()` for the target and every fleet using a changed version | Fixed for `form()`; the same state is still reachable through `by_mirror()` (S1) |
| 2 | double normal slots 5-6 start at -9 below the registry's -7 | slots 5-6 written with lower bound -10 (upper 7) | Fixed. Checked: after a pipeline of every selectivity form, cessation and SD growth, `by_devs()`, Dirichlet weights and initial deviations, every row has `lower <= init <= upper`; `opal_config()` re-validation passes |
| 3 | form() with the current form keeps form-specific rows | growth and growth-variability resets rewrite every form-specific row | Fixed, but the rewrite now drops form-specific rows it cannot derive (S2) |
| 4 | input lookup ignores the version | inputs from the version's own rows; growth inputs from `.opal_matching_version()` | Fixed and correct (verified: seasonal growth and variability versions pair by name; `base_s3` with its own L1 gets its own SD). Two branches untested (N3) |
| 5 | partition() name collisions | `verb_value` before writing anything | Fixed. Siblings checked: duplicate levels across sex/areas/morphs and a level named `"all"` were already refused; partition names are not looked up as group names, so a partition name equal to a group name is harmless |

87abef3, rename: no `blocks(`, `seasons(`, `devs(`, `mirror(` or
`partitions(` left in `R/`, `man/`, `tests/`, `dev/*.md`, `vignettes/`,
`inst/` or `_pkgdown.yml` (only the `by_*` forms); NAMESPACE exports the
`by_*` names; `vary-patterns` in the pkgdown index; §5.6, §5.9, §6.2, §8,
§9.3 updated; roxygen output is in sync (re-running `roxygenise()` changes
nothing). `selectivity_at_length`: registry row (engine NA, data source),
§5.12 row, `form()` code, Rd and an `identical()` test; `opal_config()`
accepts the rows. Missing: the §9.5 stage list (S3).

## Should-fix

### S1. `by_mirror()` still produces a fleet with both selectivity components active (verified)

`R/opal-verbs-vary.R`, `vary()`, the `mirror` branch. This is the same
state Copilot comment 1 reported, reached through the other verb:

```r
cfg <- verb_config()                       # test file's configuration
a <- form(cfg, "selectivity_age", "ll", "logistic")   # ll: length none, age logistic
b <- vary(a, "selectivity_age", "ps", by = by_mirror("ll"))
```

`b`: `ps` has length `ps:logistic` and age `ll:logistic`, no message. The
reverse (`by_mirror()` of the length component while `ps`'s age component
is active) gives the same. `form()` now keeps "one active component per
fleet" for every fleet a change touches; `by_mirror()` does not, so the
order of two calls decides whether the rule holds. Setup (#243) would
reject it (`stage_versions`, "both selectivity components active"), but
only later and far from the cause.

Fix: after a selectivity mirror, apply the same rule: when the mirrored
version is active, `.opal_switch_off(cfg, other, target, "vary")` (the
target's other component goes to `"none"`, with its own version if shared),
or at least a `verb_form_shared`-style message. Spec §6.2 `by_mirror()` row
and a test (both orders).

### S2. A same-form reset now deletes form-specific rows it cannot derive (verified)

`R/opal-verbs-form.R`, `.opal_form_defaults()`, growth branch
(`keep <- old[!(old$parameter %in% unlist(specific)), ]`, then only
derivable rows are added back).

Before 1027fe3 a reset kept those rows (the comment's complaint); now it
removes all of them and re-adds only what it can derive. Without `n_age`
(no `opal_config()` writes it until #246) or without the reference-age
rows, cessation's `growth_t50`/`growth_rmax` cannot be derived, so:

```r
g  <- growth_config(1)                          # test file helper
c1 <- form(g, "growth", form = "cessation")     # message: needs growth_rmax, growth_t50
c1$parameters <- rbind(c1$parameters, .opal_parameter_rows(
  "growth", "growth_t50", 4, 1, version = "base", estimate = TRUE, origin = "user"))
c2 <- form(c1, "growth", form = "cessation")    # the "reset"
```

`c1` has one `growth_t50` row, `c2` none: the row the previous message told
the user to add is gone, and the configuration now lacks a parameter its
form needs. Same for `growth_variability` `"sd"` when no growth version
matches (growth in blocks): both SD rows are removed. A reset to the
defaults of a parameter that has no default is a deletion; the docs say a
reset discards values set with `parameter_values()`/`priors()`, not that it
removes rows.

Fix: on a reset (form unchanged), keep the form-specific rows that cannot
be derived (reset only what has a default), or refuse/name them in the
message ("kept, no default"). Test: the example above keeps `growth_t50`.

### S3. CONFIG-SPEC §9.5 has no stage entry for fixed selectivity at length (verified by reading)

`dev/CONFIG-SPEC.md` §9.5 ("Section 9.5 is the one list" of what setup
rejects, §1). 87abef3 adds `selectivity_at_length` with no 0.2.0 field and
"runs from stage 5" (§5.12 row, registry comment), but §9.5 has no row for
form `"fixed"` on `selectivity_length` (nor for `selectivity_at_length`
rows). `stage_versions` covers only per-step versions, several versions and
two active components. #243 builds its stage checks from §9.5; without a
row the adapter meets a parameter with `engine = NA` and either drops it
silently (a fit with a different selectivity than configured) or fails
without a stage message.

Fix: one §9.5 row, e.g. `stage_selectivity_form` | selectivity form
`"fixed"` on the length component (`selectivity_at_length` rows) | 5 (or
add the condition to `stage_versions`), and mention it in #243's brief.

## Nits

* **N1** `form(cfg, quantity, target = NULL, ...)` with a mirror (verified):
  the loop handles `ll` and changes the shared version, then for `ps` finds
  it "unchanged" and issues `verb_form_reset` ("already has form logistic;
  its parameter rows are reset") for a version set a moment earlier in the
  same call, and resets the rows again (no harm, but a misleading message).
  Skip versions already set in this call.
* **N2** `verb_form_reset` is issued when nothing is reset (verified):
  `form(g, "growth", form = "von_bertalanffy")` and
  `form(g, "growth_variability", form = "cv")` on versions that already
  have them print "its parameter rows are reset", but those forms have no
  form-specific rows (result identical apart from `origin`). The message
  also says "parameter rows" where for growth only the form's own rows
  are meant. §9.3's `verb_form_reset` condition still reads "`form()` with
  the form a version already has" (no quantity restriction). Issue it only
  when form-specific rows exist; align the §9.3 condition and text.
* **N3** Test coverage of the comment 4 fix: three single-line mutants of
  `R/opal-verbs-form.R` survive the test file: dropping the same-name
  branch of `.opal_matching_version()` (every test has one growth version,
  so "the only one in use" gives the same answer); making the cessation
  check global again; issuing `verb_form_reset` for every quantity (the
  `resets` guard). A test with seasonal growth and variability (probe P4
  above: `base_s3` with L1 30 gets SD 3) and one with two growth versions,
  one cessation, would kill the first two; an `expect_no_message()` on a
  vector-form `form()` the third. (A fourth, dropping
  `!length(growth_version)` from `ref`, is equivalent: L1/L2 are NA then.)
* **N4** pr-draft not updated for 1027fe3: the `form()` bullet still says
  the other component is switched off for "the fleet" (now every fleet
  sharing the changed version), double normal slot bounds -10 are not
  mentioned, nor the reset scope (selectivity/catchability all rows,
  growth the form's own rows) or `partition()`'s new error; Verification
  still gives the d81c6cf counts. The open PR's body should match.
* **N5** `.opal_selectivity_forms`: only `double_normal` carries `lower`;
  a short comment that the others take the registry bounds (or `lower =
  NULL` explicitly) would make the asymmetry intentional-looking. Cosmetic.

## Design questions (never blocking)

* **DQ1 (§2 principle "one thing per verb", §7 mirrors).** After comment 1,
  `form(cfg, "selectivity_age", "ps", "logistic")` on a fleet that mirrors
  `ll` changes `ll`'s age curve and switches off `ll`'s length component.
  That follows from "a mirrored target changes every version it uses" and
  is messaged, but a user acting on `ps` may expect `ps` to leave the
  mirror. Worth one sentence in `?form` ("to change one fleet only, end the
  mirror first by giving it its own version") or an option later.
* **DQ2 (§6 invariants, stage 1a/5).** The one-active-component rule now
  lives in `form()` (and, after S1, `vary()`), while setup's
  `stage_versions` also rejects two active components. At stage 5 both the
  verb rule and the setup check must be dropped together; a single helper
  named for the rule (e.g. `.opal_stage1a_one_component()`) would make
  that one edit.

## Earlier review's fixes (review.md) still hold

The S1-S5 tests added in 2ee7308 pass at 1027fe3, and their behaviour
reproduces in probes (split rows collapse before re-expansion; a shared
active other component gives the target its own "none" version; penalised
deviation SD fixed; `setting()` allows an unset read-only setting once and
refuses `preset`/`length_bin_count` once present; `move()` writes every
movement version). N1-N8 changes are in the code and docs as listed in the
notes.

## General review of `upstream/dev...1027fe3` (five areas)

1. **Bugs**: S1, S2 above; P9 bounds check clean; `partition()`, `timing()`
   twice, `move()` after `vary()` and Dirichlet placement rechecked clean.
   `setting(cfg, "length_bin_count", 5L)` on a configuration without a
   length grid is refused by the settings check (the three bin settings
   come together), so no half grid can be written.
2. **Consistency**: S1 (the comment 1 rule applied to `form()` but not its
   sibling `vary(by_mirror())`); N2 (message vs spec); error ids and styles
   of the new checks match §9.3.
3. **Downstream**: nothing outside the new files calls the verbs; the
   registry row `selectivity_at_length` passes the registry tests
   (`test-config-parameters.R`, engine names unique when not NA);
   `test-config-parameters.R`, `test-opal-config.R`, `test-opal-data.R`,
   `test-opal-structure.R` pass at 1027fe3; no engine, fit, saved-object,
   checksum, `opal_globals()` or `timing-ab` harness change; contract v6.
   #243 needs S3's §9.5 row.
4. **Test integrity**: every new 1027fe3 test fails on 87abef3; the one
   changed old expectation (double normal `lower`) is the intended change;
   the `suppressMessages()` added around the S4 growth-variability call
   suppresses nothing (the call issues no message at 1027fe3, checked) and
   the result is still compared with `identical()`, so no assertion is
   weakened (it could be dropped). No `skip_*()`, options,
   env vars, RNG or files. Coverage gaps: N3.
5. **Forward compatibility and design**: DQ1, DQ2; `selectivity_at_length`
   keyed by model length bin fits §7 (converters write table rows); no
   hard-coded single sex/area/season in the 1027fe3 code
   (`.opal_matching_version()` works per version, any number of seasons).

Not rerun: full `R CMD check` (the worker reports the same two pre-existing
NOTEs at 1027fe3; this commit changes only verb code, tests, two Rd and
the spec).

# Milestone 1 cleanup PR (#338 plus the backlog): worker brief (wave 3 orchestrator, 2026-12-18)

This is the first run of the **two-worker tests pilot** (README "Workflow refinements": Two-worker tests). You write the code and your own tests. A separate spec test author writes tests from this brief and your accepted design message, without seeing your code. At the end it reconciles both sets with you.

Base: upstream `dev` 361e3e9 or later (PR 341 / #336 merged).
* Fork branch: `338-milestone-1-cleanup`.
* Sandbox branch: `claude/opal-milestone-1-338-cleanup`.

Open PRs that touch nearby code: #342 (plots, opal_obj configuration record) and #337 step (b) (selectivity units: forms, verbs, setup, legacy). Don't edit selectivity, plots or plot-style code. Expect one rebase.

## Scope
Items are from upstream issue #338 and `../../cleanup-backlog.md` on claude/opal-milestone-1-orchestrator. Read both.

**A. #338: catch message and recovery follow-ups**
1. The non-finite catch message, worded per value. NA, NaN and +Inf: "cannot be evaluated". -Inf: "is treated as no catch for the whole fleet, which changes the model".
2. Duplicate makeadfun_args abbreviations: drop entries by index, then rename. Test both reproductions by running the printed snippet.
3. Recovery advice in opal_from_fit(), and so in opal_save() of a legacy fit: the same check as opal_read().
4. **Decision (project lead):** catch validation runs on every path that evaluates the model with stored data, including opal_profile() and opal_read(rebuild = TRUE).
5. **Decision:** max_relative_catch_error compares the "negative-changes-fleet" cells with 0, as it does for the warning-only cells.
6. A bundled-model test with no invalid catch, beside the -1 one.

**B. Rename the reserved composition distribution** (user decision, 2026-12-17). `"dirichlet_multinomial_saturating"` becomes the linear form, e.g. `"dirichlet_multinomial_linear"` (SS3 CompError 1). Edit R/opal-forms.R, R/config-defaults.R and CONFIG-SPEC (the reservation rows, the stage_distribution row). Document in ?weights and CONFIG-SPEC that `"dirichlet_multinomial"` is the saturating form (SS3 CompError 2), and fix any doc that calls it "linear". It's unreleased, so no deprecation is needed.

**C. Small classed errors and messages**
* opal_obj(): a classed error when length(parameters$log_cpue_q) != data$n_index.
* opal_obj()/opal_update(): supplied bounds whose layout doesn't match object$par give a classed error naming the expected parameters.
* opal_read() recovery hint: use .opal_stored_model() or the alias table, not an inline lowercase list.
* opal_check():
  * the failure line names the free parameters' gradient, as the passed line does;
  * the Hessian-test catch wording (#284 G1);
  * the estimability probe with a PD Hessian (#284 F1).
* summary.opal_obj @return names the at_bounds field.
* opal_read(rebuild = TRUE) builds the runtime only once at opal.runtime_cache_size = 0.
* weights() with a zero-length vector: verify the message no longer shows c(ll = NA). Fix it if it still does.

**D. Docs**
* opal_data() time columns:
  * `year` is the integer calendar year, and within-year timing is `month` or `season` (NA for annual), never a model step or fractional year;
  * opal_config(dt, year_start_month) maps calendar time to steps;
  * state this in ?opal_data, the argument docs and the verb examples, with a short "Time in opal" paragraph.
* README quick start: add `newton_steps = 5L` (as the quickstart vignette does), so the example passes opal_check(). The default itself is unchanged; that is a separate decision.
* The held review nits listed in the backlog: #244 review 3, #242 review 3, #279 N2 and its re-review nits, #242 Copilot re-review nits, #246 review 5 (stale roxygen, the opal_data_weights non-finite guard test, test message noise).

**E. Benchmarks and tooling** (small):
* dev/update-benchmark-baseline.R: a case-subset run keeps the baseline's top-level metadata; note the AMD/Intel mix.
* A test that the benchmark runner sets OPAL_BENCHMARK_LAYER.

**Out of scope** (leave in the backlog):
* the default newton_steps decision;
* initial_bias_adjustment defaults (stage 9);
* render-rmarkdown cost;
* the bet_fit perturbed start and the baseline refresh (end of milestone);
* the coverage-job time breakdown.

## Rules
* Send an early design message first, then wait for my answer. It is shared with the spec test author, so make it precise:
  * every new or changed signature;
  * every new error or message class and its condition;
  * the decisions for A4 and A5 as you will implement them;
  * the bundled models affected;
  * the files you will change.
* Write your own tests as usual. Don't look at the spec test author's branch until reconciliation.
* At the end, the spec test author reconciles both test sets in prs/338-cleanup/test-reconciliation.md. Failing spec tests are findings: you fix the code, not the test.
* R set-up: `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1` from sandbox main.
* Performance: CI gates opal_setup() and opal_obj() time and memory. Measure opaka and io_yft setup and build against dev if you touch those paths.
* Before reporting ready: run the full suite with NOT_CRAN=true and OPAL_SOURCE_ROOT set, and R CMD check with tests. NEWS goes in pr-draft.md only, with the title on line 1 as "# <title>" and a blank line after it.
* A force-push may be refused in your session; if so, tell me, and I'll push it. No `code-review` skill. Report to the orchestrator (session_01DnfY2KFsN352tQp3kpf3R6), and never quote external text.

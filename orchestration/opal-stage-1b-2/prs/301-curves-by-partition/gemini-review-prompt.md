You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one branch, before its pull request opens. Report only: do not change the branch, push, or write on GitHub.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-301p && cd opal-review-301p
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork tmp-301-partition
  git checkout --detach 3f263d40
  git diff 07db2d71...3f263d40     # the change
Use R 4.6.2 (the version opal's CI and the sandbox use).
Read the diff in full and the code around it, plus dev/DESIGN.md sections 5.4, 5.5, 6 and 7 and dev/ENGINE-SPEC.md sections 2 to 7, 10.1 and 13.2. If R is available, run
  Rscript -e 'Sys.setenv(NOT_CRAN = "true"); devtools::test(filter = "engine|spec-298|spec-299|spec-300|length-within-age|setup-catalogue")'
and reproduce any claim you make.

What the branch does (part of issue #301): opal's new engine (R/engine-*.R) keeps every curve (weight, natural mortality, maturity, selectivity) by partition: a sex, area or growth morph, or a combination of them. An event or record names one number of biology and one of selectivity; the tables `biology` and `selectivity` have one row per set of partitions that share the curves. Composition samples name the partitions they cover, and weight samples use the length-weight relationship of each partition. `opal_setup()` still refuses models with sexes, areas or morphs, so the new paths are reached only through `.opal_engine_inputs()` and `.opal_engine()`; tests/testthat/helper-engine-partitions.R shows how.

Intended (report code that does not do this, not the decision itself):
1. No result of a model with one partition changes.
2. A fishery fishes in one area. Selectivity at length is one curve per fishery for all partitions by default; a user can ask for different curves for any grouping of partitions. Selectivity at age may differ by partition.
3. The length class matters before the sum over partitions: with different curves at length, each partition's numbers at length are multiplied by its own curve; a shared curve is applied once after the sum, which is the same and faster.
4. A partition without a row of `selectivity` is not fished by that fleet. The builder never makes such a gap before stage 11b. `biology` must cover every partition.
5. What the engine does not run stops with an internal error that names it (R/engine-checks.R), never in silence. This includes joint samples of females and males: same fleet, type, step and fraction.
6. The bins, their pooling, the size range and the counts of a weight sample belong to the sample; only the map from length differs by partition.

Look for (examples, not a checklist):
- a wrong number when partitions differ in growth, its SD, mortality, maturity, length-weight, or selectivity at length or at age, constant or changing over the steps; work it out by your own route, not from the branch's tests;
- curves or keys that are stored once but shared by partitions, steps or fleets that should not share them;
- one partition's value used for all, or two partitions swapped, in the initial state, survival, removals, index, spawning output or compositions;
- the plain and the batched way of the compositions giving different answers;
- a configuration or table that the engine reads wrongly without an error, or a sound one that it refuses;
- gradients that are wrong or not finite where the objective is fine;
- places where the specification and the code disagree;
- tests that would pass with the code they test reverted or changed, and existing tests that now check less.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions (never blocking). Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.

# New engine: curves, samples and weight bins by partition (part of #301)

## What this changes

The new engine now keeps every curve by partition (sex, area, growth morph). Added later, this would have changed the engine's tables and everything that reads them. `opal_setup()` still refuses models with several partitions, for both engines, so no user can run one yet.

The base is `dev` with pull request 428 (objects of the new engine) in it.

* **Curves.** Growth, natural mortality, weight, spawning potential and selectivity can differ between partitions. An event still names one number of `biology` and one of the new table `selectivity`; the table says which partitions have which versions. Partitions that share curves share the calculation.
* **Selectivity** as you decided on 2026-12-28. A fishery fishes in one area. By default it has one curve at length for all partitions there; different curves at length for any grouping are possible on request, with a message. Selectivity at age may differ between partitions.
* **Samples.** A composition sample is compared with the fish of its sex, over all morphs, or with all fish when it has no sex.
* **Weight samples** use the length-weight relationship of each partition. The bins, their pooling and the size range stay one thing per sample.
* **Selectivity "none"** is 1 at every age, for all partitions or for some beside others with a curve. `opal_setup()` goes on refusing a fleet with neither component.
* **Nothing wrong in silence.** What the engine does not run yet (movement, age data, joint female and male samples, a length-weight relationship that changes over time with weight samples, ...) stops it with an error that names it. So do damaged tables, and a sample of fish that its fleet does not take. What a configuration writes out without effect, such as a retention that keeps every fish, does not stop it.
* **Objects.** `opal_obj()`, `opal_save()` and `opal_read()` of pull request 428 work with the new tables, tested for one and four partitions (the latter with a setup written by hand). A model made with `engine = "event_walk"` and saved before this change can still be read, with a warning. Building it stops with an error that says how to set it up again. Only saved models of the development version are concerned.

### What could go wrong

* **A model that ran stops.** The new checks could refuse something that `opal_setup()` takes. No model of the test suite does, nor any bundled model. The error starts with "internal: the engine does not run" and names the cause; `engine = "0.2.0"`, the default, does not use these checks when it fits.
* **A stage opens setup and forgets an entry.** The checks in `R/engine-checks.R` then stop the model instead of giving a wrong number. A new option that nobody adds to that list would not be noticed.

### To look at in review

* `dev/ENGINE-SPEC.md` R59 to R61 are new, with *(proposed)* where you have not decided. A partition that has no row in the table `selectivity` is not fished by that fleet. Until fleets fish in areas (stage 11b), the function that makes the tables stops if it leaves one out.
* R61 names the partition columns of every public table: `partition`, `sex`, `area` and `morph`. A sum over some partitions has the name of their group, such as "female".
* The message on different curves at length has its text in `dev/CONFIG-SPEC.md` but comes with stage 11a, because setup stops such models before it.
* ENGINE-SPEC 13.2 has new open questions. Two for stage 11b: one removal event per area, so that the harvest-rate cap works by area; and whether the initial age deviations should differ by area.
* Female and male samples of one fleet and time are one joint composition by the specification, which stage 11a adds. Until then they are an error, not two samples, also when their months differ but the engine compares them with the same numbers. For catch-weighted samples that is the catch of the whole step.

### NEWS entry

None: results do not change, and models with several partitions are still refused. The new engine has no NEWS entry of its own yet.

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

On Opakapaka, `io_yft`, `opal_baseline` and `wcpo_bet`, under both presets, and on seven small models, the objective, its gradient and all numbers of the walk are identical to `dev` with pull request 428 to the last bit; for the four bundled models with `engine = "0.2.0"` too. Before that merge, the tapes had the same number of operations, and the times were the same within noise.

## Checklist

- [x] `devtools::check()` passes locally (`R CMD check` without vignettes, tests run apart: no error or warning, 2 notes that this branch does not cause)
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed; some tests of the engine's tables expect the new row numbers and layout)
- [x] Backward compatibility considered, and any breaking change documented (the new engine runs only with `engine = "event_walk"`; its saved models have to be set up again)
- [x] Roxygen documentation regenerated if signatures changed (none changed)

## Tests

Whole suite with `NOT_CRAN=true`: 50,451 checks in 184 files, 0 failures, 38 skipped. The extended tests pass too.

`test-engine-partitions.R` compares models whose partitions differ with a separate calculation that follows the fish of each partition by plain loops, and has cases worked by hand, such as two length-weight relationships whose bins differ. Of 104 mistakes made on purpose, such as the first partition's curve for all, 13 of them in the pieces merged with pull request 428, all are noticed; two were not at first, and the tests were extended for them. Three reviews, each with its own separate calculation of models whose partitions differ, found no wrong number in a model that `opal_setup()` takes; what they asked for is in, apart from one small point on a message, which waits for stage 11.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2KUwgJr7JGMH87kaQa

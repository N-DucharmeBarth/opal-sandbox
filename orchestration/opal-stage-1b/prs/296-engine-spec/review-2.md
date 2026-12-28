# Second review of `dev/ENGINE-SPEC.md` (#296), at aa99814d

"Run" = checked by running R on this checkout; "read" = by reading only.

The first review (`review.md`) was read only after this file was written. None of the findings below is settled there. Two touch it: it lists "projections use b = 1" as agreeing with 0.2.0, which is true and is not the point of S2; and its S3 covers migration with a prior on q, not the prior of new configurations (S3 here).

Counts: 1 blocking, 10 should-fix, 7 nits.

## Blocking

### B1. The penalty of section 5 charges catches that can be taken (R29, pseudocode line 443)

**Problem.** The penalty reads `1 - sum(F)`. `sum(F)` is not a harvest rate at age: it adds fleets that fish different ages, and it exceeds every rate at age when a selectivity peaks below 1. The cap was moved to `hmax` for exactly this reason (R27), but the penalty was left behind. It therefore fails the interface R29 itself fixes ("0 to rounding when the catch can easily be taken"), and it is a prior on stock size that no one chose. R29 leaves the choice to an MCMC test of how well sampling works, which cannot answer it: under R55 this is a question of correctness. 13.2 lists "what it reads" as open, but not that the form shown penalises feasible catches.

**Evidence (run).**

* R27's own example (two fleets, no shared ages, 55% each): cap factor 1, penalty 10.2 objective units.
* `opal_baseline`, a bundled model, at its stored estimates: `max(sum(F))` = 0.958 with `max(hmax)` = 0.419. Lowering only log B0:

| Change in log B0 | max `sum(F)` | max `hmax` | Penalty | Change of the rest of the objective |
|---|---|---|---|---|
| -0.01 | 0.991 | 0.430 | 6e-11 | 1.0 |
| -0.02 | 1.028 | 0.442 | 1.0 | 4.4 |
| -0.05 | 1.180 | 0.487 | 109 | 39 |
| -0.08 | 1.759 | 0.556 | 3,068 | 191 |

No age loses more than 56% of its fish in any of these, so all the catch can be taken. Other parameters are held at their estimates. From -0.05 on, the penalty outweighs all the data together, so it can set the lower side of B0 in a profile or a posterior.

**Suggested text** (R29): "Under the default preset the penalty reads the uncapped `hmax`: `posfun(1 - hmax)`. Under the legacy preset it reads `sum(F)`, as 0.2.0 (invariant 4). #351 settles its scale and the cap's sharpness, not what it reads." Show both forms in the pseudocode, add the row to R49, and add to #351's tests: "penalty 0 to rounding for two fleets that share no ages at 55% each, and on NPO blue shark O2." If the lead prefers to leave it open, 13.2 must state this effect.

## Should-fix

### S1. Fixed initial-age deviations: no rule for their density (R33, R35, section 7)

R33 takes a fixed *recruitment* deviation out of the penalty, because it pulls an estimated `sigma_r` down. The initial-age deviations have the same density and the same `sigma_r`, and nothing says what happens to fixed or tied ones; R35 covers only their b. `initial_state(deviations = TRUE)` writes them all fixed (read: `R/opal-verbs.R`), so the case is the verb's default. Run: 50 estimated deviations of SD 0.6 plus 40 fixed at 0 in the density give `sigma_r` = 0.45.

**Text:** "Initial-age deviations follow R33 in the same way: under the default preset a fixed one has no density term and tied ones count once; under the legacy preset all are counted, as in 0.2.0 *(proposed, #361)*."

### S2. b = 1 in projections is wrong unless the future deviations have SD `sigma_r` (R46)

`exp(r - 0.5 sigma_r^2)` has mean 1 only if r has variance `sigma_r^2`. R46 fixes b = 1 for whatever deviations are given. With future deviations of 0 (a deterministic projection), recruits are 16.5% below the stock-recruit curve at `sigma_r` = 0.6 (run), against R35's own rule that a deviation fixed at 0 has b = 0. `project_rec_devs()` fits a time-series model to the estimated deviations, which in a penalised fit are shrunken: at SD 0.45 mean recruitment is 7.6% low, at 0.3 12.6% low (run, from the formula).

**Text:** "b = 1 for future deviations drawn with SD `sigma_r`, 0 for a future deviation given as a fixed value. 0.2.0 uses 1 for all; the legacy preset keeps that." Add to 13.2: "Which b goes with deviations from `project_rec_devs()`, whose SD is that of the estimates and not `sigma_r`? (#310)". #310's "equal to the reference" then needs the exception.

### S3. The prior on q under `"uncentred"` is not specified (R38)

R38 gives the start and the bounds. The default preset also writes a prior, centred on the start with SD 1.5 (CONFIG-SPEC 5.9). On the centred q that prior says nothing about stock size. Centred on R38's start it does: q0 is the index level over the unfished vulnerable quantity at the *starting* B0 (20 times the largest catch), so it pulls B0 towards that start, once per catchability version (four times on IO yellowfin). An implementer of #302 has to guess whether this is meant.

Run, with an uncentred copy of the index likelihood and that prior: B0 moves +0.13% on Opakapaka and +0.27% on IO yellowfin; without the prior the two units give the same fit. The effect is small where the data inform B0; it grows where they do not.

**Text:** state the prior in R38 and add to 13.2: "Should a default-preset prior on the uncentred q, which is also a prior on B0, be kept, widened or dropped?"

### S4. "Numbers stay positive" fails at very large demand (R26, pseudocode lines 446-450)

`cap = 1 - excess / hmax` is a difference of two nearly equal numbers when `hmax` is large. Run: `hmax * cap` is 0.99931 up to about 1e11, 1.0003 at 1e13 and 0 at 1e16 and above. With catch of 1e7 or more in model units and an exhausted stock, 43 to 84 of 200 random states gave negative numbers. In a walk with 5e7 of catch a year from a small stock, the numbers went negative at the tenth infeasible removal. It needs model units with large catch values (kg and single fish, not the default tonnes and thousands), so it is rare, but the rule promises it cannot happen and MCMC without bounds (#365) relies on it.

**Text:** compute the capped rate directly, which is the same function: `hcap = 1 - eps * logspace_add((1 - hmax) / eps, log(2))`, `cap = hcap / hmax`. Run: no negative numbers in the same states. It rounds differently at small rates: the factor differs from 1 by 3e-11 at `hmax` = 1e-6 and 1e-15 at 1e-3 (run), so equality tests on the catch of nearly empty events need an absolute tolerance, and R49's "changes only points where" then means "to rounding". Alternatively keep the present form and state the limit (`hmax` below about 1e11). Add the case to #351's tests.

### S5. Multinomial samples with fractional n cannot be simulated properly (R52, section 6, 13.2)

13.2 says that residuals and simulation need integers for the Dirichlet-multinomial only. The multinomial takes "counts, unrounded", and its simulation draws a whole number of fish: a sample with n = 5.25 is simulated with 5, and one with n = 0.35 with none (run, `RTMB::dmultinom`). In `opal_baseline` 66% of the length samples have n below 0.5 (run), so two thirds of its simulated length data would be empty, and R52 asks for a test on every bundled model.

**Text:** add to 13.2, for #363: "How is a multinomial sample with a fractional n simulated and given residuals? RTMB rounds the counts, so samples with n below 0.5 come out empty."

### S6. Simulated data get the constant twice (R54, R52)

Data simulated from p already contain the constant, because p does. #363 returns them as `opal_data`, and a refit goes through setup, which adds it again. Run, expected data, 40 bins, SD 4.00: the refit gives 4.09 at a = 1e-3 and 4.81 at a = 1e-2; no effect at the default 1e-8. A self-test would report this as bias of the model.

**Text** (R54): "Simulation for a refit draws from the prediction before the constant (`y / sum(y)`), because setup adds it to the new data." Then #363's test ("simulated data equal the tape's values") needs the same qualification.

### S7. A deviation held in an early phase: is it "fixed"? (R9, R33)

R9 recomputes the deviation map and b "whenever the map ... changes, phases included". R33 drops the column and the density of a fixed deviation. Taken together, a deviation with `phase = 2` would lose its column in phase 1, so `rdev_est` changes length between phases, and its density term and b come and go. Whether that is intended decides how #361 and #301 are written.

**Text** (R33): "Fixed means `estimate = FALSE`. A deviation held only by its phase keeps its column, density term and b."  And in R9, limit the phase clause to what changes with the estimation mode.

### S8. `get_f()`: which H, and how ages are grouped (R44, section 5)

(a) In section 5, `H` is the demand before the cap; R44 applies `-log(1 - H)` to "its total harvest rate at age". With the uncapped H this is NaN where the cap binds. Say "the capped rate, `H * cap`". (b) "Age classes are grouped into ages in years for annual tables" gives no rule for a rate: averaging F over the four age classes of a year, weighting by numbers, and following a cohort give different values. (c) For `quantity = "harvest_rate"` the table says "annual equivalent", but no annual form is defined.

**Text:** (a) as above; (b) name the weighting (for example, the unweighted mean over the age classes of a year of age, *proposed, #311*); (c) "the harvest rate has no annual form: `by year` returns `"fishing_mortality"` only".

### S9. What an implementer of #299 and #298 has to guess (section 3)

* **`events$ref` for spawning.** It is "row of the kind's table", but section 3 lists no spawning table; the example's 4 at step 3 is the number of the spawning record.
* **Selectivity of the initial state.** `initial_f` needs a selectivity version. 0.2.0 takes step 1's (`sel_fya[, 1, ]`, read). 4.3 does not say so, and per-step versions run in stage 1b.
* **Accumulators that nothing adds to.** A legacy sample in a step without catch has a `"catch_weighted"` accumulator with no event, but `open` and `close` are described as events and are not marked as allowing NA. The accumulator must exist and be 0.
* **Which fleets are catch-weighted under legacy.** 0.2.0 asks whether the fleet has catch in any step of the *data* (`sum(catch_obs_ysf[, , f])`, read), including steps before `first_catch_step`, which have no removal rows.

**Text:** one sentence for each in 3.1, 3.4, 4.3 and R18.

### S10. Superseded CONFIG-SPEC sentences missing from the precedence table (section 1)

Since "this document wins" is limited to sentences that a reader can find, these belong in it (read):

| CONFIG-SPEC | Sentence | Now |
|---|---|---|
| 5.12 | `recruitment_deviation` is `rdev_y` in the engine | R33: `rdev_est` |
| 8.2 | `n_season > 1` and `sel_fa_external` are not imported | R42 |
| 8.2, 9.6 | two samples of one fleet and type in one step are an error (`legacy_sample_collision`) | section 1 lifts the one-sample limit; say whether this message stays |
| 10, item 9 | the double normal joiners are routed to the stage 1b engine | stage 5 (R49) |

Also say whether CONFIG-SPEC 5.10's rule that `distribution`, `n_cap`, `add_to_comp` and `tails` take one value per component (`setup_likelihood`) goes with #300. The records allow a value per sample, and "all other stage messages are unchanged" does not cover it.

## Nits

* **N1, R26.** The capped rate is limited to 1 - 0.000693, so it can exceed "1 - 0.0007" (run). Write "at most 1 - 0.00069 (1 - eps log 2)".
* **N2, R54.** 3.87 here, 3.88 in DESIGN section 9 for the same test. The simulation gives 3.86 to 3.89. Use one number.
* **N3, R23.** "An annual rate applied once per year (`initial_f` x `dt` per step)" contradicts itself for a quarterly model. Write "applied once per step as `initial_f` x `dt`".
* **N4, R36.** "Legacy fits with random effects change through b": MCMC of a legacy model changes too (R35). The same in R49's table.
* **N5, R53.** Catch not taken should be `catch * (1 - cap)`. Compared with the predicted catch, the `1e-6` in the denominator of F alone passes the threshold when the vulnerable quantity is below 1.
* **N6, PR text.** "It also gives a rule that the issues left open" (R14), but 13.1 and R14 place it under the decision of #239, and R14 is not marked proposed. Make the two agree.
* **N7, 3.1 and 3.2 examples.** The text says one composition, of a survey; the removals table gives longline an accumulator, so longline has a sample as well.

## What I checked

**Run**

* The pseudocode of 4.2 and 5 in plain R, against `opal_model()` on Opakapaka, `io_yft` and `opal_baseline`, at the start values and with the recruitment deviations perturbed: spawning biomass, unfished trajectory and final numbers identical (0 difference), cap included.
* The cap: exactly 1 up to `hmax` = 0.965; limit; behaviour from 0.5 to 1e17; gradient against central differences (agrees away from ties; at an exact tie with the cap binding, automatic differentiation returns the slope of one side, about -1,440 for one fleet's ages and +1,443 for the other's, where the central difference is 1). R29's figures: 0.015% and 0.17% at sharpness 50 without the 2, twice that with it; factor 1 - 1.4e-10 at `hmax` = 0.6. R27's 9%.
* R31: the Dirichlet-multinomial with and without zero cells differs by 0.
* R32 and R54: the constant on both sides is unbiased (4.00 at a = 1e-3 and 1e-2, expected data).
* R41: without a prior on q the centred and uncentred units give the same objective and B0 on Opakapaka and `io_yft`.
* R32 in a 300-step walk with catch that cannot be taken: objective and gradient finite.

**Read only:** R14's example, R16, R18 and R33-R37 against the 0.2.0 code; the DM and Dirichlet forms; section 1 against CONFIG-SPEC 9.5; section 13.1 against DESIGN section 9 (`origin/design-wave-3`), where the marks of decided and proposed agree except for N6.

**Not checked:** the tape percentages of R28 (needs the prototype patch); the rounding figures of 13.2, whose logged output I only read; a two-season model; Laplace and MCMC runs; R39, R43, R45, R48; the sections of CONFIG-SPEC on verbs and messages beyond those cited.

**Could the two issues be written from the text?** #299: yes, with the code of `get_initial_numbers()` and `posfun()` at hand, after B1, S4 and S9. #300: yes for the densities, constants and records; S5, S6 and the question at the end of S10 are the gaps.

# Fix check (727620c4)

Read: `git diff aa99814d`, 1 file. "Run" as above. **Verdict: the fixes are sound; no blocking finding.** Two wording gaps (F1, F2) should be closed before implementation starts.

Counts: 17 of the 18 earlier findings fixed, 1 not (N2). New: 0 blocking, 2 should-fix, 4 nits.

## Earlier findings

| Finding | Result | Where |
|---|---|---|
| B1 penalty reads `sum(F)` | fixed, as a proposal | R29, pseudocode, R49, #351 row, 13.2 |
| S1 initial-age deviations | fixed | section 7, R49, #361 row |
| S2 b in projections | fixed; `project_rec_devs()` open in 13.2 | R46, R49, #310 row |
| S3 prior on the uncentred q | fixed; open in 13.2 | R38 |
| S4 cap at very large demand | fixed (run) | pseudocode, R26, #351 row |
| S5 fractional multinomial n | fixed; open in 13.2 | 13.2 |
| S6 constant added twice | fixed as a rule; see F2 for how | R54, #363 row |
| S7 deviations held by phase | fixed | R9, R33, #361 row |
| S8 `get_f()` | fixed, all three parts | R44 |
| S9 four guesses | fixed, all four | 3.1, 3.4, R18, R23 |
| S10 precedence | fixed | section 1 |
| N1, N3, N4, N5, N7 | fixed | R26, R23, R36, R53, 3.1 |
| N2 3.87 against 3.88 | **not** | R54 has 3.87, DESIGN section 9 (`design-wave-3`) still 3.88; the change can be in either |
| N6 PR text on R14 | fixed | `pr-draft.md` |

## The points asked about

* **Cap (run).** `(hcap + 1e-12) / (hmax + 1e-12)` is 1 at `hmax` = 0 with a finite gradient, equals the exact form to 4e-16 from 0.965 to 0.999, and gives a capped rate of 0.999307 from 1.01 to 1e300. None of 500 random states had a negative number, at each of five catch levels from 1e3 to 1e12. The slope of the capped rate is 1 at small rates and falls to 0. The gradient agrees with central differences 0.01% away from a tie; at an exact tie with the cap binding it is the slope of one side, as before and as R27 says. At tiny rates only rounding is left: see F3.
* **R54, legacy sample whose prediction is all 0.** Correct. `y / sum(y)` is 0 / 0 there. With the constant the prediction is uniform (run: 1/39 in the samples looked at; 69 samples in `io_yft_data`), and adding the constant to data drawn from a uniform distribution leaves its expectation uniform, so a refit is not biased.
* **R9 and R33.** Consistent: the column, density and b of a held deviation stay, and other constants are still rebuilt by phase. While deviations are held at 0 and `sigma_r` is free, their density pulls `sigma_r` down in that phase, as in 0.2.0; the last phase is not affected.
* **R48 on `sel_versions`.** The test by contract is right and answers the question. How the rebuild uses the names is not: F1.
* **13.2 on `survival_deviation`.** Correct and consistent with CONFIG-SPEC 5.2 (a new column raises `config_format`), 5.12 and DESIGN 5.6. Labelled as proposed.
* **R34 on `years`.** Correct: #347's code takes model years and rejects both arguments unless the map is `"per_step"`. Marked proposed. One gap: F4.
* **B1 as a proposal.** R29 (the mark covers the rest of the rule), R49, 13.1, 13.2 ("project lead, before #299") and `pr-draft.md` agree. The #351 row in section 12 states the zero penalty as a requirement with no mark: F5.

## New findings

### Should-fix

**F1. R48: using `sel_versions` in the rebuild can change the objective (run).** With `by_mirror()`, two fleets have the same name in `sel_versions`. In stage 1a the adapter still writes the prior once per fleet: in a two-fleet test the mirror has 6 selectivity rows and 2 estimated values, and moving both by 2 raises the prior term by 2.0, where one count per value gives 1.0. If the rebuild merges the fleets into the one named version, the prior is counted once, and the fit no longer reproduces its stored objective. R16 avoids exactly this for `share`.

It is also wider than R48: a *configuration* with `by_mirror()` has one version row, so the new engine counts its prior once unless told otherwise. That changes results from stage 1a, and neither R49 nor the first question of 13.2, which speaks of shared elements, says so.

Suggested, R48: "... which `opal_from_legacy()` uses for names only: fleets with one name keep a version each, joined by `share` (R16), so the prior is counted as in the stored fit." Suggested, 13.2, first row: add "The same holds for a version used by several fleets (`by_mirror()`): stage 1a counts its prior once per fleet, the new engine would count its one row once." Add the R49 row once decided.

**F2. R54 and the #363 row: a tape cannot draw "before the constant" as R7 stands (read; RTMB's behaviour run earlier).** `simulate()` on a tape draws from the density's own probabilities, which include the constant, and R7 gives simulation and residuals the same `"full"` build with the same objective as `"estimation"`. The #363 test compares simulated data with "the tape's values ... both drawn before the constant", which that tape does not produce. #309's "simulation equals the reference" has the same conflict, since 0.2.1 draws after the constant.

Suggested, R54: "The builder leaves the constant out of the predictions when it builds for simulation; this build is not used for its objective." In R7, name that exception. In #309's row: "simulation apart from the constant (R54)".

### Nits

* **F3, R53 and R26 (run).** The factor differs from 1 by rounding of about 1e-16 / `hmax`: 3e-8 at `hmax` = 1e-9, 1.1e-5 at 1e-12. Below about 1e-10 this passes R53's threshold, so a tiny catch could be reported as not taken. Let R53 look only at events where `hmax` exceeds 0.9.
* **F4, R34.** Under `"per_year"`, say whether `recruitment_bias_adjustment` rows are also indexed by model year. CONFIG-SPEC 5.9 says step, and #347 treats the two parameters alike.
* **F5, section 12, #351 row.** Add "(proposed, R29)" after "a penalty of 0 to rounding in both under the default preset".
* **F6, section 9.2.** The list of R49's changes without a setting was extended by the penalty but not by the two other new rows: initial-age deviations, and b of a fixed future deviation.

## Not checked

Any fit, Laplace or MCMC run; the tape cost of the new form of the cap (known); the full walk with the new cap, for which I read the figures in `notes.md` only.

---

# Check of c9df59b6

Read: `git diff 7697b614 c9df59b6 -- dev/ENGINE-SPEC.md`, the rules it touches, CONFIG-SPEC 5, 5.4, 5.13, 8.4, 8.5, and `gemini-design-findings.md`. Run on a scratch checkout of c9df59b6; "(run)" marks what was executed.

**Verdict: no blocking finding; #299 and #300 can start on this text. Six should-fix, all in rules of later issues (R12: #298; R48: #309; R35 and 13.2: #361), and two nits.** F1 to F6 of the previous check are correctly written into 7697b614.

## Should-fix

**G1. R48, Names: "The values and their order stay" is wrong (run).** The order of the 0.2.0 parameter list and of the map levels is held only by `cfg$legacy` (CONFIG-SPEC 8.4, `layout` and `levels`), which goes in #309. Without the record, setup writes the parameters in its own order. Stored vector put into the rebuilt model:

| Model (record dropped) | Order in 0.2.0 | Order rebuilt | Objective off, by position | by `name[index]` |
|---|---|---|---|---|
| `opal_baseline` | ..., `par_sel`, `rdev_y` | ..., `rdev_y`, `par_sel` | 2162 | 5e-13 |
| Opakapaka quickstart | ..., `par_sel`, `rdev_y`, `init_rdev_a` | ..., `rdev_y`, `init_rdev_a`, `par_sel` | 3120 | 0 |
| `io_yft` | same | same | -4e-12 | -4e-12 |
| `opal_baseline`, levels of the `par_sel` map reversed | as the first row | as the first row | 2152 | 5e+17 |

The evaluation at the stored estimates would show the mistake for a fit, but nothing evaluates the stored draws, bounds or covariances. The last row shows that names are not enough when the map's levels are not in increasing order. Suggested: "Stored vectors (estimates, bounds, draws, covariances) are matched to the new parameters element by element, through the source's parameter list and map, never by position." The same applies to R50's comparison "at the same point" (R19).

**G2. R48, Names: the list of places is too short (run: searched the stored files in `inst/extdata`).** Besides estimates, bounds and draws, `rdev_y` is a name or a value in: `parameters`, `map`, `random`, `phases`; `build$active_names`; `fit$last_par_best`; the optimisation record (`start`, each pass, `gradient`); and in the MCMC record the sample `dimnames`, `mle$est`, `mle$se`, `mle$cor`, `monitor$variable` and `par_names`. `validate_opal_fit()` and the MCMC reader compare several of these with the active names, so a partial renaming is refused. Suggested: "wherever the object names the element".

**G3. R48, "Values only `cfg$legacy` held": one is missing (run).** A per-index parameter that 0.2.0 recycled from one value (`log_cpue_tau`, `log_cpue_omega`, `cpue_creep`, `log_cpue_q`) is kept at length 1 only through the record. Without it the table has one row per index joined by `share`, and its prior counts once per index. `opal_baseline` with one estimated `log_cpue_tau` for its four indices and a normal prior: the objective rises by 3.56, all of it the prior. No bundled model has this. Either add it to the list with its message, or have `opal_from_legacy()` put the prior on one of the rows. R19 stays right on number and scale (294, 310 and 127 estimated values before and after).

**G4. R12 ignores a direct edit without saying so (run), and makes `origin` a switch.** CONFIG-SPEC section 5 allows tables to be edited directly, and 5.3 and 5.4 call `origin` informational. `cfg$timing$fraction[1] <- 0.5` leaves the origin at `"default"`. Today `opal_setup()` stops with `opal_stage_catch_timing`; under R12 the 0.5 "is not used" and the model runs at 0. This applies from stage 1b. Suggested: setup derives the times only when the row still holds what `opal_config()` writes (fraction 0, no `fraction_end`); any other value counts as edited. Then add the `origin` sentences of 5.3 and 5.4 to the precedence row, which now names only the timing.
Also state the legacy rows: `opal_config(preset = "legacy")` writes `"preset"`, not `"default"`, so R12 does not cover them. With `"continuous"`, which CONFIG-SPEC allows with the message `config_legacy_method`, such a row has no `fraction_end` and would be the user's "error naming the fleet", for a row the user never touched. Split rows are right: origin `"data"`, and `"data"` under the legacy preset too.

**G5. R48, Calendar: two of the steps cannot be implemented as written (run and read).**
* "the bundled model it names": no stored object names a bundled model. The data list has no name, and the bundled fits have free text ("Opakapaka", "Simulated tutorial") or no metadata. Say how it is recognised, for example by comparing the catch and dimensions with the bundled data lists, or drop the step.
* The record also holds `year_start_month`, and `opal_from_legacy()` takes it in `calendar`. Taking only `first_year` and `dt` moves the labels of a model whose year does not start in January.
* The last resort `first_year = 1` ignores `data$first_yr`, which 0.2.0 uses for its year labels (plots, residuals, projections). It is 1 in the four bundled lists, but an annual user model with `first_yr = 1980` would lose its years. Suggested: `list(first_year = data$first_yr, dt = 1)`, or 1 when absent.

**G6. The question on b of a deviation fixed at a value other than 0, and in a profile, is not listed as open (read).** R35 still says "A deviation fixed at another value also has b = 0", marked only as proposed for #361, and R46 gives b = 0 to any future deviation given as a fixed value. 13.2 has no row for it. Whoever implements #361 would take R35 as the answer. Add a row to 13.2 ("project lead, before #361") and point to it from R35 and R46. The question on unrounded Dirichlet-multinomial data is properly open: 13.2 has it, and nothing in R32, R48 or R54 settles it.

## Nits that could mislead

* **G7, R46.** "Tied" can be read to include `"per_year"`, where all steps of a year share a column. Say "fixed, or tied by a `share` label". Say also that the annual value then applies to every step of the future year, and that a fixed deviation inside the window keeps its place with its value: "one value per column of M" would drop it and close the gap in the series.
* **G8, R35.** Say where the draws carry b: a vector stored in the MCMC record. For 0.2.x draws it is filled from `bias_adj_y` and `init_bias_adj_a` of the stored data, because the builder's own rule for MCMC would give 1.

## Checked and right

* **R32, the guard (run in RTMB).** Default and legacy forms, a = 0 and 0.001, multinomial and Dirichlet-multinomial: p sums to 1; value, gradient and Hessian are finite for an ordinary y, for y with empty cells (truncated tails), for y x 1e-20, 1e-29 and 1e-160, and for y = 0. Ordinary predictions are unchanged (difference 0); the difference is 1.5e-14 when y is scaled by 1e-20 and visible (1e-5) only at 1e-29. y = 0 gives the uniform expectation, for legacy with a above 0 exactly 0.2.0's. Pooled tails need nothing more: pooling is in `rebin`, before the guard. One property to know: with a = 0 an entirely empty prediction has a flat, moderate term (288 in the test), lower than a poor non-empty one (1498). The gradient there is 0, so the fit gets no pull back.
* **R7, R9, R25, R52, R54.** The three purposes are consistent, and the #309 row keeps the constant through `"full"`. No text still speaks of two purposes.
* **4.2.** Adding at settlement equals setting in stage 1b, because ageing leaves class 1 at 0.
* **Section 5.** `u` is used throughout; no `F[r]` or `sum(F)` is left.
* **R41, R45** and the precedence rows for 5.2, 5.9, 5.12a, `min_age` and 8.4: right against CONFIG-SPEC.
* **R44.** With spawning at the step boundary, the record at the end of step s has the time of step s + 1, so the first record of a year is the value at its start, the step-0 record serves year 1, and the last record stands alone in the year after the last, as 0.2.0's n_year + 1 values. For spawning inside the step (stage 7) the step-0 record would still be the first of year 1, though it is no spawning event.
* **R46 against `project_rec_devs()`.** The object path does use every year, fixed ones included, and returns a constant for a constant history. Starting after the last deviation used and dropping the left-out years gives the right alignment with `last_yr + 1`.
* **R48, the rest (run).** -63,500 is (700² - 999²) / 8. In `io_yft_data`, 52 length samples have n = 4.5 to rounding (4.4999999999999991); 16 are stored as 4 and 36 as 5, in line with the 15 of CONFIG-SPEC 8.5.

## Not checked

Any fit, Laplace or MCMC run; the evaluation of 0.2.x draws in a new engine, which does not exist yet; `wcpo_bet` in G1.

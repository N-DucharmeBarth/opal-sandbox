# Audit of the older jobs and reviews (independent reader, 2026-12-23)

**Result.** I found 10 lost items. One can bias a fit in today's opal, but only for a non-default setting (item 1). No issue draft that I could match to an issue or a posting log was left unposted.

I read opal at `upstream/dev` b2fa93c0. I ran no tests and changed nothing. My copies of the branches are in `/tmp/claude-0/s/758324008892/scratchpad/lost`.

Path shorthand: `M1` = `/home/user/opal-sandbox/orchestration/opal-milestone-1`, `022` = `/home/user/opal-sandbox/orchestration/opal-0.2.2-maintenance`. "Design gap list" = the scenario gaps in `M1/prs/design-wave-3/gemini-review.md`. `gemini-triage.md:26` there accepts them ("Accept as a list | OPEN-ITEMS"). Some reached ENGINE-SPEC and OPEN-ITEMS. Items 2, 3 and 4 did not: `git log -S movement` on OPEN-ITEMS.md is empty.

## 1. LOST, most important first

| # | Source | What it is | Evidence it is not done or covered | Why it matters | Size | Home |
|---|---|---|---|---|---|---|
| 1 | `origin/claude/opal-0.2.1-maintenance-orchestrator`: `orchestration/opal-0.2.1-maintenance/prs/221-pooled-composition-bins/review.md:62-77` | **Can give wrong results today (opt-in only).** With `tails = "truncate"` plus `min_size`/`max_size`, observed fish outside the range are pooled into the end bins, while the predicted fish there are dropped and the rest rescaled. The review called this "a stage 1a decision"; I found no decision. | Behaviour confirmed by reading `R/composition-schemes.R` (`.opal_composition_registry()`), `R/prep-lf.R:86`, `R/prep-wf.R:49-63` and CONFIG-SPEC:998 ("observations are pooled either way"). ENGINE-SPEC:699 covers only the all-zero case. | **Results.** The end bins compare unlike quantities, so selectivity can be biased. The default `"accumulate"` is not affected. I found no bundled or case-study model that uses `"truncate"`. The size of the bias is not measured. | S | New small issue, decided with #300: drop the observed tails too, or remove the option. Until then, one warning sentence in the help |
| 2 | Design gap list, line 374 | When fish settle part-way through a step, nothing says how old they are at later events: is age counted from the step start or from settlement? | No text in DESIGN, CONFIG-SPEC 4.4-4.5 or ENGINE-SPEC R43. #360 (draft text) shifts all ages equally and does not cover it. DESIGN section 11 asks only about the order of spawning and settlement. | **Results, later.** Length, weight and selectivity of the youngest fish in an annual blue shark model with pupping during the year. Not reachable today (setup allows only fraction 1). | S to decide, M to build | DESIGN section 11, stage 7, before the April blue shark work |
| 3 | Same list, line 369 | `opal_data_weights()` refuses any fit with random effects, and no stage plans to lift that. | `R/opal-data-weights.R:74-79` ("not supported yet"); CONFIG-SPEC:1045 and 2509. ENGINE-SPEC's #301 row asks only that it needs no `cfg`. | **Usability.** The default Dirichlet-multinomial weights itself, and this is the check of that weighting. It is missing for random-recruitment fits. | M | #301 or #312 (comment), or a new issue |
| 4 | Same list, lines 378-379 | Movement: (a) how annual rates between areas become proportions that sum to 1 or less; (b) where movement falls in the event order when it is not at the step end. | `move()` accepts any fraction and starts rates at 0.1. CONFIG-SPEC 4.4 orders movement only at f = 1. CONFIG-SPEC:1130 says "annual rate" and nothing more. | **Results, later.** Setup rejects areas until stage 11b. With three or more areas, plain rates could move out more fish than exist. | S to decide | DESIGN section 11, stage 11b |
| 5 | `022/release/review-1.md:346` | No rule for when a changed fit check makes stored checks out of date. #288 changed what "passes" means, but `.opal_validation_version` stayed v3. | `R/opal-validation.R:2` is still v3. `opal_grid(resume = TRUE)` keys checkpoints on it (`R/opal-sensitivity.R:164`). NEWS 0.2.2 and 0.2.3 tell users to re-run by hand. Stored analyses carry `version = 1L`, which `opal_derived()` never reads. DESIGN is silent. | **Stale pass/fail status, not estimates.** An old grid can mix fits judged by two rules. | S | New small issue, or #312 with contract v7 |
| 6 | `022/release/review-1.md:52` ("a follow-up for `dev`") | The default table of `opal_compare()` and the table of `opal_multistart()` show the raw gradient, with no "converged at bounds" status or bound-aware gradient. | `R/opal-compare.R:15-39` and `R/opal-multistart.R:393` have neither. `max_gradient_kkt` appears only under `what = "diagnostics"`. `opal_profile()` was fixed. | **Usability.** A good fit at a bound shows, for example, gradient 1.4 beside `check_passed = TRUE`. | S | Add to #348 if still open, else #312 |
| 7 | `opal-0.2.1-maintenance/handoff-milestone-1.md`, DESIGN note 3; same 0.2.1 branch, `prs/267-start-check-robust/review.md` D2 | No benchmark covers a random-effect fit, in time or in peak memory. | The case list in `tests/testthat/helper-benchmark.R` has only opaka, io_yft and bet, and never sets `random`. The drafts of #306 and #340 ask for timing on benchmark models and a smoke test, not a gated case. | **Crashes.** Memory is the known limit: io-yft needed over 12.8 GB without Hessian compression. The engine swap could regress unseen. | S-M | #306, or #340 Part A |
| 8 | `/home/user/opal-sandbox/orchestration/opal-0.2.4-maintenance/prs/*`-style PR text on the 1b branch: `origin/claude/opal-stage-1b-orchestrator`, `orchestration/opal-stage-1b/prs/297-form-registry/pr-draft.md:47-53` | Three points "for later issues" exist only in a PR text: which options a form requires; default priors of forms with a variable number of values (splines); starting values of new growth or catchability forms. | Not in OPEN-ITEMS, DESIGN section 11 or ENGINE-SPEC 13.2. STATUS there says only "for ENGINE-SPEC or later issues". | **Usability.** Splines would arrive without default priors, and a form could lack an option unnoticed. This is how the forgotten item was lost. | XS | Comments on #305 (two) and #299 (one) before #297 merges |
| 9 | `origin/main:orchestration/opal-engine-study/engine-study-plan.md`, section 2.3, item 18 | MULTIFAN-CL-style recruitment (penalised polynomials), "to be filed", for replicating MULTIFAN-CL assessments. | "Polynomial" occurs in no design document. #361 mentions only smooth bases (item 17), which I count as covered. | **Usability.** Affects albacore and WCPO bigeye replication. The study found it fits in seconds but follows recruitment less well. | M (study: about 1 week) | One row in DESIGN 8.2 with the MULTIFAN-CL converter, or drop explicitly |
| 10 | Same 0.2.1 branch, `prs/267-start-check-robust/review.md` D1 | Reading back a random-effect fit hides the real cause of a failure. | `R/opal-object.R:505` still says "Rebuilt objective differs from the saved fitted objective" even when the inner optimisation failed. The attach path was improved by #350; this one was not. | **Usability.** The user suspects a corrupt file. Read from code, not reproduced. | S | #301 |

## 2. Doubtful

| Item | Source | Why doubtful |
|---|---|---|
| `opal_check()` fails any MCMC draw outside the fit's bounds (`R/opal-validation.R:349`), which conflicts with sampling without bounds | Design gap list, line 367 | #365 plans to report such draws but does not name this check. Add a line to #365 |
| No default prior for steepness, sigma_R, initial F, extra index SD and others when estimated | Same list, line 366; `R/config-defaults.R:32-52` | #365 will stop and name them. Defaults are not planned. Add to #365 |
| A second spawning pool leaves the default pool "stock" in place and gets no B0 or steepness rows | Same list, line 377; `spawning()` in `R/opal-verbs.R` | Only matters at stages 7 and 11. DESIGN section 11 touches it |
| `opal_mcmc()` does not warn about composition samples without catch | `origin/claude/opal-0.2.4-orchestrator`, `orchestration/opal-0.2.4-maintenance/prs/359-bias-adjustment/notes.md:34` | `opal_setup()` and `opal_fit()` do warn. Only sampling an unfitted 0.2.0-style list misses it |
| `weights()` keeps theta when switching between the two Dirichlet forms, where it means something else (start value only) | `M1/prs/246-data-driven-defaults/review-5.md:120` | In cleanup-backlog, so with the other agent. No message found in the code |
| Faulty-BLAS message has no condition class, and there is no exported machine check | `022/prs/284-blas-check-wider/review.md:118` | Small. Could join the open `opal_condition` item |
| No parallel option for `opal_multistart()` | `/home/user/opal-sandbox/opal-patches/multistart-jitter/issue-draft-multistart-jitter.md:82` | Deliberately out of scope then; "could be added later" was never recorded. New low-priority issue or drop |
| NEWS fragments, one file per issue | devlog 2026-12-07 and 2026-12-08 | Undecided. NEWS text now lives in PR texts. Suggest drop |
| Case studies: swpo-alb O2-split and O3 may have lower minima (best from 1 of 25 starts) | devlog 2026-12-09, sandbox-17 | Sandbox only. Check under #320 or #306 |

Checked and suggested for dropping:
- Runtime cache limit by size: DESIGN section 9 records the option.
- Parallel Hessian columns: the study says measure first.
- An unseeded `sample()` in the opal-documentation working paper: not opal.

## 3. Counts and limits

Counts are approximate; I did not keep a formal tally.

| Class | Count |
|---|---|
| DONE | about 70 |
| COVERED | about 50 |
| TRACKED | about 20 |
| DROPPED by a decision | about 20 |
| LOST | 10 |
| Doubtful | 9 |

Often assumed lost, but done:
- the release 0.2.0 follow-ups (#220-#227) and the wider BLAS check
- overlapping annual and monthly catch (`data_time_overlap`)
- `phase` ignored when a phases table exists
- versions without data
- vectors at length when ages and bins are equal in number (`stage_vector_basis`; the 0.2.0 route warns)
- the length check of the selectivity converters

**Issue drafts.** The stage 1a and 1b batches, drafts 21-39, engine drafts 1-7 and the round-2 comments match an issue number or a posting log in STATUS.md. The scope comment for #213 has no posting record that I looked for; #213 is closed. The random-effect attach draft in the doc-5 job has no posting record either, but #232 fixed that fault.

**Not read fully:**
- **Upstream issue bodies:** the GitHub API is refused in this session. "Covered" by an issue rests on our draft and comment texts, so check #299, #301, #305, #306, #312, #340 and #365 before posting.
- **Reviews, notes and triage files:** I read their design-question, follow-up, open and not-done sections plus keyword hits, not every line. An item worded otherwise could be missed. The long Gemini reviews were read mostly this way.
- **Engine study:** the plan's sections 1-3.1 in full, the rest by search. Phase 3 result files not read.
- **Other branches:** of the many per-PR review branches I searched only the orchestrator ones, the two 0.2.1 release reviews and the stage 1b, 0.2.4 and engine-study branches.
- **M1/STATUS.md:** searched, not read through.

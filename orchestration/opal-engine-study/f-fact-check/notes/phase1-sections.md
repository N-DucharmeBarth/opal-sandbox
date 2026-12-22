# Fact check: engine-study-final.md, phase 1 scope

Document: `origin/claude/opal-engine-study-final:orchestration/opal-engine-study/engine-study-final.md`.
Scope: §1 items 1, 2, 7; "What changed" rows (bugs, MCMC out-of-bounds, ramp vs NUTS, Schur SEs, harvest cap); §2.1; §2.2; §2.3 (minus the b = 0 paragraph); §2.4 Levers rows (compression, zero-cell, scaled driver, Schur SEs, harvest cap); §4.1; §4.3 rows opakapaka and io-yft; §4.4.
Read: RUN results.md; V results.md; A results.md; B results.md and `output/06-timing-lib-*.csv`; Z results.md; R review.md and `output/s07.log`, `s08.log`, `s09b.log`; W results.md, P4 results.md, factual-notes.md, issue drafts 1b and 7 (for the rows that cite them).

## Candidate corrections

1. **§1 item 2, "B0 and MSY are within 1-2% across the ramped penalised fit, the Laplace fit and NUTS".**
   Source: A `a-bias-adjustment/results.md`, Task 3 table: Laplace (sigma_R 0.456 estimated) MSY 91258; NUTS RE mean 89105; MT penalised at 0.456 90245. 91258 / 89105 = +2.4%. RUN results.md gives the same MSY values. B0 holds: the largest B0 gap is MT against Laplace at 0.6, -1.2% (R `review.md`, verdict 2).
   Proposed: "B0 is within about 1% and MSY within 2.5% across ..." (or "B0 and MSY within 0.5-2.4%").
   Severity: wrong number. Minor; the conclusion stands.

2. **§1 item 7, "io-yft: 4 chains x 1500 iterations in 87 min, max R-hat 1.042, 0.95% divergences, with a dense metric from the fitted Hessian and no optimiser bounds."**
   Source: V `engine-validation/results.md` Task 3: "Model: the run's fixed-sigma model with `par_sel[14, ]` and `par_sel[15, ]` fixed at their estimates (304 parameters) ... adapt_delta = 0.9". With all selectivity estimated, the RUN dense run had R-hat 1.476 and 5.2% divergences.
   Proposed: "... in 87 min (sigma_R fixed at 0.6, the selectivity of fisheries 14 and 15 fixed, adapt_delta 0.9): max R-hat 1.042, 0.95% divergences ...".
   Severity: missing condition. Without it, the headline overstates viability: the full model's first run did not converge in two selectivities.

3. **§1 item 1, "The failure was two engine bugs, not the Laplace approximation (m; V, B, R)".**
   Source: R `review.md`, claim 5: "'Not the optimiser' is shown for theta*; for the actual 3.8 h end point it is likely, not demonstrated." V Task 2 adds that the 3.8 h run was "about 90 iterations of this path and was still far from the optimum", and that a point halfway between the default start and theta* evaluates finite from a cold start (13140.00).
   Proposed: "The failure, reproduced at the Laplace optimum (the 3.8 h run's end point was not saved), comes from two engine bugs, not the Laplace approximation: ...". §2.1 already carries the qualification, but the summary does not.
   Severity: missing condition.

4. **§2.4 Levers, Schur row, "about 2 min instead of about 50", under the heading "Levers (m)".**
   Source: R `review.md`, claim 8: "'About 50 min' for sdreport is plausible ..., but it is an estimate, not a measurement." RUN: "about 50 min ... estimated". §2.1 labels it correctly ("sdreport took about 50 min (e; RUN)").
   Proposed: "about 2 min (m) instead of about 50 (e)".
   Severity: missing label.

5. **§2.4 Levers, compression row, "io-yft random-effect build 1.4 GB instead of at least 12.8 GB, same objective".**
   Source: RUN results.md, Bottlenecks b: the identity check ran with "only the last 40 deviations random, the other 216 fixed ... so that both settings can be built". At 256 deviations the uncompressed build never completed. R claim 7 says the same ("from the io-yft run's `05d` identity check (40 deviations ...)").
   Proposed: "... 1.4 GB instead of at least 12.8 GB; identical objective, gradient and Hessian in a 40-deviation check".
   Severity: missing condition.

6. **§2.4 Levers, compression row, "WCPO 2.77 GB instead of over 13 GB (does not fit without it)".**
   Source: W `w-wcpo-levers/results.md`, Caveats: "at the 13 GiB address-space cap the build's objective call returns NaN ... after 9.2 GB resident; the uncapped run is killed by the kernel at the 15 GB container limit. The cap is on address space ... so the true uncompressed peak lies between 9.2 and 15+ GB."
   Proposed: "WCPO 2.77 GB instead of failing at a 13 GB address-space cap and being killed at the 15 GB container limit (does not fit without it)".
   Severity: wording. The resident peak above 13 GB was not measured; the conclusion is unchanged.

7. **§2.3 third bullet, "The split of the penalised-to-Laplace B0 gap (8.1%)".**
   Source: R `review.md`, claim 2: the gap runs from "pen(0.6, b=1) -> Laplace" with sigma_R estimated (0.456): "8.10% of pen". It is 8.8% of the Laplace B0 (A, Summary). The first bullet of the same section uses "the Laplace fit at sigma_R 0.6" (+6.7%), so readers can mix up the two benchmarks.
   Proposed: "The split of the gap between the penalised fit (sigma_R 0.6, b = 1) and the Laplace fit with sigma_R estimated (0.456) (8.1% of the penalised B0) into ...".
   Severity: missing condition.

8. **§2.1 Laplace drivers, definition of (a): "(a) `nlminb` on the Laplace objective; (d) warm start from the penalised fit, `nlminb(scale = 1/SE)` ...".**
   Source: V Task 1: "The io-yft (a) row is the run's own fit (`02b-re-warm.rds`: same warm start and bounds)". R claim 7: "Start: both from the penalised fixed effects with the penalised deviations as inner start ... Fair." As written, the reader can take the warm start to be part of what (d) adds. §1 item 1 has the same ambiguity ("from a warm start with a scaled optimiser, against 133 iterations unscaled").
   Proposed: "(a) `nlminb` on the Laplace objective, unscaled, from the same warm start; (d) the same start, `nlminb(scale = 1/SE)` ...".
   Severity: wording. It affects what the 133 -> 13 comparison is attributed to.

9. **§2.1 drivers table, NPO swordfish row: "(d) 154" and "no gain; flat objective, sigma_R at its lower bound".**
   Source: V Task 1 (d) table and R `s07.log`: "npo-swo d iter 154 gr 155 ... 49 s objective 2455.859584" against (a) 2455.988651. R: "On NPO swordfish (d) ends lower than (a) (2455.860 against 2455.989): no gain in iterations but a better end point." V names the cause as "7 have no curvature at the optimum and 4-5 sit at bounds". It does not name sigma_R. Its being at 0.1 comes from A's and R's own Laplace fits of this model (A Task 2; R `s03`).
   Proposed: "154, 49 s | no gain in iterations (ends 0.13 lower); flat objective, 4-5 parameters at bounds (sigma_R at its 0.1 bound in A's and R's fits)".
   Severity: wording / missing number.

10. **§2.1 drivers table, WCPO row (and §2.4 scaled-driver row "none on ... WCPO").**
    Source: W results.md: the WCPO runs are on b69f483b with the zero-cell skip on, on an idle machine. The other rows are V's, on 361e3e9 without the skip, at load 2-6. The (a) value is W's default driver, a planned 12-iteration run ("default driver, 12 outer iterations"), not V's (a), which V dropped for WCPO.
    Proposed: add "(W; b69f483b, zero-cell skip on)" to the WCPO row.
    Severity: missing condition. The numbers themselves (12, 2917 s; 36, 7330 s) are correct.

11. **§2.1 Data fits, "OSA residuals were checked only for equality with and without the zero-cell skip, on two composition rows in the random-effect branch (Z, R)".**
    Source: Z `z-zero-cell-osa-sim/results.md` §3: "only two composition rows (78 cells ...) were run through the tape methods ...; no random-effect fit was run ..., so `opal_osa`'s latent branch was exercised only through its building block `oneStepPredict(opal_rtmb(x, fresh = TRUE))`, not end to end". The model was the fixed-effect bundled C2. Full-data `opal_osa()` residuals (24963) were also compared, but in closed form, which "tests nothing" (R claim 11).
    Proposed: "... on two composition rows through `oneStepPredict` (the method of opal's random-effect branch) on a fixed-effect model, and in closed form on all rows (which does not evaluate the likelihood) (Z, R)".
    Severity: wording.

12. **§2.4 Levers, harvest-cap row, "tape +49% opakapaka, +28% io-yft, +9.6% WCPO".**
    Source: B `06-timing-lib-*.csv`: io_yft_c2 911,044 -> 1,165,222 and io_yft_age_sf 899,982 -> 1,154,144. Both are the bundled io-yft models, not the study's DM io-yft model (RUN/V tape 1.02 M).
    Proposed: "+28% io-yft (bundled C2 and age-based fits)".
    Severity: missing condition. Minor.

13. **§4.3 io-yft row label "adapt_delta 0.8".**
    Source: RUN results.md: "`adapt_delta` and `max_treedepth` at SparseNUTS's defaults (max_treedepth 10)". V: "SparseNUTS default adapt_delta". No source states the value 0.8. §4.1 itself writes "default adapt_delta".
    Proposed: "io-yft, default adapt_delta", or cite where 0.8 is checked.
    Severity: missing label (unverified value).

14. **§1 item 7 / §4.2, "WCPO: no draws in 2 h".**
    Source: P4 `p4-wcpo-mcmc/results.md`: "stopped by me at the cap with both chains at warm-up iteration 150/400 after ~106 min" (the cap was 2 h). factual-notes.md says "Stopped at the 2 h cap".
    Proposed: "no draws within a 2 h cap (stopped at about 106 min at warm-up iteration 150 of 400)".
    Severity: wording. Within the rounding a reader would accept, so optional.

15. **§2.1 "Neither fix changes any of 25 stored fits (objective difference exactly 0; B)."**
    Source: B results.md: the 25-fit comparison (`05-effect-comparison.csv`) evaluates the joint objective, which exercises the cap (bug 1, #351) but not the attach path. For the attach fix B states "successful attaches are bit-identical" by construction and as checked by the #261 test, not on 25 fits.
    Proposed: "The cap fix changes none of 25 stored fits (objective difference exactly 0); the attach retry leaves every successful attach bit-identical (B)."
    Severity: wording.

## Confirmed (same value and condition in a source)

- §1 item 1: 13 iterations, 493 s; 133 iterations, 4764 s; 3.8 h failure; #350 attach rebuilds at 0; #351 posfun penalty used and capped value discarded (V Task 1 (d) table, R `s07.log`, RUN, B).
- §1 item 2: Laplace log B0 and log sigma_R within +0.13 / -0.17 posterior SD of the NUTS KDE modes; SEs within 3% (0.0474 vs 0.0480, 0.0814 vs 0.0836); depletion plug-ins 3-7% below the NUTS posterior (MT 0.2472 vs 0.2555 = -3.3%; Laplace 0.2437 vs 0.2610 = -6.6%), explained as a plug-in (R `s04`, verdict 1).
- "What changed", bugs row: NaN from deviations at 0; 12429.26447 from the modes (V Task 2, B, R `s05`).
- "What changed", MCMC row: at most 0.02 posterior SD (R `s09b`: -0.01/0.01 fixed, -0.02/0.00 RE); R-hat of B0 and depletion 1.0008-1.0023 (R `s10`).
- "What changed", ramp row: MT 1.2% (0.6) and 1.1% (0.456) below Laplace; Laplace at 0.6 run by R (`s02b`); two offsets cancelling.
- "What changed", Schur row: +30% for log sigma_R; 2 gradient calls (R claim 8).
- "What changed", harvest-cap row: tape +9.6% to +49% (B); 1b design item with a cost target of at most 5% tape, user decision 2026-12-18 (issue-draft-1b). "At most 5%" is a target, not a measurement; the row reads correctly but "target" would be clearer.
- §2.1: NaN; max harvest rate 6.66; 701 negatives; 12429.26447 in about 4 s (V 3.7 s, B 4.5 s); 60 min, 51 gradient calls, log B0 20 SE (V 20.2); end point not saved (R).
- §2.1 drivers: io-yft parameters within 0.0004 SE and 2 of 53 bounded (R `s07`); opaka 60, 29 s / 14, 5.7 s; NPO 153, 58 s; EPO (a) 90 min cap, (d) 70, 3128 s, 0.56 above, max gradient 0.018.
- §2.1 SEs: Schur within 9% for 52 of 53 (range 0.914 for the others), 0.1055 against 0.0814; hybrid 0.0806 with ratios 0.89-1.06; 106 s; joint Hessian 7 s ("seconds"); sdreport about 50 min labelled (e).
- §2.1 Laplace vs NUTS table: every value (R `s04.log`).
- §2.2 table: all seven rows match A Task 3, R `s02a`/`s02b` and RUN.
- §2.3: the recruitment formula; b is data, default 1 (A Task 1, R claim 1); +6.7% (2.460/2.305); MT 1.1-1.2% below Laplace; 1-2 refits (A: two at 0.6, one at 0.456); toy +0.067 -> -0.015, Laplace to 0.0003, 300 replicates (R `s01`); mean b 0.49-0.77; +1.9/+2.6/+7.8/+9.2% with EPO approximate at the 60-min cap (A Task 2 fixed-sigma table); split 4.0/5.1 and 7.4/1.7 (R `s02a`); `init_bias_adj_a` default 0 against `bias_adj_y` default 1 (R).
- §2.4 Levers: zero-cell rows: 3e-15, 3e-12, -24% io-yft DM, -23% WCPO, -7 to -15% for the other multinomial models (V Task 4); WCPO Laplace gradient 46.0 -> 35.0 s and memory 3.82 -> 2.97 GB (W Table 1); scaled driver io-yft 133 -> 13 and no gain on NPO (V) or WCPO (W). Renormalisation qualification (R claim 11).
- §4.1 table: all five rows (RUN, V Task 3/3b, R `s09`/`s09b`): 1.476, 6/16, 5.2%, 24.5%, 60-64, 2867 s; 1.092, 31/51, 2.0%, 24.8%, 63 (127), 3799 s; 1.042, 113/63, 0.95%, 22.7%, 126, 5211 s; 1.090, 35, 1.18%, 13.7%, 62-126, 4035 s (tail ESS 24 omitted); stan metric at warm-up 100 of 400 after 33 min, about 8 h (e).
- §4.1 bullets: SparseNUTS refuses bounds with a dense metric; `log_lf_tau` below -9 and widths beyond ±7; priors normal SD 2; 0.00-0.02 SD; 0.21 SD in log B0 (R `s10`); no funnel (R-hat 1.002, ESS 954); one seed; no NUTS with a ramp (A used b = 1 only); log sigma_R flat (R); opaka 4 x 1500 in about 1 min (56 s, 59 s), R-hat 1.006-1.014 (A).
- §4.3: opaka gradient about 1 ms (V), 56 s / 1500 = 0.037 s; io-yft 20 ms (RUN 19.5 ms), 2867/1500 = 1.9 s, 48 min (3 chains); 5211/1500 = 3.5 s, 87 min; 308 and 304 parameters.
- §4.4: matches issue-draft-7 (`opal_prior_sample()`, pushforward with the catch-exceeds-stock share, prior predictive, contraction; one dynamics pass per draw; depends on draft 4 and milestone-1 draft 35) and P4 (26 sampled parameters without a proper prior, `priors` empty). "Costs are one dynamics pass per draw" is the draft's design estimate, not a measurement; it could carry (e).
- No superseded claim appears in the checked sections: no k^1.5, no "1000 random effects workable", and V's MCMC out-of-bounds conclusion is reported only as overturned.

## Could not check (why)

- §2.1 "Final gradients ... 0.001-0.03 (P1, R)" and "noise of about 0.01 from the inner tolerance": the noise claim is P1's (outside my source set). factual-notes.md line 81 repeats it as P1's attribution. R's values (0.0121, 0.018) fall in the range.
- §2.3 "No current model is affected: each that estimates initial deviations supplies the vector (draft 6)": from draft 6 and the `init-bias-adj-check/` log on the study branch, not from the phase-1 workers' texts. Not opened.
- §2.1 data-fit RMSEs (P1 `fit-table.csv`): outside scope.
- NPO swordfish sigma_R at its lower bound in V's (a)/(d) fits specifically: V does not say so (see item 9).
- The adapt_delta default value of 0.8 (item 13): not stated in any source read.

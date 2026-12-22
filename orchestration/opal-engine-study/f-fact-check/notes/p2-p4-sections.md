# Fact-check: engine-study-final.md, P2 (state-space) and P4 (WCPO MCMC) scope

Document: origin/claude/opal-engine-study-final:orchestration/opal-engine-study/engine-study-final.md
Sources: P2 = origin/claude/opal-engine-study-p2-state-space:orchestration/opal-engine-study/p2-state-space/{results.md,output/table.csv,output/exponents.csv};
P4 = origin/claude/opal-engine-study-p4-wcpo-mcmc:orchestration/opal-engine-study/p4-wcpo-mcmc/{results.md,logs/13-costs.log,logs/14-nuts-t1.log};
P3 = origin/claude/opal-engine-study-p3-tape-wcpo:.../p3-tape-wcpo/results.md; V = origin/claude/opal-milestone-1-engine-validation:.../engine-validation/results.md;
RUN = origin/claude/opal-milestone-1-io-yft-re-mcmc:.../io-yft-re-mcmc/results.md; P1 = origin/claude/opal-engine-study:.../p1-reduced-rank/results.md.

## Candidate corrections

1. **§4.3 "Extensions" paragraph** — "With a state-space formulation it is about 28 x T."
   Source: 28 ages is io-yft (P2 results.md: "opal's io-yft state is 28 ages"; "about 7,200 for io-yft at 28 ages"). WCPO bigeye has 40 ages (P3 results.md: "The block of dynamics ... (268 steps, 15 fisheries, 40 ages)"). The paragraph is about WCPO (268 deviations).
   Proposed: "With a state-space formulation it is about 40 x 268, about 10,700 states (e; 40 ages)" or "about (number of ages) x T: 28 x 256 for io-yft, 40 x 268 for WCPO".
   Severity: wrong number.

2. **§4.2 and §4.3 WCPO row** — "(about 10-30 s per warm-up iteration)"; table "10-30 s per warm-up iteration".
   Source P4 results.md: "~10-30 s per warm-up iteration early on (50 iterations in ~25 min; 150 in ~106 min)". 50 in 25 min = 30 s; 150 in 106 min = 42 s average; iterations 50-150 took ~81 min = ~49 s each. The pace slowed; 10-30 s is the early pace only.
   Proposed: "about 30 s per warm-up iteration over the first 50 and about 42 s on average over 150 (about 49 s for iterations 50-150)". The derived "250-700 gradients per warm-up iteration" then becomes about 700 early to about 1,000-1,200 later (e; inferred, at 0.042 s per gradient).
   Severity: missing condition / wrong number (understates cost; does not change the "no draws, not viable as configured" conclusion).

3. **§4.3 WCPO "as configured" row** — "not reached; days at this pace (e)".
   Recompute: 1500 iterations x 30-49 s = 12.5-20 h per chain; chains run in parallel on 4 cores, so about half a day to a day (e), not days — unless 4 chains slow the in-chain gradient further (it went 0.023 -> 0.034-0.042 s with 2 chains + load 3), which was not measured. Post-warm-up pace was not measured at all (P4: "Post-warm-up cost per draw and leapfrog steps per draw were not measured").
   Proposed: "not reached; about 12-20 h at the warm-up pace if it held for all 1500 iterations (e); post-warm-up pace not measured".
   Severity: wrong number (estimate without basis).

4. **§3.4 second table, header "state-space, T = 256 / 500"** and the following paragraph "20-30 times cheaper ... (like for like, fishing mortality fixed in both: 0.065 against 1.5 s at 256 steps, 0.14 against 4.2 s at 500)".
   Source P2 table.csv: the state-space column's values (build 0.226/0.409, first Hessian 2.154/4.418, steady 0.011/0.022, outer 0.111/0.233, memory 0.72/1.15) are `ss`, Frand=TRUE, compress=0 (k = 15T: log F random). The "one random process" column is `cur` Frand=FALSE (k = T). The 0.065/0.14 values are `ss` Frand=FALSE (outer_s 0.065/0.139), which are not in the table. Ratios check: 1.467/0.065 = 23, 4.156/0.139 = 30 (OK). But a reader comparing the table's state-space column with the one-process column gets 1.5/0.11 = 13 and 4.2/0.23 = 18.
   Proposed: label the state-space column "state-space, log F random (k = 15T), compression off", and add "(state-space with F fixed: 0.065 / 0.14 s per outer iteration, not in the table)" or add an F-fixed state-space column. Also state "compression off for state-space, on for the current form" in the table caption.
   Severity: missing label or condition.

5. **§3.4 first table, "steady Hessian exponent" and "outer iteration exponent" rows** — "1.06 (1.04-1.09) | 2.03 (1.85-2.22) with k = T"; "1.04 (1.01-1.08), T = 256-4000 | about 2".
   Source P2 exponents.csv: ss values are F random, T 256-4000 (5 sizes); cur 2.03 is F fixed, T 256-1000 (3 sizes). Current-form outer iteration measured 1.75 (0.35-3.16) F fixed or 2.35 (0.19-4.50) F random, three sizes each; fn 1.96 and gradient 2.00 (F fixed).
   Proposed: "about 2 (fn 1.96, gradient 2.00; outer 1.75 with a wide interval, three sizes T = 256-1000)" and note the current-form exponents cover T = 256-1000 only (the T = 2000 run stopped after the steady Hessian).
   Severity: missing condition (wording).

6. **§4.2 bullet** — "(io-yft's metric: eigenvalues 0.59 to 1.0e5)".
   Source: this range is V, not RUN: V results.md Task 3, "Dense, no bounds (Qinv = inverse of the Hessian of the joint density at the fit, 6.8 s, eigenvalues 0.59 to 1.0e5)" — the 304-parameter, fisheries 14-15 fixed run. RUN's metric for its RE model was "eigenvalues 0.34 to 8.0e4". Value correct, source implicit.
   Proposed: "(io-yft's metric in V's 304-parameter run: eigenvalues 0.59 to 1.0e5, condition 1.7e5)".
   Severity: missing label (attribution).

7. **§4.2 first paragraph / §1 item 7** — "stopped at the 2 h cap with both chains at warm-up iteration 150 of 400"; "no draws in 2 h".
   Source P4 results.md: "stopped by me at the cap with both chains at warm-up iteration 150/400 after ~106 min (load average ~3)". factual-notes says "2 h cap". The sampling itself ran ~106 min.
   Proposed: "stopped at the 2 h cap (about 106 min of sampling) with both chains at warm-up iteration 150 of 400". Also in §1 item 7 consider "(sigma_R fixed at 0.6)".
   Severity: wording.

8. **§4.2 bullet** — "Joint gradient 0.023 s alone, 0.042 s inside a chain".
   Source P4 logs/14-nuts-t1.log: chain 1 "Gradient evaluation took 0.034153 seconds", chain 2 "0.042012 seconds" (one evaluation each, at start). 
   Proposed: "0.034-0.042 s inside a chain (one evaluation per chain at start)". The 4.3 "about 5 s (e) / 2.2 h" uses 0.042 (126 x 0.042 = 5.3 s; 1500 x 5.3 = 7,940 s = 2.2 h: arithmetic OK; conservative end).
   Severity: wording.

9. **§4.3 Extensions** — "with the tape rewrites the WCPO joint gradient falls 23% (31 -> 24 ms; P3)".
   Source P3 results.md timing table: base 31.0 ms, all 24.0 (-23%). Correct, but P3's 31 ms is on a different container from P4's 23 ms used in the row above (P3: "Timings on different containers differ"). Proposed: add "(P3's container; P4 measured 23 ms)".
   Severity: wording.

## Confirmed

- §1 item 6 (state-space half): linear in steps, measured in the prototype, catch equation opal lacks (P2 results.md). 
- "What changed" row: first Hessian 20 s off vs 1,756 s on at T = 2000 (table.csv 20.306 / 1755.728).
- §3.4 prose: RTMB prototype, quarterly, 12 ages, three fleets, Baranov, log-F random walk, age compositions, simulated data, one seed; current form same model.
- Sparsity: 15 x 15 block per step, coupling 1 step, 0.6% at T = 256; current 100% dense; Cholesky nnz linear vs k^2.
- Compression row: off 20 s / on 1,756 s at T = 2000; on 21 s at 256, 100 s at 500 (21.248, 99.683).
- Second table: every value matches table.csv (build 0.23/0.41, 0.21/0.36, 0.23/0.41; first Hessian 2.2/4.4, 2.1/8.2, 11.7/53; steady 0.011/0.022, 0.13/0.51, 1.19/5.85; outer 0.11/0.23, 1.5/4.2, 15.9/93; memory 0.72/1.15, 0.37/0.48, 0.56/1.27).
- 300-400 interpolations (linear between 256 and 500): build 0.26-0.34, first Hessian 2.6-3.5, steady 0.013-0.018, outer 0.13-0.18, memory 0.80-0.97 GB: all match, labelled (e).
- "over 100 times with four random processes": outer 15.9/0.111 = 143, 93.2/0.233 = 400 (both F random: like for like); steady Hessian 108x/266x.
- Full fits: ss 30 iterations 3.2 s at 256; cur (k = 1024, F random) 57 iterations 741 s; ss T >= 1000 within ~0.15 of truth.
- Tape ratio ~6 (3,700 vs 600), 28 ages vs 12, "several times more per step (e), still linear" (P2 caveats).
- "What opal's dynamics would need" items 1-7 and effort (300-500 lines plus tests; multi-PR, several weeks): match P2's last subsection; correctly labelled (e).
- §4.2: two chains, dense metric from penalised Hessian, adapt_delta 0.9, no bounds, sigma_R 0.6; no R-hat/ESS/divergences/out-of-bounds; gradient 0.023 s alone; condition 5.3e7 PD; 26 parameters (1 + 4 + 21) without proper prior, `priors` empty; "250-700 gradients" labelled inferred (but see item 2).
- §4.3 WCPO: 294 sampled parameters (268 + 1 + 4 + 21); 126 x 0.042 = 5.3 s; 1500 x 5.3 s = 2.2 h; labelled (e) with "no evidence that it would". Per-year latent vector 67 (P1 "268 quarters x 67 years").
- §5.1 state-space bullet, §5.4 state-space row, §6 P2 and P4 items: consistent with sources (prototype times, k counts states, one seed; P4 warm-up pace only, gradients inferred; not tested: known catch, cap, opal tape size, MCMC/OSA/simulation).
- The stopped cur T = 2000 run and the unrun T = 4000 are not presented as results anywhere in scope.

## Could not check

- Whether 4 chains would slow WCPO's in-chain gradient beyond 0.042 s (not measured; affects item 3 estimate).
- The 14-nuts-t1 log has no timestamps; the 25 min / 106 min pace figures are taken from P4 results.md only.
- `.rds` contents (fit-*.rds, 13-costs.rds) not read (no R, per instructions); values taken from results.md, table.csv and logs.

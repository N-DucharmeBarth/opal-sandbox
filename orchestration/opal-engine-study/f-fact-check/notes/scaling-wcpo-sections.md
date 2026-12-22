# Fact check: engine-study-final.md, WCPO and scaling scope

Document: `origin/claude/opal-engine-study-final:orchestration/opal-engine-study/engine-study-final.md`.
Scope: §1 items 3-5; "What changed" rows (cost exponent, WCPO cause, WCPO fix, compression); §2.4 (zero-cell and tape-rewrite lever rows, the paragraph after them, the scaling table and its paragraph, the "expected horizon" paragraph); §2.5 (all); §5.5 rows (WCPO per-iteration time, harvest-cap tape cost, stage-1b-notes); §6 caveats on W, P3 and S.

No number in scope is wrong in a way that changes a conclusion. The candidates below are missing conditions and wording.

## Candidate corrections

1. **§1 item 3**: "It converges with sigma_R fixed at 0.6, …"
   - Source (P3, `p3-tape-wcpo/results.md`, "Two fits to separate the fixes"): stage 4 (sigma_R 0.6, `par_sel[16]` and `[19]` fixed) reached `nlminb` code 0, but its projected gradient is 3.6e-3 and its Schur Hessian is indefinite (-0.74). Stage 5 (sigma_R alone) hit its cap with gradient 0.363. Only stage 3 meets the strict criteria, and it also holds 8 deviations and 2 selectivity parameters. The text says: "'converged' here means the optimiser converged and the objective has stopped moving, not the brief's three tests." §2.5 states this; the summary does not.
   - Proposed text: "With sigma_R fixed at 0.6 the optimiser stops at one point (`nlminb` code 0, same objective with or without the other holds), though strict criteria are met only when 8 terminal deviations and 2 selectivity parameters are also held."
   - Severity: missing condition. A capped or not-strictly-converged run is presented as a converged result.

2. **§1 item 3**: "the inner problem is convex only below a sigma_R of about 0.75-0.8"
   - Source (P3, P3a): the sigma_R scan was run "at the penalised fixed effects". The text says "convex only for sigma_R below a limit that depends on the fixed effects". W's (d) reached 0.804 at other fixed effects, with a finite but nearly singular Hessian (0.0088). The P3 caveat says the scan "is at one set of fixed effects … not where a converged Laplace fit would put sigma_R".
   - Proposed text: "… convex only below a sigma_R that depends on the other parameters (0.75-0.8 at the penalised fixed effects), and the fit drifts there."
   - Severity: missing condition.

3. **§1 item 4**: "about 1-2 min per outer iteration (e)"
   - Source: §2.4 of the same document gives 50-100 s, from S `s-scaling/results.md` and `output/table.csv` (outer iteration 34.5 s at k = 256, 185 s at 512). I checked the interpolation: log-log between the two measured points gives 50.6 s at 300 and 102 s at 400. S's fitted outer-iteration power law (`fits.csv`: a = 2.527e-4, b = 2.144) gives 51.7 s and 95.8 s. So 50-100 s is consistent. That is 0.8-1.7 min, so "1-2 min" leans high. 2 min is only reached at the +30% end.
   - Proposed text: "about 1-1.5 min (50-100 s, ±30%) per outer iteration (e)".
   - Severity: wording.

4. **§2.4 lever rows (zero-cell row against tape-rewrite row)**: "WCPO Laplace gradient 46.0 -> 35.0 s" next to "gradient 72.5 -> 44.0 s"
   - Source: W `w-wcpo-levers/results.md` Table 1 gives 46.0 -> 35.0 s. P3 `results.md` gives base 72.5 -> 44.0 s, and its caveat says: "this session's Laplace gradient on the base engine (72.5 s) is twice W's (35 s); only the ratios within this session are compared". In the document the zero-skip appears to end at 35 s and the rewrites to start from 72.5 s. §5.5 explains this, but §2.4 does not.
   - Proposed text: add to the rewrite row "(P3's container; its base gradient of 72.5 s is W's 35 s; compare ratios only)".
   - Severity: missing condition.

5. **§2.4 scaling table, k = 2048 row**: "about 1,600 (e) | about 2,400 (e)"
   - Source (S `output/extrapolation-ratio.csv`): 1,626 s gradient and 2,444 s outer iteration are the base estimates **at k = 2000**, not 2048. At 2048, k^2 adds about 5% (about 1,700 and 2,560 s). S results: the 2048 gradient is "about 30 min, not measured" (22-32 min).
   - Proposed text: "about 1,600 (e, at k = 2000) | about 2,400 (e, at k = 2000)", or relabel those two cells.
   - Severity: wording / missing label.

6. **§2.4 scaling paragraph**: "The zero-cell skip multiplies the outer iteration by 0.76-0.84 at every size."
   - Source (S `output/zero-skip-ratios.csv`): k = 256, 512 and 1024 only. S: "Not run at k = 2048."
   - Proposed text: "… by 0.76-0.84 at k = 256-1024 (not run at 2048)."
   - Severity: missing condition (minor).

7. **§2.5 stage table header**: "(m; P3; driver (d), reduced-tape engine, …)"
   - Source (P3 refit table and caveats): "All fits ran with the reduced engine … except stage 1, which used W's engine." Stage 1 ran at load 1.7-2.2, alongside the tape-profile jobs.
   - Proposed text: "reduced-tape engine (stage 1: W's engine; same objective)".
   - Severity: wording.

8. **§2.5 stage table and the paragraph after it**: the objective column shows 4030.3455 (stage 3) beside 4027.3260/4027.3261 (stages 4-5), and no comparability note is given.
   - Source (P3, "Two fits…" Reading): "the objectives of stages 3 and 4-5 are different problems (8 fewer free deviations) and not comparable". `factual-notes.md` line 72 says the same. Stages 1-2 (sigma_R free) are also a different problem from 3-5.
   - Proposed text: add "Objectives compare only within stages 4-5; stage 3 holds 8 more parameters and is a different problem."
   - Severity: missing condition. A reader could take 4027.3 < 4030.3 to mean stage 4 is "better".

9. **§2.5 "Why", bullet 4**: "They are not what stops convergence (stage 5 below)."
   - Source (P3): stage 5, which leaves `par_sel[16]` and `[19]` free, hit the 45-min cap with gradient 0.363 and did not converge by the gradient criterion. Stage 4, which fixes them, reached `nlminb` code 0. The evidence is that both reach the same objective (to 2e-5), not that stage 5 converged.
   - Proposed text: "Freeing them does not change where the fit goes: stage 5 (capped) reaches stage 4's objective and B0 (below)."
   - Severity: missing condition (a capped run cited as evidence of convergence).

10. **§2.5 "Why", bullet 3**: "a step of 3e-3 along the gradient changes 0.5 log det of the inner Hessian by 0.27; finite-difference checks hold only at h <= 1e-5"
    - Source (P3 "Why none converged"): the step was measured at the stage-3 (e) iterate (sigma_R fixed at 0.6, reduced engine). The h <= 1e-5 check is at the converged stage-3 point. Both numbers are right, but the bullet reads as a general property of the sigma_R-free problem.
    - Proposed text: prefix with "At stage-3 iterates (sigma_R 0.6), …".
    - Severity: missing condition (minor).

11. **§2.5 data-curvature paragraph**: "These poorly informed deviations are held by the prior and are not the ill-posed directions, which sit where data curvature is largest (8-17)."
    - Source (P3 `output/45-window-wcpo.csv`): the eight largest `load_small_eig` steps are 202 (2002 Q2, data curvature 36.7), 209 (2004 Q1, 35.2), **12 (1954 Q4, 0.6)**, 242 (2012 Q2, 33.1), **11 (1954 Q3, 0.5)**, 210 (2004 Q2, 48.4), 194 (23.6) and 193 (21.8).
      - "8-17" is the range of **block medians** in P3's Addendum (`logs/44-informedness.log`: 1997-2001 11.9, 2002-06 15.9, 2007-11 16.6), not per-step values at the cited CSV's loading steps (22-48).
      - The Addendum also says "apart from the one early contrast": 1954 Q3/Q4 lies inside the poorly informed window (steps 1-20). The "Why" bullet 1 ("in mid-series") omits it as well.
    - Proposed text: "… are not the ill-posed directions, which (apart from one early contrast, 1954 Q3/Q4) sit in mid-series where data curvature is largest (block medians 12-17; 22-48 at the steps with the largest loadings)."
    - Severity: wrong number for the cited file / missing exception. Does not change the conclusion.

12. **§2.5 data-curvature paragraph**: "A count rule … picks the same terminal window on both stocks (WCPO last 6 quarters, io-yft last 7)"
    - Source (P3 45-window; CSV checked): on WCPO, R20 = steps 263-268, which equals the data curvature < 1 set. On io-yft, R20 = 250-256 (7) while data curvature < 1 is 253-256 (4). P3 says "with the same size of window (6-7 quarters)".
    - Proposed text: "… picks a terminal window of similar size on both stocks (WCPO last 6 quarters, matching its curvature window; io-yft last 7, against 4 by curvature) …".
    - Severity: wording.

13. **§5.5 row `stage-1b-notes.md`**: "says k^1.5 in its cost item and names flat selectivity as the WCPO limit | superseded by S and P3 | written before them"
    - Source (`claude/opal-engine-study:orchestration/opal-engine-study/stage-1b-notes.md`): item 1 already cites S ("about k^2 over k = 256-2048 … S `s-scaling/`; the earlier k^1.5 was fitted over 32-256"). Item 5 (cost model) still says "per-iteration cost grows as about k^1.5". The WCPO paragraph cites W and lists "identifiability of flat selectivity directions (Schur condition 3.8e6)" among what 1b must address. So the file is not wholly "written before" S. It is internally inconsistent, and its WCPO paragraph predates P3.
    - Proposed text: "item 5 still says k^1.5 (item 1 was updated from S); the WCPO paragraph predates P3 and names flat selectivity | superseded by S and P3 | partly updated".
    - Severity: wording.

14. **§6 caveat**: "S's extrapolations beyond k = 1024 assume iteration counts independent of k"
    - Source (S results, Extrapolation and Caveats): every S fit time is an extrapolation: k = 500 (40 min), 1000 (2.2 h) and 2000. All of them assume the iteration count does not grow with k. Per-iteration costs were measured to k = 1024, and the k = 1000 figures come from the ratio method. `factual-notes.md` line 25: "k = 1000 and 2000 fit times are extrapolations that assume iteration counts do not grow with k."
    - Proposed text: "S's fit times at every k (500, 1000, 2000) are extrapolations that assume iteration counts independent of k; the gradient and outer iteration at k = 2048 were not measured."
    - Severity: missing label/condition.

15. **§6 caveat** "Capped or stopped runs …" and "'Converged' for Laplace fits means `nlminb` code 0 with a final gradient of 0.001-0.03, except P3 stage 3 …"
    - Source (P3): stage 4 is code 0 with projected gradient 3.6e-3, raw 0.105 (`par_sel[6]` at a bound), and an indefinite Schur Hessian (-0.74). Its raw gradient is outside 0.001-0.03, and it fails the PD test. Neither caveat mentions it.
    - Proposed text: add "P3 stage 4: code 0, projected gradient 3.6e-3 (raw 0.105, one parameter at a bound), Schur Hessian indefinite."
    - Severity: missing condition.

16. **"What changed", WCPO fix row**: "within-year contrasts in mid-series; sigma_R is the fix | P3 eigenvectors; stages 4-5"
    - Source: as in item 1. Stages 4-5 agree on the objective, but neither meets the strict criteria, and stage 5 is capped. §5.5 has this note; the row does not.
    - Proposed text: "… stages 4-5 (same objective; not strict convergence)".
    - Severity: missing condition (minor).

17. **§2.4 compression lever row** (adjacent to scope): "WCPO 2.77 GB instead of over 13 GB"
    - Source (W Table 1 and Caveats): 13 GB is an address-space cap (`prlimit --as`). Resident memory was 9.2 GB when it failed, and "the true uncompressed peak lies between 9.2 and 15+ GB".
    - Proposed text: "… instead of more than 9.2 GB resident (fails under a 13 GB address-space cap; killed at 15 GB)".
    - Severity: wording.

## Confirmed

- **S scaling table:** tape lines, memory, steady Hessian, gradient and outer iteration at k = 256/512/1024 match `table.csv` (simulated series).
- **S exponents:** steady 1.99 (1.87-2.11), first Hessian 2.01, tape 0.98, memory 0.86, build 2.09. Density 0.965-0.992. Inner iterations 11-13.
- **S readings:** practical to about k = 500; 2.2 h at k = 1000 with 13 iterations; iteration counts 13-154; zero-skip outer ratio 0.76-0.84.
- **Horizon paragraph:** 50 s (300) to 100 s (400) is consistent with log-log interpolation and with S's power law (see item 3). A 15-70 iteration fit gives 12.5 min to 1.9 h, consistent with "15 min to 2 h".
- **Exponent history:** k^1.5 over 32-256 (R `review.md` claim 12). "About 1000 workable" was withdrawn (S, R).
- **Zero-cell row:** relative 3e-15 and 3e-12; -24% (io-yft DM), -23% (WCPO), -7 to -15% (others); §1 item 5's "-7 to -25%" (V Task 4, including the bundled data switched to DM, -25.0%). WCPO gradient 46.0 -> 35.0 s and memory 3.82 -> 2.97 GB (W). Exactness depends on renormalised predictions (R s11).
- **Tape-rewrite row and following paragraph:** all P3b numbers match, including 2.86 M -> 1.60 M (-44%), 0.82 M -> 0.35 M (-58%), 35.9 -> 17.2 s, 72.5 -> 44.0 s, 108 -> 61 s, 3.0 -> 1.6 GB, and io-yft 17.5 -> 12.0 s. Composition shares are 58.6 / 14.5 / 26.4% before the rewrites and about 90% after. About 4 lines per cell. Rewrite scope: `lik` multinomial only; `dyn` assumes time-invariant selectivity and weights.
- **§2.5 W numbers:** 4087.164083, 75 s, 3.4 min, 2.8 GB; every row of the W table (36 iterations / 7330 s / 4022.819 / 2843 / 0.0088 / 0.804; 12 / 2917 / 4025.279 / 7.1; 17 / 3007 / 4024.930 / 10.5 / 0.35 / 0.723; start 4029.144 / 23.3); -2843 against +306. The start eigenvalue 0.87 is P3's (0.866), not W's.
- **§2.5 P3 numbers:** eigenvector loadings 0.73/-0.67; last-8 share 0.00; -1.9; sigma_R scan values; Schur 0.00074/0.0029 and condition 2.7e6; stage 1-5 objectives, sigma_R, iterations, gradients, B0 and depletion; penalised B0 872,992 and depletion 0.197; data curvature < 1 at WCPO steps 1-20 and 263-268, io-yft last 4 plus scattered early (CSV checked); R20 windows.
- **§1 item 5:** "about half", 108 -> 61 s.
- **"What changed" rows:** compression row (P2: 20 s against 1,756 s at T = 2000); WCPO cause row (V's 2-3 h estimate, W, P3).
- **§5.5 rows:** WCPO per-iteration time (W 204 s; P3 108/61 s; P3's gradient twice W's). Harvest-cap tape cost (B +9.6% in `06-timing.R`; R +9.0%, "a slightly different count"); +49% opakapaka and +28% io-yft (B).
- **§6:** S gradient 9.6-29.6 s at k = 256; W's three runs and P3 stages 1, 2 and 5 are listed as stopping points.

## Could not check

- §1 item 3, convergence with PY and with every reduced-rank basis (P1, PY): outside the assigned sources.
- §1 item 4, "the project's horizon of 300-400 time steps": not stated in any source given. "The order matters only if more random processes are added per step" is an inference, not checked.
- §2.4, the 15-70 iteration range used for the horizon fit time: no source gives it. The arithmetic is consistent.
- The §5.5 cost-exponent row ("reproduced on a second model", P2 2.03) is outside the assigned 5.5 rows. P2 results do give a steady Hessian of T^2.03 with k = T.

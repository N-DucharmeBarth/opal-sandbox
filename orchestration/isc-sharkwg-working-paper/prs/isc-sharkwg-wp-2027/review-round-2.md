# Pre-PR review, round 2: isc-sharkwg-wp-2027

Reviewer: pre-PR reviewer session (report only). Target: fork
`N-DucharmeBarth/opal-documentation` branch `isc-sharkwg-wp-2027` at
`6e3ee48`, diff `9c7b900..6e3ee48` (round 1 reviewed in `review.md`), plus
the whole paper for consistency with it. Line numbers refer to
`assets/isc-sharkwg-wp-2027.qmd` at `6e3ee48` unless stated otherwise.

Sources checked: sandbox `219dce9` (the run record's commit;
`case-studies/npo-bsh/` script 03, config, committed B2e `Report.sso` and
`CompReport.sso`); opal at `02a0ad2` (`R/model.R`, `R/likelihoods.R`,
`R/selectivity.R`) and `dev/DESIGN.md` at upstream `dev` `1295532`;
`STATUS.md` on `claude/isc-sharkwg-wp-orchestrator` (user decisions);
round-1 `review.md`; W3's notes and `pr-draft.md` on
`claude/isc-sharkwg-wp-writer` `546510c`. R 4.6.2, opal 0.2.0 (02a0ad2),
r4ss 1.56.0 from `shared/setup/install-r-opal.sh`.

Counts: 0 blocking, 5 should-fix, 7 nits.

## Blocking

None.

## Should-fix

### S1. The selectivity-by-age explanation can be tested cheaply, and it explains nearly all of the width difference (lines 35, 150, 164)

The text marks it "may contribute ... not tested separately" (line 150), as
the user asked, and the code-level statement is correct at `02a0ad2`:
`opal_model()` passes `comp_pred_fya = catch_pred_fya` (catch-at-age, with
selectivity by age) to `get_length_like()`, which forms
`catch_ya %*% t(pla)`; no length selectivity is applied within an age.
**Verified.**

Reviewer's informal check (not in the PR): with O1-mid's own fitted
catch-at-age and its mid-year length-at-age distribution, applying SS3 B2e's
2020 length selectivity within each age (each age's length distribution
multiplied by the fleet's `sizeselex` curve and renormalised, which is how
SS3 forms a fishery's length composition) changes the aggregated O1-mid
compositions as follows (zero-catch years excluded, see S2):

| | SD / observed SD | mean - observed mean (cm) |
|---|---|---|
| O1-mid as in the paper | 1.18 to 2.07 | -10.3 to -1.5 |
| O1-mid with length selectivity within age | 0.83 to 1.06 | -5.2 to +2.6 (13 of 14 fleets within 2.6 cm; F18 -5.2) |
| SS3 B2e (for comparison) | 0.88 to 1.09 | within 3.6 |

No refit; post-hoc only, so the likelihood and the scale estimate under such
a prediction are not known. **Verified** (script below; the "as in the
paper" row reproduces the paper's per-fleet ratios exactly, e.g. F5 2.07,
F18 1.18).

So the missing within-age length selectivity, not the timing of the
lengths, accounts for nearly all of O1-mid's wider compositions. The gap
table (line 164) attributes the composition problem to timing only, and
DESIGN.md's blue shark row (§3, line 144 there) likewise names only timing
and catch weighting; DESIGN.md §4 "Biology" (catch on the age-by-length
grid) may or may not cover it — I could not find a statement that
compositions will apply length selectivity within age.

Fix (for the orchestrator/user to choose): either (a) add the check to
script 05 (a few lines; it needs only `catch_pred_fya`, `get_pla()` with
`eg_mid` and `sizeselex`) and replace the last two sentences of line 150 with
something like "Applying SS3's length selectivity within each age to O1-mid's
catch-at-age, without refitting, brings the predicted standard deviations to
0.83-1.06 times the observed ones, so this difference accounts for most of
the wider predictions; how it would change the fit was not tested.", and add
a gap-table row ("Length compositions with length-based selectivity applied
within each age | Selectivity applied by age only: predicted compositions
wider than SS3's (O1-mid) | <as DESIGN.md states, or 'not yet in the design
document's plan'>"); or (b) keep the hedged sentence as is (it is accurate)
and leave the gap row to a follow-up. If (a), the abstract's "predicts wider
length compositions than SS3 and the data" can add "mainly because it
applies selectivity by age only". Also worth an issue draft for opal /
DESIGN.md (the blue shark row's "opal's catch-weighted form reproduces" SS3's
compositions only if length selectivity enters within age).

### S2. F3's aggregated O1-mid composition includes eight zero-catch years predicted as uniform (line 218, fig-comps; F3 statistics)

F3 (CHINA) has length compositions in 1993-2000, years with zero catch in
both SS3 and opal (SS3 `catch` Obs = Exp = 0, F = 0). opal 0.2.0 forms the
predicted composition from predicted catch-at-age, so in those years it is
all zero and the prediction becomes uniform (`lf_addtocomp` then
normalisation: 1/60 in every bin); SS3 still predicts a composition from
selected numbers. These eight years carry 23% of F3's likelihood weight
(1.08 of 4.69), which produces the flat floor of about 0.004 across 0-300 cm
in the F3 panel of fig-comps and inflates F3's O1-mid SD ratio (1.86 with
them, 1.44 without; mean difference -3.6 cm with, -7.5 without). Two further
single years are affected (F14 1994, F15 2019; small weight). The ranges
quoted in the text (1.18-2.07; -10.3 to -1.5) do not change, because F3 is
not an extreme either way. Uniform predictions are constant in the
parameters, so the fits themselves are unaffected (they add a constant to
the objective). **Verified** (rerun session: `catch_pred_fya[3, 23:30, ]`
sums to 0; `lf_pred_row` for those rows min = max = 0.0167).

Fix: in script 05, drop composition years with zero predicted catch from the
aggregation for both models (or for O1-mid only, and say so), regenerate
fig-comps and the numbers; or keep them and add to the fig-comps caption
"F3's O1-mid curve includes 1993-2000, years without catch, for which opal
0.2.0 predicts a uniform composition." Either way this is an opal 0.2.0
behaviour (compositions in years without catch carry no information) that
could go in the gap table or the S1 issue draft.

### S3. "O2's estimates are not reported" (line 144) now contradicts fig-selex

Line 144 (round 1) ends "so O2's estimates are not reported", but round 2
shows O2's selectivity curves in fig-selex (line 220) and describes them
(line 152). Line 152's "are not estimates of selectivity" and the caption's
"(not converged ...)" make the status clear, but the earlier sentence is now
false as written. **Verified.**
Fix: line 144 "..., none verified as an optimum, so O2's estimates are not
reported as estimates; its selectivity curves are shown only for comparison
(@fig-selex)." or drop the clause.

### S4. "It was judged converged as in the case study" reads as if O2-mid converged (line 128)

The sentence states the criteria, but "It was judged converged" can be read
as the result, which is the opposite of line 152. **Verified** (wording).
Fix: "Convergence was judged as in the case study: ...".

### S5. "about as closely as SS3" overstates the S5 index fit (abstract, line 35; line 148)

O1-mid's RMSE log residual for S5 is 0.116 against SS3's 0.080 (45% larger;
S6 0.095 vs 0.086), and its prediction differs from SS3's by up to 23% in
1990-91. Line 148's "fit the two indices similarly" is followed by the
numbers, so it is acceptable there; the abstract has no numbers.
**Verified** (r4ss recomputation below).
Fix: abstract "opal fits the two abundance indices with somewhat larger
residuals than SS3 (root-mean-square log residuals 0.116 and 0.095 against
0.080 and 0.086)" or "fits the S6 index about as closely as SS3 and the S5
index less closely".

## Nits

* N1 (line 148) "up to 23% for S5 (in 1990 and 1991)": 1990 is 22.7%, 1991
  21.6%. "up to 23% for S5 (around 1990-1991)" or "(1990)".
* N2 (line 220, fig-alt) "O2's curves peak at similar lengths": not for
  21 (F8 from 1982; O2 peaks near 155 cm, SS3 near 185 cm) and only
  roughly for F17. "peak at similar lengths in most fleets".
* N3 (script 05 lines 40-43) "about an hour, mostly the O2-mid
  multistart": the rerun took about 2 minutes here (notes say 2.5 min).
  Line 34: `wp-fits-o2mid-multistart.csv` holds the fit from O1-mid's
  estimates and eight jittered starts (nine rows), not "eight jittered
  starts".
* N4 (script 05) The run prints two warnings "The model implementation
  checksum differs from the saved object" (stored O1/O2 fits read after
  `ss3_patch_opal_external_laa()` edits `opal_model()`). Harmless here
  (only O2's `par_sel` is read from the stored fit), but a one-line
  comment would save the next reader the worry.
* N5 (script 04, fig-comps) Bars are drawn at the bin lower edges with
  `geom_col` (centred on x), so all series sit half a bin (2.5 cm) left of
  the bin centres; means and SDs in script 05 also use lower edges.
  Differences and ratios are unaffected; plotting at `bin + 2.5` or noting
  "bins labelled by lower edge" would be tidier.
* N6 (pr-draft.md on `claude/isc-sharkwg-wp-writer`, Verification) The
  render-check bullet still names run 48903878598 (the round-1 fix head);
  the round-2 run is 48922067832 on `tmp-isc-sharkwg-wp` `680c401`
  (STATUS.md). I could not read that run (no API access to the fork from
  this session); local render below is clean.
* N7 (line 128) "the 14 fleets with compositions" vs line 218 "14 fleets
  with length data": same set (SS3 fleets 1, 3, 4, 5, 7, 8, 9, 14, 15,
  17, 18, 19, 20, 32 in `lendbase`); one wording would do.

## Verified clean

* **Reruns, byte for byte.** Script 05 from a clean sandbox worktree at
  `219dce9` (the commit recorded in `wp-fits-numbers.csv`), `OPAL_SHA` =
  `02a0ad2`: all five CSVs identical to `6e3ee48`'s. Script 04 then: all six
  PNGs and `wp-numbers.csv` identical. O1-mid reproduction rel_diff 0 for
  objective, B0 and 2020 depletion.
* **Script 05 reproduces O1-mid as script 03 defines it**: it evaluates
  script 03's own statements (maps, bounds, `fit_opal()` with Newton polish
  and `gradient_tolerance = 1e-4`, `ss3_patch_opal_external_laa()`,
  `eg_mid` from `endgrowth` Sex 1 Seas 1), skipping only O1-noLF, with each
  anchor matched exactly once; nothing in 03 is edited.
* **O2-mid set-up as described**: `ss3_use_opal_selectivity(assessment,
  seed$par_sel)` + `ss3_use_external_length_at_age(eg_mid)`, parameters
  from `fit_o1_mid$fit$parameters` (opal stores the fitted `parList`) with
  `par_sel` = seed, `base_map` + `sel_map`, `sel_bounds()` on the same
  `i_sel` (checked identical) — the same as O2 in script 03 apart from the
  start and the lengths.
* **Convergence diagnostics and conclusion**: code 0, max gradient 1.448
  ("1.4"), Hessian not PD, `opal_check()` fails, 8 parameters within 1e-4
  (relative) of a bound; multistart 9 fits, 1416.2534-1416.3143 (range
  0.061, "within 0.06"), one jitter with code 1; not converged under the
  stated criteria, so fig-selex shows the cached O2, labelled not
  converged. Correct.
* **SS3 values recomputed with r4ss from the committed B2e Report.sso**:
  RMSE log residual S5 0.07972, S6 0.08560; index Obs, Exp and SE equal the
  CSV exactly; SE = SE_input (B2e's extra SD is in the input SEs), so "the
  standard errors used in both fits" is right (script 05 also asserts
  opal's SE equal to SS3's). Aggregated comps with `Nsamp_adj` weights
  (the likelihood's sample sizes; Nsamp_adj differs from Nsamp_in on every
  row): max |mean diff| 3.627 cm (F18), SD ratio 0.876-1.091 (F17, F18).
  `lendbase` has one partition, one sex, Exp and Obs sum to 1. O1-mid
  ranges recomputed from the CSV: mean -10.33 (F19) to -1.46 (F15), SD
  ratio 1.175 (F18) to 2.065 (F5); "below the observed ones in all 14
  fleets" holds.
* **Index numbers**: 0.116 / 0.095 for O1-mid; max relative difference
  22.7% (S5, 1990) and 11.8% (S6, 2020).
* **Aggregation** as text and caption say: per fleet, proportions averaged
  over years with the likelihood sample sizes; 14 fleets; fleet 21 = SS3
  fleet 32 = F8 1982-92 from B2b (case-study README).
* **fig-selex caption**: mirrors match `cfg$selectivity$mirror` (2, 12 ->
  1; 6 -> 4; 10 -> 9; 13 -> 3; 16 -> 15; 22, 23 -> 4); F11 stays at SS3's
  (config comment); the 14 panels are `cfg$selectivity$estimate`. SS3 curves
  are `sizeselex` Lsel 2020 at the 60 bins, compared on `len_mid` exactly as
  script 03's `seed_check`.
* **Opal 0.2.0 statement** (line 150): correct at `02a0ad2` (see S1);
  clearly marked untested. The workaround (line 128) is stated plainly as a
  workaround, not an opal feature, consistent with lines 125 and 142.
* **Consistency with round 1 and STATUS.md decisions**: O0 still drives
  fig-o0; O1-mid called a diagnostic; management-advice framing, funders,
  quotes and the "software evaluation only" statement untouched; abstract's
  new sentence consistent with Results (apart from S5).
* **Figures**: series, labels and colours consistent with figs 1-3 (O1-mid
  green, SS3 dark grey); legends readable; fig-index intervals
  obs × exp(±1.96 SE) as the caption says.
* **Render** (local, Quarto 1.11.9 from the install script, lualatex from
  apt, parent CSL in a scratch copy as in round 1): pdf (19 pages), docx,
  html all exit 0; no `??`; Figures 1-6 and Tables 1-3 numbered in order,
  each cross-reference resolves to the right figure; figures 4-6 on pages
  17-19.

## Reviewer's check script (S1, S2)

Run after `source("05-isc-sharkwg-wp-fits.r")` in the same session (with
the laa patch active):

```r
r = opal_report(fit_o1_mid); d = fit_o1_mid$data
pla = t(opal:::get_pla(d$len_lower, d$len_upper, eg_mid$Len_Mid, eg_mid$SD_Mid))  # age x length
cp = r$catch_pred_fya
szs = as.data.table(rep_ss3$sizeselex)[Factor == "Lsel" & Yr == 2020]
lc = setdiff(names(szs), c("Factor", "Fleet", "Yr", "Sex", "Label"))
# per fleet f and composition year y (skip years with sum(cp[f, y, ]) == 0):
#   sl = SS3 length selectivity of fl$ss3_fleet[f]
#   pw = sweep(pla, 2, sl, "*"); pw = pw / rowSums(pw)
#   pred = cp[f, y, ] %*% pw, tails pooled into lf_minbin/lf_maxbin, normalised
# then aggregate with lf_n_fi weights as script 05 does.
```

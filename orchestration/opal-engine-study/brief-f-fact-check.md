# Fact-check F: engine-study-final.md against its sources (narrow, independent)

Report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm) with one short `send_message` when done, leading with the number of corrections and the most serious. Sandbox only: never push to the opal fork or write to upstream. Read `CLAUDE.md` first.

## Task

Check `orchestration/opal-engine-study/engine-study-final.md` on branch `claude/opal-engine-study-final` (b06ea54) against the sources. This is a fact-check, not a new review: do not re-run fits; recompute only from stored outputs when a number cannot be found in a source text (R is available via `bash shared/setup/install-r-opal-fast.sh > /tmp/install-r.log 2>&1`, environment lines in `CLAUDE.md`, `--no-init-file`; `readRDS()` and `read.csv()` are enough). Form your own reading of the sources; the synthesis and the notes below are the claims under test.

Sources: `orchestration/opal-engine-study/sources-index.md` and `factual-notes.md` on `claude/opal-engine-study` (0ae9f6e or later) list every result file by claim area, with branch and path, and the known caveats and disagreements between sources. Read a file with `git show origin/<branch>:<path>`. Workers' `results.md` files are the primary texts; `report-revision.md` is the archived phase 1 narrative (already independently reviewed; its review is `r-review/review.md` on `claude/opal-engine-study-review`).

## Checks

1. **Every number and factual claim** in the document: is it in a source (or derivable from stored outputs), with the same value, units, model, engine and conditions (sigma_R fixed or estimated, engine/patch, which reference fit)? Flag numbers quoted without their condition when the condition changes the meaning.
2. **Status labels**: estimates and extrapolations labelled (e); measured numbers not labelled as estimates; stopped, capped or unconverged runs not presented as results (e.g. W's WCPO stopping points, P4's no-draws pilot, S at k = 2048, P3's stage 4-5 criteria).
3. **Superseded claims** not repeated (e.g. k^1.5; "1000 random effects workable"); where phase 2 changes an earlier conclusion, the document says so.
4. **Fable's three stated departures from the workers' summaries**, verified specifically from the stored outputs:
   * the P1 io-yft B0 shift of **+9-32% across bases** (B-spline r = 40 with sigma_R estimated at +27%); P1's own text says +9-18% at sigma_R 0.6 and about 3-5% at r >= 40 with sigma_R estimated: which is right, against which reference (full rank at sigma_R 0.6: B0 2.305e6; estimated: 2.261e6)?
   * the **WCPO reduced-rank B0 range 670-906k** (P1 states 706-906k in one place, and its table includes spl r = 40 at 670k);
   * the use of **`fit-wcpo-ar5-040-fixed-sc`** from `p1-reduced-rank/output/fit-table.csv` (not in P1's results tables): what it contains, whether it converged, and whether the document uses it correctly.
5. **Fable's flagged inference** that a deviation fixed at 0 needs bias adjustment b = 0 in every estimation mode: is it correct given opal's recruitment equation (`rec = BH(S) * exp(rdev - b * 0.5 * sigma_R^2)`, `R/recruitment.R`, upstream `dev` b69f483b) and the study's by-mode rule (Methot-Taylor b_y = 1 - SE^2/sigma_R^2 for penalised fits; b = 1 for Laplace and MCMC)? State the reasoning (mean-unbiasedness of a deviation that is not estimated, SE = sigma_R at the prior) and whether the document's wording is right.
6. **The reconciled recommendation** (what goes into stage 1a / 0.2.x now, what stage 1b builds, and in what order): is each item supported by the evidence cited, and does any item contradict a measured result or a stated caveat (e.g. compression on vs off by formulation; the window rule addresses poor information, not WCPO's convergence; the state-space claim rests on a prototype without opal's known-catch harvest rate; P1's build effort is an estimate)?
7. **Figure paths** listed in the document exist on the branches named.

## Output

Branch `claude/opal-engine-study-fact-check` (from `claude/opal-engine-study-final`), file `orchestration/opal-engine-study/f-fact-check/review.md`:
* a numbered list of **corrections**, each with: the document's text (section and a short quote), what the source says (branch, path, and the value), the corrected text, and a severity (error that changes a conclusion / wrong number / missing label or condition / wording);
* a short list of claims checked and confirmed for the four specific items (3 departures and the b = 0 inference);
* anything you could not check, and why.
Keep any recomputation in `f-fact-check/snippets/` (small R scripts and their output). Budget about 1.5 h; commit and push as you go.

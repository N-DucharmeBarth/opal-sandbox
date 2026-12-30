# Review of part B2 of #301: fitting on the new engine

Code: fork branch `tmp-301-fits` at the SHA given in your message, against `origin/301-curves-by-partition` (103bd2cf), worktree `/home/user/opal-301f` (read only: copy or clone it into your scratch folder to change anything). Texts: `prs/301-fits/{brief,notes,pr-draft}.md`, `prs/301-object-workflow/design.md`, opal's `dev/ENGINE-SPEC.md` (R7-R9, R25-R35, R53, sections 5-7) and `dev/DESIGN.md` sections 5-8. Report only: change no opal code, push nothing.

Two reviews run side by side on the same head and do not read each other's report. Take `notes.md` as claims to test, not as facts. Run what you conclude; mark what you only read.

## Both
1. **Is a fit right?** Objective, gradient, estimates, standard errors, the Laplace fit and the values at its modes, by a calculation of your own on a small model.
2. **Default engine unchanged** (0.2.0 path): results, messages, errors, objects written and read.
3. **Checks** (`opal_check()`, `opal_diagnose()`, start diagnosis): find a bad fit that passes, or a sound one that fails. The rules now read one list for both engines.
4. **Spec tests changed after the code** (`-fit`, `-check`, `-update`, `-order`; rulings in `notes.md`): is each correction right, and does the test still catch what it was written for?
5. **Messages** in plain words, with a call that works when it is copied.

## Usual reviewer (report `review.md`)
Every changed line; the brief and ENGINE-SPEC point by point; help, spec text, NEWS text; tests, with mistakes on purpose of your own; attachment and phases; compression on and off; settings put back; R 4.5 reading of saved fits.

## Fable reviewer (report `review-design-and-break.md`)
* **Break it**: partitions (two sexes, more than one curve), one step, one age, no catch, no index, a fleet with no fish, shared and fixed deviations, all fixed, random effects with phases, attachments of the wrong `opt`, objects changed by hand after the build, interrupted fits, saved and reloaded fits.
* **Design**: does this block or make harder B3 (estimates, compare), C (profiles, grids, MCMC), D (old models), #302-#305, #308, #310-#312, #314, #361, areas and tags? Say where a second engine path was made that should be one.
* The two minima of EPO bigeye O2 and the `wcpo_bet` end points: is parameter order really all there is to it?

## Report
Blocking, should fix, nits; each with how to reproduce it, what it does to a result, and a suggested fix. Then what you confirmed, and what you did not check. Heavy R runs: at most one at a time each (three on this machine in all).

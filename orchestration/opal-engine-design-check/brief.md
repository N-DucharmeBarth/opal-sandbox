# Design check of the whole new engine against opal's design plan (brief)

Asked for by the user on 2026-12-28: *does the structure of the new engine fit the overall design plan, and does it block anything?* With small prototypes where they help, documented so that they can inform later development.

**You report and write prototypes; you change nothing in opal.** Never write to `N-DucharmeBarth-NOAA/opal` or push anywhere, never commit. Write only in this folder (`/home/user/opal-sandbox/orchestration/opal-engine-design-check/`) and in the scratch folder.

## The code

`/home/user/opal-301merge` (001a894f, read only): opal's `dev` with #417, plus part B1 of #301, the object on the new engine, as at 2a8dac7d. Installed in `/opt/lib301merge`. Small fixes to B1 are being made elsewhere; they do not touch the structure. The new engine is `R/engine-*.R`, `R/opal-object-v7.R`, `R/opal-gate.R`, the forms in `R/opal-forms*.R` or where they are registered, and what `opal_setup()` calls to make its inputs.

## Read first

1. `dev/DESIGN.md` in full: above all 2 (goals), 3 (what each case study needs), 5 (target architecture), 6 (invariants), **7 (what must stay possible)**, 8.1 and 8.2 (stages and requirements outside them), 9, 11.
2. `dev/ENGINE-SPEC.md` in full; 13.2 has the open questions that are known. `dev/CONFIG-SPEC.md` for the tables a feature would be written in.
3. The code, in full. Then `../opal-stage-1b-2/prs/301-object-workflow/design.md` for the parts of #301 still to come.
4. What was prototyped before, so that nothing is done twice: `../opal-stage-1b/prototypes/engine-loop/`, `../opal-engine-study/` (`engine-study-final.md`, `stage-1b-notes.md`, `phase3/`, `p2-state-space/`).

Judge the code that is there, not what the documents say of it. Where they disagree, that is a finding.

## Part 1: item by item

One table with a row for **every** item of DESIGN section 7, every stage 2 to 11b of 8.1, and every item of 8.2 that touches the engine, its inputs or the object. For each:

* **Verdict:** *ready* (works by adding rows to tables), *addition* (new code beside the old: a function, a column, a form), *change* (existing functions or signatures have to change; say which and how many places), *rebuild* (a structure has to be undone), or *cannot say* (and what would settle it).
* The evidence: `file:line`, or the prototype.
* What it would break: stored objects and the contract (v7 is meant to be one change; additions should not need another structure), results of today's models, public return shapes.
* If it is cheaper now than later: what, how large, and why. Else say that it can wait.

Look for what is assumed without being said: one partition, one biology, one curve per fleet, one pool, one key per step, a vector where a matrix by partition will be needed, a name or order that cannot carry a sex or an area, constants made once at setup, code that finds a thing by its position, functions outside the engine that will read its output (`get_*()`, plots, residuals, projections, reference points).

Then the questions that go across items:

* The invariants of section 6: does the code keep each?
* Combinations, which are where structures fail: two sexes **and** two areas **and** seasons; estimated movement with random effects; continuous F with compositions and the cap; a projection from a supplied state with versions and deviations going on.
* Cost: what grows with the number of partitions, events and fleets, in taping time, memory and evaluation; anything that grows faster than it has to (sparsity of the Hessian, dense products with the key).
* Can a scientist who knows R add a process (R51)? Where would they get lost?
* Is the engine more general, or more complicated, than the plan needs? Say also what could go.

## Part 2: prototypes

Where a verdict cannot be reached with certainty by reading, or where a prototype would show the later author the way, build a small one. You choose; likely candidates, in order of their worth to the plan:

1. **Two sexes** (growth and M by sex, spawning from females, joint sex-by-length compositions, selectivity of one sex relative to the other). Blue shark needs it in April 2027.
2. **Two areas with movement and a recruitment split**, fleets in one area each, and what the harvest cap then does.
3. **Several catch pulses and observations inside a step** at their own fractions.
4. **A projection that advances one step from a supplied state and returns it**, for closed-loop MSE: equal to the engine run through in one go.
5. **Continuous F** behind the removal's existing interface.
6. A **catch with observation error**, a **conditional age-at-length** likelihood, a survival deviation as a random effect, or another item that you find doubtful.

Rules for prototypes:

* Smallest that answers the question. Four good ones are worth more than eight shallow ones. State the question first and stop when it is answered.
* Use opal's own functions and hand-made or edited `inputs` as far as they go; copy and change a function only where opal's does not allow it. **The list of what had to be copied or changed is the main result**: it is the measure of how much the structure has to give.
* Check that it is right, not only that it runs: two identical sexes, or two areas with full mixing, give the one-partition model; numbers are conserved; a gradient agrees with finite differences; a hand-worked value; a known limit.
* Simulated or bundled data only. Say what is simplified.

Each prototype has its own folder, `prototypes/<nn>-<topic>/`: `run.R` (runs from start to end with `Rscript --no-init-file run.R`, library path as a variable at the top, a minute or two, stops when a check fails; base R, RTMB and opal only), a results file where useful, and a `README.md` of at most a page: question; what it shows; what of opal it uses unchanged; what it had to copy or change, with `file:line`; checks and their numbers; advice to the author of that stage; what it does not show; opal commit. Credit methods or code taken from elsewhere with the source. `README.md` of this folder lists them, by stage and issue.

Write a prototype for a reader in a year who does not know this conversation. It is a sketch and not code for opal: say so at the top.

## Machine

`export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1`; `Rscript --no-init-file`, from `/tmp` or the scratch folder; `library(opal, lib.loc = "/opt/lib301merge")` (`/opt/renv46` holds an old opal). At most two R processes at a time, 5 GB together: other work is running. Scratch: `/tmp/claude-0/s/001378285473/scratchpad/design-check/`. Work saved in this folder survives you; write the table and each prototype's README as you go, not at the end.

## Report

`report.md`, for the project lead, a stock assessment scientist, in plain words:

1. The answer in five lines or fewer: does the structure fit the plan, does it block anything.
2. What should change **now**, before #301 goes on, ranked; each with its size, what it saves, and what happens if it waits. None is a good answer if it is true.
3. What can wait, but the author of a later stage has to know: by stage, one or two lines each.
4. The table of part 1.
5. Decisions for the project lead: the choice, the options, what each changes in results, accuracy, speed and cost, your recommendation.
6. Where DESIGN or ENGINE-SPEC is wrong, silent or no longer agrees with the code.
7. What you did not look at, and what you are not sure of.

Separate what you ran from what you read and from what you think. No names of models or tools in any file. To me: at most 25 lines, worst first.

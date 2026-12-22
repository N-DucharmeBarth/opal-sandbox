# Milestone 1 handover review, part 2: the reconciled stage 1b plan

Reviewer session, 2026-12-20. Inputs: the engine report
(`engine-study-plan.md`, `claude/opal-engine-study-plan` a1e266d), the engine
study's `HANDOVER.md` and phase 3 contract (`phase3/README.md`), the #320
replication summary, `stage-1b-issues.md`, and part 1 of this review.

Two limits on the inputs. The issue snapshot holds message 1 of 3 (titles,
labels, milestones); the messages with the issue bodies did not arrive. I
read the bodies from the stage 1b orchestrator's drafts
(`orchestration/opal-stage-1b/issue-draft-*.md` and `STATUS.md` on
`claude/opal-stage-1b-orchestrator`, e4435f3), which are what was posted on
2026-12-15. Messages 2 and 3 arrived later the same day (now in
`stage-1b-issues.md`, the first 25 lines or so of each body) and the issue
comments were checked against them: the posted bodies match the drafts,
except that #303 has gained post-fit reporting, which relies on a
configuration hash stored with the fit. And nothing here
was run: this part is a reading of results, not a measurement.

Companion files: `design-amendments.md`, `issue-drafts-part2.md` (four new
issues and the comments that extend existing ones), `proposed-refreshes.md`
(the #340 comment and a comment for #351).

## 1. Summary

* The two streams fit together with no change of architecture. The interface
  stream's issues #296-#301 already plan what the engine study prototyped:
  an event table built in R (#298), a walk over it (#299), likelihoods keyed
  by observation record (#300). Phase 3's operator walk is that design, built
  and measured. The work is to write five rules from phase 3 into the
  specification (#296) before code starts, and to add three pieces to the
  chain: the cap (#351), the recruitment deviation map, and the build
  purpose.
* Most of the 23 work-plan items extend an existing issue; four need a new
  one or an unposted draft; the rest are later or need none (section 2).
* Four gaps have no issue in either stream: the deviation map with its
  window (items 14, 3), simulation and the build purpose at the interface
  (items 2, 11; part 1 finding 8), the age of the first age class (part 1
  finding 7), and the stored configuration, which #293 and #309 rely on but
  no issue builds (part 1 finding 1; an amendment to #301).
* One correction to part 1: its finding 3 (setup builds no derived tables)
  was marked new against the milestone 1 notes. It is the subject of #296
  and #298. What remains of it is the order (first) and the test set.
* Three real conflicts, each with a resolution (section 4): batched
  observation products and centred catchability against the row-local rule;
  #308's seasonal import as written against ages in steps; and three
  "now" items that patch the engine #309 deletes.
* To keep 1b lean I would move out: cubic splines (#305), the old-engine
  versions of the zero-cell skip and the lean multinomial, user-facing
  Baranov, MCMC without bounds and the prior machinery, the state-space
  mode, and #314 as written (section 5).
* The date is the risk. The chain #296 to #309 already ends on 2027-02-23
  against a milestone due 02-26; the cap, the map and the build purpose add
  to the critical path. Section 6 gives an order that keeps them off it
  where possible.

## 2. Where each work-plan item goes

Issue numbers are upstream opal. "Extends" means a comment on the issue
(texts in `issue-drafts-part2.md`); "new" means a new issue.

| # | Item | Goes to | Action | When |
|---|---|---|---|---|
| 1 | Attach retry from the fitted modes | #350 (branch ready) | none | now, milestone 1 |
| 2 | Simulation with random deviations | draft 35 (bug, old engine) and new issue N2 (interface, new engine) | post draft 35; new N2 | bug now; N2 after #301 |
| 3 | Bias adjustment by estimation mode | drafts 2 and 6; the engine part belongs to the deviation map (N1) | post both; split as section 4.5 says | helper and default now; mode rule with v7 |
| 4 | Zero-count cells skipped | #300 | extends; do not build in the 0.2.0 engine | with #300 |
| 5 | Fast Laplace driver | #340 Part A | refresh the comment (`proposed-refreshes.md`) | now, after #281 |
| 6 | Fast standard errors | #340 Part A; reuse in #314 | extends #314 | with 5 |
| 7 | Identifiability diagnostic | #340 Part A | none | with 5 |
| 8 | MCMC without optimiser bounds | draft 4 | post; schedule after the cap | after #301 |
| 9 | Priors or fixing of flat selectivity | none (model set-up) | a setup message is already in #347's family | n/a |
| 10 | Tape-lean likelihoods and loop | #299, #300 | extends both | with them |
| 11 | Build-purpose argument | #296 (rule), #300 (tape builder), #301 (objects), #312 (OSA) | extends; the interface side is N2 | with them |
| 12 | Operator walk over an event schedule | #296, #298, #299 | extends: five contract rules | first |
| 13 | Catch equation with a cap that caps | #351 | add to the 1b milestone; build in #299; bound in #298 | with #299 |
| 14 | Recruitment deviation map | new issue N1 (the window is N1b) | new | after #300 |
| 22 | Reported quantities in the reference tests | #307, #299, #300 | extends | with #307 |
| 23 | Baranov beside the Pope-type rule | #299 (the interval-owning removal, test only) | extends; user-facing stays stage 10 | with #299 |
| 15 | Composition floor in proportion units | #352 | add to the 1b milestone, after #300, under the default preset | before #309 |
| 16 | Prior machinery | draft 7 | post; after 1b | later |
| 17 | Smooth reduced-rank bases | none yet | further maps in N1's design | later |
| 18 | MFCL-style polynomial recruitment | none yet | with the MFCL converter | later |
| 19 | State-space mode | none yet | two rules into #296 only | later |
| 20 | Parallel inner-Hessian columns | none | n/a | later |
| 21 | Another back end | none | n/a | later |

Part 1 findings against the same list:

| Finding | Goes to |
|---|---|
| 1 Object does not hold its configuration | #301 (amendment: it is assumed by #293 and #309, built by none) |
| 2 Seasons within a step | #308, with the correction of section 4.2 |
| 3 Derived tables | #296, #298 (already planned) |
| 4 Non-finite start | #347 (message), #351 (cause) |
| 5, 6 Names and estimates after the fit | #348; then #311 and #312 read names from the configuration |
| 7 First age class at age 0 | new issue N3 (epo-bet needed the same shift in #320) |
| 8 Simulation at the interface | new issue N2 |
| 9 Several samples per step | #347 (message); lifted by #300's one record per sample |
| 10 Step a deviation belongs to | #347 (`years =`); the meaning in N1 |
| 11 Growth at age, K multipliers | not in 1b (stage 8); a `biology()` argument can ride #297 |
| 12-17 | later, with the 1b verbs review |

## 3. What phase 3 adds to the specification (#296)

These are rules for `dev/ENGINE-SPEC.md`. Each came out of a failure or a
measurement in phase 3 and costs nothing to adopt before code exists.

1. **A removal says whether it is instantaneous or owns an interval.** If
   it owns the interval to the next event it applies that interval's
   natural mortality and the walk skips the survival step, for the fished
   numbers only: the unfished numbers always get the survival step. The
   tables already carry this: `timing.fraction_end` is NA for a pulse and
   set for an interval. No table change.
2. **The terminal state is an explicit record.** Reports and projections
   (#310) read it.
3. **Tape-lean outputs are the walk's own taping mode**, not an option read
   elsewhere. While taping the walk keeps only what the objective and the
   reported series need; the full arrays come from the numeric pass.
4. **Observation operators have a row-local reference form.** One
   observation's prediction reads its own step's state and nothing else.
   Batched forms (one product per fleet) are optimisations of it, used when
   the state is deterministic and tested equal to it (section 4.1).
5. **The working state is one step, with a slot for a per-step random
   effect.** Unused in 1b. It is what lets a state-space mode be added
   without rewriting the operators.
6. **Constants derived from the parameter map are recomputed whenever the
   map changes** (a phase 3 fit harness silently held sigma_R at 0.6).
7. **The build purpose is an argument of the runtime builder**:
   estimation, or the full likelihood for OSA and simulation. It carries
   the zero-cell skip and the lean forms. Hessian compression is a
   per-build setting, not global state.
8. **Reference tests compare reported quantities**, the unfished
   trajectory and both depletions included, between each optimised form and
   its plain form and against 0.2.1 (item 22).

Also for #296, from part 1 and the replication: the object stores its
configuration tables (finding 1); what `min_age` means and how it is set
(finding 7, N3); which step a recruitment deviation belongs to (finding 10,
N1); and the list of numerical changes that ride the v7 bump together
(section 4.4).

## 4. Conflicts and how to resolve them

### 4.1 Batched observations and centred catchability against the row-local rule

The stage 1b prototype P1 found that evaluating each composition at its own
event costs 1.5-1.7 times the gradient time, so #293 and #300 specify
batched evaluation after the walk, per fleet. The lean multinomial (item 10)
is one matrix product per fishery. Phase 3 found that exactly these forms,
and the index likelihood's centring on the mean of its predictions, make the
inner Hessian dense under random states (235,676 nonzeros against 38,108 at
32 steps).

Resolution: both stand, in layers. The specification defines each
observation by its row-local form. The batched and lean forms are the
default taping of a deterministic state, each tested equal to the row-local
form (principle 2 already asks for this). A later state-space mode uses the
row-local forms and refuses `catchability_unit = "centred"`. Nothing changes
in the 1b tasks; #300's acceptance gains the equality test.

### 4.2 #308 as written against ages in steps

#308 imports 0.2.0's seasonal models as "a calendar with `dt = 1 /
n_season`, catch at the season starts (fraction `(s - 1) / n_season`)". The
two halves disagree. With `dt = 1 / n_season` every event is at fraction 0
and, in the new design, age classes are counted in steps: a four-season
model becomes a quarterly-age model. 0.2.0's seasonal models age and recruit
once a year (the sandbox's albacore O1/O2 and swordfish phase D: annual
ages, four seasons). The faithful mapping is `dt = 1` with one catch pulse
per season at fraction `(s - 1) / n_season`, natural mortality over the
gaps, and season-dated observations at those fractions with start-of-year
biology. P1's two-season Opakapaka variant ran exactly on the event walk, so
the engine does this.

Resolution: #296 states the mapping as `dt = 1` with pulses at the season
fractions; #308 is reworded; #299's acceptance names the two-season variant
(it names only the `dt = 1/4` test today); setup lifts `stage_catch_timing`
and `stage_observation_timing` for equal-season fractions only. This also
closes part 1's finding 2 for verb-built models: the 11 albacore and 2
swordfish fits #320 listed as out of scope become reachable when #308
lands. It does not bring forward stage 6 (data-driven fractions, biology at
the pulse time).

### 4.3 "Now" items that patch the engine #309 deletes

Items 4 (zero-cell skip), 10 (the lean multinomial as a 0.2.x candidate)
and 13 (a cap) change `opal_model()`, `do_dynamics()` and the likelihood
code. #293 decided that this code is removed in 1b. Built now, each needs
the build-purpose switch in the old engine as well, and all of it is
written twice.

Resolution: the 0.2.0 engine takes bug fixes only. Items 4, 10, 11 and 13
are built once, in #299 and #300. Draft 5 (zero-count cells) is posted
against the 1b milestone as an extension of #300, not as a 0.2.x change.
The exception is draft 35 (simulation fails with random deviations): it is
a bug, small, and #340 Part A's reference fits and any self-test need it
before the swap. Fit-level items (1, 5, 6, 7) do not touch the engine and
carry over; they should land after #281, which edits the same files.

The cost: WCPO bigeye keeps its 3.5 M-line tape until #300. The engine
report already concludes that WCPO's problem is identifiability, not tape
size, so this defers no result.

### 4.4 One contract bump, several numerical changes

These change numbers and are spread over issues with no stated order: the
deviation map (the random-effect vector changes name and length, item 14),
bias adjustment by mode (random-effect fits of the four ramped models move
B0 by 2-9%, item 3), the composition floor (#352), uncentred catchability
(#302, `config_format`), and length-grid tails (#304, default preset).
#309 regenerates every stored fit and bundled object.

Resolution: all five land before #309, so stored fits are regenerated once,
under v7, with one NEWS section. #309's dependency list gains N1, #352 and
the bias-adjustment issue. Under the legacy preset each keeps 0.2.0's
behaviour where the golden test needs it (identity map, number-unit floor,
centred q, renormalised tails); only bias adjustment by mode changes legacy
random-effect fits, and that is the point of it.

### 4.5 Bias adjustment: now, or with v7

The engine report puts item 3 under "now". Part of it is safe now: the
Methot-Taylor helper for penalised fits (opt-in) and the aligned default of
`init_bias_adj_a` (draft 6; no current model is affected). The mode rule
(random-effect and MCMC fits reset a ramp to b = 1) changes what a v6
model gives on refit, which invariant 5 treats as a numerical change.

Resolution: helper, default and a warning now; the reset with v7, computed
from the deviation map (sigma_R^2 diag(M M'), 0 for a deviation fixed at
0), in N1. #340 Part A's reference fits set b = 1 by hand and say so. This
is a recommendation for the project lead: if the reference fits matter more
than the protocol, the reset can go in 0.2.4 with a NEWS entry.

### 4.6 #314 against the fast standard errors

#314 polishes random-effect fits with Newton steps on a finite-difference
Hessian of the marginal gradient: about twice the number of fixed effects
in gradient calls per step. On io-yft that is 106 calls at 14-36 s each,
25 to 60 minutes per step (my arithmetic from the report's timings, not a
measurement). Item 6 builds the marginal Hessian of the fixed effects from
the joint Hessian by a Schur complement in about 2 minutes, with a
two-gradient correction for variance parameters. Phase 3 also reports that
no Laplace fit reached a gradient below 1e-3 and that one Newton step did
not remove a remaining 5.6e-3.

Resolution: #314 waits for items 5-7 and takes its Hessian from item 6;
finite differences stay as the fallback and the check. Whether Newton steps
help on these flat objectives is then cheap to find out. Off the critical
path either way.

### 4.7 The prototype's fixed step against the schedule-driven walk

The phase 3 contract base hard-codes the order within a step (fishing at
the step start, ageing at the end of the last season, recruitment at season
1) and reads R options at build time. Its operator walk (section 4.3 of the
report) is driven by a schedule table and is the form to keep.

Resolution: #298's event table is the contract; the walk in #299 takes its
schedule from `setup$engine_inputs` and reads no options. The operator
functions (3-14 lines each) and the tests carry over; the hooks into
`do_dynamics()` do not. The prototype branches are throwaway, as the
handover says.

### 4.8 State without a time dimension against random states

No conflict, as the report's section 4.4 argues: "no time dimension" is a
property of the operator's working state. Under state-space the history is
in the parameter vector and each state operator reads one row. DESIGN §5.1
needs one sentence (amendment 1).

### 4.9 Continuous F as the planned default

DESIGN §5.6 and §9 give continuous F three Newton steps ("match the
converged catch to machine precision in the prototype") and name it the
planned default, with "the lowest cost per effective sample of the methods
tested". Phase 3, in opal: a relative catch residual below 1e-8 takes 4
steps on Opakapaka, 6 on io-yft and about 8 on WCPO (estimated); the inner
Hessian costs 5.1 times the Pope-type loop's; a Laplace fit on io-yft
stopped unconverged at 45 minutes. Penalised fits are fine (27 s against
18 s).

Resolution: none needed in 1b, where `"harvest_rate"` is the only method.
The Newton-step count becomes a per-model check, not a constant, and "the
planned default" becomes a question for stage 10 with the Laplace cost
stated (amendment 5). The blue shark comparison is a penalised fit against
SS3's hybrid F, which this does not threaten.

### 4.10 Names

The engine report's "Pope-type catch" is DESIGN's `"harvest_rate"` (rates
solved from known catch, applied at one instant); DESIGN's `"pope"` is a
different thing (pulses at the catch-weighted month, stage 6). "Baranov" is
DESIGN's `"continuous"`. Issue texts drawn from the report should use the
setting names.

### 4.11 Bounds, priors and the default preset

Item 8 removes optimiser bounds from MCMC and requires a proper prior on
every sampled parameter. The default preset writes priors centred on
starting values derived from the data being fitted (CONFIG-SPEC 5.9; part 1
finding 13; the usability review moved depletion from 0.301 to 0.288 by
re-centring them). A prior located by the data is not a prior for Bayesian
inference, and item 16's prior pushforward would be a pushforward of the
data.

Resolution: for penalised and Laplace fits the default priors stay as weak
regularisers. `opal_mcmc()` distinguishes priors of origin `"default"` or
`"data"` from priors the user set, and says which sampled parameters carry
the former. The default-prior review the IO yellowfin article promises
decides whether location priors should be centred on data-free values
(amendment 6). Not 1b work.

## 5. What can wait or be cut

Lean 1b is: specification, registry, harness, setup inputs, engine core
with the cap, likelihoods with the build purpose, object workflow with the
stored configuration, the ports, the deviation map at per-step and
per-year, removal of the old engine, validation.

| Candidate | Why it can leave 1b | Cost of leaving |
|---|---|---|
| #305 cubic-spline selectivity | Its stated reason for being in 1b is to exercise slot counts set by option rows; #297's acceptance already registers a toy form that does. DESIGN §8.2 places splines after April | Blue shark does not need it by April; IOTC yellowfin later |
| Items 4 and 10 in the 0.2.0 engine | Written twice (section 4.3) | WCPO tape unchanged until #300 |
| Item 23 as a user-facing method | `"continuous"` is stage 10 with an April prototype; 1b keeps only the interval-owning removal, tested with the prototype's Baranov operator | none before stage 10 |
| Item 8 (MCMC without bounds), item 16 (prior machinery) | Unbounded draws give NaN until the cap exists; not needed for the April comparison | Bayesian demonstrations use io-yft as the report ran it (4 chains, maximum R-hat 1.042) |
| Item 19 state-space mode, 17, 18, 20, 21 | Gated in the engine report itself | none at 300-400 steps |
| #314 as written | Section 4.6 | random-effect fits stay at gradients of 1e-3 to 1e-2 |
| #316 setup hardening | Independent of the engine; any time | none |
| #304 length-grid tails | Small and independent; keep only because it is a numerical change best bundled with v7 | if cut, a second regeneration later |
| The window (N1b) beyond "fixed at 0 or tied by hand" | The parameters table already expresses both; the rule that chooses the window was found but the treatments were not compared | users fix terminal deviations by hand, as SS3 users do |

I would not cut the per-year map from N1. It is the one engine result that
changes what a user can fit (WCPO reaches a stopping point with sigma_R
estimated), it is `recruitment(deviations = "per_year")`, which the tables
already hold, and it is what the albacore quarterly variant in part 1
needed.

## 6. Recommended sequence

Existing dates are the stage 1b orchestrator's revised schedule. Changes
are marked.

**Now, to close milestone 1** (no engine code): #350, #347, #348 (branches
ready), #349, draft 36, draft 35, draft 6. Then #281, and after it #340
Part A with items 5-7. Post drafts 2, 4, 5, 7 with the milestones of
section 2.

**Step 1, contract** (12-21 to 01-08): #296 with the rules of section 3;
in parallel #297, #307 (with reported quantities), N3 (`min_age`; decide
before #298 builds age-indexed inputs). #293-#295 close with #296.

**Step 2, engine** (01-11 to 02-03):
1. #298: events with interval ownership, versions, biology, observation
   records, the deviation map matrix M (identity in this issue), the cap's
   per-fishery bound. Tests include the two-season variant and the two
   part 1 case-study configurations.
2. #299: the walk, with the scalar cap (#351) and the terminal record;
   test-only Baranov removal.
3. #300: plain reference forms, then lean forms, zero-cell skip and the
   build purpose; golden tests.

**Step 3, around the engine** (02-01 to 02-19): #301 (stored
configuration, purpose and compression per build), then in parallel:
* N1 deviation map (per year; fixed and tied rows; bias adjustment from the
  map) and N1b the window helper, if kept;
* #352, #302, #304, #308 (reworded);
* #311, #312, #310, #303; N2 (simulation) with #312.

**Step 4, swap** (02-17 to 02-26): #309, depending also on N1, N2, #352
and OSA and simulation parity on the new engine (the user's invariant);
then #306. #340 is revisited after #309.

**Must precede the swap**: #307 with reported quantities; #340 Part A's
reference fits; #308; the ports (#310-#312); N2; the stored configuration;
the v7 bundle of section 4.4.

**Critical path added**: the cap (#299, small: the prototype is a few
dozen lines and exact when slack), the build purpose (#300), N1 before
#309. N1 is the one to watch: it needs #301 for random-effect fits and
must finish before #309 starts on 02-17. If the date slips, #305 and N1b
go first.

## 7. Open decisions for the project lead

1. Bias adjustment by mode: reset in 0.2.x, or with v7 (section 4.5)?
2. #305 out of 1b (section 5)?
3. Item 8 scheduled after the cap, not now (section 5)?
4. The penalty scale for infeasible catch (#351): the cap's form is
   settled, the scale is not; it decides whether unbounded MCMC is clean.
5. Which step a recruitment deviation is indexed by: the spawning step
   (today) or the step its recruits enter (N1).
6. Whether #308's seasonal mapping is `dt = 1` with pulses (section 4.2).

### Decisions (2026-12-20)

The project lead accepted all six, relayed by the orchestrator:

1. Bias adjustment: the helper, the `init_bias_adj_a` default and a warning
   now. The reset to b = 1 for random-effect and MCMC fits comes with v7,
   computed from the deviation map in N1. #340's reference fits set b = 1 by
   hand and say so.
2. #305 leaves stage 1b.
3. Item 8 (MCMC without bounds) is scheduled after the cap.
4. The penalty scale for infeasible catch is settled inside the #351 work,
   with an MCMC test as acceptance. No number is fixed now.
5. A recruitment deviation is indexed by its spawning step, as today and as
   in SS3 and MFCL. N1 states this.
6. #308 maps the old seasonal models as `dt = 1`, with catch pulses at
   `(s - 1) / n_season`.

Sections 4.2, 4.5 and 5 above are written as proposals; these decisions
confirm them. `issue-drafts-part2.md`, `proposed-refreshes.md` and
`design-amendments.md` carry the decided wording.

## 8. What I did not do

* No runs. Every number is quoted from the engine report or the
  replication summary; the one calculation of mine is marked.
* The upstream issue bodies were read only as the snapshot's first 25 lines
  or so each (see the top of this file).
* The phase 3 per-worker results and the fork branches were not read; the
  report's sections 2-4 and the contract were.

# Phase 3 E: operator-style event walk in opal (brief, 2026-12-20)

You are worker E of the opal engine study, phase 3. You report to the engine-study orchestrator (session_01DnfY2J5J6dvSoQcfPPtUSm); send the milestone-1 orchestrator (session_01DnfY2KFsN352tQp3kpf3R6) one line when done or blocked.

## Read first
* CLAUDE.md; opal `dev/DESIGN.md` on upstream dev: section 2 principle 2 (readability first, performance where measured) and section 5 (5.1 state, 5.2 steps and events, 5.3 operators, 5.8 code structure).
* The phase 3 interface contract: `orchestration/opal-engine-study/phase3/README.md` on sandbox branch `claude/opal-engine-study-p3k` (binding: options, slots, invariants, harnesses in `phase3/k/`).
* The base: fork branch `tmp-engine-proto` (d2306d9 or later) on N-DucharmeBarth/opal (add_repo with push). Workers A (state, `R/proto-state.R`), B (catch and cap, `R/proto-catch.R`) and C (lean likelihoods, `R/proto-lik.R`, `R/proto-sel.R`) run in parallel; do not edit their files.

## Task
Add a third dynamics option, `opal.proto.dyn = "ops"`: a schedule-driven operator walk in the style of DESIGN 5.2-5.3 and 5.8, in your own new file `R/proto-ops.R` (and `R/proto-ops-*.R`). Register the value in your own `.opal_proto_values_ops()` (ask the engine-study orchestrator if `dyn`'s value list needs a one-line hook; do not edit `R/proto-dynamics.R` except through a hook K/D adds).
1. **Event schedule, built in plain R before taping** (a minimal derived-table builder): per step an ordered list of events with fractions in [0, 1): removal (catch) at the 0.2.0 fraction, records (observations, spawning output) at their timing, inflow (recruitment) at the year start, transition (ageing, plus group) at the year end; natural mortality applied as survival over each gap between events. Reproduce 0.2.0's sequence exactly as the default schedule.
2. **Operator walk**: the working state is one `N[age]` (partition axis of length one); no time-indexed numbers array on the tape (DESIGN 5.1): records write only what observations and reports need. Operators: survival (M over a gap), removal (calls B's slot 9 catch hook unchanged), inflow (calls A's slot 10 recruitment hook), transition (ageing), state at each step boundary (calls A's slot 11 hook), record (feeds C's slot 13 composition likelihood and the CPUE, spawning output). Reuse the contract's hooks with their signatures unchanged; if one does not fit the operator style, say exactly why and what signature would.
3. **Readability**: the walk must read like the model; plain form first; any optimisation keeps the plain form beside it (comment with the maths or a tested reference). No parameter-dependent branching; fixed iteration counts; parameter-free work in R before taping.

## Tests and measurements
* Options off = dev (the contract's identity harness) still passes.
* **Exactness**: with the default schedule, `dyn = "ops"` gives the same objective and gradient as `dyn = "walk"` (and dev) within 1e-10 relative on opakapaka, io_yft and opal_baseline (WCPO), with K's options on and off.
* **The schedule drives it**: a second schedule (catch at mid-step with M split around it) builds, runs, and changes predictions in the expected direction; report the objective change (not an identity test).
* Cost against `walk` and `lean` (tape lines, gradient, inner Hessian, memory) on io-yft and WCPO with `k/cost.R`; and whether dropping the time-indexed array changes tape or memory.
* With A, B and C not yet merged, test the hook calls with the base's reference hooks; D will run the merged matrix including `ops`.

## Output and limits
Fork branch `tmp-engine-proto-e` (from `tmp-engine-proto`); sandbox branch `claude/opal-engine-study-p3e`, folder `orchestration/opal-engine-study/phase3/e/` (`results.md`: what was built, exactness, the second schedule, cost, readability: lines and a short excerpt of the walk, and any hook that did not fit). Push only your tmp-engine-proto-e branch to the fork; never the fork's dev or main; never upstream. Time box 4 h (fallback at about 2.5 h: the operator walk without the second schedule, stated). One R job at a time; record load averages.

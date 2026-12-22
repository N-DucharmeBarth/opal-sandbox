# opal roadmap

The planning view of [opal](https://github.com/N-DucharmeBarth-NOAA/opal), the RTMB stock-assessment framework. Detail lives in the issues. The design is in `dev/DESIGN.md` (goals, invariants, decisions in section 9, roadmap in section 8).

## Milestones

* **0.2.4 maintenance** (due 2026-12-31): fixes on the 0.2.x line. Simulation with random recruitment deviations, raw inputs of the WCPO bigeye model, a bias-adjustment helper, and messages where composition data or defaults need attention.
* **Configuration contract and stage 1a** (due 2027-01-15): the new interface on today's engine: `opal_data()`, `opal_config()`, the tables and verbs, `opal_setup()` and the legacy preset. What is left: fit outputs by name (#348) and repeating the case studies through the new interface (#320), which closes the milestone.
* **Stage 1b: new engine** (due 2027-02-26): the engine that walks through the events of each step, one function per likelihood, the harvest-rate cap, and contract v7. Specification in January, engine by the end of January, the 0.2.0 engine removed in February.

Next, before the April 2027 release freeze: event timing, spawning and settlement, and two sexes, at the scope the blue shark comparison needs (DESIGN section 8.3).

## Fields

* **Status**: Todo, In Progress, Done. In Progress means that someone is working on it now or its pull request is open.
* **Stage**: the design-document stage (1a, 1b, ..., maintenance).
* **Kind**: decision, work, docs, bug.
* **Start date / Target date**: planned working window, used by the Roadmap view. A plan, not a commitment.

## How it is kept

New opal issues are added automatically. Status and dates are set by scripts that the project lead runs when work starts or finishes. Decisions are recorded in `dev/DESIGN.md`, `dev/CONFIG-SPEC.md` and, for the new engine, `dev/ENGINE-SPEC.md`.

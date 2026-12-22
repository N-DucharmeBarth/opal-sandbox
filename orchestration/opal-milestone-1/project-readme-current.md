<!-- The "opal roadmap" project README (projects/1) as of 2026-12-17, pasted by the user. Basis for the end-of-wave update. -->
# opal roadmap

The planning view of [opal](https://github.com/N-DucharmeBarth-NOAA/opal), the
RTMB/TMB stock-assessment framework. Detail lives in the issues; the design
is in `dev/DESIGN.md` (goals, invariants, roadmap in section 8).

## Milestones

* **Configuration contract and stage 1a** (due 2027-02-26): settle the
  configuration contract (partition axis, v7 reservations, calendar defaults,
  Baranov scope), then build `opal_data()`, `opal_config()`, the calendar and
  configuration tables, the verbs, `opal_setup()` validation and the legacy
  preset on today's engine. Deliverable: a vignette that builds the IO
  yellowfin model from data with the new interface.
* **0.2.1 maintenance**: bug fixes and documentation on the 0.2.x line,
  independent of stage 1a. No due date.

## Fields

* **Status**: Todo, In Progress, Done.
* **Stage**: the design-document stage (1a, 1b, ..., maintenance).
* **Kind**: decision, work, docs, bug.
* **Start date / Target date**: planned working window, used by the Roadmap
  view. Milestone 1 dates follow the dependency order (decisions, then the
  specification, data, calendar, tables, setup and verbs, vignette) and are a
  plan, not a commitment; they move with the work.

## How it is kept

New opal issues are added automatically. Cards are moved and dates adjusted
by the project orchestrator when an issue changes state; the issues and the
milestone pages are the record of decisions.

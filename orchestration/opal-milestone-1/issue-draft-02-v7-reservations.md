Decision for milestone "Configuration contract and stage 1a" (dev/DESIGN.md §11, "Sequencing and contract").

## Decision (project lead, 2026-12-10)

**Partitions only.** v7 reserves sex, any number of areas, growth morph and natal origin as partition columns. The conditional age-at-length, covariate, tagging and genetic tables are not reserved; each is added later, with a contract bump if needed. The question of a firm stage for conditional age-at-length stays open. The options below are kept for the record.

## Question

What does the `opal_model_contract_v7` configuration and data schema reserve, so that adding these features later is not another contract bump?

## Context

* §9: the refactor's contract bump is v7 (stage 4). Invariant 5 (§6): saved fits from earlier contracts are detected and rebuilt, never silently reinterpreted, so every later schema change costs users a rebuild.
* §7 (data types to leave room for): conditional age-at-length, tag releases and recaptures, genetic samples for close-kin, environmental covariates, generalised size compositions with sample-size multipliers.
* §8.2: conditional age-at-length "after the April release; a data slot in the v7 contract (proposed)". §10: tagging and conditional age-at-length are out of scope for April but designed for.
* The 1a specification ({{W0}}) writes the table schemas, so the reservations must be known first. Depends on the partition-axis decision #{{D1}}.

## Items (reserve, or leave for a later bump?)

| Item | Design document | Proposal |
|---|---|---|
| Sex as a partition (`sex` column in partition groups) | §5.1, stage 11a | Reserve |
| Any number of areas (`area` column, movement table) | §7, stage 11b | Reserve |
| Conditional age-at-length data table | §8.2 "proposed" | Reserve the table (empty) |
| Tag releases and recaptures tables | §5.6 "two further `opal_data()` tables" | Reserve names only, schema later (tag model is an open question, §11) |
| Genetic samples (close-kin) | §7, §8.2 longer term | Reserve name only |
| Environmental covariates table | §5.7 "planned" | Reserve |
| Growth morph and natal origin | §5.1, §7 | Reserve as partition-group columns |

Also settle: does conditional age-at-length get a firm stage? §8.3's proposed sequencing puts it in July-September 2027.

## Acceptance

* Answer recorded in `dev/DESIGN.md` §9 (and §8.2/§8.3 for the conditional age-at-length stage) by a docs PR into `dev`; this issue closes with it.

## Design note

Directly implements §7's "data types to leave room for". A reservation is a schema entry that setup rejects with a message naming the stage that adds it (design principle 3), not a half-built feature.

# Decisions missing from CONFIG-SPEC.md (2026-12-22)

Found while drafting the DESIGN.md update; PRs 353 and 354 taken into account.

| Section | Gap | Where it is fixed |
| --- | --- | --- |
| 5.7, 5.9 | Says deviations are "one per settlement step"; PR 354's text calls spawning or settlement step a stage 1b question. Decided 2026-12-20: spawning step | PR 354's fix round |
| 5.12 | No `catchability_unit`; no exception for the legacy preset (#294) | #302 |
| 5.9 | No bias-adjustment rule by estimation mode | #359 (0.2.x part), #361 |
| 5.7, 5.9 | No rule for deviations fixed at 0 or tied, no window argument | #361, #362 |
| 5.9, App. A | No proper-prior rule for sampled parameters; App. A still says to bound logistic slopes | #365; App. A in a docs PR after 353 and 354 merge |
| 5.2 | Nothing on the harvest-rate cap; `min_age` listed without saying it cannot be set today | #351, #360 |
| 8 | No `dt = 1` mapping for imported seasonal models | #308 |
| 5.11 | No reporting after a fit | #303 |
| App. A | About 0.06 s per ADREPORTed value; measured: 10-17 s fixed plus about 2 ms per value | docs PR after 353 and 354 merge |
| 5.9 | `share` limited to one version, which conflicts with how `io_yft` uses it (#296 worker) | to check, same docs PR |

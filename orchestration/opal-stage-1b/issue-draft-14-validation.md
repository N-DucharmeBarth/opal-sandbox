Part of milestone "Stage 1b: new engine" (dev/DESIGN.md §8.1, principle 2, §12).

## Goal

Close stage 1b: show the new engine is correct and no slower on real models, and bring the documentation up to date.

## Scope

* Timing against 0.2.0 on the benchmark models (`benchmark.yaml` smoke and a full profile; tape size, gradient time, MakeADFun time, sdreport), through the harness #{{E5}} moves onto the new engine; a baseline refresh (`update_baseline`); a `Performance rationale:` line and the `performance-accepted` label if a timing change is deliberate.
* Sandbox case studies (io-yft, epo-bet, npo-swo, swpo-alb) rebuilt on the new engine through the legacy preset: objective, gradient, estimates and derived series equal to their stored fits, or within a stated tolerance with the reason. This repeats milestone 1's post-milestone case-study replication on the new engine, so it follows it. The sandbox's `check_opal_contract()` and opal pins (`OPAL_REF`, `renv.lock`, `tests.yaml`) learn the development contract label.
* Articles and README: what changed for users (configurations run on the new engine; v6 objects on the old one; `config_format` 2 and `catchability_unit`).
* DESIGN.md: §8.1 progress, §9 decisions from #{{B1}}, #{{B2}}, #{{B3}}, §11 updates; CONFIG-SPEC §9.5 rows lifted.
* NEWS entries collected from the stage 1b PR drafts (one release-prep PR).

Timing and case studies can start once #{{E5}} merges, alongside #{{E6}}-#{{E9}}; docs and NEWS after #{{E7}}.

## Acceptance

* Benchmark comparison posted on the PR; no unexplained regression.
* Case-study replication table committed in opal-sandbox and linked here.
* `R CMD check` and pkgdown clean.

## Dependencies

#{{E5}}, #{{E6}}, #{{E7}}, #{{E8}}, #{{E9}}; milestone 1's case-study replication.

## Design note

Principle 2 (measured performance); invariant 12 (documentation is factual: differences stated).

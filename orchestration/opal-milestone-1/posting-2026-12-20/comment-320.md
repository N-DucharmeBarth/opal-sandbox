# comment on #320

Replication summary across the sandbox case studies (2026-12-19). #320 stays open: the gaps below that belong to stage 1a become issues of the next stage 1a wave, which closes #320 and the milestone; seasons within a step stay out of scope (decision of 2026-12-18).


opal upstream `dev` 12864ad3 (0.2.3 plus stage 1a). One report per case study, each on its own sandbox branch `claude/opal-milestone-1-320-<case-study>`, folder `orchestration/opal-milestone-1/replication/<case-study>/` (scripts, tables, figures). Brief: `replication/brief.md`; scope comment on #320 (seasons within a step out of scope, user decision 2026-12-18).

## Result

Every stored opal fit that stage 1a can express replicates exactly through the new interface. Every fit it cannot express is a listed gap with the stage that adds it. No replication needed a workaround.

| Case study | Stored fits | Legacy round trip | Refit through `opal_setup()` | Verb-built configuration | OSA, simulated refit | Gaps |
| --- | --- | --- | --- | --- | --- | --- |
| io-yft (`f5e15f6`) | C2, `io_yft_age_sf_fit` | identical (inputs, objective, gradient) | stored optimum (diff 0 / 4e-12; derived <= 2e-13); check passes | C2: every likelihood term equal | yes / yes (internal level) | growth K multipliers, bias ramp rows by hand (1b, draft 28); one selectivity prior via an internal function |
| npo-swo (`0749fa4`) | 12 | O2, O2b (both sexes) identical; `min_age = 0` kept, objective unchanged | identical to legacy; O2b passes, O2 fails as stored (4 bounds) | B7 equal at stored estimates (2.5e-12); its own refit 1.6 higher from the default start (local minimum; bounds 0.02) | yes / yes | O1 family: S6 fixed external selectivity (stage 5); D, D-sexavg: seasons (out of scope) |
| epo-bet (`c3b94a9`) | O1, O2 | O2 identical | identical to legacy to the last digit from both stored starts (6169.818 jitter, 6180.923 default: the model's ridge); check fails as stored | equal at stored estimates (8e-8); needs a `growth_age_offset` row and a +0.25 yr age-0 shift (handover finding 7) | yes / yes | O1: fixed external selectivity (stage 5) |
| swpo-alb (`661982f`) | 15 | none in scope; annual M3 variant (optional, not stored) exact | annual variant identical | 1.33 units in the compositions: `lf_addtocomp` added in number units (#352) | yes / yes | 11 seasons (out of scope); 4 quarterly steps with annual recruitment (stage 7); O1 family also fixed external selectivity (stage 5) |
| simulations (`6017730`) | none (studies use their own RTMB model) | n/a | n/a | n/a | n/a | sim conventions match C2 to 1.6e-6 SSB once the bias correction matches (sims' -sigma^2/2 vs C2's ramp: up to 20% SSB); Pope mid-step (stage 6), Baranov (stage 10), mid-step biology (5-6) |

## Issues found

* #349: `opal_osa()` marks bins with no residual `include = TRUE` (io-yft).
* #352: `lf_addtocomp` is added in number units, so the composition likelihood depends on the catch units (swpo-alb). Documented in #347; fix in stage 1b.
* Sandbox only: `mfcl_to_opal()` dropped array dimensions at `n_season = 1` (fix `a2e296a` on the swpo-alb branch, needs a sandbox PR); the epo-bet converter stores the month within the quarter where the interface reads a calendar month (converter note; objective unaffected).

## Frictions met (already routed)

#347 (non-finite start, several samples per step, wrong setup messages, `years =`), #348 (fit outputs by engine position), handover findings 7 (age-0 first class) and 8 (no interface-level simulation), the data-derived default start reaching a local minimum (npo-swo), and opal's default bias adjustment of 1 on imported models that used none (swpo-alb: 14340 vs 5785 until set).

## Open for the milestone close

* The milestone's closing devlog entry summarises this (acceptance of #320).
* #320 can close when the user accepts this summary; the seasonal and stage 5/7 gaps are listed, not worked around (invariant 12).

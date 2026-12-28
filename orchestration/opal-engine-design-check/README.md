# Design check of the new engine (stage 1b) against the design plan

Does the structure of opal's new engine fit `dev/DESIGN.md`, and does it block a later
stage? Checked on opal `001a894f` (`dev` with #417 and part B1 of #301), 2026-12-28.

* `report.md`: the answer, what to change now, what later stages must know, the table by
  item of DESIGN sections 7, 8.1 and 8.2, decisions, and where the documents and the code
  disagree.
* `brief.md`: the task.
* `prototypes/`: five sketches that run on that commit. Each has a `run.R`
  (`Rscript --no-init-file run.R`, a few seconds, stops if a check fails), its results as
  CSV and a one-page `README.md`. They are sketches, not code for opal: each one's list of
  what it had to copy or change in opal is its main result.

| Prototype | Stage and issue | Question | Result in one line |
|---|---|---|---|
| `01-two-sexes` | 11a; 8.2 offset selectivity, joint sex-by-length samples | What changes for growth and M by sex, spawning from females, a female curve as an offset, joint samples? | Walk and removal unchanged; curves become `[age, partition]`, one composition function changes in two places, setup adds two small tables and the spawning shares |
| `02-two-areas` | 11b; ENGINE-SPEC 13.2 (cap per area) | Movement, recruits split by area, fleets in one area; the cap; the initial state | One new event kind; the initial state must be solved for coupled areas (opal's is off by up to 67% in the share by area); a removal event per area settles the cap without changing the engine |
| `03-events-in-step` | 5 and 6 | Pulses and observations inside a step with the biology of their time | Events at fractions already work; biology at the event's time is six expressions in one file plus setup; a sample over several pulses uses one key (wrong once biology differs) |
| `04-projection-step` | 2, #310; 8.2 closed-loop step | One step from a supplied state, inside and past the model's years | Works with no change, exact; a year past the end is rows in four tables; each call pays for the whole model (2 to 6 ms) |
| `05-continuous-f` | 10 (and 6) | Baranov catch behind the removal's interface | One new function and one line; R58 carries over; three Newton steps reach 1e-14; an observation inside the interval is refused, which is where the interface is too narrow |
| `06-selectivity-by-sex` | 11a; review of the rule "one curve at length per fishery for all sexes" (`opal-stage-1b-2/prs/301-curves-by-partition/`) | Can a common curve at length with a curve at age by sex stand in for the blue shark's curves at length by sex? | Not for both selectivity at age and lengths (females 0.4 to 7 cm too long; 18 log-likelihood units in one fishery); a scale by sex alone is worse; lengths alone cannot tell the two forms apart. Base R, 2 minutes, reads an extract of the Stock Synthesis report |

To run all: `for d in prototypes/*/; do (cd "$d" && Rscript --no-init-file run.R); done`
with `lib` at the top of each `run.R` set to a library that holds opal at the commit above.

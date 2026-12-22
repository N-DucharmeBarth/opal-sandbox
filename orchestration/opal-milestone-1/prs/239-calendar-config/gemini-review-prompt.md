You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-239 && cd opal-review-239
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 239-calendar-config
  git diff origin/dev...fork/239-calendar-config     # the change (2 commits, head a172abd, base 1295532)
  git checkout fork/239-calendar-config
Read the diff in full, plus dev/CONFIG-SPEC.md (§3.5, §4, §5.1-5.4, §5.13, §9) and dev/DESIGN.md (§5-7) as changed on the branch. If R is available, run devtools::test(filter = "opal-config|opal-data|plot-opal-data") and reproduce any claim you make.

What the PR does: issue #239, the model calendar and opal_config(). It adds R/opal-calendar.R and R/opal-config.R (the opal_config class, print(), a validator, the settings table, the calendar table, timing rows for catch and observations, zero-row slots for tables later PRs fill), changes opal_data()'s time-overlap check to calendar months and the season rule in plot.opal_data(), and writes the rules into the spec.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. A season whose months cross the year end is named by the calendar year it ends in: "year Y, season Dec-Feb" is December Y-1 to February Y; its midpoint is mid-January of Y.
2. A season must be consecutive months (circularly); otherwise opal_data() errors (data_seasons_noncontiguous).
3. A catch row whose months span a step or model-year boundary is split across steps by month share; each part's fraction is the midpoint of the row's months inside that step (Dec-Feb, quarterly from January: 1/3 in Q4 of Y-1 at f = 0.833, 2/3 in Q1 of Y at f = 1/3). Indices and compositions are not split: they go to the step containing their midpoint. Split rows per data row take precedence over fleet-and-step rows, then the step-NA row.
4. In stage 1a the timing rows written are f = 0 for catch and observations (the current engine); the data-driven fractions of rule 3 are computed and tested but become defaults only at stage 6.
5. first_year/last_year default to the model years covered by the data's months (a Dec-Feb row can add a year; message config_years_extended).
6. Classed conditions opal_<id> (R/conditions.R); every id is in spec §9 with its text.

Review areas (examples, not a checklist):
1. Bugs: edge cases (dt = 1, 0.5, 0.25, 1/12; year_start_month != 1; one fleet; no catch; seasons table absent; NA months; data at the first or last year; floating-point fractions and step lookup near boundaries).
2. Consistency: argument names, defaults, validation and error style vs opal_data() and opal_units(); the spec text vs the code (ids, messages, column meanings).
3. Downstream: plot.opal_data() and opal_data() behaviour changes; anything that relied on the old overlap check or season helpers.
4. Tests: each new test fails when the code it covers is reverted; no weakened assertions or leaks.
5. Forward compatibility (design questions, never blocking): hard-coded single sex/area/season; table layouts that later partitions, Pope or continuous F would break.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.

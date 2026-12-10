# Milestone 1 decisions: fit with the design, and SS3 comparison (2026-12-10)

SS3 statements marked (verify) are from memory and to be checked against
the SS3 3.30 manual before they go into DESIGN.md.

## The frame

opal's design (§5): a state N over age and partitions; time as steps of
constant dt walked by a loop; within each step an event list at fractions;
four operator types; mappings and versions-plus-map built in R; data in
calendar time, everything else configuration (tables, verbs as wrappers).
SS3: N indexed by time (year x season), area, "morph" g (sex x growth
pattern x birth season x platoon, flattened) and age in years; seasons of
stated month lengths; continuous mortality within a season, catch at
mid-season (Pope) or continuous (hybrid F).

| Decision | opal (decided / proposed) | SS3 3.30 | opal 0.2.0 | Design fit |
|---|---|---|---|---|
| D1 partition axis | open; proposal flat `N[age, p]`; prototype running | flat morph axis g (sex, growth pattern, birth season, platoon) plus a separate area dimension: a hybrid | no partitions | §7 population structure; §5.1 |
| Time in the state | loop over steps; state has no time dimension; history stored on request (prototype measures) | natage(t, area, g, age) stored for all t | `number_ysa[year, season, age]` | §5.2, §5.8 |
| D2 v7 reservations | partitions only (sex, areas, morph, natal origin) | one data file format with slots for CAAL, tagging, generalised size, morph comps, env data | - | §7 data types left to later bumps; invariant 5 |
| D3.1 resolution | fractions of dt, month midpoints, exact | real-valued month in data; timing fraction within the season, exact | season starts only | §5.2, invariant 8 |
| D3.2 model year | `year_start_month`; year named by its end | none; users relabel (EPO bigeye uses SS3 years as quarters) | none (MFCL converter handles month_1) | invariant 8 |
| D3.3 season-only data | default equal seasons from January, with message | seasons defined by month durations (always stated) | seasons are indices | principle 3 |
| D3.4 coarser data | equal split across steps, message, editable | catch must be given by season (user splits) (verify) | user splits | principle 3, invariant 10 |
| D3.5 finer data | one pulse per fishery and step at catch-weighted month; monthly pulses optional | catch summed to one value per fleet and season | one value per season | §5.6 catch, §7 time |
| D3.6 compositions | snapshot sel x N at observation time, lengths then; catch-weighted default where several pulses or continuous F | fishery comps from the season's catch (Baranov average) with mid-season size; surveys at their timing | start-of-season numbers and lengths | §5.6 observations (refined) |
| D3.7 ties | pulses at one fraction simultaneous; records before catch | under continuous Z no ties; Pope: all fleets at mid-season together (verify) | all fleets simultaneous at season start; indices before catch | invariant 2, 7 |
| D4 Baranov | continuous-F prototype by April; full at stage 10 | F_method 1 Pope, 2 F parameters, 3/4 hybrid (most assessments, blue shark) | harvest rate at season start | invariant 7, §9 |

## Notes per decision

D1. SS3 is itself a hybrid: biological groups on one flat axis, area as its
own dimension (movement acts along it). A third prototype form (flat groups
x separate area) would test that layout.

Time. SS3 stores the full time history; opal's §5.2/§5.8 design carries
only the current state and reports history when asked. The prototype's
S0/S1/S2 variants measure what that buys.

D2. SS3's single data format with optional sections is the model for
opal_data()'s optional tables; deferring the data reservations means each
new table is a contract bump (rebuild of saved fits), accepted.

D3. Closest to SS3 3.30 (real months, exact fractions, timing within the
step). Differences: opal's dt is constant and ages are in steps (§9), while
SS3 ages are annual within seasonal years; opal adds defaults with
messages where SS3 requires input; opal's Pope pulses can sit at each
fishery's own time, SS3's at mid-season for all.

D3.6. Equal to SS3 when the catch method is continuous (catch-weighted
default) and the observation is mid-step; the snapshot default is the
natural rule for a single pulse, where the two coincide.

D4. SS3 hybrid is the industry default and the blue shark model uses it,
so the April comparison will run opal with Pope pulses (or the prototype)
against SS3 hybrid; the stage 6 key test (pulses track Baranov) measures
that gap.

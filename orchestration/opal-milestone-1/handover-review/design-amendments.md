# Proposed amendments to `dev/DESIGN.md`

From the milestone 1 handover review, part 2 (2026-12-20), for the project
lead's review and then the end-of-wave DESIGN proposals pull request. Each
entry gives the section, the current text, the proposed text and the
evidence. Current text is quoted from `dev` 12864ad3. Evidence cites the
engine report (`engine-study-plan.md`, `claude/opal-engine-study-plan`
a1e266d; "report" below), part 1 of this review (`report-part1.md`) and the
#320 replication summary. Proposed text keeps the document's style: what
must stay true, not how it was found.

Part 1's section 4 lists text that is simply out of date (status line,
verb names, §4, §11's selectivity question). Those are not repeated here.

## 1. §5.1 State: one step, with room for a random state

**Current.** "The state has no time dimension. The numbers-at-age history is
built on request after the fit, in plain R from the stored state (sandbox
prototypes, December 2026: the tape and run time are identical for the
flat, separate-axis and age-only layouts, and keeping time out of the state
builds faster)."

**Proposed.** "The working state of the operators has no time dimension: it
is the numbers at age of one step, with a slot for a per-step random effect
that deterministic models leave empty. The numbers-at-age history is built
on request after the fit, in plain R (sandbox prototypes, December 2026:
the tape and run time are identical for the flat, separate-axis and
age-only layouts, and keeping time out of the state builds faster). In a
state-space model the history of numbers at age is the random effect: it
lives in the parameter vector, and each state operator reads one step of
it. Both modes use the same operators."

**Evidence.** Report §4.4: the state-space combinations under the operator
walk equal the hooked loop's within 3.4e-16 with the same Hessian nonzeros
(76,188 at 64 steps). Report §3.2: inner-Hessian nonzeros grow with
exponent 1.00 in the number of steps against 2.02 for the deterministic
state.

## 2. §5.4 Mappings: recruitment deviations as a linear map with a density

**Current.** "**Recruitment-deviation map.** Each settlement event points to
a deviation index, so deviations can be per event or per year."

**Proposed.** "**Recruitment-deviation map.** The deviation of each
settlement event is a linear map of a shorter or equal vector of estimated
deviations, `rdev = M z`, with M built in R from the configuration and a
density on z. Per step M is the identity; per year and per event it is an
indicator matrix; a deviation fixed at 0 is a zero row, and deviations tied
to a neighbour share a column (the window at the ends of the series, where
the data say little). Smooth bases are further choices of M. The bias
adjustment of each event follows from the map, `sigma_R^2 diag(M M')`, and
is 0 for a deviation fixed at 0. In a state-space model the recruits are
random states and the map is not used: a per-year structure then belongs on
the recruit states."

**Evidence.** Report item 14 and §4.1: the identity map is exact
(difference 0); the per-year map carried the WCPO bigeye fits to a stopping
point with sigma_R estimated, which no quarterly fit reached (§5.3). Report
§4.2: map and random states together left the map's parameters free with
zero gradient (a design overlap). Report §5.3: data curvature is below 1
only at the ends (the last 6 quarters on WCPO, 7 on io-yft by a count
rule). Report §5.7: b = 0 for a fixed deviation is from theory, not a fit;
the window treatments were not compared. Part 1 finding 10: the tables
already hold `recruitment.deviations` (`"per_step"`, `"per_year"`,
`"per_event"`), and `estimate = FALSE` and `share` on the deviation rows
express "fixed" and "tied" without a new column.

**Also, §9, a new row** (decided 2026-12-20). "A recruitment deviation is
indexed by its spawning step | As opal 0.2.0, SS3 and MULTIFAN-CL; the verbs
address it by year."

**Also.** §8.1 stage 7 ("L, the deviation map and `get_survivorship()`"):
the deviation map moves to stage 1b; L stays in stage 7.

## 3. §5.8 and §6: the build purpose, and OSA and simulation for every model

**Current.** §5.8 lists guidelines ending "Report large arrays only when
asked." §6 has twelve invariants; none mentions residuals or simulation.

**Proposed, §5.8, a new guideline.** "A runtime is built for a purpose:
estimation, or the full likelihood. Shortcuts that are exact for the
objective but drop observation cells or observation marking (skipping
zero-count composition cells, tape-lean composition forms) apply to
estimation builds only. One-step-ahead residuals and simulation always use
a full-likelihood build. Constants derived from the parameter map are
recomputed whenever the map changes."

**Proposed, §6, a new invariant.** "13. **Every model can simulate its
observations and give one-step-ahead residuals.** No optimisation,
likelihood form or estimation mode may remove either. Both run from a
full-likelihood build and are tested against the plain forms."

**Evidence.** The project lead's requirement of 2026-12-18 (simulation and
OSA for every model). Report items 4 and 11: the zero-cell skip is exact
(relative 3e-15) with the tape 7-25% shorter, but only while OSA and
simulation build the full likelihood; with the recommended combination,
OSA residuals, simulated data and a refit equal the unmodified code's
(largest residual difference 2.0e-12). Report §4.2: a fit harness held
sigma_R at 0.6 because constants were not recomputed. Engine draft 35:
`simulate()` fails today for every model with random deviations. Part 1
finding 8: simulation exists only on the tape, in engine vectors.

## 4. §5.6 Spawning and recruitment: bias adjustment by estimation mode

**Current.** The bullet list under "**Spawning and recruitment.**" does not
mention bias adjustment. §9 has no row for it.

**Proposed, §5.6, a new bullet.** "The lognormal bias adjustment of
recruitment depends on how the deviations are estimated. Deviations
integrated out (Laplace) or sampled (MCMC) take the full adjustment, b = 1.
Deviations estimated as penalised fixed effects take
`b = 1 - SE(rdev)^2 / sigma_R^2` from a first fit (Methot and Taylor 2011),
for which opal provides a helper. A deviation fixed at 0 takes b = 0. The
initial-age deviations follow the same rule. Setup applies the rule for the
estimation mode and says so; a ramp carried in from another platform is
used only for penalised fits."

**Proposed, §9, a new row.** "Bias adjustment follows the estimation mode
and the deviation map | A ramp is a penalised-likelihood correction; carried
into Laplace or MCMC fits it moves B0 by 2-9% on the four models that have
one (sandbox engine study, December 2026). With the rule the three modes
agree on IO yellowfin: B0 within about 1%, MSY within 2.5%."

**Evidence.** Report §5.7 (the table of io-yft quantities by mode; +1.9%
NPO swordfish, +2.6% Opakapaka, +7.8% bundled io-yft, +9.2% EPO bigeye,
the last approximate). Replication summary: the simulations match C2 to
1.6e-6 in spawning biomass once the bias correction matches, and differ by
up to 20% otherwise; opal's default of 1 on an imported albacore model that
used none gave 14,340 against 5,785 until set. Part 1, swordfish build: the
initial-age ramp moved first-year biomass by 19%.

## 5. §5.6 Catch, and §9: known catch, a cap that caps, and the cost of continuous F

**Current, §5.6.** "`"continuous"`: continuous F through the Baranov catch
equation, solved to the catch with a fixed number of Newton steps (3), like
SS3's hybrid method (the planned default). A smooth cap on F and a catch
penalty handle infeasible catch; the cap is inactive where the catch can be
taken. Under NUTS the solved catch was exact at every draw (sandbox MCMC
test, December 2026)." and "`"harvest_rate"`: today's exploitation rate
(harvest fraction) solved from catch, used by the legacy preset."

**Proposed, §5.6, after the list of methods.** "Every method that
conditions on known catch meets the same requirements. Where the catch
cannot be taken, the numbers stay non-negative and the objective and its
gradient stay finite, through a smooth cap whose value is used, not only
its penalty. The cap is exactly inactive where the catch can be taken, so
fitted models are unchanged. It adds at most about 5% to the tape. It reads
one step's numbers only. For `"harvest_rate"` the cap is one factor per
step that scales every fishery's rate so that the largest harvest rate at
age stays below 1; with selectivity that varies by step it uses a bound
computed from the data. Where it binds it scales every age, not only the
ages over the bound. The scale of the penalty for infeasible catch is an
open question (section 11)."

**Proposed, §5.6, the `"continuous"` bullet.** Replace "a fixed number of
Newton steps (3)" by "a fixed number of Newton steps, set per model so that
the catch residual is negligible (4 to 8 in the models tried)", and replace
"(the planned default)" by "(the candidate default; see section 9)".

**Proposed, §9, the row "The catch method is a setting; continuous F is the
planned default".** Append to the reason: "In opal itself (December 2026)
the tape-lean Baranov form is exact but its inner Hessian costs 5.1 times
the harvest-rate loop's on IO yellowfin, and a Laplace fit did not finish
in 45 minutes; penalised fits cost about 1.5 times. The default is decided
at stage 10 with these costs; the loop serves both methods from stage 1b."

**Proposed, §9, three rows for the project lead's decisions binding the
stage 1b loop.** "Selectivity may vary by time step in the stage 1b loop |
Blocks and deviations (stage 5) must not need another loop"; "The unfished
trajectory stays on the tape | It costs nothing (IO yellowfin 360,178 tape
lines with and without; WCPO 8 lines) and dynamic depletion is reported
from it"; "The stage 1b loop serves interval-owning removals as well as
instantaneous ones | Baranov catch acts over an interval; a removal that
owns its interval applies that interval's natural mortality".

**Evidence.** Report §3.1: the present code discards `posfun()`'s capped
value (largest harvest rate 6.66 and 701 negative numbers at age at one
io-yft point; objective NaN); the scalar cap is bit-identical when slack on
three models, finite with infeasible catch, tape +0.5% to +2.6% (+3.2%
io-yft and +0.7% WCPO with per-step selectivity and the data bound);
per-age caps cost +3% to +57%; the penalty with infeasible catch is 4e6 to
1e24. Report §3.3 and §4.5: Newton steps 4, 6 and about 8 (the last
estimated); tape 2.3 times; inner Hessian 9.6 s against 1.9 s. Part 1
finding 4: a data-derived B0 start reached the NaN region on a quarterly
albacore model with no diagnostic. Invariant 1 already requires a finite
objective.

## 6. §5.6, §8.2 and §11: proper priors and prior predictive machinery

**Current.** §5.6 has no paragraph on priors. §9: "Default priors and
bounds: the default preset writes weakly informative priors and bounds
(0.2.0's rules, centred on the data-derived start values, #246) ...". §11:
"Should logistic selectivity slopes be bounded, or carry a default prior?"

**Proposed, §5.6, a new paragraph "Priors and bounds."** "Bounds are a
device of the optimiser. They are not part of the model: MCMC samples
without them, every sampled parameter needs a proper prior, and the share
of draws outside the fit's bounds is reported. opal can draw from the
priors, push the draws through the dynamics (B0, depletion, MSY, and the
share of draws in which the catch exceeds the stock) and simulate
observations from them, so that priors are checked before sampling and
compared with the posterior after it."

**Proposed, §8.2, new rows.** "MCMC without optimiser bounds; a proper prior
required on every sampled parameter | Bayesian fits | After the harvest-rate
cap (stage 1b)"; "Prior sampling, pushforward, prior predictive checks and
prior-posterior contraction | Bayesian fits | After stage 1b; needs
simulation with random deviations, the cap and the deviation map".

**Proposed, §11 Framework, a new question.** "Should the default preset's
priors be located without the data? They are centred on starting values
derived from the data being fitted, which is harmless as a weak
regulariser of a penalised fit but is not a prior for Bayesian inference.
Until decided, `opal_mcmc()` names the sampled parameters whose priors are
defaults."

**Evidence.** Report §5.6 and item 8: the WCPO pilot produced no draws in
2 h, 26 of its sampled parameters having no proper prior; the dense metric
refuses bounds and the metric that accepts them would take about 8 h on
io-yft (estimated). Engine drafts 4 and 7. Part 1 finding 13 and the #248
usability review: re-centring the default selectivity priors moved terminal
depletion from 0.301 to 0.288.

## 7. §5.3 Operators and §5.8: what the operator walk showed

**Current, §5.3.** The operator table (inflow, survival, record,
transition), then "A transition acts on one dimension and may vary by
others." §5.2: "Natural mortality applies over each gap between events."

**Proposed, §5.3, after the table.** "A removal is either instantaneous (a
pulse) or owns the interval to its end fraction (continuous F). A removal
that owns an interval applies that interval's natural mortality, and the
walk applies no separate survival over it; the unfished numbers always take
the survival step. The state at the end of the last step is an explicit
record, which reports and projections read. A record's prediction reads
the state of its own step only, with no normalisation across observations:
this row-local form is the definition. Batched forms (one product per
fleet) are optimisations of it for deterministic states."

**Proposed, §5.8, two guidelines.** "Tape-lean outputs are a taping mode of
the walk: while taping it keeps what the objective and the reported series
need, and the full arrays come from the numeric pass." and "The walk takes
its schedule from setup and reads no global options."

**Evidence.** Report §4.2, the six failures before the fixes: Baranov under
the walk applied natural mortality twice (objective 1.7e32 against 67,671);
the terminal state was never recorded (objective off by a factor of about
2,700, and reports wrong in the deterministic walk too); the lean
composition forms made the inner Hessian dense under random states
(235,676 nonzeros against 38,108); the walk with the tape diet had the
plain loop's tape because an option was read in the wrong place. Report
§4.3: the walk is exact against the current loop (2e-16) with the lean
loop's tape to the line. The stage 1b prototype P1 (#293): batched
composition evaluation is 1.5-1.7 times cheaper than per event, which is
why both forms are kept.

## 8. §6 and §8.1: reference tests compare reported quantities (item 22)

**Current, §6 invariant 4.** "**The legacy preset reproduces opal 0.2.0
exactly,** except for changes made under the numerical-change protocol. The
golden Opakapaka test is the check." §8.1 stage 1b key test: "Golden tests
match under the legacy preset". §2 principle 2: "Optimised code keeps the
plain form close by: a comment with the equivalent mathematics, or a
reference implementation checked for equality in a test."

**Proposed, §6 invariant 4.** Append: "Exactness is checked on the reported
quantities as well as on the objective and gradient: spawning biomass, the
unfished trajectory, both depletions, recruitment, predicted catch and
their ADREPORT values."

**Proposed, §2 principle 2.** Replace "a reference implementation checked
for equality in a test" by "a reference implementation checked for
equality in a test, on the reported quantities as well as the objective".

**Proposed, §8.1 stage 1b key tests.** "Golden tests match under the legacy
preset, on reported quantities as well as the objective; each optimised
form equals its plain form on both."

**Evidence.** Report §4.5: under the operator walk the fix for Baranov
skipped natural mortality on the unfished numbers. The objective and
gradient do not read them, so every exactness test passed, while reported
dynamic depletion was off by up to 96% and unfished spawning biomass by up
to a factor of 23 (Opakapaka). The comparison of reported values caught
it; after a three-line fix the two loops agree to 5.3e-16. The integration
branch of the prototype still has the bug.

## 9. §8.1 and §8.3: what stage 1b now contains

**Current.** §8.1 stage 1b: "New engine: the event-walk loop in operator
form, with the state carrying a partition axis (section 5.1); likelihoods
indexed by observation event; adapter removed". Stage 4 holds the v7 bump
and the rebuild of saved fits; stage 7 the deviation map.

**Proposed, §8.1 stage 1b content.** "New engine: the event-walk loop in
operator form over a schedule built by setup, with the state carrying a
partition axis (section 5.1); a harvest-rate cap that caps; likelihoods
indexed by observation event, with a build purpose; the recruitment
deviation map (per step, per year); the object holding its configuration;
the 0.2.0 engine and adapter removed, contract v7 and the rebuild of v6
fits (from stage 4); outputs, projections and diagnostics ported at 0.2.0's
scope (from stages 2 and 3)". Stage 4 keeps the converters; stage 7 keeps
L and `get_survivorship()`.

**Proposed, §5.7.** After "A saved model is its configuration tables." add
"A fitted object holds them, and its identity includes them."

**Evidence.** Decisions #293 (option 1), #294, #295 (option 3) of
2026-12-15 and issues #307-#312, recorded in the sandbox devlog and not yet
in DESIGN.md. Part 1 finding 1: a stage 1a fit holds the 0.2.0 lists and
nine scalars; #293 and #309 assume a stored configuration that no issue
builds. Report §2.2 for the cap and the map.

## 10. §11 Open questions: additions

**Proposed, Framework.**

* "What is the scale of the penalty for infeasible catch under the
  harvest-rate cap? It is finite but very large where the catch cannot be
  taken (4e6 to 1e24 in the sandbox runs). It decides whether MCMC without
  bounds can be described as clean."
* "Which treatment of poorly informed recruitment deviations at the ends of
  the series is the default: fixed at 0, tied to a neighbour, or left with
  the prior? A count rule finds the window; the treatments were not
  compared."
* "When is the state-space mode worth building? Inside opal it works with
  known catch and stays sparse, but the Hessian build needs about 16 MB per
  composition observation (estimated), which stops IO yellowfin at about
  192 of 256 steps on 15 GB."

**Proposed, Catch.** Replace the last sentence of the existing question,
"F deviations as random effects under the Laplace approximation are
untested.", by the same sentence followed by "Baranov with catch
conditioned on is tested for penalised fits; a Laplace fit did not converge
in the time allowed."

**Evidence.** Report §3.1 "What keeps it open", §3.2, §3.3, §5.3. The
penalty scale is to be settled in #351 with an MCMC test as acceptance
(decided 2026-12-20); the question stays until then.

## 11. §2 and §5.7: the age of the first age class

**Current, §5.1.** "Age classes are measured in model steps, so a quarterly
model has four age classes per year of life."

**Proposed.** Append: "The age of the first class is a setting (0 or one
step): recruits that SS3 calls age 0 are age 0 in opal's tables and
outputs."

**Evidence.** Part 1 finding 7: `min_age` follows `dt` and cannot be set,
so swordfish ages are labelled a year high. Replication summary: the EPO
bigeye verb-built configuration needed a `growth_age_offset` row and a
+0.25-year age-0 shift; the swordfish legacy round trip keeps `min_age = 0`
with an unchanged objective, so the engine already runs it. Blue shark
(Task 4) is an annual SS3 model with age-0 recruits.

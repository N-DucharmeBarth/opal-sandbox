# Gap review of the configuration contract (wave 2 orchestrator, 2026-12-12)

Requested by the user after a gap was found: no verb sets a quantity's form
(now `form()` in #244). Sandbox only, no opal PR. Output: `report.md` in this
folder on sandbox branch `claude/opal-milestone-1-config-gaps`.

## Sources
opal `dev` (42ea2f4 or later): `dev/CONFIG-SPEC.md`, `dev/DESIGN.md` (§2,
5-8, 11), the package's R code (0.2.0 inputs: `R/` data list, parameters,
map, bounds, priors, phases, lambdas, `opal_obj()`/`opal_fit()` options),
plus fork branch `239-calendar-config` (head f13f81d, open PR: calendar,
settings, `opal_config()`), and in this repository
`orchestration/opal-milestone-1/` (README carry-overs, issue drafts 06-18 incl.
the form() addition in draft 12, `decisions-summary.md`, the bins design note
and the #241 brief).

## Questions
1. Representability: every 0.2.0 input (data list fields, parameter list,
   map, bounds, priors, phases, lambdas, settings and `opal_obj()`/`opal_fit()`
   options) has a home in the configuration tables, or is explicitly outside
   them (fit-time options). Spec §8.3 claims this; check it, field by field
   where unclear.
2. Reachability: every user choice in the tables can be made by a verb or a
   documented direct edit that is safe (no hidden dependent rows to fix by
   hand, as with forms). List choices that need hand edits of several tables.
3. Workflow walk-through: the IO yellowfin vignette (#248, README
   carry-overs) from `io_yft_obs` to a fit reproducing C2: list every step and
   the function or table edit it needs; flag steps with no planned home.
4. Inspection: can a user see what the configuration says (print/summary,
   getters for forms, versions, timing, settings), and what setup changed or
   derived?
5. Common assessment features users will expect (SS3/MFCL/CASAL habits):
   e.g. initial F, F reporting age range, reference points and forecasts,
   discards and retention, time-varying biology, recruitment timing and
   distribution, tagging, priors on derived quantities, data weighting
   methods (Francis etc.), jitter/multistart settings. For each: in the
   contract, planned for a stage (DESIGN §8), or missing.
6. Consistency: tables or columns the verbs never write, verbs writing rows
   no table defines, settings with no consumer, condition ids without a
   trigger.

## Output
`report.md`, 2-4 pages: decisions for the user first (one line each, with a
recommendation), then gaps ranked as (a) needed for milestone 1 (name the
issue it belongs to: #240-#246, #248), (b) a later stage (name it), (c) out
of scope; each with a proposed home (table, column, verb, issue) and a
one-line reason. Do not re-open decided points (decisions-summary.md, the
#239 brief and the bins decisions) unless you find a contradiction.

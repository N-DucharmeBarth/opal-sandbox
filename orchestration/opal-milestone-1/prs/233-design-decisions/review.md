# Review: opal `233-design-decisions` (1fc4e4b, base 34e7515)

Scope: `dev/DESIGN.md` only (83 insertions, 36 deletions). Reviewed against
`decisions-summary.md`, the brief, the issue drafts, `d3-calendar-timing.md`
and the three prototype reports. Line numbers are in the head version.

Counts: blocking 0, should-fix 4, nit 5, design questions 3.

## Blocking

None. Every decision is recorded and none is misstated.

## Should-fix

1. **Stage 10 acceptance test contradicts the decision (line 614).** "Many
   short pulses converge to the continuous-F solution" is false per the
   prototypes (Pope plateaus about 1e-3 to 1.2e-2 from Baranov; the doc now
   says so at lines 302-303 and 698). The notes say the stage 10 row was
   "reworded"; only the §8.3 September-November row was. Fix: "Catch with
   continuous F matches the converged Baranov catch; compositions from many
   catch-weighted pulses approach it; switching method changes nothing else".
2. **Stage 6 test says "Default timing tracks Baranov catch" (line 610).**
   With continuous F the default, "default timing" is now ambiguous (the
   Pope default is one catch-weighted pulse). Fix: "The Pope pulse
   settings track Baranov catch (indices and compositions closely, SSB
   within the prototype tolerance) with mid-season biology on ...".
3. **April path names no continuous-F prototype (lines 669-672, 683-684).**
   The paragraph says a prototype is in the April path, but no schedule row
   contains it. Fix: add "continuous-F prototype" to the "March to early
   April" row (D4: "prototype on the new engine by April").
4. **§8.3 still headed "Proposed sequencing (not yet agreed)" (line 662)**
   while its December row says "agreed". Fix: "Sequencing (the December
   contract row is agreed; the rest is proposed)". The worker left this to
   the lead; it is a one-line edit and worth making here.

## Nits

1. Line 605: stray space and `;` in "partition axis ; likelihoods". Fix: remove
   the space (or restore a clause: "carrying a partition axis (section 5.1);").
2. Lines 725-726 (§10): "conditional age-at-length is proposed for later in
   2027" now sits against D2 and §8.2 ("added later with a contract bump").
   Fix: "is planned after the April release, with a contract bump (section
   8.2)".
3. Line 462: "about 0.06 s each" is the P = 8 figure; the report gives 0.02 s
   (P = 1) to 0.06 s (P = 8). Fix: "0.02-0.06 s each".
4. Lines 481-483: "scalar Newton-Jacobian products cost about 3.5 times the
   gradient time and 6 times the tape" is ambiguous (3.5 times that of the
   atomic form). Figures check (449/130 = 3.45; 43.3/6.8 = 6.4). Fix:
   "...cost about 3.5 times the gradient time and 6 times the tape of the
   atomic form".
5. Lines 294-295 and 698: "3 Newton steps ... as in SS3's hybrid method"
   reads as if SS3 uses 3. State only opal's choice, or say "like SS3's
   hybrid method (fixed Newton steps)". Line 698 "to machine precision" holds
   at the catch levels tried; add "in the prototype". Line 707: "gradient 7-72%
   faster" is a 7-72% reduction in time; write "gradient time 7-72% lower".

## Design questions (never blocking)

* **§6 inv. 7, §8.1 stages 6 and 10, §9.** Continuous F is the planned
  default, but full support is stage 10 (September-November) and only a
  prototype is in the April path. What is the default `catch_method` of the
  April release, and what does the blue shark model run under (it needs SS3's
  hybrid F)? Suggest one sentence in §8.3 or §9 saying which method is the
  default before stage 10.
* **§5.6 Biology (line 331), §2 principle 2.** "One biology version per
  distinct event fraction" is stated without the monthly-grid interpolation
  exception that §5.8 now describes. Is §5.8 the right only home, or should
  §5.6 say that versions are per fraction up to the switch, and per grid month
  above it?
* **§7 "Data types to leave room for" (lines 576-580)** still lists
  conditional age-at-length, tagging, genetic samples and covariates, while D2
  reserves partitions only and adds data tables with contract bumps. Is
  "leave room" still the intended reading (extendable tables), and should it
  say so, to avoid a reader taking it as a v7 reservation?

## Checked and clean

* **Decisions (summary vs doc).**
  * D1: N[age, p], flat axis over a partition table, length one, no time
    dimension, history on request (5.1, 7, 9).
  * D2: partitions only (8.2, 8.3, 9). Conditional age-at-length not reserved
    (line 627).
  * D3 points 1-7: exact fractions at month midpoints, timing table; interpolation switch 12·dt + 2 (14
    annual, 5 quarterly) on a monthly grid at month midpoints plus step start
    and end, events exact, grid and switch settable; `year_start_month`
    default 1, year named by the year it ends in; equal seasons from January
    with message; equal split of coarser data with message; one pulse per
    fishery and step at the catch-weighted month, monthly optional and a
    different model; piecewise-constant F under continuous F; compositions
    snapshot by default, catch-weighted where several pulses or continuous F,
    per fishery, observation-time lengths with the per-pulse option; ties
    simultaneous, order settlement, records, catch, end-of-step.
  * D4: continuous F default, 3 Newton steps, smooth cap plus catch penalty,
    Pope and harvest rate settings, estimated F a separate model, prototype by
    April, full support stage 10.
  * ADREPORT: configuration entry, four series by default, per-partition
    opt-in. History from draws. Atomic ALK (per version and sex) and Newton
    Jacobian products.
  * Brief changes (§3 wording, §7, §8.1 "proposed" dropped, §8.2, §8.3
    December and paragraph, §9, §11 removals and the new MCMC question) are
    all present. No change outside the decisions; the diff touches only the
    sections the notes list.
* **Numbers vs reports.** Tape -28 to -68%, gradient -7 to -72% (timing report
  K); movement 1-4% of the tape, atomic per age the slow form (M); 3 Newton
  steps converged, 449 ms / 43M against 130 ms / 6.8M (P3); Pope does not
  converge to Baranov (P3); 0.4 s per draw; identical tapes and run time
  across layouts, history cheaper out of the state (partition report).
* **Consistency searches.** No remaining "Pope ... planned default", "pairing
  with observation-time biology", "(proposed; section 11)", "data slot in
  v7", or reference to the removed §11 items. Section references (5.1, 5.6,
  7, 8.2, 8.3, 9, 5.5) point at existing sections; no heading changed, so the
  contents anchors are unchanged. §11 headings intact.
* **Style and rules.** Short, factual, table-led. No confidential inputs,
  budgets or sandbox paths; "sandbox prototypes, December 2026" is the cited
  form the brief asked for (line 139 already names opal-sandbox). Invariants
  2 (fixed iteration counts), 7 and 12 hold; the new text states limits
  directly (Pope vs Baranov).

## Worker's open questions (notes, "Not fully reconciled"; four are listed)

1. **D3 as four rows, not seven:** accept. The grouping is sensible (timing,
   calendar defaults, data resolution, compositions and ties) and loses
   nothing; 5.2 carries the detail.
2. **§8.3 heading:** change it (should-fix 4).
3. **§10 "proposed for later in 2027":** change it (nit 2); the contradiction
   with §8.2 is small but new.
4. **Newton-Jacobian figures derived from the report:** correct (3.45 and
   6.4); keep, reword per nit 4.

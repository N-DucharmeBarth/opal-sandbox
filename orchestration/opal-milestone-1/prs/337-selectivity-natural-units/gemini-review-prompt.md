You are an independent reviewer of a specification for the R package opal (fisheries stock assessment, RTMB). Review one documentation-only pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-337 && cd opal-review-337
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 337-selectivity-spec
  git diff origin/dev...fork/337-selectivity-spec     # dev/CONFIG-SPEC.md only, issue #337
  git checkout fork/337-selectivity-spec
Read section 5.12a of dev/CONFIG-SPEC.md in full, and its cross-references (5.9, 5.12, 6.2, 9, 10, 11 and R11). Read the engine's selectivity code (sel_logistic(), sel_double_normal(), sel_double_richards() and how len_mid is scaled), R/opal-forms.R and init_from(). If R is available, check the conversions numerically yourself.

What the spec does: selectivity parameters, today six numbered real-line engine slots, become named slots in natural units (cm, years, probabilities). Setup converts them, the engine is unchanged, and the user writes `slot = "peak"` instead of `index = 1`.

Decisions already made by the project lead (do not report them as bugs; do report text that does not implement them):
1. Bump config_format only; no model contract v7.
2. Keep today's default priors (SD 2 on the engine slot, centred on the data-derived start), so the objective is unchanged. Any change is its own PR.
3. The logit transform with a "logitnormal" prior for the double normal's plateau_fraction, start and end only.
4. The double normal width is the half-width at half height.
5. The logistic's second slot is l95_minus_l50 (a width).
The project lead's rule on priors: priors are evaluated on the estimation scale, in the units of the estimated parameter, so no Jacobian adjustment is needed. The user gives the centre in natural units, converted exactly, and the spread on the estimation scale.

Already reviewed and fixed (do not repeat): a peak near the top of the grid is a message; priors are kept on unused and fixed slots; no opal_config_upgrade(); distinct Richards width names; one clamp rule for non-invertible engine values covering init, bounds and prior centre; fit outputs in natural units; R11 updated for logit; a plausibility guard for widths.

Review areas (examples, not a checklist):
1. Mathematical correctness of each conversion: does each name mean what it says on the actual curve, including the len_mid scaling, the double normal plateau, start and end, the Richards limbs, and ages with dt < 1?
2. Objective identity: does a configuration in natural units give today's objective, priors included, at the same parameters? Are there cases where it would not?
3. Gaps and ambiguities an implementer would hit: verbs, defaults, priors, bounds, init_from(), the adapter, messages, printing, partitions and versions.
4. Usability for assessment scientists: are the names and units what an SS3 or MULTIFAN-CL user would expect? Is anything confusing?
5. Forward compatibility (design questions, never blocking): new selectivity forms (stage 5), partitions, and the stage 1b engine.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: section and line, the problem with a concrete example (numbers where possible), whether you checked it numerically (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.

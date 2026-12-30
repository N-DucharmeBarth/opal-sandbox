# #301: second review, design and breaking (brief)

Wanted by the user (2026-12-28) for the code of #301, beside the usual review and before Gemini. Report only: change nothing, push nothing, never write to
N-DucharmeBarth-NOAA/opal. You work alone: the other reviewer's findings are not shown to you, and you are not told what we think is weak.

**Read.** `../301-object-workflow/design.md` and `design-review.md`; opal's `dev/DESIGN.md` (sections 2, 5 to 8) and `dev/ENGINE-SPEC.md` (R2 to R9, 11, 12); then the diff of the branch against `upstream/dev`; last `notes.md`.

**Part 1, design.** Judge the code, and say where the design note itself is wrong.
* Does it serve what comes next (fits, profiles, MCMC, projections, `get_*()`, stage 2 and later) or will a later part have to undo it? Name the part and the change.
* One place per fact, one owner per job? What could be left out? What would you do otherwise, and is it worth it now?
* Can a stock assessment scientist who knows R read it and add to it (R51)? Name the functions where you had to stop.
* What does a user meet: names, arguments, messages, what happens at the first mistake?

**Part 2, break it.** Run code; do not only read. Each finding needs a script that shows it.
* Wrong results without a message come first: a stale fit, runtime or identity that is taken for a current one; a value under another parameter's name; a v6 and a v7 object mixed up.
* Objects edited by hand, saved and read in another session, on R 4.5 and in another locale; interrupted or failed builds, then a second try; global settings left changed; old stored files.
* Odd but legal configurations: one step, one fleet, no compositions, no index, everything fixed, shared and fixed elements mixed, random effects, several versions of a quantity, factors, integers, tibbles and NA in tables, rows in another order.
* Each exported function with an object, and with its runtime, of each engine.
* The default engine must behave exactly as on `upstream/dev`: compare values, messages, errors and classes.
* Mistakes put into the code on purpose: which ones do the tests miss?

**Report.** Blocking, should fix, nit, design questions; for each the place, the input, what happens, what should happen, and whether you ran it. Then what you tried that held, and what you did not check.

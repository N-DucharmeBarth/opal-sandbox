# #301: `rdev_y` becomes `rdev_est` on the new engine, brief for the worker

Decided by the project lead on 2026-12-30. Start from `notes.md` in this folder: what was tried, and where a change would break without a word.

* **Scope.** Parameter list, map, random set, phases, bounds, estimates and stored fits of the new engine. The 0.2.0 engine keeps `rdev_y` until #309 and stays identical to the last bit, messages included.
* `opal_from_legacy()` and `random = "rdev_y"` of a 0.2.0 model translate. `"rdev_y"` in a call on the new engine (`phases`, `random`, bounds, map) stops with a message that names `rdev_est`.
* A fit of the new engine stored before the change still reads, reports, compares and gives start values, through the one table `.opal_former_names`.
* No result changes: objective, gradient and estimates identical to the base to the last bit.
* ENGINE-SPEC R33: "decided 2026-12-30" for the name; CONFIG-SPEC where it names the vector; NEWS.
* The five points of `notes.md`, each with a test; at least 8 mistakes on purpose. As small as it can be: no other clean-up.

**Where.** Base e17dec35 (`301-names`, whose pull request is opened now); branch `301-rdev-est` on the fork, first as `tmp-301-rdev-est`. When `301-names` is merged, I tell you, and you merge `upstream/dev`; if its review asks for changes, those come first. Notes and `pr-draft.md` in this folder on your branch `claude/opal-301-names`. #303 (`tmp-303-outputs`) names `rdev_y` in its tests: whoever is merged second changes them.
**At the end:** whole suite, extended tests concerned, `R CMD check`; report in at most 8 lines. A review follows.

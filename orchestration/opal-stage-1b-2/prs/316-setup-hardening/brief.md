# Brief: #316, `opal_setup()` reports every problem at once

Issue text: `issue.md` beside this file. Worktree `/home/user/opal-316`, branch `316-setup-hardening` on opal `dev` ca85ff29.
Read first: `dev/CONFIG-SPEC.md` section 9 (rules and error table), `dev/ENGINE-SPEC.md` section 12 (row #316), `dev/DESIGN.md` 5 to 7, `R/opal-setup*.R`, `R/opal-config*.R`, `tests/testthat/test-opal-setup-fuzz.R`.

## To do
1. Every phase collects all its problems: format and structure, composition bins (`setup_bins`), duplicate keys (`setup_duplicate`). A later phase that needs what an earlier one found broken does not run; no follow-on errors from one mistake. One problem alone keeps its class and text exactly.
2. Index terms (`index_extra_sd`, `index_hyperstability`): one row for each index that needs it, not one overall. For `initial_f`, `index_creep`, `length_comp_theta`, `initial_deviation` with every row dropped: find out what the model then does. If it silently uses something the user did not write, report it to me with an example; do not decide it yourself.
3. The parameters that belong to a data component become one list, read by the rule for unused data (names are now written into `R/opal-setup.R`).
4. The fuzz test gets targeted edits for the classes listed in the issue (pairs of edits, configurations built with the verbs, both presets). Property: classed error or finite objective. A failing case is a finding: fix it if it belongs to 1 to 3, else report it. Never skip or loosen a test. The file's run time may grow by at most a minute.

Not in this job: item 4 of "Proposed" (labels shared between quantities); it waits for #309.

## Rules
* No configuration that is valid and runs today may be refused, with one exception: point 2's missing index row, if the engine cannot run without it or would use a wrong value. Show for each new refusal what happened before.
* The bundled configurations and imports give identical objects before and after (compare them).
* #300 is open and changes some of these files: keep edits local, and check `git merge-tree` against `origin/tmp-300-dev`.
* Messages: plain English, what is wrong, where, what to do. Update CONFIG-SPEC's table where behaviour changes. Tests that fail without the change.
* NEWS entry only in `pr-draft.md`. No exported signature changes without asking.

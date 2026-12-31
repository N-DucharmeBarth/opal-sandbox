# #360 with #435: review, brief for the reviewer

Orchestrator: opal stage 1b (session_01DnfY2KUwgJr7JGMH87kaQa). You work in a session and on a machine of your own. Report only: change no code of opal and push nothing to its repositories.

**What.** Fork `https://github.com/N-DucharmeBarth/opal`, branch `tmp-360-min-age`, head 538fe5f5 against `dev` 925b6f48, two commits: 88aada51 (#360: the first age class can be age 0, `opal_config(min_age = 0)`) and 538fe5f5 (#435: the default fecundity is calculated at setup and is NA in the table).

**Read.** `CLAUDE.md`; `opal-patches/ORCHESTRATION.md`; in this folder `brief.md`, `notes.md`, `pr-draft.md`; `../plan-check-comments/360.md`; `../../issue-draft-05-default-fecundity.md`. In opal: `dev/ENGINE-SPEC.md` R43 and 3.1, `dev/CONFIG-SPEC.md` 5.2, 5.12, 8, `dev/DESIGN.md` 2, 5 to 8.

## Look for

1. **An age that does not follow.** Write down yourself, from the code, every place where an age or an age class is read, shown or written, on both engines, and try those that the notes leave out. Annual, quarterly and half-year steps; all forms of growth and of its variability; `growth_plus_group`; K multipliers; vectors at age given for other ages than the model's; selectivity at age in years and its default start; initial-age deviations; estimates by name, `opal_estimates()`, `opal_report()`, `init_from()` between a model with `min_age = 0` and one without, `opal_compare()`, plots, `simulate()`.
2. **The numbers.** Work out growth, SD, weight, spawning output per recruit and B0 for `min_age = 0` by hand in plain R for one annual and one quarterly model. Compare with Stock Synthesis where this sandbox has its output: Opakapaka (6.0 cm in the youngest class, spawning biomass per recruit 16.40) and swordfish (`case-studies/npo-swo`).
3. **Nothing else changes:** inputs, names and messages of existing configurations on both engines; imports; configurations and fits saved by `dev`; the setting `growth_first_age` of imports: written, read, copied and edited; can a user bring an import into a state where labels and growth disagree without a message?
4. **Default fecundity:** follows growth, length-weight, `length_grid_tails` and `min_age` by verb and by direct edit; one that is given, edited or imported stays; estimated growth; as many bins as ages, and more; NA everywhere it can be read: `init_from()`, `opal_compare()`, hashes, `summary()`, `print()`, plots, export, the SS3 converter of this sandbox (`shared/ss3-to-opal`). Is NA in the table clear to a user? Say what you would expect yourself.
5. **0.2.0 engine:** `min_age = 0` stops with a message that works when followed; no half rule is left.
6. **Merges:** try the merge with `303-outputs` (a2588be9: `age_lower`, `age_upper`), `tmp-301-starts-profile` (36caeebe: profile of growth values by name) and `tmp-301-rdev-est`; run the test files that both sides touch.
7. **Tests:** break the code in at least 12 places. **Simpler?** At most five cuts, each with its lines. Messages, help, draft and NEWS: true, plain, each printed call right when copied.

**How.** Set up R as `CLAUDE.md` says. Runs of about a minute, at most 3 side by side. Rank the findings: blocking, should fix, nit, question of design; each with the input that shows it and what you ran. Say what you did not check. Write `review.md` in this folder on your own branch `claude/opal-360-review`, commit and push there, and send me at most 18 lines with `send_message`. Keep the session for the check of the fixes. No model names in files or commits, apart from the attribution lines of your own instructions; no personal data of the user to any outside service.

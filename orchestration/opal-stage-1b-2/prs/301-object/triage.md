# #301 B1: rulings on the two reviews of 78edb413

Numbers: U = `review.md`, F = `review-design-and-break.md`. Everything not named here: worker decides, says so in `notes.md`.

| Point | Ruling |
|---|---|
| U1 `opal_compare(f = )` | Fix: the gate takes the objects as one list, for every caller, so that no label can match an argument. Test with models named `f`, `fn`, `status`, `x`. Look for the same mistake at every gate that passes `...` |
| U2, F3 `opal_inner_failed` on 0.2.0 | **Only on v7.** This replaces the earlier ruling: the default engine keeps its class. Test both |
| U3 two messages lost on the new engine | `setup_legacy_random_bounds` and `setup_dm_integerization` are given with `"event_walk"` too, now, not in part D: a setting must not be dropped in silence. If that is more than a small change, stop and say so |
| U4, F5 test gaps | Close all 11 that count and U4's two; run each deliberate mistake again and show that it is noticed |
| U5 comments and "from #301 on" | Fix |
| F1 stored inputs without a layout | **(P)** The configuration is the source. When a runtime is to be built and the signature differs, the inputs are made again from `config` (0.1 s) and compared with the stored ones. The same: the warning as today. Different: error `opal_engine_inputs_changed`, which says to set up again from the object's own configuration, with the call. Reading without a runtime still works. No layout number: it would be one more fact to keep. Also for fitted objects; whether a fit may be rebuilt from inputs made again is looked at in B2, where its objective can be compared. ENGINE-SPEC section 11, marked *(proposed)* |
| F2 mark on the runtime | In `runtime$env`; test with `r[names(r)]`, `c(r)` and a call of the old `opal_fit(data, obj, opt)` |
| F4 another contract | The contract is looked at before the schema; message names both contracts; `strict = FALSE` as on v6 |
| F nit: advice for a model that only the new engine runs | The advice to use `"0.2.0"` is left out when that engine cannot run the model; no circle |
| F nit: row names of `cfg$parameters` in the identity | Row names of the tables are not hashed |
| F nit: `x$engine` matches `engine_inputs` | Leave; no code of opal may read `x$engine` (scan test) |
| F nit: a reworded message changes the signature | Leave. During stage 1b the check of F1 says whether it matters |
| U nits | Do those of one line each. `outputs_id` that nothing compares: say in the comment what will (#303), or take it out |
| Design: `bounds`, `phases` put back by the tape builder | Not needed: the design note is wrong, corrected by me |
| Design: constants again for another map (#361) | Not now; F1's function that makes inputs from a configuration is the start of it |
| Design: line "Engine: 0.2.0" in the summary | Stays; in the pull request text with the other visible differences, complete this time |
| Design: functions that made a reader stop | Look at the four again for shorter names and simpler steps; only where the result is plainly easier to read |

## Rulings on the check of the fixes (2a8dac7d)

Neither reviewer found anything blocking; the default engine is unchanged. V = `review.md`, G = `review-design-and-break.md`, both under "Check of the fixes".

| Point | Ruling |
|---|---|
| V1 a change of the input builder alone is not noticed | Fix: `.opal_engine_inputs()` becomes a root of the signature. A corrected builder must not leave a stored object on the old inputs in silence. The price is a warning (0.05 to 0.6 s for the check) more often |
| V2 `counts`, `weighted` not in the signature | Add, or say in `notes.md` why not |
| V3 order of the two messages | As 0.2.0 if it is a line or two; else leave |
| G3 `all.equal()` averages over a vector | Compare element by element. **Corrected:** not relative to each element, as first ruled, but 1e-12 times the largest of its vector. Three of the four bundled models hold prior locations like 1.7e-16, the rounding of 0, which another computer can give as 0: a sound object would have been refused (643c1c17) |
| G4 three test gaps | Close |
| G design: `.opal_is_v7()` is "v7 or later" | Leave; its comment says so |
| G1 objects that opal itself changed and sealed (profiles, jitter, multistart) | Part C: compare only what still follows from the configuration. In OPEN-ITEMS |
| G2 a tape without an object is not checked | Part B2: look again when `opal_fit()` calls the tape builder. In OPEN-ITEMS |
| Worker's question: one call that makes the object again from its own configuration and keeps `control`, `makeadfun_args`, `metadata` | Decided with B2; the user is asked if it becomes an exported function |

Last check of 643c1c17 (`review.md`): nothing blocks. With Gemini's fixes: W1, a floor of 1e-14 in `.opal_same_values()` (`max(0.01, ...)`), so that a vector that is wholly rounding of 0 passes; and "until #301" in comments of six test files.

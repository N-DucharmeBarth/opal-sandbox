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

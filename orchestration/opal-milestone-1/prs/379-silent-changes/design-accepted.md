# #379: accepted design (2026-12-23)

The worker's message below is accepted, both open choices included (freeing a deviation sets its b from 0 to 1; default priors do not move with `init_from()`), **with these clarifications, which win where they differ**.

1. **P1**: a call that is printed runs as printed for this configuration, and after it and a second `init_from()` the message is gone. Where opal has no single call for a parameter, the message names the table rows to add and prints no call.
2. **P1**: values of the fit that the configuration already gives the same effect (the list of exceptions in the message) are compared with a tolerance, not with `==`.
3. **P2**: "fixed" means `estimate = FALSE`. A deviation held only by a phase, or a random one, is not fixed. Shared rows follow their estimate.
4. **P2, imported models**: neither `opal_from_legacy()` nor `opal_setup()` changes a b. A verb called by the user on an imported configuration does change it, with the message.
5. **P2**: the setup message is for deviations fixed at exactly 0. It gives the size of the effect at the model's `sigma_r`, for example "16% lower at sigma_R = 0.6".
6. **P3**: several rows with different old centres get their own new centres. When only part of a shared or mirrored set gets a new `init`, the existing checks of shared rows decide, not this change.
7. **P3**: the limit (a prior set by the user that is identical to the default moves too) is in the help and the pull request.
8. **P4**: nothing is said when the user supplied both map and bounds; when only one was supplied, the message names the other.
9. **All messages** use the names of fleets, indices and versions, and each appears once per call, also inside `opal_multistart()`, `opal_bias_adjust()` and rebuilds.
10. No result of the bundled models, the articles' fits or an imported model changes. The list of what prints something new goes into the pull request.

**Rulings on the test author's questions (2026-12-23)**

11. **P1, theta**: the printed `weights()` call names the `component`.
12. **P1**: a `cfg` without indices already stops in `init_from()`; that exception is dropped.
13. **P1, `initial_state()` call**: it must not change anything else. It gives the current `method`, and `initial_f` for every fishery that has a row or needs one (existing values kept).
14. **P1 with P2**: a value and its b belong together (#359). When `init_from()` puts a value other than 0 into a **fixed** deviation row whose b is 0, it also takes that element's b from the fit (the fit's vector, or the engine's default when it has none), and says so. Then the rebuilt model gives the fit's objective. Everything else about b in `init_from()` stays with #373.
15. **P4**: after the printed call for the map, only the bounds are named, and the map call is not offered again.
16. **P3**: `init` equal to the old value moves nothing and says nothing.
17. **P2**: fixing at 0 overwrites a ramp value with 0, and freeing gives 1. That is accepted; the help says so.
18. Once per call inside `opal_multistart()` and `opal_bias_adjust()` is checked by the reviewer.

**Rulings on the reconciliation of the tests (2026-12-23)**

19. **P4, printed map (finding D; the design's text was wrong)**: the call keeps the bundled map for the bundled blocks **and** the map that `get_map()` gives the added blocks, so nothing more is estimated than without it, except what the bundled map itself frees.
20. **P4 (finding E)**: the call contains every argument it needs. Where `parameters` was not supplied, it includes `parameters = get_parameters(data)`.
21. **P1 (finding B)**: `initial_state()` is printed only where it keeps the bounds, phase and prior of the rows that exist. Else the message names the rows to add and prints no call (ruling 1).
22. **P1 with P2 (finding A), replaces part of 14**: the b is taken only from a source that states it: a fit or object with its data (an absent vector there is the engine's default). A bare list of parameters says nothing about b: rows follow ruling 25, all others keep their b, and the message says that a list has no bias adjustment and that the fitted object gives it.
23. **P1 with P2 (finding C)**: when the configuration has no b rows and the fit's b of a value put into a fixed deviation differs from what the model takes without rows, that b is lost: the message names it with the others.
24. **Tests**: b2d53b80 goes on the PR branch, and the five of 4f8173ae with the fixes (A as in 22). `test-silent-changes.R` under 60 s; its setup test runs the printed call.

**Rulings on the Claude review of 8c6d7bfc (2026-12-23)**; all findings are accepted

25. **B2, replaces the last sentence of P2(c)**: a deviation fixed at 0 with b = 0 that gets another value gets b = 1, as when it is freed, with `verb_bias_adjustment`. So the order of the calls does not matter and the result is that of `dev`. A b that is not 0 stays. A row whose value was already not 0 keeps its b, also 0.
26. **B1**: when `parameter_values()` or `recruitment()` fixes recruitment deviations at 0 and there are no `recruitment_bias_adjustment` rows, it adds them for all steps: 0 where fixed at 0, else 1 (what the engine takes without rows). It adds no rows otherwise, and none for initial ages (absent is 0 there). The setup message prints a call that runs on such a configuration.
27. **B3**: when the fitted object is Dirichlet or Dirichlet-multinomial, every fleet with that composition type and without a theta row is reported, whatever the value, and one call covers them all.
28. **S1**: for a bare list, the message names the theta values and says that they matter only if the fitted model was Dirichlet(-multinomial). It prints no call. `?init_from` recommends the fitted object; the list is for 0.2.0 fits.
29. **S5**: help and CONFIG-SPEC say what is true: the priors add no difference; the b of **estimated** deviations is not taken from the fit (#373), with how to set it. The advice to free deviations says which b that gives.
30. **S7**: at the rebase on #297, not now; note it in `notes.md`.
31. **Nits**: all taken; nit 3 only for unused slots (say nothing), a fixed parameter's moved prior is still named.

**Rulings on the Gemini review of ece867d6 (2026-12-23)**; B1 and B2 reproduced by the orchestrator; all findings accepted, B1 in this form

32. **B1, replaces the b rule of 14, 22 and 25 for `init_from()` with a fitted object.** For every **fixed** deviation whose value after the call is not 0, or changed in the call, b becomes the fit's b for that element (an absent vector is the engine's default), whatever the configuration had, with `verb_bias_adjustment`. A fixed deviation that was 0 and stays 0 keeps its b: so a configuration given its own fit does not change. A fixed 0 that comes with a b other than 0 is then reported by `opal_setup()` as before.
    With a **bare list**: from 0 to another value, b = 0 becomes 1 (25); from another value to 0, b becomes 0. All others keep their b.
33. **B2**: every name in a printed call goes through one helper with `encodeString(quote = "\"")`. Tests with a double quote, a backslash, an apostrophe, a space and non-ASCII letters parse and run each call.
34. **S1**: only fleets whose compositions the fit really used are reported, and only if the configuration uses them. A call that would leave a component with two distributions is not printed; the rows are named.
35. **S2**: `group = "all"` is printed when another group has rows of the parameter.
36. **S3**: the count comes from the map, not from `obj$par`. The printed call stays as it is and names in words what else the user had given (`random`, `phases`, `control`, `makeadfun_args`, metadata, bounds).
37. **S4**: as proposed. At most two end-to-end `opal_baseline` builds in the default tests of this change, with `skip_on_cran()`; the other layouts test the message function directly. `_test-times.csv` comes from CI later.
38. **N1 to N3**: accept (N1: no message for a relative change below 1e-12, `digits = 17`).
39. **Question 1, changes 26**: when the verb adds the missing b rows, all are 1 (what the engine takes) and only the deviations **matched by the call** and fixed at 0 get 0. A call changes nothing it was not asked about; `opal_setup()` reports the others.
40. **Question 2**: stays; an absent `initial_bias_adjustment` is the engine's 0, as on `dev`. One sentence in the help.
41. **Question 3**: test `kind != "unused"` by slot, with the registry at the rebase on #297 (30).
42. **Question 4**: noted for #365.

---

#379 design message (worker). I continue with these defaults without waiting. {..} = filled in. All new conditions are messages (class opal_<id>), at most one per call.

P1 init_from(), id `init_from_no_rows`. A fit element is reported when cfg has no row for it AND its value differs from what the model takes without a row: log_init_F_f log(1e-8); init_rdev_a 0; log_lf_tau/log_wf_tau 0 (any value if cfg has no compositions of that type); log_k_mult 0; catchability and index terms: any value if cfg has no indices; par_sel: only slots the version's form uses (form "none" none); all other elements: always reported. Nothing is added to cfg; other values are placed as now. Text: "init_from(): `cfg` has no rows for some of the fit's parameters, so these values are not carried over: {initial fishing mortality (log_init_F_f) of 'fleet_01'; initial-age deviations (init_rdev_a), ages 1-44}. To keep them, add the rows and call init_from() again: {cfg <- initial_state(cfg, initial_f = 0.1, deviations = TRUE)}." Calls: initial_f/deviations via initial_state() (only the missing arguments); theta via weights(cfg, distribution = "dirichlet_multinomial"); others name form()/biology(). ?init_from says it too, and that a fixed deviation keeps the row's bias adjustment (free it with parameter_values(estimate = TRUE) if the fit estimated it).

P2 bias adjustment b of deviations fixed at 0. (a) initial_state(deviations=): b = 0 where the value is 0, else 1, element by element (TRUE: all 0). (b) recruitment(), when it writes new deviation rows that are fixed: b = 0. (c) parameter_values() on recruitment_deviation/initial_deviation with `init` or `estimate`: matched rows that end up fixed at 0 get b = 0. Fixed at another value: b untouched. (d) OPEN CHOICE, freeing: parameter_values(estimate = TRUE) on a row that was fixed with b = 0 sets its b to 1 (the default for an estimated deviation; opal_bias_adjust() then refines). Rows whose b is not 0 (e.g. a ramp) keep it. Only the matched elements; rows that do not exist are not added. Messages from parameter_values only, when a b actually changes, id `verb_bias_adjustment`: "parameter_values(): set the bias adjustment of {3} recruitment deviation(s) to 0: fixed at 0, they have no variance to correct for." / "... to 1: now estimated (b = 0 is for deviations fixed at 0). To set other values: cfg <- parameter_values(cfg, \"recruitment_bias_adjustment\", init = 0, index = 1:3)." Setup, id `setup_bias_adjustment_fixed` (M), any preset, deviations with estimate FALSE, init 0, and a b row != 0 (absent recruitment b = 1 counts; absent initial b = 0); model not changed: "{16} initial-age deviation(s) are fixed at 0 with a bias adjustment above 0, which multiplies those numbers by exp(-b sigma_R^2 / 2). For none: cfg <- parameter_values(cfg, \"initial_bias_adjustment\", init = 0, index = 1:16)." (recruitment likewise; one message for both, both calls).

P3 default priors, id `verb_prior_moved`. Only parameter_values(init=), preset "default". OPEN CHOICE/limit: there is no per-prior origin column (adding one would change the config format), so "default prior" = the row's prior equals what the default rule writes for its OLD init (type, centre, SD, lambda 1; selectivity per slot kind). Such a prior is rewritten by the same rule for the new init (so it also works on a second call). Any other prior stays, silently. A priors() call identical to the default rule is indistinguishable and moves too. Text: "parameter_values(): the default prior of {catchability (version 'cpue')} is now centred on the new starting value. To centre it elsewhere: cfg <- priors(cfg, \"catchability\", version = \"cpue\", prior = \"lognormal\", par1 = {old}, par2 = 1.5)." (several rows: names them, call for the first). Priors do NOT move with init_from(): the rebuilt model must have the fit's objective, and centring a prior on a fitted value uses the data twice; no message. A later parameter_values() on such a row leaves the prior (its centre no longer equals the old init).

P4 opal_obj/opal_build, id `obj_bundled_map_unused`: model = "baseline", map or bounds not supplied, and parameters not of the bundled layout (names/lengths/dims). Once per build. "opal_obj(): the bundled map and bounds of model = \"baseline\" are for its own parameter layout; these parameters differ ({log_k_mult added}), so the {map and bounds} come from get_map() and get_bounds() and {0} selectivity values are estimated (bundled: 21). To keep the bundled map: opal_obj(data, parameters, map = opal_baseline_map[intersect(names(opal_baseline_map), names(parameters))], model = \"baseline\")" (that second sentence only when the shared blocks have the bundled lengths; checked to run for K multipliers: 21 par_sel).

P5 article sentence: all ones is the full adjustment (0 is none). Plus the CONFIG-SPEC L26 sentences, section 9 rows for the ids, 6.2 text for the verbs.

Prints something new: the parameter_values() examples (catchability init on a default-preset cfg: verb_prior_moved; recruitment_deviation estimate = FALSE: verb_bias_adjustment); dev/vignettes/io-yft-matches-0.2.0 possibly verb_prior_moved (priors() there overwrites, so no result change). Legacy imports of the bundled opaka and WCPO bigeye models have no deviations fixed at 0, so no setup message; their tables/inputs/objective unchanged. I will confirm the list after rendering. No conflict with DESIGN.md (invariants 4, 5 kept); CONFIG-SPEC 6.2 text "initial_bias_adjustment (1, fixed)" changes.

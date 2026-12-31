# The largest harvest rate at age: what it costs (short study, 2026-12-31)

Question: is the cap (R26) why gradients with random deviations are slower than 0.2.0's, and is there a cheaper form
with the same values? Engine of 301-benchmarks, one machine, times in ms, lowest and highest of the runs (each the median of
three rounds). Legacy preset but for the last column. Scripts in `cap-study/`.

| Form of `max(H)` | Opakapaka, gradient | with random deviations: value | gradient | gradient tape, operations | IO yellowfin, gradient | default preset |
|---|---|---|---|---|---|---|
| today: pairs, 43 per event | 0.46 | 90 to 93 | 254 to 262 | 172,842 | 5.8 to 8.0 | 8.1 to 11.6 |
| no cap (0 in its place) | 0.38 to 0.39 | 64 to 73 | 179 to 205 | 129,486 | 5.5 to 5.7 | 8.1 to 8.7 |
| one compiled step per event (`MakeTape()$atomic()`) | 0.51 to 0.56 | 128 to 154 | 374 to 462 | 153,856 | 6.5 to 10.8 | 10.0 to 13.8 |
| one step in R (`ADjoint()`) | 0.83 | 97 | 280 | 163,563 | 7.5 | 10.5 |

1. **The cap is the cause.** Without it a gradient with random deviations takes 20 to 32% less, without random effects 16%
   less on Opakapaka. That is all of the difference to 0.2.0. On IO yellowfin the runs scatter too much to say.
2. **No cheaper form found.** Both single steps give the same objective and gradient sum to the last digit, and are
   slower with random deviations. `u max(sel)` for events with one fleet is exact and needs one maximum for each curve, but
   every event of these models has 2 to 16 fleets, so it saves nothing here.
3. **The fit.** "False convergence (8)" is not the cap's. Six starts, two passes of `nlminb()` each: the second pass
   ends so in 3 of 6 with the cap, 3 of 6 without, 4 of 6 on 0.2.0's engine. Without the cap the first passes take the same
   evaluations as 0.2.0's; with it 58 to 145 instead of 64 to 94, since trial steps can reach rates that the cap cuts (likely,
   not checked). One start each ended at another optimum (1877.974 with the cap for two starts; 1898.779 without and on 0.2.0
   for one of these), so six starts do not show which is better.
4. My earlier remark that the objective scatters more on the new engine (9e-12 against 2e-12) was wrong: at one point both
   forms scatter alike. It depends on the point.

**Proposal** *(proposed)*: leave the cap as it is. 50 to 80 ms a gradient on a model with 75 random deviations is small beside the
compression (a factor of about 2). Worth a line for #309 or later: `u max(sel)` for models with one fleet per event.

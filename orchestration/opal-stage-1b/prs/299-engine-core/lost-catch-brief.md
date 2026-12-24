# Penalty for catch that a fleet cannot find (#351, user's decision of 2026-12-24)

Decision: under the default preset the infeasible-catch penalty also covers catch that is lost because a fleet's selectivity finds almost no fish; it is reported as well. Conditions: no change at all for a model that takes its catch; smooth on the tape; a gradient that pushes the selectivity back, also at a selectivity of 1e-9; not counted twice with the penalty on high rates; legacy preset unchanged.

**Rule (the orchestrator's proposal; report an objection before building around it).** For each fleet with a catch above 0 in a removal event, V is what it can take before the removal (`sum(N * sel * w)`, or without w for a catch in numbers, over ages and partitions, without the 1e-6). The model takes `catch * V / (V + 1e-6) * cap`. The two factors are two separate losses.

    L       = log((V + 1e-6) / (V + 1e-24))      # -log of the share that is found
    excess  = max(0, L - 1e-6)
    penalty = excess^2 / eps                     # eps = catch_penalty_eps (0.001)

added to the event's penalty, one term per fleet, under the default preset only.

Why this form:
* The log, not the share lost `1e-6 / (V + 1e-6)`: the share reaches 1 and goes flat, so its gradient is 0 where it is needed most. L grows by the same amount for each factor of 10 by which the selectivity falls.
* The limit 1e-6 is that of the message (R53). For V of 1 unit or more the term is exactly 0, value and gradient, so the objective does not change by a bit. The kink in the second derivative sits where L changes by 1e-6 per unit of log V, so it cannot matter.
* The cap's penalty reads the rate at age. It charges the other factor, `cap`. A catch too large for an ordinary V changes nothing here.
* V = 0 exactly (selectivity 0 at every age) gives a finite value and no gradient; nothing can.

Branch: `tmp-299-lost-catch`, from `299-engine-core` 6985d453, which stays frozen while Gemini reads it.

**After the worker's trial (2026-12-24):** the guard is 1e-24, not 1e-30 as first written: `nlminb()` from 150 starts with a selectivity of exactly 0 (double Richards) converges in all 150, against 146 with 1e-30 and 97 without the term. "No change" means: objective and reported values identical to the last bit in the four bundled models under both presets, legacy gradients too; default-preset gradients differ by up to 2e-15 relative, because one more operation on the tape changes the order of a sum (any unrelated operation does this). Tape: +0.8% to +3.6%.

**After the review (2026-12-24, L1 in `review.md`): second part of the rule.** The rate that the *penalty* reads under the default preset is the one that would take the whole catch:

    H_penalty(a) = sum over fleets of catch * sel(a) / (V + 1e-24);   hmax_penalty = its largest value over ages and partitions

in place of the rates with 1e-6 in the denominator. The **cap**, the harvest rates, the numbers and everything reported about the catch stay as they are. Reason: with the 1e-6 the rate falls to 0 with V. When the catch also exceeds the fish that the fleet can reach, moving the selectivity off the fish then lowers the total penalty: with 100 fish and a catch of 300 it is 4,004 on the fish and 731 at a selectivity of 1e-8, and the gradient pushes away, against the user's condition. With the rate above, the first part stays 4,004 at every level of the selectivity (it depends on its shape only), and the lost-catch term always adds to it.

This is not double counting: the rate part says that the catch is more than the fish, whatever the selectivity finds; the lost part says that the fleet does not find them. A fleet with an ordinary V keeps its value: the two rates differ by 1e-6 / V in relative terms, and below the limit the penalty is exactly 0 in both. A fleet with a catch of 0 adds nothing.

**Form chosen for the second part (2026-12-24).** The exact rate above needs the rates of every fleet at every age a second time: +20.7% tape on `io_yft`, +27.7% on `wcpo_bet`. The penalty reads this instead (+1.5% and +1.4%):

    H_penalty = hmax + sum over fleets of catch * max(sel) * 1e-6 / ((V + 1e-24) * (V + 1e-6))

`hmax` is the largest uncapped rate as now (1e-6 in the denominator), `max(sel)` the fleet's largest selectivity over ages and partitions, and the last factor is `1/(V + 1e-24) - 1/(V + 1e-6)` without the loss of digits. Each fleet's missing part is added at its own largest age, in place of the age where the sum is largest. So it equals the exact rule for one fleet, and is never below it for several. It is above it only where a fleet that finds almost no fish (V near 1e-6 or less) fishes other ages than the largest rate.

This does not go against "statistics before speed": both forms are exactly 0 for a model that takes its catch, so no estimate depends on the choice. They differ only in how strongly an impossible trial point is charged. In the worker's trials both bring back the same number of starts.

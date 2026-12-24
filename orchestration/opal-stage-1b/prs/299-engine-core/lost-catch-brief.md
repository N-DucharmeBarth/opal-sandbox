# Penalty for catch that a fleet cannot find (#351, user's decision of 2026-12-24)

Decision: under the default preset the infeasible-catch penalty also covers catch that is lost because a fleet's selectivity finds almost no fish; it is reported as well. Conditions: no change at all for a model that takes its catch; smooth on the tape; a gradient that pushes the selectivity back, also at a selectivity of 1e-9; not counted twice with the penalty on high rates; legacy preset unchanged.

**Rule (the orchestrator's proposal; report an objection before building around it).** For each fleet with a catch above 0 in a removal event, V is what it can take before the removal (`sum(N * sel * w)`, or without w for a catch in numbers, over ages and partitions, without the 1e-6). The model takes `catch * V / (V + 1e-6) * cap`. The two factors are two separate losses.

    L       = log((V + 1e-6) / (V + 1e-30))      # -log of the share that is found
    excess  = max(0, L - 1e-6)
    penalty = excess^2 / eps                     # eps = catch_penalty_eps (0.001)

added to the event's penalty, one term per fleet, under the default preset only.

Why this form:
* The log, not the share lost `1e-6 / (V + 1e-6)`: the share reaches 1 and goes flat, so its gradient is 0 where it is needed most. L grows by the same amount for each factor of 10 by which the selectivity falls.
* The limit 1e-6 is that of the message (R53). For V of 1 unit or more the term is exactly 0, value and gradient, so the objective does not change by a bit. The kink in the second derivative sits where L changes by 1e-6 per unit of log V, so it cannot matter.
* The cap's penalty reads the rate at age. It charges the other factor, `cap`. A catch too large for an ordinary V changes nothing here.
* V = 0 exactly (selectivity 0 at every age) gives a finite value and no gradient; nothing can.

Branch: `tmp-299-lost-catch`, from `299-engine-core` 6985d453, which stays frozen while Gemini reads it.

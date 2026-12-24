Decision (2026-12-24): the default penalty also covers catch that a fleet cannot find.

The penalty reads the largest harvest rate at age. If a fleet's selectivity moves away from all fish, its catch is lost to the small constant (1e-6) in the denominator of the harvest rate: the rates stay low, and until now the penalty stayed 0. An optimiser could drop a catch at no cost.

* Default preset: this loss gets its own term in the penalty, per fleet and removal. It is exactly 0 for a model that takes its catch, and it pushes the selectivity back towards the fish, also when it is very small.
* It is separate from the penalty on high harvest rates, so nothing counts twice.
* The catch not taken is reported by fleet and step in both cases.
* The legacy preset does not change.

It comes with #299. The scale of the penalty is still to be settled here, with the MCMC test.

# For the user's next session

The user wants: a short summary of what happened, then actions and decisions worked through together, one at a time, nothing overwhelming. Update this file as events come in; send it as one message when the user is back.

## Decisions, in this order (one per message)
1. Dirichlet-multinomial rounding: unrounded data in stage 1b? A message until then, and in which release?
2. Prior of a value shared by several fleets: count it once?
3. Penalty for infeasible catch: read the largest harvest rate at age, like the cap? (affects profiles and MCMC in 0.2.x too)
4. `A50` or `l50` for age-based selectivity (with #348).

## Actions
1. Read and merge opal PR 367 (design); ENGINE-SPEC waits for it.
2. Merge PRs 353, 354, 355 once each is announced as ready.
3. Post the corrections on #351 and #364 (one command).
4. Delete the archived fork branches, as N-DucharmeBarth, if not done.

## Happened overnight

* ENGINE-SPEC second review: pseudocode reproduces 0.2.0 exactly on three models; 1 blocking finding (decision 3), 10 should-fix, 7 nits; fixes running.

| block | cells | builds (both purposes) | exact: max rel. (estimation / full) | sparse | gains kept | scalar cap at the cells' infeasible point | verdicts |
|---|---|---|---|---|---|---|---|
| ioyft, deterministic | 48 | 48/48 | 6.4e-16 / 6.4e-16 | (deterministic) | 80/80 | finite in 24/24 | works 30, works with caveat 18 |
| trunc64, deterministic | 8 | 8/8 | 3.3e-16 / 4.1e-17 | (deterministic) | 12/12 | finite in 4/4 | works 8 |
| trunc64, random | 48 | 48/48 | 3.4e-16 / 1.6e-17 | nnz 76188 in all cells (= reference) | 80/80 | finite in 24/24 | works 30, works with caveat 18 |
| wcpo, deterministic | 12 | 12/12 | 2.3e-12 / 1.8e-14 | (deterministic) | 19/20 | finite in 6/6 | works 11, works with caveat 1 |

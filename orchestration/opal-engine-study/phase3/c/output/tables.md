
**io-yft, DM (lf_switch 3): option 1** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.261e+05 (1.00x) | 0.017 (1.00x) | 9.279e+05 (1.00x) | 22.76 (1.00x) | 3.747 (1.00x) | 1314 (1.00x) | 1.04 |
| prerequisites (fixed, zero_cells) | 6.949e+05 (0.75x) | 0.012 (0.71x) | 6.949e+05 (0.75x) | 14.79 (0.65x) | 1.702 (0.45x) | 1115 (0.85x) | 1.00 |
| + lean form | 6.949e+05 (0.75x) | 0.012 (0.71x) | 6.949e+05 (0.75x) | 17.39 (0.76x) | 1.926 (0.51x) | 1120 (0.85x) | 1.00 |
| P3 set (+ sel batched, dyn lean skip0), plain likelihood | 3.435e+05 (0.37x) | 0.01 (0.59x) | 3.435e+05 (0.37x) | 14.16 (0.62x) | 1.73 (0.46x) | 781.3 (0.59x) | 1.08 |
| P3 set + lean form | 3.435e+05 (0.37x) | 0.011 (0.65x) | 3.435e+05 (0.37x) | 14.18 (0.62x) | 1.801 (0.48x) | 792.3 (0.60x) | 1.07 |

**io-yft, Dirichlet (lf_switch 2): option 2** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 1.039e+06 (1.00x) | 0.018 (1.00x) | 1.041e+06 (1.00x) | 33.2 (1.00x) | 5.35 (1.00x) | 1523 (1.00x) | 1.00 |
| prerequisites (fixed, zero_cells) | 1.039e+06 (1.00x) | 0.017 (0.94x) | 1.039e+06 (1.00x) | 36.63 (1.10x) | 5.31 (0.99x) | 1578 (1.04x) | 1.05 |
| + lean form | 9.115e+05 (0.88x) | 0.017 (0.94x) | 9.115e+05 (0.88x) | 33.65 (1.01x) | 5.116 (0.96x) | 1297 (0.85x) | 1.74 |
| P3 set (+ sel batched, dyn lean skip0), plain likelihood | 6.874e+05 (0.66x) | 0.016 (0.89x) | 6.874e+05 (0.66x) | 28.39 (0.86x) | 4.962 (0.93x) | 1139 (0.75x) | 1.11 |
| P3 set + lean form | 5.601e+05 (0.54x) | 0.014 (0.78x) | 5.601e+05 (0.54x) | 26.99 (0.81x) | 3.856 (0.72x) | 1031 (0.68x) | 1.00 |

**io-yft, multinomial (lf_switch 1): option (P3 reference)** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.545e+05 (1.00x) | 0.011 (1.00x) | 9.563e+05 (1.00x) | 17.43 (1.00x) | 3.247 (1.00x) | 1431 (1.00x) | 1.00 |
| prerequisites (fixed, zero_cells) | 8.23e+05 (0.86x) | 0.013 (1.18x) | 8.231e+05 (0.86x) | 14.21 (0.81x) | 1.897 (0.58x) | 1233 (0.86x) | 1.00 |
| + lean form | 6.984e+05 (0.73x) | 0.009 (0.82x) | 6.985e+05 (0.73x) | 17.38 (1.00x) | 1.431 (0.44x) | 1127 (0.79x) | 1.00 |
| P3 set (+ sel batched, dyn lean skip0), plain likelihood | 4.716e+05 (0.49x) | 0.01 (0.91x) | 4.716e+05 (0.49x) | 14.52 (0.83x) | 1.504 (0.46x) | 929.6 (0.65x) | 1.19 |
| P3 set + lean form | 3.47e+05 (0.36x) | 0.007 (0.64x) | 3.47e+05 (0.36x) | 7.406 (0.42x) | 0.7175 (0.22x) | 794.5 (0.56x) | 1.06 |

**Option 3, io-yft, growth free, multinomial** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.673e+05 (1.00x) | 0.012 (1.00x) | 9.675e+05 (1.00x) | 11.54 (1.00x) | 2.195 (1.00x) | 1527 (1.00x) | 1.00 |
| prerequisites | 8.359e+05 (0.86x) | 0.01 (0.83x) | 8.358e+05 (0.86x) | 9.96 (0.86x) | 2.422 (1.10x) | 1288 (0.84x) | 1.07 |
| + lean form (key on the tape) | 7.971e+05 (0.82x) | 0.012 (1.00x) | 8.123e+05 (0.84x) | 9.591 (0.83x) | 1.992 (0.91x) | 1172 (0.77x) | 1.08 |

**Option 3, io-yft, growth free, DM** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.39e+05 (1.00x) | 0.021 (1.00x) | 9.392e+05 (1.00x) | 24.15 (1.00x) | 2.828 (1.00x) | 1328 (1.00x) | 1.03 |
| prerequisites | 7.077e+05 (0.75x) | 0.012 (0.57x) | 7.077e+05 (0.75x) | 14.29 (0.59x) | 1.714 (0.61x) | 1124 (0.85x) | 1.22 |
| + lean form (key on the tape) | 7.088e+05 (0.75x) | 0.01 (0.48x) | 7.241e+05 (0.77x) | 18.76 (0.78x) | 2.483 (0.88x) | 1113 (0.84x) | 1.02 |

**WCPO (length and weight compositions, multinomial): P3 and C** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 3.704e+06 (1.00x) | 0.043 (1.00x) | 3.704e+06 (1.00x) | 107.3 (1.00x) | 12.97 (1.00x) | 3906 (1.00x) | 1.00 |
| prerequisites | 2.864e+06 (0.77x) | 0.034 (0.79x) | 2.864e+06 (0.77x) | 71.33 (0.66x) | 9.894 (0.76x) | 2991 (0.77x) | 1.00 |
| + lean | 2.16e+06 (0.58x) | 0.031 (0.72x) | 2.16e+06 (0.58x) | 51.38 (0.48x) | 6.542 (0.50x) | 1971 (0.50x) | 1.00 |
| P3 set + lean | 1.603e+06 (0.43x) | 0.027 (0.63x) | 1.603e+06 (0.43x) | 41.58 (0.39x) | 4.143 (0.32x) | 1539 (0.39x) | 1.09 |

**Option 3, WCPO, growth free** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 3.753e+06 (1.00x) | 0.047 (1.00x) | 3.754e+06 (1.00x) | 106.4 (1.00x) | 12.48 (1.00x) | 3986 (1.00x) | 1.00 |
| prerequisites | 2.914e+06 (0.78x) | 0.032 (0.68x) | 2.914e+06 (0.78x) | 81.94 (0.77x) | 10.09 (0.81x) | 3131 (0.79x) | 1.00 |
| + lean (key on the tape) | 2.87e+06 (0.76x) | 0.041 (0.87x) | 2.87e+06 (0.76x) | 66.06 (0.62x) | 6.086 (0.49x) | 2344 (0.59x) | 1.00 |

**Option 4, io-yft DM, per-step selectivity** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| walk (plain), per-step selectivity | 8.008e+05 (1.00x) | 0.012 (1.00x) | 8.008e+05 (1.00x) | 20.71 (1.00x) | 2.545 (1.00x) | 1209 (1.00x) | 1.04 |
| P3 set + lean form, per-step | 4.448e+05 (0.56x) | 0.011 (0.92x) | 4.448e+05 (0.56x) | 12.74 (0.62x) | 1.407 (0.55x) | 817.8 (0.68x) | 1.09 |

**Option 4, WCPO, per-step selectivity** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| walk (plain), per-step | n/a | n/a | n/a | n/a | n/a | n/a | nan |
| P3 set + lean, per-step | n/a | n/a | n/a | n/a | n/a | n/a | nan |

**Combined, estimated key, io-yft DM** (measured; ratio to the first row; load at end of run in last column)

| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |
|---|---|---|---|---|---|---|---|
| options off | 9.39e+05 (1.00x) | 0.021 (1.00x) | 9.392e+05 (1.00x) | 24.15 (1.00x) | 2.828 (1.00x) | 1328 (1.00x) | 1.03 |
| P3 set + lean | 3.825e+05 (0.41x) | 0.009 (0.43x) | 3.825e+05 (0.41x) | 12.39 (0.51x) | 1.335 (0.47x) | 826.5 (0.62x) | 1.02 |

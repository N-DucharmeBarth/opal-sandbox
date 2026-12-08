# Benchmark results

Measured: 2026-12-08 21:52:40 UTC
Commit: 819c9ffdfe779bcdfa037a87d03ee0e3f644ff0a

| case | metric | baseline | observed | ratio | pass | lower | upper | enforced |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| opaka_fit | fn_evals | 2.24000000e+02 | 2.16500000e+02 | 1.002857523 | TRUE | NA | NA | TRUE |
| opaka_fit | gr_evals | 1.50500000e+02 | 1.51500000e+02 | 0.993264084 | TRUE | NA | NA | TRUE |
| opaka_fit | iterations | 1.48500000e+02 | 1.49000000e+02 | 0.993172073 | TRUE | NA | NA | TRUE |
| opaka_fit | objective_outcome | 0.00000000e+00 | 0.00000000e+00 | NA | TRUE | NA | NA | TRUE |
| opaka_fit | convergence | 0.00000000e+00 | 0.00000000e+00 | NA | TRUE | NA | NA | TRUE |
| opaka_fit | mem_alloc_bytes | 3.16898400e+06 | 3.12249600e+06 | 0.985330314 | TRUE | NA | NA | FALSE |
| opaka_fn | median_seconds | 4.36736969e-04 | 2.09460035e-04 | 0.479602254 | TRUE | 0.464674987 | 0.540032132 | TRUE |
| opaka_fn | mem_alloc_bytes | 1.06400000e+03 | 1.06400000e+03 | 1.000000000 | TRUE | NA | NA | TRUE |
| opaka_fn | structural_bytes | 5.60000000e+01 | 5.60000000e+01 | 1.000000000 | TRUE | NA | NA | TRUE |
| opaka_fn | peak_rss_bytes | 5.26376960e+07 | 3.75603200e+07 | 0.713563147 | TRUE | NA | NA | TRUE |
| opaka_fn | tape_opstack_size | 1.91020000e+05 | 7.40090000e+04 | 0.387441106 | TRUE | NA | NA | TRUE |
| opaka_fn | tape_values_size | 1.91020000e+05 | 7.54010000e+04 | 0.394728301 | TRUE | NA | NA | TRUE |
| opaka_fn | tape_inputs_size | 3.72229000e+05 | 1.43309000e+05 | 0.385002243 | TRUE | NA | NA | TRUE |
| opaka_gr | median_seconds | 9.91307083e-04 | 4.61106072e-04 | 0.465149579 | TRUE | 0.442207283 | 0.594526205 | TRUE |
| opaka_gr | mem_alloc_bytes | 2.12800000e+03 | 2.12800000e+03 | 1.000000000 | TRUE | NA | NA | TRUE |
| opaka_gr | structural_bytes | 1.23200000e+03 | 1.23200000e+03 | 1.000000000 | TRUE | NA | NA | TRUE |
| opaka_gr | peak_rss_bytes | 5.39934720e+07 | 3.73800960e+07 | 0.692307692 | TRUE | NA | NA | TRUE |
| opaka_gr | tape_opstack_size | 1.91020000e+05 | 7.40090000e+04 | 0.387441106 | TRUE | NA | NA | TRUE |
| opaka_gr | tape_values_size | 1.91020000e+05 | 7.54010000e+04 | 0.394728301 | TRUE | NA | NA | TRUE |
| opaka_gr | tape_inputs_size | 3.72229000e+05 | 1.43309000e+05 | 0.385002243 | TRUE | NA | NA | TRUE |

## Skipped cases

Not compared: a library lacks the data sets these cases load (e.g. a BASE release that predates them).

| case | library | missing data sets |
| --- | --- | --- |
| io_yft_fn | BASE | io_yft_data, io_yft_parameters, io_yft_map |
| io_yft_gr | BASE | io_yft_data, io_yft_parameters, io_yft_map | 

## Opakapaka paired starts

Count rows gate the median over starts of the per-start HEAD/BASE ratios; baseline and observed are median counts.

Count measurements (both revisions, including process setup): 11.29 seconds.
Additional seven starts per revision: 2.15 seconds.

| start | base_fn_evals | base_gr_evals | base_iterations | base_objective | base_convergence | head_fn_evals | head_gr_evals | head_iterations | head_objective | head_convergence | ratio_fn_evals | ratio_gr_evals | ratio_iterations | relative_objective |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | 228 | 143 | 141 | 1832.41213 | 0 | 213 | 138 | 135 | 1832.41213 | 0 | 0.934210526 | 0.965034965 | 0.957446809 | 5.14329648e-13 |
| 1 | 282 | 176 | 174 | 1831.66902 | 0 | 260 | 163 | 160 | 1831.66902 | 0 | 0.921985816 | 0.926136364 | 0.919540230 | -2.08285606e-12 |
| 2 | 282 | 203 | 201 | 1831.66902 | 0 | 356 | 261 | 258 | 1831.66902 | 0 | 1.262411348 | 1.285714286 | 1.283582090 | -8.16309757e-13 |
| 3 | 199 | 149 | 146 | 1832.41213 | 0 | 216 | 153 | 150 | 1832.41213 | 0 | 1.085427136 | 1.026845638 | 1.027397260 | -3.46691685e-12 |
| 4 | 221 | 152 | 149 | 1832.41213 | 0 | 237 | 157 | 154 | 1832.41213 | 0 | 1.072398190 | 1.032894737 | 1.033557047 | -2.29580872e-12 |
| 5 | 227 | 151 | 149 | 1832.41213 | 0 | 217 | 150 | 148 | 1832.41213 | 0 | 0.955947137 | 0.993377483 | 0.993288591 | -1.54633922e-12 |
| 6 | 216 | 150 | 148 | 1832.41213 | 0 | 210 | 147 | 144 | 1832.41213 | 0 | 0.972222222 | 0.980000000 | 0.972972973 | 7.67461730e-13 |
| 7 | 209 | 146 | 144 | 1832.41213 | 0 | 216 | 145 | 143 | 1832.41213 | 0 | 1.033492823 | 0.993150685 | 0.993055556 | 3.54620676e-12 | 

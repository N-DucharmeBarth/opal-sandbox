# Benchmark results

Measured: 2026-12-17 08:21:02 UTC
Commit: 4a64d07275c886e10880c767ec0dca23461e3a06

| case | metric | baseline | observed | ratio | pass | lower | upper | enforced |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| opaka_fn | median_seconds | 2.99571024e-04 | 3.03404056e-04 | 1.01279507 | TRUE | 0.883795717 | 1.10802804 | TRUE |
| opaka_fn | mem_alloc_bytes | 1.06400000e+03 | 1.06400000e+03 | 1.00000000 | TRUE | NA | NA | TRUE |
| opaka_fn | structural_bytes | 5.60000000e+01 | 5.60000000e+01 | 1.00000000 | TRUE | NA | NA | TRUE |
| opaka_fn | peak_rss_bytes | 6.03504640e+07 | 6.25213440e+07 | 1.03597122 | TRUE | NA | NA | TRUE |
| opaka_fn | tape_opstack_size | 7.40090000e+04 | 7.40090000e+04 | 1.00000000 | TRUE | NA | NA | TRUE |
| opaka_fn | tape_values_size | 7.54010000e+04 | 7.54010000e+04 | 1.00000000 | TRUE | NA | NA | TRUE |
| opaka_fn | tape_inputs_size | 1.43309000e+05 | 1.43309000e+05 | 1.00000000 | TRUE | NA | NA | TRUE |

## Skipped cases

Not compared: a library lacks the data sets or functions these cases use (e.g. a BASE release that predates them).

| case | library | missing data sets or functions |
| --- | --- | --- |
| io_yft_setup | BASE | io_yft_obs, opal_config, biology, opal_setup |
| opaka_setup | BASE | opal_from_legacy, opal_setup | 

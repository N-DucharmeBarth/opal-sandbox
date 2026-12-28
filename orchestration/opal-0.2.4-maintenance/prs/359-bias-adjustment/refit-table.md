# `opal_bias_adjust()`: one refit or more (worker's measurements, 2026-12-22)

Each cell is B0 / `max_change` after n refits. From b = 1 unless said. "Settled" is the last refit run (its number in brackets). These figures are the worker's and have not been reproduced by the review yet.

| case | form | first fit | 1 | 2 | 3 | settled |
| --- | --- | --- | --- | --- | --- | --- |
| opakapaka | values | 4740.5 | 4460.5 / 0.061 | 4463.26 / 0.0041 | 4463.10 / 0.0003 | 4463.11 (5) |
| opakapaka | ramp | 4740.5 | 4456.8 / 0.060 | 4459.28 / 0.0041 | 4459.13 / 0.0003 | 4459.14 (5) |
| opakapaka, from its bundled ramp | values | 4499.1 | 4462.7 / 0.018 | 4463.13 / 0.0009 | 4463.11 / 0.00006 | 4463.11 (4) |
| opakapaka, from its bundled ramp | ramp | 4499.1 | 4458.9 / 0.012 | 4459.15 / 0.0008 | 4459.14 / 0.00005 | 4459.14 (4) |
| io-yft issue model, sigma_R 0.6 | values | 2,459,750 | 2,276,658 / 0.022 | 2,277,179 / 0.0018 | 2,277,165 / 0.0003 | 2,277,165 (3) |
| io-yft issue model, sigma_R 0.6 | ramp | 2,459,750 | 2,273,207 / 0.015 | 2,273,400 / 0.0004 | not run | 2,273,400 (2) |
| `io_yft_data` C2, sigma_R 0.6 | values | 4,418,609 | 4,049,631 / 0.062 | 4,050,782 / 0.011 | 4,050,777 / 0.0019 | 4,050,769 (5) |
| `io_yft_data` C2, sigma_R 0.6 | ramp | 4,418,609 | 4,042,602 / 0.137 | 4,043,430 / 0.012 | 4,043,333 / 0.0012 | 4,043,333 (3) |

* One refit against settled, in B0: -0.06 % (opakapaka), -0.02 to -0.03 % (io-yft).
* `"ramp"` against `"values"`, settled: -0.09 % (opakapaka), -0.17 to -0.18 % (io-yft).
* A refit takes seconds on opakapaka and about 3 minutes on io-yft. `max_change` <= 0.001 takes 2 to 4 refits.

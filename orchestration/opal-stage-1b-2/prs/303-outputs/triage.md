# Rulings on the review of #303 (3e5097aa), 2026-12-31

No wrong value and no falsely valid standard error found. Checked by the reviewer against the 0.2.0 engine, a likelihood profile and a simulation in plain R.

| Finding | Ruling |
| --- | --- |
| S1 total and by partition in one table | Fix: `by_partition` in the key, CONFIG-SPEC and the message |
| S2 stored Hessian without a hash of its content, and without the engine's checksum | Fix: both; a mismatch only means calculating again |
| S3 advice for a table changed by hand stops with the same error | Fix: `opal_update()` passes when only `outputs` was changed by hand and `outputs` is given; any other changed table still stops |
| S4 `RTMB::sdreport(opal_rtmb(fit))` offered as equal | Leave that route out of the draft, help and CONFIG-SPEC |
| S5 three things no test notices | One line each |
| N1, N3, N4, N5 | Fix. N3: values with NA and the message. N5: order does not count |
| N2 `positive` of the free part | Say so in R62 |
| N6 bound exactly at the optimum | Stays (rule of #388) |
| D1 reader stricter than #397's decision | An argument `max_distance`, default that of `opal_estimates()`. That projections and correlations also stop beyond it is *(proposed)*, for #310 |
| D2 random effects: only the fixed ones | Right here; `OPEN-ITEMS.md` for #310 (joint precision) |
| D3 `recruitment` takes no ages | Agreed |
| Cuts | Third and fourth now; the first two when `tmp-301-names` is merged; the message on many values stays |

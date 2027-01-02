# Notes: benchmark-heap-step

Branch `benchmark-heap-step` in the fork, head 94126171, one commit on `dev` ad188e19. `dev` has moved to 250cbafb (#451); it merges without a conflict and touches none of the files.

* The cause and the first measurements: `prs/360-min-age/notes.md` and its `study/peak-memory/`.
* Hosted runs in the fork, branch `tmp-benchmark-heap-step` (with a hook for the real rises that is not in the pull request): 53214304431 (13 A/B runs) and 53216916265 (128 amounts). The branch has to be deleted from the N-DucharmeBarth account, like `tmp-360-rss`; sessions are refused.
* **Correction** of my first estimate ("equivalent code over the limit in none of 120,000"): it used only the few levels of the two revisions at hand. With 128 levels it is 1.3% for five rounds and 0.08% for ten.
* A level belongs to the revision and the amount and comes back in every run, so repeating a failed job does not change it: it needs another commit, or more amounts.
* Why not more amounts in one round: each is a process of 12 s for each case and revision.

Levels in MiB for 0, 0.0625, ..., 3.9375 MB held, `dev` ad188e19 (BASE) and a32a3eb2 (HEAD):

```
BASE 64 median 212 quantiles [186, 198, 203, 212, 220, 232, 238]
HEAD 64 median 211 quantiles [198, 200, 205, 211, 219, 227, 238]
BASE [216, 199, 213, 233, 206, 232, 199, 220, 197, 216, 214, 221, 212, 203, 218, 212, 204, 220, 220, 238, 220, 186, 202, 202, 208, 207, 236, 211, 209, 238, 215, 214, 199, 213, 207, 206, 203, 211, 233, 220, 214, 203, 217, 214, 218, 231, 198, 198, 193, 209, 207, 206, 192, 220, 233, 238, 214, 225, 199, 208, 204, 206, 198, 230]
HEAD [209, 237, 232, 207, 206, 211, 205, 223, 237, 216, 204, 203, 213, 199, 218, 213, 218, 212, 218, 227, 226, 216, 206, 211, 200, 209, 230, 211, 209, 202, 208, 206, 199, 208, 226, 209, 223, 210, 208, 200, 208, 204, 219, 205, 200, 215, 200, 223, 198, 223, 203, 219, 205, 215, 236, 238, 219, 212, 216, 221, 209, 209, 238, 204]
one amount: over 0.10776666666666666 five: over 0.013116666666666667 ten 0.00077
caught, five rounds: {10: 0.104, 15: 0.243, 20: 0.447, 25: 0.67, 30: 0.84, 35: 0.937, 40: 0.975} one: {15: 0.353, 25: 0.597, 35: 0.794}
```

The A/B runs, peak RSS in MiB for 0, 0.25, 0.5, 1, 2 MB held:

```
== new-1.log AB-STATUS new-1 0 AMD EPYC 9V45 96-Core Processor
  io_yft_fn base: 224 204 198 202 199
  io_yft_fn head: 206 208 237 219 199
  io_yft_gr base: 224 207 199 202 200
  io_yft_gr head: 204 210 237 219 201
  io_yft_fn ratio 1.028 pass TRUE NA NA TRUE
  io_yft_gr ratio 1.040 pass TRUE NA NA TRUE
== new-2.log AB-STATUS new-2 0 INTEL(R) XEON(R) PLATINUM 8573C
  io_yft_fn base: 224 210 198 201 199
  io_yft_fn head: 198 204 237 219 204
  io_yft_gr base: 224 204 203 202 206
  io_yft_gr head: 204 205 237 227 198
  io_yft_fn ratio 1.014 pass TRUE NA NA TRUE
  io_yft_gr ratio 1.007 pass TRUE NA NA TRUE
== new-3.log AB-STATUS new-3 0 INTEL(R) XEON(R) PLATINUM 8573C
  io_yft_fn base: 224 208 199 204 200
  io_yft_fn head: 210 206 237 219 200
  io_yft_gr base: 216 207 205 202 201
  io_yft_gr head: 196 208 237 219 199
  io_yft_fn ratio 1.032 pass TRUE NA NA TRUE
  io_yft_gr ratio 1.019 pass TRUE NA NA TRUE
== old-1.log AB-STATUS old-1 0 INTEL(R) XEON(R) PLATINUM 8573C
  io_yft_fn base: 236 208 211 207 194
  io_yft_fn head: 210 204 237 227 196
  io_yft_gr base: 236 210 211 208 197
  io_yft_gr head: 210 205 237 226 199
  io_yft_fn ratio 1.009 pass TRUE NA NA TRUE
  io_yft_gr ratio 1.000 pass TRUE NA NA TRUE
== old-2.log AB-STATUS old-2 0 Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz
  io_yft_fn base: 236 204 211 202 195
  io_yft_fn head: 195 206 237 227 201
  io_yft_gr base: 236 204 211 208 199
  io_yft_gr head: 213 196 237 232 200
  io_yft_fn ratio 1.013 pass TRUE NA NA TRUE
  io_yft_gr ratio 1.024 pass TRUE NA NA TRUE
== old-3.log AB-STATUS old-3 0 AMD EPYC 9V74 80-Core Processor
  io_yft_fn base: 236 204 211 202 199
  io_yft_fn head: 208 199 237 218 195
  io_yft_gr base: 236 208 206 206 206
  io_yft_gr head: 202 199 237 218 200
  io_yft_fn ratio 1.021 pass TRUE NA NA TRUE
  io_yft_gr ratio 0.982 pass TRUE NA NA TRUE
== rise-native-1.log AB-STATUS rise-native-1 1 AMD EPYC 9V45 96-Core Processor
  io_yft_fn base: 224 204 197 207 200
  io_yft_fn head: 260 243 250 252 242
  io_yft_gr base: 224 209 197 206 201
  io_yft_gr head: 260 244 242 254 246
  io_yft_fn ratio 1.229 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.191 pass FALSE NA NA TRUE
== rise-native-2.log AB-STATUS rise-native-2 1 AMD EPYC 7763 64-Core Processor
  io_yft_fn base: 224 205 200 210 199
  io_yft_fn head: 257 247 254 255 242
  io_yft_gr base: 216 204 200 208 198
  io_yft_gr head: 256 251 251 252 252
  io_yft_fn ratio 1.238 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.232 pass FALSE NA NA TRUE
== rise-native-3.log AB-STATUS rise-native-3 1 AMD EPYC 7763 64-Core Processor
  io_yft_fn base: 216 208 197 202 198
  io_yft_fn head: 257 240 246 252 241
  io_yft_gr base: 224 207 200 203 206
  io_yft_gr head: 257 240 248 252 248
  io_yft_fn ratio 1.216 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.206 pass FALSE NA NA TRUE
== rise-r-1.log AB-STATUS rise-r-1 1 Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz
  io_yft_fn base: 224 203 198 201 206
  io_yft_fn head: 278 287 260 293 263
  io_yft_gr base: 224 207 201 207 202
  io_yft_gr head: 275 292 259 288 263
  io_yft_fn ratio 1.373 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.329 pass FALSE NA NA TRUE
== rise-r-2.log AB-STATUS rise-r-2 1 AMD EPYC 7763 64-Core Processor
  io_yft_fn base: 224 207 199 199 206
  io_yft_fn head: 281 289 259 293 263
  io_yft_gr base: 224 204 199 206 199
  io_yft_gr head: 283 292 259 294 263
  io_yft_fn ratio 1.362 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.391 pass FALSE NA NA TRUE
== rise-r-3.log AB-STATUS rise-r-3 1 AMD EPYC 7763 64-Core Processor
  io_yft_fn base: 224 203 199 204 196
  io_yft_fn head: 278 287 259 288 263
  io_yft_gr base: 216 208 200 214 206
  io_yft_gr head: 278 292 260 293 264
  io_yft_fn ratio 1.371 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.336 pass FALSE NA NA TRUE
== smoke.log AB-STATUS smoke 0 Intel(R) Xeon(R) 6973P-C
  opaka_fn base: 102 102 103 104 105
  opaka_fn head: 103 103 103 105 104
  opaka_gr base: 102 102 103 104 104
  opaka_gr head: 103 103 103 105 105
  io_yft_fn base: 236 206 211 206 206
  io_yft_fn head: 195 209 237 213 198
  io_yft_gr base: 236 209 211 203 204
  io_yft_gr head: 204 207 237 218 200
  io_yft_setup base: 229 230 227 228 228 229 230
  io_yft_setup head: 229 230 228 229 229 229 230
  opaka_setup base: 183 183 184 184 185
  opaka_setup head: 182 183 183 183 184
  opaka_walk_gr base: 226 225 225 225 225
  opaka_walk_gr head: 227 227 225 226 225
  io_yft_walk_gr base: 345 347 348 374 373
  io_yft_walk_gr head: 362 359 357 364 365
  opaka_random_walk_gr base: 311 310 310 312 311
  opaka_random_walk_gr head: 311 313 313 312 313
  opaka_fit base: 103
  opaka_fit head: 103
  opaka_fn ratio 1.001 pass TRUE NA NA TRUE
  opaka_gr ratio 1.002 pass TRUE NA NA TRUE
  io_yft_fn ratio 1.015 pass TRUE NA NA TRUE
  io_yft_gr ratio 0.993 pass TRUE NA NA TRUE
  io_yft_setup ratio 1.001 pass TRUE NA NA TRUE
  opaka_setup ratio 0.996 pass TRUE NA NA TRUE
  opaka_walk_gr ratio 1.004 pass TRUE NA NA TRUE
  io_yft_walk_gr ratio 1.041 pass TRUE NA NA TRUE
  opaka_random_walk_gr ratio 1.006 pass TRUE NA NA TRUE
```

## 452 (#361, 127db977) against `dev` ad188e19: the same step, and a failure of this gate too

Hosted run 53220053664, `io_yft_gr`. CI of 452 had 228.8 against 207.4 MiB, the two levels of 442.

* In use after the build: 249.9 MB for both (hosted), 223.2 against 223.1 (local). Highest heap with a collection every 100,000 allocations: 76.4 against 76.5 MB above what was in use.
* Peak RSS over 32 amounts (0 to 1.94 MB): median 214.6 against 213.3 MiB, range 191 to 238 against 193 to 238; difference 1.2, 95% -3.6 to 9.0.
* **The gate of this branch fails the pair:** 223.8 against 202.8 MiB on `gr` (+10.4%). HEAD at the five amounts: 224, 208, 237, 227, 199; BASE: 224, 204, 200, 202, 203.
* Cause: five amounts are few, and a level belongs to revision and amount, so a `dev` with low levels at these five meets every pull request until `dev` changes. Resampled from 192 measurements against this BASE: 4.9% (average 1.5%).
* **Improvement, proposed, not made:** when a case is over the limit on peak RSS after its rounds, measure ten more amounts for both revisions and judge the median of all fifteen. Equivalent code: 0.03% against this BASE, 0.01% on average. Caught: 57% at 25 MiB, 81% at 30, 93% at 35 (five rounds alone: 66, 83, 93%). Only a failing case takes longer: about 4 minutes.
* Not measured: `tmp-361-next` is not in the fork, and 127db977 with a32a3eb2 conflicts in `R/opal-legacy.R`, `dev/CONFIG-SPEC.md` and `dev/ENGINE-SPEC.md`.
* Two jobs of the run (the gate as it is in `dev`) stopped for a reason of the workflow: no packages in the other folder.

```
BASE 32 median 213.3 mean 213.6 min 193 max 238 [224, 195, 214, 233, 202, 232, 209, 215, 201, 222, 217, 221, 209, 203, 218, 213, 202, 218, 207, 227, 231, 193, 200, 202, 212, 209, 235, 201, 214, 238, 215, 204]
HEAD 32 median 214.6 mean 215.9 min 191 max 238 [216, 191, 198, 206, 207, 213, 194, 215, 237, 216, 214, 216, 212, 205, 218, 213, 227, 211, 221, 238, 226, 202, 201, 210, 214, 212, 235, 238, 223, 238, 222, 218]
difference of medians 1.2, 95% -3.6 to 9.0
192 pool median 212.6
five, any base 0.0148
five, this base: limit 223.1 0.04878
more amounts on failure 5 equiv 0.0006 this base 0.0034 caught {15: 0.1, 20: 0.3, 25: 0.58, 30: 0.8, 35: 0.92, 40: 0.97}
more amounts on failure 10 equiv 0.0001 this base 0.0003 caught {15: 0.07, 20: 0.26, 25: 0.57, 30: 0.81, 35: 0.93, 40: 0.97}
more amounts on failure 15 equiv 0.0000 this base 0.0000 caught {15: 0.05, 20: 0.24, 25: 0.58, 30: 0.82, 35: 0.93, 40: 0.97}
five now {15: 0.25, 20: 0.45, 25: 0.66, 30: 0.83, 35: 0.93, 40: 0.97}
15 always 0.000175 {15: 0.12, 20: 0.4, 25: 0.76, 30: 0.95, 35: 0.99, 40: 1.0}
```

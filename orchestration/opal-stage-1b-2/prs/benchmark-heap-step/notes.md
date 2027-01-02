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

## The second step: head bb31cce5 (two commits on `dev` ad188e19; merges with 250cbafb without a conflict)

* Built as ruled: once, ten more amounts, median of all fifteen, same limit, both medians printed, every round kept, peak RSS only. The time limit of the step on pull requests goes from 30 to 60 minutes: it takes up to 22 now, and both IO YFT cases in the second step add 8 to 10.
* My first ten amounts (0.1 to 1.9) had 0.5 MB in common with the first five; a test found it. They are 0.15 to 1.95 now, and everything hosted was measured again with them: run 53226648115. Runs with the earlier amounts: 53222494376, 53224048390 (same results: both rises fail in all four runs, 1.15 to 1.36; the hard case +11.4% after five and +5.5% after fifteen at the worst).
* `tmp-361-next` 41211c3b against `dev` 250cbafb + a32a3eb2, three runs: passes, 0.98 to 1.02. With the gate as it is in `dev` the pair was not measured.
* CONTRIBUTING: the first commit had joined two paragraphs; put right in the second.

Hosted, final amounts, peak RSS in MiB for 0, 0.25, 0.5, 1, 2 and then 0.15 to 1.95 MB held:

```
== next.log AB-STATUS next 0 AMD EPYC 9V45 96-Core Processor
  io_yft_fn base: 231 202 237 227 196
  io_yft_fn head: 225 209 238 227 205
  io_yft_gr base: 225 206 237 224 211
  io_yft_gr head: 225 199 238 227 204
  io_yft_fn ratio 0.991 pass TRUE NA NA TRUE
  io_yft_gr ratio 1.003 pass TRUE NA NA TRUE
== p442.log AB-STATUS p442 0 INTEL(R) XEON(R) PLATINUM 8573C
  io_yft_fn base: 212 209 200 206 201
  io_yft_fn head: 201 202 237 224 200
  io_yft_gr base: 210 209 201 202 201
  io_yft_gr head: 200 204 237 227 200
  io_yft_fn ratio 0.982 pass TRUE NA NA TRUE
  io_yft_gr ratio 1.008 pass TRUE NA NA TRUE
== p452.log AB-STATUS p452 0 AMD EPYC 7763 64-Core Processor
  io_yft_fn base: 224 209 237 201 195
  io_yft_fn head: 224 205 237 227 204
  io_yft_gr base: 224 208 237 209 200
  io_yft_gr head: 224 204 237 232 198
  io_yft_fn ratio 1.070 pass TRUE NA NA TRUE
  io_yft_gr ratio 1.070 pass TRUE NA NA TRUE
== rise-native-1.log AB-STATUS rise-native-1 1 AMD EPYC 9V74 80-Core Processor
  io_yft_fn base: 224 208 237 201 200 212 194 200 212 213 238 200 229 228 216
  io_yft_fn head: 260 247 239 259 252 262 251 261 232 268 258 242 230 262 244
  io_yft_gr base: 224 204 237 207 198 220 196 203 217 205 238 200 236 209 216
  io_yft_gr head: 258 243 251 252 254 254 247 261 241 258 255 241 233 267 241
  io_yft_fn ratio 1.187 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.205 pass FALSE NA NA TRUE
== rise-native-2.log AB-STATUS rise-native-2 1 INTEL(R) XEON(R) PLATINUM 8573C
  io_yft_fn base: 223 205 237 207 199 215 188 200 200 211 238 200 236 227 218
  io_yft_fn head: 256 247 241 259 248 262 247 261 239 269 253 244 230 262 241
  io_yft_gr base: 216 208 236 202 205 215 189 212 216 207 230 198 236 208 220
  io_yft_gr head: 261 248 250 252 242 257 245 267 246 263 259 245 231 267 242
  io_yft_fn ratio 1.177 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.184 pass FALSE NA NA TRUE
== rise-r-1.log AB-STATUS rise-r-1 1 INTEL(R) XEON(R) PLATINUM 8573C
  io_yft_fn base: 224 204 198 202 201 215 184 206 207 213 238 200 236 209 216
  io_yft_fn head: 285 297 280 288 266 275 280 265 282 273 299 251 271 287 274
  io_yft_gr base: 224 210 237 208 205 218 192 200 209 208 230 201 236 209 216
  io_yft_gr head: 286 286 280 294 263 275 280 256 287 273 291 255 276 287 274
  io_yft_fn ratio 1.351 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.338 pass FALSE NA NA TRUE
== rise-r-2.log AB-STATUS rise-r-2 1 AMD EPYC 9V45 96-Core Processor
  io_yft_fn base: 224 207 237 209 195 215 195 201 212 210 227 201 229 220 216
  io_yft_fn head: 285 292 279 288 266 275 278 262 281 292 299 252 271 287 268
  io_yft_gr base: 224 207 237 201 199 218 191 204 212 208 238 208 229 214 215
  io_yft_gr head: 285 281 280 293 264 273 280 260 287 265 304 255 271 287 274
  io_yft_fn ratio 1.317 pass FALSE NA NA TRUE
  io_yft_gr ratio 1.319 pass FALSE NA NA TRUE
164829738284	hard-3	in_progress	
      1 io_yft_fn: peak RSS of HEAD against BASE, median of 5 rounds 248.1 against 207.0 MiB (+19.8%), of all 15 rounds 248.1 against 210.8 MiB (+17.7%): over the limit
      1 io_yft_fn: peak RSS of HEAD against BASE, median of 5 rounds 252.0 against 208.4 MiB (+20.9%), of all 15 rounds 252.0 against 212.4 MiB (+18.7%): over the limit
      1 io_yft_fn: peak RSS of HEAD against BASE, median of 5 rounds 285.2 against 202.4 MiB (+40.9%), of all 15 rounds 279.5 against 206.9 MiB (+35.1%): over the limit
      1 io_yft_fn: peak RSS of HEAD against BASE, median of 5 rounds 285.3 against 208.5 MiB (+36.8%), of all 15 rounds 279.5 against 212.2 MiB (+31.7%): over the limit
      1 io_yft_gr: peak RSS of HEAD against BASE, median of 5 rounds 250.4 against 208.2 MiB (+20.3%), of all 15 rounds 250.4 against 211.6 MiB (+18.4%): over the limit
      1 io_yft_gr: peak RSS of HEAD against BASE, median of 5 rounds 251.9 against 206.6 MiB (+21.9%), of all 15 rounds 251.9 against 209.0 MiB (+20.5%): over the limit
      1 io_yft_gr: peak RSS of HEAD against BASE, median of 5 rounds 281.3 against 206.7 MiB (+36.1%), of all 15 rounds 279.7 against 212.0 MiB (+31.9%): over the limit
      1 io_yft_gr: peak RSS of HEAD against BASE, median of 5 rounds 285.6 against 209.8 MiB (+36.1%), of all 15 rounds 279.6 against 208.9 MiB (+33.8%): over the limit
hard-1.log ('io_yft_fn', 'BASE') [223.9, 207.3, 198.0, 209.8, 201.3, 212.4, 199.0, 211.8, 212.5, 210.7, 227.1, 200.2, 229.2, 214.2, 208.7] 15 five 207.3 all 210.7
hard-1.log ('io_yft_fn', 'HEAD') [216.1, 198.9, 237.2, 218.9, 205.4, 212.5, 200.4, 203.8, 212.4, 213.0, 238.2, 203.2, 229.4, 214.3, 215.0] 15 five 216.1 all 213.0
hard-1.log ('io_yft_gr', 'BASE') [223.9, 203.7, 199.0, 201.5, 207.4, 214.9, 191.1, 205.7, 210.4, 212.5, 227.4, 202.6, 229.3, 209.2, 209.2] 15 five 203.7 all 209.2
hard-1.log ('io_yft_gr', 'HEAD') [224.1, 207.0, 237.2, 227.1, 205.4, 207.6, 206.2, 203.8, 212.3, 212.6, 227.1, 204.0, 229.4, 214.1, 217.9] 15 five 224.1 all 212.6
   io_yft_fn five +4.2% fifteen +1.1%
   io_yft_gr five +10.0% fifteen +1.6%
hard-2.log ('io_yft_fn', 'BASE') [223.8, 207.1, 200.3, 202.1, 200.6, 217.7, 202.3, 203.4, 212.1, 207.5, 226.9, 200.7, 229.2, 208.8, 205.7] 15 five 202.1 all 207.1
hard-2.log ('io_yft_fn', 'HEAD') [216.5, 208.8, 237.4, 232.3, 200.2, 209.9, 201.8, 203.0, 212.2, 208.0, 238.3, 203.5, 229.5, 228.0, 218.1] 15 five 216.5 all 212.2
hard-2.log ('io_yft_gr', 'BASE') [223.9, 203.8, 208.6, 206.6, 199.1, 212.4, 194.0, 203.9, 214.6, 211.8, 226.8, 202.3, 229.1, 208.8, 209.2] 15 five 206.6 all 208.8
hard-2.log ('io_yft_gr', 'HEAD') [223.9, 207.0, 237.5, 227.3, 202.2, 207.8, 200.3, 204.1, 212.5, 207.8, 238.1, 202.4, 229.2, 211.7, 214.9] 15 five 223.9 all 211.7
   io_yft_fn five +7.1% fifteen +2.5%
   io_yft_gr five +8.4% fifteen +1.4%
hard-3.log ('io_yft_fn', 'BASE') [224.0, 209.3, 198.8, 202.5, 199.6, 212.1, 192.8, 203.6, 214.4, 207.3, 226.9, 201.8, 236.1, 227.7, 208.3] 15 five 202.5 all 208.3
hard-3.log ('io_yft_fn', 'HEAD') [216.0, 200.5, 237.3, 232.3, 200.7, 212.8, 198.5, 203.8, 215.0, 207.8, 238.3, 201.1, 229.1, 219.9, 215.0] 15 five 216.0 all 215.0
hard-3.log ('io_yft_gr', 'BASE') [216.1, 204.9, 198.9, 214.4, 206.1, 214.6, 194.2, 203.5, 212.1, 207.5, 230.0, 202.0, 235.3, 213.8, 208.4] 15 five 206.1 all 208.4
hard-3.log ('io_yft_gr', 'HEAD') [223.9, 209.4, 237.2, 224.2, 205.1, 212.3, 204.9, 209.1, 212.4, 210.2, 227.1, 205.8, 236.3, 212.8, 215.0] 15 five 223.9 all 212.4
   io_yft_fn five +6.7% fifteen +3.2%
   io_yft_gr five +8.6% fifteen +1.9%
```

The detection table (`today`: one level for each revision; `five`: the first step alone; `two`: both steps):

```
192 96 212.55 212.6
average today {0: 11.19, 15: 35.77, 25: 59.34, 35: 78.38}
average five {0: 1.54, 15: 24.62, 25: 66.23, 35: 92.96}
average two {0: 0.0, 15: 7.25, 25: 56.98, 35: 92.74}
ad188e19 today {0: 13.93, 15: 47.44, 25: 79.24, 35: 97.44}
ad188e19 five {0: 4.88, 15: 76.52, 25: 99.84, 35: 100.0}
ad188e19 two {0: 0.06, 15: 37.32, 25: 92.25, 35: 99.89}
```

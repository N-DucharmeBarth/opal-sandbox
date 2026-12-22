<!-- Gemini review of opal ENGINE-SPEC (branch 296-engine-spec, 14d5618c), run by the user 2026-12-22; local paths shortened -->

# Independent Specification Review: `opal` Stage 1b Engine (`dev/ENGINE-SPEC.md`)

- **Reviewed branch / commit (`fork/296-engine-spec`)**: `14d5618c552f15b6545c3c8d5ab39bf710f9b228`
- **Merged review tree (`fork/296-engine-spec` + `fork/design-wave-3`, PR #367)**: `fcc17298e33f8e2054d54a2519507f6b92b6e1df`
- **Primary document**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1-L1208), checked against [DESIGN.md](dev/DESIGN.md#L1-L1211), [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1-L2687), and the 0.2.x reference engine in `R/`.

---

## 1. Verdict

Coding can start immediately on the form registry (`#297`), plain-R `engine_inputs` (`#298`), and the deterministic walk (`#299`), whose mathematics reproduces `opal` 0.2.0 to $10^{-15}$ relative error across annual, seasonal, and quarterly multi-fleet models, provided the blocking defects below are patched before likelihoods, simulation, and the cap land. The three problems that matter most are: (1) evaluating random-effect densities at the end of `engine()` ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L434-L450)) crashes RTMB's `simulate()` because `z` enters the walk as an unsimulated `simref` object, while Dirichlet simulation before `add_to_comp` (`R54`) underflows tail bins to exact `0` (`-Inf` log-density and $+100\%$ refit bias in $\theta$); (2) the harvest-rate cap formula ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L505-L506)) suffers catastrophic cancellation at small $h_{\max}$ (violating `R50`'s $10^{-10}$ tolerance) and goes strictly negative ($\text{cap} = -205$) when `#351` tests softer sharpness values; and (3) `R7`/`R54`/`R56` directly contradict `#309`/`#312` on OSA count rounding, sample-size integerisation in `simulate()`, and a `"full"` simulation build, while Section 12's issue sequence violates `R49` and has circular code dependencies. Fixing these five blocking items and seven underspecified interfaces requires small, surgical edits to the specification rather than any redesign.

---

## 2. Findings

### Blocking (wrong mathematics, runtime crash as written, or mutually contradictory rules)

#### B1 — Random-effect densities placed after the walk crash `simulate()` in RTMB
- **Preset**: Both presets (`random` deviations under Laplace / `simulate()` / `opal_simulate()`).
- **Rule & quote**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L434-L450) (§4.2; see also `R7` line 159, `R52` line 138, `#300` line 1068, `#363` line 1083):
  > `rdev = r0 + M z;  b = section 7`
  > ...
  > `likelihoods from V and A (section 6);  priors;  penalties`
- **Failing example (`Verified` in RTMB)**: When `rdev_est` (`z`) or `init_rdev_a` is passed via `MakeADFun(..., random = "rdev_est")`, RTMB passes `z` into `engine()` during `obj$simulate()` as an unpopulated S4 `simref` reference. It remains unpopulated until `dnorm(z, 0, sigma_r, log = TRUE)` executes and writes simulated draws into `z`. With `rdev = r0 + M z` on line 434 and the deviation density evaluated on line 450, `M %*% z` throws `Error in M %*% z : requires numeric/complex matrix/vector arguments`, and even scalar indexing `r0 + w * z[col]` throws `Error: Class 'simref' does not allow operation '+' (argument must be fully simulated)`.
- **Smallest change**: Move the random-effect / deviation density evaluation (`-sum(dnorm(z, 0, sigma_r, log = TRUE))` and initial-age deviation density) **above** `rdev = r0 + M z` and `initial state (4.3)` in §4.2, with a one-sentence note that RTMB `simulate()` populates `simref` random effects at their density call.

---

#### B2 — Harvest-rate cap formula loses 11 digits at small `hmax` and goes negative (`cap = -205`) at softer sharpness
- **Preset**: Both presets (`R26` applies to both presets).
- **Rule & quote**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L505-L506) (§5; see also `R26` lines 519–526, `R29` lines 544–550, `#351` line 1079):
  > `hcap    = 1 - eps * log(exp((1 - hmax) / eps) + 2)         # by logspace_add()`
  > `cap     = (hcap + 1e-12) / (hmax + 1e-12)      # 1e-12: 0 / 0 when hmax is 0`
- **Failing example (`Verified` algebraically and in R/RTMB)**:
  1. **Negative cap under `#351`'s sharpness sweep**: Exactly at $h_{\max} = 0$, $h_{\text{cap}}(0) = 1 - \varepsilon \ln(e^{1/\varepsilon} + 2) = -\varepsilon \ln(1 + 2 e^{-1/\varepsilon}) < 0$ for every $\varepsilon > 0$. It underflows to `0` in IEEE double only when $\varepsilon \le 0.027$ ($1/\varepsilon \ge 37$). `R29` and `#351` sweep $1/\varepsilon$ in MCMC around Kim (2026)'s $1/\varepsilon = 50$ ($\varepsilon = 0.02$). At $1/\varepsilon = 20$ ($\varepsilon = 0.05$) and $h_{\max} = 0$ (or $10^{-13}$), $h_{\text{cap}} = -2.061 \times 10^{-10}$, giving `cap = (-2.061e-10 + 1e-12) / 1e-12 = -205.12`. This makes fleet harvest rates negative, adds negative catch into composition accumulator `A` (`log(p) = NaN`), and **creates fish** in `N = N * (1 - H * cap)`.
  2. **Catastrophic cancellation at `eps = 0.001`**: Subtracting `eps * logspace_add((1 - hmax)/eps, log(2))` from `1` cancels all leading digits of `hmax` when `hmax` is small:
     - At `hmax = 1e-10`: `cap - 1 = +8.19e-8` (violates `R50`'s `1e-10` tolerance and `#351`'s `"No change while hmax is below 0.96"`).
     - At `hmax = 1e-13`: `cap - 1 = +2.83e-5`, and the AD derivative $\mathrm{d}(h \cdot \text{cap})/\mathrm{d}(\log h)$ has $2.6 \times 10^{-5}$ relative error.
     - At `hmax = 1e-17`: `1 - hmax == 1` in IEEE double, so `hcap = 0` and `cap = 1 - 1e-5`. Even in bundled `io_yft_data` ($\min u = 6.17 \times 10^{-6}$), this cancellation introduces a $1.29 \times 10^{-13}$ discrepancy in predicted catch vs `do_dynamics()`.
- **Smallest change**: Compute `cap` directly in reciprocal form with $h_{\lim} = 1 - \varepsilon \ln 2$:
  ```
  hlim = 1 - eps * log(2)
  cap  = 1 / (1 + eps * logspace_add(0, (hmax / hlim - 1) / eps))
  ```
  Algebraically, for all $h_{\max} \ge 0$ and all $\varepsilon > 0$, $\text{cap} \in (0, 1]$ strictly, $h_{\max} \cdot \text{cap}$ is strictly increasing with $\lim_{h_{\max}\to\infty} h_{\max}\cdot\text{cap} = h_{\lim} < 1$, no `1e-12` shift is needed at `0`, `cap == 1` bit-for-bit for $h_{\max} \le 0.96 h_{\lim}$ at $\varepsilon = 0.001$, and $1 - h_{\max}\cdot\text{cap} = 6.931\times 10^{-4} > 0$ at $h_{\max} = 10^{13}, 10^{17}, 10^{200}$.

---

#### B3 — Direct contradictions between `R7`/`R54`/`R56` and `#309`/`#312` on OSA residuals, `"full"` simulation build, and multinomial `n` rounding
- **Preset**: Both presets.
- **Rule & quote**:
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L159-L165) (`R7`):
    > `There are no separate forms or builds for a purpose.` ...
    > `| simulation (simref) | simulate(), opal_simulate() (#363) | every cell | n rounded (R56); prediction before the constant where setup adds it to the data (R54) |`
    > `| residuals (osa) | opal_osa(), any later residual method | every cell | whole counts, density split into conditionals |`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L643-L644) (`R56`):
    > `Residuals need whole counts. They use the data rounded as under the legacy preset`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1075-L1078) (`#309`, `#312`):
    > `#309 removal | ... residuals and simulation equal the reference on every bundled model (R52), simulation from the "full" build, which keeps the constant`
    > `#312 downstream | Each function equals its 0.2.0 result; opal_osa() uses every cell, and whole counts (R7, R56)`
- **Failing example (`Verified` on all bundled models against `R/opal-residuals.R` and `R/likelihoods.R`)**: Three requirements cannot simultaneously hold:
  1. **OSA count rounding vs 0.2.1 reference**: All bundled models use `"multinomial"`. In 0.2.0/0.2.1 ([opal-residuals.R](R/opal-residuals.R#L18)), fixed-effect multinomial OSA rounds each bin independently via `floor(observed + 0.5)` (changing sample totals), whereas random-effect multinomial OSA ([opal-residuals.R](R/opal-residuals.R#L204-L210)) passes **unrounded** `lf_obs_flat` directly to `oneStepPredict()`. Neither uses `R56`'s largest-remainder `.opal_integerize_composition()`. On bundled data, `floor(x + 0.5)` disagrees with `.opal_integerize_composition()` on **48/82** samples in `opakapaka`, **809/1,114** in `io_yft`, and **191/568** LF + **518/1,194** WF samples in `opal_baseline`. In addition, `R7` line 160 says `"whole counts"` for `osa` without excluding continuous `"dirichlet"` proportions in $(0, 1)$.
  2. **`"full"` build vs `R7` & `R54`**: `#309` requires `simulation from the "full" build, which keeps the constant` (an artefact of 0.2.x's `opal_likelihood_form = "full"`), whereas `R7` abolishes separate builds and `R54` (lines 683–687) specifies that `simulate()` draws from `y / sum(y)` *before* `add_to_comp` for the multinomial under both presets.
  3. **Multinomial `simulate()` sample size vs 0.2.1 reference (and `round` vs half-up)**: In 0.2.1 ([likelihoods.R](R/likelihoods.R#L227)), `RTMB::dmultinom(x = obs_i, prob = pred)` omits `size`, so C `rmultinom` truncates `as.integer(sum(obs_i))`. Floating-point drift after `add_to_comp` turns integer `n = 100` into `sum(obs_i) = 100 - 1.42e-14 -> 99`, and `n = 4.6 -> 4`. Consequently, 0.2.1's simulated sample sizes differ from `floor(n + 0.5)` on **44/82** `opakapaka`, **430/1,114** `io_yft`, and **120/568** LF + **329/1,194** WF `opal_baseline` samples. Also, `R56` says `n is rounded` without naming `floor(n + 0.5)` (0.2.0's rule, [prep-lf.R](R/prep-lf.R#L48)) vs R's round-to-even `round(4.5) == 4` (contradicting line 1020, where `4.5` rounds to `5`).
- **Smallest change**:
  1. In `#309` (line 1075), delete `simulation from the "full" build, which keeps the constant`, and state that `simulate()` and `opal_osa()` follow `R7`, `R54`, and `R56` (noting the intentional change from 0.2.1's `as.integer(sum(x))` truncation in `simulate()`, `add_to_comp` removal in multinomial `simulate()`, and `floor(x + 0.5)` / unrounded counts in `opal_osa()`), and add that row to `R49`'s change table.
  2. In `R7` (line 160), change `"whole counts"` to `"whole counts for multinomial and Dirichlet-multinomial (R56); proportions for Dirichlet"`.
  3. In `R56` (line 641), specify `as.integer(floor(n + 0.5))` explicitly and pass `size = n_int` in the multinomial `simref` branch.
- **Question for project lead**: For `opal_osa()` and `simulate()` on legacy-preset multinomial models (`#309`, `#312`), should stage 1b:
  - **(Option A — Recommended, matches `R7`/`R54`/`R56`)** use `.opal_integerize_composition()` with `floor(n + 0.5)` for both FE and RE OSA and draw `floor(n + 0.5)` fish from `y / sum(y)` in `simulate()`, updating the `#309`/`#312` parity wording; or
  - **(Option B)** preserve 0.2.1's `floor(x + 0.5)` FE OSA, unrounded RE OSA, and `as.integer(sum(x))` with `add_to_comp` under the legacy preset?

---

#### B4 — Dirichlet simulation before `add_to_comp` (`R54`) produces exact zeros (`-Inf` log-density) and $+100\%$ refit bias in `theta`
- **Preset**: Both presets.
- **Rule & quote**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L682-L687) (`R54`; see also `R7` line 159, `R52` line 138, `#300` line 1068, `#363` line 1083):
  > `For the multinomial and the Dirichlet, setup adds the same constant to the observed proportions of each sample under both presets ... Simulation for a refit draws from the prediction before the constant, y / sum(y), where setup adds it to the new data ... simulate() on the fitted object follows the same rule, in the simulation branch (R7).`
- **Failing example (`Verified` in R)**: Take a 20-bin length composition with Gaussian selectivity (`mu = 10`, `sd = 1.5`), `n = 200`, `theta = 10`, and `add_to_comp = 1e-8` (or `1e-3`). Unlike multinomial counts (which enter linearly via $x_k \ln p_k$), Dirichlet observations enter via $(\alpha_k - 1) \ln x_k$, where $\mathbb{E}[\ln X_k] = \psi(\alpha_k) - \psi(\alpha_0)$.
  1. Drawing from `q = y / sum(y)` *before* `add_to_comp` gives tail shapes $\alpha_k = n \theta q_k \approx 2 \times 10^{-8}$, for which `rgamma` in `RTMBdist::rdirichlet` underflows in IEEE double to **exact `0.0`** in **22.2%** of simulated cells. On `simulate()`'s raw output, `ddirichlet` is `-Inf` (or `+Inf` when $\alpha_k < 1$) and `.opal_composition_pit()` fails because $0 \notin (0, 1)^{K-1}$.
  2. When `opal_setup()` subsequently adds `a` to the simulated proportions (`(x_sim + a) / (1 + K a)`), $\ln(0 + a) = \ln a$ replaces $\psi(\alpha_k) \approx -1/\alpha_k \approx -5 \times 10^7$, severely understating tail dispersion: refitting 200 simulated samples estimates $\hat{\theta} = \mathbf{20.4}$ at $a = 10^{-8}$ and $\hat{\theta} = \mathbf{23.4}$ at $a = 10^{-3}$ for true $\theta = \mathbf{10.0}$ ($>100\%$ upward bias), failing `#363`'s parameter-recovery requirement. (Even drawing *with* $a = 10^{-8}$ still underflows 16% of cells because $n \theta a = 2 \times 10^{-5}$ makes $U^{1/\alpha_k} = 0$ in double.)
- **Smallest change**: In `R54` (lines 682–687), restrict drawing before `add_to_comp` to `"multinomial"` (and legacy `"dirichlet_multinomial"`), and state that `"dirichlet"` is simulated on the simplex *with* `add_to_comp` already in `p` (matching its fitted density `ddirichlet(x, n * theta * p)` without adding `a` a second time on refit, and clamping `rgamma` draws below `.Machine$double.xmin` to `.Machine$double.xmin` before normalising so `simulate()` never returns exact `0`).
- **Question for project lead**: Because `Dirichlet(n * theta * p)` underflows to exact `0` in IEEE double whenever $n \theta p_k \lesssim 10^{-3}$ (even with `add_to_comp = 1e-8`), how should `R54` / `#363` define Dirichlet simulation and refit:
  - **(Option A — Recommended)** simulate from `Dirichlet(n * theta * p)` with `add_to_comp` included (clamping subnormal gamma variates above `0`), and on refit do not add `add_to_comp` again (or document that Dirichlet parameter recovery requires $n \theta \cdot \text{add\_to\_comp} \gtrsim 0.05$); or
  - **(Option B)** add `add_to_comp` on predictions only for `"dirichlet"` (as decided for `"dirichlet_multinomial"`) and clamp exact zeros in observed data?

---

#### B5 — Section 12 issue sequence has circular dependencies and violates `R49`
- **Preset**: Both presets.
- **Rule & quote**:
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1027-L1029) (`R49`):
    > `All numerical changes of the stage land before #309, so stored fits are regenerated once, under v7, with one NEWS section.`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1065-L1086) (§12 table order: `#297`, `#298`, `#299`, `#300`, `#301`, `#302`, `#303`, `#304`, `#307`, `#308`, `#309`, `#310`, `#311`, `#312`, `#351`–`#364`).
- **Failing example (`Verified` against `R/` call graph)**:
  1. **`#299` (3rd) depends on `#307` (9th), `#300` (4th), and `#351` (15th)**: `#299` ("engine core") requires `"Equal to the reference"`, `"a Laplace value that does not depend on earlier evaluations (#232)"`, and `"tape and time no worse than 0.2.0 beyond the cap's allowance (R28)"`. Evaluating an objective, gradient, or Laplace integral requires `#300` (likelihoods & priors); `"reference"` is built in `#307`; and the cap (`R28`) is `#351`.
  2. **`#301` (5th) depends on `#311` (13th) and `#312` (14th)**: `#301` requires `"fits, phases, MCMC, profiles, save and read equal the 0.2.0 object's; no configuration reaches the adapter"`. `opal_fit()` and `opal_mcmc()` run `opal_diagnose()` / `opal_check()` ([opal-fit.R](R/opal-fit.R#L247)), which read 0.2.0's `data$catch_obs_ysf` and `report$number_ysa` until `#312` ports validation, and `#312` (`R47`) reads `get_*()` from `#311`.
  3. **`#309` (11th) precedes `#310`–`#312` and `#351`–`#362`**: `#309` deletes `opal_model()`, `do_dynamics()`, and `.opal_adapter()`, which immediately breaks `project_dynamics()` (`#310`), `opal_msy()` / plots / diagnostics (`#312`), and violates `R49` because `#351` (cap), `#352` (`add_to_comp`), `#361` (deviation map), and `#310` (`b` of future deviations) are listed after `#309`.
- **Smallest change**: State explicitly in §12 whether the table is sorted by issue number or execution order, and give a valid DAG execution order:
  `#307` $\to$ `#297` $\to$ `#298` (+ `#360`) $\to$ `#299` (walk + numeric/AD state tests) $\to$ `#300` (+ `#352`, `#364`) $\to$ `#351` $\to$ `#361` (+ `#362`) $\to$ `#302` $\to$ `#304` $\to$ `#308` $\to$ `#303` $\to$ `#311` $\to$ `#310` $\to$ `#312` (+ `#281`, `#301`, `#363`) $\to$ `#309` (last, per `R49`).

---

### Should-Fix (two programmers would build different things, or a workflow silently breaks)

#### S1 — `OBS()` cannot be called per record in a loop over `composition_records`; flat `OBS` storage in `engine_inputs` is unspecified
- **Preset**: Both presets.
- **Rule & quote**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L152-L154) (`R7`) and [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L376-L380) (§3.4):
  > `Observations are marked with OBS(), and RTMB gives simulated and residual data classes of their own (simref, osa)`
  > `composition_records: record, accumulator, component, n (effective sample size), scheme (rebinning to the sample's bins), the observed counts, distribution...`
- **Failing example (`Verified` in RTMB)**: In RTMB, `OBS(x)` binds a named variable in `getAll()`'s environment and registers it once. Calling `cnt <- OBS(cnt)` inside a loop over `composition_records` fails on record 2 with `Error in OBS(cnt) : A simulation can only be assigned to once!`. Moreover, when `OBS()` wraps a vector, RTMB tapes it as data on the AD graph during `MakeADFun(..., random = ...)`, so testing `x > 0` inside the density fails (`Error: invalid 'type' (list) of argument`); `keep` indices must come from `composition_records` (`R30` line 583). Conversely, we verified in RTMB that storing flat top-level vector(s) (e.g. `index_obs`, `comp_obs`) in `engine_inputs`, calling `OBS()` once per vector, and slicing `comp_obs[start:end]` per record **preserves** `simref` and `osa` classes and even supports mixed discrete (`multinomial`/`dirichlet_multinomial`) and continuous (`dirichlet`) subsets in `oneStepPredict()`.
- **Smallest change**: Replace `"the observed counts"` in §3.4's `composition_records` with integer `obs_start`, `obs_end` (and `nonzero_idx` for `R31`) indexing into a top-level flat numeric vector `comp_obs` in `engine_inputs` (and similarly `index_obs` for `index_records`), marked once with `OBS()` at the top of `engine()`. Specify whether `opal_osa()` calls `oneStepPredict()` once per distribution kind (discrete `method = "oneStepGeneric", discrete = TRUE` vs continuous `discrete = FALSE`) using `subset` indices into `comp_obs`.

---

#### S2 — Multinomial `"Lean"` shortcut omits the `lgamma` normalising constant, and §6 / `R9` leave `"lean constants"` and the DM `lgamma` equation unstated
- **Preset**: Both presets.
- **Rule & quote**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L582) (`R30`; see also `R9` line 177, §6 lines 608–615, `R56` line 638):
  > `| Lean | multiplies counts by the log prediction | the density, multinomial | fitting |`
- **Failing example (`Verified` in R)**: For $x = (12, 18, 0)$, $-\sum_{x_k>0} x_k \ln p_k = 30.89$ whereas $-\ln\text{Multinomial}(x \mid 30, p) = 2.71$, differing by $\ln\Gamma(n + 1) - \sum_k \ln\Gamma(x_k + 1) = 28.18$. Omitting this constant violates `R30` (`1e-10` objective equality to plain `dmultinom`), breaks legacy 0.2.0 objective parity (`R50`), and corrupts `opal_data_weights()` (`share = nll / total`, [opal-data-weights.R](R/opal-data-weights.R#L28)). Meanwhile `R9` (line 177) groups `"lean constants"` under constants derived from `"the parameter map"`, which data-only multinomial factorial constants do not depend on. And §6 / `R56` never write out the unrounded DM log-density formula, where `R31`'s zero-cell skipping holds **only** if written with `lgamma(theta) - lgamma(n + theta)` rather than `sum(alpha[keep])`:
  $$\ln f_{\text{DM}}(x \mid n, p, \theta) = \ln\Gamma(n + 1) - \sum_{k: x_k > 0}\ln\Gamma(x_k + 1) + \ln\Gamma(\theta) - \ln\Gamma(n + \theta) + \sum_{k: x_k > 0}\bigl[\ln\Gamma(x_k + \theta p_k) - \ln\Gamma(\theta p_k)\bigr].$$
- **Smallest change**: Add precomputed `log_norm = lgamma(n + 1) - sum(lgamma(counts + 1))` to `R30`'s `Lean` row (and `composition_records`), write out the exact `lgamma` equation for unrounded DM in §6, and clarify what `"lean constants"` in `R9` refers to (or remove it from `R9` if it meant `log_norm`).

---

#### S3 — `R35`, `R33`, `R9`, and `R6` break three recruitment-deviation workflows (`init_from()` after Laplace, `opal_profile()` over a deviation, and `"per_year"` `b` indexing)
- **Preset**: Default preset (and Laplace/MCMC under legacy preset for item 1).
- **Rule & quote**:
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L708-L711) (`R33`):
    > `Fixed means estimate = FALSE; a deviation held only by its phase keeps its column, density term and b. By decision (2026-12-22) a fixed deviation is therefore left out of the penalty`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L755-L763) (`R35`):
    > `| fixed at another value (init_from() with estimate = FALSE) | the b it came with |` ...
    > `A profile over a deviation does not change its b either, also at 0.` ...
    > `In the first row b is diag(M M') over the estimated columns, under both presets.`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L134-L136) (`R6`):
    > `On an object made from a setup, opal_update() of data, parameters, map or bounds is an error`
- **Failing example (`Verified` against `R/opal-sensitivity.R` and `CONFIG-SPEC.md` §7.2)**:
  1. **`init_from()` after a Laplace fit loses `b = 1` (and Laplace fixed rows get `b = 0`)**: Suppose `cfg` has an imported ramp (`b = 0.35` at year 2020), which Laplace sets aside for `b = 1` (`R35`). `init_from(cfg, fit)` ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1867-L1885)) copies estimated parameter `init` values only—not `recruitment_bias_adjustment`. If the user then fixes year 2020 (`estimate = FALSE`), penalised refit reads `0.35` instead of `1`, and Laplace refit reads `diag(M M') = 0` (since row 2020 of `M` is zero when `estimate = FALSE`!), jumping recruitment by $+12.4\%$ or $+19.7\%$ at $\sigma_r = 0.6$.
  2. **`opal_profile()` over a deviation jumps at the MLE and hits `R6`**: Profiling fixes one parameter at grid points around its MLE and checks `delta = nll(grid) - nll(MLE) == 0` at the MLE. First, `opal_profile()` ([opal-sensitivity.R](R/opal-sensitivity.R#L74)) currently calls `opal_update(x, parameters =, map =, bounds =)`, which `R6` turns into an error! Second, if `opal_profile()` maps off the profiled deviation and `R9` recomputes `M` and `b`, dropping its `N(0, sigma_r)` term (`R33`) shifts `nll` by $-\ln\phi(\hat{z}_i; 0, \sigma_r) \ne 0$ at the MLE.
  3. **`"per_year"` `b` indexing**: Under `"per_year"`, `R34` (line 741) indexes `recruitment_bias_adjustment` by model year `1..n_year`, whereas §4.2 (line 446) indexes `b[i]` by settlement event `1..n_step`.
- **Smallest change**:
  1. State that `init_from(cfg, fit)` also writes the fit's active `b` (`1` for a Laplace fit) into `recruitment_bias_adjustment` / `initial_bias_adjustment`, and in `R35` line 762 add `+ b_fixed` for rows fixed at a non-zero value so they keep `the b they came with` in Laplace/MCMC too.
  2. State in `R9`/`R33`/`R35` that `opal_profile()` uses an internal runtime rebuild (exempt from `R6`) where a map-pinned parameter retains its `M` column, density term, prior, and `b` (matching phase-held parameters in `R33`).
  3. State in `R34`/`R35` that under `"per_year"`, setup expands annual `recruitment_bias_adjustment` rows to settlement events by spawning model year.

---

#### S4 — `R46` `project_rec_devs()` contradicts `R33` on `M` dimensions vs fixed deviations, and `R46`/`R47` leave projection signatures and `n_proj` units unspecified
- **Preset**: Both presets.
- **Rule & quote**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L958-L974) (`R46`, `R47`):
  > `project_rec_devs() fits its time series to rdev, not to rdev_est, one value per column of M, from the first to the last deviation estimated on its own; one fixed between them keeps its place and value.` ...
  > `R47. Functions downstream of a fit (projections, MSY, residuals, sensitivity, validation, comparison, plots) read the engine inputs, the stored configuration or the get_*() tables. No 0.2.0-shaped data list or report is built for them (#312).`
- **Failing example (`Verified` against `R33` and `R/projections.R`)**:
  1. **Dimension contradiction in `R46`**: By `R33` (lines 703–704, 719), `rdev` has `nrow(M)` entries (`n_step`, i.e. 4 identical entries per year on a quarterly `"per_year"` model!), whereas `M` has one column per *estimated* deviation—so a deviation fixed in the middle (`estimate = FALSE`) has **no column in `M`**. A programmer cannot simultaneously read `rdev`, take `"one value per column of M"`, and keep `"one fixed between them"`. What is meant is one value per `recruitment_deviation` row in `cfg$parameters` (`n_step` under `"per_step"`, `n_year` under `"per_year"`). Also, lines 965–966 (`starts after the last deviation used, and its values for the left-out years at the end are dropped`) must state that ARIMA simulates `n_left_out + n_proj` values from the end of the kept window and drops the first `n_left_out` (covering historical left-out steps) so `n_proj` future values remain.
  2. **Unspecified projection I/O under `R47`**: Today's `opal_project()` / `project_dynamics()` ([projections.R](R/projections.R#L379-L410)) takes `n_proj` steps, `[n_proj, n_season, n_fishery]` catch, and returns `do_dynamics()`'s 0.2.0 array report (`number_ysa`, `spawning_biomass_y`, `catch_pred_ysf`), which `R47` forbids. Neither `R46` nor `R47` states: (i) whether `n_proj` and user-supplied `catch` are per **step** or per **year** on a quarterly model (`dt = 1/4`), or (ii) what structure `opal_project()` returns and `get_*()` / `plot_projections()` read.
- **Smallest change**: In `R46`, replace `"to rdev, not to rdev_est, one value per column of M"` with `"to the resolved recruitment_deviation series (one value per step under 'per_step' or per model year under 'per_year', reading r0 for fixed rows and the shared z for estimated rows)"`, state `n_left_out + n_proj` simulation length, and specify `opal_project()`'s input time unit (`steps` vs `years`) and output structure (`get_*()`-compatible tables or projection object).

---

#### S5 — Scenario 1 & 2 gaps: `legacy_sample_collision` vs `opal_data()` uniqueness, and seasonal `initial_f` / catch-share representation
- **Preset**: Legacy and default presets (`#300`, `#308`, `R23`, `R42`).
- **Rule & quote**:
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L74-L75) (§1):
    > `The one-sample limit on compositions (#347: one sample per fleet, type and step) goes with #300. So do legacy_sample_collision`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L475-L477) (`R23`) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L873-L883) (`R42`):
    > `Under the default preset initial_f is an annual rate applied once per step as initial_f x dt, however many pulses the step has (proposed, #296). Under the legacy preset it acts once per season, as in 0.2.0.`
    > `0.2.0's seasons (n_season above 1) import as dt = 1 with one catch pulse per season at fraction (s - 1) / n_season`
- **Failing example (`Verified` against `R/opal-data.R`, `R/opal-legacy.R`, and `CONFIG-SPEC.md` §§3.4, 5.12)**:
  1. **`legacy_sample_collision` (`#300`)**: `opal_data()` ([opal-data.R](R/opal-data.R#L240-L275), [CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L337-L355)) keys `data$compositions` uniquely by `(fleet, type, year, month, season, sex)` and rejects duplicates (`data_duplicate`) or overlapping time spans (`data_time_overlap`). A 0.2.0 data list has only integer `lf_year` (no `month` or sample ID), and on a monthly calendar (`dt = 1/12`) a step has only 1 month—so `opal_from_legacy()` **cannot** place two samples of the same `(fleet, type, step)` into `opal_data()$compositions` without an explicit `sample` key column or season/sub-step rule!
  2. **Seasonal `initial_f` in `engine_inputs` (`R4` + `R23`) and double `dt` scaling**: Under `R4`, `engine()` cannot read `cfg` or test presets, and step 1 has **zero** rows in `removals` whenever `first_catch_step > 1` (§3.2 line 308)—so `engine()` cannot infer `n_season` from step 1's removals! `engine_inputs` needs an explicit field (e.g. `options$init_f_pulses`: `1L` under default, `n_season` under legacy, with fleet selectivity version of step 1). Also, `R19` ([CONFIG-SPEC.md](dev/CONFIG-SPEC.md#L1217)) **already** converts `initial_f` to `log(F * dt)` in setup, so `R23`'s `"applied once per step as initial_f x dt"` must clarify natural-unit `initial_f` so the engine does not multiply `exp(log_F_init)` by `dt` a second time.
  3. **Seasonal catch shares on import (`R42`)**: In 0.2.0, `catch_obs_ysf[y, s, f]` varies across seasons in every year $y$. Neither `R42` nor `CONFIG-SPEC` §8.2 specifies whether `opal_from_legacy()` imports `catch_obs_ysf` via `data$seasons` (synthetic $12/n_{\text{season}}$-month seasons, which fails if $12 \bmod n_{\text{season}} \ne 0$, e.g. $n_{\text{season}} = 5$) or via annual `data$catch` summed over $s$ plus per-step `cfg$timing` rows (`year = NA, step = y, fraction = (s - 1)/n_season, share = c_{y,s}/sum_s c_{y,s}`, with zero-catch years handled cleanly under `.opal_setup_check_catch_shares()`).
- **Smallest change**: (1) Specify how `data$compositions` keys multiple samples in the same `(fleet, type, step)` when `month` is absent or `dt = 1/12`; (2) add `init_f_pulses` (and step-1 fleet selectivity lookup) to `engine_inputs$options` and clarify in `R23` that `R19` already scaled `log_F_init` by `dt`; (3) state in `R42` whether `opal_from_legacy()` uses `data$seasons` (requiring $n_{\text{season}} \mid 12$) or annual `data$catch` + per-step `cfg$timing` shares.

---

#### S6 — Scenario 3 gaps: phased random-effect warm-starting (`#281`) and `get_*()` signatures & quarterly aggregations (`R44`)
- **Preset**: Both presets.
- **Rule & quote**:
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L71) (§1): `| stage_random_effects | random rows that are free before the last phase | random effects on other parameters | #281 |`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L906-L936) (`R44`):
    > `Common columns first: year (model year), step, t (calendar time of the value), sex, area (NA in stage 1b), then the columns below, then value; draw is added for draws.` ...
    > `Age classes are grouped into ages in years for annual tables; F at a year of age is the unweighted mean over its age classes (proposed, #311).`
- **Failing example (`Verified` against `R/opal-phases.R` and `R/opal-object.R`)**:
  1. **`#281` phased random effects has no engine/runtime rule**: When `rdev_est` is estimated as penalised fixed effects in Phase 1 (`b` = ramp or `1`, `random = NULL`) and integrated via Laplace in Phase 2 (`random = "rdev_est"`, `b = 1`), `.opal_runtime_reset_random()` ([opal-object.R](R/opal-object.R#L525)) currently resets random effects to `cfg` initial `0` rather than seeding Laplace's inner Newton solver with Phase 1's penalised estimates! Nothing in `ENGINE-SPEC` states how Phase $k-1$'s `rdev_est` feeds Phase $k$.
  2. **`get_*()` underspecified contracts (`R44`)**: Two programmers writing `#311` must guess six things:
     - **Function signatures**: argument names (`x`, `by = c("step", "year")`?, `source = c("fit", "draws")` when an `opal_obj` has both `$fit` and `$mcmc`?, `quantity` filter on `get_ssb()` and `get_f()`?).
     - **Age-class to integer-year grouping when `min_age = dt`**: On a quarterly model (`dt = 0.25`, `n_age = 40`, default `min_age = 0.25`), age classes have ages $0.25, 0.50, \dots, 10.00$. Grouping by `floor(age)` produces **11** groups (`0..10`) of sizes `(3, 4, ..., 4, 1)` where the plus group is alone in age `10`! Grouping by `ceiling(age)` (when `min_age = dt`) or `floor(age)` (when `min_age = 0`), i.e. `(a - 1L) %/% round(1 / dt) + (min_age == 0 ? 0L : 1L)`, produces **10** equal 4-quarter cohorts.
     - **`get_numbers()` step count & annual age sum**: Does `get_numbers()` by step have `S` rows (`step = 1..S` at fraction 0) or `S + 1` rows (including the `terminal` record at `step = S + 1`, matching `get_ssb()` and `get_recruitment()`)? And in annual mode, are the 4 age classes of an integer year **summed** at the start of the year?
     - **`get_recruitment()` annual summary in year `last_year + 1`**: Because deviation $S$ settles at the start of `step = S + 1` (model year `last_year + 1`, quarter 1 only), summing by model year yields a 1-quarter sum in `last_year + 1` after 4-quarter sums in `first_year..last_year`—appearing as a fake $75\%$ recruitment crash unless `last_year + 1` is omitted or flagged in annual mode!
     - **`get_f()` zero-catch division**: Line 929 (`divided among fleets in proportion to their rates`) divides `0 / 0 = NaN` when `H * cap == 0`; needs `0` when `H == 0`.
- **Smallest change**: Add one rule for `#281` (Phase $k$ seeds `parameters$rdev_est` for Laplace inner optimisation from Phase $k-1$'s estimate while `R9` switches `random` and `b = 1`), and in `R44` specify the `get_*()` argument list (`by`, `source`), exact age-year grouping formula `(class - 1L) %/% (1/dt)`, `terminal` handling in `get_numbers()` and `get_recruitment(by = "year")`, and `0` when `H == 0` in `get_f()`.

---

#### S7 — Scenario 4 & 5 gaps: v6-to-v7 objective shifts in `opal_read()` (`R48`), adding `outputs` after a fit (`#303`), and `opal_simulate()` return type (`#363`)
- **Preset**: Both presets.
- **Rule & quote**:
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L979-L981) (`R48`) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1075) (`#309`):
    > `A saved v6 fit is detected on reading, rebuilt the same way from its stored inputs, evaluated at its stored estimates, and its differences reported`
    > `estimates and draws giving the stored objective (R48)`
  - [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L129-L131) (`R5`) & [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L941-L942) (`R45`):
    > `The outputs table is hashed apart, so reported quantities can be added after a fit while the rest of the configuration still matches (#303).`
    > `recruitment and numbers are opt-in, with age_lower, age_upper and target`
- **Failing example (`Verified` against `R/opal-object.R` and `CONFIG-SPEC.md` §5.8)**:
  1. **v6 rebuild when the objective legitimately changes (`R48` vs `#309`)**: `R48` (lines 1013–1020) and `R49` (line 1035, 1043) document four cases where a rebuilt v6 fit does **not** equal its stored objective: (i) a `-999` selectivity sentinel with `normal(0, 2)` prior shifts `fn` by `-63,500`; (ii) 15 `io_yft` DM samples with `n = 4.5` round to `5` instead of `4`; (iii) a v6 Laplace fit changes `b` from ramp to `1` (`R35`); (iv) `hmax > 0.96` activates the cap (`R26`). First, `#309` line 1075 (`one with a -999 slot ... giving the stored objective`) contradicts line 1016 unless the test's prior is `"none"` or centred on `-999`. Second, `.opal_obj_make_runtime()` ([opal-object.R](R/opal-object.R#L490)) currently throws an error whenever `|fn - fit$opt$objective| > 1e-6`! And for cases (ii)–(iv), the stored parameters are no longer a stationary point of the v7 objective (`gr != 0`), which invalidates Hessian-based `sdreport()` / MVN `opal_project()` unless `opal_read()` marks the fit non-stationary or clears stale `sdreport`.
  2. **No verb/function to add `outputs` to a fitted `opal_obj` (`#303`, Scenario 5)**: `CONFIG-SPEC.md` has no `outputs()` verb (users edit `cfg$outputs`), and `opal_obj(opal_setup(cfg))` creates a **new unfitted** object. Nothing states what user call attaches a new `outputs` table to an **already-fitted** `opal_obj` while keeping `$fit` and `$mcmc` (e.g. `outputs(fit_obj, ...)` or allowing `opal_update(fit_obj, outputs = ...)` in `R6`!). Also, `R45` does not state whether ADREPORTed `numbers` with `age_lower`, `age_upper` sums numbers across `[age_lower, age_upper]` per step (`S` values) or reports an `[S, n_age_sub]` array, nor whether `recruitment` rejects non-`NA` `age_lower`/`age_upper`/`target`.
  3. **`opal_simulate()` signature & return value (`#363`, Scenario 5)**: Neither `ENGINE-SPEC` nor `CONFIG-SPEC` states `opal_simulate()`'s arguments (`x`, `nsim`, `seed`, `include_random`?) or return type (a new `opal_data`, a ready-to-fit `opal_config` for `#363`'s refit test, or a data frame keyed by record).
- **Smallest change**: (1) In `R48` / `#309`, clarify how `opal_read()` handles v6 fits whose rebuilt objective shifts (constant-only prior shift vs gradient-changing shift) without tripping `.opal_obj_make_runtime()`'s `1e-6` guard; (2) name the function/verb that updates `outputs` on a fitted `opal_obj` in `R5`/`R6`, and state in `R45` that `numbers` sums `[age_lower, age_upper]` per step; (3) state `opal_simulate()`'s signature and return class in `#363`.

---

### Nits

#### N1 — Three minor Section 3 / Section 8 table edge cases
- **Preset**: Both presets.
- **Rule & quote**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L211-L212), [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L364), [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L811).
- **Details (`Verified`)**:
  1. `events` (`R13`, line 277): state whether the initial `spawning` event at `step = 0` has `fraction = 0` or `1` (its calendar time is `t_start[1]`, the boundary `step = 0, fraction = 1` / `step = 1, fraction = 0`).
  2. `index_records` (§3.4, line 364): state that `creep_step` (`0, 1, ...`) is numbered in chronological event order of the index's active rows, not raw `data$indices` row order (`invariant 8`).
  3. `R37` / `R41` (lines 811, 853): `setup_version_no_data` is only a warning ([opal-setup.R](R/opal-setup.R#L1733)); if a catchability version has zero active index rows, `log(mean(exp(log pred)))` is `log(NaN)`—define `centre = 0` when a version has 0 active rows.

#### N2 — Section 14 missing growth/selectivity sources, incomplete `Trijoulet et al. (2023)`, and unverified `Kim (2026)` DOI
- **Preset**: N/A (documentation / citations).
- **Rule & quote**: [ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L1169-L1208) (§14).
- **Details (`Verified` against `R/growth.R`, `R/selectivity.R`, and literature; `Kim (2026)` unverified)**:
  1. **Missing sources used by §3.3 / §4.2**: `engine()` computes growth and selectivity curves ([ENGINE-SPEC.md](dev/ENGINE-SPEC.md#L431-L432)) whose equations are already cited in [growth.R](R/growth.R#L24-L32) and [selectivity.R](R/selectivity.R#L19) but omitted from §14: **Richards (1959)** (*J. Exp. Bot.* 10, 290–300) and **Schnute (1981)** (*CJFAS* 38, 1128–1140) for growth reparameterisation; **Maunder et al. (2018)** (*Marine Biology* 165, 76) for the growth-cessation model; and **Maunder (2025)** for double-Richards selectivity.
  2. **Incomplete reference (line 1206)**: `Trijoulet, V. et al. (2023)` is the only bibliography item with `et al.` and no volume/pages: *Trijoulet, V., Albertsen, C.M., Kristensen, K., Legault, C.M., Miller, T.J. and Nielsen, A. (2023). Model validation for compositional data in stock assessment models: calculating residuals with correct properties. Fisheries Research 257, 106487.* Also add publisher/series for Baranov (1918), Beverton & Holt (1957), and Mace & Doonan (1988).
  3. **Saturating DM attribution nuance (line 1179)**: Thorson et al. (2017) introduced the *linear* DM parameterisation ($\alpha_k = \theta n p_k$, SS3 `CompError 1`); the *saturating* parameterisation ($\alpha_k = \theta p_k$, SS3 `CompError 2`) is Methot's Stock Synthesis extension analysed in Fisch et al. (2021, *CJFAS* 78, 1765–1782). Line 1179 notes SS3 `CompError 2` in "Taken from" but lists Thorson et al. (2017) alone as "Original source".
  4. **Unverified citation (lines 1190–1191)**: Could not independently verify `Kim, K. (2026). Fisheries Research 303, 107890. doi:10.1016/j.fishres.2026.107890` (confirm volume, author initial, and article number before merging).

---

## 3. Rules Without a Test, Issue Order, and Riskiest RTMB Assumption

### 3.1 Rules in `ENGINE-SPEC` not covered by Section 12, with smallest failing test

| Rule | Untested requirement | Smallest test that fails on a wrong implementation |
|---|---|---|
| `R2` (line 52) | `opal_model_contract_v7` on first build, no dev label | Assert `identical(obj$contract, "opal_model_contract_v7")` in `#301`. |
| `R4` (line 115) | Engine ignores R options (`opal.likelihood_form`, etc.) | Set `options(opal.likelihood_form = "full")` around `obj$fn()` and assert identical tape, objective, and `simulate()`. |
| `R5` (line 131) | `opal_estimates(fit)` and `opal_data_weights(fit)` work with `cfg = NULL` | Call both with one argument `fit` and assert equality to passing `cfg`. |
| `R7` (line 164) | Runtime cache key includes data so OSA rounded data never collides with unrounded fit tape | Call `opal_osa(re_fit)` on fractional DM data, then call `re_fit$runtime$obj$fn()`, and assert `fn()` still matches the unrounded objective. |
| `R8` (line 171) | `RTMB::TapeConfig()` restored after a compressed build | Read `tc <- RTMB::TapeConfig()`, build with Hessian compression enabled, and assert `identical(RTMB::TapeConfig(), tc)` afterwards (even if build errors). |
| `R9` & `#281` (lines 71, 175) | Phased fit (Phase 1 penalised, Phase 2 Laplace) recomputes `b` (`ramp` $\to$ `1`) and `prior_mapped_only` per phase | Run a 2-phase fit (`rdev_est` penalised with `b = 0.5` in Phase 1, Laplace in Phase 2) with `prior_mapped_only = TRUE`; assert Phase 1 uses `b = 0.5` and excludes Phase-2-only priors, while Phase 2 uses `b = 1` and seeds Laplace from Phase 1's `rdev_est`. |
| `R12` (lines 245, 255) | Setup rejects an event strictly inside `[fraction, fraction_end)` and rejects edited `fraction_end` on a pulse method | (1) Put an index at `fraction = 0.25` inside `[0, 0.5]` owning removal $\to$ assert setup error; (2) set `fraction_end = 0.5` on `"harvest_rate"` catch row $\to$ assert setup error naming the fleet. |
| `R14` (line 286) | Midpoint exactly on a July model-year boundary (`year_start_month = 7`) belongs to the year starting there | Annual index row in `2020` with `year_start_month = 7`: assert assigned to model year `2021` (July 2020–June 2021), `fraction = 0`. |
| `R17` (line 384) | Length and weight samples of the same fleet and time share **one** accumulator | Model with both LF and WF for fleet 1 in step 5: assert `nrow(inputs$accumulators)` for `(fleet 1, step 5)` is `1L` and both `composition_records` point to it. |
| `R18` (lines 392–395) | Default preset turns a composition in a zero-catch step into a `"snapshot"` and emits a message if `form = "catch_weighted"` | Set catch of fleet 1 in step 3 to `0` under default preset with `form = "catch_weighted"`; assert setup message, `accumulators$form == "snapshot"`, and non-uniform predicted composition `N * sel`. |
| `R23` (line 475) | Default preset applies `initial_f * dt` **once** per step even when a step has 2 catch pulses | Build a 2-pulse annual model (`dt = 1`, pulses at `0` and `0.5`) with `initial_f = 0.2` under default preset; assert initial fished numbers equal a 1-pulse model with `initial_f = 0.2`. |
| `R42` (line 881) | Seasonal import emits a setup message that start-of-year biology is used at mid-year events | Import 2-season Opakapaka via `opal_from_legacy()` and run `opal_setup()`; assert the start-of-year biology message ID is present in `setup$messages`. |
| `R44` (lines 926–936) | `get_f()` `"fishing_mortality"` with multiple fleets, multiple pulses in a step, binding cap, and quarterly-to-annual averaging | Construct a 2-fleet, 2-pulse quarterly step with `H = c(0.6, 1.2)` (cap binds): check `-log(1 - H * cap)` split by `u_r * sel_r / H`, summed over pulses, divided by `dt`, and averaged over the 4 steps of the year and 4 age classes of an integer age. |
| `R48` (line 990) | Unconvertible v6 fit (`opal_read()` on non-uniform length grid or unsupported prior) returns stored data + names 0.2.x release | Save a mock v6 fit with non-uniform length bins, call `opal_read()`, and assert it returns the stored fit data with a message naming `0.2.x` instead of crashing. |
| `R56` (line 646) | Fit message when scaled-down DM `theta` hits its upper bound | Fit DM on multinomial data scaled down to `n = 2` so `theta` hits its upper bound; assert diagnostic message is emitted. |
| `R57` (line 339) | Default preset stops in setup when rows sharing a `share` label have different priors | Give two selectivity rows with `share = "s1"` priors `normal(5, 1)` and `normal(5, 2)` under default preset; assert `opal_setup()` errors naming both rows. |

### 3.2 Issue ordering (`Part 3`)
As detailed in **Finding B5**, Section 12's top-to-bottom table order is **not executable** because `#299` needs `#307`, `#300`, and `#351`; `#301` needs `#311` and `#312`; and `#309` precedes `#310`–`#312` and `#351`–`#362` in violation of `R49`. Reordering along the DAG in **B5** resolves every forward dependency without splitting any issue.

### 3.3 Riskiest untested RTMB assumptions — tested in R (`Part 3`)
The riskiest RTMB assumptions in `ENGINE-SPEC` are **(1) how `OBS()`, `simref`, and `osa` behave with random effects, sliced flat vectors, custom `lgamma` densities, and mixed discrete/continuous distributions (`R7`, `R56`)**, and **(2) `max(H)` AD gradients/Hessians at exact age ties (`R26`, `R27`)**. We tested all of them in R 4.6.2 + RTMB:
1. **Evaluation order of random-effect densities in `simulate()`**: **FAILED** as written in §4.2 (**Finding B1**) — `simref` random effects crash any matrix/arithmetic op before `dnorm(z, ...)` runs; moving `dnorm(z, ...)` to the top of `engine()` passed both simulation and Laplace fitting.
2. **Calling `OBS()` inside a loop over records vs slicing a flat `OBS()` vector**: Loop **FAILED** (`A simulation can only be assigned to once!`), and data-dependent `x > 0` inside `MakeADFun(..., random = ...)` **FAILED** (**Finding S1**). Slicing a single top-level `comp_obs <- OBS(comp_obs)` vector with precomputed `keep_idx` **PASSED** for fitting, `simulate()`, and `oneStepPredict()` — including a mixed vector where bins `1:4` were discrete `dmultinom` (`subset = 1:3, discrete = TRUE`) and bins `5:8` were continuous `ddirichlet` (`subset = 5:7, discrete = FALSE`), and a custom `R7`/`R56` DM function combining fractional `lgamma` fitting, `rdirmult` whole-fish simulation, and `.opal_ddirmult` beta-binomial RE OSA!
3. **`max(H)` on the RTMB tape with exact age ties & Laplace**: **PASSED** — at exact ties (`H[1] == H[2] = 1.25`), CppAD picks one active branch cleanly (`fn`, `gr`, and Laplace `fn`/`gr` all finite with zero `NaN`s); a $10^{-7}$ perturbation across the tie moves `cap` by $O(10^{-7})$ and jumps $\partial\text{cap}/\partial u_r$ smoothly between the two fleets' selectivities at the tied ages (only where $h_{\max} \gtrsim 0.96$, confirming `R27`). On a 75-step $\times$ 44-age $\times$ 3-fleet walk, the cap adds $+19\%$ to a bare walk's `gr()` time (`210 us` $\to$ `250 us`), consistent with `R28`'s $+14.1\%$ on full Opakapaka once likelihoods are included.

---

## 4. What Was Checked and Found Right

All verification scripts were executed with R 4.6.2 (`RTMB`, `RTMBdist`, `pkgload::load_all()`) against the merged `review-296` workspace:

1. **Part 1a — Population walk (§4.2) & removal (§5) vs current 0.2.0 engine (`do_dynamics()` / `opal_model()`)**:
   - Implemented a standalone plain-R event-table builder and walk (`spawning`, `index`, `snapshot`, `removal`, `survival`, `ageing`, `settlement`, `terminal`) and ran it side-by-side against `opal_model()` on three models under legacy rules:
     - **Opakapaka (`opaka_quickstart_inputs()`, annual, 75 steps, 3 fleets, 44 ages)**: max relative difference `N_ysa = 1.48e-15`, `N0_ysa = 0`, `SB = 2.89e-16`, `SB0 = 0`, `rec = 2.14e-16`, `catch_pred = 4.29e-15`, `penalty = 0`.
     - **IO Yellowfin (`io_yft_data`, quarterly, 256 steps, 16 fleets, 28 ages, incl. 69 zero-catch composition steps)**: `N_ysa = 2.20e-15`, `SB = 3.84e-16`, `SB0 = 0`, `catch_pred = 1.29e-13` (exact to $10^{-15}$ once **B2**'s cancellation in `cap` is replaced by the reciprocal formula).
     - **Synthetic 2-season, 3-fleet annual model (`n_season = 2`, pulses at `0` and `0.5`, mixed weight & numbers catch)**: `N_ysa = 2.19e-15`, `N0_ysa = 0`, `SB = 3.15e-16`, `SB0 = 0`, `catch_pred = 8.42e-15`.
2. **Part 1b — Behaviour of the cap at moderate and extreme demand (`hmax >= 0.5` up to `1e200`)**:
   - Confirmed at `eps = 0.001`: at `hmax = 0.95`, `1 - cap = 0` in IEEE double; at `hmax = 0.96`, `1 - cap = 4.4e-15`; at `hmax = 0.999`, `hcap = 0.9986949`; as $h_{\max} \to \infty$ (`1e13`, `1e17`, `1e200`), `hcap` converges monotonically to $1 - 0.001 \ln 2 = 0.9993069 < 1$, keeping `1 - H * cap >= 6.931e-4 > 0` and AD gradients finite everywhere (whereas `hmax - excess` cancels to `1.0` at `1e16`, confirming `R26` line 524's warning). Confirmed two non-overlapping fleets at $55\%$ harvest rate each give `hmax = 0.55`, `cap = 1`, default penalty `0`, vs legacy `sum(u) = 1.10` penalty `10.20` (`R27`, `R29`).
3. **Part 1c — Composition shortcuts, zero-cell rule (`R31`), all-zero guard (`R32`), and Multinomial / DM simulation-refit**:
   - Plain vs batched/constant-key/lean/zero-cell shortcuts (`R30`): max relative difference across objective and AD gradient `2.8e-16` (multinomial), `4.9e-14` (Dirichlet), `4.3e-15` (unrounded DM).
   - Confirmed `R31`: skipping exact zero observed cells in unrounded DM changes objective and gradient by `0` (`3.5e-15` rounding) **provided** `sum(p) == 1` and $\ln\Gamma(\theta) - \ln\Gamma(n + \theta)$ is used; when `sum(p) = 0.95`, zero-cell skipping errs by `+0.517`, confirming `R31`'s `sum(p) == 1` invariant.
   - Confirmed `R32`: `(y + 1e-30 / K) / (sum(y) + 1e-30)` on `y = rep(0, K)` yields exact `1 / K` with finite `0` gradient wrt upstream parameters and perturbs ordinary predictions by `< 1e-16`.
   - Simulation-refit parameter recovery (`#363`, 200 samples, true `mu = 10`, `sd = 2.5`): Multinomial with large `add_to_comp = 1e-3` recovered `mu = 9.999, sd = 2.495` when drawn before `add_to_comp` (`R54`) vs biased `sd = 2.589` if drawn with `add_to_comp` and `a` added again; Default-preset unrounded DM (`theta = 15`, `a = 1e-8` on predictions only) recovered `mu = 10.004, sd = 2.498, theta = 15.12`.
4. **Part 1d — Recruitment map (`R33`) & shared-deviation bias adjustment (`R35`)**:
   - Verified `MakeADFun` handles 0-length `rdev_est = numeric(0)` cleanly when all deviations are fixed (`estimate = FALSE`).
   - Verified `R35`'s shared-deviation bias adjustment $b = \operatorname{diag}(M M^\top) - \operatorname{diag}(M \operatorname{Cov}(\hat{z}) M^\top) / \sigma_r^2$ both algebraically (posterior predictive lognormal expectation $\mathbb{E}[\exp(m_i^\top z) \mid y] = \exp(m_i^\top \hat{z} + \tfrac{1}{2} m_i^\top V_{z\mid y} m_i)$, matching $\exp(m_i^\top \hat{z} - \tfrac{1}{2} b_i \sigma_r^2)$ vs unconditional $\mathbb{E}[R_i] = R_{0,i}$ iff $b_i = \|m_i\|^2 - m_i^\top V m_i / \sigma_r^2$) and by 100,000-trial Monte Carlo ($\sigma_r = 0.6$, steps 1–2 tied, step 3 free, step 4 fixed at 0): $\mathbb{E}[\hat{R}_i / R_{\text{true},i}] = (1.0003, 1.0003, 1.0027, 1.0000)$ with `R35`'s $b$ vs $(1.152, 1.152, 1.158, 1.000)$ unadjusted.
5. **Part 1e — Catchability centring/migration (`R37`–`R41`), annual $F$ (`R44`), plus group & steepness (`R23`)**:
   - Verified `R41`: shifting `log_q_uncentred = log_q_centred - centre` at initial parameters gives exact `0` difference in index NLL and prior NLL at the start, identical MLE (`diff = 2.1e-13`) when `q` has no prior, and the stated objective shift when `B0` moves `centre` relative to the fixed prior median.
   - Verified `R44`: summing $-\ln(1 - H \cdot \text{cap})$ across pulses in a step equals $-\ln\prod_p (1 - H_p \cdot \text{cap}_p)$, so `(1 / n_step_yr) * sum_s (sum_p -log(1 - H_{s,p}) / dt)` equals exact cumulative annual $F = \sum_{s,p} F_{s,p}\Delta t_{s,p}$ over a 1-year span.
   - Verified `R23`: Beverton–Holt $\alpha = 4 h R_0 / (5 h - 1)$, $\beta = B_0 (1 - h) / (5 h - 1)$ with geometric plus-group factor $1 / (1 - e^{-Z_A})$ gives exact $R(B_0) = R_0$ and $R(0.2 B_0) = h R_0$ to machine precision.
6. **Part 4 — Verified citations in Section 14**:
   - Confirmed Methot & Taylor (2011, *CJFAS* 68: 1744–1760), Methot & Wetzel (2013, *Fish. Res.* 142: 86–99), Thorson et al. (2017, *Fish. Res.* 192: 84–93), Thygesen et al. (2017, *Environ. Ecol. Stat.* 24: 317–339), Trijoulet et al. (2023, *Fish. Res.* 257: 106487), Baranov (1918), Beverton & Holt (1957), and Mace & Doonan (1988) match the equations and concepts attributed to them, subject to the four minor notes in **N2**.

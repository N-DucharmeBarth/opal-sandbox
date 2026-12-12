You are an independent code reviewer for the R package opal (fisheries stock assessment, RTMB). Review one pull request branch. Report only; do not change the branch.

Setup (in a terminal):
  git clone https://github.com/N-DucharmeBarth-NOAA/opal opal-review-247 && cd opal-review-247
  git remote add fork https://github.com/N-DucharmeBarth/opal && git fetch fork 247-io-yft-long-tables
  git diff origin/dev...fork/247-io-yft-long-tables     # the change (2 commits, head 0967545, base 1295532)
  git checkout fork/247-io-yft-long-tables
Read the diff in full, plus dev/CONFIG-SPEC.md §3 (opal_data() tables) and §8 (legacy data). If R is available, run devtools::test(filter = "io-yft-obs") and Rscript data-raw/generate-io-yft-obs.R (check the regenerated data/io_yft_obs.rda is identical), and reproduce any claim you make.

What the PR does: issue #247. New package data io_yft_obs: the simulated Indian Ocean yellowfin observations (16 fisheries' catch, one longline CPUE index, fishery length compositions, the index's size compositions) as opal_data() long tables in calendar time, made by a one-off data-raw script from the observed part of an SS3 3.24 data file (data-raw/io-yft-ss3-data.ss), with documentation and a test that maps the tables back to model steps and reproduces the existing model-indexed lists io_yft_data and io_yft_reference exactly.

Intended design decisions (made by the project lead; do not report them as bugs, but do report code that does not implement them):
1. SS3 has 256 quarterly "years" with no dates; they are calendar years 1952-2015: SS3 step k is year 1952 + (k-1) %/% 4, quarter (k-1) %% 4 + 1, stored as season with an explicit four-season table.
2. One index series "llcpue" with quarterly rows. io_yft_data has four quarterly series, each scaled by its mean; that scaling and the per-quarter catchability are model configuration, not data, so io_yft_obs holds SS3's raw values and the test applies the scaling.
3. Catch units "1000s" follow SS3's convention for catch in numbers (thousands of fish); index units "numbers" (a relative index; catchability estimated); bin_units "cm".
4. Composition count = SS3 proportion x SS3 sample size; bin edges stay finite (the plus bin's upper edge is the top of the model length grid, 205 cm).
5. Zero catch is not stored (absent rows mean zero). No SS3 reader in the package.

Review areas (examples, not a checklist):
1. Bugs: the script's parsing against the SS3 file (fleet order, units, sample sizes, bin edges including the negative first size bin, the 198 cm bin), the calendar mapping, rounding.
2. Consistency: documentation (sources, units, counts) against the data; naming against other bundled data.
3. Downstream: nothing existing should change; check io_yft_data and related objects are untouched.
4. Tests: the test is an exact comparison and fails when the data are perturbed; no weakened tolerances or leaks.
5. Forward compatibility (design questions, never blocking): anything in the tables that a later adapter, opal_config() or a vignette built from these tables would trip on.

Output: a markdown report. Findings ranked blocking / should-fix / nit, then design questions. Each finding: file:line, a concrete failing input and what happens, whether you reproduced it (verified) or not (plausible), and a suggested fix. End with what you checked and found clean.

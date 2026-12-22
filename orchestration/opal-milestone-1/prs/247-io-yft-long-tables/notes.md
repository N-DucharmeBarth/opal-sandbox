# #247 IO yellowfin long tables: worker notes

* Fork branch `247-io-yft-long-tables`, head 0967545 (review fixes on b0473bf), base upstream `dev` 1295532.
* Object: `io_yft_obs`, a validated `opal_data` (fleets 17, catch, indices 176 rows, compositions, seasons). 54 KB rda.
* Source copy: `data-raw/io-yft-ss3-data.ss` = lines 1-1775 of the case study's `data.ss_new` (observed part only).

## Decisions (orchestrator accepted the early note; index changed to one series)
* Calendar 1952-2015, quarter as `season`, explicit seasons table.
* One index series `llcpue` on fleet `llcpue`; io_yft_data's four quarterly series (own catchability, each series divided by its own mean) are a configuration choice (q by season, #240/#248). The test maps quarter s of `llcpue` to series s (fishery 16 + s).
* Catch units "1000s": SS3 fleet units are numbers (header text says mtons, units line says 2); index "numbers"; `bin_units` "cm".

## Differences between SS3 files and io_yft_data
* Both have 256 steps (268 is wcpo_bet/opal_baseline). No difference in catch (exact), CPUE (series divided by its mean; SE equal), length compositions (proportions equal to 1e-12, lf_n = Nsamp / var_adjust).
* SS3's 39 length bins are 10..195 by 5 plus 198; io_yft_data's grid is 10..200 by 5 (39 columns), so SS3's 198 bin sits in the grid's last (200-205) column. The long table keeps SS3's own edges (195-198, 198-205).
* io_yft_data holds no index size compositions; those are in `io_yft_reference$ss3$sizefreq`, which the test uses. SS3's negative first sizefreq bin (-30) is stored as lower edge 30.
* Open point for #241/#243: the plus bins' finite upper edge (205 cm, top of the model length grid) and mapping data bins (the 195-198 bin; index bins 30-40..160+) onto model bins.
* Catch rows with zero value are not stored; fleets with no catch rows remain in `fleets`.

## Verification
Full tests pass; R CMD check no errors/warnings (2 NOTEs pre-existing: .renvignore, utils head/tail); pkgdown check not runnable (no quarto R package), index entry added by hand. Plots: `io-yft-obs-{availability,catch,indices,compositions,mean_size}.png` in this folder.

## Review fixes (0967545)
* S1: catch units "1000s" documented as the package's convention (SS3 numbers, thousands by convention; file states no scale); decision comment in the script.
* Nits: sd_log tolerance 1e-12; season-column check and abs() comment in the script; sandbox commit 389d0e37 in the script header and @source; test comment on the duplicated calendar.
* Docs: index is relative (numbers, q estimated); absent catch rows mean no catch; quarterly rows put the survey at mid-quarter (SS3 timing 0.5); legacy fit scales each quarter's CPUE by its mean; plus-bin edge noted as a model choice. Data unchanged (rda identical).
* Re-run: new test 30 pass; R CMD check no errors or warnings (same 2 NOTEs).

## Second review fixes (8638927)
* S1: index test fixes the four raw quarterly means and compares raw values with `d$value * mean` (1e-12), so cross-quarter ratios are tested.
* S2: docs and script say SS3's data length bins (population grid is 2 cm), not population bins.
* S3/N1: tests for the seasons table, NA months, catch > 0, every length sample's lower edges c(len_lower[1:37], 195, 198) and upper 205, size-sample plus bins (160, upper 205); comment on the 195-198/198+ to columns 38-39 mapping.
* N2: script checks part == 0 (length) and gender/part == 0 (size). N3: row counts in @format; header says how to run (Rscript --no-init-file from the root). DQ3: one sentence on f = 0 in stage 1a.
* Perturbations each fail the new expectations: quarter-scaled index, seasons table, month set, zero catch, a length bin edge, a plus upper edge, a size plus upper edge. Test file 2267 expectations pass; R CMD check no errors/warnings (same 2 NOTEs). Data rda unchanged.

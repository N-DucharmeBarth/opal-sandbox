# The new-interface article shows the fit by name

## What this changes

`vignettes/io-yft-new-interface.qmd` reads the first and the refined model with the by-name outputs of #348: `plot_composition(fishery = "fishing_other_4")` and `opal_estimates()` for B0, catchability and selectivity, after the fits and before stock status. It also explains the `composition_no_catch` warning (69 samples are in quarters where their fleet has no catch) and why the observed points differ between the Dirichlet-multinomial and multinomial figures. No refit: the article reads its cache.

**Replication result (#320).** The sandbox case studies were rerun on `dev` 59bd47ab with their scripts unchanged. Every stored fit that stage 1a can express replicates exactly (IO yellowfin, both fits; North Pacific swordfish O2 and O2b; EPO bigeye O2; an annual variant of South Pacific albacore). The rest are known gaps: fixed selectivity at age (#308), seasons within a step (stage 6) and annual recruitment in quarterly steps (stage 7). No wrong number, name or message was found. A second pass on `dev` abd9c282 (#379) changed only what #379 intends: the verb-built albacore model now sets the bias adjustment of its fixed recruitment deviations to 0.

A second commit adds the MULTIFAN-CL reference (Fournier et al. 1998) to the help of the sample-size cap (`weights(n_cap = )`, `prep_lf_data()`, `prep_wf_data()`), which the README's credit sentence points to (review comment on #396). Documentation only.

A last commit puts the README's credits (#396) into `README.Rmd`, the file `README.md` is made from. They were in `README.md` only, so the next rendering would have removed them, as it did on this branch.

**Checked.** The article renders and its figures were looked at. The two article test files with the extended tests (`NOT_CRAN=true`, `OPAL_EXTENDED_TESTS=true`) and the setup catalogue test pass. `devtools::check()` was not run; CI does.

NEWS entry:

* The IO yellowfin article for the configuration interface shows each model's estimates and a fishery's length compositions by name, with `opal_estimates()` and `plot_composition()` (#320).

Closes #320

## Numerical impact

- [x] No change to model output
- [ ] Changes model output (described above)

## Checklist

- [ ] `devtools::check()` passes locally
- [x] Regression / golden-output tests updated if outputs changed, with the reason recorded (no output changed)
- [x] Backward compatibility considered, and any breaking change documented (an article only)
- [x] Roxygen documentation regenerated if signatures changed (none did)

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01DnfY2JY98cRDkzzKFcNqon

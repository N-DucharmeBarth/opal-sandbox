# Local engine copy (prototype only)

Not for the fork or upstream. Against opal dev 5911102 (0.2.2):

```bash
git clone --depth 1 -b dev https://github.com/N-DucharmeBarth/opal /home/user/opal
cp -r /home/user/opal $SCRATCH/opal-local && cd $SCRATCH/opal-local && rm -rf .git
patch -p1 < <this folder>/engine-prototype.patch
R CMD INSTALL --no-docs --no-test-load -l $SCRATCH/lib-local .
R CMD INSTALL --no-docs --no-test-load -l $SCRATCH/lib-dev /home/user/opal   # unmodified
```

Switches (data list): `report_extra` (list: `recruitment`, `numbers`, `age_range`, `vuln_fishery`);
`msy_switch`, `msy_fleet_weights`, `msy_year`, `msy_start`, `msy_nsteps`, `msy_deriv` (`"ad"` or `"cd"`).

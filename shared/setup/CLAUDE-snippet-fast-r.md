Proposed replacement for the first paragraph of "R environment in cloud
containers" in CLAUDE.md (for the orchestrator to review):

R is not preinstalled. Run `bash shared/setup/install-r-opal-fast.sh`: it
downloads the prebuilt `/opt/renv46` from the sandbox release whose tag
matches `shared/setup/r-env-recipe.txt` (a few minutes), checks it, and
falls back to the full build (`install-r-opal.sh`, about 40 min, run it in the
background) if anything fails. When you change what the build installs (R,
`OPAL_REF`, packages), edit `r-env-recipe.txt` as well; the
`r-env-release` workflow then publishes a new release.

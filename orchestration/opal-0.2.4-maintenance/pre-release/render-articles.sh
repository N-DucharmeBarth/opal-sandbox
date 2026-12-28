# install <commit> into an empty library, render every article from it
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 QUARTO_SHARE_PATH=/opt/renv46/share/quarto QUARTO_DENO=/opt/renv46/bin/deno QUARTO_ESBUILD=/opt/renv46/bin/esbuild QUARTO_DART_SASS=/opt/renv46/bin/sass QUARTO_PANDOC=/opt/renv46/bin/pandoc QUARTO_TYPST=/opt/renv46/bin/typst
D=$(mktemp -d /tmp/claude-0/s/191430816612/scratchpad/pre/render.XXXX); echo $D
git -C /home/user/opal-mtf archive --prefix=opal/ $1 | tar x -C $D; mkdir $D/lib
cd $D; R CMD INSTALL --no-init-file -l $D/lib opal > install.log 2>&1 || R CMD INSTALL -l $D/lib opal > install.log 2>&1; tail -1 install.log
export R_LIBS=$D/lib; cd $D/opal; rm -f .Rprofile
Rscript --no-init-file -e 'cat(find.package("opal"), format(packageVersion("opal")), "\n")'
for f in vignettes/*.qmd ${2:-}; do t=$(date +%s); quarto render $f --to html > $D/$(basename $f .qmd).log 2>&1; r=$?; echo "$f exit $r $(( $(date +%s)-t )) s warnings: $(grep -ci 'warning' $D/$(basename $f .qmd).log)"; done

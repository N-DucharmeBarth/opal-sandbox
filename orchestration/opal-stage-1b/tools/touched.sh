# touched.sh <commit> <folder>: files that part 2/#299 or 404 touch, and R CMD check
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; export NOT_CRAN=true _R_CHECK_FORCE_SUGGESTS_=false OPAL_REFERENCE_LIBRARY=$S/reflib
W=$S/$2; rm -rf $W; mkdir -p $W/pk; cd $W; git clone -q --shared $OPAL h; git -C h checkout -q $1 || exit 1
F=$( { git -C h diff --name-only b5d3d735 $1; git -C h diff --name-only c4926d37 d7964147; } | sed -n 's#^tests/testthat/test-\(.*\)\.R$#\1#p' | grep -v '^benchmark-models$' | sort -u | paste -sd'|')
( cd h; OPAL_SOURCE_ROOT=$W/h OPAL_EXTENDED_TESTS=true F="^($F|spec-298.*|spec-299.*|engine-.*|reference.*)\$" Rscript --no-init-file -e 'devtools::load_all(".",quiet=TRUE); r<-as.data.frame(testthat::test_local(".", filter=Sys.getenv("F"), load_package="none", reporter="check",stop_on_failure=FALSE)); cat("RESULT files", length(unique(r$file)), "\n"); print(colSums(r[c("nb","failed","skipped","error")])); print(r[r$failed>0|r$error|r$skipped,c("file","test")])' > $W/suite.log 2>&1 )
( cd pk; git -C ../h archive --prefix=src/ HEAD | tar -x; R CMD build --no-build-vignettes src > build.log 2>&1; OPAL_SOURCE_ROOT=$W/h R CMD check --no-manual --ignore-vignettes --no-build-vignettes opal_*.tar.gz > ../check.log 2>&1 )
echo "head $1"; sed -n '/^RESULT/,$p' $W/suite.log; tail -2 $W/suite.log | cut -c1-200; grep -E 'WARNING|NOTE|ERROR|^Status' $W/check.log

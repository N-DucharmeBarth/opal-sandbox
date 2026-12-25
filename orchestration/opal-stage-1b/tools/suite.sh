# suite.sh <commit> <folder>: extended suite, then R CMD check
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; export NOT_CRAN=true _R_CHECK_FORCE_SUGGESTS_=false
W=$S/$2; rm -rf $W; mkdir -p $W/pk; cd $W; git clone -q --shared $OPAL h; git -C h checkout -q $1 || exit 1; git -C h config user.name x; git -C h config user.email x@localhost
( cd h; OPAL_REFERENCE_LIBRARY=$S/reflib OPAL_REFERENCE_REQUIRED=true OPAL_SOURCE_ROOT=$W/h OPAL_EXTENDED_TESTS=true Rscript --no-init-file -e 'devtools::load_all(".",quiet=TRUE); r<-as.data.frame(testthat::test_local(".", load_package="none", reporter="check",stop_on_failure=FALSE)); cat("RESULT\n"); print(colSums(r[c("nb","failed","skipped","error")])); print(r[r$failed>0|r$error,c("file","test")]); print(r[r$skipped,c("file","test")]); print(r[grepl("current engine reproduces",r$test),c("test","nb","failed","skipped")])' > $W/suite.log 2>&1 ) &
( cd pk; git -C ../h archive --prefix=src/ HEAD | tar -x; R CMD build --no-build-vignettes src > build.log 2>&1; OPAL_SOURCE_ROOT=$W/h R CMD check --no-manual --ignore-vignettes --no-build-vignettes opal_*.tar.gz > ../check.log 2>&1 ) &
wait; echo "head $1"; sed -n '/^RESULT/,$p' $W/suite.log; tail -3 $W/suite.log | cut -c1-200; echo ==; grep -E 'WARNING|NOTE|ERROR|^Status' $W/check.log; free -g | sed -n 2p
[ -n "$3" ] || exit 0
echo "== captures $3 and $1"; cd $W; git clone -q --shared $OPAL d; git -C d checkout -q $3; mkdir -p lib-d lib-h
R CMD INSTALL --no-docs --no-multiarch --no-test-load -l lib-d d > id.log 2>&1; R CMD INSTALL --no-docs --no-multiarch --no-test-load -l lib-h h > ih.log 2>&1
cd $S; Rscript --no-init-file $D/capture.R $W/lib-d $W/d $W/d.rds > $W/cd.log 2>&1; Rscript --no-init-file $D/capture.R $W/lib-h $W/d $W/h.rds > $W/ch.log 2>&1; Rscript --no-init-file $D/compare.R $W/d.rds $W/h.rds 2>&1 | tail -15

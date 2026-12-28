#!/bin/bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 NOT_CRAN=true
cd /tmp/w/m9/$1; case $1 in d*) F='silent-changes-baseline';; a0*) F='silent-changes|spec-379';; *) F='silent-changes(-gemini|-review|-registry)?$|spec-379';; esac
timeout 280 Rscript --no-init-file -e "devtools::load_all('.',quiet=TRUE); r<-as.data.frame(testthat::test_dir('tests/testthat',filter='^($F)',reporter='silent',load_package='none',stop_on_failure=FALSE,env=new.env(parent=asNamespace('opal')))); b<-r[r\$failed>0|r\$error,]; cat('RES $1 pass',sum(r\$passed),'fail',sum(b\$failed),'err',sum(b\$error),'skip',sum(r\$skipped),'|',paste(unique(b\$file),collapse=','),'\n')" 2>&1 | grep RES || echo "RES $1 NO RESULT"

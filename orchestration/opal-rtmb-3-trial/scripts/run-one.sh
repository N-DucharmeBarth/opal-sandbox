#!/bin/bash
# usage: run-one.sh version old|new testfile
S=/tmp/claude-0/s/324038769730/scratchpad
v=$1; n=$2; f=$3
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 NOT_CRAN=true OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
if [ $n = new ]; then export R_LIBS=$S/lib-$v-$n:$S/lib-new; else export R_LIBS=$S/lib-$v-$n; fi
[ $v = dev ] && export OPAL_EXTENDED_TESTS=true
export OPAL_SOURCE_ROOT=$S/w$v
mkdir -p $S/tests/$v-$n
timeout 3600 Rscript --no-init-file $S/run-one.R $v $n $f $S/tests/$v-$n/${f%.R}.rds > $S/tests/$v-$n/${f%.R}.log 2>&1
echo "$v $n $f $?"

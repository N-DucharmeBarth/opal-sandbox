# usage: mem.sh <commit> <name> <cases>
. "$(dirname "${BASH_SOURCE[0]}")/env.sh"; export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
C=$S/mem-$2; rm -rf $C; mkdir -p $C/src $C/lib
git -C $OPAL archive $1 | tar x -C $C/src
R CMD INSTALL --no-docs --library=$C/lib $C/src > $C/i.log 2>&1 || tail -5 $C/i.log
cd $C/src; OPAL_BENCHMARK=true OPAL_BENCHMARK_ROOT=$C/src OPAL_BENCHMARK_OUT=$C/bench OPAL_BENCHMARK_LIBRARY=$C/lib OPAL_BENCHMARK_TOL=0.10 OPAL_BENCHMARK_CASES=$3 OPAL_BENCHMARK_LAYER=memory Rscript --no-init-file -e 'testthat::test_local(filter = "benchmark-models", stop_on_failure = FALSE)' > $C/memory.log 2>&1
grep FAIL $C/memory.log | tail -1; cat $(find $C/bench -name comparison.csv)

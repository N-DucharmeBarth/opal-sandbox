export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
run() { label=$1; shift; for c in vignette repro232; do env "$@" Rscript --no-init-file probe.R $c 2 2>&1 | grep " run \|SUMMARY\|failure" | sed "s/^/$label /"; done; }
run base X=1
run t1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
run t4 OMP_NUM_THREADS=4 OPENBLAS_NUM_THREADS=4
run nofma GLIBC_TUNABLES=glibc.cpu.hwcaps=-AVX2,-FMA,-AVX512F
run ob_prescott OPENBLAS_CORETYPE=Prescott
run ob_sandy OPENBLAS_CORETYPE=SandyBridge
run ob_haswell OPENBLAS_CORETYPE=Haswell
run ob_prescott_nofma OPENBLAS_CORETYPE=Prescott GLIBC_TUNABLES=glibc.cpu.hwcaps=-AVX2,-FMA,-AVX512F
echo ALLDONE

export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
S=/tmp/claude-0/s/324038769730/scratchpad
rs() { v=$1; n=$2; shift 2; if [ $n = new ]; then R_LIBS=$S/lib-$v-$n:$S/lib-new Rscript --no-init-file "$@"; else R_LIBS=$S/lib-$v-$n Rscript --no-init-file "$@"; fi; }

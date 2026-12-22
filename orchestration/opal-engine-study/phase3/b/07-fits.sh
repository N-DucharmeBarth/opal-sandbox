#!/bin/bash
# Penalised + Laplace fits on io-yft (k/fit.R), one after the other.
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 OPENBLAS_NUM_THREADS=1
K=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k
LEAN="dyn=lean lik=lean zero_cells=TRUE sel=batched"
Rscript --no-init-file $K/fit.R /home/user/lib-proto ioyft b-lean-pope $LEAN catch=pope
Rscript --no-init-file $K/fit.R /home/user/lib-proto ioyft b-lean-scalar $LEAN catch=pope_cap_scalar
Rscript --no-init-file $K/fit.R /home/user/lib-proto ioyft b-lean-survivors $LEAN catch=pope_cap_survivors

#!/bin/bash
# Laplace cost rows (deviations random, sigma_R free), one process per row, alone.
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 K_LAPLACE=1
K=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k
LEAN="dyn=lean lik=lean zero_cells=TRUE sel=batched"
R="Rscript --no-init-file $K/cost.R /home/user/lib-proto"
$R ioyft lap-off
$R ioyft lap-lean-pope $LEAN catch=pope
for c in pope_cap_scalar pope_cap_survivors pope_cap_softmin pope_cap_full; do $R ioyft lap-lean-$c $LEAN catch=$c; done
$R ioyft lap-lean-baranov4 $LEAN catch=baranov_solve
OPAL_X=1 $R ioyft lap-walk-pope dyn=walk catch=pope
$R wcpo lap-lean-pope $LEAN catch=pope
$R wcpo lap-lean-pope_cap_scalar $LEAN catch=pope_cap_scalar

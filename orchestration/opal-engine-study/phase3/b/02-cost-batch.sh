#!/bin/bash
# Joint tape / gradient cost rows (K_LAPLACE=0), one process per row, alone. Rows go to ../k/output/cost.csv; copied to output/cost-b.csv.
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8 K_LAPLACE=${K_LAPLACE:-0}
K=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k
LEAN="dyn=lean lik=lean zero_cells=TRUE sel=batched"
for m in ${MODELS:-opaka ioyft wcpo}; do
  Rscript --no-init-file $K/cost.R /home/user/lib-proto $m off
  Rscript --no-init-file $K/cost.R /home/user/lib-proto $m walk-pope dyn=walk catch=pope
  Rscript --no-init-file $K/cost.R /home/user/lib-proto $m lean-pope $LEAN catch=pope
  for c in pope_cap_full pope_cap_survivors pope_cap_softmin; do
    Rscript --no-init-file $K/cost.R /home/user/lib-proto $m walk-$c dyn=walk catch=$c
    Rscript --no-init-file $K/cost.R /home/user/lib-proto $m lean-$c $LEAN catch=$c
  done
done

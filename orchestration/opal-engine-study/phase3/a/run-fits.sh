#!/bin/bash
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a
N=64 Rscript --no-init-file 05-cap.R > output/cap-trunc64.log 2>&1
for m in opaka trunc128; do for st in random deterministic; do
  Rscript --no-init-file 06-fit.R $m $st > output/fit-$m-$st.log 2>&1
done; done
echo DONE > output/fits.done

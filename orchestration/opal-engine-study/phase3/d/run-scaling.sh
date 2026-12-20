#!/bin/bash
# Worker D: scaling with the recommended combination (cap scalar, lean multinomial, ops, K's diet).
# State space: io-yft prefixes T = 16-128 (A's sizes; the full io-yft and S's tiled series need more memory than
# this machine has in the state-space build, A). Deterministic: S's mirror-tiled io-yft k = 256, 512, 1024.
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
D=/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/d
cp $D/scaling.R /tmp/claude-0/s/853153063413/scratchpad/scaling-frozen.R
S=/tmp/claude-0/s/853153063413/scratchpad/scaling-frozen.R
REC="catch=pope_cap_scalar lik=lean dyn=ops"
for T in 16 32 64 128; do Rscript --no-init-file $S /home/user/lib-proto trunc$T random $REC > $D/output/logs/scaling-trunc$T-random.log 2>&1 || echo "FAILED trunc$T"; done
for k in 256 512 1024; do Rscript --no-init-file $S /home/user/lib-proto synth$k deterministic $REC > $D/output/logs/scaling-synth$k-det.log 2>&1 || echo "FAILED synth$k"; done
echo "scaling done"

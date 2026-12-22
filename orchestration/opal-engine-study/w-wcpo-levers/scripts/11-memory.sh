#!/bin/sh
# Step 3b: peak resident set of the random-effect build plus one objective call, compression on/off, each in a child under prlimit --as=13 GiB.
cd /home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers
for c in 1 0; do
  echo "== compress $c, load $(cut -d' ' -f1 /proc/loadavg)" > logs/11-memory-c$c.log
  prlimit --as=13958643712 env W_COMPRESS=$c Rscript --no-init-file scripts/11-memory-child.R >> logs/11-memory-c$c.log 2>&1
  echo "exit status $?" >> logs/11-memory-c$c.log
done

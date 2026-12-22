#!/bin/bash
# exact.sh <model> <env-list e.g. K_LIK=lf=3 K_GROWTH=free | none> -- <options...>
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
m=$1; shift; envs=(); while [ "$1" != "--" ]; do [ "$1" != none ] && envs+=("$1"); shift; done; shift
lab="$m-$(echo ${envs[@]} $@ | tr ' =,' '___')"
cd /home/user/opal-sandbox/orchestration/opal-engine-study/phase3/c
env K_MODELS=$m "${envs[@]}" Rscript --no-init-file identity.R /home/user/lib-dev /home/user/lib-c4 "$lab" "$@" 2>&1 | grep -E "fn_rel|^ +(ioyft|wcpo|opaka) |EXACT|IDENTITY|Error" | tr '\n' ' '; echo

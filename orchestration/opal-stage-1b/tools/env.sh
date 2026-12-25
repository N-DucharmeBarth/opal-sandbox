# Source this first. S: a scratch folder of yours; OPAL: a clone of the fork with upstream added.
export S=${OPAL_SCRATCH:?set OPAL_SCRATCH to a scratch folder} OPAL=${OPAL_CLONE:-/home/user/opal}
export T=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); export D=$T/../prs/297-form-registry/compare
export PATH=/opt/renv46/bin:$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8

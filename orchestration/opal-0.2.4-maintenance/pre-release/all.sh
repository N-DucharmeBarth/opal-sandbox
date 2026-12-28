H=$1; S=/tmp/claude-0/s/191430816612/scratchpad; cd $S/merged
for f in /home/user/m-all/tests/testthat/test-*.R; do n=$(basename $f .R); echo "m-all ${n#test-}"; done > jobs-dev; rm -f log/m-all.*
( bash $S/pre/render.sh $H; bash $S/check-dev.sh $H ) > $S/pre/render-check-$H.log 2>&1 &
bash rundev.sh > rundev-pre.log 2>&1 < /dev/null
awk -F'\t' '{n++;p+=$4;f+=$5;e+=$6;s+=$7;w+=$8; if($5+$6>0)print}END{print n" files",p,f,e,s,w}' log/m-all.*.tsv; wc -l jobs-dev; wait; cat $S/pre/render-check-$H.log

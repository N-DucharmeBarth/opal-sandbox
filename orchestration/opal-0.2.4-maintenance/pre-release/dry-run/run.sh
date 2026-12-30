D=$1; P=$2; cd $D/w; export FAKE=$D PATH=$D/bin:$PATH; H=$(printf 'a%.0s' $(seq 40)); sed "s/^\(.*HEAD_SHA=\).*/\1$H/" $P/release-0.2.9001.sh > s.sh
new() { python3 - "$@" <<'Q'
import json,os,sys
F=os.environ['FAKE']; s=dict(login='N-DucharmeBarth-NOAA',fork='a'*40,pr=False,merged=False,release=False,checks='pass',files={'pr-draft.md':F+'/PR','NEWS.md':F+'/NEWS','DESCRIPTION':F+'/DESC'},ms=[dict(number=3,open_issues=0,title='Configuration contract and stage 1a',state='open'),dict(number=4,open_issues=5,title='Stage 1b',state='open')])
for a in sys.argv[1:]:
    k,v=a.split('=',1); s[k]=json.loads(v)
json.dump(s,open(F+'/state.json','w'))
Q
rm -f *.md *.txt; }
r() { echo "--- $*"; bash s.sh $1; echo "exit $?"; }
new; r publish early; r merge early; r prepare; r prepare twice; r publish unmerged; r merge; r merge twice; r publish; cat notes-*.md; r publish twice; r prepare after; r
new 'login="other"'; r prepare wrong-login
new 'fork="b"'; r prepare moved
new 'pr=true' 'checks="fail"'; r merge red
new 'pr=true' 'fork="b"'; r merge moved
new 'files={}'; r prepare notext
printf '# opal 0.2.9001\n\n@TODO@\n' > $D/P2; new "files={\"pr-draft.md\":\"$D/P2\"}"; r prepare unfinished
printf 'Version: 0.2.9000\n' > $D/D2; new 'pr=true' 'merged=true' "files={\"DESCRIPTION\":\"$D/D2\"}"; r publish wrong-version
new 'pr=true' 'merged=true' "files={\"DESCRIPTION\":\"$D/DESC\",\"NEWS.md\":\"$D/PR\"}"; r publish bad-notes
new 'pr=true' 'merged=true' 'ms=[{"number":3,"open_issues":2,"title":"Configuration contract and stage 1a","state":"open"}]'; r publish open-milestone

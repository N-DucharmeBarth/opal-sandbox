#!/usr/bin/env python3
# Stand-in for gh: keeps its state in $FAKE/state.json, never uses the network.
import sys,os,json,subprocess
A=sys.argv[1:]; F=os.environ['FAKE']; sp=F+'/state.json'; S=json.load(open(sp))
open(F+'/calls.log','a').write(' '.join(A)+'\n')
def save(): json.dump(S,open(sp,'w'))
def opt(n):
    return A[A.index(n)+1] if n in A else None
def out(o):
    q=opt('--jq')
    if q: sys.stdout.write(subprocess.run(['jq','-r',q],input=json.dumps(o),text=True,capture_output=True).stdout.replace('\n','\r\n'))
    else: print(json.dumps(o))
def pr(): return dict(number=409,state='closed' if S['merged'] else 'open',merged=S['merged'],merged_at='x' if S['merged'] else None,merge_commit_sha='abc123',html_url='https://x/409')
if A[0]=='api':
    U=[a for a in A[1:] if a.startswith(('repos/','user'))][0]
    if U=='user': out(dict(login=S['login']))
    elif '/commits/' in U: out(dict(sha=S['fork']))
    elif '/contents/' in U:
        f=U.split('?')[0].split('/')[-1]; t=S['files'].get(f)
        if t is None: sys.exit('HTTP 404')
        sys.stdout.write(open(t).read())
    elif '/pulls?' in U: out([pr()] if S['pr'] else [])
    elif U.endswith('/pulls/409'):
        if '-X' in A: S['patched']=S.get('patched',0)+1; save()
        out(pr())
    elif U.endswith('/releases/latest'): out(dict(tag_name='v0.2.4'))
    elif '/milestones?' in U: out([m for m in S['ms'] if m['state']=='open'])
    elif '/milestones/' in U:
        for m in S['ms']:
            if m['number']==int(U.split('/')[-1]): m['state']='closed'
        save(); out({})
    else: sys.exit('unknown '+U)
elif A[:2]==['pr','create']: S['pr']=True; save(); print('https://x/409')
elif A[:2]==['pr','checks']: print('check\t'+S['checks']); sys.exit(0 if S['checks']=='pass' else 1)
elif A[:2]==['pr','merge']:
    assert opt('--match-head-commit')==S['fork'],'head moved'; assert '--merge' in A; S['merged']=True; save()
elif A[:2]==['release','view']: sys.exit(0 if S['release'] else 1)
elif A[:2]==['release','create']:
    assert '--prerelease' in A and '--latest=false' in A and opt('--target')=='abc123'; assert open(opt('--notes-file')).read().strip(); S['release']=True; save(); print('created')
else: sys.exit('unknown '+' '.join(A))

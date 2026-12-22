import csv,sys
rows={}
for r in csv.DictReader(open("output/cost.csv")): rows[r["model"]+"/"+r["label"]]=r
def g(k,c):
    try: return float(rows[k][c])
    except Exception: return float("nan")
def fmt(k,base):
    cols=[("tape_joint","tape lines (joint)"),("grad_joint_median_s","joint gradient s"),("tape_laplace","tape lines (Laplace)"),("laplace_gr_s","Laplace gradient s"),("inner_hess_steady_s","inner Hessian s (steady)"),("peak_mb","peak MB")]
    out=[]
    for c,_ in cols:
        v=g(k,c); b=g(base,c)
        out.append("%.4g (%.2fx)"%(v,v/b) if b==b and v==v else "n/a")
    return out
def table(title,keys,base):
    print("\n**"+title+"** (measured; ratio to the first row; load at end of run in last column)\n")
    print("| row | tape lines (joint) | joint gradient s | tape lines (Laplace) | Laplace gradient s | inner Hessian s (steady) | peak MB | load |")
    print("|---|---|---|---|---|---|---|---|")
    for lab,k in keys:
        print("| "+lab+" | "+" | ".join(fmt(k,base))+" | %.2f |"%g(k,"load_end"))
for lf,name in ((3,"DM (lf_switch 3)"),(2,"Dirichlet (lf_switch 2)"),(1,"multinomial (lf_switch 1)")):
    b="ioyft/o1-lf%d-off"%lf
    table("io-yft, "+name+": option "+("1" if lf==3 else "2" if lf==2 else "(P3 reference)"),
      [("options off",b),("prerequisites (fixed, zero_cells)","ioyft/o1-lf%d-pre"%lf),("+ lean form","ioyft/o1-lf%d-lik"%lf),
       ("P3 set (+ sel batched, dyn lean skip0), plain likelihood","ioyft/o1-lf%d-p3"%lf),("P3 set + lean form","ioyft/o1-lf%d-p3lik"%lf)],b)
for lf in (1,3):
    b="ioyft/o3-lf%d-off"%lf
    table("Option 3, io-yft, growth free, "+("multinomial" if lf==1 else "DM"),[("options off",b),("prerequisites","ioyft/o3-lf%d-pre"%lf),("+ lean form (key on the tape)","ioyft/o3-lf%d-lik"%lf)],b)
table("WCPO (length and weight compositions, multinomial): P3 and C",[("options off","wcpo/w-off"),("prerequisites","wcpo/w-pre"),("+ lean","wcpo/w-lik"),("P3 set + lean","wcpo/w-p3")],"wcpo/w-off")
table("Option 3, WCPO, growth free",[("options off","wcpo/o3-off"),("prerequisites","wcpo/o3-pre"),("+ lean (key on the tape)","wcpo/o3-lik")],"wcpo/o3-off")
table("Option 4, io-yft DM, per-step selectivity",[("walk (plain), per-step selectivity","ioyft/o4-lf3-walk"),("P3 set + lean form, per-step","ioyft/o4-lf3-lean")],"ioyft/o4-lf3-walk")
table("Option 4, WCPO, per-step selectivity",[("walk (plain), per-step","wcpo/o4-walk"),("P3 set + lean, per-step","wcpo/o4-lean")],"wcpo/o4-walk")
table("Combined, estimated key, io-yft DM",[("options off","ioyft/o3-lf3-off"),("P3 set + lean","ioyft/c-lf3-g")],"ioyft/o3-lf3-off")

import csv,sys,glob
cols=["label","tape_joint","grad_joint_median_s","tape_laplace","laplace_fn_s","laplace_gr_s","inner_hess_steady_s","peak_mb","load_end"]
rows=list(csv.DictReader(open(sys.argv[1]+"/cost.csv")))
pat=sys.argv[2]
print(" | ".join(cols))
for r in rows:
    if pat in r["model"]+r["label"]: print(" | ".join(str(r.get(c,""))[:10] for c in cols))

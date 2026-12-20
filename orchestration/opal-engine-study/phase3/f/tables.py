# F: markdown tables from output/*.csv (run: python3 tables.py)
import csv, glob, re, os
O = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'output')
def fnum(x, f='%.2g'):
    try: return f % float(x)
    except: return str(x)
print('### Exactness (task 3): rows = comparison against the reference (plain Baranov under the plain walk, unfished trajectory kept)\n')
print('| model | selectivity | purpose | test | objective rel. | gradient rel. (max, scaled) | infeasible fn (ref / test) | non-finite infeasible gradient | simulate() |')
print('|---|---|---|---|---|---|---|---|---|')
for f in sorted(glob.glob(O + '/exact-*-sel?-*-*.csv')):
    m = re.match(r'.*/exact-(\w+)-sel(\d)-(\w+)-\w+\.csv', f)
    for r in csv.DictReader(open(f)):
        t = r['test'].replace('fixed=TRUE sel=batched zero_cells=TRUE ', '').replace('purpose=%s ' % m.group(3), '')
        print('| %s | %s | %s | `%s` | %s | %s | %s / %s | %s | %s |' % (m.group(1), 'per step' if m.group(2) == '1' else 'constant', m.group(3), t,
              fnum(r['fn_rel']), fnum(r['gr_rel_max']), fnum(r['inf_fn_ref'], '%.6g'), fnum(r['inf_fn_test'], '%.6g'), r['inf_gr_nonfinite'], r['simulate']))
print()
print('### Costs (task 1, 4, 5)\n')
rows = list(csv.DictReader(open(O + '/cost.csv')))
print('| model | label | selectivity | joint tape lines | joint gradient (s) | Laplace gradient (s) | inner Hessian (s) | peak memory (MB) | load start / end | objective |')
print('|---|---|---|---|---|---|---|---|---|---|')
for r in rows:
    if r['laplace_gr_s'] in ('', 'NA'): continue
    print('| %s | %s | %s | %s | %s | %s | %s | %s | %s / %s | %s |' % (r['model'], r['label'], 'per step' if r['selstep'] == '1' else 'constant', r['tape_joint'],
        fnum(r['grad_joint_median_s'], '%.3f'), fnum(r['laplace_gr_s'], '%.1f'), fnum(r['inner_hess_steady_s'], '%.2f'), fnum(r['peak_mb'], '%.0f'), r['load_start'], r['load_end'], fnum(r['objective_joint'], '%.4f')))

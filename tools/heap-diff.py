"""What the heap gained between two outputs of `heap -s`: heap-diff.py BEFORE AFTER"""
import os, re, sys

def kinds(name):
    out = {}
    for l in open(name, errors='replace'):
        m = re.match(r'\s*(\d+)\s+(\d+)\s+[\d.]+\s+(\S.*?)\s*$', l)
        if m: out[m[3]] = (int(m[1]), int(m[2]))
    return out

missing = [f for f in sys.argv[1:3] if not os.path.exists(f) or os.path.getsize(f) == 0]
if missing:
    print('      not measured, the test never got there')
    sys.exit()
a, b = kinds(sys.argv[1]), kinds(sys.argv[2])
rows = sorted(((b.get(k, (0, 0))[1] - a.get(k, (0, 0))[1], b.get(k, (0, 0))[0] - a.get(k, (0, 0))[0], k) for k in a.keys() | b.keys()), reverse=True)
print(f'      {sum(r[0] for r in rows) / 1e6:.1f} MB more in use on the heap. The largest gains, in bytes and pieces:')
for size, n, kind in rows[:15]:
    if size > 0: print(f'      {size:>10} {n:>6}  {kind}')

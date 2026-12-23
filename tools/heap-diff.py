"""What grew between two outputs: heap-diff.py BEFORE AFTER for `heap -s`, heap-diff.py --kinds BEFORE AFTER
for `footprint`."""
import os, re, sys

UNITS = {'B': 1, 'KB': 1024, 'MB': 1024 ** 2, 'GB': 1024 ** 3}

def pieces(name):
    out = {}
    for l in open(name, errors='replace'):
        m = re.match(r'\s*(\d+)\s+(\d+)\s+[\d.]+\s+(\S.*?)\s*$', l)
        if m: out[m[3]] = (int(m[2]), int(m[1]))
    return out

def kinds(name):
    """Dirty, clean, reclaimable, regions and the kind. The first is what counts."""
    out = {}
    for l in open(name, errors='replace'):
        m = re.match(r'\s*([\d.]+) (B|KB|MB|GB)\s+[\d.]+ \w+\s+[\d.]+ \w+\s+(\d+)\s+(\S.*?)\s*$', l)
        if m: out[m[4]] = (int(float(m[1]) * UNITS[m[2]]), int(m[3]))
    return out

read = kinds if sys.argv[1] == '--kinds' else pieces
files = sys.argv[-2:]
if any(not os.path.exists(f) or os.path.getsize(f) == 0 for f in files):
    print('      not measured, the test never got there')
    sys.exit()
a, b = read(files[0]), read(files[1])
rows = sorted(((b.get(k, (0, 0))[0] - a.get(k, (0, 0))[0], b.get(k, (0, 0))[1] - a.get(k, (0, 0))[1], k) for k in a.keys() | b.keys()), reverse=True)
if read is pieces: print(f'      {sum(r[0] for r in rows) / 1e6:.1f} MB more in use on the heap. The largest gains, in bytes and pieces:')
for size, n, kind in rows[:12]:
    if size > 0: print(f'      {size:>10} {n:>6}  {kind}')

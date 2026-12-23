"""Reads PNGs with zlib, which is stricter than Blood's decoder: check-png.py DIR
DIR holds p0.png with its pixels in p0.raw and so on, from `draw DIR pictures`."""
import glob, struct, sys, zlib

bad = 0
names = glob.glob(sys.argv[1] + '/p*.png')
for name in names:
    try:
        d = open(name, 'rb').read()
        i, z, w, h, kind = 8, b'', 0, 0, 0
        while i < len(d):
            n, t = struct.unpack('>I4s', d[i:i + 8])
            body = d[i + 8:i + 8 + n]
            assert zlib.crc32(t + body) == struct.unpack('>I', d[i + 8 + n:i + 12 + n])[0], 'checksum of a chunk'
            if t == b'IHDR': w, h, _, kind = struct.unpack('>IIBB', body[:10])
            if t == b'IDAT': z += body
            i += 12 + n
        raw = zlib.decompress(z)
        size = 4 if kind == 6 else 3
        above, pixels = bytes(w * size), b''
        for y in range(h):
            line = raw[y * (1 + w * size):(y + 1) * (1 + w * size)]
            assert line[0] in (0, 2), 'filter'
            above = line[1:] if line[0] == 0 else bytes((a + b) & 255 for a, b in zip(line[1:], above))
            pixels += above
        want = open(name[:-3] + 'raw', 'rb').read()
        for c, at in enumerate((2, 1, 0, 3)[:size]): assert pixels[c::size] == want[at::4], 'pixels'
    except Exception as e:
        bad += 1; print('FAIL ', name, e)
print(f'{len(names)} pictures read with zlib, {bad} wrong')
sys.exit(1 if bad or not names else 0)

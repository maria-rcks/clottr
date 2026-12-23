"""Packs the logo on a dark tile as an .icns file: icon.py logo.svg out.icns"""
import re, struct, subprocess, sys

path = re.search(r'(<path .*?/>)', open(sys.argv[1]).read()).group(1)
# Apple's grid: a tile of 824 in a canvas of 1024.
svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
<rect x="100" y="100" width="824" height="824" rx="186" fill="#1C1C1E"/>
<g transform="translate(512 512) scale(9) translate(-32 -32)">{path}</g></svg>'''
parts = b''
for kind, size in ((b'ic11', 32), (b'ic07', 128), (b'ic08', 256), (b'ic09', 512)):
    png = subprocess.run(['rsvg-convert', '-w', str(size), '-h', str(size)], input=svg.encode(), capture_output=True, check=True).stdout
    parts += kind + struct.pack('>I', len(png) + 8) + png
open(sys.argv[2], 'wb').write(b'icns' + struct.pack('>I', len(parts) + 8) + parts)

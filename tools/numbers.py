"""Draws docs/numbers-light.svg and docs/numbers-dark.svg from the values below and prints them in words.

They come from `link.sh` and `run.sh --test` on an Apple M2 with macOS 27.3. Only measured values belong here."""
import os

# Title, how a value is written, and the bars: name, value, whether it is clottr's.
GROUPS = [
    ('Size on disk', lambda v: f'{v / 1000:.0f} KB', [('clottr', 540807, True), ('its limit', 600000, False)]),
    ('Memory while waiting', lambda v: f'{v:.1f} MB', [('after 60 pictures', 11.5, True), ('after the editor', 28.6, True), ('its limit', 30, False)]),
    ('Until it can be pasted', lambda v: f'{v:.1f} ms' if v < 10 else f'{v:.0f} ms', [('whole screen', 2.87, True), ('edited picture', 2.99, True), ('one window', 66.92, True)]),
]
WIDE, COLUMN, LABEL, BAR = 760, 402, 116, 150

def draw(strong, weak, gray):
    out, heights = [], [32 + 21 * max(len(g[2]) for g in GROUPS[i:i + 2]) for i in range(0, len(GROUPS), 2)]
    for i, (title, write, bars) in enumerate(GROUPS):
        x, y = COLUMN * (i % 2), sum(heights[:i // 2])
        out.append(f'<text x="{x}" y="{y + 12}" font-size="15" font-weight="600" fill="{strong}">{title}</text>')
        most = max(v for _, v, _ in bars)
        for k, (name, v, ours) in enumerate(bars):
            top, w = y + 26 + 21 * k, max(3, BAR * v / most)
            ink, bold = (strong, ' font-weight="600"') if ours else (weak, '')
            out.append(f'<text x="{x}" y="{top + 11}" font-size="13" fill="{ink}"{bold}>{name}</text>'
                       f'<rect x="{x + LABEL}" y="{top}" width="{w:.1f}" height="14" rx="3" fill="{"#E51732" if ours else gray}"/>'
                       f'<text x="{x + LABEL + w + 7:.1f}" y="{top + 11}" font-size="13" fill="{ink}"{bold}>{write(v)}</text>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {WIDE} {sum(heights)}" '
            f'font-family="-apple-system,BlinkMacSystemFont,\'Segoe UI\',Helvetica,Arial,sans-serif">{"".join(out)}</svg>\n')

docs = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'docs')
open(f'{docs}/numbers-light.svg', 'w').write(draw('#111111', '#666666', '#b9b9b9'))
open(f'{docs}/numbers-dark.svg', 'w').write(draw('#f2f2f2', '#a3a3a3', '#5a5a5a'))
print(' '.join(f'{t}: ' + ', '.join(f'{n} {w(v)}' for n, v, _ in b) + '.' for t, w, b in GROUPS))

# Numbers

Everything the [README](../README.md) shows, and the rest. `tools/numbers.py` draws the picture.

- **The machine:** an Apple M2 with macOS 27.3 and a display of 2560×1664 pixels.
- **The programs:** clottr as of 23 December 2026, and Shottr 1.10.0.

## Size and memory

| | clottr | Shottr 1.10.0 |
|---|---|---|
| Size of the app | 591 KB | 7.4 MB |
| Memory while waiting, just started | 12 MB | |
| Memory while waiting, after use | 32 MB | 78 MB |
| Processor time in 10 seconds of waiting | none | |

- **Size:** for clottr the sum of all its files, 591,335 bytes. For Shottr what `du` counts, 7,204 KB in units of 1,024 bytes. For clottr `du` counts 584 KB in the same units.
- **Memory:** what macOS's `footprint` counts. clottr's value after use comes from its self test, after 60 pictures, one editor with all kinds of marks, and opening the settings ten times. Before the settings it was 26 MB. Shottr's comes from a copy that had been in use for days and was waiting. It wasn't put through the same steps, so this is no race.
- Most of what clottr keeps after use is macOS's own: what it loaded for the settings window and the editor.
- Empty cells weren't measured.

## Time

Only clottr's, in milliseconds, all from one run of the self test. A run just before it was up to a quarter faster in some rows.

| | Middle | Worst |
|---|---|---|
| Shortcut until the frozen screen is in place | 17.9 | 41.3, the first after the start |
| Whole screen until it can be pasted | 3.2 | 7.3 |
| A window by itself until it can be pasted | 67.0, one try | |
| A change in the editor until it can be pasted | 3.4 | 4.5 |
| One step of dragging in the editor | 2.9 | 7.4 |
| Taking in one picture while scrolling | 1.4 | 1.7 |
| A long picture of 1200×5610 until it can be pasted | 23.9, one try | |

"Can be pasted" means that the finished PNG is on the clipboard. An app that pastes sooner waits only for the rest. The whole screen in this row is a made-up picture of its size.

## Limits

clottr's build fails above 640,000 bytes (600,000 until Blood 0.0.22, whose code is 34 KB larger), and its test above 31 MB of waiting memory, or 35 MB once the settings were open.

## One-thread PNG comparison on Linux

From the project root with Blood 0.0.22 and uv, run

```sh
dir=$(mktemp -d)
blood pkg fetch
blood build draw.main --release -o "$dir/draw"
"$dir/draw" "$dir" encode
uv run --no-project --with pillow==13.0.0 python tools/check-png.py "$dir" encode
```

This compares the serial Blood encoder and Pillow at zlib levels 1 and 6.
Each starts with the same 2560 × 1664 synthetic screen in its native pixel
layout. The median covers 15 in-memory encodes after one warm-up. File I/O,
input preparation and pixel verification are outside the timer. Compare
bytes as well as time. The encoders choose different filters and metadata.
These numbers do not measure the parallel Mac clipboard path or Shottr.

# Numbers

Everything the [README](../README.md) shows, and the rest. `tools/numbers.py` draws the picture.

- **The machine:** an Apple M2 with macOS 27.3 and a display of 2560×1664 pixels.
- **The programs:** clottr as of 23 December 2026, and Shottr 1.10.0.

## Size and memory

| | clottr | Shottr 1.10.0 |
|---|---|---|
| Size of the app | 557 KB | 7.4 MB |
| Memory while waiting, just started | 12 MB | |
| Memory while waiting, after use | 33 MB | 78 MB |
| Processor time in 10 seconds of waiting | none | |

- **Size:** for clottr the sum of all its files, 557,351 bytes. For Shottr what `du` counts, 7,204 KB in units of 1,024 bytes. `du` rounds every file up, which adds at most a few percent to clottr.
- **Memory:** what macOS's `footprint` counts. Both values after use come from different days: clottr's from the end of its self test, one version before this one, after pictures, the editor, the settings, 15 real captures, a window and reading text. Shottr's comes from a copy that had been in use for days and was waiting. It wasn't put through the same steps, so this is no race.
- Most of what clottr keeps after use is macOS's own: what it loaded for the settings window and the editor.
- Empty cells weren't measured.

## Time

Only clottr's. The self test has it, in milliseconds.

| | Middle | Worst |
|---|---|---|
| Shortcut until the frozen screen is in place | 16.8 | 44.9, the first after the start |
| Whole screen until it can be pasted | 2.9 | 7.1 |
| A window by itself until it can be pasted | 66.9, one try | |
| A change in the editor until it can be pasted | 3.0 | 4.4 |
| One step of dragging in the editor | 2.7 | 8.0 |
| Taking in one picture while scrolling | 1.4 | 1.5 |
| A long picture of 1200×5610 until it can be pasted | 20.9, one try | |

"Can be pasted" means that the finished PNG is on the clipboard. An app that pastes sooner waits only for the rest. The whole screen in this row is a made-up picture of its size.

## Limits

clottr's build fails above 600,000 bytes, and its test above 31 MB of waiting memory, or 35 MB once the settings were open.

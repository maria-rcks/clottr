<img src="logo/clottr-wordmark.svg" alt="clottr" height="64">

A small, fast screenshot tool for macOS 15 and later on Apple silicon, written in [Blood](https://blood-lang.org).

Press **⇧⌘S**, drag, and paste. The picture is on the clipboard when the mouse button comes up.

| While dragging | |
|---|---|
| Shift | square |
| Option | snap to edges nearby |
| Space | move the selection |
| Command | slow pointer |
| Arrows or WASD, with Shift | move by 1 or 10 pixels |
| Z | ten times larger |
| L | lens on or off |
| T | read the text or QR code in the selection instead |
| C | the color under the pointer, with Shift that of text, with Option the average. Drag to compare two |
| M | the distance between the edges around the pointer |
| P | pin the selection above all windows |
| Space before dragging | choose a window |
| Return | the whole screen |
| Escape | never mind |

A click on the small preview opens the editor. So does a picture from the menu, the clipboard or Finder. Every finished change is on the clipboard by itself, and closing asks nothing.

| In the editor | |
|---|---|
| Letters | tools: V C A L R O P H T N B X E S, filled F G, only text M, detail D, ruler U |
| Shift | straight lines, squares |
| Option | snap to edges in the picture |
| Command | snap to nothing |
| Drag the save button | the picture as a file, into another app |
| ⌘Z, ⇧⌘Z | undo, redo |
| ⌘S, ⇧⌘S | save, save as |
| ⌘D, arrows, Delete | duplicate, move, remove a mark |
| ⌘R, ⌘L | turn right, left |
| ⌘T | read the text in it |
| ⌘N | add another capture |
| ⌘P | pin it above all windows |
| ⌘H | half size |
| ⌘0, ⌘1, ⌘+, ⌘- | full size, all of it, larger, smaller |

A pinned picture moves when you drag it, scrolling resizes it, scrolling with Option makes it see-through, and a double click closes it.

Earlier captures are kept only if you switch that on. A kept original still shows what you blurred.

clottr lives in the menu bar. It asks for one permission, screen recording, and talks to nobody.

## Build

Compile on Linux with Blood 0.0.19 and Clang, then link on a Mac with Apple's command line tools:

```sh
tools/build-mac.sh out/mac   # on Linux
out/mac/link.sh              # on the Mac, makes clottr.app and its test program
out/mac/run.sh --test        # opens nothing, about 40 seconds
```

`blood test core` tests everything that needs no Mac. `draw DIR pictures` and `tools/check-png.py DIR` read 300 PNGs back with zlib.

What it will do is in [FEATURES.md](FEATURES.md), how it works in [DESIGN.md](DESIGN.md), and what was read to write it in [ORIGINS.md](ORIGINS.md). MIT license.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="clottr" height="56">
</picture>

A small, fast screenshot tool for the Mac, written in [Blood](https://blood-lang.org). Press **⇧⌘S**, drag, and paste: the picture is on the clipboard when the mouse button comes up.

Early work, in use on one Mac. [STATUS.md](STATUS.md) says what has been seen working and what hasn't.

## How much smaller

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Space on disk: clottr 557 KB, Shottr 1.10 7.4 MB. Memory while it waits: clottr 33 MB, Shottr 1.10 78 MB. From letting go of the mouse until you can paste: whole screen 2.9 ms, one window 67 ms." width="760">
</picture>

Measured on an Apple M2 with macOS 27.3. Shottr's memory is from a copy that had been in use for days, and how soon one can paste from it wasn't measured. While waiting, clottr uses no processor time.

[All numbers](docs/numbers.md)

## Capture

It captures an area, a window, the whole screen, the same area again, or something long while you scroll it. It reads text and QR codes, picks colors, measures distances and pins pictures above all windows.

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
| R | scroll what is in the selection and get one long picture |
| Space before dragging | choose a window |
| Return | the whole screen |
| Escape | never mind |

**Long pictures:** choose Scrolling from the menu or press R, mark the part that scrolls, scroll it by hand, and press Return. Headers and footers that stay in place appear once. Escape throws it away. After a click elsewhere, any shortcut of clottr's ends it.

## Edit

A click on the small preview opens the editor. So does a picture from the menu, the clipboard or Finder. Every finished change is on the clipboard by itself, and closing asks nothing.

| In the editor | |
|---|---|
| Letters | tools: V C A L R O P H T N B X E S, filled F G, only text M, detail D, ruler U, hand-drawn Q W Y |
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
| ⌘V | paste a picture onto it. The three sizes make it see-through |
| ⌘P | pin it above all windows |
| ⌥⌘P | print |
| ⌘H | half size |
| ⌘0, ⌘1, ⌘+, ⌘- | full size, all of it, larger, smaller |

A pinned picture moves when you drag it, scrolling resizes it, scrolling with Option makes it see-through, and a double click closes it.

## Private

clottr has no account and no tracking, and never uses the network. It asks for one permission, screen recording. Earlier captures are kept only if you switch that on, because a kept original still shows what you blurred.

Should clottr ever crash, it writes the picture you were working on to its own folder first. The next start offers it, with its marks, and deletes the file.

## Not there yet

Scrolling by itself, before-and-after GIFs, uploading, and `clottr://` addresses for launchers. [FEATURES.md](FEATURES.md) has the whole list.

## Build

There is no download yet. You need a Mac with Apple silicon, macOS 15 or later and Apple's command line tools, and a Linux machine on x86-64 with Blood 0.0.20, Clang, LLD, LLVM and Python 3.

```sh
tools/build-mac.sh out/mac   # on Linux
```

Copy `out/mac` to the Mac. There:

```sh
./link.sh          # makes clottr.app, and clottr-test.app beside it
./run.sh --test    # opens no window, about 75 seconds
```

`blood test core` tests everything that needs no Mac. [DESIGN.md](DESIGN.md) says how clottr works.

## License

[MIT](LICENSE). [ORIGINS.md](ORIGINS.md) lists what was read to write clottr.

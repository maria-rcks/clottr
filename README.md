<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="clottr" height="56">
</picture>

A small, fast screenshot tool for the Mac, written in [Blood](https://blood-lang.org). Press **⇧⌘S**, drag, and paste: the picture is on the clipboard when the mouse button comes up.

Early work, in use on one Mac. No account, no tracking, no network.

## How much smaller

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Space on disk: clottr 591 KB, Shottr 1.10 7.4 MB. Memory while it waits: clottr 32 MB, Shottr 1.10 78 MB. From letting go of the mouse until you can paste: whole screen 3.2 ms, one window 67 ms." width="760">
</picture>

Measured on an Apple M2. Shottr's memory is from a copy that had been in use for days. [All numbers](docs/numbers.md)

## Build

```sh
tools/build-mac.sh out/mac   # on Linux, with Blood 0.0.20, Clang, LLD, LLVM and Python 3
./link.sh                    # in that folder on the Mac: makes clottr.app
```

There is no download yet. [All keys, for capturing and editing](docs/guide.md#capture)

[In detail](docs/guide.md) · [How it works](DESIGN.md) · [What works](STATUS.md)

## License

[MIT](LICENSE). [ORIGINS.md](ORIGINS.md) lists what was read to write clottr.

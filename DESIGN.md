# Design

clottr is a screenshot tool for macOS 15 and later on Apple silicon, written in Blood. The shortest way through it is Cmd+Shift+S, drag, Cmd+V in another app, and that has to feel instant.

## Parts

- `core/` needs no Mac: geometry, snapping, stitching, blur, drawing into a buffer, undo, file names, picture formats. It is tested on Linux.
- `app/` talks to macOS. `sys.blood` declares every call once, the other files use them.
- `tools/build-mac.sh` compiles for the Mac on Linux, `tools/link.sh` links and signs there.

- `draw/` draws clottr's windows into files on Linux, from the positions and colors in `core/look.blood` that the app uses too.

There is no Objective-C so far. If something needs it, this page says what and why.

## Before the shortcut

One hidden panel per display, its layers and the capture settings exist from the start, and are made again only when displays change. macOS takes long to list its displays, so that never happens after a key press. While waiting, clottr sleeps in the event loop: no timers, no stream, and so no recording mark in the menu bar.

## From the shortcut to the clipboard

1. **Shortcut.** Carbon's `RegisterEventHotKey` hands the keys to clottr and not to the app in front, where Cmd+Shift+S often means "Save as". It needs no permission.
2. **Frozen screen.** ScreenCaptureKit draws the display into shared memory. That memory becomes the content of a layer without a copy, and the panel comes to the front. The panel takes keys without making clottr the active app, so the app in front stays as it was.
3. **Selecting.** Dimming, frame, sizes and magnifier are layers over the same memory. Moving the mouse moves layers, and the window server draws.
4. **Mouse up.** The chosen part is copied out of shared memory. The clipboard is claimed at once, with a promise for PNG and TIFF, and other threads make the PNG and hand it over. The encoder is our own: it cuts the picture into strips and packs them on every core. macOS brings the threads. An app that pastes earlier waits only for the rest of that work.
5. **Editor.** It opens after the clipboard is claimed, never before.

After each finished change, step 4 runs again for the edited picture. Closing hands over what is still missing. If nothing changed since the last time, clottr leaves the clipboard alone, because something else may be on it by then.

## Editor

One buffer holds the capture, a list holds the drawings, and `core/` paints both into the buffer that is shown, copied and saved. So what you see is what gets pasted. Blur, pixelate and erase replace the pixels in every picture that leaves clottr. The original stays in memory for undo, and on disk only if earlier captures are kept.

## Look

Dark, calm, native controls, SF Symbols, accent `#E51732`. Little text, nothing that explains the obvious.

Pictures are sRGB, so a color read from one is the color a web page would write.

## Permissions

Only screen recording, asked for once. Accessibility is asked for only when scrolling by itself is used for the first time.

macOS ties a permission to the signature. An ad hoc signature normally names one exact build, so every update would lose the permission. `link.sh` therefore gives clottr a requirement that names the app instead. Another program could claim the same name and inherit the permission, so the stronger way is a signing key of our own, kept in a file and used by a tool that needs no keychain. That is for published versions.

macOS 15 and later may ask again from time to time whether an app should keep recording the screen. No app can switch that off.

**Plan for published versions, nothing of it exists yet:** a self-made certificate for code signing, created once with `openssl` and kept as an encrypted file outside the repository. [`rcodesign`](https://github.com/indygreg/apple-platform-rs) signs with it on Linux, so no keychain is involved. The requirement then names clottr and that certificate, every later version meets it, and nobody without the file can. Losing the file costs every user one new permission.

## Limits

These fail the build or the test. Raising one is a decision, not a fix.

| | At most | Checked by |
|---|---|---|
| App on disk, with everything in it | 600,000 bytes | `build-mac.sh`, `link.sh` |
| Memory while waiting, hidden overlay included, and again after 30 pictures | 25 MB | `run.sh --test` |
| Processor in 10 seconds of waiting, seen from outside | nothing | `run.sh --test` |

There is no timer unless a delayed capture or the preview needs one, and one look back 0.7 seconds after the last work, which hands free memory to macOS. The picture of the screen leaves memory when its PNG is made, the PNG when the preview closes.

## Speed

Measured on an Apple M2 with a 2560×1664 display, against Shottr 1.10, in this order:

| | clottr | Shottr |
|---|---|---|
| Mouse up until the picture can be pasted | | |
| Shortcut until the selection shows | | |
| Mouse up until the editor shows | | |
| Copying the whole screen | | |
| Memory while waiting | | |
| Processor while waiting | | |
| Size of the app | | |

Empty cells are not measured yet.

## Order

1. Feature list, this page, proofs for shortcut, frozen screen and capture.
2. Area, window and screen, copy and save, menu bar and settings. From here on it is usable.
3. Editor.
4. Text recognition, colors, measuring, pinning.
5. Scrolling.
6. The rest.

# Design

clottr is a screenshot tool for macOS 15 and later on Apple silicon, written in Blood. The shortest way through it is Cmd+Shift+S, drag, Cmd+V in another app, and that has to feel instant.

## Parts

- `core/` needs no Mac: geometry, snapping, stitching, blur, drawing into a buffer, undo, file names, picture formats. It is tested on Linux.
- `app/` talks to macOS. `sys.blood` declares every call once, the other files use them.
- `tools/build-mac.sh` compiles for the Mac on Linux, `tools/link.sh` links and signs there.

- `app/check.blood` is the self test. It is built into a program of its own from the same package with another entry, so users don't carry it. It goes by clottr's name, so both share one permission, but keeps its settings apart.
- `draw/` draws clottr's windows into files on Linux, from the positions and colors in `core/look.blood` that the app uses too.

There is no Objective-C so far. If something needs it, this page says what and why.

## Before the shortcut

One hidden panel per display, its layers and the capture settings exist from the start, and are made again only when displays change. macOS takes long to list its displays, so that never happens after a key press. While waiting, clottr sleeps in the event loop: no timers, no stream, and so no recording mark in the menu bar.

## From the shortcut to the clipboard

1. **Shortcut.** Carbon's `RegisterEventHotKey` hands the keys to clottr and not to the app in front, where Cmd+Shift+S often means "Save as". It needs no permission.
2. **Frozen screen.** ScreenCaptureKit draws the display into shared memory. That memory becomes the content of a layer without a copy, and the panel comes to the front. The panel takes keys without making clottr the active app, so the app in front stays as it was.
3. **Selecting.** Dimming, frame, sizes and magnifier are layers over the same memory. Moving the mouse moves layers, and the window server draws.
4. **Mouse up.** The chosen part is copied out of shared memory. The clipboard is claimed at once, with a promise for PNG and TIFF, and other threads make the PNG and hand it over. The encoder is our own: it cuts the picture into strips and packs them on every core. macOS brings the threads. Pixels never lie in malloc, whose regions kept the holes that blocks of this size leave. They are in shared memory or in mappings that go back to macOS with the job (`app/sheet.blood`). An app that pastes earlier waits only for the rest of that work.
5. **Editor.** It opens after the clipboard is claimed, never before.

After each finished change, step 4 runs again for the edited picture. Closing hands over what is still missing. If nothing changed since the last time, clottr leaves the clipboard alone, because something else may be on it by then.

## Editor

`core` holds the original pixels and a list of marks, and one function paints any part of both. The original lies in shared memory that a layer shows as it is. Over it lie tiles of 512 pixels, but only where a mark reaches, and only those under a change are painted again. The clipboard and files get the same function's pixels, so what you see is what gets pasted.

Undo keeps whole states, but no pixels: marks are only numbers, and nothing can be forgotten. After each finished change the clipboard is claimed and filled as after a capture. Closing asks nothing.

Blur and pixelate are made from one average color per square, so two texts with the same averages come out the same, and neither can be read back. Their soft edge lies outside of what they hide. The original leaves clottr only without what was hidden, and is gone when the window closes, unless earlier captures are kept.

Marks snap to the edges and middles of the picture and of other marks, and a thin line shows to what.

The bar has nine places. A long press or a right click brings out the relatives of a tool, and a letter reaches each directly: V C A L R O P H T N B X E S, F and G for filled shapes, M for blurring only text, D for an enlarged detail. What a detail shows is taken after blurring.

Turning turns the original in memory and moves the marks along, so undo only has to turn it back.

## Looking closer

Colors and distances use the same frozen screen as a selection, but don't dim it. A color is the pixel itself, the average around it, or that of the text nearby, and dragging from one to another tells their contrast by WCAG 2 and APCA. Measuring goes from the pointer to where something else begins, on all four sides. Both end up on the clipboard as text.

A pin is a panel above all windows that shows its picture from shared memory. Nothing else holds the picture, so it is gone when the pin is.

Adding a capture makes a new original from the visible part and the added one. The earlier original stays in memory while the editor is open, so that undo can go back to it.

## Earlier captures

Off by default, because a kept original still shows what was blurred. The settings say so next to the switch. Switched on, the last 10 captures lie in `~/Library/Application Support/clottr/earlier`, each as PNG with its marks in a file beside it, and open from the menu with every mark still editable. Switching it off deletes them at once.

The marks have a format of their own with a version (`core/keep.blood`). Later versions have to read it, so its numbers never change their meaning. A broken file is refused, and the picture opens without marks.

## Reading text

Apple's Vision reads text and QR codes. It keeps its models in memory once they are loaded, which is more than clottr may take. So clottr starts itself again with `--read`, gets the text through a pipe, and what Vision took ends with that process. The waiting app never loads Vision.

Three of these look at the picture at the same time: one reads carefully, one fast, one looks for codes. A code wins, then careful text if it comes within 1.5 seconds, then fast text. On some Macs the careful model can't be loaded and never answers. Then it isn't asked again until the Mac is started anew. Codes are looked for by Vision, which knows every kind, and by Core Image, which finds QR codes sooner. The first with a result wins. After 5 seconds without anyone, clottr says that macOS can't read. Who wins is decided in `core/race.blood`.

## Look

Dark, calm, native controls in the settings, accent `#E51732`. Little text, nothing that explains the obvious. The signs are our own, kept as paths in `core/sign.blood`, so no system symbols have to be loaded.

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
| Memory while waiting, hidden overlay included, and again after 60 pictures, preview, settings and editor | 30 MB | `run.sh --test` |
| The same once the settings were open, for which macOS keeps what it loaded | 33 MB | `run.sh --test` |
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

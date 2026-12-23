# Design

clottr is a screenshot tool for macOS 15 and later on Apple silicon, written in Blood. The shortest way through it is Cmd+Shift+S, drag, Cmd+V in another app, and that has to feel instant.

## Parts

- `core/` needs no Mac: geometry, snapping, stitching, blur, drawing into a buffer, undo, file names, picture formats. It is tested on Linux.
- `app/` talks to macOS. `sys.blood` declares every call once, the other files use them.
- `tools/build-mac.sh` compiles for the Mac on Linux, `tools/link.sh` links and signs there.
- `app/check.blood` is the self test. It is built into a program of its own from the same package with another entry, so users don't carry it. It goes by clottr's name, so both share one permission, but keeps its settings apart.
- `draw/` draws clottr's windows into files on Linux, from the positions and colors in `core/look.blood` that the app uses too.

clottr has no Objective-C of its own. Only `tools/messages.m`, a check that runs before linking, is written in it.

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

The bar has nine places. A long press or a right click brings out the relatives of a tool, and a letter reaches each directly: V C A L R O P H T N B X E S, F and G for filled shapes, Q, W and Y for hand-drawn ones, M for blurring only text, D for an enlarged detail. What a detail shows is taken after blurring.

Pasted pictures lie one after the other in a store that only grows. A mark only says which part of it is its own, so undo has no pixels to keep. They are laid onto a copy of the page before anything else is painted, so a blur over a pasted picture hides it like the page itself.

A hand-drawn line is the clean one seen through a slight wobble, painted twice. The wobble belongs to the mark and moves with it.

Turning turns the original in memory and moves the marks along, so undo only has to turn it back.

## Looking closer

Colors and distances use the same frozen screen as a selection, but don't dim it. A color is the pixel itself, the average around it, or that of the text nearby, and dragging from one to another tells their contrast by WCAG 2 and APCA. Measuring goes from the pointer to where something else begins, on all four sides. Both end up on the clipboard as text.

A pin is a panel above all windows that shows its picture from shared memory. Nothing else holds the picture, so it is gone when the pin is.

Adding a capture makes a new original from the visible part and the added one. The earlier original stays in memory while the editor is open, so that undo can go back to it.

## Long pictures

The marked area is photographed again and again while someone scrolls it by hand, as fast as macOS delivers while it moves and seldom while it rests. The overlay stays as a frame that lets the mouse through, and is left out of the pictures.

`core/scroll.blood` cuts every line into eight pieces and turns each into a number. How far the page moved is the distance at which most numbers meet again. Three things keep that right:

- Pieces that stayed in place, like a header, don't vote, and what a header covers isn't compared.
- A line that occurs once counts more than one of many equal ones in a table.
- A picture that doesn't fit changes nothing. The frame then says "Too fast, go back a little".

Only new lines are copied. They go into a large mapping that macOS fills with memory as it is written to, so nothing is ever moved, and scrolling up works like scrolling down. Single-colored lines that were only seen beyond where the page came to rest are taken off at the end: they are the bounce of the last scroll.

Scrolling by hand needs no further permission. Scrolling by itself would need accessibility.

## After a crash

A capture must not be lost because clottr fails. But a picture on disk could show what someone meant to blur, so while all is well nothing is written. A small table in memory says where the latest picture lies: one that is being packed, one in the preview that wasn't copied or saved, what was scrolled so far, or the original and the marks of an editor.

Blood ends a program that breaks a rule, such as reading past the end of a list, with `_exit(101)`. It has no hook for that. `tools/build-mac.sh` redirects exactly this call to `app/rescue.blood`, and the build fails if it doesn't find it. Faults of memory and aborts come there as signals. The code there writes the picture with nothing but system calls, because whoever failed may hold a lock or have broken the heap. The beginning of the file is written last, so a file that was cut short doesn't count. Other threads go on meanwhile, so whoever is about to free a picture that is in the table stops there.

The next start shows the picture as a preview that stays, and in the menu as "Unsaved Capture", with the marks still editable. The file is renamed before it is read and then deleted, so one that itself makes clottr crash is tried once. Only the user can read the file, and one older than a day is deleted without being shown. If someone ends clottr by force or the power fails, nothing is saved.

`core/rough_tests.blood` looks for such faults with random marks, sizes and steps.

## Sleep and locked screens

What clottr prepared for a display can be out of date after sleep. When the Mac wakes, is unlocked or changes users, clottr asks macOS for its displays again, without waiting for the answer. A shortcut that comes meanwhile gets its picture as soon as the answer is there, and one that fails is tried once more with something fresh. Over a locked or sleeping screen a shortcut does nothing.

## Earlier captures

Off by default, because a kept original still shows what was blurred. The settings say so next to the switch. Switched on, the last 10 captures lie in `~/Library/Application Support/clottr/earlier`, each as PNG with its marks, and any pictures pasted onto it, in files beside it, and open from the menu with every mark still editable. Switching it off deletes them at once.

The marks have a format of their own with a version (`core/keep.blood`). Later versions have to read it, so its numbers never change their meaning. A broken file is refused, and the picture opens without marks.

## Reading text

Apple's Vision reads text and QR codes. It keeps its models in memory once they are loaded, which is more than clottr may take. So clottr starts itself again with `--read`, gets the text through a pipe, and what Vision took ends with that process. The waiting app never loads Vision.

Three of these look at the picture at the same time: one reads carefully, one fast, one looks for codes. A code wins, then careful text if it comes within 1.5 seconds, then fast text. On some Macs the careful model can't be loaded and never answers. Then it isn't asked again until the Mac is started anew. Codes are looked for by Vision, which knows every kind, and by Core Image, which finds QR codes sooner. The first with a result wins. After 5 seconds without anyone, clottr says that macOS can't read. Who wins is decided in `core/race.blood`.

## Printing

macOS prints. Its print system stays in memory once it was used, so clottr starts itself again with `--print` for each print, as it does for reading.

## Look

Dark, calm, native controls in the settings, accent `#E51732`. Little text, nothing that explains the obvious. The signs are our own, kept as paths in `core/sign.blood`, so no system symbols have to be loaded.

Pictures are sRGB, so a color read from one is the color a web page would write.

## Permissions

Only screen recording, asked for once.

macOS ties a permission to the signature. An ad hoc signature normally names one exact build, so every update would lose the permission. `link.sh` therefore gives clottr a requirement that names the app instead. Another program could claim the same name and inherit the permission, so the stronger way is a signing key of our own, kept in a file and used by a tool that needs no keychain. That is for published versions.

macOS 15 and later may ask again from time to time whether an app should keep recording the screen. No app can switch that off.

**Plan for published versions, nothing of it exists yet:** a self-made certificate for code signing, created once with `openssl` and kept as an encrypted file outside the repository. [`rcodesign`](https://github.com/indygreg/apple-platform-rs) signs with it on Linux, so no keychain is involved. The requirement then names clottr and that certificate, every later version meets it, and nobody without the file can. Losing the file costs every user one new permission.

## Limits

These fail the build or the test. Raising one is a decision, not a fix.

| | At most | Checked by |
|---|---|---|
| App on disk, with everything in it | 600,000 bytes | `build-mac.sh`, `link.sh` |
| Memory while waiting, hidden overlay included, and again after 60 pictures, preview and editor | 31 MB | `run.sh --test` |
| The same once the settings were open, for which macOS keeps what it loaded | 35 MB | `run.sh --test` |
| Growth between the sixth and the tenth editor in a row, and the same for the settings | 1 MB | `run.sh --test` |
| Processor in 10 seconds of waiting, seen from outside | nothing | `run.sh --test` |

`footprint` is the measure, not what malloc calls in use. After the test's editor step that is 493 MB: macOS keeps the pixels of the last pictures it decoded, a whole screen is 17 MB, and the test decodes 28 pictures of that size or more. They are purgeable, which means macOS takes them back whenever it wants, and they count as 0 in the footprint. `kCGImageSourceShouldCache` set to false changed nothing about it.

There is no timer unless a delayed capture or the preview needs one, and one look back 0.7 seconds after the last work, which hands free memory to macOS. The picture of the screen leaves memory when its PNG is made, the PNG when the preview closes.

## Speed

[docs/numbers.md](docs/numbers.md) has every measured value and how it was measured.

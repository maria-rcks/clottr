# Features

What Shottr 1.10 does according to its public pages, and the step in which clottr gets it. Steps are explained in DESIGN.md. "Done" means that it was seen working on a Mac.

| | Feature | Step |
|---|---|---|
| **App** | Menu bar only, opens at login, one instance | 2 |
| | Shortcuts for every capture, changeable | 2 |
| | Settings: folder, file name pattern, PNG, JPEG or automatic, half size for Retina, what happens after a capture, what Esc does | 2 |
| | Hide the menu bar icon, notes when something was copied or saved | 2 |
| | Open a file, the clipboard's picture, or an earlier capture with its drawings still editable | 3 |
| | `clottr://` addresses with `then=copy,save,edit,pin`, for launchers | 6 |
| **Capture** | Area on a frozen screen: magnifier, 10× zoom, slow pointer, keys to nudge, square, pixel sizes | 2 |
| | Snapping to edges | 2 |
| | Whole screen under the pointer, any window, active window, same area again, after 3 s | 2 |
| | Window with shadow, without, or on a plain background | 2 |
| | Copy and save by itself, small preview instead of the editor | 2 |
| | Add a capture to the open picture | 3 |
| | Scrolling, down and up, by itself or by hand, up to 200,000 px | 5 |
| **Editor** | Select, crop, reset the crop, resize, rotate, canvas that grows | 3 |
| | Arrows (straight, curved, thin, double), lines, boxes, circles, freehand, highlighter, text, step numbers | 3 |
| | Colors, sizes, fill, opacity, hand-drawn style, snapping, duplicate, copy and paste of drawings | 3 |
| | Blur, pixelate and erase, also for text only | 3 |
| | Spotlight with nine strengths, enlarged detail, pictures on top with opacity | 3 |
| | Backdrop with padding, rounded corners, shadow and gradients | 3 |
| | Undo, redo, merge, zoom to pixels, pan, fit | 3 |
| | Fit a selection to its content, one side or all | 3 |
| | Drag out, save, save as, print | 3 |
| **Look closer** | Text and QR codes to the clipboard, languages, with or without line breaks | 4 |
| | Distances between edges, inner and outer, guides, stamped onto the picture | 4 |
| | Color under the pointer, average and text color, HEX to OKLCH, contrast by WCAG and APCA | 4 |
| | Pin above all windows, scroll to resize, see-through | 4 |
| **Rest** | Before and after as a moving GIF | 6 |
| | Upload to an address of your own (S3 or a plain PUT), link on the clipboard, list of uploads | 6 |

Left out on purpose: Shottr's own cloud, licences, reminders to buy, telemetry and the start window. clottr calls nobody, so it doesn't look for updates by itself.

## Different from Shottr

- **Cmd+Shift+S** captures an area out of the box. The other captures have no shortcut until one is set.
- The picture is on the clipboard when the mouse button comes up. Every finished change in the editor replaces it, and closing asks nothing.

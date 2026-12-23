# Status

Version 0.1.0, in use on one Mac since December 2026.

## Tried

On an Apple M2 with macOS 27.3, by `link.sh` and `run.sh --test`, all with hidden windows:

- It links, signs and starts. Its messages to Apple's classes and the 88 C functions compared so far fit what macOS has.
- The shortcut arrives, and waiting costs no processor time.
- Whole screens, areas and windows of the real screen are captured, without clottr's own windows.
- 12 kinds of marks, filled shapes, blurring only text, turning, cropping, a backdrop, an added capture and undo give the right picture pixel by pixel, read back by macOS from the clipboard. Python's zlib reads the PNGs as well.
- Three quick changes in a row always leave the last one on the clipboard.
- Earlier captures reopen with their marks, and are deleted when that is switched off.
- Colors, distances, pins, and every switch in the settings.
- Text and QR codes are read in processes of their own, and their memory goes with them.
- A made-up page of 5,610 lines with a header is scrolled down and up and comes out pixel by pixel.

By hand: the permission question, capturing and pasting.

On Linux: everything in `core`, among it 24,000 random editing sessions with the oddest sizes, and joining made-up scrolling pages in about 700 uneven steps, with a header, a footer and a table of equal lines, pixel by pixel.

## Not tried yet

- **Scrolling a real page.**
- **Surviving a crash on a Mac.** A second process was crashed in five ways. Four of the pictures were saved pixel by pixel. The fifth, one that was just being made, was lost, because another thread freed it too early. That is fixed and was tried 24 times on Linux, but not yet on a Mac.
- Waking up, unlocking and closing the lid.
- Printing on paper.
- Dragging a picture out into other apps, and opening one from Finder while clottr isn't running.
- How pins, colors and measuring feel in the hand.
- A second display, and one that isn't Retina.
- macOS 15 and 26, and any Mac other than the M2.
- Whether every update keeps the permission. The signature is made for that.

## Known limits

- There is no download. Whoever wants clottr builds it.
- The signature is ad hoc, so another program could claim clottr's name and inherit its permission. [DESIGN.md](DESIGN.md#permissions) has the plan for a real key.
- On the Mac it was tried on, macOS can't load its careful model for text. clottr then takes the fast one, which reads "Grüße" as "GruBe".
- Pictures longer than 16,384 pixels are copied and saved, but can't be edited or pinned, because macOS shows no longer ones.
- A scroll bar that shows while scrolling can be on a long picture in several places. Marking the area without it helps.

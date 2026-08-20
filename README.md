# Ledgerbound Copay

An AutoHotkey script with a collection of quality-of-life tweaks for the game [Ledgerbound](https://store.steampowered.com/app/3315060/Ledgerbound/) with the goal of reducing the amount of hand movement required for common actions when using mouse and keyboard.

## What the script does:

- When choosing dialogue options, pressing 1, 2, or 3 selects the corresponding option.
- In combat, while the radial action menu is visible, pressing any of QWE/ASD chooses the corresponding action on the radial wheel.
- While the radial action menu is not visible, WASD has the effect of the arrow keys. (You can still use the arrow keys if you prefer).
- Spacebar is now confirm (what Enter currently does). You can still use Enter if you really want to.
- Left-shift now shows attack ranges and healthbars (what Spacebar used to do).
- I dunno what the shift key used to do, but left-control does it now in case it has some behavior that I'm missing (it's listed in the keybindings in the config files).
- The script didn't change this, but in case you didn't know, X is cancel, which is pretty useful.

## Installation

Windows-only, sorry!

1. Download AutoHotkey from https://www.autohotkey.com/ and install it
2. Save [ledgerbound-copay.ahk](https://github.com/dphilipson/ledgerbound-copay/blob/main/ledgerbound-copay.ahk) anywhere with an .ahk extension, then double-click it.
3. When you're done, close it from the AutoHotkey icon that appeared in your system tray (lower-right icons)

## Q&A

### Why is this helpful?

Currently to, for example, heal an ally, you need to click next to them, then click the heal button on the radial menu, then click confirm in the lower-right. Now you can instead click next to them, then press E to choose heal, then press spacebar to confirm, doing the same action with one click and no hand movement. Really nice when you're doing many actions in a row!

Also you can navigate dialogues with one hand, which could be helpful to certain players.

### How can I remember the hotkeys?

The hotkeys correspond to the layout on the radial menu. Or if you prefer words, think Q for ac(q)uise to avoid conflict and not make a fuss (move), W to (w)hale on enemies, and E to h(e)al. Or you can just edit the script if you prefer to do like mo(v)e, (a)ttack, h(e)al or something.

For shareholder value!

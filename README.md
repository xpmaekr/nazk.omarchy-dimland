# Dimland

An [Omarchy](https://omarchy.org/) shell plugin: the Display bar widget with an
**extra-dimming** slider. When the brightness slider is already at the floor,
Dimland keeps darkening the screen through its own overlay — useful for OLED
panels and night work, where 1% backlight is still too bright. Pure QML: no
external packages needed.

![preview](preview.png)

## Features

- **Extra-dimming slider** in the display panel, below the brightness slider:
  5–90% overlay opacity, 0 (Off) removes the dimming.
- **Scroll past the floor**: on the bar icon, scrolling down at 1% brightness
  keeps darkening; scrolling up un-dims first, then brightness resumes.
- **Remembered level**: the dim level is written back to `shell.json` and
  reapplied when the shell starts.
- Everything else from the built-in Display panel: text size, scale presets,
  per-display enable/mirror.
- Follows the Omarchy language live — catalogs for all 50 Omarchy languages.

## Install

```bash
omarchy plugin add https://github.com/xpmaekr/nazk.omarchy-dimland
```

or copy this folder into `~/.config/omarchy/plugins/nazk.dimland/` and run:

```bash
omarchy plugin enable nazk.dimland
```

## Safe install and removal

- The plugin is pure QML inside the shell: no daemons of its own, nothing on
  `PATH`, no privileged commands, no network access, no external packages.
- Its only configuration writes go through `omarchy bar set` into your
  `shell.json` (the remembered dim level).
- When the plugin is removed or the widget is disabled, its overlay windows
  are destroyed with it, so removal cannot leave the screen stuck dimmed with
  no way back.

## Use

| Action | Result |
|---|---|
| Click the display icon | Open the panel |
| Extra-dimming slider | Apply dimming at that level; 0 removes the overlay |
| Scroll down on the icon at 1% brightness | Step dimming up by 10 |
| Scroll up on the icon while dimmed | Step dimming down; brightness resumes after 0 |
| `omarchy-shell shell toggle nazk.dimland` | Open/close the panel from scripts |
| `omarchy-shell nazk.dimland dim 40` | Set the dim level from scripts or a keybinding (0–90) |

The panel is keyboard-driven like the built-in one: `j/k` walk the rows,
`h/l` move the focused slider, `Esc` closes.

## Structure

A bar-widget plugin: `BarWidget.qml` is the manifest entry point — it owns the
bar icon and the IPC routes, and loads `Panel.qml` (the display panel itself)
through a `Loader`, forwarding the panel lifecycle the shell expects
(`open`, `close`, `opened`, popout switching). Both files share the same
`moduleName`. `Model.js` holds the parsing helpers, and `DimOverlay.qml` is
the dimming layer itself — a click-through black layer-shell surface on every
screen, driven by the slider and the IPC `dim` route.

## License

MIT

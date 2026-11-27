# Dimland

An [Omarchy](https://omarchy.org/) shell plugin: the Display bar widget with an
**extra-dimming** slider. When the brightness slider is already at the floor,
Dimland keeps darkening the screen through the
[dimland](https://aur.archlinux.org/packages/dimland) overlay — useful for
OLED panels and night work, where 1% backlight is still too bright.

![preview](preview.png)

## Features

- **Extra-dimming slider** in the display panel, below the brightness slider:
  5–90% dimland overlay opacity, 0 (Off) disables the overlay.
- **Scroll past the floor**: on the bar icon, scrolling down at 1% brightness
  keeps darkening through dimland; scrolling up un-dims first, then brightness
  resumes.
- **Remembered level**: the dim level is written back to `shell.json` and
  reapplied when the shell starts.
- Everything else from the built-in Display panel: text size, scale presets,
  per-display enable/mirror.
- Follows the Omarchy language live — catalogs for all 50 Omarchy languages.

## Dependency

- [`dimland`](https://aur.archlinux.org/packages/dimland) — the dimming overlay
  the plugin drives (`dimland -a <alpha>` to apply, `dimland stop` to remove).
  Without it the extra-dimming slider simply does not appear.

## Install

```bash
omarchy plugin add https://github.com/xpmaekr/omarchy-dimland
```

or copy this folder into `~/.config/omarchy/plugins/nazk2.dimland/` and run:

```bash
omarchy plugin enable nazk2.dimland
```

## Safe install and removal

- The plugin is pure QML inside the shell: no daemons of its own, nothing on
  `PATH`, no privileged commands, no network access.
- Its only configuration writes go through `omarchy bar set` into your
  `shell.json` (the remembered dim level).
- The `dimland` overlay it drives is a separate AUR package the user installs;
  the plugin never downloads or executes anything beyond the `dimland` and
  Omarchy commands shown above.
- When the plugin is removed or the widget is disabled, any overlay it was
  running is stopped, so removal cannot leave the screen stuck dimmed with no
  way back. To drop the overlay independently of the plugin, run
  `dimland stop`; to uninstall the overlay itself, remove the
  [dimland](https://aur.archlinux.org/packages/dimland) package.

## Use

| Action | Result |
|---|---|
| Click the display icon | Open the panel |
| Extra-dimming slider | Apply dimland at that level; 0 removes the overlay |
| Scroll down on the icon at 1% brightness | Step dimming up by 10 |
| Scroll up on the icon while dimmed | Step dimming down; brightness resumes after 0 |
| `omarchy-shell shell toggle nazk2.dimland` | Open/close the panel from scripts |

The panel is keyboard-driven like the built-in one: `j/k` walk the rows,
`h/l` move the focused slider, `Esc` closes.

## Structure

A bar-widget plugin: `BarWidget.qml` is the manifest entry point — it owns the
bar icon and the IPC routes, and loads `Panel.qml` (the display panel itself)
through a `Loader`, forwarding the panel lifecycle the shell expects
(`open`, `close`, `opened`, popout switching). Both files share the same
`moduleName`. `Model.js` holds the parsing helpers.

## License

MIT

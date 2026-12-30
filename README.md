# Systems monitor

[![Version](https://img.shields.io/github/v/release/mg-omarchy-plugins/systems-monitor?label=version)](https://github.com/mg-omarchy-plugins/systems-monitor/releases)

An [Omarchy](https://omarchy.org) shell plugin that sets one screen aside for full-screen pages, such as a small extra monitor. It shows one page at a time and has none of its own: other plugins bring them.

- [System gauges](https://github.com/mg-omarchy-plugins/system-gauges): load, temperatures, fans and speeds of the computer.

## Install

```bash
omarchy plugin add https://github.com/mg-omarchy-plugins/systems-monitor
omarchy plugin enable mg.systems-monitor
```

Every monitor then asks whether to use it. For a key that goes to the next page, add this to `~/.config/hypr/bindings.lua`. `Super + G` is Omarchy's key for grouping windows, which this replaces:

```lua
o.rebind("SUPER + G", "Next monitor page", "omarchy-shell mg.systems-monitor next")
```

## Use

| Command | Does |
|---|---|
| `omarchy-shell mg.systems-monitor next` | Next page; `previous` goes back |
| `omarchy-shell mg.systems-monitor show mg.system-gauges` | That page |
| `omarchy-shell mg.systems-monitor chooseScreen` | Ask for the screen again |

The page covers the whole screen and the bar on it. A window opened there comes before the page, and the bar shows until it is closed. The other monitors stay as they are.

The screen and the last page are kept in `~/.config/omarchy/systems-monitor.json`. `screen` is a monitor's model or its output, such as `DP-3`; empty is none.

## Bring a page

Any plugin can. Give it the kind `page` and an entry point for it, beside whatever else it is:

```json
"kinds": ["page"],
"entryPoints": { "page": "Page.qml" }
```

- The page is a QML item. It is made as large as the screen, so it should fit any size, and it lies on the theme's background.
- It is found while its plugin is enabled, and pages take turns in the order of their plugin ids.
- Only the page on the screen is loaded. It is destroyed when another one takes its place, so its timers and processes stop by themselves. What it should remember belongs in a singleton or a file.
- It gets no mouse or keyboard focus for typing. Clicks do reach it.
- A plugin with a `qmldir` must list every QML file in it that others use, or Omarchy does not find them.

## Develop

```bash
node --test tests/
omarchy plugin validate .
```

## Versions

The [releases page](https://github.com/mg-omarchy-plugins/systems-monitor/releases) says what changed in each version. The middle number goes up for new features, the last one for fixes. `omarchy plugin update mg.systems-monitor` brings the newest.

## License

[MIT](LICENSE)

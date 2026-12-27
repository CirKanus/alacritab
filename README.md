# Alacritab

**English** | [Español](README.es.md)

[Alacritty](https://github.com/alacritty/alacritty) with tabs, changing as little
as possible. It can be installed alongside the original Alacritty.

**Alacritab exists thanks to Alacritty.** Almost all of the code is theirs; this
project only adds the tabs, written by Max Kupriianov for
[alacritty-tabs](https://github.com/xlab/alacritty-tabs). If you don't need them,
use the original.

> **Unofficial** project, not affiliated with the Alacritty team. Please don't
> report Alacritab bugs to them.

![Icon](assets/alacritab.svg)

## How it works

This repository does not contain Alacritty's code. When building, it:

1. downloads the official version set in `VERSION`,
2. applies `patches/tabs.patch`, which adds the tabs,
3. runs `rebrand.sh`, which renames the program so that both can coexist.

Version `0.17.0.1` is the first revision based on Alacritty `0.17.0`.

| Path | Contents |
|---|---|
| `VERSION` | Alacritty version and our own revision |
| `alacritab.sh` | Every task; run it without arguments for help (in Spanish) |
| `patches/tabs.patch` | The tabs code; its header explains what changes in each file |
| `rebrand.sh` | The renaming |
| `packaging/` | AppImage and openSUSE package (OBS) |
| `examples/` | Example configuration |

## Install

There are two files under **Releases**; pick one.

### RPM for openSUSE Tumbleweed

```sh
sudo zypper install --allow-unsigned-rpm ./alacritab-*.rpm
```

It is unsigned and does not update itself: download and install each new version
again.

### AppImage

Make it executable and open it.

First put it where you want to keep it, for example `~/Applications`. When opened,
it creates two files so that it appears in the menu and Plasma shows its icon on
the window. If you move it, they are corrected the next time you open it.

- `~/.local/share/applications/Alacritab.desktop`
- `~/.local/share/icons/hicolor/scalable/apps/Alacritab.svg`

To prevent this, open it with `ALACRITAB_NO_DESKTOP=1`. If you stop using the
AppImage or switch to the RPM, delete the AppImage and those two files.

## Configure

The configuration lives in `~/.config/alacritab/alacritab.toml`. It accepts every
Alacritty option plus the `[tabs]` section; see `examples/alacritab.toml`. Tabs
are always rectangular; you can change their colors, font style and text.

### Keyboard shortcuts

| Tabs | Shortcut |
|---|---|
| New | `Ctrl+Shift+T` |
| Close | `Ctrl+Shift+W` |
| Go to tab 1, 2… 9 | `Alt+1`, `Alt+2`… `Alt+9` |
| Next | `Ctrl+Tab` or `Ctrl+Shift+→` |
| Previous | `Ctrl+Shift+Tab` or `Ctrl+Shift+←` |
| Move forward / backward | `Ctrl+Shift+PageDown` / `Ctrl+Shift+PageUp` |
| Rename | `Ctrl+Shift+Alt+T` |

| Terminal | Shortcut |
|---|---|
| Copy / paste | `Ctrl+Shift+C` / `Ctrl+Shift+V` |
| Search forward / backward | `Ctrl+Shift+F` / `Ctrl+Shift+B` |
| Increase / decrease font size | `Ctrl++` / `Ctrl+-` |
| Reset font size | `Ctrl+0` |

The full list is in `man alacritab-bindings`. To send a shortcut to the program
you are running instead of Alacritab:

```toml
[keyboard]
bindings = [
  { key = "1", mods = "Alt", action = "ReceiveChar" },
]
```

## Build

On openSUSE Tumbleweed:

```sh
sudo zypper install git curl python3 cargo rust cmake gcc-c++ freetype-devel \
    fontconfig-devel libxcb-devel libxkbcommon-devel
./alacritab.sh appimage
```

## Change the tabs

```sh
./alacritab.sh preparar     # puts the code in src/
# edit the files in src/
./alacritab.sh probar       # runs the tests
./alacritab.sh guardar      # updates patches/tabs.patch
```

If needed, update the header of the patch. Then increase `REVISION` in `VERSION`,
commit and publish.

## Move to a new Alacritty version

A weekly job opens an issue when a new version is released.

```sh
./alacritab.sh actualizar   # moves to the latest version
./alacritab.sh probar       # runs the tests
```

If there are conflicts, the script lists the affected files. Fix them in `src/`
and run `./alacritab.sh guardar`.

## Publish

The tag must match `VERSION`. GitHub creates the release with the AppImage and
the RPM.

```sh
git commit -am "Alacritab 0.17.0.9"
git tag v0.17.0.9
git push origin main v0.17.0.9
```

## Credits and license

- [Alacritty](https://github.com/alacritty/alacritty), by its authors.
- The tabs come from [alacritty-tabs](https://github.com/xlab/alacritty-tabs), by
  Max Kupriianov, adapted to Alacritty's stable versions.

Apache 2.0 license, like Alacritty. Changes from the original: tabs were added
and the program was renamed.

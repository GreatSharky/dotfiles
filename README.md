# dotfiles

Personal dotfiles for an Arch Linux + Hyprland desktop.

## Layout

Each directory mirrors its target under `~/.config/`.

| Directory     | Configures                                                    | Target                                |
| ------------- | ------------------------------------------------------------- | ------------------------------------- |
| `hypr/`       | Hyprland (Lua config), hypridle, hyprlock, hyprpaper          | `~/.config/hypr/`                     |
| `quickshell/` | Quickshell: the bar, wallpaper clock, popups and notifications (see its README) | `~/.config/quickshell/` |
| `git/`        | Global git config and ignore file                             | `~/.config/git/`                      |
| `ghostty/`    | Ghostty terminal (Tokyo Night theme, JetBrainsMono Nerd Font) | `~/.config/ghostty/`                  |
| `tmux/`       | tmux (Tokyo Night colors, mouse, vi-style copy mode)          | `~/.config/tmux/`                     |
| `bash/`       | Bash startup files                                            | `~/.bashrc`, `~/.bash_profile`, `~/.profile` (home) |

`.luarc.json` points the Lua language server at Hyprland's stubs for editor completion.

Bash is the exception to the convention: it has no XDG location, so `bash/bashrc`, `bash/bash_profile` and `bash/profile` link to `~/.bashrc`, `~/.bash_profile` and `~/.profile` in `$HOME`.

## Hyprland config

`hypr/hyprland.lua` only loads the modules in `hypr/modules/`.

| Module | Contains |
| ------ | -------- |
| `preferences.lua` | The mod key and the default programs, shared by other modules |
| `quickshell.lua` | The event bridge to Quickshell |
| `guard.lua` | Key binds that are blocked for some windows |
| `display.lua` | Monitor setup and cursor size |
| `autostart.lua` | Session services and startup apps |
| `appearance.lua` | Gaps, borders, window decoration and the default wallpaper |
| `animations.lua` | Curves and animations |
| `layout.lua` | Tiling layout |
| `input.lua` | Keyboard, mouse, touchpad and gestures |
| `rules.lua` | General window rules |
| `quake.lua` | The drop-down terminal: start, window rule, key bind and guards |
| `binds/session.lua` | Launchers, screen lock and exit |
| `binds/windows.lua` | Focus, swap, resize, float, maximize, close and mouse drag |
| `binds/workspaces.lua` | Workspace switching, moving windows and the scratchpad |
| `binds/media.lua` | Volume, microphone, brightness and playback keys |

## Linking

This repo only holds the config files. Linking them into `~/.config` is handled by a separate project: <link to be added>.

## Dependencies

Dependencies are designed to be handled by an Ansible-playbook that also does the linking for these configs. The configs expect these programs to be installed:

- Hyprland (with Lua config support), hypridle, hyprlock, hyprpaper, hyprlauncher, hyprpolkitagent
- Quickshell (the bar and notifications, see `quickshell/README.md` for its own requirements). It is the notification server, so no other notification daemon should be running
- Ghostty
- tmux
- Nautilus
- Firefox
- NetworkManager
- PipeWire with WirePlumber (`wpctl`), and `alsa-utils` (`amixer`) for the mute keys
- `brightnessctl`
- `playerctl` for the media keys
- BlueZ (`bluez`, `bluez-utils`) for Bluetooth
- JetBrainsMono Nerd Font

## Conventions

- Directory names match their `~/.config/<name>` target.
- No secrets in the repo. `.gitignore` excludes common secret file names, and `git/ignore` is the global ignore file installed to `~/.config/git/ignore`.

## Notes

- `bash/bashrc` sets history options, loads bash-completion, defines the `ll` alias, and builds a Tokyo Night prompt (time, user, full path, git branch and status) using truecolor escapes and git's `git-prompt.sh`.
- `bash/bash_profile` sets the XDG directories, `CLAUDE_CONFIG_DIR` and `ANSIBLE_HOME`, picks `nvim` as `EDITOR` when it is installed (otherwise `vim`), and only redirects the less and Python history files when their state directories already exist.
- Hyprland uses the Finnish layout with the `nodeadkeys` variant, so `~` and `^` type with a single AltGr combination, and the `scrolling` layout.
- Some Hyprland key binds are Lua functions that also tell Quickshell what changed, by emitting a custom event (for example `nav-refresh` after swapping columns, and the new value after a brightness key). The events and where they are handled are listed in `quickshell/README.md`.
- Hyprland starts the session programs itself: Quickshell, hyprpaper, Firefox, hypridle, the polkit agent and a quake-style Ghostty. greetd starts the session through an sh-style login shell, which reads `~/.profile` and not `~/.bash_profile`, so `bash/profile` hands over to `bash_profile` when that shell is Bash. Environment specific to the desktop session is set in `hypr/modules/`.
- Ghostty reads its config only at startup or on reload (Ctrl+Shift+, by default). If a long-running instance, such as the autostarted quake terminal, was started before the config was linked, reload it or restart it.
- tmux keeps the default Ctrl+B prefix and adds `|` and `-` after it for side-by-side and top-bottom splits in the current directory. A running server does not pick up config changes by itself: run `tmux source-file ~/.config/tmux/tmux.conf`.
- After a long gap between updates, run a full `sudo pacman -Syu` before installing anything. A stale package database gives 404 errors, and `pacman -Sy <package>` alone is a partial upgrade that can break the system.

## Planned

- Track the Claude Code config in `~/.config/claude` (settings and skills only, never credentials).
- Quickshell: Bluetooth audio, and the remaining notification features such as sound, grouping and a scrollable panel (see `quickshell/README.md`).

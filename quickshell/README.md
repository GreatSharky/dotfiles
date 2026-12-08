# Quickshell

The desktop shell for Hyprland: a top bar, a wallpaper clock, popups and notifications, written in QML with [Quickshell](https://quickshell.org).

## Running

- Hyprland starts it from `hypr/modules/autostart.lua` (`quickshell & hyprpaper & ...`).
- `~/.config/quickshell` is a symlink to this directory, and `shell.qml` is the entry point.
- `quickshell -c <name>` runs the config in `~/.config/quickshell/<name>/`. `quickshell -p <file>` runs a single file, which is handy for trying one component in isolation.
- Reloads when files are saved. Reloading sometimes does not trigger after a *new* file is added: save another file again, or restart.
- Logs are in `/run/user/<uid>/quickshell/by-pid/<pid>/log.qslog`. QML errors, `console.log` output and received Hyprland events all go there.
- `.qmlls.ini` is managed by Quickshell for the QML language server (`qmlls6`). It is machine specific, so it is gitignored.

## Layout

| Path | What it is |
| ---- | ---------- |
| `shell.qml` | Entry point: the wallpaper clock, the bar, the notification server and the toasts |
| `SystemTray.qml` | The bar. One `PanelWindow` per screen, 50 px tall but only 30 px reserved (`exclusiveZone`), so icons can grow below the strip.|
| `WallpaperClock.qml` | A large clock on the `bottom` layer, behind the windows |
| `components/` | Everything the bar is built from (below) |
| `icons/` | Custom app icons (see Conventions) |

## Components

Layout inside the bar: workspaces on the left, then the window map, the clock in the middle and the status area on the right.

| Component | What it does |
| --------- | ------------ |
| `Theme` | Singleton with the Tokyo Night colors and the font. Use `Theme.fg`, `Theme.accent` and so on instead of literals |
| `Functions` | Singleton with helpers: `levelGlyph` (pick a glyph for a 0 to 1 value from a `{ min, glyph }` list), `patternMatch`, `programOf` (the program in a window, also inside a terminal), and three width curves for the workspace pills |
| `Time`, `ClockWidget` | The clock: `Time` is a singleton text from `SystemClock`, `ClockWidget` is the `Text` that shows it (in the bar and on the wallpaper) |
| `Workspaces` | One pill per workspace, the focused one is widest |
| `NavigationBar` | The window map: icons of the tiled windows on the focused workspace, sorted by x position, click to focus |
| `AppIcon` | A clickable icon that animates its size, with an optional `badge` dot |
| `Indicator` | An icon plus an optional value, with an optional `popup`. `percent` formats a value as `" 5 %"`, `"10 %"`, `"100%"` and keeps the width fixed so the bar and popups do not move |
| `StatusArea` | The right side of the bar |
| `Volume`, `Mic`, `Brightness`, `Battery`, `Network` | The indicators. Battery uses UPower, the network one uses `Quickshell.Networking` |
| `Poller` | A `Process` run on a timer, with its output in `output` |
| `QuickPopup`, `PopupManager` | The popup window (fade and grow animation, closes on a click outside via a Hyprland focus grab) and a singleton that keeps one popup open at a time |
| `VolumePanel`, `AudioSinkIndicator` | Volume popup: mute, volume, the list of outputs (a click sets the preferred default sink) and per-app streams |
| `NetworkPanel`, `WifiConnectionIndicator` | Wi-Fi popup: lists networks while open, a click connects (asks for a password inline when needed), a right click forgets a saved network |
| `QuickButton`, `QuickSlider`, `QuickSwitch` | Controls themed from `Theme`, built on `QtQuick.Controls.Basic` |
| `SectionHeader` | A labeled divider line |
| `Notifications` | The notification server. Hands what arrives to the store and logs it |
| `NotificationStore` | Singleton with the notifications, the saved settings, the rules and the actions (`open`, `dismiss`, `markRead`, `setAppFlag`, `setMode`) |
| `Toasts`, `ToastCard` | The overlay window and one popup in it, with its own lifetime |
| `NotificationIndicator`, `NotificationPanel` | The bell with the unread count, and its popup with the global mode button and the list |
| `NotificationCard`, `PanelCard` | The shared card (icon, text, click to go to the app), and the panel version with per-app buttons |
| `CustomIcons` | Singleton that looks up the files in `icons/` |

## Conventions and gotchas

- **`components/qmldir` must list every component**, and singletons need the `singleton` prefix. A file that is not listed is "not a type" at runtime. The file exists so `qmlls` can see the singletons, which is why `Theme.fg` shows no `missing-property` warnings.
- **Custom icons:** `icons/<name>.svg` or `.png`, with the lowercase window class as the name, wins over the desktop-entry icon. A program inside a terminal is matched on the window title instead (`nvim`, `claude-code` in `terminalPrograms` in `Functions.qml`). Unknown apps fall back to a generic icon.
- **Do not name a component after a Qt type.** A file that imports `QtQuick.Controls` sees Qt's own `Popup` instead of yours, which is why the popup is called `QuickPopup`.
- **Fixed-width popup content.** A layout recomputes its own `implicitWidth` from its children, so popup content is a plain `Item` with a fixed `implicitWidth` and the layout fills it. Otherwise the popup resizes and moves when a value changes.
- **Popups need a focusable bar window** to receive keyboard input (the Wi-Fi password field). The bar is focusable only while a popup is open, because a focusable bar takes the keyboard on hover and click-to-focus (`follow_mouse = 2`) does not give it back.
- **Object models:** `Hyprland.workspaces`, `Pipewire.nodes` and similar are models. Use `.values` to get an array, and not on something that is already an array.
- **Mute state:** the mute keys switch both the PipeWire sink and the ALSA switch (see `hypr/modules/binds/media.lua`), so the two agree.

## Hyprland and Quickshell talking to each other

Hyprland sends no event for a layout swap or for a brightness change, so the Hyprland config emits a custom event after the key runs, through `hypr/modules/quickshell.lua`. Quickshell receives it as `Hyprland.onRawEvent` with `name === "custom"`.

| Event data | Sent by | Handled in |
| ---------- | ------- | ---------- |
| `nav-refresh` | `swapColumn` binds (`SUPER+SHIFT+H/L`) in `binds/windows.lua` | `NavigationBar.qml`, which re-reads the windows |
| `brightness:<brightnessctl -m line>` | the brightness keys (`changeBrightness`) in `binds/media.lua` | `Brightness.qml`, which reads the new value from the event |

The event names are plain strings in both places, so change them together.

## Dependencies

- Quickshell, Hyprland, PipeWire with WirePlumber
- NetworkManager, and `hyprpolkitagent` (connecting to a new network can need a polkit prompt)
- `brightnessctl`
- BlueZ, for Bluetooth (`bluez`, `bluez-utils`)
- JetBrainsMono Nerd Font (glyphs and the UI font)

## Notifications

Quickshell is the notification server (`Quickshell.Services.Notifications`) and owns `org.freedesktop.Notifications` on the session bus, so dunst is shut down (below). Losing notifications while Quickshell is not running is accepted, so there is no fallback daemon. Everything below except sound is built; open items are under Roadmap.

To test: `notify-send -a <app> "Title" "Body"`. What arrives is logged in full, see `quickshell log -f`.

### Goals

1. Notifications do not distract. Quiet is the default.
2. Control per app: which styles an app may use.
3. From a notification, go to the app, even when its window is on another workspace.

### Styles

A notification can be presented in four ways, each decided separately:

| Style | What it is |
| ----- | ---------- |
| Sound | Not built yet. A short sound file played with `pw-play` (no Qt Multimedia is installed). Rate limited |
| Toast | A small text popup on a screen edge. Overlay window, no keyboard focus, click-through outside the card, short timeout (paused on hover), at most three at once |
| Panel | A dropdown from the bell with the stored notifications, newest first. Each card has dismiss and the per-app buttons, and the top has the global mode button |
| Indicator | A bell with an unread count in the status area, and a dot on the app's icon in the navigation bar |

### Rules

- Every notification is stored. Each style, the panel included, is decided one by one.
- A style fires only when **the app allows it and no global mode blocks it**.
- The app is identified by the `desktopEntry` hint, falling back to `appName`. A program that notifies through the terminal is recognized by the title instead (`Claude Code` becomes `claude-code`, see `terminalPrograms` in `NotificationStore.qml`).
- **A new app is quiet:** sound off, toast, panel and indicator on (`quietDefaults`). It is added to the settings when it first notifies, and its styles are changed from the buttons on its cards. The panel button is disabled, because turning it off would hide the cards it sits on.
- **Global modes** are three switches: no sound, no popups (the toast) and no indicators. One button cycles through four combinations: everything, no sounds, also no popups, and also no indicators. The bell shows the current one. They apply to every notification, and the panel stays available on demand.
- **No urgency passes the filters.** Critical notifications obey the modes and the app settings like all others.
- **Modes persist** until you change them, and survive a restart. No expiry.
- **The toast is configurable** in the settings file: which corner, and which monitor (the focused one or a named output).

### Going to the app

A click on a toast or a panel card marks the notification as read, closes the panel, focuses the app's window (`hl.dsp.focus` through `Hyprland.dispatch`) and runs the notification's `default` action, which lets the app show the right place. The window is matched with `Functions.programOf`. With several matching windows the first one wins. Invoking the action usually closes the notification.

The navigation bar shows a dot on the icon of a window with unread notifications, and focusing that window marks them as read. Windows of the same program share the dot.

### Storage

Settings live in `Quickshell.statePath("notifications.json")`, not in the repo, so they are kept per machine. Rough shape:

```json
{
  "modes": { "noSound": false, "noPopups": false, "noIndicators": false },
  "toast": { "position": "top-right", "monitor": "focused" },
  "apps": { "org.telegram.desktop": { "sound": false, "toast": true, "panel": true, "indicator": true } }
}
```

### Shutting dunst down

dunst runs as the systemd user unit `dunst.service`, started on demand by D-Bus when the first notification arrives.

```
systemctl --user stop dunst.service      # stop it now
systemctl --user mask dunst.service      # stop D-Bus from starting it again
```
Undo with `systemctl --user unmask dunst.service`. Removing the package (`sudo pacman -Rns dunst`) has the same effect for good. With dunst masked and Quickshell not running, programs that send a notification get an error and nothing is shown.

## Roadmap

Notifications, possible next steps:

- [ ] **Scrollable panel with a maximum height.** A long list makes the popup taller than the screen.
- [ ] **A view for notifications that are not shown in the panel** (apps with the panel style off). They are listed nowhere now, so the style cannot be turned back on from the shell. Enable the panel button on the cards after this.
- [ ] **Group notifications per app** in the panel. Possibly also collapse identical ones into one entry with a count, such as the generic messages Telegram sends in a burst after the screen has been locked.
- [ ] Sound.
- [ ] Clear all button (`clearAll` already exists).
- [ ] Launch the app on click when it has no window, and pick the most recently focused of several windows.

## Resources

- Quickshell guide and types reference (v0.3.2): https://quickshell.org/docs/v0.3.2/
- The Qt Quick documentation for the QML side (properties, bindings, layouts, `Repeater`, signals).

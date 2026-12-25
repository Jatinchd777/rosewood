
<!-- # rosewood -->
<!---->
<!-- **A warm, pill-shaped desktop shell for Hyprland, built with [Quickshell](https://quickshell.org).** -->
<!---->
<!-- <br> -->
<!---->
<!-- <a href="LICENSE"><img alt="license" src="https://img.shields.io/github/license/Jatinchd777/rosewood?color=1C1917&style=for-the-badge&labelColor=FAFAFA"></a> -->
<!-- <a href="https://quickshell.org"><img alt="quickshell" src="https://img.shields.io/badge/built%20with-Quickshell-1C1917?style=for-the-badge&labelColor=FAFAFA"></a> -->
<!-- <img alt="platform" src="https://img.shields.io/badge/platform-Linux%20%2F%20Hyprland-1C1917?style=for-the-badge&labelColor=FAFAFA"> -->
<!---->
<!-- <br> -->
<!---->
<!-- <a href="#what-is-rosewood">What is it?</a> -->
<!-- &middot; -->
<!-- <a href="#features">Features</a> -->
<!-- &middot; -->
<!-- <a href="#quick-start">Quick start</a> -->
<!-- &middot; -->
<!-- <a href="#configuration">Configuration</a> -->
<!-- &middot; -->
<!-- <a href="#usage">Usage</a> -->
<!-- &middot; -->
<!-- <a href="#keybinds">Keybinds</a> -->
<!-- &middot; -->
<!-- <a href="#theming">Theming</a> -->
<!-- &middot; -->
<!-- <a href="#troubleshooting">Troubleshooting</a> -->
<!---->
<!-- </div> -->
<!---->
<!-- --- -->
<!---->
<!-- ## What is rosewood? -->
<!---->
<!-- Rosewood is a personal desktop shell for **Hyprland**. Instead of a traditional bar, it gives you one floating **pill** at the top of the screen. -->
<!---->
<!-- The pill idles as a clock. Change the volume, brightness or workspace and it briefly morphs into the matching indicator. A notification turns it into a toast. Hover it and it grows into a **dashboard** with the clock, weather, system stats, media controls, quick settings and notification history. -->
<!---->
<!-- The repo also includes: -->
<!---->
<!-- - an **app launcher** with calculator and shell modes; -->
<!-- - a **clipboard history** for text and images; -->
<!-- - a **wallpaper picker** with shader transitions; -->
<!-- - a **PAM lock screen**; -->
<!-- - a separate **settings app** that applies changes live. -->
<!---->
<!-- Colours come from your wallpaper through **wallust**, so the bar, dashboard, launcher, settings window and lock screen all change clothes together. -->
<!---->
<!-- > **New here?** Follow [Quick start](#quick-start). Hyprland, Quickshell and a Nerd Font are enough to get a working pill — every other tool enables one feature, and missing optional tools do not stop the shell from starting. -->
<!---->
<!-- ## Features -->
<!---->
<!-- ### The pill -->
<!---->
<!-- - **One surface, many states** — clock, volume, brightness, workspace, notification toast, power menu, wallpaper picker, clipboard and app launcher. Width, height, radius and colour animate between them. -->
<!-- - **Configurable power menu** — show or hide power off, reboot, suspend, hibernate, lock and logout actions. Optionally require a second selection within 2.5 seconds to confirm. -->
<!-- - **Hover dashboard** — park the cursor on the pill to expand it (an optional `bar.hoverDelayMs` delay helps avoid accidental opens). Modal views (launcher, clipboard, wallpaper, power menu) keep priority over hover. Pill transitions can be slowed, sped up or disabled through `bar.animationSpeed` and `bar.reduceMotion`. -->
<!-- - **Transient indicators** — volume, brightness and workspace changes return to the clock after `bar.statusDuration` (default 1000 ms). Notification toasts use `notifications.toastTimeout`; hovering a toast pauses its timer. -->
<!---->
<!-- ### Hover dashboard -->
<!---->
<!-- - **Clock tab** — large clock and date, weather from wttr.in, CPU and RAM usage, ping to `1.1.1.1`, battery (UPower), Wi-Fi network, user/host names and clickable workspace dots. Double-click or right-click the clock for a month calendar with month navigation. Each widget can be hidden, and the ping target/interval, CPU/RAM refresh rates, weather refresh and date format are configurable. -->
<!-- - **Media tab** — MPRIS players with blurred artwork, a marquee title, seekable progress bar, play/pause/next/previous, shuffle and loop toggles, scroll-on-artwork volume and switching between multiple players. The scroll volume step and long-title marquee can be changed in settings. -->
<!-- - **Controls tab** — quick toggles for **Bluetooth**, **Network**, **Night Light** (hyprsunset), **Awake** (systemd-inhibit), **Aeroplane** (rfkill), **Power Profile** (powerprofilesctl), **Microphone** (pamixer), **Screenshot** and **Screen Record** (gpu-screen-recorder), plus volume and brightness sliders. Individual toggles can be hidden, and the Night Light temperature, screenshot script, recording folder/frame rate/audio and volume feedback script are configurable. -->
<!-- - **Notifications tab** — expandable history cards, urgency colours, per-item dismissal and **Clear All**. Optional **Remember history** persists summaries, bodies, app names and urgency to `~/.cache/rosewood_notifications.json` across restarts. -->
<!---->
<!-- ### App launcher -->
<!---->
<!-- - Searches the **visible XDG desktop entries** through Quickshell's `DesktopEntries` index. Hidden and `NoDisplay` entries are excluded, and entries without an `Exec` command are skipped. -->
<!-- - Type `=2+2` for **calculator** mode. Type `:htop` for **shell** mode — Enter runs the command in `zsh` by default. The calculator/shell prefixes, shell command, excluded app list and favorite apps (pinned to the top in order) are configurable. -->
<!-- - Arrow keys move through the grid, Enter launches the selected app, and the grid columns, icon size, search result limit and window width/height are configurable. -->
<!---->
<!-- ### Clipboard -->
<!---->
<!-- - Watches `wl-paste` for **text and images**, keeps the last 20 entries by default and puts the newest at the top. History size and image capture are configurable. -->
<!-- - Click an entry to copy it back to the system clipboard. Click the **✕** to remove one item, or **Clear History** to clear the list and the system clipboard. -->
<!-- - Keyboard navigation: arrows or `j` / `k`; Enter copies the selection. -->
<!-- - Optional **Remember text history** persists text entries to `~/.cache/rosewood_clipboard.json` across restarts; images are never persisted. -->
<!---->
<!-- ### Wallpaper picker and transitions -->
<!---->
<!-- - A searchable grid of every file in your wallpaper directory (`~/Pictures/wallpapers` by default). -->
<!-- - Applies wallpapers through [awww](https://codeberg.org/LGFae/awww), then asks wallust for a fresh palette in the background. Palette generation can be disabled to keep the current colours; grid columns are configurable. -->
<!-- - Two shell-drawn transitions rendered by a shader (`shaders/wallfx.frag`): **contagion**, where pixel colonies eat through the old image, and **outline**, where a line draws a character before the rest of the wallpaper spreads out. `auto` picks outline when a map is ready and falls back to contagion otherwise. -->
<!-- - Classic awww transitions (`fade`, `wipe`, `grow`, `wave`) remain available as a fallback. -->
<!---->
<!-- ### Lock screen -->
<!---->
<!-- - A real Wayland session lock (`WlSessionLock`) with a **PAM** password prompt. -->
<!-- - Captures the selected monitor with `grim`, then fades a blurred, dimmed copy over it. It can use the saved wallpaper instead, and blur/dim levels are configurable. -->
<!-- - Animated idle → password flow: *“PRESS ANY KEY TO UNLOCK”*, progress dots while PAM checks, and a red *“Incorrect password”* on failure. The clock/date format, hint text, password placeholder, username/date visibility and prompt hide timeout are configurable. -->
<!-- - A separate preview window lets you test it without locking yourself out. -->
<!---->
<!-- ### Settings app -->
<!---->
<!-- - A separate Quickshell config with its own window, sidebar and the same wallpaper-tinted palette. -->
<!-- - Ten pages: **Dashboard**, **Bar**, **Launcher**, **Wallpaper**, **Notifications**, **Lock Screen**, **Controls**, **Clipboard**, **Power Menu** and **Theme**. -->
<!-- - Writes `~/.config/quickshell/settings.json`, which the running shell watches and applies **live** — no restart needed. -->
<!-- - Includes **Reset defaults**, an **Open wallpaper folder** button, a monitor picker for the bar and lock screen, and a small saved/saving indicator. -->
<!-- - `settings/launch.sh` floats, sizes, centers and focuses the window on Hyprland, and reopens the existing window instead of starting a duplicate. -->
<!---->
<!-- ### Theming -->
<!---->
<!-- - Wallust generates a Material You palette; the shell reads it and recolours every widget through the hot-reload engine. -->
<!-- - An optional accent override (`theme.accent`) replaces the wallpaper primary colour while keeping the rest of the palette; `theme.fontFamily` changes body text while icons keep their Nerd Font. -->
<!-- - The current wallpaper path is remembered in `~/.cache/wallpaper_state.txt`, so the lock screen and theme engine can use the same image after a restart. -->
<!-- - Every view reads semantic tokens such as `primary`, `surface_container` and `error`, so the bar, dashboard, launcher, settings app and lock screen stay in sync. -->
<!---->
<!-- ## Quick start -->
<!---->
<!-- > [!IMPORTANT] -->
<!-- > - This is a **Hyprland / Wayland** setup. It will not run on X11 or on a non-Hyprland compositor. -->
<!-- > - The repo must live at `~/.config/quickshell` — the scripts, settings store and lock screen all use that path. -->
<!-- > - If you already have a Quickshell config there, back it up first. -->
<!---->
<!-- ### 1. Install the packages -->
<!---->
<!-- On Arch Linux, this covers the shell and the common optional features: -->
<!---->
<!-- ```sh -->
<!-- sudo pacman -S --needed \ -->
<!--   hyprland quickshell pipewire wireplumber \ -->
<!--   awww brightnessctl pamixer wl-clipboard grim jq \ -->
<!--   gpu-screen-recorder hyprsunset power-profiles-daemon upower \ -->
<!--   bluez bluez-utils networkmanager ttf-jetbrains-mono-nerd \ -->
<!--   python-numpy python-pillow curl iputils zsh xdg-utils -->
<!-- ``` -->
<!---->
<!-- Package names differ on other distributions. Install the equivalents; you can also skip the tools for features you do not want. -->
<!---->
<!-- Optional extras: -->
<!---->
<!-- ```sh -->
<!-- # Automatic wallpaper colours -->
<!-- # Install wallust from the AUR, cargo, or your distro. See Theming below. -->
<!---->
<!-- # Rebuild the wallpaper shader after editing it -->
<!-- sudo pacman -S --needed qt6-shadertools -->
<!---->
<!-- # Outline wallpaper transitions (downloads ~1 GB of models on first use) -->
<!-- sudo pacman -S --needed uv -->
<!-- ``` -->
<!---->
<!-- ### 2. Clone rosewood -->
<!---->
<!-- ```sh -->
<!-- mkdir -p ~/.config -->
<!---->
<!-- # Only if a quickshell config already exists: -->
<!-- if [ -e ~/.config/quickshell ]; then -->
<!--   mv ~/.config/quickshell ~/.config/quickshell.backup -->
<!-- fi -->
<!---->
<!-- git clone https://github.com/Jatinchd777/rosewood.git ~/.config/quickshell -->
<!-- ``` -->
<!---->
<!-- ### 3. Create a wallpaper folder and start the shell -->
<!---->
<!-- ```sh -->
<!-- mkdir -p ~/Pictures/wallpapers -->
<!-- qs -p ~/.config/quickshell -->
<!-- ``` -->
<!---->
<!-- The pill should appear at the top of your screen. Running `qs` in a terminal is also the easiest way to see errors from a first start. -->
<!---->
<!-- ### 4. Open the settings app -->
<!---->
<!-- In another terminal: -->
<!---->
<!-- ```sh -->
<!-- ~/.config/quickshell/settings/launch.sh -->
<!-- ``` -->
<!---->
<!-- Set these before you go too far: -->
<!---->
<!-- | What | Where to change it | -->
<!-- | --- | --- | -->
<!-- | Weather city | **Dashboard** page → Location | -->
<!-- | Wallpaper folder | **Wallpaper** page → Wallpaper directory | -->
<!-- | Lock-screen monitor | **Lock Screen** page → Monitor (`hyprctl monitors` shows your output names) | -->
<!-- | Bar position and opacity | **Bar** page | -->
<!-- | Which dashboard tab opens first | **Dashboard** page → Default tab | -->
<!---->
<!-- Every change saves immediately and the running shell picks it up live. -->
<!---->
<!-- ### 5. Autostart and keybinds -->
<!---->
<!-- Add this to `~/.config/hypr/hyprland.lua` (or a module you `require`): -->
<!---->
<!-- ```lua -->
<!-- -- Start rosewood with Hyprland -->
<!-- hl.on("hyprland.start", function() -->
<!--     hl.exec_cmd("qs -p ~/.config/quickshell") -->
<!-- end) -->
<!---->
<!-- -- Open the views that have no on-screen button -->
<!-- hl.bind("SUPER + R",         hl.dsp.exec_cmd("qs ipc call pill setState appLauncher")) -->
<!-- hl.bind("SUPER + V",         hl.dsp.exec_cmd("qs ipc call pill setState clipboard")) -->
<!-- hl.bind("SUPER + W",         hl.dsp.exec_cmd("qs ipc call pill setState wallpaper")) -->
<!-- hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("qs ipc call pill setState powermenu")) -->
<!-- hl.bind("SUPER + comma",     hl.dsp.exec_cmd("~/.config/quickshell/settings/launch.sh")) -->
<!-- hl.bind("SUPER + L",         hl.dsp.exec_cmd("~/.config/quickshell/lockscreen/lock.sh")) -->
<!-- ``` -->
<!---->
<!-- The example uses <kbd>SUPER</kbd>; change it to your modifier. Since Hyprland 0.55, `hyprland.lua` is the current format, and a Lua config takes precedence over `hyprland.conf`. On 0.54 or older, use the legacy `exec-once` and `bind` syntax from the [0.54 wiki](https://wiki.hypr.land/0.54.0/). -->
<!---->
<!-- More state names and useful IPC calls are in [Usage](#usage). -->
<!---->
<!-- ### 6. Optional first-run checks -->
<!---->
<!-- - **Lock screen:** run `~/.config/quickshell/lockscreen/lock.sh`. To test without locking the session, use `qs -p ~/.config/quickshell/lockscreen/lockscreen_preview.qml`; <kbd>Esc</kbd> closes the preview. -->
<!-- - **Automatic colours:** set up wallust as described in [Theming](#theming). Without it, rosewood still starts with the palette bundled in the repo. -->
<!-- - **Outline transitions:** run `~/.config/quickshell/scripts/wallfx instalar` (needs `uv`), or leave the effect on `auto` to use contagion. -->
<!-- - **Restart the shell:** `~/.config/quickshell/scripts/reload.sh`. -->
<!---->
<!-- ## Dependencies -->
<!---->
<!-- The shell itself needs very little. Everything below the core list is optional and only affects the feature named next to it. -->
<!---->
<!-- ### Core -->
<!---->
<!-- | Dependency | Used for | -->
<!-- | --- | --- | -->
<!-- | [Quickshell](https://quickshell.org) (`qs`) | The shell runtime | -->
<!-- | [Hyprland](https://hyprland.org) (`hyprctl`) | Workspaces, settings-window placement, night light | -->
<!-- | PipeWire + WirePlumber | Volume, media playback | -->
<!-- | [JetBrainsMono Nerd Font](https://www.nerdfonts.com) | Every icon and glyph in the UI | -->
<!---->
<!-- ### Feature extras -->
<!---->
<!-- | Dependency | Used for | -->
<!-- | --- | --- | -->
<!-- | [awww](https://codeberg.org/LGFae/awww) | Wallpaper daemon and classic fallback transitions | -->
<!-- | [wallust](https://codeberg.org/explosion-mental/wallust) | Material You palette generated from the wallpaper | -->
<!-- | Python 3 + NumPy + Pillow | Contagion maps for the shader transition | -->
<!-- | `jq` | Reads lock-screen options from `settings.json` | -->
<!-- | `curl` + `iputils` (`ping`) | Weather and latency widgets | -->
<!-- | `upower` | Battery widget | -->
<!-- | NetworkManager | Wi-Fi controls | -->
<!-- | BlueZ | Bluetooth controls | -->
<!-- | `brightnessctl` | Brightness slider | -->
<!-- | `pamixer` | Microphone mute toggle | -->
<!-- | `wl-clipboard` (`wl-paste` / `wl-copy`) | Clipboard history | -->
<!-- | `grim` | Lock-screen background capture | -->
<!-- | `gpu-screen-recorder` | Screen recording toggle | -->
<!-- | `hyprsunset` | Night Light toggle | -->
<!-- | `power-profiles-daemon` (`powerprofilesctl`) | Power Profile toggle | -->
<!-- | `systemd-inhibit` | Awake toggle | -->
<!-- | `rfkill` (part of `util-linux`) | Aeroplane mode toggle | -->
<!-- | `zsh` | `:` shell mode in the launcher | -->
<!-- | `xdg-utils` | “Open wallpaper folder” button | -->
<!-- | [uv](https://docs.astral.sh/uv/) | Optional outline cut-out environment | -->
<!---->
<!-- Optional personal scripts, if you already have them in your Hyprland config: -->
<!---->
<!-- - `~/.config/hypr/scripts/ScreenShot.sh` — used by the Screenshot toggle (`--area` on left-click, `--now` on right-click). -->
<!-- - `~/.config/hypr/scripts/Sounds.sh --volume` — volume feedback sound. -->
<!---->
<!-- ### Optional: outline transitions -->
<!---->
<!-- The **outline** effect cuts a character out of the new wallpaper with rembg/BiRefNet. It needs its own environment (about 1 GB) and `uv`: -->
<!---->
<!-- ```sh -->
<!-- ~/.config/quickshell/scripts/wallfx instalar -->
<!-- ``` -->
<!---->
<!-- Without it, `auto` and `outline` fall back to **contagion**, and everything else works normally. A cut-out is made on demand for a newly selected wallpaper (usually a few seconds, then cached in `~/.cache/wallfx`). The model is chosen from available RAM: `birefnet-general-lite` is sharpest but peaks near 3 GB, while `silueta` and `u2netp` are used on smaller machines. Set `WALLFX_MODEL` to force one: -->
<!---->
<!-- ```sh -->
<!-- WALLFX_MODEL=birefnet-general-lite ~/.config/quickshell/scripts/wallfx perfil ~/Pictures/wallpapers/foo.png -->
<!-- ``` -->
<!---->
<!-- To prepare outline maps for a whole folder ahead of time: -->
<!---->
<!-- ```sh -->
<!-- ~/.config/quickshell/scripts/wallfx warm ~/Pictures/wallpapers -->
<!-- ``` -->
<!---->
<!-- ## Configuration -->
<!---->
<!-- ### Settings app -->
<!---->
<!-- The settings app is usually the easiest way to change things: -->
<!---->
<!-- ```sh -->
<!-- ~/.config/quickshell/settings/launch.sh -->
<!-- ``` -->
<!---->
<!-- It writes `~/.config/quickshell/settings.json` and the shell applies changes immediately. Pages are numbered `0`–`9` for IPC: -->
<!---->
<!-- | Page | Index | -->
<!-- | --- | --- | -->
<!-- | Dashboard | `0` | -->
<!-- | Bar | `1` | -->
<!-- | Launcher | `2` | -->
<!-- | Wallpaper | `3` | -->
<!-- | Notifications | `4` | -->
<!-- | Lock Screen | `5` | -->
<!-- | Controls | `6` | -->
<!-- | Clipboard | `7` | -->
<!-- | Power Menu | `8` | -->
<!-- | Theme | `9` | -->
<!---->
<!-- You can also drive it from a keybind: -->
<!---->
<!-- ```sh -->
<!-- qs ipc -p ~/.config/quickshell/settings/settings.qml call settings toggle -->
<!-- qs ipc -p ~/.config/quickshell/settings/settings.qml call settings page 3 -->
<!-- ``` -->
<!---->
<!-- ### `settings.json` -->
<!---->
<!-- `settings.json` is the single source of truth. The values below are the built-in defaults; missing keys fall back to these, and out-of-range numbers are clamped. -->
<!---->
<!-- | Section | Keys (built-in default) | -->
<!-- | --- | --- | -->
<!-- | `dashboard` | `clockFormat` (`12h`), `showSeconds` (`true`), `showDate` (`true`), `dateFormat` (`long`), `customDateFormat` (`yyyy-MM-dd`), `weatherLocation` (`Chandigarh`), `weatherUnit` (`metric`), `showWeather` (`true`), `weatherRefreshMinutes` (`30`, range 5–120), `defaultDashboardTab` (`0`, range 0–3), `showCpu` / `showRam` / `showPing` / `showBattery` / `showWifi` / `showUser` / `showHost` (`true`), `pingTarget` (`1.1.1.1`), `pingIntervalSeconds` (`5`, range 1–60), `cpuIntervalSeconds` (`1`, range 1–10), `ramIntervalSeconds` (`3`, range 1–30), `mediaMarquee` (`true`), `mediaVolumeStep` (`0.05`, range 0.01–0.2) | -->
<!-- | `bar` | `marginTop` (`5` px, range 0–40), `exclusiveZone` (`26` px, range 0–80), `backgroundOpacity` (`0.65`, range 0.2–1), `statusDuration` (`1000` ms, range 500–5000), `workspaceCount` (`10`, range 1–10), `screen` (`""` = auto), `offsetX` (`0`, range -500–500), `showSeconds` (`false`), `hoverEnabled` (`true`), `hoverDelayMs` (`0`, range 0–1000), `reduceMotion` (`false`), `animationSpeed` (`1.0`, range 0.25–2.0) | -->
<!-- | `launcher` | `columns` (`2`, range 1–4), `maxResults` (`50`, range 5–100), `iconSize` (`32` px, range 20–48), `shell` (`zsh`), `calcPrefix` (`=`), `cmdPrefix` (`:`), `excludeApps` (`""`), `favorites` (`""`), `width` (`650`, range 400–1000), `height` (`500`, range 300–800) | -->
<!-- | `wallpaper` | `directory` (`~/Pictures/wallpapers`), `transitionDuration` (`0.75` s, range 0–2), `transitionType` (`random`), `effect` (`auto`), `resizeMode` (`crop`), `generatePalette` (`true`), `columns` (`3`, range 2–5) | -->
<!-- | `notifications` | `toastTimeout` (`3000` ms, range 1000–30000), `keepExpired` (`true`), `doNotDisturb` (`false`), `historyLimit` (`50`, range 10–200), `width` (`400`, range 300–600), `defaultExpanded` (`true`), `persistHistory` (`false`) | -->
<!-- | `lock` | `monitor` (`eDP-1`), `useScreenshot` (`true`), `blur` (`32`, range 0–64), `dim` (`0.45`, range 0–0.85), `clockFormat` (`24h`), `dateFormat` (`long`), `showDate` (`true`), `showUser` (`true`), `showHint` (`true`), `hintText` (`PRESS ANY KEY TO UNLOCK`), `passwordPlaceholder` (`Password...`), `hideTimeout` (`4000` ms, range 1000–10000) | -->
<!-- | `controls` | `showBluetooth` / `showNetwork` / `showNightLight` / `showAwake` / `showAeroplane` / `showPowerProfile` / `showMicrophone` / `showScreenshot` / `showScreenRecord` (`true`), `nightLightTemperature` (`4500` K, range 2000–6500), `recordDirectory` (`~/Videos`), `screenshotScript` (`~/.config/hypr/scripts/ScreenShot.sh`), `recordFps` (`60`, range 15–120), `recordAudio` (`true`), `volumeSound` (`true`), `volumeSoundScript` (`~/.config/hypr/scripts/Sounds.sh`) | -->
<!-- | `clipboard` | `historyLimit` (`20`, range 5–100), `watchImages` (`true`), `persist` (`false`) | -->
<!-- | `power` | `showPower` (`true`), `showReboot` (`true`), `showSuspend` (`true`), `showHibernate` (`false`), `showLock` (`true`), `showLogout` (`false`), `confirm` (`false`) | -->
<!-- | `theme` | `accent` (`""` = follow wallust; hex `#rrggbb` to override), `fontFamily` (`JetBrains Mono`) | -->
<!---->
<!-- Notes: -->
<!---->
<!-- - `defaultDashboardTab`: `0` clock, `1` media, `2` controls, `3` notifications. -->
<!-- - `dashboard.dateFormat`: `long`, `short`, `iso` or `custom` (using `customDateFormat`). -->
<!-- - `launcher.calcPrefix` / `launcher.cmdPrefix`: set either to `""` to disable that mode; `launcher.shell` is the program used by shell mode. -->
<!-- - `launcher.favorites`: comma-separated app names pinned to the top of the launcher in the order listed (matching is case-insensitive). -->
<!-- - `bar.hoverDelayMs`: wait before opening the hover dashboard; `0` opens immediately. `bar.animationSpeed` scales the pill transition durations (`1.0` = default, `0.25` = four times slower, `2.0` = twice as fast). -->
<!-- - `wallpaper.effect`: `auto`, `contagion`, `outline` or `classic`. -->
<!-- - `wallpaper.transitionType`: `random`, `fade`, `wipe`, `grow` or `wave` — used by classic awww transitions and as the fallback. -->
<!-- - `wallpaper.resizeMode`: `crop`, `fit`, `stretch` or `no`. The shader transition only supports `crop`; other modes use the classic path. -->
<!-- - `wallpaper.generatePalette`: when `false`, applying a wallpaper does not run wallust and the current palette stays. -->
<!-- - `lock.monitor` is the output name from `hyprctl monitors`. `lock.dateFormat` accepts `long`, `short` or `iso`. -->
<!-- - `clipboard.persist`: when `true`, text entries are saved to `~/.cache/rosewood_clipboard.json`; images stay in memory. -->
<!-- - `notifications.persistHistory`: when `true`, notification summary/body/app/urgency entries are saved to `~/.cache/rosewood_notifications.json` and restored on startup. Live notification actions and images are not persisted. -->
<!-- - `theme.accent`: hex colour such as `#d97757`, or `""` to follow wallust. `theme.fontFamily` affects body text; icons keep their Nerd Font. -->
<!-- - `power.confirm`: require a second click or Enter on a power action before running it. -->
<!-- - If you delete the file, the shell uses its built-in defaults, and the settings app creates a fresh file the next time you open it. -->
<!---->
<!-- ## Usage -->
<!---->
<!-- The launcher, clipboard, wallpaper picker and power menu have no permanent button on the bar — open them with an IPC call or a Hyprland bind. -->
<!---->
<!-- | I want to… | Do this | -->
<!-- | --- | --- | -->
<!-- | Open the dashboard | Hover the pill | -->
<!-- | Close a modal view / return to the clock | <kbd>Esc</kbd> | -->
<!-- | Open the app launcher | `qs ipc call pill setState appLauncher` | -->
<!-- | Open the clipboard | `qs ipc call pill setState clipboard` | -->
<!-- | Open the wallpaper picker | `qs ipc call pill setState wallpaper` | -->
<!-- | Open the power menu | `qs ipc call pill setState powermenu` | -->
<!-- | Open notification history | `qs ipc call pill setState notifications` | -->
<!-- | Open settings | `~/.config/quickshell/settings/launch.sh` | -->
<!-- | Lock the session | `~/.config/quickshell/lockscreen/lock.sh` | -->
<!-- | Switch dashboard tabs | Click the icons at the top: clock · media · controls · notifications | -->
<!-- | Show the calendar | Double-click or right-click the clock in the clock tab | -->
<!-- | Change calendar month | Click the arrows next to the month name | -->
<!-- | Open Wi-Fi / Bluetooth menus | Right-click the matching toggle (Bluetooth also opens on double-click) | -->
<!-- | Take a screenshot | Click **Screenshot** (left-click = area, right-click = full screen) | -->
<!-- | Seek in a track | Click the media progress bar | -->
<!-- | Change player volume | Scroll on the album artwork | -->
<!-- | Switch players | Click the small arrows beside the artwork | -->
<!-- | Copy a clipboard entry | Click it, or select it and press <kbd>Enter</kbd> | -->
<!-- | Delete one clipboard entry | Click the **✕** on the card | -->
<!-- | Dismiss a notification toast | Click it | -->
<!-- | Expand a notification in history | Click the card | -->
<!---->
<!-- ### IPC reference -->
<!---->
<!-- ```sh -->
<!-- # Main shell: any state name from the table above -->
<!-- qs ipc call pill setState appLauncher -->
<!-- qs ipc call pill setState clock -->
<!---->
<!-- # Re-read the palette after regenerating it outside the picker -->
<!-- qs ipc call theme reload -->
<!---->
<!-- # Wallpaper transition status -->
<!-- qs ipc call wallfx state -->
<!-- qs ipc call wallfx stats -->
<!-- qs ipc call wallfx stop -->
<!---->
<!-- # Settings app (separate Quickshell config) -->
<!-- qs ipc -p ~/.config/quickshell/settings/settings.qml call settings open -->
<!-- qs ipc -p ~/.config/quickshell/settings/settings.qml call settings hide -->
<!-- qs ipc -p ~/.config/quickshell/settings/settings.qml call settings toggle -->
<!-- qs ipc -p ~/.config/quickshell/settings/settings.qml call settings page 3 -->
<!-- qs ipc -p ~/.config/quickshell/settings/settings.qml call settings reset -->
<!-- ``` -->
<!---->
<!-- `settings reset` restores every option to its default, so use it deliberately. -->
<!---->
<!-- ### Example Hyprland binds -->
<!---->
<!-- In `hyprland.lua` (Hyprland 0.55+): -->
<!---->
<!-- ```lua -->
<!-- hl.bind("SUPER + R",         hl.dsp.exec_cmd("qs ipc call pill setState appLauncher")) -->
<!-- hl.bind("SUPER + V",         hl.dsp.exec_cmd("qs ipc call pill setState clipboard")) -->
<!-- hl.bind("SUPER + W",         hl.dsp.exec_cmd("qs ipc call pill setState wallpaper")) -->
<!-- hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("qs ipc call pill setState powermenu")) -->
<!-- hl.bind("SUPER + comma",     hl.dsp.exec_cmd("~/.config/quickshell/settings/launch.sh")) -->
<!-- hl.bind("SUPER + L",         hl.dsp.exec_cmd("~/.config/quickshell/lockscreen/lock.sh")) -->
<!-- ``` -->
<!---->
<!-- More dispatchers and bind flags are in the [Hyprland binds documentation](https://wiki.hypr.land/configuring/core/binds/). -->
<!---->
<!-- `settings/launch.sh` asks Hyprland to float and center the window at 1020×720. If you launch `settings/settings.qml` directly with `qs -p` instead, add a fallback window rule: -->
<!---->
<!-- ```lua -->
<!-- hl.window_rule({ -->
<!--     match  = { title = "^Rosewood Settings$" }, -->
<!--     float  = true, -->
<!--     size   = { 1020, 720 }, -->
<!--     center = true, -->
<!-- }) -->
<!-- ``` -->
<!---->
<!-- ## Keybinds -->
<!---->
<!-- These keys work inside rosewood once the matching view is open. They are not Hyprland binds. -->
<!---->
<!-- | Context | Keys | Action | -->
<!-- | --- | --- | --- | -->
<!-- | Launcher | <kbd>↑</kbd> <kbd>↓</kbd> <kbd>←</kbd> <kbd>→</kbd> or `hjkl` | Move through the grid | -->
<!-- | Launcher | <kbd>Enter</kbd> | Launch the selected app | -->
<!-- | Launcher | `=2+2` | Calculator mode | -->
<!-- | Launcher | `:command` | Shell mode — <kbd>Enter</kbd> runs it in the configured shell (default `zsh`) | -->
<!-- | Launcher | <kbd>/</kbd> | Focus the search box if it lost focus | -->
<!-- | Launcher | <kbd>Esc</kbd> | Clear the search, then close the launcher | -->
<!-- | Wallpaper | <kbd>←</kbd> <kbd>↓</kbd> <kbd>↑</kbd> <kbd>→</kbd> or `hjkl` | Move through the grid | -->
<!-- | Wallpaper | <kbd>Enter</kbd> | Apply the selected wallpaper (when the search box is not focused) | -->
<!-- | Wallpaper | <kbd>/</kbd> | Focus the wallpaper search box | -->
<!-- | Wallpaper | <kbd>Esc</kbd> | Close the picker | -->
<!-- | Clipboard | <kbd>↑</kbd> <kbd>↓</kbd> or `j` / `k` | Navigate history | -->
<!-- | Clipboard | <kbd>Enter</kbd> | Copy the selection | -->
<!-- | Clipboard | <kbd>Esc</kbd> | Close the clipboard | -->
<!-- | Power menu | <kbd>←</kbd> <kbd>→</kbd> or `h` / `l` | Choose among the enabled actions (power · reboot · suspend · hibernate · lock · logout) | -->
<!-- | Power menu | <kbd>Enter</kbd> or <kbd>Space</kbd> | Run the selected action (or arm confirmation when enabled) | -->
<!-- | Power menu | <kbd>Esc</kbd> | Close the power menu | -->
<!-- | Settings app | <kbd>Ctrl</kbd>+<kbd>Q</kbd> | Close the settings window | -->
<!-- | Lock screen | Any key | Reveal the password prompt | -->
<!-- | Lock screen | <kbd>Enter</kbd> | Submit the password | -->
<!---->
<!-- > The launcher's `hjkl` shortcuts only apply when the search box is not focused, because otherwise those letters are text. Arrow keys always navigate. -->
<!---->
<!-- ## Theming -->
<!---->
<!-- ### Colour pipeline -->
<!---->
<!-- ``` -->
<!-- wallpaper -->
<!--    │ -->
<!--    ├──▶ scripts/ApplyWallpaper.sh ──▶ awww (set the wallpaper) -->
<!--    │ -->
<!--    └──▶ scripts/WallustAwww.sh ──▶ wallust run -->
<!--                                       │ -->
<!--                                       ▼ -->
<!--                     core/palettes/WallustColors.js -->
<!--                                       │ -->
<!--                                       ▼ -->
<!--                     WallustHotReload ──▶ ThemeEngine ──▶ every widget -->
<!-- ``` -->
<!---->
<!-- - `core/palettes/WallustColors.js` is **generated** — edit your wallust config, not this file. -->
<!-- - `core/Logic/ThemeColors.js` is an older matugen-generated palette kept as an alternative; the shell reads the wallust file above. -->
<!-- - `scripts/WallustAwww.sh` prefers a wallust binary in `~/.local/bin/wallust`, then falls back to `wallust` on `PATH`. The author uses the [Matiz](https://github.com/Jatinchd777/Matiz) fork, which supports the `[semantics]` palette. If you use another wallust build, make sure its template emits the `var name = "#rrggbb"` keys found in `core/palettes/WallustColors.js`. -->
<!-- - After a wallpaper change, the script also pings `kitty` and `cava` with `SIGUSR1` so they can retheme. If you do not use either, those `pkill` calls simply do nothing. -->
<!-- - Change the wallpaper outside the picker? Re-run `wallust run <image>` and then `qs ipc call theme reload`, or just apply it from the picker. -->
<!---->
<!-- You can apply a wallpaper by hand with the same script the picker uses: -->
<!---->
<!-- ```sh -->
<!-- ~/.config/quickshell/scripts/ApplyWallpaper.sh ~/Pictures/wallpapers/foo.png 1.5 fade crop auto -->
<!-- ``` -->
<!---->
<!-- The arguments are `path [duration] [transitionType] [resizeMode] [effect]`. The wallpaper changes immediately; the palette is generated in the background and fades in when wallust finishes. -->
<!---->
<!-- ### Wallpaper transitions -->
<!---->
<!-- | `effect` | What happens | -->
<!-- | --- | --- | -->
<!-- | `auto` | Outline when the new wallpaper has a prepared character map, otherwise contagion | -->
<!-- | `contagion` | Pixel colonies eat through the old wallpaper in crisp 4 px cells | -->
<!-- | `outline` | A line draws the character, fills it in, then the rest of the world spreads outward | -->
<!-- | `classic` | No shader; use the configured awww transition | -->
<!---->
<!-- The shader only implements cover/crop. If `resizeMode` is not `crop`, rosewood uses the classic awww path to avoid a jump at the hand-off. -->
<!---->
<!-- `scripts/wallfx` makes the arrival maps the shader reads: -->
<!---->
<!-- - **Contagion** maps do not depend on the image. A pool of 12 is kept in `~/.cache/wallfx/spread` and each map is renewed after use. -->
<!-- - **Outline** maps are made once per wallpaper with rembg and cached by path, size and date in `~/.cache/wallfx/perfil`. -->
<!-- - The picker tops up the contagion pool in the background. Outline maps are made on demand when a new wallpaper is selected and fall back to contagion if they take too long. -->
<!---->
<!-- `WallpaperFx.qml` sits on the Bottom layer between awww and your windows. It fades in over awww, switches awww underneath without a transition, plays the shader and fades out. If the images or maps do not load within 2.5 s, or awww does not answer, it falls back to a plain awww fade. The first transition after the shell starts builds the shader program and can hitch for a moment; later ones run at the compositor's frame rate (`qs ipc call wallfx stats`). -->
<!---->
<!-- If you edit `shaders/wallfx.frag`, rebuild the compiled shader: -->
<!---->
<!-- ```sh -->
<!-- ~/.config/quickshell/scripts/build-shaders.sh -->
<!-- ``` -->
<!---->
<!-- ## Project structure -->
<!---->
<!-- ``` -->
<!-- rosewood/ -->
<!-- ├── shell.qml                    # entry point — pill state, audio, main panel -->
<!-- ├── settings.json                # shared live config -->
<!-- ├── shaders/ -->
<!-- │   ├── wallfx.frag              # source of the wallpaper transitions -->
<!-- │   └── wallfx.v1.frag.qsb       # compiled shader loaded at runtime -->
<!-- ├── core/ -->
<!-- │   ├── Logic/                   # theme engine, hot-reload, settings store -->
<!-- │   ├── palettes/                # generated WallustColors.js -->
<!-- │   ├── Managers/                # audio · brightness · workspace · power · IPC · notifications -->
<!-- │   └── Shortcuts/               # per-view keyboard handling -->
<!-- ├── settings/                    # separate settings app -->
<!-- │   ├── settings.qml             # settings app entry point -->
<!-- │   ├── pages/                   # Dashboard · Bar · Launcher · Wallpaper · Notifications -->
<!-- │   │                            # Lock Screen · Controls · Clipboard · Power Menu · Theme -->
<!-- │   ├── components/              # toggles, sliders, text fields, buttons -->
<!-- │   ├── launch.sh                # float and focus on Hyprland -->
<!-- │   └── core -> ../core          # shared logic inside the app's config root -->
<!-- ├── ui/ -->
<!-- │   ├── panels/                  # MainPanel (the pill) · HoverDashboard -->
<!-- │   ├── global/                  # clock · bars · power menu · notifications -->
<!-- │   │                            # wallpaper picker · WallpaperFx · clipboard · app launcher -->
<!-- │   └── HoverDashboard/          # dashboard tabs and widgets -->
<!-- ├── lockscreen/                  # PAM session lock + preview window -->
<!-- │   └── core/Logic -> ../../core/Logic -->
<!-- └── scripts/                     # wallpaper, theming, recording, wallfx, shader build helpers -->
<!-- ``` -->
<!---->
<!-- ## Troubleshooting -->
<!---->
<!-- | Symptom | Fix | -->
<!-- | --- | --- | -->
<!-- | `qs: command not found` | Install Quickshell (`quickshell` on Arch). | -->
<!-- | Nothing appears | Run `qs -p ~/.config/quickshell` in a terminal and read the output. A missing optional tool or another running `qs` instance is the usual cause; `scripts/reload.sh` kills old instances and restarts. | -->
<!-- | Icons render as boxes | Install **JetBrainsMono Nerd Font** and restart the shell. | -->
<!-- | App launcher is empty | Make sure your `.desktop` files are visible to XDG (usually under `/usr/share/applications` or `~/.local/share/applications`). Hidden/`NoDisplay` entries are intentionally skipped. | -->
<!-- | Launcher shell mode fails | The default shell is `zsh`; install it or change the shell command in Settings → Launcher. | -->
<!-- | Wallpaper picker is empty | Set `wallpaper.directory` to an existing folder (default `~/Pictures/wallpapers`). The folder must contain images. | -->
<!-- | Colours do not change after a wallpaper switch | Run `qs ipc call theme reload`. If that fails, wallust did not write `core/palettes/WallustColors.js`; check your wallust config, binary and template. | -->
<!-- | Wallpaper changes but there is no shader effect | Check `qs ipc call wallfx state`; if it is idle, the transition may have fallen back to awww. Rebuild with `scripts/build-shaders.sh` if the `.qsb` is stale and check the shell log for shader errors. | -->
<!-- | Outline never appears | The optional cut-out environment is missing. Run `scripts/wallfx instalar`, or leave `effect` on `auto` to use contagion. | -->
<!-- | Volume slider works, brightness does not | `brightnessctl` needs permission to write the backlight. Add your user to the `video` group or use a udev rule; log out and back in after changing groups. | -->
<!-- | Lock screen is plain black | Install `grim`, or set `lock.monitor` to your real output from `hyprctl monitors`. If you use a saved wallpaper instead of a screenshot, turn off `lock.useScreenshot`. | -->
<!-- | I am afraid to test the lock screen | Run `qs -p ~/.config/quickshell/lockscreen/lockscreen_preview.qml`; <kbd>Esc</kbd> closes the preview. | -->
<!-- | Settings window is tiled | Launch it with `settings/launch.sh` (it floats and centers the window), or add the fallback window rule from [Usage](#usage). | -->
<!-- | No notification toasts | Another notification daemon (dunst, mako, …) may own the notification bus. Stop it; rosewood includes its own server. | -->
<!-- | Weather stuck at `--°C` | `curl` cannot reach wttr.in, or the city string needs changing in Settings → Dashboard. | -->
<!-- | Ping shows `--ms` | `ping` is missing or ICMP is blocked; install `iputils` and check your network. | -->
<!-- | Record toggle does nothing | Install `gpu-screen-recorder`; recordings are written to `~/Videos` by default (change it in Settings → Controls). | -->
<!-- | Screenshot toggle does nothing | `~/.config/hypr/scripts/ScreenShot.sh` is missing. Install your own script or change the path in Settings → Controls. | -->
<!-- | No volume feedback sound | `~/.config/hypr/scripts/Sounds.sh --volume` is optional; install your own script or change the path in Settings → Controls. | -->
<!-- | Settings app does not reopen | Check that `jq` and `hyprctl` are installed; the launcher uses them to detect and place the window. | -->
<!---->
<!-- ## Roadmap -->
<!---->
<!-- - [x] Move hardcoded paths, weather location and directories into `settings.json` -->
<!-- - [x] Live settings app with save, reset and wallpaper-folder shortcuts -->
<!-- - [x] Shader wallpaper transitions with contagion and outline effects -->
<!-- - [ ] Multi-monitor pill (the lock screen already creates a surface per screen) -->
<!-- - [ ] Dynamic workspace dots instead of the fixed 1–10 count -->
<!-- - [ ] Ship an example wallust config in the repo for one-command setup -->
<!-- - [ ] Packaging: Nix flake / AUR PKGBUILD -->
<!---->
<!-- ## Contributing -->
<!---->
<!-- Bug reports and pull requests are welcome. If you change QML, test with `qs -p ~/.config/quickshell` and mention your Hyprland and Quickshell versions in the PR. Screenshots or recordings are helpful for visual changes. -->
<!---->
<!-- ## Credits -->
<!---->
<!-- - [Quickshell](https://quickshell.org) — the framework that makes all of this possible -->
<!-- - [Hyprland](https://hyprland.org) — the compositor this shell is built around -->
<!-- - [awww](https://codeberg.org/LGFae/awww) and [wallust](https://codeberg.org/explosion-mental/wallust) — wallpaper daemon and palette generation -->
<!-- - [Nerd Fonts](https://www.nerdfonts.com) for the icon glyphs and [wttr.in](https://wttr.in) for weather -->
<!-- - [pocket-dots](https://github.com/diegoMalagrida/pocket-dots) by Diego Malagrida — GPL-3.0. `shaders/wallfx.frag`, `ui/global/WallpaperFx.qml` and `scripts/wallfx` are ported from it and remain GPL-3.0. -->
<!-- - Inspired by every rice that came before — go make something warm. -->
<!---->
<!-- ## Licence -->
<!---->
<!-- The original rosewood code and configuration are MIT © [Jatin](https://github.com/Jatinchd777). -->
<!---->
<!-- The files ported from pocket-dots keep their **GPL-3.0** licence (see the headers in those files and the Credits above). Because they are combined with the rest of rosewood, any distributed build that includes them must comply with GPL-3.0. Personal use is unaffected. -->
<!---->
<!-- <div align="center"> -->
<!---->
<!-- MIT (original code) · GPL-3.0 (pocket-dots ports) © Jatin -->
<!---->
<!-- </div> -->

# Rosewood

## What is Rosewood? 
Rosewood is a shell that goes over hyprland, and as such it boast things such as a pill shaped dynamic island, an easily customizable settings menu, automatic theming that's consistent throughout the entire shell based on your background image!

<br>

<a href="LICENSE"><img alt="license" src="https://img.shields.io/github/license/Jatinchd777/rosewood?color=1C1917&style=for-the-badge&labelColor=FAFAFA"></a>
<a href="https://quickshell.org"><img alt="quickshell" src="https://img.shields.io/badge/built%20with-Quickshell-1C1917?style=for-the-badge&labelColor=FAFAFA"></a>
<img alt="platform" src="https://img.shields.io/badge/platform-Linux%20%2F%20Hyprland-1C1917?style=for-the-badge&labelColor=FAFAFA">

<br>

## Required dependencies
git,
bash,
the rest is handled by us!

## installation
```shell
 git clone https://github.com/Jatinchd777/rosewood
 cd rosewood && bash install.sh
```

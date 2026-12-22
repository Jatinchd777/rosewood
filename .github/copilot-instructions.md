# Repository instructions

## Runtime and repository assumptions

- Rosewood is a Hyprland/Wayland desktop shell written in QML for Quickshell. It is not intended for X11 or other compositors.
- The repository is expected to live at `~/.config/quickshell`; scripts and settings code use that absolute path.
- Main entry point: `shell.qml`. Separate Quickshell entry points are `settings/settings.qml` and `lockscreen/lockscreen.qml`.
- There is no package manifest, test suite, or configured lint runner in the repository.

## Build, run, and validation commands

Run the main shell and use the terminal for QML/runtime errors:

```sh
qs -p ~/.config/quickshell
```

Restart the running shell:

```sh
~/.config/quickshell/scripts/reload.sh
```

Open or validate the settings app:

```sh
~/.config/quickshell/settings/launch.sh
qs -n -d -p ~/.config/quickshell/settings/settings.qml
```

Test the lock screen without locking the session:

```sh
qs -p ~/.config/quickshell/lockscreen/lockscreen_preview.qml
```

Test the real lock screen only when intentional:

```sh
~/.config/quickshell/lockscreen/lock.sh
```

Rebuild the compiled wallpaper shader after editing `shaders/wallfx.frag`:

```sh
~/.config/quickshell/scripts/build-shaders.sh
```

The shader build requires `qt6-shadertools`/`qsb`. `build-shaders.sh` also searches `/usr/lib/qt6/bin/qsb` and accepts `QSB=/path/to/qsb`.

Apply a wallpaper through the same path used by the shell:

```sh
~/.config/quickshell/scripts/ApplyWallpaper.sh \
  ~/Pictures/wallpapers/example.png 1.5 fade crop auto
```

Useful IPC smoke checks:

```sh
qs ipc call pill setState appLauncher
qs ipc call pill setState clipboard
qs ipc call theme reload
qs ipc call wallfx state
qs ipc call wallfx stats
```

There is no supported single-test command because no test framework or test directory is present. Validate a QML change by running the relevant entry point (`shell.qml`, `settings/settings.qml`, or `lockscreen/lockscreen_preview.qml`) and exercise the affected IPC/state path. For shell changes, `bash -n <script>` is the available syntax check.

## Architecture

- `shell.qml` is the composition root. It creates `RosewoodSettings`, `PillState`, `AudioManager`, `MainPanel`, and `WallpaperFx`.
- `ui/panels/MainPanel.qml` owns the top pill `PanelWindow`, shared theme engine, state-dependent geometry, managers, and lazy-loaded global views.
- `ui/global/PillState.qml` is the central view state. `ui/panels/MainPanel.qml` maps state names to dimensions and modal behavior; hover mode and modal states alter the pill layout.
- `core/Managers/` contains system integrations (audio, brightness, notifications, power, workspaces, and IPC). `core/Shortcuts/` wires view-level keyboard behavior. `core/Logic/` contains shared settings and theme logic.
- `ui/HoverDashboard/` contains the hover dashboard tabs and widgets. `ui/global/` contains standalone pill views such as the launcher, clipboard, power menu, notifications, volume/brightness popups, and wallpaper picker.
- `settings/settings.qml` is a separate settings-window configuration. Its 10 pages correspond to the shared `RosewoodSettings` properties and save back to `settings.json`.
- `lockscreen/lockscreen.qml` is a separate `WlSessionLock` configuration. `lockscreen/lockscreen_preview.qml` provides a non-locking preview.
- `shaders/wallfx.frag` is GLSL source; `shaders/wallfx.v1.frag.qsb` is its compiled Quickshell runtime artifact.
- `scripts/wallfx` prepares contagion/outline transition maps; `scripts/ApplyWallpaper.sh` coordinates awww, optional shader transitions, and background palette generation.

## Settings and theming

- `settings.json` is the runtime configuration file at `~/.config/quickshell/settings.json`.
- `core/Logic/RosewoodSettings.qml` is the settings schema and the only place that maps JSON groups to QML properties and back. Keep `apply()`, `toObject()`, property declarations, defaults, and change handlers in sync when adding a setting.
- Read-only shell instances watch the JSON file; `settings/settings.qml` uses the writable instance. `save()` is debounced through a 250 ms timer and changes are applied live.
- `core/palettes/WallustColors.js` is generated palette output. Do not hand-edit it; edit wallust configuration/templates or run the wallpaper palette script. The active theme pipeline is `WallustColors.js` -> `WallustHotReload` -> `ThemeEngine`.
- `core/Logic/ThemeColors.js` is retained as an older alternative palette and is not the active wallust palette source.

## QML and integration conventions

- Use relative QML imports and the existing directory-local component organization. Keep manager types in `core/Managers/` discoverable through `core/Managers/qmldir`.
- Preserve Hyprland-safe behavior: Wayland clients should not position themselves; use Hyprland commands from `settings/place.sh` for the settings window.
- Run external processes via `Quickshell.execDetached(...)` or Quickshell `Process` items, following nearby implementations for environment variables and argument arrays.
- Do not assume optional tools are installed. Preserve fallbacks for missing `awww`, `wallust`, `grim`, `hyprsunset`, `bluetooth`, notification, recording, and media tools.
- IPC is implemented with `IpcHandler`:
  - `pill.setState` changes the main shell view.
  - `theme.reload` reloads the generated palette.
  - `wallfx.play/state/stats/stop` control wallpaper transitions.
  - `settings.open/hide/toggle/page/reset` control the separate settings app.
- `settings.json` paths and shell scripts frequently expand `~` themselves or use `Quickshell.env("HOME")`; do not replace this with assumptions that every external command receives an expanded home directory.
- Add behavior to the existing state/layout registries rather than introducing a parallel state mechanism. The hover dashboard reports dynamic sub-view sizes through `layoutChanged`; `MainPanel` consumes those dimensions for `maskTarget` and pill sizing.

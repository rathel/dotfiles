# Dependencies

This is the dependency reference for the home configuration. It is distribution
and package-manager agnostic. The names below are commands, services, or
applications; map them to the native package names for the target system.

## Fresh-install baseline

Install native packages that provide these commands and applications. An AI
can use this list to select the best package manager and package names for the
target system:

- **Bootstrap:** `git`, `chezmoi`
- **Shell:** `bash`, `fish`, `starship`
- **Desktop session:** `niri`, `noctalia` (native v5), and `fuzzel`; optional
  `tofi`, `swayidle`, `swaylock`, `wlsunset`, `xwayland-satellite`,
  `kdeconnect-indicator`, `udiskie`, and the wallpaper backend `awww` or `swaybg`.
- **Terminals and CLI:** `foot`, `kitty`, optional `tmux`, `ssh`, `fd`, `sk`
  or `fzf`, `jq`, `bat`, `eza`, `nvim`, `curl`, and `python3`.
- **Desktop services:** PipeWire/WirePlumber (`pipewire`, `wireplumber`,
  `wpctl`), NetworkManager (`nmcli`, `nm-applet`), BlueZ (`bluetoothctl`),
  XDG desktop portals (`xdg-desktop-portal`, `xdg-desktop-portal-gtk`, and
  `xdg-desktop-portal-wlr` plus `slurp` for Niri/Wayland), GNOME Keyring,
  `notify-send`, and `xdg-open`
- **Editor:** `emacs`

Install fonts, cursor/icon themes, and optional applications from the sections
below as needed. Prefer native distribution packages; use an alternative
source only when a native package is unavailable. Verify installed commands
with `command -v` before applying the configuration.

## Core setup

These are the dependencies for the normal shell, Niri, Noctalia, and helper-script setup:

- **Dotfiles and source control**: `chezmoi`, `git`.
  Chezmoi has built-in age support; restore the age identity at
  `~/.config/chezmoi/key.txt` before applying encrypted files. A separate `age`
  executable is not required by default.
- **Shell and prompt**: `fish`, `bash`, `starship`.
- **Niri desktop**: `niri`, native `noctalia` v5, and `fuzzel`; `tofi` is an
  optional preferred picker. The local Codex plugin requires Noctalia plugin
  API 24 or newer.
- **Interactive CLI helpers**: `fd`, `jq`, `bat`, `eza`, and a fuzzy finder
  (`skim`/`sk` or `fzf`); `neovim` (`nvim`) is optional.
- **Terminal workflow**: optional `tmux` plus an OpenSSH-compatible `ssh`
  client.
- **General tools**: `curl` and `python3`.
- **Optional Fish enhancements**: `zoxide`, `direnv`, and `carapace`; the Fish
  config initializes them only when they are present.
- **Fonts and cursors**: Monaspace Neon NF; GTK settings select `Nordic-cursors`, while Niri selects `catppuccin-mocha-mauve-cursors`.
- **Icons and GTK colors**: allowlisted GTK settings select `Nordic-green` icons and the managed Adwaita-based `Everforest-Light` GTK theme. GTK4/libadwaita application support varies. Papirus and other managed GTK styles remain available. Install selected icons separately where they are not managed.

## Configured terminal emulators

The repository configures several terminals, but they are alternatives rather
than all being required. `foot` is used most often; Niri's default terminal
binding launches `kitty`. `ghostty`,
`konsole`, and `wezterm` are additional configured options.

- `alacritty`
- `foot`
- `ghostty`
- `kitty`
- `konsole`
- `wezterm`

## Niri and Noctalia session services

The Niri template attempts to start these programs when available:

- `swayidle` and `swaylock` on hosts other than `archlinux-beelink`.
- `wlsunset`, `xwayland-satellite`, `kdeconnect-indicator`, `nm-applet`, and
  `udiskie` on every host; missing optional integrations are skipped.
- A locally built `niri-shadow-guard` binary at
  `~/git/niri-shadow-guard-gui-src/target/release/niri-shadow-guard` on hosts
  other than `archlinux-beelink`.
- At startup, an installed `wallpaper-rotate.service` is preferred. Otherwise,
  the managed `wallpaper.sh` uses `awww`, falling back to `swaybg`. Its image
  defaults to a file under `~/Wallpapers`; set `WALLPAPER_PATH` to override it.
  The separate `rotate-wallpapers` helper uses `fd` or `find`, plus `shuf` and
  `sort`. On Niri or Miracle-WM it uses `swaybg` and optionally `jq` with
  `niri` or `miraclemsg` for output discovery; it falls back to one image on all
  outputs if two cannot be discovered. XFCE uses `xfconf-query` and `xrandr`;
  Enlightenment uses `busctl`, `xrandr`, ImageMagick `magick`, and `edje_cc`.
  Set `WALLPAPER_DIR` to change the image directory, both `WALLPAPER_OUTPUT_1`
  and `WALLPAPER_OUTPUT_2` to choose outputs explicitly, `SINGLE_MONITOR=1` to
  use one image on all outputs, or `SWAYBG_BIN` to select a swaybg executable.

Noctalia provides the active bar and notification server, using the session's
PipeWire/WirePlumber, NetworkManager, BlueZ, and other desktop services.
`libnotify` (`notify-send`) is still used by several helper scripts.

The managed local Codex usage plugin additionally requires:

- `python3` for `~/.local/bin/codex-usage`.
- The OpenAI Codex CLI (`codex`), installed and signed in separately. The
  helper queries its app-server for subscription usage without storing keys
  in this repository.
- Optional `luajit` to run `~/git/noctalia-local-plugins/tests/codex-usage.lua`
  from the plugin source root. Noctalia's Luau runtime runs the actual plugin.

Plugin code is managed under `~/git/noctalia-local-plugins/`, while its enable
state, path source registration, and widget placement are declared under
`~/.config/noctalia/`. Noctalia histories, caches, and credentials are omitted.
The retained legacy Quickshell bar is not started; if used manually, its
status widgets also call `wpctl`, optional `brightnessctl`, `nmcli`,
`bluetoothctl`, and `curl`.

The portal configuration expects `xdg-desktop-portal`, the GTK backend, and
`xdg-desktop-portal-wlr` plus `slurp` for Niri/Wayland screenshots. It also
uses `gnome-keyring` for the configured Secret portal. The GNOME portal backend
is only needed when using a GNOME session.

## Managed applications and feature groups

Install these only when using the corresponding configuration or helper:

- **Editors**: `emacs`, `evil`, and `markdown-mode` (Evil and Markdown mode
  are installed automatically from NonGNU ELPA by `~/.emacs.d/init.el`;
  Eshell is built into Emacs), plus `zed`/`zeditor`.
- **Terminal multiplexer integration**: `herdr`. It is required by the SSH host
  picker for non-special hosts.
- **Media and documents**: `mpv` and `zathura`.
- **Email**: Thunderbird, either the portable copy under
  `~/Applications/Communication/thunderbird` or a `thunderbird`/`thunderbird-bin`
  executable in `PATH`.
- **Dropbox mount**: `rclone` and `fusermount3` for
  `dot_config/systemd/user/rclone-dropbox.service`; configure the `dropbox:`
  remote separately.
- **Virtual machines**: `qemu-system-x86_64` and `qemu-img`.

Browser launchers can use any of the following, depending on the selected
entry: Firefox, Zen, Vivaldi, Brave, Chromium/Chrome,
or Microsoft Edge. The Edge installer extracts the official package into
`~/Applications/Utilities/microsoft-edge` without root privileges.

## Helper-script dependencies

The following are the non-obvious dependencies of the scripts under
`private_dot_local/bin/`:

| Feature | Additional dependencies |
| --- | --- |
| `niri-app`, window switching, screenshots | `niri`, `fuzzel`, `jq`, `notify-send` for error notifications |
| Desktop launcher cache | `fd`, `sk` or `fzf`, `awk`, `findmnt`, `sha256sum`, `stat`, `xargs` |
| PDF launcher | `fd`, `sk` or `fzf`, `zathura`, `notify-send` |
| Streaming-service launcher | `fuzzel`, `xdg-open` (`xdg-utils`), and optionally `notify-send` |
| Wallpaper launcher | `awww` **or** `swaybg` |
| Niri polkit prompts | An installed graphical authentication agent (KDE, GNOME, LXQt, MATE, Xfce, or Pantheon); Plasma's user service is used when available |
| Stream recording helper | `yt-dlp` and `awk` |
| Tailscale SSH helper | `tailscale`, `hostnamectl`, `ssh`, and a terminal; `tmux` enables persistent sessions and `wezterm` enables its tab/pane integration |
| SSH host picker | `fuzzel`, a terminal (defaults to `foot`), `ssh`, `python3`, `herdr`, and optional `tmux` for the special host |
| Microsoft Edge installer | `curl`, `gzip`, `awk`, `ar` (`binutils`), `tar`, and `sha256sum` |
| Desktop-entry creator | `desktop-file-validate` and `update-desktop-database` are optional; `chezmoi` is used when available |
| QEMU launcher | `qemu-system-x86_64` and `qemu-img` |
| `infisical-env` Fish function | `infisical`, `jq`, and a local Infisical project configuration |
| Pi launcher and Codex meter | `pi`, a terminal, Python, and the OpenAI Codex CLI |

Most remaining commands are provided by the target system's base utilities:
filesystem tools, `awk`, `grep`, `sed`, process tools, `util-linux`, `systemd`,
`tar`, `xz`, and `gzip`. They normally do not need separate installation.
`jq` and a fuzzy finder (`skim`/`sk` or `fzf`) are the notable extra
command-line tools used by multiple helpers.

## Optional external integrations

These are referenced conditionally or through local paths and are not needed
to apply the core dotfiles:

- Pi's Brave search extension: `@firstpick/pi-extension-brave-search`,
  configured with `/brave-search-setup`; install it through the extension's
  supported package mechanism.
- The OpenClaw completion file, OpenCode, LM Studio CLI, Google Cloud SDK, and
  Linuxbrew are sourced only when their local installations exist.
- `ollama-chat` uses only Python's standard library and connects to a remote
  Ollama service; a local Ollama installation is not required.
- Niri's Obsidian, Discord, and Beeper bindings prefer local AppImages or
  installs and fall back to commands on `PATH`. Steam's external Fuzzel launcher
  is used when present with Infisical; otherwise the binding launches Steam.
  Shadow PC and the Vivobook Caddy shortcut remain optional host-specific integrations.

## Legacy and deliberately omitted dependencies

- Noctalia provides the bar and notifications in the active configuration;
  no separate bar or notification daemon is required. Quickshell is only
  needed if manually using the retained legacy configuration.
- `swww` and `wallust` are not used by the active configuration. The wallpaper
  script uses `awww` with a `swaybg` fallback.
- No specific package manager is a runtime dependency of this repository.
  Flatpak, Distrobox, and Linuxbrew are optional environment choices.
- Catppuccin Mocha colors are embedded in the managed configurations, and Herdr
  plus native tmux styling do not require an external theme package.

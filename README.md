# Dotfiles

Personal Linux desktop configuration managed with
[chezmoi](https://www.chezmoi.io/).

## Home configuration

This repository manages the following parts of `$HOME`:

- **Desktop session:** Niri, Noctalia, Tofi, Fuzzel, XDG portals, GTK/Qt settings,
  wallpapers, idle/lock helpers, and desktop services.
- **Shell and terminal:** Fish, Bash, Starship, tmux, Foot, Kitty, Konsole,
  Alacritty, Ghostty, and WezTerm.
- **Editors:** Emacs with Evil, Markdown mode, Eshell, and Vim-style relative
  line numbers; Zed with age-encrypted settings.
- **Applications:** mpv, Zathura, Thunderbird, Vivaldi/Edge settings, QEMU,
  and Dropbox integration through rclone.
- **Utilities:** custom commands and launchers under `~/.local/bin`, systemd
  user units, desktop entries, and desktop theme assets.
- **Pi:** coding-agent themes and extensions; settings and credentials remain
  machine-local and are not managed.

Everforest Light is enabled for the hostnames listed in `.chezmoidata.toml`.
Theme settings in the converted terminal, btop, Herdr, Niri, Qt6, GTK,
tmux, Fuzzel, Tofi, Dunst, LXQt, and Konsole configurations are omitted on
other hosts so those applications can use their defaults. The palette-dependent
Starship, Rofi, and eza configs are left entirely unmanaged there. The btop theme
requires a btop installation providing `everforest-light-medium`. Noctalia uses
an Everforest custom palette on allowlisted hosts, unless its GUI-managed state
overrides it. The local GTK theme is an Adwaita-based approximation; GTK4 and
libadwaita applications may not honor it. Zed's encrypted settings select
Everforest on the allowlisted hosts and omit the theme selection elsewhere.
Plasma applet layouts, monitor assignments, and `plasmarc` are machine-local
and unmanaged.
Other configuration areas still need review before this policy is complete.

The detailed dependency inventory is in
[`DEPENDENCIES.md`](DEPENDENCIES.md).

## labwc

The labwc configuration, Ironbar and Waybar configurations, idle/lock settings,
launcher helpers, user services, and Everforest window-decoration theme are
managed here. labwc starts Ironbar from `~/.local/bin/ironbar`. Install labwc,
Ironbar, Fuzzel, swayidle, swaylock, wlsunset, swaybg, cosmic-randr,
Xwayland/xrandr, and the desired applications separately. Ironbar also uses
NetworkManager, iproute2, wget, WirePlumber's wpctl, and the managed
`~/.local/bin/waybar-codex-usage` helper. After applying, run:

```bash
systemctl --user daemon-reload
systemctl --user enable --now labwc-app-cache.timer wallpaper-rotate.timer
~/.local/bin/labwc-app-launcher --refresh
```

Wallpaper images default to `~/Wallpapers` and are not stored in this repo.
The Steam launcher under `~/git` must be installed separately. The labwc
configuration and desktop entries contain machine-specific `/home/rathel`
paths, monitor names, and application paths; adjust them on other hosts.

## Noctalia

Niri starts native Noctalia v5 for the bar and notifications. Managed
preferences and the Codex bar layout live in `~/.config/noctalia/`.
The local Codex plugin is restored to `~/git/noctalia-local-plugins/` and
registered through the preferences file using a portable home-directory path.
It reuses the managed `~/.local/bin/codex-usage` helper; install and sign in
to the Codex CLI separately. No Codex credentials are stored in this repo.

The meter shows five-hour and weekly percentages **used**, refreshes every
minute, and supports click-to-refresh. Noctalia's app-owned settings under
`~/.local/state/noctalia/` override the managed preferences; runtime state,
monitor-specific lockscreen positions, histories, and caches are not tracked.
The older Quickshell configuration is retained for reference but is not
started by Niri. Niri uses a locally installed `wallpaper-rotate.service` when
available; otherwise it launches the managed `wallpaper.sh` helper. Set
`WALLPAPER_PATH` in the session environment if its default image is unavailable.

## Fresh install

The setup is distribution and package-manager agnostic. Install the native
packages that provide these commands and applications on the target system. An
AI can map these names to the best package manager and package names for that
system:

- **Bootstrap:** `git`, `chezmoi`
- **Shell:** `bash`, `fish`, `starship`
- **Desktop session:** `niri`, `noctalia` (v5), `fuzzel`, optional `tofi`,
  `swayidle`, `swaylock`, `wlsunset`, `xwayland-satellite`,
  `kdeconnect-indicator`, `udiskie`, and `awww` or `swaybg`
- **Terminals and CLI:** `foot`, optional `tmux`, `ssh`, `fd`, `sk` or `fzf`,
  `jq`, `bat`, `eza`, `nvim`, `curl`, and `python3`
- **Desktop services:** PipeWire/WirePlumber (`pipewire`, `wireplumber`,
  `wpctl`), NetworkManager (`nmcli`, `nm-applet`), BlueZ (`bluetoothctl`),
  XDG desktop portals, GNOME Keyring, `notify-send`, and `xdg-open`
- **Editor:** `emacs`

Install fonts, cursor/icon themes, and optional applications from
`DEPENDENCIES.md` as needed. Prefer native distribution packages; use an
alternative source only when the native package is unavailable. Verify the
result with `command -v` before applying the configuration.

Before applying the encrypted Zed settings, restore the age identity from a
secure backup and configure chezmoi:

```bash
mkdir -p ~/.config/chezmoi
install -m 600 /path/to/backup/key.txt ~/.config/chezmoi/key.txt
```

Use the following in `~/.config/chezmoi/chezmoi.toml`:

```toml
encryption = "age"

[age]
identity = "~/.config/chezmoi/key.txt"
recipient = "age1jmm8sxaqyp34pwn4ep5tyy8pgfr7zjf848m8m75w5nzlhhy4j4gqk0py72"
```

Then initialize and apply the repository:

```bash
chezmoi init <repository-url>
chezmoi diff
chezmoi apply
```

Never commit the age identity or other private credentials.

![Blank desktop screenshot](docs/desktop-screenshot.png)

if status is-interactive
    # Update Herdr tab names promptly when Fish commands start.
    for _f in $HOME/.config/herdr/plugins/github-installations/herdr-automatic-rename-*/*/checkout/shell/hook.fish \
              $HOME/.config/herdr/plugins/github/herdr-automatic-rename-*/shell/hook.fish
        test -r "$_f"; and source "$_f"; and break
    end
    set -e _f
    set -g fish_key_bindings fish_vi_key_bindings
    # Use the running Emacs daemon for terminal editing.
    # The empty alternate editor starts a daemon if the user service is not up.
    set -gx EDITOR "emacsclient --tty --alternate-editor="
    set -gx VISUAL "emacsclient --tty --alternate-editor="
    set -gx GIT_EDITOR "emacsclient --tty --alternate-editor="
    set -gx SUDO_EDITOR "emacsclient --tty --alternate-editor="
    fish_add_path $HOME/.local/bin
    if test -d "$HOME/.local/state/nix/profiles/profile/bin"
        fish_add_path $HOME/.local/state/nix/profiles/profile/bin
    end
    if test -d "$HOME/.local/state/nix/profiles/profile/share"
        set -gx XDG_DATA_DIRS "$HOME/.local/state/nix/profiles/profile/share:"$XDG_DATA_DIRS
    end
    fish_add_path $HOME/.cargo/bin
    fish_add_path $HOME/.npm-global/bin
    set fish_greeting
    # wallust_ssh
    # tmux_ssh
    # The upgrade script needs a terminal; skip it for non-TTY startup (for example
    # `fish -i -c ...`) and when the script is unavailable.
    if isatty stdin; and test -x "$HOME/pg4uk-f7ecq/50_scripts/scripts/upgrade.sh"
        "$HOME/pg4uk-f7ecq/50_scripts/scripts/upgrade.sh"
    end
    if type -q direnv
        direnv hook fish | source
    end
    if type -q zoxide
        # Fish 4.8 embeds its built-in functions, while this zoxide version
        # looks for cd.fish under $__fish_data_dir. Define the copy it needs
        # from the live cd function to avoid a missing-path warning.
        if not functions --query __zoxide_cd_internal
            functions cd | string replace --regex -- '^function cd\s' 'function __zoxide_cd_internal ' | source
        end
        zoxide init fish | source
    end
    if type -q carapace
        carapace _carapace | source
    end
end

# Load the system-wide Nix environment in Fish shells, when installed.
if test -f /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
    source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
end

# Load Guix profiles in Fish shells when those profiles exist. Guix's generated
# `etc/profile` files contain Bash syntax, so initialize their search paths with Fish commands.
function __guix_prepend_path --argument-names variable value
    set -l current $$variable
    if not contains -- "$value" $current
        set --path --global --export $variable "$value" $current
    end
end

if test -d "$HOME/.config/guix/current"
    fish_add_path --path "$HOME/.config/guix/current/bin"
    __guix_prepend_path INFOPATH "$HOME/.config/guix/current/share/info"
    __guix_prepend_path MANPATH "$HOME/.config/guix/current/share/man"
    __guix_prepend_path GUILE_LOAD_PATH "$HOME/.config/guix/current/share/guile/site/3.0"
    __guix_prepend_path GUILE_LOAD_COMPILED_PATH "$HOME/.config/guix/current/lib/guile/3.0/site-ccache"
end

if test -f "$HOME/.guix-profile/etc/profile"
    set -gx GUIX_PROFILE "$HOME/.guix-profile"
    fish_add_path --path "$GUIX_PROFILE/bin" "$GUIX_PROFILE/sbin"
    __guix_prepend_path TREE_SITTER_GRAMMAR_PATH "$GUIX_PROFILE/lib/tree-sitter"
    __guix_prepend_path INFOPATH "$GUIX_PROFILE/share/info"
    __guix_prepend_path EMACSLOADPATH "$GUIX_PROFILE/share/emacs/site-lisp"
    __guix_prepend_path QT_PLUGIN_PATH "$GUIX_PROFILE/lib/qt6/plugins"
    __guix_prepend_path GUIX_GDK_PIXBUF_MODULE_FILES "$GUIX_PROFILE/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
    __guix_prepend_path XDG_DATA_DIRS "$GUIX_PROFILE/share"
    __guix_prepend_path GIO_EXTRA_MODULES "$GUIX_PROFILE/lib/gio/modules"
    __guix_prepend_path XCURSOR_PATH "$GUIX_PROFILE/share/icons"
    __guix_prepend_path VDPAU_DRIVER_PATH "$GUIX_PROFILE/lib/vdpau"
    __guix_prepend_path GUIX_GTK3_PATH "$GUIX_PROFILE/lib/gtk-3.0"
    __guix_prepend_path GUIX_LOCPATH "$GUIX_PROFILE/lib/locale"
    __guix_prepend_path MANPATH "$GUIX_PROFILE/share/man"
    __guix_prepend_path ZATHURA_PLUGINS_PATH "$GUIX_PROFILE/lib/zathura"
end

functions --erase __guix_prepend_path

# Keep Homebrew ahead of package-manager profiles when it is installed.
# Discover common prefixes instead of assuming one distribution or filesystem
# layout.
set -l brew_command (command -v brew 2>/dev/null)
if test -z "$brew_command"
    for candidate in \
        "$HOME/.linuxbrew/bin/brew" \
        "/home/linuxbrew/.linuxbrew/bin/brew" \
        "/opt/homebrew/bin/brew"
        if test -x "$candidate"
            set brew_command "$candidate"
            break
        end
    end
end
if test -n "$brew_command"
    eval "$($brew_command shellenv fish)"
end

# Activate mise for Fish shells.
if type -q mise
    mise activate fish | source
end

# Initialize Starship after Homebrew is loaded so it is available even when
# Fish was started without Homebrew's bin directory in PATH. The config is
# managed in a subdirectory, so point Starship at it explicitly.
if status is-interactive
    if type -q starship
        set -gx STARSHIP_CONFIG "$HOME/.config/starship/starship.toml"
        starship init fish | source
    end
end

# Added by LM Studio CLI (lms)
set -gx PATH $PATH "$HOME/.lmstudio/bin"
# End of LM Studio CLI section

# Added by Antigravity CLI installer
set -gx PATH "$HOME/.local/bin" $PATH
fish_add_path --path "$HOME/.bun/bin"

# The next line updates PATH for the Google Cloud SDK.
if [ -f "$HOME/google-cloud-sdk/path.fish.inc" ]; . "$HOME/google-cloud-sdk/path.fish.inc"; end

# opencode
fish_add_path "$HOME/.opencode/bin"

# OpenClaw Completion
test -f "$HOME/.openclaw/completions/openclaw.fish"; and source "$HOME/.openclaw/completions/openclaw.fish"

# Pi
fish_add_path "$HOME/.local/share/pi-node/node-v22.23.2-linux-x64/bin"

# Aardwolf MUD
alias aardwolf='telnet aardmud.org 4000'

# >>> grok installer >>>
fish_add_path $HOME/.grok/bin
# <<< grok installer <<<

# Start Herdr in interactive terminals, but never nest it inside a Herdr pane.
# Returning from Herdr leaves a normal Fish shell available.
if status is-interactive; and isatty stdin; and isatty stdout
    if not set -q HERDR_PANE_ID; and not set -q HERDR_SESSION; and type -q herdr
        herdr
    end
end

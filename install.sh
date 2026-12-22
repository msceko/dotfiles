#!/usr/bin/env bash
# install.sh: install the packages, link the configs in home/ into your home folder
# with GNU Stow, and set up this machine's monitors.
#
#   ./install.sh            everything
#   ./install.sh monitors   only the monitor questions (run it inside niri to see your monitors)
#
# Each file in home/ is linked to the same path under ~ (home/.zshrc -> ~/.zshrc), so
# editing a config edits the file in this repo. Folders stay real folders.

set -euo pipefail
cd "$(dirname "$0")"

# Packages your configs need. Edit these lists when your configs change.
PACMAN=(
    stow
    niri xwayland-satellite xdg-desktop-portal-gnome xdg-desktop-portal-gtk gnome-keyring polkit-gnome xdg-user-dirs
    waybar swaync fuzzel gtklock swayidle awww wlsunset cliphist wl-clipboard wtype pamixer playerctl
    matugen imagemagick librsvg jq python adw-gtk-theme papirus-icon-theme qt6ct dconf fyi pacman-contrib
    kitty librewolf nautilus yazi ffmpegthumbnailer btop mpv mpv-mpris network-manager-applet
    noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra
    ttf-jetbrains-mono-nerd otf-commit-mono-nerd ttf-nerd-fonts-symbols-mono otf-font-awesome
    zsh zsh-completions zsh-autosuggestions zsh-syntax-highlighting starship fzf eza bat zoxide direnv fastfetch trash-cli
    neovim git
)
AUR=(
    wlogout syshud nirius niri-screen-time-git bibata-cursor-theme-bin papirus-folders-catppuccin-git
    gtklock-playerctl-module gtklock-powerbar-module gtklock-userinfo-module
)

# Background services that start with niri (wlsunset is left out: night light is a toggle).
SERVICES=(waybar swaync cliphist polkit-gnome wallpaper blur-wallpaper syshud nirius niri-screen-time swayidle)

if [[ ${1-} != monitors ]]; then
    # 1. Packages
    sudo pacman -S --needed "${PACMAN[@]}"
    if ! command -v yay >/dev/null; then
        tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/yay-bin.git "$tmp"
        (cd "$tmp" && makepkg -si)
    fi
    yay -S --needed "${AUR[@]}"

    # 2. Configs: link every file in home/ into your home folder.
    #    If a real file is already in the way, stow stops and lists it; nothing is changed.
    #    Move that file aside and run this again.
    stow --no-folding --restow --target="$HOME" home

    # 3. Services
    systemctl --user daemon-reload
    for s in "${SERVICES[@]}"; do
        systemctl --user add-wants niri.service "$s.service"
    done
fi

# 4. Monitors for this machine, written to ~/.config/niri/outputs.kdl (not part of the repo)
echo
echo "Monitors for this machine"
if [[ -n ${NIRI_SOCKET-} ]]; then
    niri msg outputs
else
    echo "(niri isn't running. Later, run './install.sh monitors' inside niri to see"
    echo " each monitor's name and exact modes, or leave this blank for niri's defaults.)"
fi

outputs=""
while true; do
    echo
    read -rp "Monitor name, e.g. eDP-1 or DP-1 (Enter when done): " name
    [[ -z $name ]] && break
    read -rp "  Mode, e.g. 3440x1440@143.973 (Enter for niri's default): " mode
    read -rp "  Scale, e.g. 1 or 1.5 (Enter for 1): " scale
    outputs+="output \"$name\" {"$'\n'
    if [[ -n $mode ]]; then outputs+="    mode \"$mode\""$'\n'; fi
    outputs+="    scale ${scale:-1}"$'\n'"}"$'\n'
done

if [[ -n $outputs ]]; then
    printf '%s' "$outputs" > "$HOME/.config/niri/outputs.kdl"
    echo "Saved ~/.config/niri/outputs.kdl"
fi

# Make sure niri reads that file. (This edits the repo's config.kdl the first time:
# commit that change so other machines get it too.)
if ! grep -q 'outputs.kdl' "$HOME/.config/niri/config.kdl"; then
    echo 'include optional=true "./outputs.kdl"' >> "$HOME/.config/niri/config.kdl"
fi

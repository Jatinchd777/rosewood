printf "                                                                \n"
printf "                     Rosewood Installation                      \n"
printf "                                                                \n"
printf "           this installer will install everything for           \n"
printf "            for you including hyprland dotfiles, deps           \n"
printf "                 quickshell and settings for you                \n"
printf "                                                                \n"

printf "\nAre you sure you want to continue? (y/n) "
IFS= read -r choice </dev/tty || exit 1

case "$choice" in
[Yy]*) ;;
[Nn]*) exit 0 ;;
*)
    printf "\nPlease enter 'y' or 'n', then retry install.sh\n"
    exit 1
    ;;
esac

printf "\nStarting installation...\n"

printf "installing needed utils:\n\n"
sudo pacman -S --needed \
    hyprland quickshell pipewire wireplumber \
    awww brightnessctl pamixer wl-clipboard grim jq \
    gpu-screen-recorder hyprsunset power-profiles-daemon upower \
    bluez bluez-utils networkmanager ttf-jetbrains-mono-nerd \
    python-numpy python-pillow curl iputils zsh xdg-utils

printf "Would you like the optional packages? (y/n): "
IFS= read -r optional_choice </dev/tty || exit 1

case "$optional_choice" in
[Yy]*)
    echo "Installing optional dependencies..."
    sudo pacman -S --needed qt6-shadertools uv
    ;;
*)
    ;;
esac

case "$(basename "$SHELL")" in
bash)
    echo 'export PATH="$HOME/.local/bin:$PATH"' >>"$HOME/.bashrc"
    ;;
zsh)
    echo 'export PATH="$HOME/.local/bin:$PATH"' >>"$HOME/.zshrc"
    ;;
fish)
    mkdir -p "$HOME/.config/fish"
    echo 'fish_add_path $HOME/.local/bin' >>"$HOME/.config/fish/config.fish"
    ;;
*)
    echo "Unsupported shell: $SHELL"
    ;;
esac

mkdir -p ~/.config
if [ -e ~/.config/quickshell ]; then
    mv ~/.config/quickshell ~/.config/quickshell.backup
fi
git clone https://github.com/Jatinchd777/rosewood.git ~/.config/quickshell
mkdir -p ~/Pictures/wallpapers

cp ~/.config/quickshell/assets/* ~/.local/bin/

printf "installing wallfx"
wallfx instalar

# hyprland
if [ -e ~/.config/hypr ]; then
    mv ~/.config/hypr ~/.config/hypr.backup
fi
git clone https://github.com/Jatinchd777/hyprland.git ~/.config/hypr
printf "\ndone! Your old configs (if any) were backed up in the .backup directory.\n"
printf "\nYou can reboot your computer now. After reboot, press SUPER + 'S' to customize settings.\n"

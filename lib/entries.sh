# Shared list of paths to back up / restore.
# Paths are relative to $HOME. Top-level files in ~/.config are added
# automatically by backup.sh and install.sh, so only directories are listed here.

HOME_ENTRIES=(
  .zshrc
  .bashrc
  .bash_profile
  .gitconfig

  # terminals, shell prompt, status bar
  .config/alacritty
  .config/ghostty
  .config/btop
  .config/fastfetch

  # Hyprland + desktop shell
  .config/hypr
  .config/waybar
  .config/swaync
  .config/rofi
  .config/theme

  # theming
  .config/Kvantum
  .config/gtk-3.0
  .config/kdedefaults
  .config/KDE
  .config/plasma-workspace
  .config/xdg-desktop-portal

  # apps
  .config/Thunar
  .config/xfce4
  .config/luciole
  .config/gamescope
  .config/mpv
  .config/vlc
  .config/easyeffects
  .config/yay

  # wallpapers / colour schemes / window decorations
  Pictures/Wallpapers
  .local/share/wallpapers
  .local/share/color-schemes
  .local/share/aurorae
)

# Paths relative to / that are copied into system/ and need sudo to restore.
SYSTEM_ENTRIES=(
  etc/default/grub
  etc/mkinitcpio.conf
  etc/pacman.conf
  etc/sddm.conf
  etc/sddm.conf.d/theme.conf
  etc/wlogout/layout
  etc/wlogout/style.css
  etc/fstab
  etc/hostname
  etc/vconsole.conf
  etc/locale.conf
  etc/locale.gen
  etc/hosts
  etc/timeshift/timeshift.json
)

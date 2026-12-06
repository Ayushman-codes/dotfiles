# dotfiles

Arch Linux + Hyprland (Catppuccin) configuration for **I-Use-Arch-BTW**.

Hyprland uses its Lua config (`~/.config/hypr/hyprland.lua` + `modules/`), alongside
KDE Plasma, Alacritty/Ghostty, Waybar, Rofi, swaync and SDDM.

> **Private repo.** It still contains no passwords or keys — see
> [Not backed up](#not-backed-up-on-purpose).

## Layout

| Path | Contents |
|---|---|
| `home/` | Mirror of `$HOME`: shell, Hyprland, Waybar, Rofi, swaync, terminals, KDE/Plasma, theming, app configs, wallpapers |
| `system/` | Mirror of `/etc` files that were customised (GRUB, mkinitcpio, pacman, SDDM, wlogout, fstab, locale, …) |
| `packages/` | Explicit pacman packages, AUR packages, Flatpak apps, enabled system services |
| `backup.sh` | Copy live config into the repo, regenerate package lists, commit and push |
| `install.sh` | Restore `home/` into `$HOME`, or `system/` into `/` with `--system` |
| `lib/entries.sh` | The one place that defines what is backed up |

## Restore on a fresh Arch install

Start from a booted base Arch system with network and a sudo user.

### 1. Clone the repo (private)

```bash
sudo pacman -S --needed git github-cli
gh auth login
gh repo clone Ayushman-codes/dotfiles ~/dotfiles
cd ~/dotfiles
```

### 2. Install packages

Arch ships multilib disabled, but the list contains `steam` and
`lib32-nvidia-utils`, so enable it first:

```bash
sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
sudo pacman -Syu
```

`pkglist.txt` contains repo **and** AUR packages, so bootstrap `yay` first and
then install everything with it.

```bash
sudo pacman -S --needed base-devel
git clone https://aur.archlinux.org/yay.git /tmp/yay
(cd /tmp/yay && makepkg -si --noconfirm)

xargs -a packages/pkglist.txt yay -S --needed
xargs -a packages/aur-list.txt yay -S --needed
```

### 3. Shell

Install oh-my-zsh **before** restoring `.zshrc` (the repo does not include it):

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
chsh -s /usr/bin/zsh
```

### 4. User configs

```bash
./install.sh            # add --dry-run to preview
```

Existing files are moved to `~/.dotfiles-backup-<timestamp>/` first.
This restores Hyprland, KDE, terminals, themes, wallpapers, etc.

### 5. System configs

```bash
./install.sh --system
```

`/etc/fstab` is **skipped by default** because it contains the old disk UUIDs.
Only use `--with-fstab` if you restored onto the same disks. Existing `/etc`
files are kept as `<file>.dotfiles-backup`.

Then rebuild boot files and enable services:

```bash
sudo locale-gen
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg   # GRUB only; skip with systemd-boot

sudo systemctl enable sddm NetworkManager bluetooth cronie power-profiles-daemon
sudo systemctl enable reflector.timer paccache.timer
```

### 6. Reboot

```bash
sudo reboot
```

Pick **Hyprland** (or Plasma) in SDDM. NVIDIA modules and
`nvidia_drm.modeset=1` come from `mkinitcpio.conf` / `default/grub`.

If your new username is not `beetle`, replace the hardcoded home path in the few
files that use it before running `install.sh`:

```bash
grep -rl /home/beetle ~/dotfiles/home | xargs sed -i "s|/home/beetle|$HOME|g"
```

### Restore only one piece

The repo mirrors `$HOME`, so you can copy individual paths instead:

```bash
cp -a ~/dotfiles/home/.config/hypr ~/.config/
cp -a ~/dotfiles/home/.config/waybar ~/.config/
```

## Saving changes

```bash
cd ~/dotfiles
./backup.sh              # sync, commit and push
./backup.sh --no-push    # sync and commit locally only
```

The script copies from the live system into the repo, refreshes the package
lists, commits with a timestamp and pushes to `origin` when it exists.

## Theming

All Catppuccin colours are generated from one palette by
`home/.config/theme/theme-sync.py`:

```bash
~/.config/theme/theme-sync.py mocha mauve blue --reload
```

It writes the colour files for Hyprland, Waybar, swaync and Rofi, so edit the
palette there instead of the generated files.

## Not backed up (on purpose)

**Secrets — store these in an encrypted archive instead, never here:**

- `~/.config/opencode/service.json` — plaintext service password
- `/etc/playit/playit.toml` — playit.gg agent secret
- Browser profiles (`~/.config/zen`, `~/.config/BraveSoftware`, `~/.mozilla`) — logins, cookies, history. Use browser sync.
- `~/.zsh_history`, `~/.bash_history` — may contain pasted secrets
- KWallet data (`~/.local/share/kwalletd`), `.gnupg`, Discord config
- OBS scene collection — contained a browser-source `RestoreToken`

**Large or re-downloadable:**

- Icon themes in `~/.icons` and `~/.local/share/icons` (~730 MB combined);
  reinstall via AUR (`catppuccin-cursors-mocha`, `bibata-cursor-theme`) or the
  theme repos.
- `~/.config/hypr-backups/` and `~/backups/` — old manual snapshots
- Caches, Steam/Flatpak/Minecraft data, Android Studio / Gradle / Java,
  VS Code data (its `settings.json` was empty), baloo index, Trash

## Notes

- `packages/pkglist.txt` is `pacman -Qqe` (explicit only, 188 packages);
  `packages/aur-list.txt` is `pacman -Qqm` (16 packages).
- `packages/services.txt` lists enabled system services; no Flatpak apps were installed.
- Shell history and `oh-my-zsh` itself are not included — reinstall oh-my-zsh
  and only the `custom/` folder matters (currently empty).

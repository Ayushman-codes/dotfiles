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

```bash
git clone https://github.com/Ayushman-codes/dotfiles.git ~/dotfiles
cd ~/dotfiles

# 1. packages
sudo pacman -S --needed - < packages/pkglist.txt
yay -S --needed - < packages/aur-list.txt

# 2. user configs (existing files are moved to ~/.dotfiles-backup-<timestamp>/)
./install.sh

# 3. system configs (optional, needs sudo)
./install.sh --system
```

Then reboot (or restart SDDM) so Hyprland, SDDM and NVIDIA settings apply.

Preview either step first with `./install.sh --dry-run` / `./install.sh --system --dry-run`.

**Check before rebooting on different hardware:** `system/etc/fstab` (disk UUIDs),
`system/etc/default/grub` (NVIDIA `nvidia_drm.modeset=1`) and
`system/etc/mkinitcpio.conf` (NVIDIA modules + hooks).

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

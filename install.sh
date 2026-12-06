#!/usr/bin/env bash
# Restore this repo onto a machine.
#
#   ./install.sh               copy home configs into $HOME (existing files are
#                              first moved to ~/.dotfiles-backup-<timestamp>/)
#   ./install.sh --system      copy system/ into / (needs sudo)
#   ./install.sh --system --with-fstab
#                              also restore /etc/fstab (only on the same disks!)
#   ./install.sh --dry-run     show what would happen, change nothing
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/entries.sh
source "$REPO_DIR/lib/entries.sh"

MODE="home"
DRY_RUN=0
WITH_FSTAB=0
for arg in "$@"; do
  case "$arg" in
    --system) MODE="system" ;;
    --with-fstab) WITH_FSTAB=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ "$MODE" == "system" ]]; then
  for rel in "${SYSTEM_ENTRIES[@]}"; do
    src="$REPO_DIR/system/$rel"
    [[ -f "$src" ]] || continue

    if [[ "$rel" == "etc/fstab" && $WITH_FSTAB -eq 0 ]]; then
      echo "skipped /etc/fstab (old disk UUIDs; use --with-fstab only on the same disks)"
      continue
    fi

    if (( DRY_RUN )); then
      echo "would install /$rel"
    else
      if [[ -e "/$rel" ]]; then
        sudo cp -a "/$rel" "/$rel.dotfiles-backup"
      fi
      sudo install -Dm644 "$src" "/$rel"
      echo "installed /$rel"
    fi
  done
  echo
  echo "Next: review /etc/default/grub, then run mkinitcpio -P and grub-mkconfig if you use GRUB."
  exit 0
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.dotfiles-backup-$STAMP"

# Top-level ~/.config files that were captured by backup.sh.
while IFS= read -r file; do
  HOME_ENTRIES+=(".config/$(basename -- "$file")")
done < <(find "$REPO_DIR/home/.config" -maxdepth 1 -type f -print 2>/dev/null | sort)

backup_existing() {
  local rel="$1"
  local dst="$HOME/$rel"
  local saved="$BACKUP_DIR/$rel"

  [[ -e "$dst" || -L "$dst" ]] || return 0
  mkdir -p "$(dirname -- "$saved")"
  cp -a "$dst" "$saved"
}

restore_entry() {
  local rel="$1"
  local src="$REPO_DIR/home/$rel"
  local dst="$HOME/$rel"

  [[ -e "$src" ]] || return 0

  if (( DRY_RUN )); then
    echo "would restore $rel"
    return
  fi

  backup_existing "$rel"

  mkdir -p "$(dirname -- "$dst")"
  if [[ -d "$src" ]]; then
    mkdir -p "$dst"
    rsync -a "$src/" "$dst/"
  else
    cp -a "$src" "$dst"
  fi
  echo "restored $rel"
}

for entry in "${HOME_ENTRIES[@]}"; do
  restore_entry "$entry"
done

if (( ! DRY_RUN )); then
  echo
  if [[ -d "$BACKUP_DIR" ]]; then
    echo "Previous files saved in: $BACKUP_DIR"
  fi
  cat <<'EOF'
Next steps:
  sudo pacman -S --needed - < packages/pkglist.txt
  yay -S --needed - < packages/aur-list.txt
  xargs -a packages/flatpak-list.txt flatpak install -y flathub
  ./install.sh --system   # restore /etc files
EOF
fi

#!/usr/bin/env bash
# Copy the live configuration into this repo, refresh package lists,
# then commit (and push, unless --no-push) the result.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/entries.sh
source "$REPO_DIR/lib/entries.sh"

PUSH=1
if [[ "${1:-}" == "--no-push" ]]; then
  PUSH=0
fi

HOST="$(uname -n)"

mkdir -p "$REPO_DIR/home" "$REPO_DIR/system" "$REPO_DIR/packages"

# Pick up every regular file at the top level of ~/.config (kdeglobals,
# starship.toml, mimeapps.list, ...). Directories are curated in entries.sh.
while IFS= read -r file; do
  HOME_ENTRIES+=(".config/$(basename -- "$file")")
done < <(find "$HOME/.config" -maxdepth 1 -type f -print | sort)

copy_home_entry() {
  local rel="$1"
  local src="$HOME/$rel"
  local dst="$REPO_DIR/home/$rel"

  if [[ ! -e "$src" ]]; then
    return
  fi

  mkdir -p "$(dirname -- "$dst")"
  if [[ -d "$src" ]]; then
    mkdir -p "$dst"
    rsync -a --delete --exclude='.git/' --exclude='*.lock' "$src/" "$dst/"
  else
    rsync -a "$src" "$dst"
  fi
  echo "saved   $rel"
}

system_copy() {
  local rel="$1"
  local src="/$rel"
  local dst="$REPO_DIR/system/$rel"

  if [[ ! -r "$src" ]]; then
    echo "skipped /$rel (not readable)"
    return
  fi

  mkdir -p "$(dirname -- "$dst")"
  rsync -a "$src" "$dst"
  echo "saved   /$rel"
}

for entry in "${HOME_ENTRIES[@]}"; do
  copy_home_entry "$entry"
done

for entry in "${SYSTEM_ENTRIES[@]}"; do
  system_copy "$entry"
done

# Rebuild recipe -----------------------------------------------------------
pacman -Qqe | sort > "$REPO_DIR/packages/pkglist.txt"
pacman -Qqm | sort > "$REPO_DIR/packages/aur-list.txt"
echo "saved   packages/pkglist.txt ($(wc -l < "$REPO_DIR/packages/pkglist.txt") explicit packages)"
echo "saved   packages/aur-list.txt ($(wc -l < "$REPO_DIR/packages/aur-list.txt") AUR packages)"

if command -v flatpak >/dev/null 2>&1; then
  flatpak list --app --columns=application 2>/dev/null | sort > "$REPO_DIR/packages/flatpak-list.txt"
  echo "saved   packages/flatpak-list.txt"
fi

systemctl list-unit-files --state=enabled --no-pager 2>/dev/null \
  | awk '$1 ~ /\.(service|socket|timer|target|mount|automount|path|slice|swap|device)$/ { print $1 }' \
  | sort > "$REPO_DIR/packages/services.txt"
echo "saved   packages/services.txt"

# Commit -------------------------------------------------------------------
cd "$REPO_DIR"
if [[ ! -d .git ]]; then
  git init -b main >/dev/null
fi

git add -A
if git diff --cached --quiet; then
  echo "No config changes to commit."
else
  git commit -m "backup: $(date '+%Y-%m-%d %H:%M:%S') on $HOST"
fi

if (( PUSH )); then
  if git remote get-url origin >/dev/null 2>&1; then
    git push
  else
    echo "No 'origin' remote configured yet; commit kept locally."
  fi
fi

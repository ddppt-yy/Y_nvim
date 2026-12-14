#!/usr/bin/env zsh
# Recreate symlinks from this repo to their installed locations.
# Idempotent: a link that already points at the right file is left alone.
# A real file/dir already at the destination is skipped (not overwritten).
# A symlink pointing somewhere else is replaced.

set -euo pipefail

REPO="${${(%):-%x}:A:h}"
HOME_DIR="${HOME}"

# src (inside this repo) -> dst (where the tool reads it)
typeset -a LINKS
LINKS=(
  # neovim: whole repo is the config
  "${REPO}|${HOME_DIR}/.config/nvim"

  # shell
  "${REPO}/.zshrc|${HOME_DIR}/.zshrc"

  # bat
  "${REPO}/script/bat|${HOME_DIR}/.config/bat"
  # theme file lives with yazi; bat's themes dir points at it
  "${REPO}/script/yazi/Catppuccin-macchiato.tmTheme|${REPO}/script/bat/themes/Catppuccin-macchiato.tmTheme"

  # yazi
  "${REPO}/script/yazi|${HOME_DIR}/.config/yazi"

  # lsd
  "${REPO}/script/lsd|${HOME_DIR}/.config/lsd"

  # starship
  "${REPO}/script/starship.toml|${HOME_DIR}/.config/starship.toml"

  # zellij
  "${REPO}/script/zellij|${HOME_DIR}/.config/zellij"

  # tig (installed copy currently goes through ~/.config/nvim; link the file directly)
  "${REPO}/script/tig/.tigrc|${HOME_DIR}/.tigrc"

  # tmux
  "${REPO}/script/tmux/.tmux.conf|${HOME_DIR}/.tmux.conf"
  "${REPO}/script/tmux/tmux_help.sh|${HOME_DIR}/.tmux/tmux_help.sh"
)

link_one() {
  local src="$1" dst="$2"

  if [[ ! -e "$src" && ! -L "$src" ]]; then
    print -u2 "missing source, skip: $src"
    return 1
  fi

  mkdir -p "${dst:h}"

  if [[ -L "$dst" ]]; then
    local cur want
    cur="$(readlink -f "$dst" 2>/dev/null || true)"
    want="$(readlink -f "$src")"
    if [[ "$cur" == "$want" ]]; then
      print "ok   $dst"
      return 0
    fi
    rm "$dst"
  elif [[ -e "$dst" ]]; then
    print -u2 "exists (not a symlink), skip: $dst"
    return 1
  fi

  ln -s "$src" "$dst"
  print "link $dst -> $src"
}

failed=0
for pair in "${LINKS[@]}"; do
  src="${pair%%|*}"
  dst="${pair#*|}"
  link_one "$src" "$dst" || failed=$((failed + 1))
done

if (( failed > 0 )); then
  print -u2 "$failed link(s) not created"
  exit 1
fi

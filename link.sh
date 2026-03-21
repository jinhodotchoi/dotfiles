#!/usr/bin/env bash
# Symlink configs from this repo into $HOME. Backs up existing real files/dirs as *.bak.<timestamp>.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ts() { date +%Y%m%d%H%M%S; }

backup_if_needed() {
  local target="$1"
  if [[ -e "$target" || -L "$target" ]]; then
    if [[ -L "$target" ]]; then
      rm -f "$target"
    else
      mv "$target" "${target}.bak.$(ts)"
    fi
  fi
}

mkdir -p "${HOME}/.config"
backup_if_needed "${HOME}/.config/nvim"
ln -sfn "${ROOT}/nvim/.config/nvim" "${HOME}/.config/nvim"

for f in .zshrc .zprofile .zshenv; do
  backup_if_needed "${HOME}/${f}"
  ln -sfn "${ROOT}/zsh/${f}" "${HOME}/${f}"
done

backup_if_needed "${HOME}/.tmux.conf"
ln -sfn "${ROOT}/tmux/.tmux.conf" "${HOME}/.tmux.conf"

backup_if_needed "${HOME}/.Brewfile"
ln -sfn "${ROOT}/brew/Brewfile" "${HOME}/.Brewfile"

echo "Linked dotfiles from ${ROOT}"

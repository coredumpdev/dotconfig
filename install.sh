#!/usr/bin/env bash
# Config dosyalarını bu repodan yerlerine sembolik link olarak bağlar.
# Yerinde zaten bir dosya varsa silinmez, yanına .yedek-<tarih> adıyla taşınır.
# Kullanım: ./install.sh
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

if [[ "$(uname)" == "Darwin" ]]; then
  GHOSTTY_DIR="$HOME/Library/Application Support/com.mitchellh.ghostty"
else
  GHOSTTY_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"
fi

link() {
  local src="$REPO/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "zaten bağlı: $dst"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mv "$dst" "$dst.yedek-$STAMP"
    echo "yedeklendi: $dst -> $dst.yedek-$STAMP"
  fi
  ln -s "$src" "$dst"
  echo "bağlandı:   $dst -> $src"
}

link nvim                    "$HOME/.config/nvim"
link ghostty/config.ghostty  "$GHOSTTY_DIR/config.ghostty"
link starship/starship.toml  "$HOME/.config/starship.toml"
link zsh/.zshrc              "$HOME/.zshrc"
link zsh/.zshenv             "$HOME/.zshenv"
link zsh/.profile            "$HOME/.profile"
link conda/.condarc          "$HOME/.condarc"

echo "Bitti. Yeni bir terminal aç; Neovim ilk açılışta eklentileri kendisi kurar."

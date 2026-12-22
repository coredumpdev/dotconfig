# dotconfig

macOS terminal ve editör ayarlarım: Ghostty, zsh + Starship, Neovim.

| Klasör | Ne | Nereye bağlanır |
|---|---|---|
| `ghostty/` | Ghostty terminal (Catppuccin, JetBrainsMono Nerd Font, Quick Terminal, split kısayolları) | `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty` |
| `zsh/` | `.zshrc` (geçmiş, fzf, zoxide, eza/bat alias'ları, conda, Java), `.zshenv`, `.profile` | `~/` |
| `starship/` | Starship prompt (Catppuccin Mocha) | `~/.config/starship.toml` |
| `conda/` | `.condarc` | `~/` |
| `nvim/` | Neovim (lazy.nvim; LSP, format, debug; Rust, C/C++, Go, Java, Python, TS/JS; `.ipynb` notebook) | `~/.config/nvim` |

## Kurulum

```bash
git clone https://github.com/coredumpdev/dotconfig.git ~/dotconfig
cd ~/dotconfig && ./install.sh
```

`install.sh` her dosyayı yerine sembolik link olarak bağlar. Yerinde eski bir dosya varsa silmez, `.yedek-<tarih>` adıyla yanına taşır.

### Gereken programlar

```bash
brew install neovim starship zoxide fzf fd eza bat ripgrep \
  zsh-autosuggestions zsh-syntax-highlighting tree-sitter-cli openjdk jdtls
brew install --cask ghostty font-jetbrains-mono-nerd-font
```

- `.zshenv` ve `.profile` Rust'ın `~/.cargo/env` dosyasını yükler: [rustup](https://rustup.rs) kurulu olmalı.
- `.zshrc` conda'yı `~/.config/miniconda3` içinde arar.
- Neovim ilk açılışta eklentileri, Mason da dil sunucularını ve formatlayıcıları kendisi kurar.

## Neovim kısayolları

Leader tuşu `Space`. Tüm kısayollar Neovim içinde `Space ?` (veya `:Kisayollar`) ile açılan ekranda.

#!/usr/bin/env bash
set -e
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

symlink() {
  local src="$DOTFILES/$1"
  local dst="$HOME/$2"
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  echo "  linked $dst -> $src"
}
echo "Installing dotfiles..."

symlink "zsh/zshrc" ".zshrc"
symlink "zsh/zprofile" ".zprofile"
symlink "zsh/p10k.zsh" ".p10k.zsh"
symlink "git/gitconfig" ".gitconfig"
if [ ! -d "$HOME/.nvim" ]; then
  git clone git@github.com:dhirajbasukala/.nvim.git "$HOME/.nvim"
fi
ln -sfn "$HOME/.nvim" "$HOME/.config/nvim"
echo "  linked $HOME/.config/nvim -> $HOME/.nvim"
if [ "$(uname)" = "Darwin" ]; then
  symlink "aerospace/aerospace.toml" ".aerospace.toml"
fi
symlink "lazygit/config.yml" ".config/lazygit/config.yml"
symlink "htop/htoprc" ".config/htop/htoprc"
symlink "pgcli/config" ".config/pgcli/config"

# workmux: global config (public, here).
symlink "workmux/config.yaml" ".config/workmux/config.yaml"

# workmux per-project overrides are work-specific, so they live in the private
# ~/dotfiles-private repo: workmux/projects/<repo>.yaml -> ~/work/<repo>/.workmux.yaml.
# Skipped if that repo isn't cloned; repos not cloned yet are skipped too —
# re-run install.sh after cloning them.
PRIVATE="${DOTFILES_PRIVATE:-$HOME/dotfiles-private}"
if [ -d "$PRIVATE/workmux/projects" ]; then
  for f in "$PRIVATE"/workmux/projects/*.yaml; do
    [ -e "$f" ] || continue
    repo="$(basename "$f" .yaml)"
    if [ -d "$HOME/work/$repo" ]; then
      ln -sfn "$f" "$HOME/work/$repo/.workmux.yaml"
      echo "  linked $HOME/work/$repo/.workmux.yaml -> $f"
    else
      echo "  skipped workmux config for $repo (~/work/$repo not found)"
    fi
  done
else
  echo "  skipped workmux project configs ($PRIVATE not found)"
fi

echo "DONE."

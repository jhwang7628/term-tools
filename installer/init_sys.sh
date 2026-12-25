#!/bin/bash
set -eu

if [[ $# -gt 1 || ( $# -eq 1 && $1 != --terminals-only ) ]]; then
    echo "Usage: $0 [--terminals-only]" >&2
    exit 2
fi

: "${HOME:?Set HOME before installing dotfiles}"
ROOT_DIR=$(CDPATH= cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
backup_dir=

# Keep one backup tree per run, using the same relative paths as config/.
link_config() {
    local src="$ROOT_DIR/config/$1" dest="$2"
    if [[ ! -e "$src" ]]; then
        echo "Missing config: $src" >&2
        exit 1
    fi
    # The file or its parent directory may already point into the repo.
    if [[ "$dest" -ef "$src" ]]; then
        return 0
    fi

    mkdir -p "$(dirname "$dest")"
    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ -z "$backup_dir" ]]; then
            mkdir -p "$ROOT_DIR/dotfiles_old"
            backup_dir=$(mktemp -d "$ROOT_DIR/dotfiles_old/$(date +%Y%m%d-%H%M%S).XXXXXX")
            echo "Backing up existing configs to $backup_dir"
        fi
        mkdir -p "$(dirname "$backup_dir/$1")"
        mv "$dest" "$backup_dir/$1"
    fi

    echo "Linking $dest -> $src"
    ln -s "$src" "$dest"
}

# cmux also reads Ghostty's theme and font settings. Keep application state local.
link_config cmux/cmux.json "$HOME/.config/cmux/cmux.json"
link_config ghostty/config "$config_home/ghostty/config"
link_config herdr/config.toml "$config_home/herdr/config.toml"

if [[ ${1:-} == --terminals-only ]]; then
    exit 0
fi

for file in .alias .pythonstartup .vim startup.m .tmux.conf .vimrc .bashrc .gitignore_global .zshrc; do
    link_config "$file" "$HOME/$file"
done

# Leave an existing mpv directory in place.
if [[ ! -e "$HOME/.config/mpv" ]]; then
    link_config mpv "$HOME/.config/mpv"
fi

if [[ ! -f "$HOME/.vim/bundle/Vundle.vim/autoload/vundle.vim" ]]; then
    . "$ROOT_DIR/installer/install_vim_plugins.sh"
fi

#!/usr/bin/env bash
# Links this repo to ~/.vim (Vim reads ~/.vim/vimrc on its own) and fetches the
# plugins. Any existing ~/.vim or ~/.vimrc is renamed, never deleted.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
stamp="$(date +%Y%m%d%H%M%S)"

backup() {
    if [ -e "$1" ] || [ -L "$1" ]; then
        mv "$1" "$1.backup-$stamp"
        echo "Moved $1 to $1.backup-$stamp"
    fi
}

# plugin <GitHub repo> <release tag>
plugin() {
    local dir="$repo/pack/plugins/start/${1#*/}"
    rm -rf "$dir"
    git -c advice.detachedHead=false clone -q --depth 1 --branch "$2" "https://github.com/$1" "$dir"
    echo "Installed $1 $2"
}

plugin preservim/nerdtree 7.1.3
plugin preservim/tagbar v3.1.1
plugin ctrlpvim/ctrlp.vim 1.81
vim -Nu NONE -es -c "set packpath=$repo" -c 'packloadall' -c 'helptags ALL' -c 'qall!' </dev/null || true

# A ~/.vimrc would take precedence over ~/.vim/vimrc
backup "$HOME/.vimrc"
if [ "$(cd "$HOME/.vim" 2>/dev/null && pwd -P)" != "$repo" ]; then
    backup "$HOME/.vim"
    ln -s "$repo" "$HOME/.vim"
fi

# The outline pane needs Universal Ctags
if [ "$(uname)" = Darwin ] && command -v brew >/dev/null; then
    brew list universal-ctags >/dev/null 2>&1 || brew install universal-ctags
elif ! ctags --version 2>/dev/null | grep -q 'Universal Ctags'; then
    echo "Install universal-ctags with your package manager to get the outline pane."
fi

echo "Done. Run 'vim' inside any repository."

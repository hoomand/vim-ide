# vim-ide

A small Vim setup for reading and moving around a repository: coloured code in
the middle, files on the left, an outline of the current file on the right.

Originally based on [xmementoit/vim-ide](https://github.com/xmementoit/vim-ide)
by Damian Ziobro.

## Install

    ./install.sh

This links the repo to `~/.vim`, fetches the plugins and, on macOS, installs
`universal-ctags` with Homebrew. An existing `~/.vim` or `~/.vimrc` is renamed
to a backup. Keep the repo where it is afterwards, since `~/.vim` points to it.

## Keys

| Key | Action |
| --- | --- |
| `,m` | Toggle the file tree (left) |
| `,f` | Show the current file in the tree |
| `,l` | Toggle the outline (right) |
| `Ctrl-p` | Find a file by name |
| `Ctrl-h/j/k/l` | Move between panes |
| `Tab` / `Shift-Tab` | Next / previous open file |
| `;` | Same as `:` |
| `,space` | Clear search highlighting |
| `,W` | Strip trailing whitespace |
| `,ev` | Edit the vimrc |

In the tree, `Enter` opens a file, `s` opens it in a vertical split and `?`
shows help. The outline opens by itself only when the terminal is at least 120
columns wide.

## Plugins

Cloned by `install.sh` into `pack/plugins/start` (git-ignored) and loaded by Vim's
built-in package support:

- [NERDTree](https://github.com/preservim/nerdtree): file tree
- [Tagbar](https://github.com/preservim/tagbar): outline
- [CtrlP](https://github.com/ctrlpvim/ctrlp.vim): file finder

To update one, change its version in `install.sh` and run the script again.

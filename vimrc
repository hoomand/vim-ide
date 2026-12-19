" Small Vim setup: syntax colours, file tree on the left, code outline on the
" right. Plugins live in pack/plugins/start and are loaded by Vim itself.

set encoding=utf-8
scriptencoding utf-8
filetype plugin indent on
syntax on
let mapleader = ','

" ---------- Look ----------
set background=dark
colorscheme badwolf
set number
set cursorline
set colorcolumn=80
set nowrap
set scrolloff=3
set title
set showcmd
set laststatus=2
set statusline=%f\ %m%r%h%w%=%y\ %l:%c\ %p%%
set listchars=tab:▸\ ,eol:¬

" ---------- Editing ----------
set tabstop=4 shiftwidth=4 softtabstop=4 expandtab
set backspace=indent,eol,start
set hidden
set mouse=a
set visualbell
set updatetime=500          " keeps the outline in step with the cursor
set history=1000
set nobackup noswapfile
set clipboard=unnamed       " yank/paste through the system clipboard
if has('unnamedplus')
    set clipboard=unnamedplus
endif

" Keep undo history between sessions, outside this repo
let s:undodir = expand('~/.local/state/vim/undo')
if !isdirectory(s:undodir)
    call mkdir(s:undodir, 'p', 0700)
endif
let &undodir = s:undodir
set undofile

" ---------- Search and completion ----------
set ignorecase smartcase incsearch hlsearch showmatch
set wildmenu
set wildmode=list:longest
set wildignore+=*.o,*.pyc,*.class,*.sw?,.DS_Store
set wildignore+=*/.git/*,*/node_modules/*,*/__pycache__/*,*/.venv/*

" ---------- Keys ----------
nnoremap ; :
vnoremap ; :
nnoremap <silent> <leader><space> :nohlsearch<CR>

" Move between panes
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Cycle through open files
nnoremap <silent> <Tab> :bnext<CR>
nnoremap <silent> <S-Tab> :bprevious<CR>

" Strip trailing whitespace
nnoremap <silent> <leader>W :keeppatterns %s/\s\+$//e<CR>
nnoremap <silent> <leader>ev :edit $MYVIMRC<CR>

" ---------- Left pane: files (NERDTree) ----------
let g:NERDTreeShowHidden = 1
let g:NERDTreeIgnore = ['\~$', '\.pyc$', '^__pycache__$', '^\.git$', '^\.DS_Store$']
nnoremap <silent> <leader>m :NERDTreeToggle<CR>
nnoremap <silent> <leader>f :NERDTreeFind<CR>

" ---------- Right pane: outline (Tagbar) ----------
" Tagbar needs Universal Ctags; the ctags that ships with macOS won't do.
function! s:FindCtags() abort
    for l:bin in ['/opt/homebrew/bin/ctags', '/usr/local/bin/ctags', 'ctags']
        if executable(l:bin) && system(l:bin . ' --version') =~# 'Universal Ctags'
            return l:bin
        endif
    endfor
    return ''
endfunction

let g:tagbar_ctags_bin = s:FindCtags()
let s:has_outline = !empty(g:tagbar_ctags_bin)
if s:has_outline
    let g:tagbar_sort = 0
    nnoremap <silent> <leader>l :TagbarToggle<CR>
else
    let g:loaded_tagbar = 1
    nnoremap <leader>l :echo 'The outline pane needs universal-ctags'<CR>
endif

" ---------- Jump to a file by name (CtrlP) ----------
let g:ctrlp_map = '<C-p>'
let g:ctrlp_working_path_mode = 'ra'
let g:ctrlp_show_hidden = 1
" In a git repo, let git list the files so .gitignore is respected
let g:ctrlp_user_command = ['.git', 'cd %s && git ls-files -co --exclude-standard']

" ---------- Startup and exit ----------
function! s:OpenPanes() abort
    if &diff || exists('s:from_stdin') || &filetype =~# '^git'
        return
    endif
    if argc() == 1 && isdirectory(argv(0))
        " `vim some/dir`: browse that directory, with an empty window beside it
        let l:dir = fnamemodify(argv(0), ':p')
        enew
        execute 'cd' fnameescape(l:dir)
    endif
    NERDTree
    wincmd p
    if s:has_outline && &columns >= 120
        TagbarOpen
    endif
endfunction

function! s:OnlyPanesLeft() abort
    for l:win in range(1, winnr('$'))
        if index(['nerdtree', 'tagbar'], getbufvar(winbufnr(l:win), '&filetype')) < 0
            return 0
        endif
    endfor
    return tabpagenr('$') == 1
endfunction

function! s:QuitIfOnlyPanes(timer) abort
    if s:OnlyPanesLeft()
        confirm qall
    endif
endfunction

augroup vimrc
    autocmd!
    autocmd StdinReadPre * let s:from_stdin = 1
    autocmd VimEnter * ++nested call s:OpenPanes()
    " Closing the last file closes Vim, rather than leaving just the panes
    autocmd WinEnter * if s:OnlyPanesLeft() | call timer_start(0, function('s:QuitIfOnlyPanes')) | endif
    autocmd VimResized * wincmd =
    " Reopen files at the last cursor position
    autocmd BufReadPost * if line("'\"") > 0 && line("'\"") <= line('$') && &filetype !~# '^git' | execute 'normal! g`"zz' | endif
augroup END

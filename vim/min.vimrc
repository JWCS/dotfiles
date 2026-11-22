" .dotfiles/.vimrc.min

"" Vim file management
" Set to autoread when a file is changed from the outside
set autoread
set history=500 " Limit history
let $LANG='en'
set langmenu=en
set encoding=utf8
set ffs=unix,dos,mac
" No annoying sound on errors
set noerrorbells
set novisualbell
set nobackup
set nowb
set noswapfile
" Correct coloring base
set t_Co=256
set background=dark
" Enable filetype plugins
filetype plugin indent on

"" Vim interaction management
" leader is ' ', escape insert mode is jj
let mapleader = " "
inoremap jj <ESC>
"inoremap hh <ESC>
"inoremap bb <ESC>
"inoremap BB <ESC>
"inoremap ww <ESC>
"inoremap WW <ESC>
"set mouse=a " Full mouse support?
" wildmenu
set wildmenu
set wildmode=longest:full,full " Alt: 'longest:list,full', idk yet
" Ignore compiled files
set wildignore=*.o,*~,*.pyc,*/.git/*,*/.hg/*,*/.svn/*,*/.DS_Store

" Configure backspace so it acts as it should act
set backspace=eol,start,indent
set whichwrap+=<,>,h,l

" Searching
set ignorecase
set smartcase
set hlsearch " Highlight search, " Disable highlight when <leader>[Enter] is pressed
map <silent> <leader><cr> :noh<cr>
set incsearch " To make search act as in modern browsers
set lazyredraw " Don't redraw while executing macros (good perf config)
set magic " Allows regex
" Lines
set nu
set rnu
" Toggle (line numbers in) gutter
nnoremap <silent> <leader>n :set relativenumber! number!<cr>
" Uncertain if like
highlight LineNR ctermfg=LightRed
set so=7 " Set # lines buffer to cursor for j/k moving
set cmdheight=2 " Height of cmd bar
set hid " A buffer becomes hidden when it is abandoned, idk yet
set showcmd " Shows last cmd in bot right, ex leader!
" Columns
set ruler " Uncertain if like
"set foldcolumn=1 " Add a bit of extra margin to the left
"set colorcolumn=110 " How far to show 'too far'
highlight ColorColumn ctermbg=darkgray

"" Vim intra-file management
set showmatch " Show matching brackets when cursor is over
set mat=2 " How many tenths of sec to blink on matching brackets
" Text editing
set ts=2 sts=2 sw=2 " tabstop, shifttabwidth, shiftwidth
set smarttab expandtab
set ai si " autoindent, smartindent
set wrap " Wrap lines
syntax enable " Enable syntax highlighting
" Linebreak on 500 char
set lbr
set tw=500
" Folding
set foldmethod=syntax
set foldlevel=2

colorscheme desert
" koehler ?

" Redraw
map <silent> <leader>l :redraw!<cr>
" Reload vimrc
nnoremap <leader>s :source $MYVIMRC<CR>
" Reload :e :edit :e! (discard), set autoread?

"" Convenience functions
" Move between windows with control+h/j/k/l
map <C-j> <C-W>j
map <C-k> <C-W>k
map <C-h> <C-W>h
map <C-l> <C-W>l

xnoremap p "_dP

" Insert single character: here, end
nnoremap <Leader>i i_<Esc>r
nnoremap <Leader>e i<Right>_<Esc>r

"" Vim file management augroup
" Strip trailing whitespace from file!
fun! <SID>StripTrailingWhiteSpaces()
	let l = line(".")
	let c = col(".")
	%s/\s\+$//e
	call cursor(l, c)
endfun

augroup vimrc
autocmd!
autocmd BufWritePre * :call <SID>StripTrailingWhiteSpaces()
" Replaced with farmergreg/vim-lastplace
" Return to last edit position when opening files (You want this!)
"autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
augroup END

" Auto-toggle 'paste/nopaste' mode
" https://stackoverflow.com/a/38258720/
" https://coderwall.com/p/if9mda/automatically-set-paste-mode-in-vim-when-pasting-in-insert-mode
" Wait, should already be enabled tmux & vim??
" . Note: OK, per ^^, no longer need WrapForTmux, tmux does the wrapping
" . Not sure why still need this in vim; vim/nvim had support for a while?
" . . OH! only if TERM is xterm*, not gnome; currently set screen-256color ; try to update TERM
fun! XTermPasteBegin()
  set pastetoggle=<Esc>[201~
  set paste
  return ""
endfun

let &t_SI .= "\<Esc>[?2004h"
let &t_EI .= "\<Esc>[?2004l"

inoremap <special> <expr> <Esc>[200~ XTermPasteBegin()


"" Some lang-specif settings
fun! DockerfileFoldExpr(lnum)
  let content = getline(a:lnum)
  if content =~ '^\s*$' | return '-1' | endif " Blanks
  if content =~ '^FROM' | return '0' | endif " FROM
  if content =~ '^##' | return '0' | endif " Comment
  if content =~ '^#' | return '1' | endif " Comment
  if content =~ '^\u+' | return '>1' | endif " ALLCAP Directive
  "if content =~ '^\s\+\S' | return '3' | endif " Indent
  return '2' " Normal sections
endfun

augroup filetype_settings
au!
au FileType make        setl noet ts=8 sw=8 sts=0

au BufRead,BufNewFile,BufReadPost .gitconfig.* setfiletype gitconfig
au FileType gitconfig   setl noet ts=8 sw=8 sts=0

au Filetype python      setl foldmethod=indent foldnestmax=2

au Filetype sh setl ts=2 sw=2 sts=2 foldmethod=indent foldlevel=2
if !(empty($VRC_LANG_SH))
  au Filetype sh nnoremap <silent> <leader>c :ShellCheck! -x<cr><cr>
  " :if !empty(filter(getwininfo(), 'v:val.quickfix')) | cclose | endif
endif
if !(empty($VRC_FEAT_TP_STD))
  au Filetype sh nmap <silent> <leader>' ysiW"
endif

au FileType dockerfile setl ts=2 sw=2 sts=2 foldmethod=expr foldlevel=2
  \ foldexpr=DockerfileFoldExpr(v:lnum)

augroup END


"" Clipboard over ssh/mosh: OSC 52 fallback after wayland/x11 (vim 9.1+ osc52 package)
if exists('+clipmethod') && !has('gui_running')
  let g:osc52_force_avail = 1   " tmux's DA1 reply hides the outer terminal's OSC 52 support
  let g:osc52_disable_paste = 1 " mosh can't relay OSC 52 reads; paste with the terminal instead
  silent! packadd osc52
  set clipmethod+=osc52
endif

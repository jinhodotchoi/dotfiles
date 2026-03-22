" the prefix to use for leader commands
let g:mapleader="<space>"

" Use vim-plug to manage your plugins:
" https://github.com/junegunn/vim-plug
call plug#begin('~/.vim/vendor')

" Conquer Of Completion 자동완성 플러그인
Plug 'neoclide/coc.nvim', {'branch': 'release'}

" nvim-treesitter 구문 파싱 하이라이팅
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}

" Tagbar 코드 뷰어 창
Plug 'preservim/tagbar'

" nvim-tree 파일 탐색기
Plug 'nvim-tree/nvim-tree.lua'
Plug 'nvim-tree/nvim-web-devicons'

" Dracula 컬러스킴
Plug 'dracula/vim', { 'as': 'dracula' }

" 하단에 다양한 상태(몇 번째 줄, 인코딩, etc.)를 
" 표시하는 상태바 추가
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'

" CScope 플러그인
Plug 'ronakg/quickr-cscope.vim'

" CtrlP 파일 탐색 플러그인
Plug 'ctrlpvim/ctrlp.vim'

" Git blame 플러그인
Plug 'APZelos/blamer.nvim'

" GitHub Copilot (run :Copilot setup after :PlugInstall to sign in)
Plug 'github/copilot.vim'

" Must be set before plug#end() so copilot does not steal <Tab> by default
let g:copilot_no_tab_map = v:true

call plug#end()

" Global status line (Neovim): one bar for the whole UI, not one per split
lua vim.o.laststatus = 3

""""
"
" custom
" 
""""
set nocompatible " be iMproved, required

set encoding=utf-8
set fileencoding=utf-8

set nobackup
set nowritebackup

" Numbers
set number relativenumber
set numberwidth=4
augroup numbertoggle
  autocmd!
  autocmd BufEnter,FocusGained,InsertLeave * if index(['minimap', 'NvimTree'], &ft) < 0 | set relativenumber
  autocmd BufLeave,FocusLost,InsertEnter   * set norelativenumber
augroup end

set ruler
set noswapfile
set nobackup
set nowritebackup
set incsearch
set autowrite
set autoread
set termguicolors
set mouse=a

" Font: D2CodingLigature Nerd Font (icons / ligatures)
" - Neovide / MacVim: set below. Terminal nvim: set the same font in iTerm2, Kitty, etc.
if has("gui_running")
  set guifont=D2CodingLigature\ Nerd\ Font:h13
endif
lua << EOF
if vim.g.neovide then
  vim.o.guifont = "D2CodingLigature Nerd Font:h13"
end
EOF

" Indentation
set cindent
set autoindent
set smartindent

" Tabs
set tabstop=2
set shiftwidth=2
set backspace=2
set expandtab
set shiftround

set list
set listchars=space:·,tab:→\ ,trail:~,extends:>,precedes:<

set splitbelow
set splitright

set t_Co=256
set t_ut=

" Dracula theme
colorscheme dracula
let g:airline_theme='dracula'
" Do not show coc.nvim status messages (e.g. indexing, watchman) in the statusline
let g:airline#extensions#coc#show_coc_status = 0

" Top tab bar: one tab per buffer, file name as title, close affordance (Neovim tablineat)
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tabline#formatter = 'unique_tail'
let g:airline#extensions#tabline#show_buffers = 1
let g:airline#extensions#tabline#show_tab_type = 0
let g:airline#extensions#tabline#show_close_button = 1
let g:airline#extensions#tabline#close_symbol = '×'
" Hide file-tree side panel from the tab list (nvim-tree buffer names contain NvimTree)
let g:airline#extensions#tabline#ignore_bufadd_pat =
      \ get(g:, 'airline#extensions#tabline#ignore_bufadd_pat', '!|defx|gundo|nerd_tree|startify|tagbar|term://|undotree|vimfiler') . '|NvimTree'

augroup one_global_statusline
  autocmd!
  " Some plugins reset laststatus=2; keep a single shared statusline
  autocmd VimEnter,ColorScheme * lua vim.o.laststatus = 3
augroup END

" File name bar at top of each window (Neovim 0.8+)
lua << EOF
if vim.fn.has("nvim-0.8") == 1 then
  vim.opt.winbar = " %{expand('%:t')==''?'[No Name]':expand('%:t')}%m"
end
EOF

lua << EOF
require("nvim-treesitter.configs").setup({
  ensure_installed = {
    "tsx",
    "typescript",
    "javascript",
    "jsdoc",
    "json",
    "html",
    "css",
    "lua",
    "vim",
    "vimdoc",
  },
  sync_install = false,
  auto_install = true,
  highlight = {
    enable = true,
    -- avoid fighting TSX/JSX regex syntax
    additional_vim_regex_highlighting = false,
  },
  indent = {
    enable = true,
  },
})
EOF

augroup HighlightKeywords
  autocmd!
  autocmd Syntax * call matchadd('Todo', '\<TODO\>')
  autocmd Syntax * call matchadd('Todo', '\<FIXME\>')
  autocmd Syntax * call matchadd('Todo', '\<NOTE\>')
  autocmd Syntax * call matchadd('Todo', '\<HACK\>')
  autocmd Syntax * call matchadd('Todo', '\<BUG\>')
  autocmd Syntax * call matchadd('Todo', '\<XXX\>')
augroup end

cabbrev ㅈ w
cabbrev ㅂ q
cabbrev ㅈㅂ wq

set clipboard^=unnamed,unnamedplus

" show documentation using `gh`
function! s:show_documentation()
  if (index(['vim','help'], &filetype) >= 0)
    execute 'h '.expand('<cword>')
  elseif (coc#rpc#ready())
    call CocActionAsync('doHover')
  else
    execute '!' . &keywordprg . " " . expand('<cword>')
  endif
endfunction

nnoremap <silent> gh :call <SID>show_documentation()<CR>

" Use `[g` and `]g` to navigate diagnostics
" Use `:CocDiagnostics` to get all diagnostics of current buffer in location list.
nmap <silent> [g <Plug>(coc-diagnostic-prev)
nmap <silent> ]g <Plug>(coc-diagnostic-next)

" GoTo code navigation — check provider first (avoids "language server doesn't support it")
function! s:CocJumpDefinition() abort
  if !get(g:, 'coc_service_initialized', 0) || !coc#rpc#ready()
    echohl WarningMsg | echo 'coc is not running. Try :CocStart or :CocInfo' | echohl None
    return
  endif
  try
    if CocHasProvider('definition')
      call CocActionAsync('jumpDefinition')
      return
    endif
    if CocHasProvider('declaration')
      call CocActionAsync('jumpDeclaration')
      return
    endif
  catch /^.*/
    echohl WarningMsg | echo v:exception | echohl None
    return
  endtry
  if !empty(taglist(expand('<cword>')))
    silent! execute 'normal! \<C-]>'
  else
    echohl WarningMsg
    echo 'No definition provider for this filetype. For JS/TS/TSX: :CocInstall coc-tsserver then :CocRestart. Open Neovim from the project root (folder with package.json / tsconfig.json).'
    echohl None
  endif
endfunction

nmap <silent> gd :call <SID>CocJumpDefinition()<CR>
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)

" coc-snippets
" Use <C-l> for trigger snippet expand.
imap <C-l> <Plug>(coc-snippets-expand)
" Use <C-j> for select text for visual placeholder of snippet.
vmap <C-j> <Plug>(coc-snippets-select)
" Use <C-j> for jump to next placeholder, it's default of coc.nvim
" let g:coc_snippet_next = '<c-j>'
let g:coc_snippet_next = '<C-j>'
" Use <C-k> for jump to previous placeholder, it's default of coc.nvim
let g:coc_snippet_prev = '<C-k>'
" Use <C-j> for both expand and jump (make expand higher priority.)
imap <C-j> <Plug>(coc-snippets-expand-jump)
" Use <leader>x for convert visual selected code to snippet
xmap <leader>x  <Plug>(coc-convert-snippet)

function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1] =~# '\s'
endfunction

" When Copilot has no inline suggestion, Tab behaves normally (indent) unless
" the CoC menu or a snippet placeholder needs it.
function! s:CopilotTabFallback() abort
  if pumvisible()
    return "\<C-n>"
  endif
  if coc#expandableOrJumpable()
    return "\<C-r>=coc#rpc#request('doKeymap', ['snippets-expand-jump',''])\<CR>"
  endif
  return "\<Tab>"
endfunction

" Tab: accept Copilot ghost text when present; else snippet / popup / real Tab
inoremap <silent><script><expr> <TAB> copilot#Accept(function('s:CopilotTabFallback'))
inoremap <expr><S-TAB> pumvisible() ? "\<C-p>" : "\<C-h>"
" Make <CR> auto-select the first completion item and notify coc.nvim to
" format on enter, <cr> could be remapped by other vim plugin
inoremap <silent><expr> <cr> pumvisible() ? coc#_select_confirm() :
      \ "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"

" nvim-tree (D2CodingLigature Nerd Font for devicons)
lua << EOF
local ok, devicons = pcall(require, "nvim-web-devicons")
if ok then
  devicons.setup({ default = true })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "NvimTree",
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.list = false
  end,
})

require("nvim-tree").setup({
  view = {
    side = "left",
    width = 30,
    number = false,
    relativenumber = false,
    signcolumn = "yes",
  },
  actions = {
    open_file = {
      window_picker = {
        enable = false,
      },
    },
  },
  renderer = {
    icons = {
      webdev_colors = true,
      show = {
        git = true,
        file = true,
        folder = true,
        folder_arrow = true,
      },
    },
  },
  filters = {
    dotfiles = false,
  },
  git = {
    enable = true,
  },
})
EOF

nmap <F8> <Cmd>NvimTreeToggle<Bar>call timer_start(10, function('s:IdeLayoutTimer'))<CR>
nmap <F9> <Cmd>TagbarToggle<Bar>call timer_start(10, function('s:IdeLayoutTimer'))<CR>
" Far right of the whole editor (not relative to current window like rightbelow)
let g:tagbar_position = 'botright vertical'
let g:tagbar_width = 30
" Zoom (x): never grow to full width — keep same fixed column count
let g:tagbar_zoomwidth = g:tagbar_width

function! s:TagbarEnforceFixedWidth() abort
  let prev = winnr()
  for w in range(1, winnr('$'))
    if getwinvar(w, '&filetype') ==# 'tagbar'
      execute w . 'wincmd w'
      setlocal winfixwidth
      execute 'vertical resize' g:tagbar_width
    endif
  endfor
  execute prev . 'wincmd w'
endfunction

augroup tagbar_fixed_width
  autocmd!
  autocmd WinEnter,VimResized * call s:TagbarEnforceFixedWidth()
  if has('nvim-0.9')
    autocmd WinResized * call s:TagbarEnforceFixedWidth()
  endif
augroup END
" Do not close Tagbar when you jump to a tag / leave the panel (stay visible while editing)
let g:tagbar_autoclose = 0
augroup tagbar_stay_open
  autocmd!
  autocmd BufEnter *
        \ if &filetype !=# 'tagbar' && &filetype !=# 'NvimTree' && &buftype !=# 'quickfix'
        \ |   silent! call tagbar#OpenWindow()
        \ |   call timer_start(10, function('s:IdeLayoutTimer'))
        \ | endif
augroup END

let s:ide_layout_ts = 0
function! s:IdeLayoutTimer(timer) abort
  call s:IdeLayoutThreeColumns()
endfunction

function! s:IdeLayoutThreeColumns() abort
  let has_tree = 0
  let has_tag = 0
  for w in range(1, winnr('$'))
    let ft = getwinvar(w, '&filetype')
    if ft ==# 'NvimTree' | let has_tree = 1 | endif
    if ft ==# 'tagbar' | let has_tag = 1 | endif
  endfor
  if !has_tree || !has_tag | return | endif
  let prev = winnr()
  let now = reltimefloat(reltime())
  if now - s:ide_layout_ts < 0.15 | return | endif
  let s:ide_layout_ts = now
  for w in range(1, winnr('$'))
    if getwinvar(w, '&filetype') ==# 'NvimTree'
      execute w . 'wincmd w'
      wincmd H
      vertical resize 30
      setlocal winfixwidth
      break
    endif
  endfor
  for w in range(1, winnr('$'))
    if getwinvar(w, '&filetype') ==# 'tagbar'
      execute w . 'wincmd w'
      wincmd L
      execute 'vertical resize' g:tagbar_width
      setlocal winfixwidth
      break
    endif
  endfor
  try
    execute prev . 'wincmd w'
  catch /^Vim\%((\a\+)\)\=:E\d\+:/
  endtry
endfunction

" Tagbar needs Universal Ctags, not BSD ctags from Xcode CLT:
"   brew install universal-ctags
if executable('/opt/homebrew/bin/ctags')
  let g:tagbar_ctags_bin = '/opt/homebrew/bin/ctags'
elseif executable('/usr/local/bin/ctags')
  let g:tagbar_ctags_bin = '/usr/local/bin/ctags'
endif

" No project `tags` file on disk — Tagbar runs ctags in-process only.

nmap <leader>e :NvimTreeToggle<CR>

" :bd closes the *window* when it was the only one showing that buffer — splits
" (NvimTree | code | Tagbar) collapse and the tree looks like it "closed".
" Jump to another buffer in the *same* window, then delete the old buffer #.
function! s:CloseBufferKeepWindow() abort
  let cur = bufnr('%')
  if !empty(getbufvar(cur, '&buftype')) || index(['NvimTree', 'tagbar'], &filetype) >= 0
    silent! execute 'bdelete' cur
    return
  endif
  if !buflisted(cur)
    silent! execute 'bdelete' cur
    return
  endif
  let alt = bufnr('#')
  let alt_ok = alt > 0 && buflisted(alt) && alt != cur
        \ && empty(getbufvar(alt, '&buftype'))
        \ && index(['NvimTree', 'tagbar'], getbufvar(alt, '&filetype')) < 0
  if alt_ok
    execute 'buffer' alt
    execute 'bdelete' cur
    return
  endif
  let prev = bufnr('%')
  bprevious
  if bufnr('%') != prev
    execute 'bdelete' prev
    return
  endif
  execute 'bdelete' cur
endfunction

nnoremap <C-h> <C-w>h
nnoremap <C-l> <C-w>l
nnoremap <silent> <S-h> :call <SID>CloseBufferKeepWindow()<CR>

" CoC extensions: prettier & eslint
let g:coc_global_extensions = [
      \ 'coc-json',
      \ 'coc-tsserver',
      \ 'coc-prettier',
      \ 'coc-eslint',
      \ 'coc-snippets',
      \ 'coc-html',
      \ 'coc-css',
      \ ]

" Prettier: format on save is set in coc-settings.json; this forces format without saving
command! -nargs=0 Prettier :CocCommand prettier.forceFormatDocument
nmap <leader>f :Prettier<CR>

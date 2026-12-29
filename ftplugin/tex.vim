" VimTeX - LaTeX plugin for Vim
"
" Maintainer: Karl Yngve Lervåg
" Email:      karl.yngve@gmail.com
"

if !get(g:, 'vimtex_enabled', 1)
  finish
endif

if exists('b:did_ftplugin')
  finish
endif
let b:did_ftplugin = 1

if !(!get(g:, 'vimtex_version_check', 1)
      \ || has('nvim-0.12.4')
      \ || has('patch-9.2.0'))
  echoerr 'Error: VimTeX does not support your version of Vim'
  echom 'Please update to Vim 9.2 or neovim 0.12.4 or later!'
  echom 'For more info, please see :h vimtex_version_check'
  finish
endif

let b:undo_ftplugin = (exists('b:undo_ftplugin') ? b:undo_ftplugin . '|' : '')
      \ . "call vimtex#undo_ftplugin('tex')"

" The FileType event is also triggered when the filetype is set to the same
" value, e.g. on :edit. VimTeX is then kept as is, see vimtex#undo_ftplugin().
if exists('b:vimtex') | finish | endif

call vimtex#init()

" Check if user has tree-sitter enabled and give a warning if that is the case.
" This is useful, since a lot of users are not aware of the clash between
" VimTeX's syntax highlighting and Tree-sitters syntax highlighting.
if has('nvim')
      \ && g:vimtex_syntax_enabled
      \ && !g:vimtex_syntax_conceal_disable
  call timer_start(1000, function('vimtex#nvim#check_treesitter', [bufnr()]))
endif

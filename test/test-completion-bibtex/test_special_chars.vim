set nocompatible
let &rtp = '../..,' . &rtp
filetype plugin on

nnoremap q :qall!<cr>

let g:vimtex_cache_root = '.'
let g:vimtex_cache_persistent = 0
let g:vimtex_parser_bib_backend = 'vim'
let g:vimtex_complete_bib = {'abbr_fmt': '@key: @title'}

silent edit test_special_chars.tex

if empty($INMAKE) | finish | endif

" Backslashes and ampersands in the entries must be kept as they are
let s:candidates = vimtex#test#completion('\cite{', '')
call assert_equal([
      \ '[article] Doe et al. (2020), "Science \& Technology"',
      \ '[article] Doe et al. (2021), "A \textendash{} B \nu C"',
      \], map(copy(s:candidates), 'v:val.menu'))
call assert_equal([
      \ 'ampersand: Science \& Technology',
      \ 'backslash: A \textendash{} B \nu C',
      \], map(copy(s:candidates), 'v:val.abbr'))

call vimtex#test#finished()

set nocompatible
let &rtp = '../..,' . &rtp
filetype plugin on

set nomore

nnoremap q :qall!<cr>

let g:vimtex_cache_root = '.'
let g:vimtex_cache_persistent = 0

silent edit test4.tex

if empty($INMAKE) | finish | endif

" Candidates from \newtheorem, \declaretheorem (thmtools) and \newkeytheorem
" (keytheorems)
let s:candidates = vimtex#test#completion('\begin{', 'test')
call assert_equal(
      \ ['testthmA', 'testthmB', 'testthmC', 'testthmD',
      \  'testthmE', 'testthmF', 'testthmG', 'testthmH',
      \  'testthmI', 'testthmJ', 'testthmK', 'testthmL',
      \  'testthmM', 'testthmN', 'testthmO'],
      \ map(s:candidates, 'v:val.word'))

call vimtex#test#finished()

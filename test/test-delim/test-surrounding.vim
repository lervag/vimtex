set nocompatible
let &rtp = '../..,' . &rtp
filetype plugin on
syntax on

nnoremap q :qall!<cr>

silent edit test-surrounding.tex

if empty($INMAKE) | finish | endif

function! s:test(expected, type, lnum, cnum) abort
  call cursor(a:lnum, a:cnum)
  let l:delims = vimtex#delim#get_surrounding(a:type)
  call assert_equal([a:lnum, a:cnum], [line('.'), col('.')])
  call map(l:delims, {_, x -> empty(x) ? [] : [x.match, x.lnum, x.cnum]})
  call assert_equal(string(a:expected), string(l:delims))
endfunction

" Delimiters in comments should be ignored
call s:test([['{', 3, 8], ['}', 6, 19]], 'delim_all', 6, 14)

" Delimiters on the same line
call s:test([['(', 3, 14], [')', 3, 21]], 'delim_all', 3, 16)
call s:test([['(', 3, 14], [')', 3, 21]], 'delim_all', 3, 21)
call s:test([['{', 3, 8], ['}', 6, 19]], 'delim_all', 3, 32)
call s:test([['(', 7, 17], [')', 7, 19]], 'delim_math', 7, 18)

" Delimiters with modifiers
call s:test([['(', 7, 14], [')', 7, 31]], 'delim_math', 7, 22)
call s:test([['\left(', 7, 9], ['\right)', 7, 25]], 'delim_math_modq', 7, 22)
call s:test([['\left(', 7, 9], ['\right)', 7, 25]], 'delim_all', 7, 22)
call s:test([['\left.', 11, 10], ['\right)', 12, 7]], 'delim_math_modq', 12, 5)

" Unmatched delimiters in math should be ignored
call s:test([[], []], 'delim_math', 8, 15)
call s:test([[], []], 'delim_math', 8, 21)
call s:test([['(', 8, 42], [')', 8, 48]], 'delim_math', 8, 45)
call s:test([['(', 10, 12], [')', 11, 6]], 'delim_math', 11, 5)

" No surrounding delimiters
call s:test([[], []], 'delim_all', 14, 1)

call vimtex#test#finished()

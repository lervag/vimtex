set nocompatible
let &rtp = '../..,' . &rtp
filetype plugin on

nnoremap q :qall!<cr>

call vimtex#log#set_silent()

silent edit test-callback-routing.tex

if empty($INMAKE) | finish | endif

" The compiler output must be written as is, even if a line contains special
" text or arrives in several pieces.
let s:compiler = b:vimtex.compiler
let s:compiler.output = tempname()
call writefile([], s:compiler.output)

call s:compiler.exec(['sh', '-c',
      \ 'printf "a QQ b\npart one"; sleep 0.2; printf " and two\nlast\n"'])
call s:compiler.wait()
sleep 100m

call assert_equal(
      \ ['a QQ b', 'part one and two', 'last'],
      \ readfile(s:compiler.output))

call vimtex#test#finished()

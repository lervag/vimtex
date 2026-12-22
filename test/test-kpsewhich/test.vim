set nocompatible
let &rtp = '../..,' . &rtp
filetype plugin on

nnoremap q :qall!<cr>

let g:vimtex_cache_persistent = 0

" Use a fake kpsewhich that logs its arguments. As the real one, it only prints
" the files that are found.
let s:dir = tempname()
let s:log = s:dir . '/log'
call mkdir(s:dir, 'p')
call writefile([
      \ '#!/bin/sh',
      \ 'echo "$@" >> ' . shellescape(s:log),
      \ 'for x in "$@"; do',
      \ '  case $x in',
      \ '    a.sty|b.cls) echo "/texmf/$x" ;;',
      \ '    local.sty|sub/path.sty) echo "./$x" ;;',
      \ '  esac',
      \ 'done',
      \], s:dir . '/kpsewhich')
call setfperm(s:dir . '/kpsewhich', 'rwxr-xr-x')
let $PATH = s:dir . ':' . $PATH

if empty($INMAKE) | finish | endif

let s:files = ['missing.sty', 'a.sty', 'local.sty', 'b.cls']
let s:expected = ['', '/texmf/a.sty', getcwd() . '/local.sty', '/texmf/b.cls']

" All files are found with a single call
call vimtex#kpsewhich#prefetch(s:files)
call assert_equal(s:expected, map(copy(s:files), 'vimtex#kpsewhich#find(v:val)'))
call assert_equal([join(s:files)], readfile(s:log))

" Files that are already cached are not searched again
call vimtex#kpsewhich#prefetch(s:files)
call vimtex#kpsewhich#prefetch(s:files + ['new1.sty', 'new2.sty'])
call assert_equal([join(s:files), 'new1.sty new2.sty'], readfile(s:log))

" Files with a path are left to vimtex#kpsewhich#find()
call vimtex#kpsewhich#prefetch(['sub/path.sty', 'new1.sty'])
call assert_equal(2, len(readfile(s:log)))
call assert_equal(getcwd() . '/sub/path.sty',
      \ vimtex#kpsewhich#find('sub/path.sty'))

" The results are the same without prefetching
call vimtex#cache#clear('ALL')
call assert_equal(s:expected, map(copy(s:files), 'vimtex#kpsewhich#find(v:val)'))
call assert_equal(7, len(readfile(s:log)))

" Command completion only needs a single call for all unknown packages
call delete(s:log)
call writefile([
      \ '\documentclass{unknownclass}',
      \ '\usepackage{unknown1,unknown2}',
      \ '\begin{document}',
      \ '\end{document}',
      \], s:dir . '/main.tex')
silent execute 'edit' fnameescape(s:dir . '/main.tex')
call delete(s:log)
call vimtex#complete#complete('cmd', '', '\')
let s:calls = filter(readfile(s:log), 'v:val =~# "unknown"')
call assert_equal(1, len(s:calls), string(s:calls))
call assert_equal(['unknown1.sty', 'unknown2.sty', 'unknownclass.cls'],
      \ sort(split(s:calls[0])))

call delete(s:dir, 'rf')
call vimtex#test#finished()

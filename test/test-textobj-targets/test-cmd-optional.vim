set nocompatible
let &runtimepath = 'targets.vim,' . &runtimepath
let &runtimepath = '../..,' . &runtimepath
runtime plugin/targets.vim
filetype plugin on
set noswapfile
silent edit test.tex

if empty($INMAKE) | finish | endif

call setline(1, 'This \emph{is} a \cite[23 note 3]{command} x \cite{citekey}')
call cursor(1, 15)
let target = vimtex#text_obj#cmdtargets#next({}, {}, {})
call assert_equal(18, target.sc)
call assert_equal(42, target.ec)

call cursor(1, 44)
let target = vimtex#text_obj#cmdtargets#last({}, {}, {})
call assert_equal(18, target.sc)
call assert_equal(42, target.ec)

call setline(1, 'x \cite[one two][three four]{key} z \cite{other}')
call cursor(1, 1)
let target = vimtex#text_obj#cmdtargets#next({}, {}, {})
call assert_equal(3, target.sc)
call assert_equal(33, target.ec)
call setline(1, 'x \cite{key}')
call cursor(1, 1)
let target = vimtex#text_obj#cmdtargets#next({}, {}, {})
call assert_equal(3, target.sc)
call assert_equal(12, target.ec)

call setline(1, 'x \item[\textbf{foo}] z \cite{other}')
call cursor(1, 1)
let target = vimtex#text_obj#cmdtargets#next({}, {}, {})
call assert_equal(3, target.sc)

call vimtex#test#finished()

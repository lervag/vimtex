set nocompatible
let &rtp = fnamemodify('../..', ':p') . ',' . &rtp
filetype plugin on

set hidden

nnoremap q :qall!<cr>

call vimtex#log#set_silent()

if empty($INMAKE) | finish | endif

" Wiping an unnamed tex buffer should clean its own state, not the state of the
" current buffer. With 'verbose' > 0, the wipe used to fail with E495 instead.
silent edit minimal.tex
let s:bufnr_named = bufnr('%')
let s:id_named = b:vimtex_id

" Create the unnamed buffers in an empty directory, so that they get their own
" state instead of being attached to minimal.tex by the main file detection.
let s:tmpdir = tempname()
call mkdir(s:tmpdir, 'p')
execute 'cd' fnameescape(s:tmpdir)

function! s:test_wipe_unnamed(verbose) abort
  silent enew
  set filetype=tex
  let l:bufnr_unnamed = bufnr('%')
  let l:id_unnamed = b:vimtex_id
  call assert_notequal(s:id_named, l:id_unnamed)
  call assert_equal(2, len(vimtex#state#list_all()))

  let &verbose = a:verbose
  silent execute 'buffer' s:bufnr_named
  silent execute 'bwipeout' l:bufnr_unnamed
  set verbose=0

  call assert_true(vimtex#state#exists(s:id_named))
  call assert_false(vimtex#state#exists(l:id_unnamed))
  call assert_equal(1, len(vimtex#state#list_all()))
endfunction

call s:test_wipe_unnamed(0)
call s:test_wipe_unnamed(1)

call vimtex#test#finished()

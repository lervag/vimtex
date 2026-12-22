set nocompatible
let &rtp = '../..,' . &rtp

if !has('nvim')
  call vimtex#test#finished()
endif

if empty($INMAKE) | finish | endif

let s:path_save = $PATH
let s:fake_dir = tempname()
let s:protocol = s:fake_dir . '/protocol.log'
call mkdir(s:fake_dir, 'p')
call writefile([
      \ '#!/bin/sh',
      \ ': > ' . shellescape(s:protocol),
      \ 'while IFS= read -r line; do',
      \ '  printf "%s\n" "$line" >> ' . shellescape(s:protocol),
      \ 'done',
      \], s:fake_dir . '/texpresso')
call setfperm(s:fake_dir . '/texpresso', 'rwxr-xr-x')
let $PATH = s:fake_dir . ':' . $PATH

function! WaitFor(text) abort
  " Wait until the fake process has received a message with the given text
  for l:_ in range(500)
    if filereadable(s:protocol)
          \ && match(readfile(s:protocol), '\V' . a:text) >= 0
      return
    endif
    sleep 10m
  endfor
  call assert_report('Message not received: ' . a:text)
endfunction

filetype plugin on

let g:vimtex_view_automatic = 0
let g:vimtex_compiler_method = 'texpresso'
call vimtex#log#set_silent()

let s:file = s:fake_dir . '/test.tex'
call writefile(readfile('test.tex'), s:file)
silent execute 'edit' fnameescape(s:file)

try
  set termguicolors
  highlight Normal guifg=#ffffff guibg=#000000
  call vimtex#compiler#start()
  sleep 100m

  call append(1, 'protocol line')
  call cursor(1, 1)
  call b:vimtex.compiler.texpresso_synctex_forward()
  call b:vimtex.compiler.texpresso_previous_page()
  call b:vimtex.compiler.texpresso_next_page()
  call WaitFor('next-page')

  " Changes on disk and later edits must be sent after the buffer is reloaded
  set autoread
  silent write
  let s:sent = len(readfile(s:protocol))
  for s:cmd in ['edit!', 'checktime']
    call writefile(['from disk: ' . s:cmd], s:file)
    call v:lua.vim.uv.fs_utime(s:file, localtime() + 9, localtime() + 9)
    silent execute s:cmd
    call setline(1, 'edited after ' . s:cmd)
    call WaitFor('edited after ' . s:cmd)
    silent write
  endfor
  let s:reloads = filter(
        \ map(readfile(s:protocol)[s:sent:], 'json_decode(v:val)'),
        \ 'v:val[0] =~# "open\\|change-lines"')
  call assert_equal([
        \ "open: from disk: edit!\n",
        \ "change-lines: edited after edit!\n",
        \ "open: from disk: checktime\n",
        \ "change-lines: edited after checktime\n",
        \], map(s:reloads, 'v:val[0] . ": " . v:val[-1]'))

  call vimtex#compiler#stop()
  sleep 50m

  let s:messages = map(readfile(s:protocol), 'json_decode(v:val)')
  let s:names = map(copy(s:messages), 'v:val[0]')
  for s:name in [
        \ 'open',
        \ 'theme',
        \ 'change-lines',
        \ 'synctex-forward',
        \ 'previous-page',
        \ 'next-page',
        \]
    call assert_true(index(s:names, s:name) >= 0,
          \ 'expected protocol message: ' . s:name)
  endfor
finally
  let $PATH = s:path_save
  call delete(s:fake_dir, 'rf')
endtry

call vimtex#test#finished()

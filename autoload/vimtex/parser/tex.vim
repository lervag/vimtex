" VimTeX - LaTeX plugin for Vim
"
" Maintainer: Karl Yngve Lervåg
" Email:      karl.yngve@gmail.com
"

function! vimtex#parser#tex#parse(file, opts) abort " {{{1
  let l:opts = extend({
        \ 'detailed': 1,
        \ 'root' : exists('b:vimtex.root') ? b:vimtex.root : '',
        \}, a:opts)

  let l:cache = vimtex#cache#open('parser_tex', {
        \ 'local': 1,
        \ 'persistent': v:false,
        \ 'default': {'ftime': -2},
        \})

  let l:parsed = s:parse(a:file, l:opts.root, l:cache)

  if !l:opts.detailed
    call map(l:parsed, 'v:val[2]')
  endif

  return l:parsed
endfunction

" }}}1
function! vimtex#parser#tex#parse_files(file, opts) abort " {{{1
  let l:opts = extend({
        \ 'root' : exists('b:vimtex.root') ? b:vimtex.root : '',
        \}, a:opts)

  let l:cache = vimtex#cache#open('parser_tex', {
        \ 'local': 1,
        \ 'persistent': v:false,
        \ 'default': {'ftime': -2},
        \})

  return vimtex#util#uniq_unsorted(s:parse_files(a:file, l:opts.root, l:cache))
endfunction

" }}}1
function! vimtex#parser#tex#parse_preamble(file, opts) abort " {{{1
  let l:opts = extend({
          \ 'root': exists('b:vimtex.root') ? b:vimtex.root : '',
          \}, a:opts)

  let l:cache = vimtex#cache#open('parser_preamble', {
        \ 'persistent': v:false,
        \ 'default': {'time': -2},
        \})
  let l:current = l:cache.get(a:file)

  let l:time = min([localtime() - 60, getftime(a:file)])
  if l:time > l:current.time
    let l:current.time = l:time
    let l:current.lines = s:parse_preamble(a:file, l:opts.root, [])
  endif

  return deepcopy(l:current.lines)
endfunction

" }}}1

function! vimtex#parser#tex#texorpdfstring(title) abort " {{{1
  " \texorpdfstring{TEXstring}{PDFstring} -> TEXstring

  let l:i1 = match(a:title, '\\texorpdfstring')
  if l:i1 < 0 | return a:title | endif

  " Find start of included part
  let l:i2 = match(a:title, '{', l:i1+1)
  if l:i2 < 0 | return a:title | endif

  " Find end of included part
  let [l:i3, l:dummy] = vimtex#parser#tex#find_closing(l:i2+1, a:title, 1, '{')
  if l:i3 < 0 | return a:title | endif

  " Find start, then end of excluded part
  let l:i4 = match(a:title, '{', l:i3+1)
  if l:i4 < 0 | return a:title | endif
  let [l:i4, l:dummy] = vimtex#parser#tex#find_closing(l:i4+1, a:title, 1, '{')

  return strpart(a:title, 0, l:i1)
        \ . strpart(a:title, l:i2+1, l:i3-l:i2-1)
        \ . vimtex#parser#tex#texorpdfstring(strpart(a:title, l:i4+1))
endfunction

" }}}1
function! vimtex#parser#tex#find_closing(start, string, count, type) abort " {{{1
  if a:type ==# '{'
    let l:re = '{\|}'
    let l:open = '{'
  else
    let l:re = '\[\|\]'
    let l:open = '['
  endif
  let l:i2 = a:start-1
  let l:count = a:count
  while l:count > 0
    let l:i2 = match(a:string, l:re, l:i2+1)
    if l:i2 < 0 | break | endif

    if a:string[l:i2] ==# l:open
      let l:count += 1
    else
      let l:count -= 1
    endif
  endwhile

  return [l:i2, l:count]
endfunction

" }}}1

function! vimtex#parser#tex#input_parser(line, current_file, root) abort " {{{1
  let l:result = #{
        \ file: '',
        \ new_root: a:root,
        \}

  " Handle \space commands
  let l:file = substitute(a:line, '\\space\s*', ' ', 'g')

  " Handle import and subfile package commands
  if l:file =~# g:vimtex#re#tex_input_import
    let l:root = l:file =~# '\\sub'
          \ ? fnamemodify(a:current_file, ':p:h')
          \ : a:root

    let l:candidate = s:input_to_filename(
          \ substitute(copy(l:file), '\/\?}\s*{', '\/', 'g'), l:root)

    let l:result.file = !empty(l:candidate[0])
          \ ? l:candidate
          \ : s:input_to_filename(
          \       substitute(copy(l:file), '{.{-}}', '', ''), l:root)
    let l:result.new_root = fnamemodify(l:result.file, ':p:h')
  else
    let l:result.file = s:input_to_filename(l:file, a:root)
  endif

  return l:result
endfunction

function! s:input_to_filename(input, root) abort " {{{2
  " Assumption: The input matches g:vimtex#re#tex_input, which means it will
  " begin with an input line macro, e.g. "  \input{...". We need to extract the
  " argument part.
  let l:i0 = match(a:input, '{') + 1
  let [l:i1, l:_] = vimtex#parser#tex#find_closing(l:i0, a:input, 1, '{')
  let l:file = strpart(a:input, l:i0, l:i1-l:i0)

  " Trim whitespaces and quotes from beginning/end of string
  let l:file = substitute(l:file, '^\(\s\|"\)*', '', '')
  let l:file = substitute(l:file, '\(\s\|"\)*$', '', '')

  " Ensure that the file name has extension
  if empty(fnamemodify(l:file, ':e'))
    let l:file .= '.tex'
  endif

  if vimtex#paths#is_abs(l:file)
    return l:file
  endif

  let l:candidate = a:root . '/' . l:file
  if filereadable(l:candidate)
    return l:candidate
  endif

  let l:candidate = vimtex#kpsewhich#find(l:file)
  return filereadable(l:candidate) ? l:candidate : l:file
endfunction

" }}}2

" }}}1


function! s:parse(file, root, cache) abort " {{{1
  let l:current = a:cache.get(a:file)
  let l:ftime = getftime(a:file)
  if l:ftime > l:current.ftime
    let l:current.ftime = l:ftime
    call s:parse_current(a:file, a:root, l:current)
  endif

  let l:parsed = []

  for l:val in l:current.lines
    let l:parsed += type(l:val) == v:t_list
          \ ? l:val
          \ : s:parse(l:val.file, l:val.new_root, a:cache)
  endfor

  return l:parsed
endfunction

" }}}1
function! s:parse_files(file, root, cache) abort " {{{1
  let l:current = a:cache.get(a:file)
  let l:ftime = getftime(a:file)
  if l:ftime > l:current.ftime
    let l:current.ftime = l:ftime
    call s:parse_current(a:file, a:root, l:current)
  endif

  " Only include existing files
  if !filereadable(a:file) | return [] | endif

  let l:files = [a:file]
  for l:included in l:current.includes
    let l:files += s:parse_files(l:included.file, l:included.new_root, a:cache)
  endfor

  return l:files
endfunction

" }}}1
function! s:parse_current(file, root, current) abort " {{{1
  let a:current.lines = []
  let a:current.includes = []

  " Also load includes from glsentries
  let l:re_input = g:vimtex#re#tex_input . '|^\s*\\loadglsentries'

  if !filereadable(a:file) | return | endif

  " Each item is either a list of consecutive lines or an included file
  " Note: matchstrlist() respects 'ignorecase', thus the explicit \C.
  let l:raw = readfile(a:file)
  let l:lines = map(copy(l:raw), {i, x -> [a:file, i + 1, x]})
  let l:start = 0
  for l:idx in uniq(map(matchstrlist(l:raw, '\C' . l:re_input), 'v:val.idx'))
    let l:line = l:raw[l:idx]
    call add(a:current.lines, l:lines[l:start : l:idx])
    let l:start = l:idx + 1

    let l:result = vimtex#parser#tex#input_parser(l:line, a:file, a:root)
    call add(a:current.lines, l:result)

    if a:file ==# l:result.file
      call vimtex#log#error([
            \ 'Recursive file inclusion!',
            \ 'File: ' . fnamemodify(a:file, ':.'),
            \ 'Line ' . (l:idx + 1) . ':',
            \ l:line,
            \])
    else
      call add(a:current.includes, l:result)
    endif
  endfor
  call add(a:current.lines, l:lines[l:start :])
endfunction

" }}}1
function! s:parse_preamble(file, root, parsed_files) abort " {{{1
  if !filereadable(a:file) || index(a:parsed_files, a:file) >= 0
    return []
  endif
  call add(a:parsed_files, a:file)

  let l:lines = []
  for l:line in readfile(a:file)
    if l:line =~# g:vimtex#re#tex_input
      let l:result = vimtex#parser#tex#input_parser(l:line, a:file, a:root)
      let l:lines += s:parse_preamble(
            \ l:result.file, l:result.new_root, a:parsed_files)
    else
      call add(l:lines, l:line)
    endif

    if l:line =~# '\\begin\s*{document}'
      break
    endif
  endfor

  return l:lines
endfunction

" }}}1

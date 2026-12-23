" VimTeX - LaTeX plugin for Vim
"
" Maintainer: Karl Yngve Lervåg
" Email:      karl.yngve@gmail.com
"

function! vimtex#kpsewhich#find(file) abort " {{{1
  let l:cache = vimtex#cache#open('kpsewhich', {'default': []})

  let l:root = exists('b:vimtex.root') ? b:vimtex.root : getcwd()
  let l:current = l:cache.get(a:file)

  " Check cache for result
  try
    for [l:result, l:result_root] in l:current
      if empty(l:result_root) || l:result_root ==# l:root
        return l:result
      endif
    endfor
  catch
    call vimtex#log#error(
          \ 'Invalid kpsewhich cache!',
          \ 'Please clear with ":VimtexClearCache kpsewhich"'
          \)
    return ''
  endtry

  " Perform search -> [result, result_root]
  let l:result = s:make_entry(
        \ get(vimtex#kpsewhich#run(fnameescape(a:file)), 0, ''), l:root)
  call add(l:current, l:result)

  " Write cache to file
  let l:cache.modified = 1
  call l:cache.write()

  return l:result[0]
endfunction

" }}}1
function! vimtex#kpsewhich#prefetch(files) abort " {{{1
  " Search for several files with a single call to kpsewhich, which is much
  " faster than one call for each file. The results are added to the cache used
  " by vimtex#kpsewhich#find().
  "
  " The files must be specified with an extension. Files that are specified with
  " a path are ignored, since the results are matched by the filename.
  let l:cache = vimtex#cache#open('kpsewhich', {'default': []})
  let l:root = exists('b:vimtex.root') ? b:vimtex.root : getcwd()

  let l:files = filter(copy(a:files), {_, x -> x !~# '[/\\]'})
  try
    call filter(l:files, {_, x -> empty(filter(
          \ copy(l:cache.get(x)),
          \ {_, y -> empty(y[1]) || y[1] ==# l:root}))})
  catch
    " Invalid cache: this is reported by vimtex#kpsewhich#find()
    return
  endtry
  if len(l:files) < 2 | return | endif

  " Missing files are not included in the output
  let l:found = {}
  let l:args = join(map(copy(l:files), 'fnameescape(v:val)'))
  for l:path in vimtex#kpsewhich#run(l:args)
    let l:found[fnamemodify(l:path, ':t')] = l:path
  endfor

  for l:file in l:files
    call add(l:cache.get(l:file),
          \ s:make_entry(get(l:found, l:file, ''), l:root))
  endfor

  let l:cache.modified = 1
  call l:cache.write()
endfunction

" }}}1
function! vimtex#kpsewhich#run(args) abort " {{{1
  " kpsewhich should be run at the project root directory
  if exists('b:vimtex.root')
    call vimtex#paths#pushd(b:vimtex.root)
  endif
  let l:output = vimtex#jobs#capture('kpsewhich ' . a:args)
  if exists('b:vimtex.root')
    call vimtex#paths#popd()
  endif

  " Remove warning lines from output
  call filter(l:output, {_, x -> stridx(x, 'kpsewhich: warning: ') == -1})

  return l:output
endfunction

" }}}1

function! s:make_entry(result, root) abort " {{{1
  " Create cache entry: [result, result_root]
  if vimtex#paths#is_abs(a:result) | return [a:result, ''] | endif

  return [empty(a:result) ? '' : simplify(a:root . '/' . a:result), a:root]
endfunction

" }}}1

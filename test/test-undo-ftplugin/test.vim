set nocompatible
let &rtp = '../..,' . &rtp
let &rtp .= ',../../after'
filetype plugin indent on
syntax enable

set hidden

nnoremap q :qall!<cr>

" Enable the modules that set options which are not set by default
let g:vimtex_format_enabled = 1
let g:vimtex_fold_enabled = 1
let g:vimtex_fold_manual = 1

call vimtex#log#set_silent()

if empty($INMAKE) | finish | endif

function! s:settings() abort
  let l:options = [
        \ 'comments', 'commentstring', 'suffixesadd', 'iskeyword',
        \ 'includeexpr', 'include', 'define', 'formatexpr', 'omnifunc',
        \ 'autoindent', 'indentexpr', 'indentkeys',
        \ 'foldmethod', 'foldexpr', 'foldtext',
        \]

  let l:autocmds = filter(split(execute('autocmd * <buffer>'), "\n"),
        \ 'v:val =~# "^\\w"')

  return {
        \ 'options': map(l:options, {_, x -> x . '=' . eval('&l:' . x)}),
        \ 'mappings': sort(map(filter(maplist(), 'v:val.buffer'),
        \   {_, x -> x.mode . ' ' . x.lhs})),
        \ 'commands': getcompletion('Vimtex', 'command'),
        \ 'autocmds': uniq(sort(map(l:autocmds, 'matchstr(v:val, ''^\S\+'')'))),
        \ 'variables': filter(sort(keys(b:)),
        \   'v:val =~# ''^did_\|^vimtex\%(_syntax\)\@!'''),
        \}
endfunction

" The syntax script is not part of the filetype plugin, and its autocommand is
" replaced when the tex syntax is loaded again
function! s:without_syntax(settings) abort
  call filter(a:settings.autocmds, 'v:val !=# ''vimtex_syntax''')
  return a:settings
endfunction

" What a buffer looks like when it is opened as markdown
silent enew
setfiletype markdown
let s:markdown = s:settings()
silent bwipeout!

" A file of a multi-file project, whose state is shared with main.tex
silent edit main.tex
silent edit included.tex
let s:tex = s:settings()
let s:id = b:vimtex_id
call assert_equal(2, len(vimtex#state#list_all()))

" The FileType event on :edit leaves the buffer as it is
silent edit
call assert_equal(s:tex, s:settings())
call assert_equal(s:id, b:vimtex_id)
call assert_equal(2, len(vimtex#state#list_all()))

" Changing the filetype removes everything VimTeX set in the buffer, and the
" filetype plugin of the new filetype is loaded
set filetype=markdown
call assert_equal(s:markdown, s:without_syntax(s:settings()))

" The state is still there for main.tex
call assert_equal(2, len(vimtex#state#list_all()))
silent buffer main.tex
call assert_true(exists('b:vimtex'))
silent buffer included.tex

" Changing the filetype back restores the buffer, including the imaps
set filetype=tex
call assert_equal(s:tex, s:settings())
call assert_equal(2, len(vimtex#state#list_all()))

" The state is cleaned up when the last tex buffer is wiped
set filetype=markdown
silent bwipeout main.tex
call assert_equal(0, len(vimtex#state#list_all()))
silent bwipeout!

" The same for a bib file
silent edit test.bib
let s:bib = s:settings()
set filetype=markdown
call assert_equal(s:markdown, s:without_syntax(s:settings()))
set filetype=bib
call assert_equal(s:bib, s:settings())

call vimtex#test#finished()

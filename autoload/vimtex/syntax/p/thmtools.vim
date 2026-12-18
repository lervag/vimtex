" VimTeX - LaTeX plugin for Vim
"
" Maintainer: Karl Yngve Lervåg
" Email:      karl.yngve@gmail.com
"

function! vimtex#syntax#p#thmtools#load(cfg) abort " {{{1
  " \declaretheorem[opts]{name1,name2} or \declaretheorem{name1,name2}[opts]
  syntax match texCmdDeclarethm "\\declaretheorem\>"
        \ nextgroup=texDeclarethmOpt,texDeclarethmArgName skipwhite skipnl
  call vimtex#syntax#core#new_opt('texDeclarethmOpt', {
        \ 'next': 'texDeclarethmArgName',
        \})
  call vimtex#syntax#core#new_arg('texDeclarethmArgName', {
        \ 'next': 'texDeclarethmOptPost',
        \ 'contains': 'texOptSep,@NoSpell',
        \})
  call vimtex#syntax#core#new_opt('texDeclarethmOptPost')

  " \declaretheoremstyle[opts]{name}
  syntax match texCmdDeclarethmStyle "\\declaretheoremstyle\>"
        \ nextgroup=texDeclarethmStyleOpt,texDeclarethmStyleArg
        \ skipwhite skipnl
  call vimtex#syntax#core#new_opt('texDeclarethmStyleOpt', {
        \ 'next': 'texDeclarethmStyleArg',
        \})
  call vimtex#syntax#core#new_arg('texDeclarethmStyleArg', {
        \ 'contains': '@NoSpell',
        \})

  highlight def link texCmdDeclarethm      texCmd
  highlight def link texCmdDeclarethmStyle texCmd
  highlight def link texDeclarethmArgName  texArg
  highlight def link texDeclarethmOpt      texOpt
  highlight def link texDeclarethmOptPost  texOpt
  highlight def link texDeclarethmStyleArg texArg
  highlight def link texDeclarethmStyleOpt texOpt
endfunction

" }}}1

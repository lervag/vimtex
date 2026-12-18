" VimTeX - LaTeX plugin for Vim
"
" Maintainer: Karl Yngve Lervåg
" Email:      karl.yngve@gmail.com
"

function! vimtex#syntax#p#keytheorems#load(cfg) abort " {{{1
  " The thmtools-compat option provides \declaretheorem and
  " \declaretheoremstyle with the same interface as thmtools
  call vimtex#syntax#packages#load('thmtools')

  " \newkeytheorem{name1,name2}[opts] (and renew/provide/declare variants)
  syntax match texCmdNewkeythm
        \ "\%#=1\\\%(new\|renew\|provide\|declare\)keytheorem\>"
        \ nextgroup=texNewkeythmArgName skipwhite skipnl
  call vimtex#syntax#core#new_arg('texNewkeythmArgName', {
        \ 'next': 'texNewkeythmOpt',
        \ 'contains': 'texOptSep,@NoSpell',
        \})
  call vimtex#syntax#core#new_opt('texNewkeythmOpt')

  " \newkeytheoremstyle{name}{opts} (and renew/provide/declare variants)
  syntax match texCmdNewkeythmStyle
        \ "\%#=1\\\%(new\|renew\|provide\|declare\)keytheoremstyle\>"
        \ nextgroup=texNewkeythmStyleArgName skipwhite skipnl
  call vimtex#syntax#core#new_arg('texNewkeythmStyleArgName', {
        \ 'next': 'texNewkeythmArgOpts',
        \ 'contains': '@NoSpell',
        \})

  " \keytheoremset{opts} and \keytheoremlistset{opts}
  syntax match texCmdKeythmSet "\%#=1\\keytheorem\%(list\)\?set\>"
        \ nextgroup=texNewkeythmArgOpts skipwhite skipnl

  call vimtex#syntax#core#new_arg('texNewkeythmArgOpts', {
        \ 'contains': '@texClusterOpt',
        \})

  highlight def link texCmdKeythmSet          texCmd
  highlight def link texCmdNewkeythm          texCmd
  highlight def link texCmdNewkeythmStyle     texCmd
  highlight def link texNewkeythmArgName      texArg
  highlight def link texNewkeythmArgOpts      texOpt
  highlight def link texNewkeythmOpt          texOpt
  highlight def link texNewkeythmStyleArgName texArg
endfunction

" }}}1

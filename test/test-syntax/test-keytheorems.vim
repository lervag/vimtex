source common.vim

Edit test-keytheorems.tex

if empty($INMAKE) | finish | endif

call assert_true(vimtex#syntax#in('texCmdNewkeythmStyle', 4, 1))
call assert_true(vimtex#syntax#in('texNewkeythmStyleArgName', 4, 22))
call assert_true(vimtex#syntax#in('texNewkeythmArgOpts', 4, 32))

call assert_true(vimtex#syntax#in('texCmdNewkeythm', 5, 1))
call assert_true(vimtex#syntax#in('texNewkeythmArgName', 5, 16))
call assert_true(vimtex#syntax#in('texNewkeythmOpt', 5, 22))

call assert_true(vimtex#syntax#in('texNewkeythmArgName', 6, 24))
call assert_true(vimtex#syntax#in('texNewkeythmOpt', 6, 36))

call assert_true(vimtex#syntax#in('texCmdNewkeythm', 7, 1))
call assert_true(vimtex#syntax#in('texNewkeythmArgName', 9, 3))
call assert_true(vimtex#syntax#in('texNewkeythmOpt', 9, 10))

" thmtools-compat
call assert_true(vimtex#syntax#in('texCmdDeclarethm', 10, 1))

call assert_true(vimtex#syntax#in('texCmdKeythmSet', 11, 1))
call assert_true(vimtex#syntax#in('texNewkeythmArgOpts', 11, 17))

call assert_true(vimtex#syntax#in('texTheoremEnvBgn', 15, 1))
call assert_true(vimtex#syntax#in('texTheoremEnvOpt', 15, 15))
call assert_true(vimtex#syntax#in('texTheoremEnvBgn', 19, 1))
call assert_true(vimtex#syntax#in('texTheoremEnvBgn', 23, 1))
call assert_true(vimtex#syntax#in('texTheoremEnvBgn', 27, 1))

call vimtex#test#finished()

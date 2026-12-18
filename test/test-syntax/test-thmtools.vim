source common.vim

Edit test-thmtools.tex

if empty($INMAKE) | finish | endif

call assert_true(vimtex#syntax#in('texCmdDeclarethmStyle', 5, 1))
call assert_true(vimtex#syntax#in('texDeclarethmStyleOpt', 5, 22))
call assert_true(vimtex#syntax#in('texDeclarethmStyleArg', 5, 59))

call assert_true(vimtex#syntax#in('texCmdDeclarethm', 6, 1))
call assert_true(vimtex#syntax#in('texDeclarethmOpt', 6, 17))
call assert_true(vimtex#syntax#in('texDeclarethmArgName', 6, 46))

call assert_true(vimtex#syntax#in('texDeclarethmArgName', 7, 18))
call assert_true(vimtex#syntax#in('texDeclarethmArgName', 7, 25))
call assert_true(vimtex#syntax#in('texDeclarethmOptPost', 7, 36))

call assert_true(vimtex#syntax#in('texDeclarethmOpt', 9, 3))
call assert_true(vimtex#syntax#in('texDeclarethmArgName', 11, 4))

call assert_true(vimtex#syntax#in('texTheoremEnvBgn', 15, 1))
call assert_true(vimtex#syntax#in('texTheoremEnvOpt', 15, 15))
call assert_true(vimtex#syntax#in('texTheoremEnvBgn', 19, 1))
call assert_true(vimtex#syntax#in('texTheoremEnvBgn', 23, 1))

call vimtex#test#finished()

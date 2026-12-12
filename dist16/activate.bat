@ECHO OFF
REM @NAME@.BAT: put @WHAT@ on this session's PATH.
REM Written by GR-DOS from dist16/activate.bat (docs/lang.md). Run it
REM as @DIR@: nothing runs it at boot, and C:\LANG is never on
REM the PATH. It adds @DIR@ to the end of PATH once, and changes
REM nothing if PATH is too long for a batch file's line (at most @MAX@
REM characters) or the environment is full.
IF "%1"=="GRLANG:SCAN" GOTO SCAN
IF "%1"=="GRLANG:ROOM" GOTO ROOM
@CHECKS@
REM DOS cuts a batch line that is too long when it expands PATH, so
REM PATH comes last, as this file's parameters, and then the marker
REM :@DIR@, which a cut line does not have. No other line that
REM expands PATH is longer than this one.
CALL @DIR@ GRLANG:SCAN %PATH%;:@DIR@
GOTO END
:SCAN
SHIFT
IF "%1"==":@DIR@" GOTO ADD
IF "%1"=="" GOTO TOOLONG
IF "%1"=="@DIR@" GOTO ACTIVE
GOTO SCAN
:ADD
REM SET deletes PATH, then writes the new value, and stops part way if
REM the environment fills up. So first make sure that the new value
REM fits, in a variable whose name is longer than PATH.
SET GRLANGP=%PATH%;@DIR@
CALL @DIR@ GRLANG:ROOM %GRLANGP%
GOTO END
:ROOM
SHIFT
IF "%1"=="@DIR@" GOTO SETPATH
IF NOT "%1"=="" GOTO ROOM
SET GRLANGP=
GOTO NOSPACE
:SETPATH
SET GRLANGP=
IF "%PATH%"=="" GOTO EMPTY
SET PATH=%PATH%;@DIR@
GOTO ADDED
:EMPTY
SET PATH=@DIR@
:ADDED
ECHO @WHAT@ is on the PATH: @DIR@
GOTO END
:ACTIVE
ECHO @DIR@ is already on the PATH.
GOTO END
:MISSING
ECHO @NAME@: @DIR@ is not installed, or is incomplete: it needs
ECHO @NEEDS@. PATH is unchanged.
GOTO END
:TOOLONG
ECHO @NAME@: PATH is too long to add @DIR@ to it (at most
ECHO @MAX@ characters). PATH is unchanged. Shorten it, or run
ECHO @DIR@\@EXE@ by its full name.
GOTO END
:NOSPACE
ECHO @NAME@: the environment has no room to add @DIR@ to
ECHO PATH. PATH is unchanged. Make room, with SHELL=C:\COMMAND.COM /E:512 /P
ECHO in CONFIG.SYS, or run @DIR@\@EXE@ by its full name.
:END

@ECHO OFF
REM SYS onto a disk of an older GR-DOS (make test-sys-upgrade, issue #126).
REM Drive B: is a disposable 1.44 MB image laid out as GR-DOS was before
REM GRDOS.SYS: its boot sector loads MSDOS.SYS, and it has IO.SYS,
REM MSDOS.SYS, COMMAND.COM, AUTOEXEC.BAT and a user file, KEEP.TXT.
CTTY AUX
ECHO GRDOS-TEST-BEGIN
SYS B:
IF NOT ERRORLEVEL 1 ECHO GRDOS-SYS-OK
CHKDSK B:
ECHO GRDOS-TEST-END
CTTY CON

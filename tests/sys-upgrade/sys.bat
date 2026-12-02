@ECHO OFF
REM SYS onto a disk whose kernel is MSDOS.SYS (make test-sys-upgrade,
REM issue #126). Drive B: is a disposable 1.44 MB MS-DOS 4.00 system disk
REM (make check's reference build): its boot sector loads MSDOS.SYS, and it
REM has IO.SYS, MSDOS.SYS, COMMAND.COM, AUTOEXEC.BAT and a user file,
REM KEEP.TXT. As docs/grdos-sys.md says: SYS, then COPY COMMAND.COM.
CTTY AUX
ECHO GRDOS-TEST-BEGIN
SYS B:
IF NOT ERRORLEVEL 1 ECHO GRDOS-SYS-OK
COPY COMMAND.COM B:
CHKDSK B:
ECHO GRDOS-TEST-END
CTTY CON

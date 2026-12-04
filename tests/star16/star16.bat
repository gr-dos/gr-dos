@ECHO OFF
REM The star16 disks' test (make test-star16): GR-DOS booted from A:, with a
REM star16 disk in B:. Its label and files, and TICO.EXE read whole, against
REM the copy on A:; then a program run from it, CAT, as a release has it.
CTTY AUX
ECHO GRDOS-TEST-BEGIN
VOL B:
DIR B:
COMP B:TICO.EXE A:TICO.EXE <COMP.IN
ECHO star16-cat>DATA.TXT
B:CAT DATA.TXT
ECHO GRDOS-TEST-END

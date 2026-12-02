# GRDOS.SYS, the kernel's file name (issue #126)

**Status:** done, in `patches/kernel/0003-grdos-sys.patch`. GR-DOS's
kernel is `GRDOS.SYS`. Older GR-DOS releases called it `MSDOS.SYS`, like
MS-DOS 4.00. The system files are now:

| File | What it is | Root entry |
|---|---|---|
| `IO.SYS` | the BIOS and SYSINIT (unchanged) | first, from cluster 2 |
| `GRDOS.SYS` | the DOS kernel (was `MSDOS.SYS`) | second |
| `COMMAND.COM` | the shell (unchanged) | anywhere, or `SHELL=` |

`IO.SYS` and `GRDOS.SYS` are hidden, system and read-only, as before. DOS
reports version 4.00 to programs, as before. GR-DOS's own release
version comes from the identification call ([grver.md](grver.md)).

## What changed

Only the components that look for the kernel by name:

- **The boot sector** (`BOOT/MSBOOT.ASM`) checks that the first two root
  directory entries are `IO      SYS` and `GRDOS   SYS`, then loads
  IO.SYS. FORMAT and SYS write this boot sector (`INC/BOOT.INC`), and so
  do `scripts/mkimage` and `scripts/deploy-cf`.
- **SYS** copies `IO.SYS` and `GRDOS.SYS` from the source drive, and
  replaces the target's `IO.SYS` and `GRDOS.SYS` in place.
- **FORMAT /S** copies `IO.SYS`, `GRDOS.SYS` and `COMMAND.COM`.
- **BACKUP** leaves `GRDOS.SYS` out of a backup of a root directory, as
  it does `IO.SYS` and `MSDOS.SYS`.

The new names are the same length as the old ones, so no code or data
moves in any of these programs.

What did not change:

- **IO.SYS.** It does not use the kernel's name. The boot sector leaves
  the root directory in memory, and IO.SYS (`MSINIT.ASM`, `LOADIT`)
  loads the kernel from the start cluster of the second entry, following
  the FAT.
- **The boot sector's OEM name**, `MSDOS4.0`. IO.SYS trusts a disk's BPB
  only when the boot sector has a signature it knows (`MSDOS`, `IBM`
  or `OS2`). Changing the OEM name would break booting.
- **The build's own file**, `build/linux/SRC/DOS/MSDOS.SYS`. That is what
  the DOS makefile calls it, and what `make check` compares with the
  MS-DOS 4.00 reference build. The Makefile copies it to `DOS/GRDOS.SYS`,
  which is what the images, the CF distribution and the release ZIP
  carry.
- **The reference build.** `make check` and the MS-DOS 4.00 disks of the
  GRVER tests are built without `PATCHES`. Their boot sector still looks
  for `MSDOS.SYS`. `scripts/mkimage` and `scripts/check-image` take the
  kernel's name from the boot sector, so they handle both.

## Upgrading an existing installation

The boot sector and the system files must change together. An old boot
sector cannot find `GRDOS.SYS`, and the new one cannot find `MSDOS.SYS`.
Either mismatch stops at the boot sector's "Non-System disk or disk error"
message. Use one of the methods below, each of which writes both. Do not
copy `GRDOS.SYS` onto a disk by hand.

### Floppies

Write the new release's image to the disk (README, "Floppy images"). This
replaces everything, which is the simplest upgrade.

To upgrade a disk in place instead, boot the new release's floppy and run
`SYS B:` (or `SYS A:` after swapping disks on a one-drive machine), then
`COPY COMMAND.COM B:`. SYS writes the new boot sector, `IO.SYS` and
`GRDOS.SYS`.

SYS does not delete the old `MSDOS.SYS`. It moves its root entry out of
the way and leaves the file on the disk, hidden (see below). The disk
needs room for `GRDOS.SYS` (about 37 KB) beside the old kernel. A full
disk, such as a 360 KB release disk with its own files, gives "No room
for system on destination disk". Write the image instead.

### A hard disk installed with FDISK, FORMAT and SYS

Boot the new release's floppy, then:

```
A:\>SYS C:
A:\>COPY COMMAND.COM C:\
```

Then copy any other updated programs (for example to `C:\DOS`) and
reboot from C:. The old `MSDOS.SYS` stays on C:, as on a floppy.

### A CF card or disk image installed with scripts/deploy-cf

Run `scripts/deploy-cf update` from this release's checkout. `update`
rebuilds C: from the distribution (boot sector, root and `C:\DOS`), so
an old install becomes a `GRDOS.SYS` install, with no `MSDOS.SYS` left
behind. The data drives are not touched. `deploy-cf` takes the kernel's
name from the distribution's `MSBOOT.BIN`, so it still installs an older
distribution (`--dist`) with `MSDOS.SYS`. Older checkouts of `deploy-cf`
refuse this release's distribution ("IO.SYS and MSDOS.SYS must come
first").

### Boot floppy with COMMAND.COM in C:\GRDOS

In this layout (grdos-deploy), A: has the boot sector, `IO.SYS`, the
kernel and the startup files, and `C:\GRDOS\CONFIG.SYS` has
`SHELL=C:\GRDOS\COMMAND.COM C:\GRDOS /P`. The rename affects only the
floppy. Write a new boot floppy from the new build, so that its boot
sector and kernel match. `C:\GRDOS\COMMAND.COM` and the configuration
need no change. grdos-deploy accepts either kernel name, and its
`BOOT.CRC` covers the boot sector and the first root entries, so it sees
an old floppy as out of date.

### The old MSDOS.SYS

SYS never overwrites or deletes a file named `MSDOS.SYS`. GR-DOS's SYS
cannot tell an older GR-DOS kernel from MS-DOS's, so it keeps both. A
disk that had another DOS keeps that DOS's `MSDOS.SYS`, although the
disk now boots GR-DOS (SYS has replaced its boot sector and `IO.SYS`, as
any SYS does).

If the leftover file is an older GR-DOS's kernel, it can be deleted to
free its space. GR-DOS's ATTRIB changes only the read-only and archive
attributes, so remove it elsewhere: from Linux with mtools, for example
(`IMAGE` is a disk image, or the device itself, not mounted):

```sh
mattrib -i IMAGE -r -s -h ::MSDOS.SYS
mdel -i IMAGE ::MSDOS.SYS
```

or with the ATTRIB of a later DOS (`ATTRIB -R -S -H MSDOS.SYS`, MS-DOS 5
and later), then `DEL MSDOS.SYS`. Leaving it does no harm. It is not
loaded or used, and CHKDSK counts it as one more hidden file.

## Compatibility

Programs see no difference: DOS calls, the version (4.00) and the boot
drive are all unchanged. The limitations are in tools that handle the
system files by name:

- **Other system transfer programs.** MS-DOS's and PC-DOS's SYS and
  FORMAT /S look for `MSDOS.SYS` (or `IBMDOS.COM`) on the source and
  write their own boot sector. They cannot transfer GR-DOS. Run on a
  GR-DOS disk, they install their own DOS in its place. Use GR-DOS's SYS
  and FORMAT for GR-DOS. Its SYS needs GR-DOS's `IO.SYS` and `GRDOS.SYS`
  on the source drive. Without them it gives "No system on default
  drive", or "Invalid path or System files not found" when a source is
  given.
- **Boot sectors and boot loaders that look for MSDOS.SYS.** MS-DOS's own
  boot sector (written by MS-DOS's FORMAT or SYS) will not boot a GR-DOS
  disk. Neither will boot managers, multi-boot tools and other loaders
  that check the root for `IO.SYS` and `MSDOS.SYS`. Programs that detect
  an installed DOS by looking for `C:\MSDOS.SYS` will not find GR-DOS.
- **Mixed systems.** An older GR-DOS's IO.SYS with the new boot sector
  works: IO.SYS loads whatever kernel the second entry holds. But the old
  boot sector with `GRDOS.SYS` does not boot. Always upgrade the boot
  sector and both system files together, as above.
- **MS-DOS 4.00's BACKUP** backs up `GRDOS.SYS`, which it does not know.
  GR-DOS's BACKUP does not.

## Tests

- Every image is checked by `scripts/check-image`: the boot sector names
  `GRDOS.SYS`, the first two entries are `IO.SYS` and `GRDOS.SYS`, and
  they are contiguous from cluster 2. `image/files-*k.txt` list
  `GRDOS.SYS`, and no image has a `MSDOS.SYS`.
- `make test-1440` and the other formats boot each image.
  `make test-sys-1440` (and the other formats) FORMATs and SYSes a blank
  disk and boots it. `make test-utils` does FORMAT /S and boots the
  result.
- `make test-sys-upgrade` runs `SYS B:` and `COPY COMMAND.COM B:` on a
  system disk whose kernel is `MSDOS.SYS`: MS-DOS 4.00's, from `make
  check`'s reference build (boot sector, `IO.SYS`, `MSDOS.SYS`,
  `COMMAND.COM`), with a user file. Its kernel's bytes differ from
  `GRDOS.SYS`'s, which the check asserts. The disk boots MS-DOS before
  and GR-DOS after. `tests/sys-upgrade/check` checks that the boot sector
  and the first two entries are the new ones, and that `MSDOS.SYS` and the
  user's file are unchanged. An older GR-DOS disk is the same case, with
  GR-DOS's own older kernel as `MSDOS.SYS`.
- `make test-install` installs on a blank hard disk with FDISK, FORMAT
  and SYS, and boots it.
- `make test-deploy-cf` updates a C: first to a distribution laid out
  with `MSDOS.SYS`, then to this one, and checks the root's first two
  entries each time.
- `make check` still compares the build without `PATCHES` with the
  MS-DOS 4.00 reference build, `MSDOS.SYS` included. `make test-grver`
  still boots the reference kernel from a disk whose boot sector looks
  for `MSDOS.SYS`.

These tests run in QEMU on emulated 386-class hardware. The changed
programs differ from MS-DOS 4.00's only in the file name strings, so no
8086/8088 code paths change. Booting on physical hardware (an XT-class
machine, and the boot floppy with `C:\GRDOS` layout) still needs to be
checked by hand.

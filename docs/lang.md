# Languages (issue #140)

GR-DOS's full distribution carries programming languages: the release
ZIP's `LANG` directory, and `C:\LANG` on a CF card or hard disk installed
with [`scripts/deploy-cf`](deploy-cf.md). The first is Perl 3.044, built
for 16-bit DOS by [gr-dos/perl16](https://github.com/gr-dos/perl16):

```text
C:\LANG\PERL16.BAT       puts C:\LANG\PERL16 on this session's PATH
C:\LANG\PERL16\PERL.EXE  Perl 3.044 (perl16 0.01)
C:\LANG\PERL16\LIB\      Perl's library: abbrev.pl, getopt.pl, ...
C:\LANG\PERL16\          its README and DOS notes, COPYING (the GPL,
                         version 1), PERL.TXT, LIBC16.TXT, LIBK16.TXT
```

The second is Tcl 6.7 (Tiny Tcl 6.8.1), built for 16-bit DOS by
[gr-dos/tcl16](https://github.com/gr-dos/tcl16), which was `C:\DOS\TCL.EXE`
until GR-DOS took its `C:\LANG` package (tcl16 0.03). `TCL.EXE` reads no
library or start-up files, so it is all the package needs:

```text
C:\LANG\TCL16.BAT        puts C:\LANG\TCL16 on this session's PATH
C:\LANG\TCL16\TCL.EXE    Tcl 6.7 (tcl16 0.03); TCL /? gives its usage
C:\LANG\TCL16\           its README, TCL16.LIC (the Tcl license) and
                         LICENSE.TXT (every notice TCL.EXE needs)
```

The third is Microsoft's GW-BASIC, from the 1983 source Microsoft
published under the MIT license, built for GR-DOS by
[gr-dos/gw-basic](https://github.com/gr-dos/gw-basic) with its own
screen, keyboard and device layer. `GWBASIC.EXE` needs nothing beside
it:

```text
C:\LANG\GWBASIC.BAT          puts C:\LANG\GWBASIC on this session's PATH
C:\LANG\GWBASIC\GWBASIC.EXE  GW-BASIC (gw-basic 0.02); HELP GWBASIC
C:\LANG\GWBASIC\             its README, GWBASIC.LIC (gw-basic's MIT
                             license) and LICENSE.TXT (every notice
                             GWBASIC.EXE needs, Microsoft's among them)
```

A language is not on the `PATH` until you ask for it. `C:\LANG` is not
on the `PATH` that `C:\AUTOEXEC.BAT` sets, and nothing activates a
language at boot: a language's commands never shadow `C:\DOS`'s, and the
environment is not spent on a language you do not use.

## Using a language

Run its script, at the prompt or from a batch file with `CALL`:

```bat
C:\LANG\PERL16
PERL -v
PERL MYSCRIPT.PL
```

```text
perl16 v0.01 is on the PATH: C:\LANG\PERL16
```

The script adds `C:\LANG\PERL16` to the end of the current session's
`PATH`. It is safe to run again: if the directory is on the `PATH`
already, anywhere in it, the script says so and changes nothing. It sets
nothing else: no `PERLLIB`, because `PERL.EXE` finds its library in the
`LIB` directory beside itself, wherever you run it from: its `@INC` is
`C:\LANG\PERL16\LIB .`, so a script in D: can `require 'abbrev.pl';`.

The activation lasts until the session ends (a reboot, or `EXIT` from a
second `COMMAND`). To have Perl at every boot, put the line in your own
`D:\AUTOEXEC.BAT`, with `CALL`:

```bat
CALL C:\LANG\PERL16
```

No script is needed to run a language once: every program runs by its
full name, and finds its library just the same:

```bat
C:\LANG\PERL16\PERL.EXE MYSCRIPT.PL
```

### When the script changes nothing

The script never shortens, corrupts or half-writes `PATH`. When it cannot
add its directory, it says why, and `PATH` is as it was:

```text
PERL16: C:\LANG\PERL16 is not installed, or is incomplete: it needs
PERL.EXE and LIB. PATH is unchanged.
```

`PERL.EXE` or `LIB` is missing: install the language again (below).

```text
PERL16: PATH is too long to add C:\LANG\PERL16 to it (at most
78 characters). PATH is unchanged. Shorten it, or run
C:\LANG\PERL16\PERL.EXE by its full name.
```

A batch file's line holds at most 127 characters once its `%VARIABLES%`
are expanded; COMMAND.COM cuts the rest. The script must expand `PATH`
on a line of its own to search it, so it takes a `PATH` of at most 78
characters (`C:\DOS` is 6), and leaves a longer one alone rather than
lose its end. Each language's limit is in the script's own comments and
the release ZIP's README.txt; it is 78 for `PERL16`, and less for a
language with a longer directory name.

```text
Out of environment space
PERL16: the environment has no room to add C:\LANG\PERL16 to
PATH. PATH is unchanged. Make room, with SHELL=C:\COMMAND.COM /E:512 /P
in CONFIG.SYS, or run C:\LANG\PERL16\PERL.EXE by its full name.
```

The environment is full: COMMAND.COM's default is 160 bytes. The script
tries the new `PATH` in a variable of its own, `GRLANGP`, first, and sets
`PATH` only if all of it fit, so a full environment never leaves `PATH`
cut short. On a CF install, put the `SHELL` line in `D:\CONFIG.SYS`
([config-include.md](config-include.md)); or remove a variable you do not
need (`SET NAME=`). With only a few bytes free, COMMAND.COM can leave an
empty `GRLANGP` behind in the environment; it is harmless, and `PATH` is
unchanged then too.

### COMMAND.COM's batch line fix

MS-DOS 4.00's COMMAND.COM had a bug in cutting a batch line that is too
long: when the cut fell inside an expanded `%VARIABLE%`, it lost track of
its stack, said `FOR cannot be nested`, and abandoned every batch file it
was running, its callers too. A line such as
`SET PATH=%PATH%;C:\LANG\PERL16` with a long `PATH` was enough. GR-DOS
fixes it ([`patches/utilities/0006-batch-line-overflow.patch`](../patches/utilities/0006-batch-line-overflow.patch)):
such a line is now cut, as one without a variable always was, and the
batch file goes on. The activation scripts do not depend on the fix,
which they were written to work without: they never expand `PATH` where
a cut could cost more than their end marker (below).

## Installing

**On a CF card or hard disk installed with deploy-cf**, `C:\LANG` is the
distribution's, like `C:\DOS` and `C:\GAMES`: `deploy-cf provision`
installs it, and every `deploy-cf update` replaces it with the new
release's, with the rest of C:. Do not keep your own files there, nor
your own scripts in it: put them on D:, which an update never touches.
Your own languages can live in `D:\LANG`, with a script of your own.

**From the release ZIP**, on a hard disk you manage yourself, copy the
whole `LANG` directory, as it is, to `C:\LANG`. From the unpacked ZIP's
tree, copied to `E:\GR-DOS`, say:

```bat
XCOPY E:\GR-DOS\LANG C:\LANG\ /S
```

This replaces only the files it copies: anything else in `C:\LANG`, such
as another language, stays, so it is also how to install a newer
release over an older one (a file a newer release drops stays behind;
delete `C:\LANG\PERL16` first for a clean copy). The scripts name
`C:\LANG`, so install there: from anywhere else, run the program by its
full name, or set `PATH` yourself. `scripts/run-dosbox` gives DOSBox-X
the same `C:\LANG`.

## How the scripts work

The scripts are generated from one template,
[`dist16/activate.bat`](../dist16/activate.bat), filled in for each
language by `scripts/dist16 fetch`; a language's own release never
supplies one. `PERL16.BAT`:

1. checks `C:\LANG\PERL16\PERL.EXE` and `C:\LANG\PERL16\LIB\NUL` (a
   directory) exist;
2. calls itself, `CALL C:\LANG\PERL16 GRLANG:SCAN %PATH%;:C:\LANG\PERL16`:
   COMMAND.COM splits `PATH` at its `;`s into the batch parameters, and
   the script `SHIFT`s through them. It finds its own directory (already
   active), or the end marker `:C:\LANG\PERL16` (not active, and `PATH`
   was read whole), or runs out of parameters first: the line was cut,
   so `PATH` was too long, and nothing is changed;
3. tries `SET GRLANGP=%PATH%;C:\LANG\PERL16`, a value as long as the new
   `PATH`, under a longer name, and calls itself again to check that it
   ends in its directory: only then is there room, and it sets `PATH` and
   clears `GRLANGP`.

Every line is checked to fit a batch line when the script is generated.
Because a cut line loses only the end of the parameter list, `PATH` is
never set from a cut line.

## Adding a language

A language package is the release of a GitHub project, a ZIP archive of
one directory, which becomes `C:\LANG\DIR`:

- **One directory.** Every file of the archive is under `DIR/`, a DOS
  name without an extension (`PERL16`, `TCL16`, `WATCOMC`), and nothing is
  at its root: GR-DOS adds `DIR.BAT` there itself.
- **Its program, and what it needs, inside.** `exe=` names the program
  (`PERL.EXE`), and `needs=` each file or directory it needs to run
  (`LIB`), which the script checks before it activates anything. The
  program must find what it needs relative to itself, not through an
  environment variable or a fixed path, so the program runs by its full
  name too.
- **DOS names.** Every file and directory name is 8.3, in capitals, and
  none is a device's; no path under `\LANG\` is longer than DOS's 64
  characters. Its program may not have the name of one of GR-DOS's
  commands or a program in `C:\DOS`, nor another language's: on the
  `PATH` after `C:\DOS`, it would never run.
- **Licenses in its directory.** The package carries its repository's
  license (`license-file=`), and every other notice its files need.
  Under a source license, such as the GPL, the release also has a source
  archive, which the release ZIP ships in `SOURCE\DIR` and `SOURCES.TXT`
  names, like a GPL program's
  ([dist16.md](dist16.md#source-licenses)).

Languages are pinned like the `*16` programs, by
[`scripts/dist16`](dist16.md), but are never discovered: each is a `lang`
line in [`dist16/config`](../dist16/config). perl16's repository has a
`COPYING` that GitHub does not recognize (`NOASSERTION`), so a
`license-override` pins it, by SHA-256, as the GPL version 1 or later:

```text
lang gr-dos/perl16 tag=v0.01 asset=perl16-0.01-dos.zip checksum=perl16-0.01-dos.zip.sha256 dir=PERL16 exe=PERL.EXE needs=LIB license-file=PERL16/COPYING source=perl16-0.01-src.zip source-checksum=perl16-0.01-src.zip.sha256 build=README.md
license-override gr-dos/perl16 GPL-1.0-or-later COPYING sha256=b3b511d19c75500f83604bcb37582d3c28d505dc3484cfd8d4dff801b2cf3e55
lang-notice gr-dos/perl16 PERL16/COPYING the GNU General Public License, version 1, Perl's license
lang-notice gr-dos/perl16 PERL16/PERL.TXT Perl 3.044's README, with its copyright and license
```

| Option | Meaning |
|---|---|
| `tag=TAG` | the release; without it, the latest, which `make dist16-resolve` pins |
| `asset=FILE.zip` | the release's archive (required) |
| `checksum=FILE` | the release's `sha256sum` file of the archive, which must agree |
| `dir=DIR` | the archive's one directory, `C:\LANG\DIR`, and so `C:\LANG\DIR.BAT` (required) |
| `exe=FILE` | its program, in `DIR` (required) |
| `needs=PATH` | a file or directory in `DIR` the program needs (any number) |
| `license-file=PATH` | the package's copy of its repository's license, under `DIR/`, the same text but for its line ends (required, and one of its `lang-notice` lines) |
| `source=FILE` | under a source license: the release's source archive, whose top directory has the license file and `build=` (required then, and only then) |
| `source-checksum=FILE` | the release's `sha256sum` file of `source=` |
| `build=PATH` | the source's build instructions, such as `README.md` |
| `lang-notice REPO PATH WHAT` | a license or notice in the package, which the release ZIP's README carries in full with WHAT it is (any number) |

`make dist16-resolve` checks the license at the release's commit, downloads
the archive (and the source) against GitHub's size and digest and the
checksum files, unpacks it in memory with every check a game package has
([games.md](games.md#how-the-distribution-gets-them)), and the ones above,
and writes to `dist16/lock`, after the games:

```text
lang REPO TAG COMMIT ASSET SIZE SHA256 SPDX LICENSE LICENSE_SHA256 DIR EXE
lang-source REPO ASSET SIZE SHA256 BUILD
file REPO PATH SIZE SHA256
lang-notice REPO PATH WHAT
```

A language that cannot be shipped stops `resolve`, which leaves the lock
as it was. Perl is not rebuilt: the build ships the release's archive,
which must unpack to exactly the files the lock pins, by path, size and
SHA-256. `make` (`scripts/dist16 fetch`) stages them in
`build/linux/dist16/LANG`, with the scripts and `lang.txt`, their
manifest for the CF install. From there:

- **The release ZIP** has them in `LANG`, the sources in `SOURCE\PERL16`,
  and its `README.txt` a *Languages* section, from `scripts/dist16 langs`:
  how to install and activate them, and each language's release, commit,
  archive, source, script and notices. Its notices are in full at the end,
  and `BIN\SOURCES.TXT` has the license and where the source is.
- **A CF install** has them in `C:\LANG`, from `lang.txt`; `deploy-cf`
  checks every file against it, as it does `games.txt`.
- `scripts/dist16 check-dist` checks both: exactly the lock's files and
  the scripts `fetch` wrote, the source, and the notices in full.

To add another, such as a C compiler, add its `lang` and `lang-notice`
lines (and a `license-override` if GitHub does not recognize its
license), run `make dist16-resolve`, and review the lock; its script is
generated like `PERL16.BAT`. Its program needs a HELP topic, or a line in
the `LANG` guide (`help/topics/LANG.txt`): the build fails without one
([help.md](help.md)). A language's repository is never also a
`*16` program in `C:\DOS`: discovery skips it (`skip ... a language
package`), and an `include` or `exclude` of it is a config error. That
is how tcl16 moved from `C:\DOS` to `C:\LANG`: its `lang` line, with no
`needs=`, and its existing `license-override` for the Tcl license:

```text
lang gr-dos/tcl16 tag=v0.03 asset=tcl16-0.03-dos.zip checksum=tcl16-0.03-dos.zip.sha256 dir=TCL16 exe=TCL.EXE license-file=TCL16/TCL16.LIC
lang-notice gr-dos/tcl16 TCL16/TCL16.LIC Tcl16's license, the Tcl license
lang-notice gr-dos/tcl16 TCL16/LICENSE.TXT the notices of everything in TCL.EXE: ...
```

A CF install's update replaces C: whole, so an update to this release
takes `C:\DOS\TCL.EXE` away as it installs `C:\LANG\TCL16`. A script that
ran `TCL` from the default `PATH` now runs `CALL C:\LANG\TCL16` first, or
`C:\LANG\TCL16\TCL.EXE` by its full name.

## Tests

- `make test-dist16` (`tests/dist16/run`, offline): a language resolved
  under a license-override of the GPL, locked, fetched (offline too) with
  its script, `lang.txt` and its source, described in README.txt and
  `SOURCES.TXT`, and checked by `check-dist`; each package, release, lock
  and config refused: a missing program or `needs=`, a file outside its
  directory, a license or notice it lacks, a checksum or source that does
  not match, an override of the wrong bytes, a GPL without an override or
  without source, and a program with the name of a command, a program or
  another language.
- `make test-deploy-cf` (`scripts/deploy-cf-test`, in QEMU): `C:\LANG` has
  every file of `lang.txt` and `C:\AUTOEXEC.BAT` does not name it; then,
  at each boot, `PERL -v` fails before activation and works by full name;
  `C:\LANG\PERL16` activates it once, twice leaving one entry; `PERL -v`
  reports perl16 0.01, Perl 3.0 patch level 44; a script in D: loads
  `abbrev.pl` from `LIB`; a `PATH` of 79 or 100 characters, a full
  environment and a missing `PERL.EXE` are refused with `PATH` unchanged,
  with no `FOR cannot be nested`; and an empty `PATH` becomes
  `C:\LANG\PERL16`. `C:\DOS` has no `TCL.EXE`: `TCL /?` fails before
  activation; `C:\LANG\TCL16\TCL.EXE` runs `/?` and `-e "puts [pwd]"` by
  its full name from D:; `C:\LANG\TCL16` activates it once, twice leaving
  one entry; and `TCL` then runs a script in D:.
  `GWBASIC LANGT` fails before activation; `C:\LANG\GWBASIC\GWBASIC`
  runs `D:\LANGT.BAS` by its full name, and `GWBASIC LANGP.BAS` after
  `C:\LANG\GWBASIC`. GW-BASIC writes to the screen, not to standard
  output, so it runs under `CTTY CON`, and each program writes a file
  of its own with a result of its own (`LANGT.OUT`, fact 7;
  `LANGP.OUT`, fact 6), which the test reads; neither file may be
  there before its run, so neither run passes on an earlier one's file.
- `make test-mkhelp` (`tests/mkhelp/run`, offline): each language's
  program must have a HELP topic ([help.md](help.md)).

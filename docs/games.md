# Games (issue #133)

For a new game port, see the [game integration guide](game-integration.md)
for the release workflow and developer checklist.

GR-DOS's full distribution carries games: the release ZIP's `GAMES`
directory, and `C:\GAMES` on a CF card or hard disk installed with
[`scripts/deploy-cf`](deploy-cf.md):

- Infocom's original Zork I, II and III, from
  [gr-dos/zork123](https://github.com/gr-dos/zork123), played with
  Z16.EXE, the Z-machine interpreter from
  [gr-dos/z16](https://github.com/gr-dos/z16), in `C:\DOS`;
- Rogue 5.4.4, the dungeon game, from
  [gr-dos/rogue16](https://github.com/gr-dos/rogue16), a native DOS
  program that needs no interpreter;
- Sopwith, David L. Clark's biplane game of 1984 (The Author's Edition),
  from [gr-dos/sopwith16](https://github.com/gr-dos/sopwith16), a native
  DOS program for a CGA, EGA or VGA display.

```text
C:\GAMES\ZORK1.BAT       Zork I: The Great Underground Empire
C:\GAMES\ZORK2.BAT       Zork II: The Wizard of Frobozz
C:\GAMES\ZORK3.BAT       Zork III: The Dungeon Master
C:\GAMES\ZORK123\        the story files, README.TXT, LICENSE.TXT,
                         ZORK123.LIC and PROVENAN.TXT
C:\GAMES\ROGUE.BAT       Rogue: Exploring the Dungeons of Doom
C:\GAMES\ROGUE16\        ROGUE.EXE, ROGUE.DOC, README.TXT, COPYING.TXT
                         and ROGUE16.LIC
C:\GAMES\SOPWITH.BAT     Sopwith
C:\GAMES\SOPWITH\        SOPWITH.EXE, README.TXT, COPYING.TXT and
                         SOPWITH.LIC
```

To play, go to the games directory and type a launcher's name:

```bat
CD \GAMES
ZORK1
```

The games are on no boot floppy and no star16 disk, and neither
`C:\GAMES` nor any game's directory is on the `PATH`.

## The package contract

A game package is the release of a GitHub project, a ZIP archive, that
unpacks into the games root as it is, like Sierra's `C:\SIERRA`. It is
the same for a native game and for one that needs an interpreter:

- **Launchers at the root.** One or more DOS batch files, `.BAT`, with
  DOS line ends (CR LF), the only files at the package's root. A launcher
  is run from the games root, uses only relative paths, and returns there,
  as best it can, when the game ends:

  ```bat
  @ECHO OFF
  CD ZORK123
  Z16 ZORK1.Z3
  CD ..
  ```

  zork123's launchers also check that `ZORK123\ZORK1.Z3` is there first,
  and say how to run them if not. A native game's launcher need not
  change directory at all: rogue16's `ROGUE.BAT` runs
  `ROGUE16\ROGUE.EXE %1 ... %9` from the games root, so it is still there
  when the game ends, and the game's exit status is the launcher's.
  sopwith16's `SOPWITH.BAT` does the same.
- **A directory of its own.** The game's files, in one or more
  directories beside the launchers, such as `ZORK123`. Two packages may
  not share a name at the root, launcher or directory.
- **DOS names.** Every file and directory name is 8.3, in capitals, and
  none is a device's (`CON`, `AUX`, `NUL`, ...). Text files have DOS line
  ends. No path under `\GAMES\` is longer than DOS's 64 characters.
- **No interpreter inside.** A game that needs one names it; the
  distribution ships it in `C:\DOS`, on the `PATH`. zork123 needs z16
  v0.02 or later, the first with `GRSAVE` (below). rogue16 and sopwith16 need
  none.
- **Licenses and provenance in its directory.** A package must carry its
  repository's license (`license-file=`, below), so a CF install has it
  beside the game, not only the release ZIP's README; and any other
  notice its files need, such as the story files' own. zork123 keeps
  `LICENSE.TXT`, Microsoft's MIT license of the story files, apart from
  `ZORK123.LIC`, its own MIT license of the launchers and packaging, and
  `PROVENAN.TXT`, where each story file comes from. rogue16 has
  `ROGUE16.LIC`, its own MIT license, and `COPYING.TXT`, every notice
  `ROGUE.EXE` needs (Rogue's BSD license among them). The MIT license
  grants no trademark rights; Zork is named only to say what the games
  are.
- **Source, under the GPL.** A game under a source license, such as the
  GPL, also needs a `dist16.source` in its repository and its complete
  source in its release, as a program does
  ([dist16.md](dist16.md#source-licenses)). sopwith16 is
  `GPL-2.0-or-later`: the release ZIP has its source, and libc16's, in
  `SOURCE\SOPWITH`, and `C:\DOS\SOURCES.TXT` says where they are.
  `SOPWITH.LIC` is the GPL itself, and `COPYING.TXT` has the copyrights
  and libc16's license. Its license covers the game, not GR-DOS or the
  other games.

Moving the whole games root (`C:\GAMES` to `D:\OLD\GAMES`, say) is
supported: the launchers find their directories relative to it. Moving a
game's directory without its launchers is not. There is no general game
launcher or menu.

## Saves: GRSAVE

C: is the distribution's: `deploy-cf update` formats it afresh, `C:\GAMES`
with it. D: and the other data drives are yours, and are never written by
an update. So saves must not go in `C:\GAMES`.

The convention is the environment variable `GRSAVE`, the directory saves
go in. A game saves in a directory of it named after the game's own
directory, so games never share one, and their saves follow them if the
games root moves:

```bat
SET GRSAVE=D:\SAVES
```

| Game | Saves in |
|---|---|
| Zork I, II, III (`C:\GAMES\ZORK123`) | `D:\SAVES\ZORK123\ZORK1.SAV`, `ZORK2.SAV`, `ZORK3.SAV` |
| Rogue (`C:\GAMES\ROGUE16`) | `D:\SAVES\ROGUE16\ROGUE.SAV`, and the score list, `ROGUE.SCR` |
| Sopwith (`C:\GAMES\SOPWITH`) | nothing: it has no saves, writes no files and does not use `GRSAVE` |

- **On a CF install**, `deploy-cf` writes `SET GRSAVE=D:\SAVES` into the
  generated `C:\AUTOEXEC.BAT`, before it calls `D:\AUTOEXEC.BAT`, which
  can change it. z16 creates `D:\SAVES` and the game's directory the
  first time it saves; Rogue when it starts, since it keeps its score
  list there too. `D:\SAVES` survives every update.
- **Unset or empty**, saves go where they always did, in the game's own
  directory, which is how each game finds it: z16 saves in the current
  directory, which zork123's launchers make `ZORK123`; Rogue, whose
  launcher does not change directory, saves its game and its score list
  beside `ROGUE.EXE`, in `ROGUE16`, whatever the current directory is.
  That is fine on a floppy or a disk you manage yourself, but not on a
  CF install's C:.
- **A name typed with a drive or directory** (`A:MINE.SAV`) is used as it
  is; a bare name (`MINE.SAV`) goes in the `GRSAVE` directory too.
- **Set, but not usable** (a missing drive, a write-protected disk, a
  file in the way, or a path longer than DOS's 79 characters), Rogue
  does not start: it says what is wrong and to set `GRSAVE` to a
  directory it can write, or clear it, and exits with errorlevel 1. It
  never saves in `C:\GAMES` instead.

z16 implements it (gr-dos/z16#8; its README's "Save directory"), as does
rogue16 (gr-dos/rogue16#8), and agi16 is to follow (gr-dos/agi16#16). A new interpreter or game should do
the same: read `GRSAVE`, take the name of the directory the game's data is
in, create both when it first saves, and never save in `C:\GAMES` on a CF
install.

### Without a D:, or without a CF install

Keep `GRSAVE` on a disk that is yours, set in your own `AUTOEXEC.BAT`:

```bat
SET GRSAVE=C:\SAVES
```

on a hard disk installed with FDISK, FORMAT and SYS, where nothing
replaces C:; or `SET GRSAVE=B:\` to save on the floppy in B: of a two
floppy system (`B:\ZORK123\ZORK1.SAV`). To install the games yourself,
copy the release ZIP's `GAMES` directory, as it is, anywhere (`C:\GAMES`,
for example), and the programs of its `BIN`, z16's among them, to a
directory on the `PATH`.

### Your own games

Put games you install yourself, and their saves, on D:, not in
`C:\GAMES`: every `deploy-cf update` replaces C:, and with it anything
added there. The same layout works on D:: `D:\GAMES`, with launchers
beside each game's directory, and `GRSAVE` pointing at `D:\SAVES`.

## How the distribution gets them

Game packages are pinned like the `*16` programs, by
[`scripts/dist16`](dist16.md), but are never discovered: each one is a
`game` line in [`dist16/config`](../dist16/config).

```text
game gr-dos/zork123 tag=v0.02 asset=zork123-0.02.zip checksum=zork123-0.02.zip.sha256 requires=gr-dos/z16@v0.02 license-file=ZORK123/ZORK123.LIC
game-notice gr-dos/zork123 ZORK123/LICENSE.TXT Microsoft's MIT license, for the story files
game-notice gr-dos/zork123 ZORK123/ZORK123.LIC zork123's MIT license, for the launchers and the packaging
game-notice gr-dos/zork123 ZORK123/PROVENAN.TXT where each story file comes from: repository, commit, path and SHA-256
game gr-dos/rogue16 tag=v0.03 asset=rogue16-0.03-dos.zip checksum=rogue16-0.03-dos.zip.sha256 license-file=ROGUE16/ROGUE16.LIC
game-notice gr-dos/rogue16 ROGUE16/ROGUE16.LIC rogue16's MIT license, for its own files and the packaging
game-notice gr-dos/rogue16 ROGUE16/COPYING.TXT every notice ROGUE.EXE needs: Rogue 5.4.4's BSD license, rogue16's, libc16's and libkitchen16's
game gr-dos/sopwith16 tag=v0.03 asset=sopwith16-0.03-dos.zip checksum=sopwith16-0.03-dos.zip.sha256 license-file=SOPWITH/SOPWITH.LIC
game-notice gr-dos/sopwith16 SOPWITH/SOPWITH.LIC the GNU General Public License, version 2, of SOPWITH.EXE and the launcher
game-notice gr-dos/sopwith16 SOPWITH/COPYING.TXT the copyrights of SOPWITH.EXE, GPL version 2 or later, and libc16's MIT license
```

A game whose repository's name ends in 16, as gr-dos/rogue16's does, is
also found by `discover`, which would take it for a program: it needs an
`exclude` line too.

| Option | Meaning |
|---|---|
| `tag=TAG` | the release; without it, the latest, which `make dist16-resolve` pins |
| `asset=FILE.zip` | the release's archive (required) |
| `checksum=FILE` | the release's `sha256sum` file of the archive, which must agree |
| `requires=OWNER/NAME@TAG` | a program the launchers run, which the lock must ship at that release or later (any number) |
| `license-file=PATH` | the package's copy of its repository's license, which must be the same text, but for its line ends (required, in the game's directory, and one of its `game-notice` lines) |
| `game-notice REPO PATH WHAT` | a license or notice in the package, which the release ZIP's README carries in full with WHAT it is (any number) |

`make dist16-resolve` reads the release, checks the repository's license
at the release's commit (a `license` of the config, or a
`source-license`, whose source it then checks), downloads the archive
against GitHub's size and digest and the checksum file, unpacks it in
memory, and writes to `dist16/lock`, after the programs:

```text
game REPO TAG COMMIT ASSET SIZE SHA256 SPDX LICENSE LICENSE_SHA256
game-source REPO ASSET SIZE SHA256 BUILD
game-depend REPO DEP TAG COMMIT ASSET SIZE SHA256 SPDX LICENSE LICENSE_SHA256
file REPO PATH SIZE SHA256
game-notice REPO PATH WHAT
```

with one `file` line for each file the archive unpacks, in its order, and
the `game-source` line, and a `game-depend` line for each linked library,
only under a source license. A
game that cannot be shipped stops `resolve`, which then leaves the lock as
it was: it is named in the config, so it is never left out silently.

The archive is read from its central directory, by dist16 itself, never
by unpacking it on disk. It is refused if anything in it is not a plain,
safe file or directory: an absolute path, a drive, a backslash, a `..` or
`.` part, a symbolic link or other special file, a volume label, an
encrypted entry, another compression method than stored or deflate, a
damaged entry (CRC, sizes, or a deflate stream cut short or with data
after it), a name twice, or two names DOS would take for one; if it is
not a plain ZIP: a local header that does not say what the central
directory does (flags, method, CRC, sizes), an entry with a data
descriptor, a central directory not exactly the length its end record
gives, or data after that record; if it is too big: no file may unpack
to more than 16 MiB, nor the archive to more than 32 MiB in all
(`--game-max-file`, `--game-max-total`), checked against the sizes it
declares before anything is inflated, and while inflating, which stops
at an entry's declared size; and if it does not keep
the contract above: a name that is not 8.3 in capitals or is a device's, a
file that is also a directory, an empty directory, a path too long, a file
at the root that is not a `.BAT`, no launcher, a launcher without DOS line
ends, or no directory of the game's files. Between packages and programs:
two packages with a name in common at the root, a launcher with the name
of one of GR-DOS's commands or a program in `C:\DOS` (whatever the
extension, so `MORE.BAT` would be refused), or a `requires=` the lock does
not meet.

The build uses only the lock. `make` (`scripts/dist16 fetch`) downloads
the archive into `build/tools/dist16` if no verified copy is there,
unpacks it only if it gives exactly the files the lock pins, by path, size
and SHA-256, and stages them in `build/linux/dist16/GAMES`, with
`games.txt`, their manifest for the CF install (stamped with the
archive's times). From there:

- **The release ZIP** has them in `GAMES`, and its `README.txt` a *Games*
  section, from `scripts/dist16 games`: each game's release, commit,
  archive URL and SHA-256, the interpreter it needs, its launchers and
  notices, and how saves work. Its notices are in full at the end, with
  the other licenses. A game's source, under a source license, is in
  `SOURCE`, in a directory named after the game's own.
- **The CF distribution**, `build/linux/cf`, has them in `GAMES` with
  `games.txt`, which `deploy-cf` installs as `C:\GAMES` on every
  provision and update.
- **The floppies and star16 disks** do not: game files are never in
  `scripts/dist16 list`, so the floppy manifests (`image/files-*k.txt`)
  and the star16 disks do not change with them.

`scripts/dist16 check-dist` checks the ZIP's tree (`make dist`) and the CF
distribution (`make`): `GAMES` must hold exactly the files the lock pins,
unchanged; the CF one `games.txt`, and the ZIP's README each game and its
notices in full.

To add a game, release it as a package keeping the contract, add its
`game` line (and `game-notice` lines) to `dist16/config`, and run
`make dist16-resolve`. Review the new `game`, `file` and `game-notice`
lines of `dist16/lock`, as for a program ([dist16.md](dist16.md#updating-and-reviewing-an-update)).

## Tests

- `make test-dist16` ([dist16.md](dist16.md#tests)) resolves, locks,
  fetches (offline too) and packages a game against a fake GitHub, checks
  that its files are in no program list, and refuses each archive,
  release, lock and config above.
- `make test-deploy-cf` provisions disk images and boots them in QEMU
  ([deploy-cf.md](deploy-cf.md#tests)). `C:\GAMES` must hold every file
  of `games.txt` unchanged, and `C:\AUTOEXEC.BAT` set
  `GRSAVE=D:\SAVES`. At the first boot, `D:\AUTOEXEC.BAT` runs Zork I and
  III from their launchers in `C:\GAMES`, and Zork II from a copy of the
  games root in `D:\MOVED`, each through `COMMAND /C` with its input from
  a file (z16's stream mode) and its output to COM1. Each must show its
  title and release, save with the name z16 offers in
  `D:\SAVES\ZORK123`, and return to the games directory. The three saves
  must then be Quetzal files on D:, and `fsck.fat` must find D: clean.
  Rogue's launcher runs with `CALL`, under GR-DOS's own `COMMAND`, from
  `C:\GAMES`, each run checked for its exact errorlevel: `ROGUE -s` and
  `ROGUE --presentation=unix -s` (which `ROGUE.BAT` gets as two
  arguments, split at the `=`) must give 0, and `--presentation=bad`, a
  save that is not there and a `GRSAVE` on a drive that is not there 1,
  each leaving the directory `C:\GAMES`; `ROGUE.EXE`, run by its path
  with that `GRSAVE`, must say why it cannot use it. `ROGUE -s` runs
  from `D:\MOVED` too, giving 0 and leaving `D:\MOVED`. Its score list
  must then be in `D:\SAVES\ROGUE16`, not in `C:\GAMES\ROGUE16` or
  `D:\MOVED\ROGUE16`.
  Sopwith's launcher runs with `CALL` too, as `SOPWITH -?`, which shows
  the options, from `C:\GAMES` and from `D:\MOVED`: each run must give
  errorlevel exactly 1, where the command before it gave 0, and leave the
  directory as it was. The game itself is tested in sopwith16.
  After three updates of C:, the second boot restores Zork I's save, with
  the leaflet it carried, and Zork II's, made in `D:\MOVED`, from
  `C:\GAMES`.

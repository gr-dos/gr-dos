# Integrating a game into GR-DOS

Read this guide when planning a new game port, not just when the game is
ready to ship. A successful DOS build is only one part of integration.
The game also needs a release that dist16 can verify, a relocatable
launcher, a place for persistent data, and tests of the installed
package.

[Games](games.md) is the specification of the package, saves and
distribution contract. [dist16](dist16.md) describes the release,
licensing and lock mechanisms. This guide is the workflow for applying
them to a new game.

## 1. Plan the port

- Use the game's own repository and an explicit upstream revision.
  Record the provenance of code, data and each third-party component,
  including artwork, music, sound effects, levels and fonts. Establish
  that the actual material to be shipped may be redistributed; a license
  on the code alone does not establish that for the data. Preserve all
  required notices. Resolve uncertain provenance before committing to
  inclusion in the distribution.
- Establish the minimum CPU, conventional and any extended memory,
  display, input, sound and DOS requirements. Prefer broad hardware
  compatibility, but document what this game actually requires; not
  every game must run on an 8088. Record any differences from upstream
  and any functionality that is unavailable.
- For a native C port using Open Watcom and libc16, follow
  [hello16](https://github.com/gr-dos/hello16) for pinned tools and
  libraries, protected main, CI, VERSION and releases. Adapt its
  single-program release to the game package below. Do not link an
  unapproved runtime; inspect the linked binary and its map. If the
  game needs an interpreter or a separate DOS extender or driver,
  establish its runtime requirements and redistribution terms too.
- Choose the DOS launcher and directory names early. They need not be
  identical to the repository name. Check that both fit 8.3 and do not
  collide with existing games or commands. Plan a separate GR-DOS
  integration PR after the game has a tested, redistributable release.

## 2. Build the game package

For example, a hypothetical native game FOO might release
`foo16-0.01-dos.zip` (tag `v0.01`). Unpacking the ZIP into the games
root must give this layout, without an enclosing directory:

```text
FOO.BAT
FOO/
    FOO.EXE
    README.TXT
    FOO.LIC
    COPYING.TXT
    PROVENAN.TXT
    ... game data ...
```

The license and provenance file names are illustrative (choose the
notices the game actually needs). The package's repository license must
be present inside the game's directory. The executable, game data and
documentation belong there too, not at the ZIP's root. The only files
at the root are one or more launchers. An interpreter-dependent game
ships its data and launchers; the interpreter is a separately shipped
program in `C:\DOS`, not another copy embedded in the game ZIP.

Implement these checks in the game repository's packaging tests:

- Every component of every path is uppercase DOS 8.3, including
  directories, and not a reserved DOS device name. Paths beneath
  `\GAMES\` obey the 64-character limit in the
  [package contract](games.md#the-package-contract). DOS text files
  use CRLF. There are no empty directories, file/directory conflicts or
  duplicate names (including DOS-equivalent names).
- Use a plain ZIP with regular files and directories, stored or
  deflated, forward slashes, and relative paths. No drive prefixes,
  absolute paths, dot or dot-dot components, symlinks, encryption,
  special files or data descriptors. Local and central headers must
  agree, CRCs and sizes must be correct, and the archive must have no
  trailing data. See [how dist16 reads games](games.md#how-the-distribution-gets-them)
  for the full set of restrictions. A successful unzip alone does not
  prove the package is valid for dist16.
- Check unpacked sizes against the current default limits (16 MiB
  per file, 32 MiB total). If a game cannot fit, review a distribution
  change first instead of assuming that the limits can be bypassed.
- Document installation, controls, options, hardware requirements,
  saves, and known limitations in the shipped README.TXT.

### The launcher

The launcher is run in the games root, does not change PATH, and must
work when the entire root is moved to another directory or drive.
Prefer a relative invocation without a change of working directory if
the executable can locate its assets beside itself:

```bat
@ECHO OFF
FOO\FOO.EXE %1 %2 %3 %4 %5 %6 %7 %8 %9
```

This is the pattern used by Rogue and Sopwith. Write the batch file
with CRLF on disk. If the game needs its own directory as the current
directory, change there using a relative path, and return to the games
root as best DOS allows; test both success and failure. Do not let
cleanup commands hide a game's exit status. Do not assume a hardcoded
C: or the presence of a game directory on PATH. See Zork's launchers
for the case where the working directory supplies the data path.

Test argument forwarding through GR-DOS's actual COMMAND.COM, not
only the executable under a host shell. DOS batch argument parsing
may split an option at an equals sign. Rogue v0.03 accounts for this
with its presentation option (gr-dos/rogue16#10).

## 3. Put persistent data outside the system drive

Inventory the files the game reads and writes. Distinguish shipped
assets from save games, high scores, settings, editable levels and
other user data. The system drive's games directory is replaced on
each CF update.

Follow [GRSAVE](games.md#saves-grsave) for every form of persistent
state the game needs. With `GRSAVE=D:\SAVES`, the example game stores
these files in `D:\SAVES\FOO`, using its game directory name, and
creates the directories as needed. Honor alternate values; if unset or
empty, use the traditional game directory. A set but unusable GRSAVE
must produce a clear error and must never silently fall back to a
directory that a CF update will erase. For explicit save filenames,
honor drive- or directory-qualified names and resolve bare names in the
save directory.

Test path handling and failure cases, including a missing drive, a
file where a directory is needed, excessive path lengths, and an
unwritable disk. If the game writes nothing, document that instead of
adding unnecessary GRSAVE machinery (Sopwith does not use it).

## 4. Make a releasable, verifiable archive

Use hello16's release workflow as a starting point: build and test
before publishing, use a DOS-style version (e.g. 0.01) recorded in VERSION, pin tools and
dependencies, and allow failed release jobs to resume without changing
an existing release's bytes. A game package typically has a
`<repo>-<version>-dos.zip` and its `.zip.sha256` asset, rather than
a bare EXE or COM asset. Make the checksum refer to the actual ZIP
uploaded to the release.

Check both the repository's license and the license files in the ZIP.
dist16 reads GitHub's license classification and the license file
at the release's commit, not on main. Keep one unambiguous canonical
license file and preserve supplemental copyrights and licensing in
clearly named notices. For example, Sopwith v0.02 had a second
license file and GitHub did not recognize its GPL license; v0.03
keeps the MIT script notices in NOTICE. This is a detection issue,
not a reason to change anyone's license or remove their notices.
Check that the package's own license copy is byte-identical to the
canonical license, except for line endings.

### Games under a source license

Read [source licenses](dist16.md#source-licenses) before the first
release. The exact license must be allowed by the current dist16/config;
do not infer `-or-later` from the license family reported by GitHub.
If a license is not supported, or cannot be identified correctly,
review the necessary dist16 policy/tooling change before inclusion.

For a source-licensed game, ship the complete corresponding source as
a versioned release asset, with a top-level directory in the archive.
Provide the build instructions and scripts, the canonical license,
and the same dist16.source file as at the tagged commit. Pin the
actual source release of each linked library declared as a dependency,
not merely the library's binary ZIP. Any corresponding source bundled
instead must be complete, documented and match the shipped binary.
Do not use GitHub's generated source archives as release assets.

[Sopwith v0.03's manifest](https://github.com/gr-dos/sopwith16/blob/v0.03/dist16.source)
is a working example:

```text
license GPL-2.0-or-later
source sopwith16-0.03-src.tar.gz
build README.md
depends gr-dos/libc16 v1.00 libc16-1.00-src.tar.gz
```

Use the game's actual license, version, build file and libraries.
There must be no `notice` directive in a game's dist16.source:
notices are packaged inside the game ZIP and named by game-notice in
the distribution config. For source-licensed games, all shipped EXE
and COM files are also checked for the Open Watcom runtime banner;
linking the Open Watcom runtime is not permitted under that contract.

Make the release job check that the manifest, VERSION, exact
dependency pins, source archive contents and build documentation
agree before publication. Include the SHA-256 files for the
published artifacts, following Sopwith's release pattern.

### Test what will actually be published

Build the binary and run the game's regression tests. Then build the
release ZIP and, separately, test it after unpacking into a clean DOS
environment. Compare two clean package builds where reproducibility is
practical. Check every archive against the package contract and verify
the release's source and license files as well as the executable.
Sopwith's `make test-dist` does package checks, a reproducibility
check and an installed-package test in DOSBox-X. Implement an
equivalent pre-publication check in the game project; the final
dist16 resolver check happens against the published assets.

The package test should exercise a deterministic noninteractive
invocation if practical (help, version, or a game-specific smoke
test). Check output that identifies the game and its exact documented
exit status. In DOS, `IF ERRORLEVEL n` means at least n, so a test for
status 1 must reject status 2 or higher as well. Start with a known
different errorlevel so a failed launch that leaves an old status
cannot falsely pass.

Separately test gameplay, graphics, inputs, sound, timing and recovery
from errors. Test the documented minimum memory with an actual
constraint; fail the test if it cannot set or verify that constraint.
Record what has been tested on emulators versus physical hardware;
do not claim hardware support on the basis of an unrelated machine.

## 5. Add the published release to GR-DOS

Game packages are explicitly selected in [dist16/config](../dist16/config).
Use the real published tag, asset names and license paths. For the
hypothetical FOO example:

```text
exclude gr-dos/foo16 a game package (dist16/config game), in GAMES
game gr-dos/foo16 tag=v0.01 asset=foo16-0.01-dos.zip checksum=foo16-0.01-dos.zip.sha256 license-file=FOO/FOO.LIC
game-notice gr-dos/foo16 FOO/FOO.LIC the game's repository license
game-notice gr-dos/foo16 FOO/COPYING.TXT the game and linked-library notices
game-notice gr-dos/foo16 FOO/PROVENAN.TXT where the game data comes from
```

The exclude is for repositories that would otherwise be discovered
as programs (e.g. foo16); a game repository not discovered as a
program does not need it. The license-file path must be a file
inside the game's directory and have its own game-notice line. Name
all other notices that need to be shipped. Add `requires=REPO@TAG`
if the launcher runs a separately shipped program (for example Zork
requires z16 with GRSAVE support). This is not a substitute for
the corresponding-source dependencies in dist16.source.

Run from the GR-DOS checkout:

```sh
make dist16-resolve
git diff -- dist16/config dist16/lock
make dist16-check
```

Run dist16-resolve alone: it rewrites the lock, while other make
goals can read the lock. Do not combine it with build or test goals.
Review the resolver report and every changed lock entry, including
unrelated program updates; do not include unintended version bumps.
The new game entry should name the release tag, commit, asset and
checksums; inspect every file and game-notice line. For a source
license, also inspect game-source and every game-depend line.
A game that fails resolution must stop it, leaving the previous lock
unchanged. Fix the release or the integration config; do not edit
the generated lock to get past a failed check. If a release is
wrong, publish a corrected version instead of replacing pinned assets.

Update [games.md](games.md) for the installed layout, license,
runtime requirements, saves and tests, and other user-facing
documentation as needed. The release README's games section is
generated from the lock, so check the generated result rather than
duplicating it by hand.

## 6. Test the distribution

The port's own tests do not replace GR-DOS's distribution tests.
Follow [the existing games tests](games.md#tests) and
[CF deployment tests](deploy-cf.md#tests). Add a game-specific
CF boot smoke test (or a documented alternative if the game has no
noninteractive mode) and run the relevant tests:

```sh
make
make test-dist16
make test-deploy-cf
make dist
make test
```

Check the following in the integration PR:

- The release ZIP and CF tree contain the exact locked game files
  and license notices; the CF games.txt manifest includes them.
  Neither the game nor its game-specific files appear in the
  program list, C:\DOS, boot floppy manifests or star16 disks.
  Neither the games root nor the game directory is on PATH.
- The generated release README identifies the pinned release, asset,
  checksum, launcher, runtime requirement and notices correctly.
  For a source license, the release ZIP has the correct source and
  library archives in SOURCE/FOO (the game directory name; it
  must not collide with a sourced program or language's directory).
  Both the README and C:\DOS\SOURCES.TXT must contain the full
  corresponding-source entry for this game, not merely a matching
  hash elsewhere. Check the archived license, source URLs, names,
  paths and every dependency.
- The locked build uses the verified assets without needing to
  resolve again; use the cached artifacts for an offline check.
- From C:\GAMES in GR-DOS's COMMAND.COM, invoke the packaged
  launcher with CALL, check identifying output and exact status,
  including relevant error cases, and check the current directory
  afterward. Repeat with the whole games root copied to D:\MOVED.
- For games with persistent state, create data under D:\SAVES
  (or a configured alternative), ensure it is not saved in the
  game installation, perform a CF update and verify the game
  can read the preserved data. For a game that writes nothing,
  verify that the installed-package tests leave no persistent files.

## Integration checklist

Copy this checklist to the port or distribution integration issue:

- [ ] Upstream revision, code/data provenance and redistribution terms
      established; all applicable notices identified.
- [ ] Hardware/DOS requirements and intended runtime dependencies documented.
- [ ] DOS ZIP layout, names, line endings, size and archive format checked.
- [ ] Launcher relocatable, arguments and exit status tested under DOS.
- [ ] GRSAVE implemented and tested, or absence of persistent writes documented.
- [ ] Release tag/version, binary ZIP, checksum and license verified.
- [ ] Complete corresponding source, manifest and linked source
      dependencies verified if required.
- [ ] Port regression tests and installed-package tests pass; hardware
      verification status documented.
- [ ] Published game selected explicitly in dist16/config; lock regenerated
      and reviewed, with no unrelated changes.
- [ ] Games documentation, generated README and source attribution checked.
- [ ] Distribution build, package and CF tests pass, including relocation
      and persistence across updates where applicable.
- [ ] No changes to PATH or the boot floppy manifests; no game payload
      on star16 disks.

## Reference implementations

| Game | What to borrow |
|---|---|
| [sopwith16](https://github.com/gr-dos/sopwith16) | Native game, GPL corresponding source, reproducible DOS ZIP, minimum-memory and gameplay tests, package launcher tests. See [port PR #2](https://github.com/gr-dos/sopwith16/pull/2) and [distribution PR #154](https://github.com/gr-dos/gr-dos/pull/154). |
| [rogue16](https://github.com/gr-dos/rogue16) | Native game with saved games and scores, GRSAVE error handling, relative launcher and DOS argument forwarding. |
| [zork123](https://github.com/gr-dos/zork123) and [z16](https://github.com/gr-dos/z16) | Interpreter-dependent game packages, multiple launchers, data provenance, saves surviving CF updates. |
| [hello16](https://github.com/gr-dos/hello16) | General repository, toolchain, CI and release engineering conventions (adapt the artifact layout for a game). |

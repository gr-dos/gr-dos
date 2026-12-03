# MEM /CLASSIFY and /PAGE (issue #124)

GR-DOS's `MEM.EXE` is MS-DOS 4.00's MEM ([m4-utilities.md](m4-utilities.md)),
with `/HUMAN` (issue #89) and two more switches of GR-DOS's own
(`patches/utilities/0005-mem-classify.patch`):

```
MEM [/PROGRAM | /DEBUG | /CLASSIFY] [/HUMAN] [/PAGE]
```

- `/CLASSIFY`, or `/C`, adds DOS's memory up by what uses it, a line
  each, where `/PROGRAM` lists it block by block: to see what each driver
  and resident program costs on a machine where a program no longer fits.
- `/PAGE`, or `/P`, waits for a key after each screen, with any of the
  other switches.

Without them MEM's output is unchanged. MS-DOS 5 and 6 have switches of
these names; GR-DOS's were written from MS-DOS 4.00's MEM and SYSINIT, not
from theirs, nor from FreeDOS's MEM, and the lines are not the same
([Compared with MS-DOS 6.22](#compared-with-ms-dos-622)).

```
C:\>MEM /C

Modules using memory below 1 MB:

  Name          Total        Conventional    Upper Memory   Type
  ────────  ──────────────  ──────────────  ──────────────  ──────────────────
  SYSTEM       1792   (2K)     1792   (2K)        0   (0K)  Vectors, BIOS data
  IO           9584   (9K)     9584   (9K)        0   (0K)  System Program
  GRDOS       36448  (36K)    36448  (36K)        0   (0K)  System Program
  DISPLAY     18176  (18K)    18176  (18K)        0   (0K)  DEVICE=
  PRINTER     15184  (15K)    15184  (15K)        0   (0K)  DEVICE=
  SYSTEM       2096   (2K)     2096   (2K)        0   (0K)  FILES=
  SYSTEM        496   (0K)      496   (0K)        0   (0K)  FCBS=
  SYSTEM      16000  (16K)    16000  (16K)        0   (0K)  BUFFERS=
  SYSTEM       2304   (2K)     2304   (2K)        0   (0K)  LASTDRIVE=
  SYSTEM       4448   (4K)     4448   (4K)        0   (0K)  STACKS=
  SYSTEM         16   (0K)       16   (0K)        0   (0K)  System Data
  COMMAND      6032   (6K)     6032   (6K)        0   (0K)  Program
  FASTOPEN    10384  (10K)    10384  (10K)        0   (0K)  Program
  SHARE        5360   (5K)     5360   (5K)        0   (0K)  Program
  Free       526016 (514K)   526016 (514K)        0   (0K)

Memory Summary:

  Type of Memory        Total            Used            Free
  ────────────────  ──────────────  ──────────────  ──────────────
  Conventional       654336 (639K)   128320 (125K)   526016 (514K)
  Upper                   0   (0K)        0   (0K)        0   (0K)
  Total below 1 MB   654336 (639K)   128320 (125K)   526016 (514K)

  Largest free conventional memory block   525856 (514K)
```

MEM's summary follows, as after `/PROGRAM`: total memory, bytes
available, largest executable program size, and the EMS and extended
memory. `/HUMAN` changes that summary only.

## What is counted, and as whose

Every size is in bytes, then the nearest KiB as `(nK)`. A block counts
with the 16 bytes of its header (its memory control block), which belong
to whoever has the block. So nothing is counted twice or left out: the
lines add up to Conventional's total, which is the memory the BIOS gave
DOS, INT 12h's size, the summary's "bytes available". (MEM's "total
memory" also has the BIOS's extended data area, above that, when there is
one: 1 KB in QEMU.)

| Lines | What | How MEM knows |
|---|---|---|
| `SYSTEM`, Vectors, BIOS data | the interrupt vectors, and the BIOS's and DOS's data areas: 700h bytes | fixed addresses, as `/PROGRAM` shows them |
| `IO`, `GRDOS`, System Program | IO.SYS, to DOS's data segment; the kernel, GRDOS.SYS, to the first memory control block | DOS's list of lists (INT 21h function 52h), as `/PROGRAM` |
| a driver's name, `DEVICE=` or `IFS=` | each driver CONFIG.SYS loaded, a line each | the entries SYSINIT writes for MEM in the block it owns (`BIOS/DEVMARK.INC`), with the driver's file name |
| `SYSTEM`, `FILES=`, `FCBS=`, `BUFFERS=`, `LASTDRIVE=`, `STACKS=`, `INSTALL=` | what each setting costs | the same entries |
| `SYSTEM`, System Data | the rest of SYSINIT's blocks: their headers, and whatever is not such an entry | |
| a program's name, Program | everything a program has: itself, its environment, and what it allocated. COMMAND, resident programs (TSRs), programs `INSTALL=` loaded | the blocks' owner, and the name DOS 4 writes in the header of the program's own block |
| `?XXXX`, Program or Unknown owner | blocks of the owner at segment XXXX, which has no name, or is no program | see below |
| (no name), Not managed by DOS | conventional memory that DOS's chain does not reach | the chain ends below INT 12h's size |
| `Free` | the free blocks, and MEM's own | owner 0, or MEM's segment |

**The kernel is GRDOS on GR-DOS.** GR-DOS's kernel is GRDOS.SYS
([grdos-sys.md](grdos-sys.md)), so its line is `GRDOS`. MEM asks the
kernel's identification call ([grver.md](grver.md)), twice, as GRVER
does; on any other DOS, MS-DOS 4.00 for one, the line is `MSDOS`.
`/PROGRAM` and `/DEBUG` are as they were, and say MSDOS.

**MEM's own memory is free.** MEM's program and its environment are free
again as soon as it ends, so `/CLASSIFY` counts them as free, and the
largest free block is as if MEM were not there. "Largest executable
program size", which MEM has always shown, is the block MEM itself got:
smaller than the largest free block by MEM's environment (and its
header) when that is just below it.

**The free memory may be in pieces.** `Free` is all of it; the largest
free conventional memory block is what one program could get. A block is
free blocks next to each other, which DOS joins when it allocates: the
headers between them become part of it, so it is their paragraphs and a
paragraph for each header after the first. That holds for a free block
of no paragraphs too, which is only a header.

**SYSINIT's entries are checked, not trusted.** An entry is followed only
if it is where its own segment field says it is (SYSINIT sets it to the
next paragraph), ends within the block, and has a letter for its type.
From the first that does not, the rest of the block is System Data. So a
block of owner 8 that has no entries, or another DOS's, is System Data as
a whole, not rubbish. The entry for `INSTALL=` is rarely to be seen: the
programs `INSTALL=` loads are Program lines of their own.

**No name is made up.** A block's owner is a program if the paragraph
before the owner's segment is a memory control block that says the
segment owns itself, as that of every program DOS loads does. Its name is
then what DOS 4 wrote there when it loaded it, the file's name, up to a
blank or control character. Otherwise the line is `?XXXX`, the owner's
segment in hex: Program if it is a program without a name, Unknown owner
if not, such as a block whose owner has ended without freeing it. MEM
does not look for a name elsewhere.

**Two programs of one name are two lines**, a second COMMAND for example:
the lines are per owner, not per name. The table holds 48 lines; were
there more, the last would be `(others)`, with the rest.

**A damaged chain.** If a header in the chain is not one, MEM stops
there, counts the conventional memory from there on as Not managed by
DOS, and says "Memory control blocks destroyed" after the lines.
(`/PROGRAM` and `/DEBUG` do not check.)

## Upper memory

MS-DOS 4 has no upper memory blocks: no `DOS=UMB`, and none of MS-DOS 5's
calls for them (INT 21h function 58h, subfunctions 2 and 3), which MEM
does not make. On GR-DOS as it is, the Upper Memory column and the Upper
line are zeros, and no largest free upper block is shown.

But a memory manager can give DOS upper memory by linking blocks above
conventional memory to DOS's chain, which is how MS-DOS 5 itself does it,
and DOS 4 then allocates from them like any other. `/CLASSIFY` follows
the chain wherever it goes, so it counts them:

- a block whose header is at or above the top of conventional memory
  (INT 12h's size) is upper memory, its owner's or free;
- the adapters' address space between the two is in the chain as a block
  that SYSINIT "owns" (owner 8), so that DOS steps over it: one that
  begins in the last paragraph of conventional memory and reaches above
  it, or one above the top named `SC` (MS-DOS 5's name for them): `SC`
  and nothing more, the rest of the name NULs or blanks. Neither is
  memory: only the header of the first, which is conventional memory, is
  counted, as System Data. Any other block of owner 8 above the top, one
  named `SCSI` say, is memory, and System Data;
- "Largest free upper memory block" is shown when the chain has anything
  above the top.

This is as far as MEM can go without knowing the memory manager. One
that keeps its upper memory out of DOS's chain is not seen.

## /PAGE

Every line MEM writes is a message; with `/PAGE` each one written to
standard output is counted, and the line that would fill the screen is
"Press any key to continue . . ." instead, after which MEM waits for a
key (INT 21h function 08h, so from standard input). The screen's lines
are the BIOS's (0040:0084, where an EGA or later BIOS keeps the last
row), or 25 where that is not set, as on a PC or XT with an MDA or CGA.

It waits only when standard output is the console: a device that is the
console output device (IOCTL, INT 21h function 4400h, bits 7 and 1).
Redirected to a file, a pipe, NUL, a printer or a serial port
(`MEM /C /P >FILE`, `| MORE`, `>NUL`, `>PRN`, `>AUX`), MEM does not stop,
writes no prompt, and reads no key. After `CTTY AUX` the serial port is
the console, as DOS has it, and MEM pages there.

## The switches

`/CLASSIFY` and `/C`, `/PAGE` and `/P`, in either case; MEM's parser
takes no other abbreviation (`/CL` is "Invalid switch"). Only one of
`/PROGRAM`, `/DEBUG` and `/CLASSIFY` may be given, and each switch once:
otherwise "Too many parameters", as for `/PROGRAM /DEBUG` before.

In MS-DOS 5, `/P` was `/PROGRAM`; in MS-DOS 6 it is `/PAGE`, as here.
MS-DOS 4.00's MEM had no `/P`.

## Size, and the 8086

MEM is compiled for the 8086, as before (`wcc -0`), and uses nothing an
8088 or a NEC V20 lacks. `/CLASSIFY` allocates no memory: its table is
960 bytes of MEM's own uninitialised data. MEM.EXE is 17,030 bytes
(12,944 before), 4 KB more on a floppy, and needs about 5 KB more memory
to run, 21 KB in all. The 360 KB disk, whose files are frozen
([m5-utilities.md](m5-utilities.md#floppies)), has the room.

## Compared with MS-DOS 6.22

MS-DOS 6.22's `MEM /C` is the model, not the specification; nothing of
its output is tested against, as nothing of GR-DOS's layout is its.

| | MS-DOS 6.22 | GR-DOS |
|---|---|---|
| Kernel | one `MSDOS` line, with IO.SYS, the data areas and CONFIG.SYS's settings | `IO`, `GRDOS`, and a line for each setting, with a Type column |
| Drivers | a line each, by file name | the same |
| Programs | a line each | the same; nameless and foreign owners as `?XXXX` |
| MEM itself | counted as free | the same |
| Numbers | with thousands separators | without, as MEM's summary has always been |
| KiB | nearest | the same |
| Conventional total | INT 12h's size | the same |
| Upper memory | DOS's own UMBs, and `LOADHIGH` regions | the chain's blocks above INT 12h's size, if any |
| Extended, EMS, XMS | in the summary table | MEM 4.00's lines, after the table |
| `/P` | `/PAGE` | the same |

## Tests

`make test-mem-classify` (`scripts/mem-classify-test`) boots a 512 MB CF
install in QEMU once for each scenario, with its own CONFIG.SYS and
D:\AUTOEXEC.BAT. Two programs are built for it with Open Watcom's
assembler, independently of MEM (`tests/mem-classify`):

- `MCBDUMP.COM` writes DOS's memory control blocks as they are, in hex:
  each header, SYSINIT's entries in its blocks, and the paragraph before
  each owner.
- `MEMFIX.COM` leaves things in memory. Copied as `TSRA.COM` and so on,
  as DOS names memory after the file, it stays resident in a given size,
  with or without its environment; splits the free memory in two; leaves
  a block whose owner is no program; sets the BIOS's memory size; lays
  out upper memory as MS-DOS 5 does; and, resident, turns the last
  paragraph of its block into a free block of no paragraphs while another
  program runs (DOS itself would join such a block to the free memory
  after it before MEM could see it).

The test classifies MCBDUMP's blocks itself, in Perl, by the rules above,
and every line of `MEM /C` must be what that gives: each module's name,
type and bytes, the free memory, the summary and the largest free blocks.
MCBDUMP's own memory counts as free there, as MEM's does in MEM, so both
see the same. The lines must add up to INT 12h's size, the KiB be the
bytes' nearest, and no line be longer than 79 columns. `MEM`,
`MEM /PROGRAM` and `MEM /DEBUG` must be as they were: the summary's lines,
and every block listed at its address with its size.

| Scenario | Memory | Checks, besides those |
|---|---|---|
| `plain` | a one-line CONFIG.SYS | no upper memory: zeros, and no largest upper block |
| `config` | `FILES=`, `FCBS=`, `BUFFERS=`, `LASTDRIVE=`, `STACKS=`, DISPLAY.SYS, PRINTER.SYS, FASTOPEN and SHARE `INSTALL=`ed | a line for each; the switches, in both cases and spellings, and their errors; `/PAGE` |
| `tsr` | three resident programs, one without its environment; an environment of 2 KB | each program's bytes: its block, and its environment's |
| `fragment` | free memory in two pieces; a block whose owner is no program | `?XXXX`, Unknown owner, 1040 bytes; the largest free block is less than the free memory |
| `zerofree` | a free block of no paragraphs just below MEM's own memory | the largest free block has the header's paragraph after it, worked out from the addresses |
| `low256` | a machine of 256 KB | Conventional is 262144 |
| `upper` | 512 KB, and upper memory above it: an `SC` block, a block of owner 8 named `SCSI`, a program's block, a free one | the program's line has both; the free and largest upper memory; the `SC` block is not counted, the `SCSI` one is |
| `unmanaged` | the BIOS says 640 KB, DOS's chain ends at 512 KB | 131072 bytes Not managed by DOS |

`low256`, `upper` and `unmanaged` boot through `LOWMEM.COM`, the master
boot record of [config-include.md](config-include.md)'s low memory test,
which sets the BIOS's memory size. QEMU has no upper memory to give, so
`upper` builds MS-DOS 5's layout in the conventional memory above 512 KB,
which DOS was not told of: to MEM it is the same thing.

`/PAGE` is tested in `config`. On the console, with the keys from a file
(`MEM /C /P <D:\KEYS.IN`): COM1, which `CTTY AUX` makes the console, where
the prompt must be every 25th line and the other lines the unpaged
output; and the screen, whose last 24 lines must be those of the paged
output. Not on the console, with no keys to read, so that a wait would
be the test's timeout: `>AUX`, `>NUL`, `>PRN` and a file must have the
unpaged output, or nothing, and no prompt. `make test-utils` runs
`MEM /CLASSIFY` on the floppy too, and `make test-grver` on MS-DOS 4.00's
kernel, where the kernel's line must be `MSDOS`.

Not tested, as DOS itself would not survive them: a damaged chain. Not
tested here at all: a real memory manager's upper memory, and real
machines.

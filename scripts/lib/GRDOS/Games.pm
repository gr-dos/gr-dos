package GRDOS::Games;

# 5.36, as scripts/deploy-cf, which runs under sudo with the system perl,
# uses this too. Core Perl only.
use v5.36;
use Exporter qw( import );

our @EXPORT_OK = qw( dos_name_ok games_path_problem read_games_manifest $MAX_PATH );

# ABSTRACT: GR-DOS's game packages: DOS path rules and the games.txt manifest (issue #133)

=head1 DESCRIPTION

Shared by F<scripts/dist16>, which writes F<games.txt>, and
F<scripts/deploy-cf> and F<scripts/run-dosbox>, which read it, so all
three take the same paths: see F<docs/games.md>.

=over 4

=item dos_name_ok NAME

True if NAME is a file or directory name DOS can have: 8.3, in capitals,
of DOS's file name characters, and not a device's (CON, AUX, NUL, ...).
So never empty, C<.> or C<..>.

=item games_path_problem PATH

Why PATH is not the path of a game file under F<GAMES>, as F<games.txt>
gives it (F<GAMES/ZORK123/ZORK1.Z3>), or undef: it must be F<GAMES>, then
one or more parts that are each C<dos_name_ok>, separated by C</>, and
F<\GAMES\...> must be at most C<$MAX_PATH> (64) characters, DOS's limit.

=item read_games_manifest FILE

The lines of a F<games.txt> (as F<manifest.txt>'s: SHA-256, size,
attributes, date and time, path), each checked, as hashes C<{ sha256,
size, attrs, stamp => [Y, M, D, h, m, s], path }> in its order. Dies,
with the file and line, on a malformed line, a bad path, a path twice
(ignoring case) or a path that is both a file and a directory.

=back

=cut

our $MAX_PATH = 64;

my $CHAR = q{[A-Z0-9_$~!#%&'(){}^@`-]};
my %DEVICE = map { $_ => 1 } qw( CON PRN AUX NUL CLOCK$ COM1 COM2 COM3 COM4 LPT1 LPT2 LPT3 );

sub dos_name_ok ($name) {
  return 0 unless defined $name && $name =~ /\A(?:$CHAR){1,8}(?:\.(?:$CHAR){1,3})?\z/;
  return !$DEVICE{$name =~ s/\..*//r};
}

sub games_path_problem ($path) {
  my @parts = split m{/}, $path, -1;
  return "$path is not under GAMES" unless @parts >= 2 && $parts[0] eq 'GAMES';
  for my $p (@parts[1 .. $#parts]) {
    return "$path: \"$p\" is not a DOS 8.3 name in capitals, or is a device's" unless dos_name_ok($p);
  }
  return "$path is longer than DOS's $MAX_PATH characters" if length("\\$path") > $MAX_PATH;
  return undef;
}

sub read_games_manifest ($file) {
  open my $fh, '<:raw', $file or die "$file: $!\n";
  my(@lines, %file, %dir);
  my $n = 0;
  while(my $line = <$fh>) {
    $n++;
    chomp $line;
    my($sha, $size, $attrs, @stamp) = $line =~
      /\A([0-9a-f]{64})  (\d+)  ([-RHSA]{4})  (\d{4})-(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d)  (\S+)\z/
      or die "$file:$n: malformed line\n";
    my $path = pop @stamp;
    if(my $why = games_path_problem($path)) { die "$file:$n: $why\n" }
    my $key = lc $path;
    die "$file:$n: $path is listed twice, or is also a directory\n" if $file{$key}++ || $dir{$key};
    my @parts = split m{/}, $key;
    for my $k (1 .. $#parts - 1) {
      my $d = join '/', @parts[0 .. $k];
      die "$file:$n: $path is under " . uc($d) . ", which is a file\n" if $file{$d};
      $dir{$d} = 1;
    }
    push @lines, { sha256 => $sha, size => $size, attrs => $attrs, stamp => \@stamp, path => $path };
  }
  die "$file lists no files\n" unless @lines;
  return \@lines;
}

1;

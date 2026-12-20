use strict; use warnings;
use IO::Socket::UNIX;
use IO::Socket::IP;
my $sock_path = $ARGV[0] // die "no path";
my $host = $ARGV[1] // die "no host";
my $port = $ARGV[2] // die "no port";
unlink $sock_path;
my $srv = IO::Socket::UNIX->new(Local => $sock_path, Type => SOCK_STREAM, Listen => 32) or die "listen: $!";
chmod 0666, $sock_path;
$SIG{CHLD} = 'IGNORE';
while (my $c = $srv->accept) {
  my $u = IO::Socket::IP->new(PeerHost => $host, PeerPort => $port, Proto => 'tcp') or do { close $c; next; };
  my $pid = fork();
  next if $pid;
  close $srv;
  while (1) {
    my $r = '';
    vec($r, fileno($c), 1) = 1; vec($r, fileno($u), 1) = 1;
    next unless select(my $rd = $r, undef, undef, 30);
    for my $fh ($c, $u) {
      if (vec($rd, fileno($fh), 1)) {
        my $buf; my $n = sysread($fh, $buf, 65536);
        exit 0 unless $n;
        my $o = ($fh == $c) ? $u : $c;
        syswrite($o, $buf);
      }
    }
  }
}

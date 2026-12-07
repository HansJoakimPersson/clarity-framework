use strict;
use warnings;
use POSIX qw(setsid WIFEXITED WEXITSTATUS WIFSIGNALED WTERMSIG);
my ($seconds, @cmd) = @ARGV;
die "invalid timeout or command\n" unless defined $seconds && $seconds =~ /^\d+$/ && @cmd;
my $pid = fork();
die "fork: $!\n" unless defined $pid;
if ($pid == 0) { setsid() != -1 or die "setsid: $!\n"; exec @cmd; die "exec: $!\n"; }
my $timed_out = 0;
my $interrupted = 0;
sub stop_group { kill 'TERM', -$pid; kill 'TERM', $pid; }
local $SIG{ALRM} = sub { $timed_out = 1; stop_group(); alarm 5; $SIG{ALRM} = sub { kill 'KILL', -$pid; kill 'KILL', $pid; }; };
local $SIG{INT} = local $SIG{TERM} = sub { $interrupted = 1; stop_group(); alarm 5; $SIG{ALRM} = sub { kill 'KILL', -$pid; kill 'KILL', $pid; }; };
alarm $seconds;
my $got;
do { $got = waitpid($pid, 0); } while ($got == -1 && $!{EINTR});
my $status = $?;
alarm 0;
if ($timed_out || $interrupted) { kill 'KILL', -$pid; exit($interrupted ? 130 : 124); }
exit 125 if $got != $pid;
exit WEXITSTATUS($status) if WIFEXITED($status);
exit 128 + WTERMSIG($status) if WIFSIGNALED($status);
exit 125;

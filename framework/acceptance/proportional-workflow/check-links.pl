use strict;
use warnings;
use File::Find;
use File::Basename qw(dirname);
# Deliberately limited to inline Markdown links in the synthetic fixtures; no remote requests.
my $root = shift @ARGV or die "root required\n";
my @files = ("$root/README.md");
find(sub { push @files, $File::Find::name if /\.md\z/ && -f $_ }, "$root/docs");
my $bad = 0;
for my $file (@files) {
    next unless -f $file;
    open my $fh, '<', $file or die "$file: $!\n";
    my $fenced = 0;
    while (<$fh>) {
        if (/^\s*(?:```|~~~)/) { $fenced = !$fenced; next; }
        next if $fenced;
        while (/\]\(<?([^\s)>]+)>?(?:\s+"[^"]*")?\)/g) {
            my $link = $1;
            next if $link =~ /^(?:[a-z][a-z0-9+.-]*:|#)/i;
            $link =~ s/#.*$//;
            $link =~ s/%([0-9a-f]{2})/chr(hex($1))/ige;
            next if $link eq '';
            if ($link =~ m{^/} || !-e dirname($file)."/$link") {
                warn "Unresolved fixture link: $file:$.: $link\n"; $bad++;
            }
        }
    }
    close $fh;
}
exit($bad ? 1 : 0);

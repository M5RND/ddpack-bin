#!/usr/bin/env perl
#----------------------------
# M5RND © 2026 | MIT License
#----------------------------
use strict;
use warnings;

# ABSTRACT: Generate hex string from the file contents.

my $filepath = shift @ARGV;
die "Usage: $0 <filepath>\n" unless $filepath;

local $/;
open my $fh, '<', $filepath or die "Cannot open file: $!";
binmode $fh;  # Read raw bytes, no utf8 decoding needed.
my $data = <$fh>;
close $fh;

print unpack("H*", $data);  # No newlines needed

__END__

=head1 NAME

bin-to-hex.pl - Bin-to-Hex Dumper

=head1 SYNOPSIS

./bin-to-hex.pl <filepath> > <output-filepath>

=head1 DESCRIPTION

How to reconstruct the binary data:

sub reconstruct {
    # Read the hex string from the DATA section
    my $hex_string = do { local $/; <DATA>; };

    close DATA; # Kind of best practice

    # Ensure there are no whitespaces
    $hex_string =~ s/\s+//g;

    # Convert the hex string back to binary
    return pack("H*", $hex_string);
}

=cut

#!/usr/bin/perl
# Write BerkeleyDB files using the old-style 1.8x HASH/BTREE/RECNO
# Perl interface, but your Perl build's version of libdb.
# Use on anything where the BerkeleyDB module isn't available.

use DB_File;

my $filename = 'DB_File_HASH';
my %hash;
tie(%hash, 'DB_File', $filename, O_CREAT|O_RDWR, 0666, $DB_HASH)
    or die "failed to create $filename: $!\n";
$hash{apple} = "green";
$hash{strawberry} = "red";
$hash{melon} = "yellow";
$hash{grape} = "purple";
$hash{blueberry} = "blue";
untie %hash;

my $filename = 'DB_File_BTREE';
my %btree;
tie(%btree, 'DB_File', $filename, O_CREAT|O_RDWR, 0666, $DB_BTREE)
    or die "failed to create $filename: $!\n";
$btree{apple} = "green";
$btree{strawberry} = "red";
$btree{melon} = "yellow";
$btree{grape} = "purple";
$btree{blueberry} = "blue";
untie %btree;

# RECNO is just a list of \n-terminated lines. Often indistinguishable
# from plain text.

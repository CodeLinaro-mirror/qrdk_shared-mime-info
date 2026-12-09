#!/usr/bin/perl
# Create hash/btree/queue Berkeley DB test databases using the more
# modern BerkeleyDB perl module.

use BerkeleyDB;

my $filename = 'BerkeleyDB_Hash';
my %hash;
tie(%hash, 'BerkeleyDB::Hash',
        -Filename => $filename,
        -Flags => DB_CREATE,
    ) or die "failed to create $filename: $!\n";
$hash{apple} = "green";
$hash{strawberry} = "red";
$hash{melon} = "yellow";
$hash{grape} = "purple";
$hash{blueberry} = "blue";
untie %hash;

my $filename = 'BerkeleyDB_Btree';
my %btree;
tie(%btree, 'BerkeleyDB::Btree',
        -Filename => $filename,
        -Flags => DB_CREATE,
    ) or die "failed to create $filename: $!\n";
$btree{apple} = "green";
$btree{strawberry} = "red";
$btree{melon} = "yellow";
$btree{grape} = "purple";
$btree{blueberry} = "blue";
untie %btree;

my $filename = 'BerkeleyDB_Queue';
my @queue;
tie(@queue, 'BerkeleyDB::Queue',
        -Filename => $filename,
        -Flags => DB_CREATE,
    ) or die "failed to create $filename: $!\n";
push(@queue, "task 1");
push(@queue, "job 2");
push(@queue, "todo item three");
untie @queue;

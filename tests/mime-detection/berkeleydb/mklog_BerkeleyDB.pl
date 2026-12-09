#!/usr/bin/perl
# Create sample BDB logfiles using the more modern BerkeleyDB perl
# module by setting up a transaction and then abandoning it.

use strict;
use BerkeleyDB;
use Cwd;

my $cwd = getcwd();
my $filename = "database";

my $dbhome1 = "$cwd/log_example_hash";
mkdir($dbhome1);
my $env1 = new BerkeleyDB::Env
	-Home => "$dbhome1",
	-Flags => DB_CREATE|DB_INIT_TXN|DB_INIT_LOG|
		DB_INIT_MPOOL|DB_INIT_LOCK,
	-Verbose => 1,
	-ErrFile => \*STDERR,
;
my $txn1 = $env1->txn_begin;
my %hash;
tie %hash, 'BerkeleyDB::Hash',
	-Filename => $filename,
	-Flags     => DB_CREATE,
	-Env       => $env1,
	-Txn       => $txn1,
;

my $dbhome2 = "$cwd/log_example_btree";
mkdir($dbhome2);
my $env2 = new BerkeleyDB::Env
	-Home => "$dbhome2",
	-Flags => DB_CREATE|DB_INIT_TXN|DB_INIT_LOG|
		DB_INIT_MPOOL|DB_INIT_LOCK,
	-Verbose => 1,
	-ErrFile => \*STDERR,
;
my $txn2 = $env2->txn_begin;
my %btree;
tie %btree, 'BerkeleyDB::Btree',
	-Filename => $filename,
	-Flags     => DB_CREATE,
	-Env       => $env2,
	-Txn       => $txn2,
;

my $dbhome3 = "$cwd/log_example_queue";
mkdir($dbhome3);
my $env3 = new BerkeleyDB::Env
	-Home => "$dbhome3",
	-Flags => DB_CREATE|DB_INIT_TXN|DB_INIT_LOG|
		DB_INIT_MPOOL|DB_INIT_LOCK,
	-Verbose => 1,
	-ErrFile => \*STDERR,
;
my $txn3 = $env3->txn_begin;
my @queue;
tie @queue, 'BerkeleyDB::Queue',
	-Filename => $filename,
	-Flags     => DB_CREATE,
	-Env       => $env3,
	-Txn       => $txn3,
;

# Exit with the transactions up in the air
exit 0;

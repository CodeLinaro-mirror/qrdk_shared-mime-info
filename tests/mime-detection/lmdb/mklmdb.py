#!/usr/bin/env python3
# Generate LMDB test files.

import platform

import lmdb

version_code_map = [
    ("1.0.x", 1),
    ("0.9.x", 0),
]
items = [
    (b"apple", b"red"),
    (b"orange", b"orange"),
    (b"mango", b"orange"),
    (b"grape", b"purple"),
    (b"banana", b"yellow"),
]

machine = platform.machine()
for vstr, vcode in version_code_map:
    print(f"writing version {vstr} files and subdirs...")
    env = lmdb.open(
        f"v{vstr}_subdir_{machine}",
        lib_version=vcode,
        subdir=True,
    )
    with env.begin(write=True) as tx, tx.cursor() as cur:
        consumed, added = cur.putmulti(items)

    env = lmdb.open(
        f"nosubdir_v{vstr}_{machine}",
        lib_version=vcode,
        subdir=False,
    )
    with env.begin(write=True) as tx, tx.cursor() as cur:
        consumed, added = cur.putmulti(items)

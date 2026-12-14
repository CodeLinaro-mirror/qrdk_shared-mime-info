# Raw disk image detection fixtures

Run these commands in an empty working directory with a copy of
`tests/mime-detection/disk.gpt`. The GPT file is the existing empty GPT image
introduced by `e61a0dde83fab`; its original generation command is not recorded.
The `.img`, `.raw`, and compressed variants are derived from those exact bytes.
Tested with XZ Utils 5.8.5 and sfdisk from util-linux 2.42.4.

```sh
cp disk.gpt disk.img
cp disk.gpt disk.raw
xz -T1 -c disk.raw > disk.raw.xz
cp disk.raw.xz disk.img.xz
```

Generate an empty disk with a single DOS partition using `sfdisk`.
The copies exercise filename and content detection with different suffixes
(or none). The `.img` copy keeps the existing raw disk image type when
looking up by name or by name and data together. Data-only lookup still
recognizes its MBR.

```sh
truncate -s 5120 disk.mbr
sfdisk disk.mbr <<'EOF'
label: dos
label-id: 0x291d75c1
unit: sectors
grain: 512

start=1, size=9, type=83
EOF
cp disk.mbr mbr.img
cp disk.mbr mbr.raw
cp disk.mbr mbrNoExt
```

Use the same image to make a saved first sector, a 4 KiB prefix, and
separate zero-LBA and zero-length controls. Only the sector count must
be nonzero; the high-bit fixture tests its most significant bit. The
partition need not fit in the image. Change only the partition type for
FAT16 (06), FAT16 LBA (0e), Linux LVM (8e) and EFI (ef). The remaining
short controls have a boot signature but no valid MBR table entry.

```python
from pathlib import Path

image = Path("disk.mbr").read_bytes()
for code in ("06", "0e", "8e", "ef"):
    Path(f"mbr-type-{code}.raw").write_bytes(image[:450] + bytes.fromhex(code) + image[451:])
Path("mbr-first-sector.mbr").write_bytes(image[:512])
Path("mbr-4k-prefix").write_bytes(image[:4096])
Path("mbr-zero-start.raw").write_bytes(image[:454] + bytes(4) + image[458:])
Path("mbr-zero-count.raw").write_bytes(image[:458] + bytes(4) + image[462:])
high_bit = (1 << 31).to_bytes(4, "little")
Path("mbr-high-count.raw").write_bytes(image[:454] + high_bit * 2 + image[462:])

boot = bytearray(512)
boot[510:512] = bytes.fromhex("55aa")
for name in ("boot-signature-only", "boot-signature-only.raw", "boot-signature-only.mbr"):
    Path(name).write_bytes(boot)

boot[450] = 0x83
Path("non-table.raw").write_bytes(boot)
```

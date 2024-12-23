# Raw disk image detection fixtures

Run these commands in an empty working directory with a copy of
`tests/mime-detection/disk.gpt`. The GPT file is the existing empty GPT image
introduced by `e61a0dde83fab`; its original generation command is not recorded.
The `.img`, `.raw`, and compressed variants are derived from those exact bytes.

```sh
cp disk.gpt disk.img
cp disk.gpt disk.raw
xz -T1 -c disk.raw > disk.raw.xz
cp disk.raw.xz disk.img.xz
```

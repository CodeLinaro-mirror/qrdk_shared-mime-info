# Apple binary property list

Run in `tests/mime-detection` with libplist 2.7.0 to convert the sample
XML property list to binary:

```sh
plistutil -i xml.plist -f bin -o binary.plist
cp binary.plist binary-01.plist
printf 1 | dd of=binary-01.plist bs=1 seek=7 conv=notrunc
```

The binary files contain the same dictionary. The second fixture changes
only the minor version byte to exercise the `bplist01` header accepted by
[CoreFoundation](https://github.com/apple-oss-distributions/CF/blob/CF-1153.18/CFBinaryPList.c#L759-L770).
The hand-written `openstep.plist` is a text property list in the OpenStep
format. All the fixtures share the `.plist` suffix.

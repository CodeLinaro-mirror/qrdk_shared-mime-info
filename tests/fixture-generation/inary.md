# Inary package fixtures

These archives exercise filename detection; data-only lookup deliberately
returns `application/zip`.

- `djbfft-devel-0.76-1-s19-x86_64.inary`: unmodified SulinOS package, with
  `files.xml`, `metadata.xml`, and `install.tar.xz`. The [packaging recipe][spec]
  declares it public domain; see also the [djbfft dedication][license].
- `test-rfp-1.0-1-s19-x86_64.rfp.inary`: RFP package with an `<Rfp>` metadata
  field and the same ZIP member layout. Its install archive contains one text
  file. The longer `.rfp.inary` glob wins.
- `test-1-2-s19-x86_64.delta.inary`: metadata-only delta, written with
  `metadata.xml` before `files.xml` and no install archive. The `.inary` glob
  also covers `.delta.inary`.

Run the following in an empty directory to retrieve and verify the unmodified
regular package:

```sh
curl -fL -o djbfft-devel-0.76-1-s19-x86_64.inary \
  https://downloads.sourceforge.net/project/sulinos/SulinRepository/d/djbfft/djbfft-devel-0.76-1-s19-x86_64.inary
sha256sum -c <<'EOF'
943b88ed33eec5d1948d5468fdc2eb1f4da74431c4e35de53a1050847c6fa385  djbfft-devel-0.76-1-s19-x86_64.inary
EOF
```

The synthetic RFP and delta archives model Inary's [package builder][build],
[ZIP writer][archive], and [delta builder][delta]. They were generated with
Python 3.14.10 (zlib-ng 2.3.3 and liblzma 5.8.5). ZIP dates, permissions, and
compression methods are fixed. The install archive uses USTAR and XZ preset 6
with CRC64.

```sh
python3 - <<'PY'
from hashlib import sha1
from io import BytesIO
import lzma
from tarfile import TarFile, TarInfo, USTAR_FORMAT
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile, ZipInfo

payload = b'Inary MIME test\n'
path = 'usr/share/inary-test/README'
tar_data = BytesIO()
with TarFile(fileobj=tar_data, mode='w', format=USTAR_FORMAT) as tar:
    member = TarInfo(path)
    member.size = len(payload)
    tar.addfile(member, BytesIO(payload))
install = lzma.compress(tar_data.getvalue(), check=lzma.CHECK_CRC64, preset=6)
files = f'''<Files><File><Path>{path}</Path><Type>data</Type>
<Size>{len(payload)}</Size><Uid>0</Uid><Gid>0</Gid><Mode>0o644</Mode>
<Hash>{sha1(payload).hexdigest()}</Hash></File></Files>
'''

for name, release, suffix in [('test-rfp', 1, '1.0-1-s19-x86_64.rfp'),
                              ('test', 2, '1-2-s19-x86_64.delta')]:
    is_delta = release == 2
    rfp = '' if is_delta else '<Rfp>Third-party package</Rfp>'
    metadata = f'''<INARY><Source><Name>{name}</Name><Packager>
<Name>Fixture Builder</Name><Email>builder@example.invalid</Email>
</Packager></Source><Package><Name>{name}</Name>{rfp}
<Distribution>Sulin</Distribution><DistributionRelease>2019</DistributionRelease>
<Architecture>x86_64</Architecture><InstalledSize>{len(payload)}</InstalledSize>
<InstallTarHash>{sha1(install).hexdigest()}</InstallTarHash><PackageFormat>xz</PackageFormat>
<History><Update release="{release}"><Date>2020-01-01</Date><Version>1.0</Version>
<Comment>Fixture</Comment><Name>Fixture Builder</Name><Email>builder@example.invalid</Email>
</Update></History></Package></INARY>
'''
    with ZipFile(f'{name}-{suffix}.inary', 'w') as archive:
        entries = [('files.xml', files), ('metadata.xml', metadata)]
        if is_delta:
            entries.reverse()
        else:
            entries.append(('install.tar.xz', install))
        for filename, contents in entries:
            entry = ZipInfo(filename, date_time=(1980, 1, 1, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            method = ZIP_STORED if filename == 'install.tar.xz' else ZIP_DEFLATED
            archive.writestr(entry, contents, compress_type=method, compresslevel=6)
PY
```

[build]: https://github.com/SulinOS/inary/blob/3ba687c6e19076dc47c7db35c75c180a1a037e10/inary/operations/build.py
[archive]: https://github.com/SulinOS/inary/blob/3ba687c6e19076dc47c7db35c75c180a1a037e10/inary/archive.py
[delta]: https://github.com/SulinOS/inary/blob/3ba687c6e19076dc47c7db35c75c180a1a037e10/inary/operations/delta.py
[spec]: https://gitlab.com/sulinos/repositories/SulinRepository/-/blob/e8ea2ced93d101b671246079c4be8f27bd8e0c3b/science/mathematics/djbfft/pspec.xml
[license]: https://cr.yp.to/distributors.html#djbfft

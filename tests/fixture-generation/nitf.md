# NITF detection fixtures

These synthetic header prefixes test MIME identification, not complete image
decoding. They contain no third-party data. Generate them with Python's standard
library:

```python
from pathlib import Path

for version, filename in (
    (b"01.10", "nitf-1.1.ntf"),
    (b"02.00", "nitf-2.0.ntf"),
    (b"02.10", "nitf-2.1.nitf"),
):
    Path(filename).write_bytes(b"NITF" + version + bytes(351))
header = Path("nitf-2.1.nitf").read_bytes()
for filename, data in {
    "nitf-no-extension": header,
    "nitf-invalid-header": bytes(4) + header[4:],
    "nitf-wrong-offset": b"\0" + header,
    "nitf-not-imagery": b"NITF is also an abbreviation for News Industry Text Format.\n",
    "nsif-1.0.ntf": b"NSIF01.00" + bytes(351),
}.items():
    Path(filename).write_bytes(data)
```

The version strings distinguish the imagery format from unrelated text starting
with "NITF". The IANA registration lists version 1.0, but GDAL documents NITF
1.1 and its test sample starts with `NITF01.10`. No NITF 1.0 signature is assumed.

`nsif-1.0.ntf` uses the `NSIF01.00` signature with synthetic padding. GDAL's
`fake_nsif.ntf` demonstrates that NSIF also uses `.ntf`. NSIF 1.0 is a compatible imagery profile recognized by the NITF driver.

References:

- https://www.iana.org/assignments/media-types/application/vnd.nitf
- https://gdal.org/en/stable/drivers/raster/nitf.html
- https://download.osgeo.org/gdal/data/nitf/nitf1.1/U_0001a.ntf
- https://github.com/OSGeo/gdal/blob/master/autotest/gdrivers/data/nitf/fake_nsif.ntf
# Working directory

Run generation commands from `tests/mime-detection/`, not this directory.

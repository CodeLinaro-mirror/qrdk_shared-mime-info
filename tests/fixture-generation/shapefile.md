# Shapefile detection fixtures

These synthetic files contain one point at (1, 2), or no records. They contain
no third-party data. Generate them with Python's standard library:

```python
from pathlib import Path
import struct

def header(length, shape_type):
    return (struct.pack(">7i", 9994, 0, 0, 0, 0, 0, length)
            + struct.pack("<2i8d", 1000, shape_type, 1, 2, 1, 2, 0, 0, 0, 0))

geometry = header(64, 1) + struct.pack(">2i", 1, 10) + struct.pack("<idd", 1, 1, 2)
index = header(54, 1) + struct.pack(">2i", 50, 10)
empty = header(50, 0)
fixtures = {
    "shapefile-point.shp": geometry,
    "shapefile-point.shx": index,
    "shapefile-geometry-no-extension": geometry,
    "shapefile-index-no-extension": index,
    "shapefile-empty.shp": empty,
    "shapefile-empty.shx": empty,
    "shapefile-empty-no-extension": empty,
    "shapefile-invalid-header": bytes(4) + geometry[4:],
    "shapefile-invalid-version": geometry[:28] + bytes(4) + geometry[32:],
    "shapefile-header-only": geometry[:100],
}
for filename, data in fixtures.items():
    Path(filename).write_bytes(data)
```

Both formats have the same header. Nonempty files can be distinguished by the
first SHP record number (1) versus the first SHX offset (50 words). Empty files
are identical and can only be distinguished by their filename extensions.
Truncated headers, incorrect file codes and incorrect versions must not match.

References:

- https://www.iana.org/assignments/media-types/application/vnd.shp
- https://www.iana.org/assignments/media-types/application/vnd.shx
- https://www.esri.com/library/whitepapers/pdfs/shapefile.pdf (Tables 1, 2 and 17)
# Working directory

Run generation commands from `tests/mime-detection/`, not this directory.

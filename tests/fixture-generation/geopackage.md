# GeoPackage detection fixtures

These synthetic, empty SQLite databases test the container signature, not the
full GeoPackage schema. They contain no third-party data.

Generate the three databases with Python's standard-library sqlite3 module:

```python
import sqlite3

for filename, application_id in (
    ("geopackage.gpkg", 0x47504B47),
    ("geopackage-1.0.gpkg", 0x47503130),
    ("geopackage-1.1.gpkg", 0x47503131),
):
    with sqlite3.connect(filename) as connection:
        connection.execute(f"PRAGMA application_id={application_id}")
```

`geopackage-no-extension` is a byte-identical copy of `geopackage.gpkg`.
`geopackage-invalid-header` is a copy with the first 16 bytes replaced by zeroes.
The existing `test.sqlite3` fixture checks that ordinary SQLite remains unchanged.

References:

- https://www.iana.org/assignments/media-types/application/geopackage+sqlite3
- https://www.geopackage.org/spec140/index.html (Requirement 2 and endnotes K3/K4)
# Working directory

Run generation commands from `tests/mime-detection/`, not this directory.

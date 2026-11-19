# MBTiles detection fixtures

These synthetic SQLite databases contain an empty MBTiles tileset: the required
`metadata` and `tiles` tables and the required `name` and `format` metadata rows.
They contain no third-party map data. Detection tests do not validate tile content.

The SQLite application ID `0x4D504258` (`MPBX`, decimal 1297105496) is stored at
offset 68. MBTiles 1.3 permits but does not require this ID. Files without it
can be recognized by the `.mbtiles` extension, but not by this content rule.
In particular, metadata table names or physical SQL layout are not used as magic.

Generate the fixtures in `tests/mime-detection/` with Python's standard library:

```python
from pathlib import Path
import sqlite3

for filename, application_id in (
    ("mbtiles.mbtiles", 0x4D504258),
    ("mbtiles-unmarked.mbtiles", 0),
):
    path = Path(filename)
    if path.exists():
        raise FileExistsError(path)
    with sqlite3.connect(path) as connection:
        connection.execute("PRAGMA page_size=512")
        connection.execute(f"PRAGMA application_id={application_id}")
        connection.execute("CREATE TABLE metadata (name TEXT, value TEXT)")
        connection.executemany("INSERT INTO metadata VALUES (?, ?)", [
            ("name", "Synthetic MIME detection fixture"), ("format", "png"),
        ])
        connection.execute("CREATE TABLE tiles (zoom_level INTEGER, "
                           "tile_column INTEGER, tile_row INTEGER, tile_data BLOB)")

marked = Path("mbtiles.mbtiles").read_bytes()
Path("mbtiles-no-extension").write_bytes(marked)
Path("mbtiles-unmarked-no-extension").write_bytes(
    Path("mbtiles-unmarked.mbtiles").read_bytes())
Path("mbtiles-invalid-header").write_bytes(bytes(16) + marked[16:])

for filename, application_id, user_version in (
    ("sqlite-unknown-application-id", 0x01020304, 0),
    ("sqlite-mbtiles-wrong-offset", 0, 0x4D504258),
):
    path = Path(filename)
    if path.exists():
        raise FileExistsError(path)
    with sqlite3.connect(path) as connection:
        connection.execute("PRAGMA page_size=512")
        connection.execute(f"PRAGMA application_id={application_id}")
        connection.execute(f"PRAGMA user_version={user_version}")
```

`application/x-mbtiles` is a proposed unregistered MIME name for this contribution,
not an IANA-registered type. Both new GIS types inherit from SQLite; generic
`*.db` and `*.sqlite` patterns are deliberately not assigned to either of them.

References:

- https://github.com/mapbox/mbtiles-spec/blob/master/1.3/spec.md
- https://www.sqlite.org/src/doc/trunk/magic.txt
- https://www.sqlite.org/fileformat.html#application_id
# Working directory

Run generation commands from `tests/mime-detection/`, not this directory.

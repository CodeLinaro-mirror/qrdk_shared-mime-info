# PMTiles detection fixtures

This synthetic version 3 archive contains a single uncompressed vector tile
with one point at the center of zoom level 0. It contains no third-party data.
Generate it with Python's standard library:

```python
from pathlib import Path
import json
import struct

# Mapbox Vector Tile: layer "point", version 2, extent 4096, one point (2048, 2048).
feature = b"\x18\x01\x22\x05\x09\x80\x20\x80\x20"
layer = b"\x0a\x05point\x12" + bytes([len(feature)]) + feature + b"\x28\x80\x20\x78\x02"
tile = b"\x1a" + bytes([len(layer)]) + layer
directory = bytes([1, 0, 1, len(tile), 1])
metadata = json.dumps({"vector_layers": [
    {"id": "point", "fields": {}, "minzoom": 0, "maxzoom": 0}
]}, separators=(",", ":")).encode()
metadata_offset = 127 + len(directory)
tile_offset = metadata_offset + len(metadata)
header = (b"PMTiles\x03" + struct.pack("<11Q",
    127, len(directory), metadata_offset, len(metadata),
    tile_offset, 0, tile_offset, len(tile), 1, 1, 1)
    + bytes([1, 1, 1, 1, 0, 0])
    + struct.pack("<4i", -1800000000, -850000000, 1800000000, 850000000)
    + bytes([0]) + struct.pack("<2i", 0, 0))
archive = header + directory + metadata + tile
assert len(header) == 127
for filename, data in {
    "pmtiles.pmtiles": archive,
    "pmtiles-no-extension": archive,
    "pmtiles-invalid-header": bytes(7) + archive[7:],
    "pmtiles-wrong-offset": b"\0" + archive,
    "pmtiles-missing-version": b"PMTiles",
}.items():
    Path(filename).write_bytes(data)
```

The magic includes the version byte to avoid identifying ordinary text starting
with the word "PMTiles". This definition covers version 3, not the older layouts.

References:

- https://www.iana.org/assignments/media-types/application/vnd.pmtiles
- https://github.com/protomaps/PMTiles/blob/main/spec/v3/spec.md
- https://github.com/mapbox/vector-tile-spec/blob/master/2.1/vector_tile.proto
# Working directory

Run generation commands from `tests/mime-detection/`, not this directory.

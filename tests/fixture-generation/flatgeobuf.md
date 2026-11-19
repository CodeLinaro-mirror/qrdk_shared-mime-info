# FlatGeobuf detection fixtures

The fixture contains a synthetic point at (1, 2), with no third-party data.
Generate it with GDAL's Python bindings, then derive the signature test cases:

```python
from pathlib import Path
from osgeo import ogr

ogr.UseExceptions()
dataset = ogr.GetDriverByName("FlatGeobuf").CreateDataSource("flatgeobuf.fgb")
layer = dataset.CreateLayer("point", geom_type=ogr.wkbPoint,
                            options=["SPATIAL_INDEX=NO"])
feature = ogr.Feature(layer.GetLayerDefn())
feature.SetGeometry(ogr.CreateGeometryFromWkt("POINT (1 2)"))
layer.CreateFeature(feature)
feature = None
layer = None
dataset = None
data = Path("flatgeobuf.fgb").read_bytes()
for filename, contents in {
    "flatgeobuf-other-patch.fgb": data[:7] + bytes([data[7] ^ 1]) + data[8:],
    "flatgeobuf-no-extension": data,
    "flatgeobuf-invalid-header": bytes(3) + data[3:],
    "flatgeobuf-wrong-offset": b"\0" + data,
    "flatgeobuf-wrong-version": data[:3] + b"\x02" + data[4:],
}.items():
    Path(filename).write_bytes(contents)
```

The major version is checked, but the backwards-compatible patch byte is not.
`application/vnd.fgb` is the registered media type. PySTAC uses
`application/vnd.flatgeobuf` and GeoServer uses `application/flatgeobuf`;
both are kept as aliases.

References:

- https://www.iana.org/assignments/media-types/application/vnd.fgb
- https://github.com/flatgeobuf/flatgeobuf#specification
- https://github.com/flatgeobuf/flatgeobuf/discussions/112
- https://pystac.readthedocs.io/en/stable/api/media_type.html
- https://docs.geoserver.org/latest/en/user/community/flatgeobuf/installing.html
# Working directory

Run generation commands from `tests/mime-detection/`, not this directory.

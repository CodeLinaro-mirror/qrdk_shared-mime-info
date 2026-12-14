# MapInfo detection fixtures

The native table and interchange files contain a synthetic point at (1, 2) and
an integer attribute, with no third-party data. Generate them with GDAL's Python
bindings, then derive the signature test cases:

```python
from pathlib import Path
from tempfile import TemporaryDirectory

from osgeo import ogr

ogr.UseExceptions()
driver = ogr.GetDriverByName("MapInfo File")
with TemporaryDirectory() as directory:
    output = Path(directory)
    for filename in ("mapinfo.tab", "mapinfo.mif"):
        dataset = driver.CreateDataSource(str(output / filename))
        layer = dataset.CreateLayer("point", geom_type=ogr.wkbPoint)
        layer.CreateField(ogr.FieldDefn("id", ogr.OFTInteger))
        feature = ogr.Feature(layer.GetLayerDefn())
        feature.SetField("id", 1)
        feature.SetGeometry(ogr.CreateGeometryFromWkt("POINT (1 2)"))
        layer.CreateFeature(feature)
        feature = None
        layer = None
        dataset = None
    for filename in ("mapinfo.tab", "mapinfo.map", "mapinfo.mif"):
        Path(filename).write_bytes((output / filename).read_bytes())

for extension in ("tab", "map", "mif"):
    Path(f"mapinfo-{extension}-no-extension").write_bytes(
        Path(f"mapinfo.{extension}").read_bytes())
data = Path("mapinfo.map").read_bytes()
Path("mapinfo-map-invalid-header").write_bytes(data[:256] + bytes(4) + data[260:])
Path("mapinfo-map-wrong-offset").write_bytes(b"\0" + data)
Path("mapinfo-data.tab").write_bytes(b"id\tname\n1\tAda\n")
Path("mapinfo-source.js.map").write_bytes(
    b'{"version":3,"sources":["app.js"],"names":[],"mappings":"AAAA"}\n')
Path("mapinfo-uppercase-data").write_bytes(
    b'Version 300\nCharset "Neutral"\nColumns 0\nDATA\nPoint 1 2\n')
Path("mapinfo-not-interchange").write_bytes(b"Version 300\nNot a MapInfo file.\n")
Path("mapinfo-no-magic.mif").write_bytes(Path("mapinfo-not-interchange").read_bytes())
Path("mapinfo-framemaker.mif").write_bytes(b"<MIFFile 7.00> # Synthetic FrameMaker header\n")
```

The MAP signature is the fixed header cookie at offset 256, used by GDAL's
MITAB implementation across its supported versions. MAP and TAB detection rely
on content, not on `.map` and `.tab` suffixes; a JavaScript source map and a TSV
file check that unrelated files with these suffixes are not detected as MapInfo.

The proposed names `application/x-mapinfo-tab`, `application/x-mapinfo-mif` and
`application/x-mapinfo-map` are not IANA registrations or vendor-assigned names.
The MIF extension is also used by FrameMaker. The lower-weight MapInfo glob
preserves `application/x-mif` as the filename fallback. The FrameMaker sample and
`mapinfo-no-magic.mif` check the fallback when the content is not MapInfo.

References:

- https://gdal.org/en/stable/drivers/vector/mitab.html
- https://www.loc.gov/preservation/digital/formats/fdd/fdd000300.shtml
- https://github.com/OSGeo/gdal/blob/master/ogr/ogrsf_frmts/mitab/mitab_mapheaderblock.cpp
# Working directory

Run generation commands from `tests/mime-detection/`, not this directory.

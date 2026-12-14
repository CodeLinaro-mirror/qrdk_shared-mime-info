# JOSM detection fixtures

The MIME names in this contribution are proposals, not IANA registrations.
JOS and JOZ are JOSM sessions, not OSM datasets or OGC service responses.
JOZ is a ZIP container: it has no unique prefix and uses filename detection.
Archive member order is not fixed, so magic must not require `session.jos` first.

The synthetic XML sessions contain no layers, paths, credentials or map data.
`josm-session.jos` is a minimal synthetic session written by JOSM 19700's
`SessionWriter.writeJos`.
The XML magic checks the tag at byte zero or immediately after the UTF-8
declaration written by JOSM (or the shorter declaration in the synthetic
fixtures). `josm-session-tab` and `josm-session-crlf` put a tab or a literal
CRLF after the root name. A session with a leading comment
(`josm-session-comment.jos`) still matches by `.jos`; without that suffix,
comments, a byte-order mark or another declaration spelling can defeat the
byte sniff and require a client that checks the XML document's root element.
Comments and nested elements are not evidence of a session (`josm-comment-only`
and `josm-session-nested`).

The archive contains only `session.jos`. The WMS fixture is a header prefix,
not a complete Java object stream. Never deserialize untrusted Java objects
merely to identify their MIME type.

WMS content magic deliberately covers the version-6 stream layout:
Java stream header, a four-byte version block, and the first class descriptor
for `org.openstreetmap.josm.data.coor.EastNorth`. There is no filename fallback:
Windows Media Player also uses `.wms` for skin definitions, as modeled by
`josm-unrelated.wms`. Filename-only clients do not identify either JOSM
version; with content sniffing, the older version-5 files (which start with
tile parameters and serialized strings, not `EastNorth`) are not recognized
as JOSM. This type does not represent OGC Web Map Service responses.

To reproduce the binary fixtures in an empty directory (CPython 3.14.10,
Linux), use a fixed timestamp and store the short XML session uncompressed.
The two identical WMS prefixes test detection with and without `.wms`.
`josm-not-wms` keeps the descriptor length but substitutes a shorter,
unrelated class name to catch matches on the stream header alone.

```sh
python3 - <<'PY'
from zipfile import ZipFile, ZipInfo

session = b'<?xml version="1.0"?>\n<josm-session version="0.1"><layers/></josm-session>\n'
with ZipFile('josm-session.joz', 'w') as archive:
    archive.writestr(ZipInfo('session.jos', (2020, 1, 1, 0, 0, 0)), session)

header = bytes.fromhex('aced 0005 7704 00000006 7372 002a')
for name in ('josm-wms.wms', 'josm-wms-no-extension', 'josm-not-wms'):
    descriptor = (b'org.example.unrelated.SerializedClass' if name == 'josm-not-wms'
                  else b'org.openstreetmap.josm.data.coor.EastNorth')
    with open(name, 'wb') as output:
        output.write(header + descriptor + bytes(12))
PY
```

References:

- https://github.com/JOSM/josm/blob/master/src/org/openstreetmap/josm/io/session/SessionReader.java
- https://github.com/JOSM/josm/blob/master/src/org/openstreetmap/josm/io/session/SessionWriter.java
- https://github.com/JOSM/josm/blob/a755f8d7cc50c0c1e061cd2f854d680aed7997cf/src/org/openstreetmap/josm/gui/io/importexport/WMSLayerExporter.java
- https://github.com/JOSM/josm/blob/a755f8d7cc50c0c1e061cd2f854d680aed7997cf/src/org/openstreetmap/josm/gui/io/importexport/WMSLayerImporter.java
- https://learn.microsoft.com/en-us/previous-versions/windows/desktop/wmp/skin-definition-file
